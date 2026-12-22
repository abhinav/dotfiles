{ identity, ... }: {
  imports = [ ./default.nix ];

  home.username = identity.username;
  home.homeDirectory = "/home/${identity.username}";
}
