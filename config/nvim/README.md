# Neovim

Neovim is configured with [Nixvim](https://nix-community.github.io/nixvim/).

## Organization

Nix files under this directory are automatically imported as native
Nixvim modules into the shared `nvim` domain.

- [plugins/](plugins/) — Plugin configuration, generally one file per plugin.
  Plugins requiring little or no configuration go in
  [common.nix](plugins/common.nix).
- [keymaps/](keymaps/) — Key mappings grouped by functionality.
  Plugin-specific mappings live alongside their plugin configuration.
- [snippets/](snippets/) — Completion snippets.

The `after/`, `ftdetect/`, `ftplugin/`, `lua/`, and `plugin/` directories
are installed as-is, preserving their paths relative to `~/.config/nvim/`.

[Pinned packages](../../README.md#pinned-packages) are available directly
as the `extpkgs` module argument, without `moduleWithSystem`.

```nix
{ extpkgs, ... }:
{
  extraPlugins = [
    (extpkgs.molokai-dark.mkVimPlugin { })
  ];

  colorscheme = "molokai-dark";
}
```

## Adding plugins without Nixvim support

Register the plugin using Nixvim's
[`mkVimPlugin`](https://github.com/nix-community/nixvim/blob/main/CONTRIBUTING.md#mkvimplugin)
or
[`mkNeovimPlugin`](https://github.com/nix-community/nixvim/blob/main/CONTRIBUTING.md#mkneovimplugin).

- **Already packaged in Nixpkgs** — Reference the existing package
  under `pkgs.vimPlugins`.
  See [go.nix](plugins/go.nix) and [common.nix](plugins/common.nix).
- **Unavailable in Nixpkgs** — Pin the source with `extpkg`
  and supply the package using `extpkgs.<name>.mkVimPlugin`.
  See [codeview.nix](plugins/codeview.nix).

Once registered, configure the plugin like any other Nixvim plugin,
including its settings and lazy-loading triggers.
