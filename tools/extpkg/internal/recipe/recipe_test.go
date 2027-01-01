package recipe_test

import (
	"testing"

	"github.com/abhinav/dotfiles/tools/extpkg/internal/recipe"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestNew_snapshot(t *testing.T) {
	submodules := true
	patches := []string{"first.patch"}
	vars := recipe.Variables{"slug": "literal-{version}"}
	spec, err := recipe.New(recipe.Config{
		URL:        "https://example.org/{slug}/{version}/{version}",
		Ref:        "v{version}",
		Platforms:  map[string]recipe.Variables{"linux": vars},
		Submodules: &submodules,
		Patches:    patches,
	})
	require.NoError(t, err)
	vars["slug"] = "changed"
	submodules = false
	patches[0] = "changed.patch"
	snapshot := spec.Config()
	require.NotNil(t, snapshot.Submodules)
	assert.True(t, *snapshot.Submodules)
	assert.Equal(t, "literal-{version}", snapshot.Platforms["linux"]["slug"])

	snapshot.Patches[0] = "other.patch"
	*snapshot.Submodules = false
	delete(snapshot.Platforms["linux"], "slug")
	resolved := spec.WithFetcher("fetchgit")
	assert.Empty(t, spec.Config().Fetcher)
	assert.Equal(t, "fetchgit", resolved.Config().Fetcher)
	assert.True(t, *resolved.Config().Submodules)
	assert.Equal(t, []string{"first.patch"}, resolved.Config().Patches)
	assert.Equal(t, "literal-{version}", resolved.Config().Platforms["linux"]["slug"])
	assert.Equal(t, []recipe.Variant{{
		System: "linux", URL: "https://example.org/literal-{version}/2/2", Ref: "v2",
	}}, resolved.Variants("2"))
}

func TestNew_missingPlatformVariable(t *testing.T) {
	_, err := recipe.New(recipe.Config{
		URL: "https://example.org/{slug}",
		Platforms: map[string]recipe.Variables{
			"aarch64-darwin": {"slug": "darwin"},
			"x86_64-linux":   {},
		},
	})
	assert.ErrorContains(t, err, "x86_64-linux")
	assert.ErrorContains(t, err, "slug")
}
