# dotfiles

My system configurations for macOS and Linux.
Managed with Nix and friends.

## Initial setup

Install [Determinate Nix](https://docs.determinate.systems/#install-determinate-nix).

On macOS, also install [Homebrew](https://brew.sh/)
and complete the [OrbStack prerequisites](modules/orbstack/README.md).

1. Clone the repository.

    ```bash
    git clone https://github.com/abhinav/dotfiles ~/dotfiles
    cd ~/dotfiles
    ```

2. System setup.

    ```bash
    # macOS
    nix run .#darwin-rebuild -- switch --sudo --flake .#macos

    # Linux
    nix run .#system-manager -- switch --sudo --flake .#linux
    ```

3. User setup. Run in a new shell from `~/dotfiles`.

    ```bash
    # macOS
    home-manager switch --flake .#macos

    # Linux
    /run/system-manager/sw/bin/home-manager switch --flake .#aarch64-linux # or
    /run/system-manager/sw/bin/home-manager switch --flake .#x86_64-linux
    ```

## Making changes

Run from the repository root.
If a change affects both configurations, apply the system configuration first.

- System configuration

    ```bash
    # macOS
    darwin-rebuild switch --sudo --flake .#macos

    # Linux
    system-manager switch --sudo --flake .#linux
    ```

- User configuration

    ```bash
    # macOS
    home-manager switch --flake .#macos

    # Linux
    home-manager switch --flake .#aarch64-linux # or
    home-manager switch --flake .#x86_64-linux
    ```

## Organization

The repository uses [flake-parts](https://flake.parts/)
with [import-tree](https://github.com/denful/import-tree)
to automatically import Nix files under [modules/](modules/)
and [tools/](tools/).

Each module can contribute to multiple configurations.
[Profiles](modules/profiles/) combine these contributions into flake outputs.

### Scopes and domains

A **domain** determines which configuration a setting contributes to.

- `system` — nix-darwin, System Manager, or NixOS
- `homeManager` — Home Manager
- `nvim` — Nixvim

A **scope** determines where a setting applies.
Scopes inherit settings from their ancestors in the following hierarchy:

```text
shared (implicit)
├── macos
└── linux
    ├── ubuntu
    └── nixos
        └── nixBuilder
```

Every scope supports every domain.
A module may specify any combination of the following fields.

```nix
{
  # Shared across all profiles.
  system = { /* ... */ };
  homeManager = { /* ... */ };
  nvim = { /* ... */ };

  macos = {
    system = { /* nix-darwin settings only */ };
    homeManager = { /* ... */ };
    nvim = { /* ... */ };
  };

  linux = { /* ... */ };
  ubuntu = { /* ... */ };
  nixos = { /* ... */ };
  nixBuilder = { /* ... */ };
}
```

Each domain accepts a native module for the corresponding configuration.

- **Adding a scope** — Add its name to `scopes` in
  [domains.nix](modules/flake/domains.nix).
  Update the scope list passed to `compose` in each applicable
  [profile](modules/profiles/).
- **Adding a domain** — Add it to `domains` in
  [domains.nix](modules/flake/domains.nix)
  and wire the composed module into its evaluator.
  It becomes available under every scope.

### Pinned packages

External sources are declared in
[sources.toml](packages/sources.toml)
and locked in [sources.lock.json](packages/sources.lock.json).
Manage these with `extpkg` (see [Maintenance](#maintenance)).

Each source is available as `extpkgs.<name>` on the platforms it supports
and provides the following fields.

| Field | Purpose |
|---|---|
| `src` | Fetched source |
| `version` | Pinned version |
| `mkReleaseBinary { ... }` | Install a prebuilt executable from a release archive |
| `mkVimPlugin { ... }` | Build a Vim or Neovim plugin |

Use `moduleWithSystem` to access `extpkgs` in system and Home Manager modules.

```nix
{ moduleWithSystem, ... }:
{
  homeManager = moduleWithSystem (
    { extpkgs, ... }: {
      home.packages = [ (extpkgs.betamax.mkReleaseBinary { }) ];
    }
  );
}
```

### Local overrides

- `~/.profile.d/local` — Login shell settings (Bash and Zsh).
- `~/.zsh/rc.d/local` — Interactive Zsh settings.
- `~/.config/git/config.d/local` — Git configuration.

## Maintenance

- Update flake inputs.

    ```bash
    nix flake update          # All inputs
    nix flake update nixpkgs  # Individual input
    ```

- Update pinned packages.

    Run `direnv allow` once in the checkout, or use `nix develop`,
    to get `extpkg`.

    ```bash
    extpkg list
    extpkg set NAME VERSION
    extpkg add NAME URL VERSION
    ```

    For more involved changes, edit [sources.toml](packages/sources.toml)
    directly and run `extpkg set` to regenerate the corresponding pin.
    Commit the manifest and [lockfile](packages/sources.lock.json) together.

- Format and check the repository.

    ```bash
    nix fmt
    nix flake check
    ```

## Further reading

- [Local tools](tools/README.md) — Adding tools and consuming them from modules.
- [Neovim](config/nvim/README.md) — Adding and configuring plugins.
- [OrbStack](modules/orbstack/README.md) — Managing virtual machines
  and the Linux build server.

## License

This repository contains my personal configurations and accompanying tools
and is not likely to be useful to anyone else.

That said, to keep things simple should you find any snippet of use to you,
all code in this repository is licensed under the MIT license.
See LICENSE for the full license text.
