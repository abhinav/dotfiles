// Package workspace stores external source recipes and pins in the dotfiles
// checkout. Writers recheck the affected source under a file lock.
package workspace

import (
	"encoding/json/v2"
	"errors"
	"fmt"
	"iter"
	"os"
	"path/filepath"

	"github.com/abhinav/dotfiles/tools/extpkg/internal/pin"
	"github.com/abhinav/dotfiles/tools/extpkg/internal/recipe"
)

// Workspace accesses the manifest and lockfile of one checkout.
type Workspace struct {
	root string
}

// Open walks up from start to find the nearest source manifest.
func Open(start string) (*Workspace, error) {
	dir, err := filepath.Abs(start)
	if err != nil {
		return nil, fmt.Errorf("resolve start directory: %w", err)
	}
	for ; ; dir = filepath.Dir(dir) {
		w := &Workspace{root: dir}
		_, err := os.Stat(w.manifestPath())
		if err == nil {
			return w, nil
		}
		if !errors.Is(err, os.ErrNotExist) {
			return nil, fmt.Errorf("find source manifest: %w", err)
		}
		if filepath.Dir(dir) == dir {
			return nil, errors.New("packages/sources.toml not found in this directory or its parents")
		}
	}
}

// List reads the source files once. Iteration over that snapshot is unordered.
func (w *Workspace) List() (iter.Seq[pin.Entry], error) {
	files, err := w.read()
	if err != nil {
		return nil, err
	}
	return files.entries, nil
}

// Lookup returns one source for a subsequent conditional SetPin.
func (w *Workspace) Lookup(name string) (pin.Source, error) {
	files, err := w.read()
	if err != nil {
		return pin.Source{}, err
	}
	entry, ok := files.recipes[name]
	if !ok {
		return pin.Source{}, errors.New("unknown source")
	}
	spec, err := entry.recipe()
	if err != nil {
		return pin.Source{}, fmt.Errorf("parse recipe: %w", err)
	}
	revision, err := files.revision(name)
	if err != nil {
		return pin.Source{}, fmt.Errorf("identify source revision: %w", err)
	}
	return pin.Source{Name: name, Recipe: spec, Revision: revision}, nil
}

// CheckNew reports a conflict before the caller spends time resolving a recipe.
func (w *Workspace) CheckNew(name string) error {
	files, err := w.read()
	if err != nil {
		return err
	}
	return files.checkNew(name)
}

// Add creates a recipe and its initial pin if the name is still available.
// An error matching pin.ErrRecipeSaved means only the recipe was published.
func (w *Workspace) Add(name string, spec recipe.Recipe, initial pin.Pin) error {
	lock, err := w.lock()
	if err != nil {
		return err
	}
	defer lock.release()

	files, err := w.read()
	if err != nil {
		return err
	}
	if err := files.checkNew(name); err != nil {
		return err
	}

	// Stage the lockfile before publishing the recipe. If the final rename
	// fails, the saved recipe lets a later set finish the operation.
	locked, err := w.preparePin(files, name, initial)
	if err != nil {
		return err
	}
	defer locked.discard()
	if err := w.appendRecipe(files.manifest, name, spec); err != nil {
		return err
	}
	if err := locked.publish(); err != nil {
		return fmt.Errorf("%w: publish source lockfile: %w", pin.ErrRecipeSaved, err)
	}
	return nil
}

// SetPin replaces a pin only if the recipe and previous pin still match before.
func (w *Workspace) SetPin(before pin.Source, next pin.Pin) error {
	lock, err := w.lock()
	if err != nil {
		return err
	}
	defer lock.release()

	files, err := w.read()
	if err != nil {
		return err
	}
	revision, err := files.revision(before.Name)
	if err != nil {
		return fmt.Errorf("identify current revision: %w", err)
	}
	if revision != before.Revision {
		return errors.New("source changed while resolving, rerun the command")
	}
	locked, err := w.preparePin(files, before.Name, next)
	if err != nil {
		return err
	}
	defer locked.discard()
	if err := locked.publish(); err != nil {
		return fmt.Errorf("publish source lockfile: %w", err)
	}
	return nil
}

func (w *Workspace) manifestPath() string {
	return filepath.Join(w.root, "packages", "sources.toml")
}

func (w *Workspace) lockPath() string {
	return filepath.Join(w.root, "packages", "sources.lock.json")
}

type sourceFiles struct {
	manifest []byte
	recipes  map[string]recipeFile
	pins     map[string]pinFile
}

func (w *Workspace) read() (*sourceFiles, error) {
	manifest, err := os.ReadFile(w.manifestPath())
	if err != nil {
		return nil, fmt.Errorf("read source manifest: %w", err)
	}
	recipes, err := decodeRecipes(manifest)
	if err != nil {
		return nil, fmt.Errorf("decode source manifest: %w", err)
	}
	data, err := os.ReadFile(w.lockPath())
	if errors.Is(err, os.ErrNotExist) {
		return &sourceFiles{manifest: manifest, recipes: recipes, pins: make(map[string]pinFile)}, nil
	}
	if err != nil {
		return nil, fmt.Errorf("read source lockfile: %w", err)
	}
	pins, err := decodePins(data)
	if err != nil {
		return nil, fmt.Errorf("decode source lockfile: %w", err)
	}
	return &sourceFiles{manifest: manifest, recipes: recipes, pins: pins}, nil
}

func (f *sourceFiles) entries(yield func(pin.Entry) bool) {
	for name := range f.recipes {
		if !yield(pin.Entry{Name: name, Version: f.pins[name].Version}) {
			return
		}
	}
}

// Compare the selected records by content. A reformat or an unrelated edit
// during a download should not invalidate the pending update.
func (f *sourceFiles) revision(name string) (string, error) {
	record := struct {
		Recipe recipeFile
		Pin    pinFile
	}{Recipe: f.recipes[name], Pin: f.pins[name]}
	data, err := json.Marshal(record, json.Deterministic(true))
	if err != nil {
		return "", err
	}
	return string(data), nil
}

func (f *sourceFiles) checkNew(name string) error {
	if _, exists := f.recipes[name]; exists {
		return errors.New("source already exists")
	}
	if _, exists := f.pins[name]; exists {
		return errors.New("source still has a lockfile entry")
	}
	return nil
}
