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

  homeManager =
    { lib, pkgs, ... }:
    let
      host = pkgs.stdenv.hostPlatform;
      prefix =
        if host.isDarwin then
          (if host.isAarch64 then "/opt/homebrew" else "/usr/local")
        else
          "/home/linuxbrew/.linuxbrew";
    in
    {
      # Prefer the home profile for programs that have moved from Homebrew.
      home.sessionPath = lib.mkAfter [
        "${prefix}/bin"
        "${prefix}/sbin"
      ];

      home.sessionVariables = {
        HOMEBREW_PREFIX = prefix;
        # Allow automatic update checks once a week.
        HOMEBREW_AUTO_UPDATE_SECS = "604800";

        # A trailing colon retains GNU Info's compiled-in search path.
        INFOPATH = "${prefix}/share/info:\${INFOPATH:+$INFOPATH:}";
      }
      // lib.optionalAttrs host.isLinux {
        # Keep Linuxbrew's manuals and the default man search path.
        MANPATH = "${prefix}/share/man:\${MANPATH:+$MANPATH:}";
      };

      # Include Homebrew's completions before Home Manager runs compinit.
      programs.zsh.initContent = lib.mkOrder 555 ''
        fpath=("${prefix}/share/zsh/site-functions" "''${fpath[@]}")
      '';
    };
}
