{
  flake.darwinModules.orbstack =
    /*
      Import this module into a macOS configuration that passes its flake as self.
      That flake must provide inputs.nixpkgs and the guest modules in nixosModules.

      Given nixosModules.work, a machine declaration looks like this.

        orbstack.machines.work = {
          username = "alice";
          architecture = "arm64";
          module = "work";
        };

      On switch, nix-darwin creates or updates each declared machine in its
      user's OrbStack session. A failed provision stops activation.
      OrbStack 2.3 or newer must have completed first launch, with orbctl in
      the configured Homebrew bin directory. Keep Mac file sharing enabled so
      the guest can read the pinned host flake under /mnt/mac.

      An existing guest must match the distro, architecture, and default
      username. The module owns its /etc/nixos/flake.nix, so make guest
      configuration changes in the host flake.
    */
    {
      config,
      self,
      lib,
      pkgs,
      ...
    }:
    {
      options.orbstack.machines = lib.mkOption {
        default = { };
        description = "OrbStack NixOS machines to create or update during nix-darwin activation.";
        type = lib.types.attrsOf (
          lib.types.submodule {
            options = {
              username = lib.mkOption {
                type = lib.types.str;
                description = "macOS account that runs OrbStack and default username inside the machine.";
              };
              architecture = lib.mkOption {
                type = lib.types.enum [
                  "arm64"
                  "amd64"
                ];
                description = "Architecture of the machine's Linux userspace.";
              };
              module = lib.mkOption {
                type = lib.types.str;
                description = "Name of the guest module in the host flake's nixosModules output.";
              };
              imageRelease = lib.mkOption {
                type = lib.types.str;
                default = "25.11";
                description = "OrbStack NixOS image release for first creation. The host flake pins subsequent system builds.";
              };
              requiresRosetta = lib.mkOption {
                type = lib.types.bool;
                default = false;
                description = "Require Rosetta to be enabled in OrbStack Settings > System before provisioning.";
              };
            };
          }
        );
      };

      config =
        let
          machines = config.orbstack.machines;
          activateMachine = name: machine: ''
            (
              printf '%s\n' ${lib.escapeShellArg "Provisioning OrbStack machine ${name}..."} >&2

              # launchctl selects the OrbStack user's login session. sudo sets the user and home directory.
              uid=$(/usr/bin/id -u ${lib.escapeShellArg machine.username})
              /bin/launchctl asuser "$uid" /usr/bin/sudo -n -H -u ${
                lib.escapeShellArgs [
                  machine.username
                  "/usr/bin/env"
                  "PATH=${config.homebrew.prefix}/bin:/usr/bin:/bin:/usr/sbin:/sbin"
                  (lib.getExe (provisionMachine name machine))
                ]
              } || {
                printf '%s\n' ${lib.escapeShellArg "Could not provision OrbStack machine ${name}. Resolve the error above and rerun darwin-rebuild switch."} >&2
                exit 1
              }
            )
          '';

          provisionMachine =
            name: machine:
            let
              system =
                {
                  arm64 = "aarch64-linux";
                  amd64 = "x86_64-linux";
                }
                .${machine.architecture};
              # The guest-only defaults import would make the host flake's
              # NixOS output require impure evaluation inside the guest.
              guestFlake = pkgs.writeTextDir "flake.nix" ''
                {
                  inputs.host.url = ${builtins.toJSON "path:/mnt/mac${self.outPath}"};
                  inputs.nixpkgs.follows = "host/nixpkgs";

                  outputs = { host, nixpkgs, ... }: {
                    nixosConfigurations.${builtins.toJSON name} = nixpkgs.lib.nixosSystem {
                      modules = [
                        /etc/nixos/orbstack-defaults.nix
                        { nixpkgs.hostPlatform = "${system}"; }
                        host.nixosModules.${builtins.toJSON machine.module}
                      ];
                    };
                  };
                }
              '';
            in
            pkgs.writeShellApplication {
              name = "provision-orbstack-${name}";
              runtimeInputs = [ pkgs.jq ];
              runtimeEnv = {
                machine = name;
                inherit (machine) architecture username;
                image_release = machine.imageRelease;
                requires_rosetta = lib.boolToString machine.requiresRosetta;
                guest_flake = "${guestFlake}/flake.nix";
              };
              text = builtins.readFile ./provision-machine.sh;
            };
        in
        lib.mkIf (machines != { }) {
          system.activationScripts.postActivation.text = lib.mkBefore (
            lib.concatStringsSep "\n" (lib.mapAttrsToList activateMachine machines)
          );
        };
    };
}
