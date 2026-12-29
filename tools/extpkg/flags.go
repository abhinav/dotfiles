package main

import (
	"errors"
	"flag"
	"log"
)

// errUsage indicates a usage failure whose diagnostic has already been printed.
var errUsage = errors.New("invalid command usage")

type commandFlags struct {
	*flag.FlagSet

	log      *log.Logger
	synopsis string
}

func newCommandFlags(logger *log.Logger, name, synopsis string) *commandFlags {
	flag := &commandFlags{
		FlagSet:  flag.NewFlagSet(name, flag.ContinueOnError),
		log:      logger,
		synopsis: synopsis,
	}
	flag.SetOutput(logger.Writer())
	flag.Usage = flag.usage
	return flag
}

func (f *commandFlags) parseArgs(args []string, count int) error {
	if err := parseFlags(f.FlagSet, args); err != nil {
		return err
	}
	if f.NArg() != count {
		f.log.Printf("extpkg %s: expected %d positional arguments, got %d", f.Name(), count, f.NArg())
		f.Usage()
		return errUsage
	}
	return nil
}

func (f *commandFlags) usage() {
	f.log.Printf("Usage: extpkg %s", f.synopsis)
	f.PrintDefaults()
}

// The flag package already reports parsing errors. Preserve ErrHelp so the
// entry point can distinguish a help request from a usage error.
func parseFlags(set *flag.FlagSet, args []string) error {
	err := set.Parse(args)
	if err == nil || errors.Is(err, flag.ErrHelp) {
		return err
	}
	return errUsage
}
