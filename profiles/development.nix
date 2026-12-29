# The default shell is for maintaining the dotfiles checkout.
# Each tool contributes its own development shell through tool.nix.
{
  inputs,
  lib,
  platforms,
  ...
}:
{
  devShells = lib.mapAttrs (
    system: _:
    let
      pkgs = inputs.nixpkgs.legacyPackages.${system};
    in
    {
      default = pkgs.mkShell {
        packages = [
          inputs.self.packages.${system}.extpkg
          pkgs.nurl
        ];
      };
    }
  ) platforms;
}
