# Load .nix files and directories with default.nix from the supplied module root
# and its selected platform subdirectory.
# Each entry may contribute modules for the system, home, and platform tools.
# Merge each contribution here and evaluate it in the receiving configuration.
lib: root: platform:
let
  platformDir = lib.path.append root platform;

  # Platform directories are loaded only when selected.
  moduleFiles =
    readModules root [
      "linux"
      "macos"
    ]
    ++ lib.optionals (builtins.pathExists platformDir) (readModules platformDir [ ]);

  readModules = import ./read-modules.nix lib;

  moduleOption =
    description:
    lib.mkOption {
      type = lib.types.deferredModule;
      default = { };
      inherit description;
    };

  mergedModules =
    (lib.evalModules {
      modules = [
        {
          options.system = moduleOption ''
            Module to import into nix-darwin or System Manager
            for the selected platform.
          '';
          options.home = moduleOption ''
            Module to import into the selected platform's standalone
            Home Manager configuration.
          '';
          options.tools = moduleOption ''
            Module contributing packages, dev shells, or checks for the selected platform.
          '';
        }
      ]
      ++ moduleFiles;
    }).config;
in
{
  inherit (mergedModules) system home tools;
}
