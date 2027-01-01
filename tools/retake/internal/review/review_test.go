package review_test

import (
	"bytes"
	"context"
	"errors"
	"io"
	"os"
	"strings"
	"testing"

	"github.com/abhinav/dotfiles/tools/retake/internal/lumiere"
	"github.com/abhinav/dotfiles/tools/retake/internal/review"
)

func TestService_Run(t *testing.T) {
	const plan = "Keep the cache.\n\n- Move the lookup.\n"
	tests := []struct {
		name                    string
		from, to, givePlan      string
		wantOutput, wantMessage string
	}{
		{"Standalone", "", "", plan, plan, ""},
		{"Fork", "a", "", plan, plan, ""},
		{"FreshToThread", "", "b", plan, "", plan},
		{"SameThread", "a", "a", plan, "", plan},
		{"DistinctThreads", "a", "b", plan, "", plan},
		{"NoEdits", "a", "b", "", "", ""},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			v := &viewer{plan: tt.givePlan}
			q := &queue{}
			s := review.Service{Viewer: v, Queue: q, Stderr: io.Discard}
			req := review.Request{From: tt.from, To: tt.to, Reference: "main...-"}
			var dst bytes.Buffer
			if err := s.Run(t.Context(), req, &dst); err != nil {
				t.Fatal(err)
			}
			if v.req.From != tt.from || v.req.Reference != req.Reference {
				t.Errorf("viewer received %+v", v.req)
			}
			if dst.String() != tt.wantOutput {
				t.Errorf("output = %q, want %q", dst.String(), tt.wantOutput)
			}
			if tt.wantMessage == "" {
				if q.calls != 0 {
					t.Errorf("unexpected queue calls: %d", q.calls)
				}
			} else if q.calls != 1 || q.thread != tt.to || q.message != tt.wantMessage {
				t.Errorf("delivery = %+v, want one message %q to %q", q, tt.wantMessage, tt.to)
			}
			if _, err := os.Stat(v.req.PlanPath); !errors.Is(err, os.ErrNotExist) {
				t.Errorf("plan after success: %v", err)
			}
		})
	}
}

func TestService_Run_failedReview(t *testing.T) {
	t.Setenv("TMPDIR", t.TempDir())
	v := &viewer{plan: "partial", err: errors.New("review interrupted")}
	q := &queue{}
	s := review.Service{Viewer: v, Queue: q, Stderr: io.Discard}
	var dst bytes.Buffer
	err := s.Run(t.Context(), review.Request{To: "a"}, &dst)
	if !errors.Is(err, v.err) || q.calls != 0 || dst.Len() != 0 {
		t.Fatalf("failed review returned %q, %v, queue calls %d", dst.String(), err, q.calls)
	}
}

func TestService_Run_failedDelivery(t *testing.T) {
	t.Setenv("TMPDIR", t.TempDir())
	reader, writer := io.Pipe()
	reader.Close()
	defer writer.Close()
	for _, to := range []string{"", "thread"} {
		v := &viewer{plan: "Use the revised offset."}
		q := &queue{err: io.ErrClosedPipe}
		s := review.Service{Viewer: v, Queue: q, Stderr: io.Discard}
		err := s.Run(t.Context(), review.Request{To: to}, writer)
		if !errors.Is(err, io.ErrClosedPipe) || !strings.Contains(err.Error(), v.req.PlanPath) {
			t.Fatalf("delivery to %q: %v, want error with recovery path", to, err)
		}
		plan, err := os.ReadFile(v.req.PlanPath)
		if err != nil || string(plan) != v.plan {
			t.Fatalf("recovery file = %q, %v", plan, err)
		}
	}
}

type viewer struct {
	req  lumiere.Request
	plan string
	err  error
}

func (v *viewer) Review(_ context.Context, req lumiere.Request) error {
	v.req = req
	if err := os.WriteFile(req.PlanPath, []byte(v.plan), 0o600); err != nil {
		return err
	}
	return v.err
}

type queue struct {
	calls           int
	thread, message string
	err             error
}

func (q *queue) Enqueue(_ context.Context, thread, message string) error {
	q.calls++
	q.thread, q.message = thread, message
	return q.err
}
