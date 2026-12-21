{ lib, pkgs, ... }:
{
  imports = [
    (import ../lazy-plugin.nix lib {
      package = pkgs.vimPlugins.rust-vim;
      ft = "rust";
    })
  ];

  globals.rustfmt_autosave = 1;
}
