package pin

import (
	"fmt"
	"slices"
	"strings"
)

// Entry summarizes a declared source. Version is empty for an unlocked recipe.
type Entry struct {
	Name    string
	Version string
}

// List returns all declared sources in name order, including unlocked recipes.
func (s *Service) List() ([]Entry, error) {
	entries, err := s.Store.List()
	if err != nil {
		return nil, fmt.Errorf("list sources: %w", err)
	}
	return slices.SortedFunc(entries, compareNames), nil
}

func compareNames(a, b Entry) int {
	return strings.Compare(a.Name, b.Name)
}
