package pin

import (
	"context"
	"errors"
	"fmt"
	"regexp"

	"github.com/abhinav/dotfiles/tools/extpkg/internal/recipe"
)

// Add registers a source with its first complete pin. The stored declaration
// records the Nixpkgs function even when the URL determined it.
func (s *Service) Add(ctx context.Context, name, version string, spec recipe.Recipe) error {
	if !sourceName.MatchString(name) {
		return fmt.Errorf("invalid source name %q", name)
	}
	if err := s.Store.CheckNew(name); err != nil {
		return fmt.Errorf("check availability of %q: %w", name, err)
	}
	locked, fetcher, err := s.resolve(ctx, spec, version)
	if err != nil {
		return fmt.Errorf("resolve %q at %q: %w", name, version, err)
	}
	if err := s.Store.Add(name, spec.WithFetcher(fetcher), locked); err != nil {
		return fmt.Errorf("save new source %q: %w", name, err)
	}
	return nil
}

var sourceName = regexp.MustCompile(`^[a-zA-Z0-9_-]+$`)

// ErrRecipeSaved indicates that Add published a recipe without its first pin.
// Set can finish that operation.
var ErrRecipeSaved = errors.New("recipe saved without updating its pin")
