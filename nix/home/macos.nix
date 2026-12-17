{ identity, ... }: {
  imports = [ ./default.nix ];

  home.username = identity.username;
  home.homeDirectory = "/Users/${identity.username}";
}
