// Package lumiere runs Retake's patched diff viewer.
package lumiere

import (
	"context"
	_ "embed"
	"fmt"
	"io"
	"os/exec"
	"strings"
)

// Client runs Lumiere in the caller's terminal.
type Client struct {
	// Path is the patched Lumiere executable.
	Path string

	// Dir is the absolute path to the checkout.
	Dir string

	// Codex is the executable that hosts the review conversation.
	Codex string

	// Stdin supplies interactive input.
	Stdin io.Reader

	// Stderr receives terminal output and diagnostics.
	Stderr io.Writer
}

// Request describes a single interactive diff.
type Request struct {
	// Reference defaults to the working tree.
	Reference string

	// From is the optional parent thread ID.
	From string

	// PlanPath is where Lumiere must save the final Markdown.
	PlanPath string
}

// Review opens a fresh ephemeral session or forks the requested thread.
// It waits for submission and the final synthesis turn.
func (c *Client) Review(ctx context.Context, req Request) error {
	target := "codex:new"
	if req.From != "" {
		target = "codex:" + req.From
	}
	// Headless avoids attaching to a live pane. Read-only selects the
	// isolated app server where the patch creates the ephemeral session.
	args := []string{"diff", "--agent-host", "headless", "--agent-target", target,
		"--headless-permissions", "read-only"}
	if req.Reference != "" {
		args = append(args, "--", req.Reference)
	}
	cmd := exec.CommandContext(ctx, c.Path, args...)
	cmd.Dir = c.Dir
	// packages/patches/lumiere/002-review-submit.patch reads these variables.
	// RETAKE_CODEX selects the Codex executable for the review.
	// RETAKE_DISCUSSION supplies developer instructions once,
	// when Lumiere starts an ephemeral session or fork.
	// RETAKE_SUBMIT enables submission on quit
	// and supplies the final synthesis prompt.
	// RETAKE_PLAN names the file where Lumiere writes Markdown for Retake to read.
	// Lumiere leaves the file empty when there are no edits.
	cmd.Env = append(cmd.Environ(),
		"RETAKE_CODEX="+c.Codex,
		"RETAKE_DISCUSSION="+c.discussionInstructions(),
		"RETAKE_SUBMIT="+submissionPrompt,
		"RETAKE_PLAN="+req.PlanPath,
	)
	cmd.Stdin = c.Stdin
	// Keep terminal control sequences out of the plan, even through a pipe.
	cmd.Stdout = c.Stderr
	cmd.Stderr = c.Stderr
	if err := cmd.Run(); err != nil {
		return fmt.Errorf("run Lumiere: %w", err)
	}
	return nil
}

//go:embed discussion.md
var discussionTemplate string

//go:embed submission.md
var submissionPrompt string

func (c *Client) discussionInstructions() string {
	return strings.NewReplacer(
		"{{viewer}}", shellQuote(c.Path),
		"{{repo}}", shellQuote(c.Dir),
	).Replace(discussionTemplate)
}

func shellQuote(value string) string {
	return "'" + strings.ReplaceAll(value, "'", `'\''`) + "'"
}
