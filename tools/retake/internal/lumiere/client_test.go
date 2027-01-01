package lumiere_test

import (
	"bytes"
	"fmt"
	"os"
	"path/filepath"
	"strings"
	"testing"

	"github.com/abhinav/dotfiles/tools/retake/internal/lumiere"
)

func TestMain(m *testing.M) {
	if filepath.Base(os.Args[0]) == "test-lumiere" {
		os.Exit(runLumiere())
	}
	m.Run()
}

func TestClient_Review(t *testing.T) {
	t.Setenv("CODEX_THREAD_ID", "ambient")
	dir := filepath.Join(t.TempDir(), "reviewer's checkout")
	if err := os.Mkdir(dir, 0o700); err != nil {
		t.Fatal(err)
	}
	exe, err := os.Executable()
	if err != nil {
		t.Fatal(err)
	}
	path := filepath.Join(dir, "test-lumiere")
	if err := os.Symlink(exe, path); err != nil {
		t.Fatal(err)
	}
	for _, tt := range []struct {
		name, from, ref, want string
	}{
		{"Fresh", "", "", "codex:new"},
		{"Fork", "parent", "main...-", "codex:parent"},
	} {
		t.Run(tt.name, func(t *testing.T) {
			var stderr bytes.Buffer
			c := lumiere.Client{Path: path, Dir: dir, Codex: "/bin/codex", Stderr: &stderr}
			req := lumiere.Request{From: tt.from, Reference: tt.ref, PlanPath: filepath.Join(t.TempDir(), "plan")}
			if err := c.Review(t.Context(), req); err != nil {
				t.Fatalf("%v: %s", err, &stderr)
			}
			if stderr.String() != "viewer output\nviewer diagnostics\n" {
				t.Errorf("stderr = %q", &stderr)
			}
			got, err := os.ReadFile(req.PlanPath)
			if err != nil || !strings.Contains(string(got), "--agent-target "+tt.want) ||
				(tt.ref != "" && !strings.HasSuffix(string(got), "-- "+tt.ref)) {
				t.Fatalf("viewer saw %q, %v, want %q", got, err, tt.want)
			}
		})
	}
}

func runLumiere() int {
	if os.Getenv("RETAKE_CODEX") != "/bin/codex" || os.Getenv("RETAKE_SUBMIT") == "" ||
		!strings.Contains(os.Getenv("RETAKE_DISCUSSION"), `reviewer'\''s checkout`) {
		fmt.Fprintln(os.Stderr, "missing review instructions or unquoted checkout")
		return 1
	}
	args := strings.Join(os.Args[1:], " ")
	fmt.Println("viewer output")
	fmt.Fprintln(os.Stderr, "viewer diagnostics")
	if err := os.WriteFile(os.Getenv("RETAKE_PLAN"), []byte(args), 0o600); err != nil {
		fmt.Fprintln(os.Stderr, err)
		return 1
	}
	return 0
}
