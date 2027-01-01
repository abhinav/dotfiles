package workspace_test

import (
	"context"
	"errors"
	"os"
	"path/filepath"
	"strings"
	"testing"

	"github.com/abhinav/dotfiles/tools/extpkg/internal/fetch"
	"github.com/abhinav/dotfiles/tools/extpkg/internal/pin"
	"github.com/abhinav/dotfiles/tools/extpkg/internal/recipe"
	"github.com/abhinav/dotfiles/tools/extpkg/internal/workspace"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestService_Set_missingPlatformPreservesPin(t *testing.T) {
	w, manifest, locked := newWorkspace(t, `
[binary]
fetcher = "fetchurl"
url = "https://example.com/{version}/tool-{slug}.tar.gz"
platforms.aarch64-darwin.vars.slug = "mac"
platforms.x86_64-linux.vars.slug = "linux"
`)
	require.NoError(t, os.WriteFile(locked, []byte(`{
		"binary": {"version":"1","variants":{"default":{
			"fetcher":"fetchurl","args":{"url":"https://example.com/v1"}
		}}}
	}`), 0o644))

	before := read(t, locked)
	originalManifest := read(t, manifest)
	missing := errors.New("archive missing")
	fetcher := &testFetcher{missingLinux: missing}
	service := pin.Service{Store: w, Fetcher: fetcher}
	err := service.Set(t.Context(), "binary", "2")
	require.ErrorIs(t, err, missing)
	assert.ErrorContains(t, err, "x86_64-linux")
	require.Len(t, fetcher.requests, 2)
	assert.Equal(t, "https://example.com/2/tool-mac.tar.gz", fetcher.requests[0].URL)
	assert.Equal(t, "https://example.com/2/tool-linux.tar.gz", fetcher.requests[1].URL)
	assert.Equal(t, before, read(t, locked))
	assert.Equal(t, originalManifest, read(t, manifest))
}

func TestService_Set_patchOrder(t *testing.T) {
	const source = `[tool]
url = "https://example.org/tool"
`
	w, manifest, locked := newWorkspace(t, source+`patches = ["z.patch", "a.patch"]`)
	service := pin.Service{Store: w, Fetcher: &testFetcher{}}
	require.NoError(t, service.Set(t.Context(), "tool", "1"))
	assert.JSONEq(t, `{
		"tool": {
			"patches": ["z.patch", "a.patch"],
			"variants": {"default": {
				"fetcher": "fetchurl",
				"args": {"url": "https://example.org/tool", "hash": "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA="}
			}},
			"version": "1"
		}
	}`, read(t, locked))

	require.NoError(t, os.WriteFile(manifest, []byte(source), 0o644))
	require.NoError(t, service.Set(t.Context(), "tool", "1"))
	assert.NotContains(t, read(t, locked), "patches")
}

func TestService_Add_recordsInferredFetcher(t *testing.T) {
	const original = "# keep this comment\n"
	w, manifest, locked := newWorkspace(t, original)
	fetcher := &testFetcher{}
	service := pin.Service{Store: w, Fetcher: fetcher}
	spec, err := recipe.New(recipe.Config{URL: "https://example.com/{version}/tool"})
	require.NoError(t, err)
	require.NoError(t, service.Add(t.Context(), "tool", "1", spec))
	assert.Empty(t, spec.Config().Fetcher)
	afterAdd := read(t, manifest)
	assert.True(t, strings.HasPrefix(afterAdd, original))
	assert.Contains(t, afterAdd, "fetcher = 'fetchurl'")
	require.NoError(t, service.Set(t.Context(), "tool", "2"))
	require.Len(t, fetcher.requests, 2)
	assert.Equal(t, "fetchurl", fetcher.requests[1].Fetcher)
	assert.Equal(t, "https://example.com/2/tool", fetcher.requests[1].URL)
	assert.Equal(t, afterAdd, read(t, manifest))
	assert.Contains(t, read(t, locked), `"version": "2"`)
}

func TestWorkspace_SetPin_editedRecipe(t *testing.T) {
	w, manifest, locked := newWorkspace(t, "[tool]\nurl = 'https://example.com/tool'\n")
	before, err := w.Lookup("tool")
	require.NoError(t, err)
	require.NoError(t, os.WriteFile(manifest, []byte("[tool]\nurl = 'https://example.com/new-tool'\n"), 0o644))
	assert.ErrorContains(t, w.SetPin(before, testPin("1")), "changed while resolving")
	assert.NoFileExists(t, locked)
}

func TestWorkspace_SetPin_concurrentChanges(t *testing.T) {
	w, _, _ := newWorkspace(t, `[a]
url = "https://example.com/a"
[b]
url = "https://example.com/b"
`)
	a, err := w.Lookup("a")
	require.NoError(t, err)
	b, err := w.Lookup("b")
	require.NoError(t, err)
	require.NoError(t, w.SetPin(a, testPin("1")))
	require.NoError(t, w.SetPin(b, testPin("2")))
	assert.ErrorContains(t, w.SetPin(a, testPin("3")), "changed while resolving")
	service := pin.Service{Store: w}
	entries, err := service.List()
	require.NoError(t, err)
	assert.Equal(t, []pin.Entry{{Name: "a", Version: "1"}, {Name: "b", Version: "2"}}, entries)
}

func TestWorkspace_Add_concurrentInsert(t *testing.T) {
	w, manifest, locked := newWorkspace(t, "")
	require.NoError(t, w.CheckNew("tool"))
	spec, err := recipe.New(recipe.Config{URL: "https://example.com/tool"})
	require.NoError(t, err)
	require.NoError(t, w.Add("tool", spec, testPin("1")))
	originalManifest, originalLock := read(t, manifest), read(t, locked)
	assert.ErrorContains(t, w.Add("tool", spec, testPin("2")), "already exists")
	assert.Equal(t, originalManifest, read(t, manifest))
	assert.Equal(t, originalLock, read(t, locked))
}

func newWorkspace(t *testing.T, manifestContents string) (*workspace.Workspace, string, string) {
	t.Helper()
	packages := filepath.Join(t.TempDir(), "packages")
	require.NoError(t, os.Mkdir(packages, 0o755))
	manifest := filepath.Join(packages, "sources.toml")
	require.NoError(t, os.WriteFile(manifest, []byte(manifestContents), 0o644))
	w, err := workspace.Open(packages)
	require.NoError(t, err)
	return w, manifest, filepath.Join(packages, "sources.lock.json")
}

func read(t *testing.T, path string) string {
	t.Helper()
	data, err := os.ReadFile(path)
	require.NoError(t, err)
	return string(data)
}

type testFetcher struct {
	requests     []fetch.Request
	missingLinux error
}

func (f *testFetcher) Fetch(_ context.Context, req fetch.Request) (fetch.Result, error) {
	f.requests = append(f.requests, req)
	if f.missingLinux != nil && strings.HasSuffix(req.URL, "tool-linux.tar.gz") {
		return fetch.Result{}, f.missingLinux
	}
	return fetchFor(req.URL), nil
}

func testPin(version string) pin.Pin {
	return pin.Pin{
		Version:  version,
		Variants: map[string]fetch.Result{recipe.DefaultVariant: fetchFor("https://example.com/tool")},
	}
}

func fetchFor(url string) fetch.Result {
	return fetch.Result{Fetcher: "fetchurl", Args: map[string]any{
		"url":  url,
		"hash": "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=",
	}}
}
