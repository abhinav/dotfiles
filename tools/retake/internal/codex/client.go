// Package codex queues user messages through the Codex app server.
package codex

import (
	"context"
	"encoding/json/jsontext"
	"encoding/json/v2"
	"errors"
	"fmt"
	"io"
	"os/exec"
	"sync"
	"time"
	"uuid"
)

// Client shares one Codex app server across submissions.
type Client struct {
	path string // required

	// The first Enqueue publishes either the running server or its startup error.
	once     sync.Once
	server   *appServer
	startErr error
}

// NewClient selects the Codex executable. The first Enqueue starts the server.
func NewClient(path string) *Client {
	return &Client{path: path}
}

// Enqueue returns once Codex accepts the message. Cancellation stops the
// caller's wait, but a message already sent may still reach the queue.
func (c *Client) Enqueue(ctx context.Context, threadID, message string) error {
	ctx, cancel := context.WithTimeout(ctx, 30*time.Second)
	defer cancel()

	if err := ctx.Err(); err != nil {
		return err
	}
	c.once.Do(func() {
		c.server, c.startErr = startServer(c.path)
	})
	if c.startErr != nil {
		return c.startErr
	}
	req := enqueueRequest{
		ctx:      ctx,
		threadID: threadID,
		message:  message,
		result:   make(chan error, 1),
	}
	select {
	case c.server.requests <- req:
	case <-ctx.Done():
		return ctx.Err()
	}
	select {
	case err := <-req.result:
		return err
	case <-ctx.Done():
		return ctx.Err()
	}
}

// Close shuts down the server and waits for it to exit.
// Call Close after the last Enqueue, even if initialization failed.
func (c *Client) Close() {
	if c.server == nil {
		return
	}
	s := c.server
	s.cancel()
	s.workers.Wait()
	s.cmd.Wait()
}

// appServer runs two workers for the lifetime of one Codex process.
// The request worker serializes writes and matches replies by ID.
// The reader keeps decoding stdout across request cancellations,
// so the next call can skip a late reply from an earlier one.
type appServer struct {
	cmd *exec.Cmd

	// Canceling the server stops both workers and closes Codex's stdin.
	cancel context.CancelFunc

	// Enqueue hands off a request only when the worker can handle it.
	requests chan enqueueRequest

	// Close joins both workers before cmd.Wait closes the stdout pipe.
	workers sync.WaitGroup
}

type enqueueRequest struct {
	ctx      context.Context
	threadID string
	message  string

	// One buffered result lets the worker finish after the caller times out,
	// even if it was blocked writing to Codex when the deadline passed.
	result chan error
}

func startServer(path string) (*appServer, error) {
	ctx, cancel := context.WithCancel(context.Background())
	cmd := exec.CommandContext(ctx, path, "app-server", "--stdio")
	in, err := cmd.StdinPipe()
	if err != nil {
		cancel()
		return nil, fmt.Errorf("open app-server input: %w", err)
	}
	out, err := cmd.StdoutPipe()
	if err != nil {
		cancel()
		in.Close()
		return nil, fmt.Errorf("open app-server output: %w", err)
	}

	// Give Codex time to exit on EOF before os/exec kills it.
	cmd.Cancel = in.Close
	cmd.WaitDelay = 3 * time.Second
	if err := cmd.Start(); err != nil {
		cancel()
		return nil, fmt.Errorf("start Codex app server: %w", err)
	}

	s := &appServer{
		cmd:      cmd,
		cancel:   cancel,
		requests: make(chan enqueueRequest),
	}
	replies := make(chan readResult)
	s.workers.Go(func() { readReplies(ctx, out, replies) })
	s.workers.Go(func() {
		w := requestWorker{in: jsontext.NewEncoder(in), replies: replies}
		w.serve(ctx, s.requests)
	})
	return s, nil
}

type readResult struct {
	response response
	err      error
}

func readReplies(ctx context.Context, out io.Reader, replies chan<- readResult) {
	defer close(replies)
	dec := jsontext.NewDecoder(out)
	for {
		var r readResult
		r.err = json.UnmarshalDecode(dec, &r.response)
		select {
		case replies <- r:
		case <-ctx.Done():
			return
		}
		if r.err != nil {
			return
		}
	}
}

// Only the request worker writes to stdin and assigns request IDs.
type requestWorker struct {
	in        *jsontext.Encoder
	requestID int64
	replies   <-chan readResult
}

func (w *requestWorker) serve(ctx context.Context, requests <-chan enqueueRequest) {
	// Initialization belongs to the server, even if the first caller leaves.
	initCtx, cancel := context.WithTimeout(ctx, 30*time.Second)
	initErr := w.initialize(initCtx)
	cancel()
	for {
		select {
		case <-ctx.Done():
			return
		case req := <-requests:
			err := initErr
			if err == nil {
				err = w.enqueue(req.ctx, req.threadID, req.message)
			}
			req.result <- err
		}
	}
}

func (w *requestWorker) initialize(ctx context.Context) error {
	// thread/queue/add is experimental in Codex 0.180.
	_, err := w.call(ctx, "initialize", map[string]any{
		"clientInfo":   map[string]string{"name": "retake", "version": "0.1.0"},
		"capabilities": map[string]bool{"experimentalApi": true},
	})
	if err != nil {
		return err
	}
	if err := json.MarshalEncode(w.in, map[string]any{"method": "initialized"}); err != nil {
		return fmt.Errorf("send initialized notification: %w", err)
	}
	return nil
}

func (w *requestWorker) enqueue(ctx context.Context, threadID, message string) error {
	reply, err := w.call(ctx, "thread/queue/add", map[string]any{
		"threadId":            threadID,
		"clientUserMessageId": uuid.New().String(),
		"input": []map[string]any{
			{"type": "text", "text": message, "text_elements": []string{}},
		},
	})
	if err != nil {
		return err
	}
	if reply.Result.QueuedSubmission.ID == "" {
		return errors.New("Codex returned no queued submission ID")
	}
	return nil
}

type response struct {
	ID    int64 `json:"id"`
	Error *struct {
		Message string `json:"message"`
	} `json:"error"`
	Result struct {
		QueuedSubmission struct {
			ID string `json:"id"`
		} `json:"queuedSubmission"`
	} `json:"result"`
}

func (w *requestWorker) call(ctx context.Context, method string, params map[string]any) (response, error) {
	w.requestID++
	req := map[string]any{"id": w.requestID, "method": method, "params": params}
	if err := json.MarshalEncode(w.in, req); err != nil {
		return response{}, fmt.Errorf("send %s: %w", method, err)
	}
	for {
		select {
		case <-ctx.Done():
			return response{}, ctx.Err()
		case r, ok := <-w.replies:
			if !ok {
				r.err = io.EOF
			}
			if r.err != nil {
				return response{}, fmt.Errorf("read %s response: %w", method, r.err)
			}
			// Ignore notifications and replies to canceled requests.
			if r.response.ID != w.requestID {
				continue
			}
			if r.response.Error != nil {
				return response{}, fmt.Errorf("%s: %s", method, r.response.Error.Message)
			}
			return r.response, nil
		}
	}
}
