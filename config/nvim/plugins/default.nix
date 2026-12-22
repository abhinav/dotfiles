{ lib, ... }:
{
  plugins.lz-n.enable = true;

  # Put install-only plugins in common.nix. Configured plugins have their own
  # .nix file or a directory with default.nix for accompanying Lua files.
  imports = import ../../../lib/read-modules.nix lib ./. [ "default.nix" ];
}
