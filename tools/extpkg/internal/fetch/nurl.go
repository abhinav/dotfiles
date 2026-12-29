package fetch

import (
	"context"
	"encoding/base64"
	"encoding/json/v2"
	"errors"
	"fmt"
	"io"
	"os/exec"
	"slices"
	"strings"
	"unicode"
)

// Nurl invokes nurl. Nixpkgs is the pinned Nixpkgs path supplied by the
// packaged command, and may be empty when running against a local NIX_PATH.
type Nurl struct {
	Nixpkgs string
	Stderr  io.Writer
}

// Fetch infers an omitted fetcher, then asks nurl to hash the exact URL and revision.
func (n *Nurl) Fetch(ctx context.Context, source Request) (Result, error) {
	if !safeNixString(source.URL) {
		return Result{}, errors.New("URL contains characters unsafe for nurl's Nix expressions")
	}
	fetcher, err := n.selectFetcher(ctx, source)
	if err != nil {
		return Result{}, fmt.Errorf("select fetcher: %w", err)
	}
	args, err := n.fetchArguments(fetcher, source)
	if err != nil {
		return Result{}, fmt.Errorf("prepare fetch arguments: %w", err)
	}
	result, err := n.run(ctx, args...)
	if err != nil {
		return Result{}, fmt.Errorf("hash source: %w", err)
	}
	if result.Fetcher != fetcher {
		return Result{}, fmt.Errorf("nurl returned fetcher %q for %q", result.Fetcher, fetcher)
	}
	hash, _ := result.Args["hash"].(string)
	digest, ok := strings.CutPrefix(hash, "sha256-")
	decoded, err := base64.StdEncoding.DecodeString(digest)
	if !ok || err != nil || len(decoded) != 32 {
		return Result{}, fmt.Errorf("nurl returned an invalid SHA-256 SRI hash for %s", fetcher)
	}
	return Result{Fetcher: result.Fetcher, Args: result.Args}, nil
}

// selectFetcher uses nurl's URL parser when the recipe leaves the fetcher open.
func (n *Nurl) selectFetcher(ctx context.Context, source Request) (string, error) {
	fetcher := source.Fetcher
	if fetcher == "" {
		parsed, err := n.run(ctx, "--parse", "--", source.URL)
		if err != nil {
			return "", err
		}
		fetcher = parsed.Fetcher
	}
	if fetcher == "" || strings.HasPrefix(fetcher, "builtins.") {
		return "", fmt.Errorf("expected a Nixpkgs fetcher, got %q", fetcher)
	}

	return fetcher, nil
}

func (n *Nurl) fetchArguments(fetcher string, source Request) ([]string, error) {
	args := []string{"--json", "--fetcher", fetcher}
	if n.Nixpkgs != "" {
		args = append(args, "--nixpkgs", n.Nixpkgs)
	}
	if source.Submodules != nil {
		args = append(args, fmt.Sprintf("--submodules=%t", *source.Submodules))
	}
	args = append(args, "--", source.URL)

	// nurl's direct file, archive, and patch fetchers reject a revision argument.
	revless := slices.Contains([]string{"fetchurl", "fetchzip", "fetchpatch", "fetchpatch2"}, fetcher)
	if revless {
		if source.Ref != "" || source.Submodules != nil {
			return nil, fmt.Errorf("%s takes a URL without ref or submodule options", fetcher)
		}
		return args, nil
	}

	ref := source.Ref
	if ref == "" {
		ref = source.Version
	}
	if !safeNixString(ref) {
		return nil, errors.New("ref contains characters unsafe for nurl's Nix expressions")
	}
	return append(args, ref), nil
}

// nurlResult is the response shape shared by nurl's parse and hash modes.
type nurlResult struct {
	Fetcher string         `json:"fetcher"`
	Args    map[string]any `json:"args"`
}

func (n *Nurl) run(ctx context.Context, args ...string) (nurlResult, error) {
	cmd := exec.CommandContext(ctx, "nurl", args...)
	cmd.Stderr = n.Stderr
	output, err := cmd.Output()
	if err != nil {
		if ctx.Err() != nil {
			return nurlResult{}, ctx.Err()
		}
		return nurlResult{}, fmt.Errorf("nurl %s: %w", args[0], err)
	}

	var result nurlResult
	if err := json.Unmarshal(output, &result); err != nil {
		return nurlResult{}, fmt.Errorf("decode nurl %s output: %w", args[0], err)
	}
	return result, nil
}

// Some nurl fetchers interpolate the URL and ref into Nix string literals.
// Reject the characters that could change the expression before invoking nurl.
func safeNixString(value string) bool {
	return !strings.ContainsAny(value, "\"\\") && !strings.Contains(value, "${") &&
		strings.IndexFunc(value, unicode.IsControl) < 0
}
