# dotfiles

My system configurations for macOS and Linux.
Managed with Nix and friends.

## Initial setup

Install [Determinate Nix](https://docs.determinate.systems/#install-determinate-nix).
On macOS, also install [Homebrew](https://brew.sh/).

1. Clone the repository:

    ```bash
    git clone https://github.com/abhinav/dotfiles ~/dotfiles
    cd ~/dotfiles
    ```

2. System setup (requires root).

    ```bash
    # macOS
    nix run .#darwin-rebuild -- switch --sudo --flake .#macos

    # Linux
    nix run .#system-manager -- switch --sudo --flake .#linux
    ```

3. User setup (in a new shell).

    ```bash
    # macOS
    home-manager switch --flake .#macos

    # Linux
    /run/system-manager/sw/bin/home-manager switch --flake .#aarch64-linux   # ARM64
    /run/system-manager/sw/bin/home-manager switch --flake .#x86_64-linux    # x86-64
    ```

## Making changes

After initial setup, use the following commands:

- Update system configuration

  ```bash
  # macOS
  darwin-rebuild switch --sudo --flake .#macos

  # Linux
  system-manager switch --sudo --flake .#linux
  ```

- Update the user configuration

  ```bash
  # macOS
  home-manager switch --flake .#macos

  # Linux
  home-manager switch --flake .#aarch64-linux   # ARM64
  home-manager switch --flake .#x86_64-linux    # x86-64
  ```

## Updating external sources

Run `direnv allow` once in the checkout, or use `nix develop`, to get `extpkg`.
Use `extpkg list` to see the declared sources and locked versions.

```bash
extpkg set betamax 0.4.2
extpkg add jq-src https://github.com/jqlang/jq jq-1.7.1
```

For a direct download, use `extpkg add --fetcher fetchurl NAME URL VERSION`.
URLs and refs support `{version}`.
Add platform variables with repeatable `--var SYSTEM.NAME=VALUE` flags.
Edit [sources.toml](packages/sources.toml) directly for more involved changes,
then run `extpkg set` with the desired version.
Commit the manifest and [lockfile](packages/sources.lock.json) together.

## License

This repository contains my personal configurations and accompanying tools
and is not likely to be useful to anyone else.

That said, to keep things simple should you find any snippet of use to you,
all code in this repository is licensed under the MIT license.
See LICENSE for the full license text.
