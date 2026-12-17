# loadTools : Lib -> Path -> Pkgs -> { packages, devShells, checks }
# Add tool.nix to an immediate subdirectory of toolsDir to register a tool.
# Each tool is a Nix module that receives { pkgs, ... } for one system.
# It can define named derivations under packages, devShells, and checks.
# Omitted output sets default to empty. Definitions of the same output name
# at the same priority produce a module error that names the source files.
lib: toolsDir:
let
  toolFiles = lib.pipe (builtins.readDir toolsDir) [
    (lib.filterAttrs (_: kind: kind == "directory"))
    (lib.mapAttrsToList (name: _: lib.path.append toolsDir "${name}/tool.nix"))
    (builtins.filter builtins.pathExists)
  ];
in
pkgs:
let
  outputOption = lib.mkOption {
    type = lib.types.attrsOf lib.types.package;
    default = { };
  };

  evaluated = lib.evalModules {
    specialArgs = { inherit pkgs; };
    modules = [
      {
        options = {
          packages = outputOption;
          devShells = outputOption;
          checks = outputOption;
        };
      }
    ]
    ++ toolFiles;
  };
in
{
  inherit (evaluated.config) packages devShells checks;
}
