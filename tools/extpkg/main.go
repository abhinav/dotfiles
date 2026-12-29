// Command extpkg manages the external source pins used by the dotfiles flake.
package main

import (
	"context"
	"errors"
	"flag"
	"fmt"
	"log"
	"os"
	"os/signal"
	"syscall"

	"github.com/abhinav/dotfiles/tools/extpkg/internal/fetch"
	"github.com/abhinav/dotfiles/tools/extpkg/internal/pin"
	"github.com/abhinav/dotfiles/tools/extpkg/internal/workspace"
)

func main() {
	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	fetcher := &fetch.Nurl{
		Nixpkgs: os.Getenv("EXTPKG_NIXPKGS"),
		Stderr:  os.Stderr,
	}
	cmd := &rootCmd{
		Log:    log.New(os.Stderr, "", 0),
		Opener: &workspaceOpener{Start: ".", Fetcher: fetcher},
	}
	code := run(ctx, cmd, os.Args[1:])
	stop()
	os.Exit(code)
}

func run(ctx context.Context, cmd *rootCmd, args []string) int {
	err := cmd.Run(ctx, args)
	switch {
	case err == nil || errors.Is(err, flag.ErrHelp):
		return 0
	case errors.Is(err, errUsage):
		return 2
	default:
		cmd.Log.Printf("extpkg: %v", err)
		return 1
	}
}

// workspaceOpener defers discovery until the selected command has valid arguments.
type workspaceOpener struct {
	Start   string      // required
	Fetcher pin.Fetcher // required
}

// Open binds the pin service to the nearest enclosing workspace.
func (o *workspaceOpener) Open() (*pin.Service, error) {
	store, err := workspace.Open(o.Start)
	if err != nil {
		return nil, fmt.Errorf("open workspace: %w", err)
	}
	return &pin.Service{Store: store, Fetcher: o.Fetcher}, nil
}

var (
	_ serviceOpener = (*workspaceOpener)(nil)
	_ pin.Fetcher   = (*fetch.Nurl)(nil)
	_ pin.Store     = (*workspace.Workspace)(nil)
)
