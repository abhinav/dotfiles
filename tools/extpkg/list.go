package main

import (
	"fmt"
	"log"
	"strings"
	"text/tabwriter"
)

type listCmd struct {
	Log    *log.Logger   // required
	Opener serviceOpener // required
}

// Run prints declared sources and their locked versions in aligned columns.
func (cmd *listCmd) Run(args []string) error {
	flag := newCommandFlags(cmd.Log, "list", "list")
	if err := flag.parseArgs(args, 0); err != nil {
		return err
	}
	service, err := cmd.Opener.Open()
	if err != nil {
		return err
	}
	entries, err := service.List()
	if err != nil {
		return err
	}
	if len(entries) == 0 {
		return nil
	}

	var table strings.Builder
	w := tabwriter.NewWriter(&table, 0, 0, 2, ' ', 0)
	for _, entry := range entries {
		version := entry.Version
		if version == "" {
			version = "(unlocked)"
		}
		fmt.Fprintf(w, "%s\t%s\n", entry.Name, version)
	}
	if err := w.Flush(); err != nil {
		return fmt.Errorf("format source list: %w", err)
	}
	cmd.Log.Print(table.String())
	return nil
}
