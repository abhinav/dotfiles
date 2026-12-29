# Bind the repository helpers to one Nixpkgs library.
# Callers use this attrset without importing individual implementation files.
lib:
let
  readModules = import ./read-modules.nix lib;
  loadModules = import ./load-modules.nix { inherit lib readModules; };
  loadTools = import ./load-tools.nix lib;
  loadExtpkgs = import ./extpkgs;
  loadFlake = import ./load-flake.nix { inherit loadModules loadTools loadExtpkgs; };
in
{
  inherit
    loadFlake
    loadModules
    readModules
    loadTools
    loadExtpkgs
    ;
}
