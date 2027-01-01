package workspace

import (
	"bytes"
	"encoding/json/v2"
	"errors"
	"fmt"

	"github.com/abhinav/dotfiles/tools/extpkg/internal/pin"
	"github.com/abhinav/dotfiles/tools/extpkg/internal/recipe"
	"github.com/pelletier/go-toml/v2"
)

type recipeFile struct {
	Fetcher    string                  `toml:"fetcher,omitempty"`
	URL        string                  `toml:"url"`
	Ref        string                  `toml:"ref,omitempty"`
	Submodules *bool                   `toml:"submodules,omitempty"`
	Patches    []string                `toml:"patches,omitempty"`
	Platforms  map[string]platformFile `toml:"platforms,omitempty"`
}

type platformFile struct {
	Vars map[string]string `toml:"vars,omitempty"`
}

func decodeRecipes(data []byte) (map[string]recipeFile, error) {
	var file map[string]recipeFile
	if err := toml.NewDecoder(bytes.NewReader(data)).DisallowUnknownFields().Decode(&file); err != nil {
		return nil, err
	}
	return file, nil
}

func (r *recipeFile) recipe() (recipe.Recipe, error) {
	platforms := make(map[string]recipe.Variables, len(r.Platforms))
	for system, platform := range r.Platforms {
		platforms[system] = platform.Vars
	}
	return recipe.New(recipe.Config{
		URL:        r.URL,
		Fetcher:    r.Fetcher,
		Ref:        r.Ref,
		Submodules: r.Submodules,
		Patches:    r.Patches,
		Platforms:  platforms,
	})
}

func encodeRecipe(spec recipe.Recipe) recipeFile {
	cfg := spec.Config()
	platforms := make(map[string]platformFile, len(cfg.Platforms))
	for system, vars := range cfg.Platforms {
		platforms[system] = platformFile{Vars: vars}
	}
	return recipeFile{
		URL:        cfg.URL,
		Fetcher:    cfg.Fetcher,
		Ref:        cfg.Ref,
		Submodules: cfg.Submodules,
		Patches:    cfg.Patches,
		Platforms:  platforms,
	}
}

// Keep fields in lockfile order so updating a pin leaves other entries alone.
type pinFile struct {
	Patches  []string             `json:"patches,omitempty"`
	Variants map[string]fetchFile `json:"variants"`
	Version  string               `json:"version"`
}

type fetchFile struct {
	Args    map[string]any `json:"args"`
	Fetcher string         `json:"fetcher"`
}

func decodePins(data []byte) (map[string]pinFile, error) {
	var file map[string]pinFile
	if err := json.Unmarshal(data, &file, json.RejectUnknownMembers(true)); err != nil {
		return nil, err
	}
	if file == nil {
		return nil, errors.New("expected an object of locked sources")
	}
	for name, entry := range file {
		if entry.Version == "" || len(entry.Variants) == 0 {
			return nil, fmt.Errorf("%s: missing locked version or variants", name)
		}
		for system, call := range entry.Variants {
			if call.Fetcher == "" || call.Args == nil {
				return nil, fmt.Errorf("%s (%s): missing fetcher or arguments", name, system)
			}
		}
	}
	return file, nil
}

func encodePin(locked pin.Pin) pinFile {
	variants := make(map[string]fetchFile, len(locked.Variants))
	for system, call := range locked.Variants {
		variants[system] = fetchFile{Fetcher: call.Fetcher, Args: call.Args}
	}
	return pinFile{Patches: locked.Patches, Variants: variants, Version: locked.Version}
}
