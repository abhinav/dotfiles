# Load .nix files and directories with default.nix from modules/ and the selected platform.
# Each entry may contribute a system module, a home module, or both.
# Merge each contribution here and evaluate it in the receiving configuration.
lib: platform:
let
  root = ../modules;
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
        }
      ]
      ++ moduleFiles;
    }).config;
in
{
  inherit (mergedModules) system home;
}
