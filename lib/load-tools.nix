# Collect tool.nix files and contributions from the selected platform's modules.
# Each contribution is a Nix module that receives pkgs and specialArgs for one
# system and can define derivations under packages, devShells, and checks.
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
{
  pkgs,
  platformModule,
  specialArgs ? { },
}:
let
  outputOption = lib.mkOption {
    type = lib.types.attrsOf lib.types.package;
    default = { };
  };

  evaluated = lib.evalModules {
    specialArgs = specialArgs // {
      inherit pkgs;
    };
    modules = [
      {
        options = {
          packages = outputOption;
          devShells = outputOption;
          checks = outputOption;
        };
      }
    ]
    ++ toolFiles
    ++ [ platformModule ];
  };
in
{
  inherit (evaluated.config) packages devShells checks;
}
