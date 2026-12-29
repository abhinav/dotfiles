package main

import (
	"context"
	"errors"
	"log"
	"os"
	"path/filepath"
	"strings"
	"testing"

	"github.com/abhinav/dotfiles/tools/extpkg/internal/fetch"
	"github.com/abhinav/dotfiles/tools/extpkg/internal/pin"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestRun_usageBeforeOpeningWorkspace(t *testing.T) {
	tests := []struct {
		name     string
		giveArgs []string
		wantCode int
		wantText string
	}{
		{name: "RootHelp", giveArgs: []string{"--help"}, wantText: "Usage: extpkg <command>"},
		{name: "AddHelp", giveArgs: []string{"add", "--help"}, wantText: "Usage: extpkg add"},
		{name: "SetHelp", giveArgs: []string{"set", "--help"}, wantText: "Usage: extpkg set"},
		{name: "ListHelp", giveArgs: []string{"list", "--help"}, wantText: "Usage: extpkg list"},
		{name: "UnknownFlag", giveArgs: []string{"--unknown"}, wantCode: 2, wantText: "flag provided but not defined"},
		{name: "MissingCommand", wantCode: 2, wantText: "Usage: extpkg <command>"},
		{name: "UnknownCommand", giveArgs: []string{"typo"}, wantCode: 2, wantText: "unknown command"},
		{name: "MissingVersion", giveArgs: []string{"set", "pkg"}, wantCode: 2, wantText: "expected 2 positional arguments"},
		{name: "MalformedVar", giveArgs: []string{"add", "--var", "slug=value"}, wantCode: 2, wantText: "expected SYSTEM.NAME=VALUE"},
		{name: "DuplicateVar", giveArgs: []string{"add", "--var", "linux.slug=a", "--var", "linux.slug=b"}, wantCode: 2, wantText: "already set"},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			var stderr strings.Builder
			opener := &failingOpener{}
			cmd := &rootCmd{Log: log.New(&stderr, "", 0), Opener: opener}
			assert.Equal(t, tt.wantCode, run(t.Context(), cmd, tt.giveArgs))
			assert.False(t, opener.opened)
			assert.Contains(t, stderr.String(), tt.wantText)
		})
	}
}

func TestRun_openFailure(t *testing.T) {
	var stderr strings.Builder
	cmd := &rootCmd{Log: log.New(&stderr, "", 0), Opener: &failingOpener{}}
	assert.Equal(t, 1, run(t.Context(), cmd, []string{"list"}))
	assert.Equal(t, "extpkg: workspace unavailable\n", stderr.String())
}

func TestRun_sourceCommands(t *testing.T) {
	dir := t.TempDir()
	require.NoError(t, os.Mkdir(filepath.Join(dir, "packages"), 0o755))
	manifest := filepath.Join(dir, "packages", "sources.toml")
	require.NoError(t, os.WriteFile(manifest, []byte("[other]\nurl = 'https://example.org'\n"), 0o644))

	var stderr strings.Builder
	fetcher := &recordingFetcher{}
	cmd := &rootCmd{
		Log:    log.New(&stderr, "", 0),
		Opener: &workspaceOpener{Start: dir, Fetcher: fetcher},
	}
	code := run(t.Context(), cmd, []string{
		"add", "--var", "linux.slug=os=linux", "--submodules=false", "--ref", "v{version}",
		"pkg", "https://example.org/{slug}", "1",
	})
	require.Equal(t, 0, code, stderr.String())
	assert.Equal(t, "Added pkg at 1\n", stderr.String())
	assert.Equal(t, "https://example.org/os=linux", fetcher.last.URL)
	assert.Equal(t, "v1", fetcher.last.Ref)
	require.NotNil(t, fetcher.last.Submodules)
	assert.False(t, *fetcher.last.Submodules)

	stderr.Reset()
	require.Equal(t, 0, run(t.Context(), cmd, []string{"set", "pkg", "2"}))
	assert.Equal(t, "Locked pkg at 2\n", stderr.String())
	assert.Equal(t, "v2", fetcher.last.Ref)
	assert.Equal(t, "fetchgit", fetcher.last.Fetcher)

	stderr.Reset()
	require.Equal(t, 0, run(t.Context(), cmd, []string{"list"}))
	assert.Equal(t, "other  (unlocked)\npkg    2\n", stderr.String())
}

type failingOpener struct {
	opened bool
}

func (o *failingOpener) Open() (*pin.Service, error) {
	o.opened = true
	return nil, errors.New("workspace unavailable")
}

type recordingFetcher struct {
	last fetch.Request
}

func (f *recordingFetcher) Fetch(_ context.Context, req fetch.Request) (fetch.Result, error) {
	f.last = req
	return fetch.Result{Fetcher: "fetchgit", Args: map[string]any{"url": req.URL}}, nil
}
