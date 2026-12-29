package pin

import (
	"context"
	"fmt"

	"github.com/abhinav/dotfiles/tools/extpkg/internal/recipe"
)

// Set reapplies a source's current templates even when the version is unchanged.
func (s *Service) Set(ctx context.Context, name, version string) error {
	source, err := s.Store.Lookup(name)
	if err != nil {
		return fmt.Errorf("look up %q: %w", name, err)
	}
	locked, _, err := s.resolve(ctx, source.Recipe, version)
	if err != nil {
		return fmt.Errorf("resolve %q at %q: %w", name, version, err)
	}
	if err := s.Store.SetPin(source, locked); err != nil {
		return fmt.Errorf("save pin for %q: %w", name, err)
	}
	return nil
}

// Source is a snapshot of one named declaration.
type Source struct {
	Name   string
	Recipe recipe.Recipe

	// Revision identifies the declaration and existing pin together.
	// Only the originating store interprets it.
	Revision string
}
