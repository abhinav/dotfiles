{ self, ... }:
{
  systems = [
    "aarch64-darwin"
    "aarch64-linux"
    "x86_64-linux"
  ];

  perSystem = { config, pkgs, lib, ... }: {
    formatter = pkgs.nixfmt-tree;

    checks.statix = pkgs.runCommand "statix-check" {}
    ''
      ${lib.getExe pkgs.statix} check ${self}
      touch "$out"
    '';

    # The default shell is for maintaining the dotfiles checkout.
    # Each tool contributes its own development shell through tool.nix.
    devShells.default = pkgs.mkShell {
      packages = [
        config.packages.extpkg
        pkgs.statix
      ];
    };
  };
}
