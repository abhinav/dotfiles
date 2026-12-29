package main

import (
	"context"
	"log"
)

type setCmd struct {
	Log    *log.Logger   // required
	Opener serviceOpener // required
}

// Run locks a declared source at the requested version.
func (cmd *setCmd) Run(ctx context.Context, args []string) error {
	flag := newCommandFlags(cmd.Log, "set", "set NAME VERSION")
	if err := flag.parseArgs(args, 2); err != nil {
		return err
	}
	name, version := flag.Arg(0), flag.Arg(1)

	service, err := cmd.Opener.Open()
	if err != nil {
		return err
	}
	if err := service.Set(ctx, name, version); err != nil {
		return err
	}
	cmd.Log.Printf("Locked %s at %s", name, version)
	return nil
}
