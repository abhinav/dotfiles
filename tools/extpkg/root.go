package main

import (
	"context"
	"flag"
	"log"

	"github.com/abhinav/dotfiles/tools/extpkg/internal/pin"
)

type rootCmd struct {
	Log    *log.Logger   // required
	Opener serviceOpener // required
}

// Run constructs only the command selected by the first positional argument.
func (cmd *rootCmd) Run(ctx context.Context, args []string) error {
	flag := flag.NewFlagSet("extpkg", flag.ContinueOnError)
	flag.SetOutput(cmd.Log.Writer())
	flag.Usage = cmd.usage
	if err := parseFlags(flag, args); err != nil {
		return err
	}
	if flag.NArg() == 0 {
		cmd.usage()
		return errUsage
	}

	name, args := flag.Arg(0), flag.Args()[1:]
	switch name {
	case "add":
		add := addCmd{Log: cmd.Log, Opener: cmd.Opener}
		return add.Run(ctx, args)
	case "set":
		set := setCmd{Log: cmd.Log, Opener: cmd.Opener}
		return set.Run(ctx, args)
	case "list":
		list := listCmd{Log: cmd.Log, Opener: cmd.Opener}
		return list.Run(args)
	default:
		cmd.Log.Printf("extpkg: unknown command %q", name)
		cmd.usage()
		return errUsage
	}
}

func (cmd *rootCmd) usage() {
	cmd.Log.Print("Usage: extpkg <command> [options]")
	cmd.Log.Print("  add   Add a source at an exact version")
	cmd.Log.Print("  set   Lock a declared source at an exact version")
	cmd.Log.Print("  list  List declared sources and locked versions")
}

// Commands open the workspace only after parsing their flags and arguments.
type serviceOpener interface {
	Open() (*pin.Service, error)
}
