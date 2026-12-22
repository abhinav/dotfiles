{
  home =
    {
      config,
      lib,
      pkgs,
      toolPackages,
      ...
    }:
    let
      resurrect = pkgs.tmuxPlugins.resurrect.overrideAttrs (_: {
        version = "unstable-2023-03-06";
        src = pkgs.fetchFromGitHub {
          owner = "tmux-plugins";
          repo = "tmux-resurrect";
          rev = "cff343cf9e81983d3da0c8562b01616f12e8d548";
          hash = "sha256-2ZM23RQps2XO2OYX9NTZj5yIUZEv4ggYzjrJ9RxxLLg=";
          fetchSubmodules = true;
        };
      });

      continuum = pkgs.tmuxPlugins.continuum.overrideAttrs (_: {
        version = "unstable-2024-01-20";
        src = pkgs.fetchFromGitHub {
          owner = "tmux-plugins";
          repo = "tmux-continuum";
          rev = "0698e8f4b17d6454c71bf5212895ec055c578da0";
          hash = "sha256-W71QyLwC/MXz3bcLR2aJeWcoXFI/A3itjpcWKAdVFJY=";
        };
      });
    in
    {
      programs.tmux = {
        enable = true;
        prefix = "C-b";
        keyMode = "vi";
        baseIndex = 1;
        historyLimit = 100000;
        mouse = true;
        escapeTime = 0;
        focusEvents = true;

        # Resize to smaller only if a smaller client is actually looking at the
        # window.
        aggressiveResize = true;

        # Terminal inside tmux must always be "{screen,tmux}[-256color]".
        terminal = "tmux-256color";
        shell = lib.getExe config.programs.zsh.package;

        plugins = [
          {
            plugin = resurrect;
            extraConfig = "set -g @resurrect-dir '~/.tmux/resurrect'";
          }
          {
            plugin = continuum;
            extraConfig = "set -g @continuum-restore 'on'";
          }
        ];
      };

      home.packages = [
        toolPackages.tmux-smart-attach
        toolPackages.topen
      ];

      # Home Manager appends programs.tmux.extraConfig after plugins.
      # Load the theme first so Continuum can add its save hook to status-right.
      xdg.configFile."tmux/tmux.conf".text = lib.mkOrder 750 ''
        # Ctrl-B R: Reload tmux config.
        bind-key R source-file "${config.xdg.configHome}/tmux/tmux.conf" \; display "Reloaded tmux.conf"

        # Colors and styling.
        source-file "${./molokai.conf}"

        ${builtins.readFile ./tmux.conf}
      '';
    };
}
