package main

import (
	"context"
	"errors"
	"flag"
	"fmt"
	"log"
	"strconv"
	"strings"

	"github.com/abhinav/dotfiles/tools/extpkg/internal/pin"
	"github.com/abhinav/dotfiles/tools/extpkg/internal/recipe"
)

type addCmd struct {
	Log    *log.Logger   // required
	Opener serviceOpener // required
}

// Run adds a recipe and resolves its first pin.
func (cmd *addCmd) Run(ctx context.Context, args []string) error {
	flag := newCommandFlags(cmd.Log, "add", "add [options] NAME URL VERSION")
	var opts addOptions
	flag.StringVar(&opts.Fetcher, "fetcher", "", "Nixpkgs fetcher (default inferred from the URL)")
	flag.StringVar(&opts.Ref, "ref", "", "ref template (default {version} for fetchers that take a revision)")
	flag.BoolFunc("submodules", "override the fetcher's submodule setting", opts.setSubmodules)
	flag.Var(&opts.Vars, "var", "platform variable in SYSTEM.NAME=VALUE form (repeatable)")
	if err := flag.parseArgs(args, 3); err != nil {
		return err
	}
	name, url, version := flag.Arg(0), flag.Arg(1), flag.Arg(2)
	spec, err := opts.recipe(url)
	if err != nil {
		return fmt.Errorf("parse recipe for %q: %w", name, err)
	}
	service, err := cmd.Opener.Open()
	if err != nil {
		return err
	}
	if err := service.Add(ctx, name, version, spec); err != nil {
		if errors.Is(err, pin.ErrRecipeSaved) {
			return fmt.Errorf("%w; retry with extpkg set using the same name and version", err)
		}
		return err
	}
	cmd.Log.Printf("Added %s at %s", name, version)
	return nil
}

type addOptions struct {
	Fetcher    string
	Ref        string
	Submodules *bool
	Vars       platformVars
}

// An explicit false overrides the fetcher default. Omission leaves it in effect.
func (opts *addOptions) setSubmodules(value string) error {
	enabled, err := strconv.ParseBool(value)
	if err != nil {
		return fmt.Errorf("parse submodules setting: %w", err)
	}
	opts.Submodules = &enabled
	return nil
}

func (opts *addOptions) recipe(url string) (recipe.Recipe, error) {
	platforms := make(map[string]recipe.Variables)
	for _, v := range opts.Vars {
		if platforms[v.System] == nil {
			platforms[v.System] = make(recipe.Variables)
		}
		platforms[v.System][v.Name] = v.Value
	}
	return recipe.New(recipe.Config{
		URL:        url,
		Fetcher:    opts.Fetcher,
		Ref:        opts.Ref,
		Submodules: opts.Submodules,
		Platforms:  platforms,
	})
}

type platformVars []platformVar

type platformVar struct {
	System string
	Name   string
	Value  string
}

var _ flag.Value = (*platformVars)(nil)

// Set appends one SYSTEM.NAME=VALUE binding. Values may contain equals signs.
func (vars *platformVars) Set(arg string) error {
	key, value, hasValue := strings.Cut(arg, "=")
	system, name, hasName := strings.Cut(key, ".")
	if !hasValue || !hasName || system == "" || name == "" {
		return fmt.Errorf("expected SYSTEM.NAME=VALUE, got %q", arg)
	}
	for _, v := range *vars {
		if v.System == system && v.Name == name {
			return fmt.Errorf("platform variable %q is already set", key)
		}
	}
	*vars = append(*vars, platformVar{System: system, Name: name, Value: value})
	return nil
}

// String formats the bindings for flag usage.
func (vars *platformVars) String() string {
	var args []string
	for _, v := range *vars {
		args = append(args, v.System+"."+v.Name+"="+v.Value)
	}
	return strings.Join(args, ", ")
}
