{
  identity,
  self,
  ...
}:
{
  # Don't manage nix with nix-darwin;
  # we already have a nix installed.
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

  # Use commit hash of the repository as the configuration revision.
  system.configurationRevision = self.rev or self.dirtyRev or null;

  system.primaryUser = identity.username;
  users.users.${identity.username}.home = "/Users/${identity.username}";

  # Install declared packages on switch. Leave updates to Homebrew and the apps.
  homebrew = {
    enable = true;
    casks = [
      "1password"
      "google-drive"
    ];
    onActivation = {
      autoUpdate = false;
      upgrade = false;
      cleanup = "none";
    };
  };
}
