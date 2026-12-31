# OrbStack

[OrbStack](https://orbstack.dev/) runs Linux virtual machines on macOS.
The macOS configuration provisions these machines during `darwin-rebuild switch`.

## Initial setup

Before the first system activation:

1. Install OrbStack and complete its first launch.

    ```bash
    brew install --cask orbstack
    open -a OrbStack
    ```

2. Enable Rosetta under **Settings → System**.
   This allows the Linux builder to build x86-64 packages.

3. Ensure Mac file sharing is enabled.
   Guest machines need access to the host's Nix store through `/mnt/mac/nix/store`.

There's no need to create any machines manually.

## Linux builder

The macOS configuration provisions a NixOS machine named `nix-builder`
and registers it as a remote Nix builder for `aarch64-linux` and `x86_64-linux`.

The machine uses the [Nix builder profile](../profiles/nix-builder.nix).
Both its system and Home Manager configurations are updated during
`darwin-rebuild switch` on the Mac.

To open a shell on the builder:

```bash
orb -m nix-builder
```

To exercise Linux builds from the Mac:

```bash
nix build .#packages.aarch64-linux.clip
nix build .#packages.x86_64-linux.clip
```

For uncached builds, expect to see `ssh-ng://orbstack-nix-builder`
in the build output.

## Recreating the Linux builder

The builder can be recreated from scratch with the following commands.
Any data stored inside the machine will be lost.

```bash
orbctl delete nix-builder
darwin-rebuild switch --sudo --flake .#macos
```
