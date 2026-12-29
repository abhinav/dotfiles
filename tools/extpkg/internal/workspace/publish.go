package workspace

import (
	"bytes"
	"encoding/json/jsontext"
	"encoding/json/v2"
	"errors"
	"fmt"
	"maps"
	"os"
	"path/filepath"
	"slices"
	"syscall"

	"github.com/abhinav/dotfiles/tools/extpkg/internal/pin"
	"github.com/abhinav/dotfiles/tools/extpkg/internal/recipe"

	"github.com/pelletier/go-toml/v2"
)

// Writers hold the lock from the final read through both renames.
// Resolution runs outside the lock and can take as long as a download.
type writeLock struct {
	file *os.File
}

func (w *Workspace) lock() (*writeLock, error) {
	file, err := os.OpenFile(filepath.Join(w.root, ".extpkg.lock"), os.O_CREATE|os.O_RDWR, 0o644)
	if err != nil {
		return nil, fmt.Errorf("open workspace lock: %w", err)
	}
	if err := syscall.Flock(int(file.Fd()), syscall.LOCK_EX); err != nil {
		_ = file.Close()
		return nil, fmt.Errorf("lock workspace: %w", err)
	}
	return &writeLock{file: file}, nil
}

func (l *writeLock) release() {
	_ = l.file.Close()
}

func (w *Workspace) preparePin(files *sourceFiles, name string, next pin.Pin) (*pendingFile, error) {
	pins := maps.Clone(files.pins)
	pins[name] = encodePin(next)
	data, err := json.Marshal(pins, json.Deterministic(true), jsontext.WithIndent("  "))
	if err != nil {
		return nil, fmt.Errorf("encode source lockfile: %w", err)
	}
	locked, err := prepareFile(w.lockPath(), append(data, '\n'))
	if err != nil {
		return nil, fmt.Errorf("prepare source lockfile: %w", err)
	}
	return locked, nil
}

func (w *Workspace) appendRecipe(manifest []byte, name string, spec recipe.Recipe) error {
	added, err := toml.Marshal(map[string]recipeFile{name: encodeRecipe(spec)})
	if err != nil {
		return fmt.Errorf("encode source recipe: %w", err)
	}

	// Append only the new table, preserving the existing comments and layout.
	manifest = slices.Clip(manifest)
	if len(manifest) != 0 {
		if !bytes.HasSuffix(manifest, []byte("\n")) {
			manifest = append(manifest, '\n')
		}
		manifest = append(manifest, '\n')
	}
	file, err := prepareFile(w.manifestPath(), append(manifest, added...))
	if err != nil {
		return fmt.Errorf("prepare source manifest: %w", err)
	}
	defer file.discard()
	if err := file.publish(); err != nil {
		return fmt.Errorf("publish source manifest: %w", err)
	}
	return nil
}

// A pendingFile lives beside its destination so publication is an atomic rename.
type pendingFile struct {
	temp string
	dest string
}

func prepareFile(path string, content []byte) (*pendingFile, error) {
	info, err := os.Stat(path)
	mode := os.FileMode(0o644)
	if err == nil {
		mode = info.Mode().Perm()
	} else if !errors.Is(err, os.ErrNotExist) {
		return nil, fmt.Errorf("read destination permissions: %w", err)
	}
	file, err := os.CreateTemp(filepath.Dir(path), "."+filepath.Base(path)+".*")
	if err != nil {
		return nil, fmt.Errorf("create temporary file: %w", err)
	}
	pending := &pendingFile{temp: file.Name(), dest: path}
	_, writeErr := file.Write(content)
	if err := errors.Join(writeErr, file.Chmod(mode), file.Close()); err != nil {
		pending.discard()
		return nil, fmt.Errorf("write temporary file: %w", err)
	}
	return pending, nil
}

func (f *pendingFile) publish() error {
	return os.Rename(f.temp, f.dest)
}

func (f *pendingFile) discard() {
	_ = os.Remove(f.temp)
}
