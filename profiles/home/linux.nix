{ identity, lib, ... }: {
  imports = [ ./default.nix ];

  home.username = identity.username;
  home.homeDirectory = "/home/${identity.username}";

  # Zsh skips /etc/profile.
  # Load the System Manager hook before direnv
  # so a project's environment can still take precedence.
  # https://github.com/numtide/system-manager/issues/543
  programs.zsh.initContent = lib.mkOrder 400 ''
    if [[ -r /etc/profile.d/system-manager-path.sh && ":$PATH:" != *:/run/system-manager/sw/bin:* ]]; then
      source /etc/profile.d/system-manager-path.sh
    fi
  '';
}
