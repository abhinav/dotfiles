// Package pin resolves all variants of one source before publishing an exact version.
package pin

import (
	"context"
	"errors"
	"fmt"
	"iter"
	"strings"

	"github.com/abhinav/dotfiles/tools/extpkg/internal/fetch"
	"github.com/abhinav/dotfiles/tools/extpkg/internal/recipe"
)

// Service manages pins in one store.
type Service struct {
	Store Store // required

	// Fetcher is required for Add and Set. List only reads the store.
	Fetcher Fetcher
}

// All variants must agree on the single fetcher recorded in the manifest.
func (s *Service) resolve(ctx context.Context, spec recipe.Recipe, version string) (Pin, string, error) {
	if strings.TrimSpace(version) == "" {
		return Pin{}, "", errors.New("version is required")
	}
	cfg := spec.Config()
	fetcher := cfg.Fetcher
	variants := spec.Variants(version)
	results := make(map[string]fetch.Result, len(variants))
	for _, variant := range variants {
		result, err := s.Fetcher.Fetch(ctx, fetch.Request{
			URL:        variant.URL,
			Ref:        variant.Ref,
			Version:    version,
			Fetcher:    cfg.Fetcher,
			Submodules: cfg.Submodules,
		})
		if err != nil {
			return Pin{}, "", fmt.Errorf("%s: %w", variant.System, err)
		}
		if fetcher == "" {
			fetcher = result.Fetcher
		}
		if result.Fetcher != fetcher {
			return Pin{}, "", fmt.Errorf("%s: got fetcher %q, expected %q", variant.System, result.Fetcher, fetcher)
		}
		results[variant.System] = result
	}
	return Pin{Version: version, Variants: results, Patches: cfg.Patches}, fetcher, nil
}

// Store protects a single source against competing updates during resolution.
type Store interface {
	// CheckNew rejects unavailable names before downloading any artifacts.
	CheckNew(name string) error

	// Add inserts the declaration and first pin only if the name is still free.
	Add(name string, spec recipe.Recipe, initial Pin) error

	// Lookup returns the declaration and revision needed for SetPin.
	Lookup(name string) (Source, error)

	// SetPin must reject a change if either the recipe or previous pin changed.
	SetPin(before Source, next Pin) error

	// List yields one entry per declaration, including those without a pin.
	List() (iter.Seq[Entry], error)
}

// Pin records the fixed-output fetches and patches for one version.
type Pin struct {
	Version string

	// Variants maps Nix systems to fetch results.
	// The "default" entry supplies a source shared by all systems.
	Variants map[string]fetch.Result

	// Patches apply in order to every variant after fetching.
	Patches []string
}

// Fetcher hashes one expanded request and supplies the corresponding Nix call.
type Fetcher interface {
	Fetch(context.Context, fetch.Request) (fetch.Result, error)
}
