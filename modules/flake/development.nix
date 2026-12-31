{
  systems = [
    "aarch64-darwin"
    "aarch64-linux"
    "x86_64-linux"
  ];

  perSystem = { config, pkgs, ... }: {
    formatter = pkgs.nixfmt-tree;

    # The default shell is for maintaining the dotfiles checkout.
    # Each tool contributes its own development shell through tool.nix.
    devShells.default = pkgs.mkShell {
      packages = [
        config.packages.extpkg
        pkgs.nurl
      ];
    };
  };
}
