package main

import (
	"bytes"
	"errors"
	"flag"
	"os/exec"
	"strings"
	"testing"
)

func TestUsage(t *testing.T) {
	tests := []struct {
		name string
		give []string
		want error
	}{
		{"Help", []string{"-h"}, flag.ErrHelp},
		{"SkillHelp", []string{"skill", "-h"}, flag.ErrHelp},
		{"MissingBin", []string{"skill", "--retake-bin"}, errUsage},
		{"ReviewHelp", []string{"review", "-h"}, flag.ErrHelp},
		{"MissingCommand", nil, errUsage},
		{"ExtraSkillArgument", []string{"skill", "a"}, errUsage},
		{"UnknownCommand", []string{"other"}, errUsage},
		{"ExtraReference", []string{"review", "a", "b"}, errUsage},
		{"UnknownFlag", []string{"review", "--unknown"}, errUsage},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			var stdout, stderr bytes.Buffer
			err := run(tt.give, &stdout, &stderr)
			if !errors.Is(err, tt.want) || stdout.Len() != 0 || strings.Count(stderr.String(), "Usage:") != 1 {
				t.Fatalf("error = %v, stdout = %q, stderr = %q", err, &stdout, &stderr)
			}
		})
	}
}

func TestSkill(t *testing.T) {
	t.Setenv("PATH", "")
	var stdout, stderr bytes.Buffer
	if err := run([]string{"skill"}, &stdout, &stderr); err != nil {
		t.Fatal(err)
	}
	const want = `retake review --from "$CODEX_THREAD_ID" --to "$CODEX_THREAD_ID"`
	if strings.Count(stdout.String(), want) != 3 || stderr.Len() != 0 {
		t.Fatalf("stdout = %q, stderr = %q", &stdout, &stderr)
	}
}

func TestSkill_binPath(t *testing.T) {
	const bin = "/tmp/Reviewer's tools/$bin"
	var stdout, stderr bytes.Buffer
	if err := run([]string{"skill", "--retake-bin", bin}, &stdout, &stderr); err != nil {
		t.Fatal(err)
	}
	// Let the shell check that each example passes one literal executable.
	var commands int
	for line := range strings.SplitSeq(stdout.String(), "\n") {
		path, _, ok := strings.Cut(line, " review --from ")
		if !ok {
			continue
		}
		commands++
		got, err := exec.CommandContext(t.Context(), "/bin/sh", "-c", "printf '%s\\n' "+path).Output()
		if err != nil || string(got) != bin+"\n" {
			t.Errorf("executable in %q = %q, %v", line, got, err)
		}
	}
	if commands != 3 {
		t.Errorf("found %d review examples, want 3", commands)
	}
}
