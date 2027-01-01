// Package recipe constructs immutable source declarations from CLI or manifest input.
package recipe

import (
	"errors"
	"fmt"
	"maps"
	"slices"
	"strings"
)

// Recipe retains the declaration for persistence and the parsed templates
// for each system. Construct it with New.
type Recipe struct {
	config    Config
	templates []platformTemplate
}

// Config describes the inputs to a version-independent source.
type Config struct {
	// URL is a template with {version} and optional platform placeholders.
	URL string // required

	// Ref defaults to the requested version for repository fetchers.
	Ref string

	// Fetcher is inferred from the URL when omitted.
	Fetcher string

	// Submodules overrides the fetcher's default when present.
	Submodules *bool

	// Patches are paths relative to the manifest, in application order.
	Patches []string

	// Platforms maps Nix systems to variables. An empty map means one shared source.
	Platforms map[string]Variables
}

// Variables binds template names to literal values for one system.
type Variables map[string]string

// DefaultVariant identifies a source shared by all systems.
const DefaultVariant = "default"

// New binds platform variables and checks every template before resolution.
// Only the version remains to be supplied.
func New(cfg Config) (Recipe, error) {
	if cfg.URL == "" {
		return Recipe{}, errors.New("URL is required")
	}
	systems := slices.Sorted(maps.Keys(cfg.Platforms))
	if len(systems) == 0 {
		systems = []string{DefaultVariant}
	}
	templates := make([]platformTemplate, 0, len(systems))
	for _, system := range systems {
		if len(cfg.Platforms) > 0 && (system == DefaultVariant || !identifier.MatchString(system)) {
			return Recipe{}, fmt.Errorf("invalid platform %q", system)
		}
		t, err := bindPlatform(system, cfg)
		if err != nil {
			return Recipe{}, fmt.Errorf("%s: %w", system, err)
		}
		templates = append(templates, t)
	}
	return Recipe{config: cfg.clone(), templates: templates}, nil
}

// Config returns an independent copy of the original declaration.
func (r *Recipe) Config() Config {
	return r.config.clone()
}

// WithFetcher returns a new declaration recording the inferred fetcher.
// The parsed templates are immutable and independent of fetcher selection.
func (r *Recipe) WithFetcher(fetcher string) Recipe {
	cfg := r.config
	cfg.Fetcher = fetcher
	return Recipe{config: cfg, templates: r.templates}
}

// Variant is a concrete source location for one system or DefaultVariant.
type Variant struct {
	System string
	URL    string
	Ref    string
}

// Variants renders the given version in system name order.
func (r *Recipe) Variants(version string) []Variant {
	variants := make([]Variant, 0, len(r.templates))
	for _, t := range r.templates {
		variants = append(variants, Variant{
			System: t.system,
			URL:    strings.Join(t.url, version),
			Ref:    strings.Join(t.ref, version),
		})
	}
	return variants
}

func (c *Config) clone() Config {
	cfg := *c
	if c.Submodules != nil {
		submodules := *c.Submodules
		cfg.Submodules = &submodules
	}
	cfg.Patches = slices.Clone(c.Patches)
	cfg.Platforms = maps.Clone(c.Platforms)
	for system, vars := range c.Platforms {
		cfg.Platforms[system] = maps.Clone(vars)
	}
	return cfg
}
