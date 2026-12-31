{
  # Install declared packages on switch. Leave updates to Homebrew and the apps.
  macos.system.homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = false;
      upgrade = false;
      cleanup = "none";
    };
  };

  macos.homeManager = { pkgs, ... }: {
    home.sessionVariables.HOMEBREW_PREFIX =
      if pkgs.stdenv.hostPlatform.isAarch64 then "/opt/homebrew" else "/usr/local";
  };

  linux.homeManager.home.sessionVariables =
    let
      prefix = "/home/linuxbrew/.linuxbrew";
    in
    {
      HOMEBREW_PREFIX = prefix;
      # Keep Linuxbrew's manuals and the default man search path.
      MANPATH = "${prefix}/share/man:\${MANPATH:+$MANPATH:}";
    };

  homeManager =
    { config, lib, ... }:
    let
      prefix = config.home.sessionVariables.HOMEBREW_PREFIX;
    in
    {
      # Prefer the home profile for programs that have moved from Homebrew.
      home.sessionPath = lib.mkAfter [
        "${prefix}/bin"
        "${prefix}/sbin"
      ];

      home.sessionVariables = {
        # Allow automatic update checks once a week.
        HOMEBREW_AUTO_UPDATE_SECS = "604800";

        # A trailing colon retains GNU Info's compiled-in search path.
        INFOPATH = "${prefix}/share/info:\${INFOPATH:+$INFOPATH:}";
      };

      # Include Homebrew's completions before Home Manager runs compinit.
      programs.zsh.initContent = lib.mkOrder 555 ''
        fpath=("${prefix}/share/zsh/site-functions" "''${fpath[@]}")
      '';
    };
}
