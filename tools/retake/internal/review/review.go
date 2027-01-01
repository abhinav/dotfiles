// Package review coordinates an interactive review and delivery of its plan.
package review

import (
	"context"
	"fmt"
	"io"
	"os"
	"path/filepath"
	"strings"

	"github.com/abhinav/dotfiles/tools/retake/internal/codex"
	"github.com/abhinav/dotfiles/tools/retake/internal/lumiere"
)

// Service runs one independent review per call.
type Service struct {
	// Viewer hosts the discussion and writes the submitted plan.
	Viewer Viewer

	// Queue accepts messages for destination threads.
	Queue Queue

	// Stderr receives delivery and cleanup diagnostics.
	Stderr io.Writer
}

// Viewer returns successfully once the plan has been saved.
type Viewer interface {
	Review(context.Context, lumiere.Request) error
}

// Queue accepts a message without waiting for the recipient to act on it.
type Queue interface {
	Enqueue(ctx context.Context, threadID, message string) error
}

var (
	_ Viewer = (*lumiere.Client)(nil)
	_ Queue  = (*codex.Client)(nil)
)

// Request selects the diff, discussion context and destination independently.
type Request struct {
	// Reference selects working changes when empty.
	Reference string

	// From identifies a thread to fork. Empty starts a fresh review.
	From string

	// To selects a recipient. Empty sends the plan to the caller.
	To string
}

// Run delivers a submitted plan to req.To or, if unset, to dst.
// Failed delivery leaves the plan on disk for recovery.
func (s *Service) Run(ctx context.Context, req Request, dst io.Writer) error {
	dir, err := os.MkdirTemp("", "retake-*")
	if err != nil {
		return fmt.Errorf("create review directory: %w", err)
	}
	plan := filepath.Join(dir, "PLANNED_CHANGES.md")
	err = s.Viewer.Review(ctx, lumiere.Request{
		Reference: req.Reference,
		From:      req.From,
		PlanPath:  plan,
	})
	if err != nil {
		// The viewer has exited. Remove an empty directory, keeping any partial plan.
		if os.Remove(dir) != nil {
			fmt.Fprintln(s.Stderr, "Review files retained in", dir)
		}
		return err
	}
	if err := s.deliver(ctx, plan, req.To, dst); err != nil {
		return fmt.Errorf("deliver plan from %q: %w", plan, err)
	}
	if err := os.RemoveAll(dir); err != nil {
		fmt.Fprintln(s.Stderr, "retake: clean up review:", err)
	}
	return nil
}

func (s *Service) deliver(ctx context.Context, path, to string, dst io.Writer) error {
	data, err := os.ReadFile(path)
	if err != nil {
		return err
	}
	if to == "" {
		_, err = dst.Write(data)
		return err
	}

	message := string(data)
	if strings.TrimSpace(message) == "" {
		return nil
	}
	if err := s.Queue.Enqueue(ctx, to, message); err != nil {
		return fmt.Errorf("queue in thread %q: %w", to, err)
	}
	fmt.Fprintln(s.Stderr, "Queued review in Codex thread", to)
	return nil
}
