// Command retake runs an interactive diff review in the current terminal.
package main

import (
	"context"
	_ "embed"
	"errors"
	"flag"
	"fmt"
	"io"
	"os"
	"os/exec"
	"strings"

	"github.com/abhinav/dotfiles/tools/retake/internal/codex"
	"github.com/abhinav/dotfiles/tools/retake/internal/lumiere"
	"github.com/abhinav/dotfiles/tools/retake/internal/review"
)

func main() {
	err := run(os.Args[1:], os.Stdout, os.Stderr)
	if err == nil || errors.Is(err, flag.ErrHelp) {
		return
	}
	code := 1
	if errors.Is(err, errUsage) {
		code = 2
	} else {
		fmt.Fprintln(os.Stderr, "retake:", err)
		if exit, ok := errors.AsType[*exec.ExitError](err); ok && exit.ExitCode() > 0 {
			code = exit.ExitCode()
		}
	}
	os.Exit(code)
}

// Usage errors have already been reported by run or the flag parser.
var errUsage = errors.New("invalid command usage")

func run(args []string, stdout, stderr io.Writer) error {
	flag := flag.NewFlagSet("retake", flag.ContinueOnError)
	flag.SetOutput(stderr)
	flag.Usage = func() {
		fmt.Fprintln(stderr, `Usage: retake review [--from THREAD] [--to THREAD] [DIFF_REFERENCE]
       retake skill [--retake-bin PATH]

Review a diff in this terminal or print the Codex skill to stdout.`)
	}
	if err := flag.Parse(args); err != nil {
		return errors.Join(errUsage, err)
	}
	if flag.NArg() == 0 {
		flag.Usage()
		return errUsage
	}
	switch cmd := flag.Arg(0); cmd {
	case "review":
		return runReview(flag.Args()[1:], stdout, stderr)
	case "skill":
		return runSkill(flag.Args()[1:], stdout, stderr)
	default:
		fmt.Fprintf(stderr, "retake: unknown command %q\n", cmd)
		flag.Usage()
		return errUsage
	}
}

func runReview(args []string, stdout, stderr io.Writer) error {
	flag := flag.NewFlagSet("retake review", flag.ContinueOnError)
	flag.SetOutput(stderr)
	from := flag.String("from", "", "Fork this Codex thread for context (default: fresh session)")
	to := flag.String("to", "", "Queue the plan in this Codex thread (default: write to stdout)")
	flag.Usage = func() {
		fmt.Fprintln(stderr, `Usage: retake review [--from THREAD] [--to THREAD] [DIFF_REFERENCE]

Review working changes or pass a range such as main...-.
Press S in a thread or q in the diff to submit.`)
		flag.PrintDefaults()
	}
	if err := flag.Parse(args); err != nil {
		return errors.Join(errUsage, err)
	}
	if flag.NArg() > 1 {
		flag.Usage()
		return errUsage
	}

	dir, err := os.Getwd()
	if err != nil {
		return fmt.Errorf("locate checkout: %w", err)
	}
	viewer, err := exec.LookPath("lumiere")
	if err != nil {
		return err
	}
	agent, err := exec.LookPath("codex")
	if err != nil {
		return err
	}
	codexClient := codex.NewClient(agent)
	defer codexClient.Close()

	service := review.Service{
		Viewer: &lumiere.Client{
			Path: viewer, Dir: dir, Codex: agent,
			Stdin: os.Stdin, Stderr: stderr,
		},
		Queue:  codexClient,
		Stderr: stderr,
	}
	return service.Run(context.Background(), review.Request{
		From: *from, To: *to, Reference: flag.Arg(0),
	}, stdout)
}

//go:embed internal/skill/SKILL.md
var skill string

func runSkill(args []string, stdout, stderr io.Writer) error {
	flag := flag.NewFlagSet("retake skill", flag.ContinueOnError)
	flag.SetOutput(stderr)
	bin := flag.String("retake-bin", "retake", "Executable `PATH` to use in the skill")
	flag.Usage = func() {
		fmt.Fprintln(stderr, "Usage: retake skill [--retake-bin PATH]")
		flag.PrintDefaults()
	}
	if err := flag.Parse(args); err != nil {
		return errors.Join(errUsage, err)
	}
	if flag.NArg() != 0 {
		flag.Usage()
		return errUsage
	}

	command := *bin
	if command != "retake" {
		command = "'" + strings.ReplaceAll(command, "'", `'\''`) + "'"
	}
	_, err := io.WriteString(stdout, strings.ReplaceAll(skill, "{{retake}}", command))
	return err
}
