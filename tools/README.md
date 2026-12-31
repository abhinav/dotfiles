# Local tools

Each tool lives in its own directory under `tools/`,
alongside its source code and build configuration.

## Adding a tool

Create `tools/<name>/tool.nix` as a [flake-parts](https://flake.parts/)
module. It is imported automatically.

Use `perSystem` to contribute one or more of the following outputs:

- `packages.<name>` — The compiled tool.
- `devShells.<name>` — The development environment for the tool.
- `checks.<name>` — The build with tests enabled.

Keep build dependencies in the derivation and development shell.
Where possible, defer tests to `checks` so they don't run during activation.

A tool may contribute multiple packages.
See [clip](clip/tool.nix) for a single-package example
and [tmux-tools](tmux-tools/tool.nix) for multiple packages.

## Using a tool from a module

Use `moduleWithSystem` to access local packages through `self'.packages`.

```nix
{ moduleWithSystem, ... }:
{
  homeManager = moduleWithSystem (
    { self', ... }: {
      home.packages = [ self'.packages.tmux-tools ];
    }
  );
}
```

For tools that don't need to be on `PATH`,
reference the executable directly in the generated configuration.

```nix
lib.getExe self'.packages.clip
```

For packages containing multiple executables, specify the executable name.

```nix
lib.getExe' self'.packages.tmux-tools "tmux-smart-attach"
```

See [tig.nix](../modules/tig.nix) and [ghostty.nix](../modules/ghostty.nix)
for examples.
