{
  config,
  compose,
  inputs,
  lib,
  mkHome,
  moduleWithSystem,
  ...
}:
let
  profile = compose [
    config.linux
    config.ubuntu
  ];
  linuxSystems = lib.filter (lib.hasSuffix "-linux") config.systems;
in
{
  # Leave the Nix installation and user accounts to the host.
  ubuntu.system = moduleWithSystem (
    { self', ... }: {
      nix.enable = false;
      services.userborn.enable = false;
      environment.systemPackages = [ self'.packages.system-manager ];
    }
  );

  # Zsh skips /etc/profile. Load the System Manager hook before
  # direnv so a project's environment can still take precedence.
  # https://github.com/numtide/system-manager/issues/543
  ubuntu.homeManager.programs.zsh.initContent = lib.mkOrder 400 ''
    if [[ -r /etc/profile.d/system-manager-path.sh && ":$PATH:" != *:/run/system-manager/sw/bin:* ]]; then
      source /etc/profile.d/system-manager-path.sh
    fi
  '';

  perSystem = { inputs', pkgs, ... }: {
    packages = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
      system-manager = inputs'.system-manager.packages.default;
    };
  };

  # System Manager resolves #linux under systemConfigs.<system>.
  flake.systemConfigs = lib.genAttrs linuxSystems (system: {
    linux = inputs.system-manager.lib.makeSystemConfig {
      modules = [
        profile.system
        { nixpkgs.hostPlatform = system; }
      ];
    };
  });

  flake.homeConfigurations = lib.genAttrs linuxSystems (system: mkHome system profile);
}
