# readModules : Lib -> Path -> [String] -> [Path]
# Find immediate .nix files and directories with default.nix,
# skipping entry names in excluded.
lib: dir: excluded:
lib.pipe (builtins.removeAttrs (builtins.readDir dir) excluded) [
  (lib.filterAttrs (
    name: kind:
    (kind == "regular" && lib.hasSuffix ".nix" name)
    || (kind == "directory" && builtins.pathExists (lib.path.append dir "${name}/default.nix"))
  ))
  (lib.mapAttrsToList (name: _: lib.path.append dir name))
]
