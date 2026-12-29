# Usage:
#
# 1. Install Determinate Nix
#    (https://docs.determinate.systems/#install-determinate-nix).
#    On Linux you can also use standard Nix (https://nixos.org/download).
#    For standard Nix, add `experimental-features = nix-command flakes`
#    to nix.conf.
# 2. Activate from the repository root:
#    (macOS) system setup:
#      nix run .#darwin-rebuild -- switch --sudo --flake .#macos
#    (Linux with systemd and multi-user Nix) system setup:
#      nix run .#system-manager -- switch --sudo --flake .#linux
# 3. Open a fresh shell after the system switch, then activate Home Manager:
#      home-manager switch --flake .#macos
#      home-manager switch --flake .#aarch64-linux   # ARM64 Linux
#      home-manager switch --flake .#x86_64-linux   # x86_64 Linux

{
  description = "Home configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    determinate.url = "https://flakehub.com/f/DeterminateSystems/determinate/3";

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    system-manager = {
      url = "github:numtide/system-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs:
    let
      lib = import ./lib inputs.nixpkgs.lib;
    in
    lib.loadFlake {
      inherit inputs;
      identity = import ./profiles/identity.nix;
      platforms = {
        aarch64-darwin = "macos";
        aarch64-linux = "linux";
        x86_64-linux = "linux";
      };
      profiles = [
        ./profiles/development.nix
        ./profiles/system/macos.nix
        ./profiles/system/ubuntu.nix
        ./profiles/system/nix-builder.nix
      ];
      formatter = pkgs: pkgs.nixfmt-tree;
    };
}
