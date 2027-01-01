package codex

import (
	"bytes"
	"context"
	"encoding/json/jsontext"
	"encoding/json/v2"
	"errors"
	"fmt"
	"io"
	"os"
	"path/filepath"
	"strings"
	"sync"
	"testing"
	"time"
)

func TestMain(m *testing.M) {
	if filepath.Base(os.Args[0]) == "test-codex" {
		os.Exit(runCodex())
	}
	m.Run()
}

func TestRequestWorker_enqueue(t *testing.T) {
	const responses = `{"id":1,"result":{}}
{"method":"account/updated","params":{}}
{"id":2,"result":{"queuedSubmission":{"id":"queued"}}}
`
	var requests bytes.Buffer
	worker := testWorker(t, &requests, responses)
	plan := strings.Repeat("A large plan with quotes \" and newlines.\n", 30000)
	if err := worker.initialize(t.Context()); err != nil {
		t.Fatal(err)
	}
	if err := worker.enqueue(t.Context(), "destination", plan); err != nil {
		t.Fatal(err)
	}

	dec := jsontext.NewDecoder(&requests)
	for _, method := range []string{"initialize", "initialized", "thread/queue/add"} {
		var req struct {
			Method string `json:"method"`
			Params struct {
				Thread string `json:"threadId"`
				Input  []struct {
					Text string `json:"text"`
				} `json:"input"`
			} `json:"params"`
		}
		if err := json.UnmarshalDecode(dec, &req); err != nil {
			t.Fatal(err)
		}
		if req.Method != method {
			t.Fatalf("method = %q, want %q", req.Method, method)
		}
		if method == "thread/queue/add" {
			if req.Params.Thread != "destination" || len(req.Params.Input) != 1 || req.Params.Input[0].Text != plan {
				t.Fatal("expected one verbatim message to the destination thread")
			}
		}
	}
}

func TestRequestWorker_enqueue_missingAcknowledgment(t *testing.T) {
	const initialized = `{"id":1,"result":{}}` + "\n"
	tests := []struct {
		name string
		give string
		want string
	}{
		{"EOF", "", "read thread/queue/add response: EOF"},
		{"InvalidJSON", "!", "invalid character"},
		{"Rejected", `{"id":2,"error":{"message":"unknown thread"}}`, "unknown thread"},
		{"MissingID", `{"id":2,"result":{}}`, "no queued submission ID"},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			worker := testWorker(t, io.Discard, initialized+tt.give)
			if err := worker.initialize(t.Context()); err != nil {
				t.Fatal(err)
			}
			err := worker.enqueue(t.Context(), "destination", "Move the lookup.")
			if err == nil || !strings.Contains(err.Error(), tt.want) {
				t.Fatalf("enqueue = %v, want %q", err, tt.want)
			}
		})
	}
}

func TestClient_lifecycle(t *testing.T) {
	client, log := testClient(t)
	if _, err := os.Stat(log); !errors.Is(err, os.ErrNotExist) {
		t.Fatalf("server started before Enqueue: %v", err)
	}

	ctx, cancel := context.WithCancel(t.Context())
	defer cancel()
	if err := client.Enqueue(ctx, "a", "first"); err != nil {
		t.Fatal(err)
	}
	cancel()
	if err := client.Enqueue(t.Context(), "b", "second"); err != nil {
		t.Fatal(err)
	}
	client.Close()
	checkLog(t, log, "start\n1 initialize\n0 initialized\n2 first\n3 second\nEOF\n")
	if !client.server.cmd.ProcessState.Success() {
		t.Fatal("app server did not exit cleanly")
	}
}

func TestClient_unused(t *testing.T) {
	client, log := testClient(t)
	client.Close()
	if _, err := os.Stat(log); !errors.Is(err, os.ErrNotExist) {
		t.Fatalf("unexpected server log: %v", err)
	}
}

func TestClient_initError(t *testing.T) {
	t.Setenv("TEST_CODEX_INIT_ERROR", "1")
	client, log := testClient(t)
	for range 2 {
		err := client.Enqueue(t.Context(), "a", "ignored")
		if err == nil || !strings.Contains(err.Error(), "initialization refused") {
			t.Fatalf("Enqueue = %v, want initialization error", err)
		}
	}
	client.Close()
	checkLog(t, log, "start\n1 initialize\nEOF\n")
}

func TestClient_concurrent(t *testing.T) {
	client, _ := testClient(t)
	defer client.Close()
	var wg sync.WaitGroup
	for i := range 10 {
		wg.Go(func() {
			msg := fmt.Sprintf("reject-%d", i)
			err := client.Enqueue(t.Context(), "a", msg)
			if err == nil || !strings.HasSuffix(err.Error(), msg) {
				t.Errorf("Enqueue(%q) received %v", msg, err)
			}
		})
	}
	wg.Wait()
}

func TestClient_Enqueue_lateReply(t *testing.T) {
	client, log := testClient(t)
	t.Cleanup(client.Close)
	if err := client.Enqueue(t.Context(), "a", "first"); err != nil {
		t.Fatal(err)
	}
	ctx, cancel := context.WithTimeout(t.Context(), 200*time.Millisecond)
	defer cancel()
	if err := client.Enqueue(ctx, "a", "no-reply"); !errors.Is(err, context.DeadlineExceeded) {
		t.Fatalf("Enqueue = %v, want deadline exceeded", err)
	}
	ctx, cancel = context.WithTimeout(t.Context(), 2*time.Second)
	defer cancel()
	if err := client.Enqueue(ctx, "a", "next"); err != nil {
		t.Fatalf("after timeout: %v", err)
	}
	checkLog(t, log, "start\n1 initialize\n0 initialized\n2 first\n3 no-reply\n4 next\n")
}

func TestClient_Close_blockedWrite(t *testing.T) {
	client, log := testClient(t)
	if err := client.Enqueue(t.Context(), "a", "stop-reading"); err != nil {
		client.Close()
		t.Fatal(err)
	}

	// The server reads just one byte of a message larger than the pipe.
	ctx, cancel := context.WithTimeout(t.Context(), time.Second)
	t.Cleanup(cancel)
	err := client.Enqueue(ctx, "a", strings.Repeat("x", 4<<20))
	if !errors.Is(err, context.DeadlineExceeded) {
		t.Errorf("Enqueue = %v, want deadline exceeded", err)
	}

	client.Close()
	checkLog(t, log, "start\n1 initialize\n0 initialized\n2 stop-reading\npartial request\n")
	if state := client.server.cmd.ProcessState; state == nil || state.Exited() {
		t.Fatalf("expected a forcibly terminated server, got %v", state)
	}
}

func testWorker(t *testing.T, in io.Writer, responses string) *requestWorker {
	t.Helper()
	replies := make(chan readResult)
	var reader sync.WaitGroup
	reader.Go(func() { readReplies(t.Context(), strings.NewReader(responses), replies) })
	t.Cleanup(reader.Wait)
	return &requestWorker{in: jsontext.NewEncoder(in), replies: replies}
}

func testClient(t *testing.T) (*Client, string) {
	t.Helper()
	dir := t.TempDir()
	log := filepath.Join(dir, "calls")
	t.Setenv("TEST_CODEX_LOG", log)
	exe, err := os.Executable()
	if err != nil {
		t.Fatal(err)
	}
	path := filepath.Join(dir, "test-codex")
	if err := os.Symlink(exe, path); err != nil {
		t.Fatal(err)
	}
	return NewClient(path), log
}

func checkLog(t *testing.T, path, want string) {
	t.Helper()
	got, err := os.ReadFile(path)
	if err != nil || string(got) != want {
		t.Fatalf("server log = %q, %v, want %q", got, err, want)
	}
}

func runCodex() int {
	f, err := os.OpenFile(os.Getenv("TEST_CODEX_LOG"), os.O_CREATE|os.O_APPEND|os.O_WRONLY, 0o600)
	if err != nil {
		return 1
	}
	defer f.Close()
	fmt.Fprintln(f, "start")
	dec := jsontext.NewDecoder(os.Stdin)
	for {
		var req struct {
			ID     int64  `json:"id"`
			Method string `json:"method"`
			Params struct {
				Input []struct {
					Text string `json:"text"`
				} `json:"input"`
			} `json:"params"`
		}
		if err := json.UnmarshalDecode(dec, &req); err == io.EOF {
			fmt.Fprintln(f, "EOF")
			return 0
		} else if err != nil {
			return 1
		}
		switch req.Method {
		case "initialize":
			fmt.Fprintln(f, req.ID, req.Method)
			if os.Getenv("TEST_CODEX_INIT_ERROR") != "" {
				fmt.Printf(`{"id":%d,"error":{"message":"initialization refused"}}`+"\n", req.ID)
				continue
			}
			fmt.Printf(`{"id":%d,"result":{}}`+"\n", req.ID)
		case "initialized":
			fmt.Fprintln(f, req.ID, req.Method)
		case "thread/queue/add":
			msg := req.Params.Input[0].Text
			fmt.Fprintln(f, req.ID, msg)
			if msg == "no-reply" {
				continue
			}
			// Deliver the previous request's ID before the matching reply.
			fmt.Printf(`{"id":%d,"error":{"message":"stale"}}`+"\n", req.ID-1)
			if strings.HasPrefix(msg, "reject-") {
				fmt.Printf(`{"id":%d,"error":{"message":%q}}`+"\n", req.ID, msg)
				continue
			}
			fmt.Printf(`{"id":%d,"result":{"queuedSubmission":{"id":"ok"}}}`+"\n", req.ID)
			if msg == "stop-reading" {
				if _, err := os.Stdin.Read(make([]byte, 1)); err != nil {
					return 1
				}
				fmt.Fprintln(f, "partial request")
				// Simulate a server that ignores EOF and outlives the grace period.
				time.Sleep(15 * time.Second)
				return 1
			}
		default:
			return 1
		}
	}
}
