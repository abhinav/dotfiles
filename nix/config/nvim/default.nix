{ lib, config, ... }:
let
  runtimeFiles = lib.concatMap lib.filesystem.listFilesRecursive [
    ./after
    ./ftdetect
    ./ftplugin
    ./lua
    ./plugin
  ];
in
{
  nixpkgs.source = config.flake.inputs.nixpkgs;
  wrapRc = false;
  extraConfigLua = builtins.readFile ./init.lua;

  # Link runtime files individually so other modules can add files in the same directories.
  extraFiles = lib.listToAttrs (
    map (
      source:
      lib.nameValuePair (lib.removePrefix "${toString ./.}/" (toString source)) {
        inherit source;
      }
    ) runtimeFiles
  );
}
