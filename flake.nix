# Usage:
#
# 1. Install Determinate Nix
#    (https://docs.determinate.systems/#install-determinate-nix).
#    On Linux you can also use standard Nix (https://nixos.org/download).
#    For standard Nix, add `experimental-features = nix-command flakes`
#    to nix.conf.
# 2. Activate from the repository root:
#    (macOS) system setup:
#      nix run .#darwin-rebuild -- switch --sudo --flake .#macos
#    (Linux with systemd and multi-user Nix) system setup:
#      nix run .#system-manager -- switch --sudo --flake .#linux
# 3. Open a fresh shell after the system switch, then activate Home Manager:
#      home-manager switch --flake .#macos
#      home-manager switch --flake .#aarch64-linux   # ARM64 Linux
#      home-manager switch --flake .#x86_64-linux   # x86_64 Linux

{
  description = "Home configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    determinate.url = "https://flakehub.com/f/DeterminateSystems/determinate/3";

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    system-manager = {
      url = "github:numtide/system-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      determinate,
      nix-darwin,
      home-manager,
      nixpkgs,
      nixvim,
      system-manager,
      ...
    }:
    let
      identity = import ./profiles/identity.nix;
      macosSystem = "aarch64-darwin";
      linuxSystems = [
        "aarch64-linux"
        "x86_64-linux"
      ];
      allSystems = [ macosSystem ] ++ linuxSystems;

      loadTools = import ./lib/load-tools.nix nixpkgs.lib ./tools;
      toolOutputs = nixpkgs.lib.genAttrs allSystems (
        system:
        loadTools {
          pkgs = nixpkgs.legacyPackages.${system};
          platformModule = (if system == macosSystem then macosModules else linuxModules).tools;
        }
      );

      # toolOutputsFor : String -> AttrSet
      # Collect one output category by system for the root flake.
      toolOutputsFor = outputName: nixpkgs.lib.mapAttrs (_: outputs: outputs.${outputName}) toolOutputs;

      # homeSpecialArgs : String -> AttrSet
      # Pass the tool and prebuilt packages selected for the profile's system.
      homeSpecialArgs = system: {
        inherit identity;
        toolPackages = toolOutputs.${system}.packages;
        prebuiltPackages = import ./packages/prebuilt.nix {
          pkgs = nixpkgs.legacyPackages.${system};
        };
      };

      loadModules = import ./lib/load-modules.nix nixpkgs.lib;
      macosModules = loadModules ./modules "macos";
      linuxModules = loadModules ./modules "linux";

      # mkHome : { system, profile, applicationModule } -> HomeConfiguration
      mkHome =
        {
          system,
          profile,
          applicationModule,
        }:
        home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.${system};
          extraSpecialArgs = homeSpecialArgs system;
          modules = homeModules profile applicationModule;
        };

      homeModules = profile: applicationModule: [
        profile
        nixvim.homeModules.nixvim
        applicationModule
      ];
    in
    {
      lib = {
        inherit loadModules;
        # An extending flake can override fields here and pass the resulting
        # identity as a special argument to both its system and home modules.
        defaultIdentity = identity;
      };

      # $ darwin-rebuild build --flake .#macos
      darwinConfigurations.macos = nix-darwin.lib.darwinSystem {
        specialArgs = {
          inherit self identity;
          home-manager = home-manager.packages.${macosSystem}.default;
        };
        modules = [
          determinate.darwinModules.default
          ./profiles/system/macos.nix
          { nixpkgs.hostPlatform = macosSystem; }
          macosModules.system
        ];
      };

      systemConfigs = nixpkgs.lib.genAttrs linuxSystems (system: {
        linux = system-manager.lib.makeSystemConfig {
          specialArgs = {
            home-manager = home-manager.packages.${system}.default;
            inherit (self.packages.${system}) system-manager;
          };
          modules = [
            ./profiles/system/linux.nix
            { nixpkgs.hostPlatform = system; }
            linuxModules.system
          ];
        };
      });

      nixosModules.orbstack-builder = {
        imports = [
          linuxModules.system
          home-manager.nixosModules.home-manager
        ];

        nix.settings = {
          experimental-features = [
            "nix-command"
            "flakes"
          ];
          extra-platforms = [ "x86_64-linux" ];
          sandbox = true;
        };

        _module.args.home-manager = home-manager.packages.aarch64-linux.default;
        home-manager = {
          useGlobalPkgs = true;
          useUserPackages = true;
          extraSpecialArgs = homeSpecialArgs "aarch64-linux";
          users.${identity.username}.imports = homeModules ./profiles/home/linux.nix linuxModules.home;
        };
      };

      packages = nixpkgs.lib.mapAttrs (
        system: packages:
        packages
        // nixpkgs.lib.optionalAttrs (system == macosSystem) {
          darwin-rebuild = nix-darwin.packages.${system}.darwin-rebuild;
        }
        // nixpkgs.lib.optionalAttrs (builtins.elem system linuxSystems) {
          system-manager = system-manager.packages.${system}.default;
        }
      ) (toolOutputsFor "packages");

      devShells = toolOutputsFor "devShells";
      checks = toolOutputsFor "checks";

      formatter = nixpkgs.lib.genAttrs allSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        pkgs.nixfmt-tree
      );

      homeConfigurations = {
        macos = mkHome {
          system = macosSystem;
          profile = ./profiles/home/macos.nix;
          applicationModule = macosModules.home;
        };
      }
      // nixpkgs.lib.genAttrs linuxSystems (
        system:
        mkHome {
          inherit system;
          profile = ./profiles/home/linux.nix;
          applicationModule = linuxModules.home;
        }
      );
    };
}
