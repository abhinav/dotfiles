{
  config,
  compose,
  inputs,
  mkHome,
  self,
  ...
}:
let
  system = "aarch64-darwin";
  profile = compose [ config.macos ];
  inherit (config) identity;
in
{
  macos.system = {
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

    system = {
      # Read the changelog before changing.
      # $ darwin-rebuild changelog --flake .#macos
      stateVersion = 7;

      # Use the repository revision as the configuration revision.
      configurationRevision = self.rev or self.dirtyRev or null;

      primaryUser = identity.username;
    };

    nixpkgs.hostPlatform = system;

    users.users.${identity.username}.home = "/Users/${identity.username}";

    orbstack.nix-builder.enable = true;
  };

  flake = {
    darwinConfigurations.macos = inputs.nix-darwin.lib.darwinSystem {
      specialArgs = { inherit self; };
      modules = [
        inputs.determinate.darwinModules.default
        profile.system
      ];
    };

    homeConfigurations.macos = mkHome system profile;

    packages.${system}.darwin-rebuild = inputs.nix-darwin.packages.${system}.darwin-rebuild;
  };
}
