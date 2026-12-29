// Package fetch describes one Nix fetch, from a concrete URL to a fixed-output
// fetcher call. A request is independent of the recipe that produced it.
package fetch

// Request identifies one artifact or repository revision.
type Request struct {
	// URL is the fully expanded location to fetch.
	URL string

	// Fetcher names a Nixpkgs function. An empty name requests inference.
	Fetcher string

	// Version supplies the default revision for repository fetchers.
	Version string

	// Ref overrides the default revision when set.
	Ref string

	// Submodules overrides the fetcher's default when present.
	Submodules *bool
}

// Result is a fixed-output Nixpkgs function call.
type Result struct {
	Fetcher string

	// Args includes the content hash and fetcher-specific arguments.
	Args map[string]any
}
