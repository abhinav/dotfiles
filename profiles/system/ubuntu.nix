{
  inputs,
  lib,
  platforms,
  modulesFor,
  homeFor,
  ...
}:
let
  linuxSystems = lib.attrNames (lib.filterAttrs (_: platform: platform == "linux") platforms);
  forLinux = lib.genAttrs linuxSystems;
in
{
  systemConfigs = forLinux (system: {
    linux = inputs.system-manager.lib.makeSystemConfig {
      specialArgs = {
        home-manager = inputs.home-manager.packages.${system}.default;
        inherit (inputs.self.packages.${system}) system-manager;
      };
      modules = [
        ({ system-manager, ... }: {
          # Leave the Nix installation and user accounts to the host.
          nix.enable = false;
          services.userborn.enable = false;
          environment.systemPackages = [ system-manager ];
          nixpkgs.hostPlatform = system;
        })
        (modulesFor system).system
      ];
    };
  });

  homeConfigurations = forLinux (
    system:
    inputs.home-manager.lib.homeManagerConfiguration (
      homeFor system [
        ../home/linux.nix
        ({ lib, ... }: {
          # Zsh skips /etc/profile. Load the System Manager hook before
          # direnv so a project's environment can still take precedence.
          # https://github.com/numtide/system-manager/issues/543
          programs.zsh.initContent = lib.mkOrder 400 ''
            if [[ -r /etc/profile.d/system-manager-path.sh && ":$PATH:" != *:/run/system-manager/sw/bin:* ]]; then
              source /etc/profile.d/system-manager-path.sh
            fi
          '';
        })
      ]
    )
  );

  packages = forLinux (system: {
    system-manager = inputs.system-manager.packages.${system}.default;
  });
}
