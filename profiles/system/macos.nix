{
  inputs,
  identity,
  modulesFor,
  homeFor,
  ...
}:
let
  system = "aarch64-darwin";
in
{
  darwinConfigurations.macos = inputs.nix-darwin.lib.darwinSystem {
    specialArgs = {
      inherit (inputs) self;
      inherit identity;
      home-manager = inputs.home-manager.packages.${system}.default;
    };
    modules = [
      inputs.determinate.darwinModules.default
      ({ identity, self, ... }: {
        # Use the existing Determinate Nix installation.
        nix.enable = false;

        determinateNix = {
          enable = true;
          customSettings.auto-optimise-store = true;
        };

        # This hash matches the Determinate installer's comment-only placeholder.
        # nix-darwin backs it up before linking the generated configuration.
        # Activation stops if an unmanaged file has different contents.
        environment.etc."nix/nix.custom.conf".knownSha256Hashes = [
          "3bd68ef979a42070a44f8d82c205cfd8e8cca425d91253ec2c10a88179bb34aa"
        ];

        # Read the changelog before changing.
        # $ darwin-rebuild changelog --flake .#macos
        system.stateVersion = 7;

        # Use the repository revision as the configuration revision.
        system.configurationRevision = self.rev or self.dirtyRev or null;
        nixpkgs.hostPlatform = system;

        system.primaryUser = identity.username;
        users.users.${identity.username}.home = "/Users/${identity.username}";

        orbstack.nix-builder.enable = true;

        # Install declared packages on switch. Leave updates to Homebrew and the apps.
        homebrew = {
          enable = true;
          onActivation = {
            autoUpdate = false;
            upgrade = false;
            cleanup = "none";
          };
        };
      })
      (modulesFor system).system
    ];
  };

  homeConfigurations.macos = inputs.home-manager.lib.homeManagerConfiguration (
    homeFor system [ ../home/macos.nix ]
  );

  packages.${system}.darwin-rebuild = inputs.nix-darwin.packages.${system}.darwin-rebuild;
}
