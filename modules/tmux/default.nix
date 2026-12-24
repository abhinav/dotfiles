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

        # Moving between panes:
        # If we're inside vim or things that spawn vim, send the same keys to vim,
        # otherwise move between tmux splits.
        #
        # See: https://github.com/christoomey/vim-tmux-navigator
        #
        # Because we take over Ctrl-L, Ctrl-B Ctrl-L is used to send Ctrl-L.
        is_vim='${lib.getExe toolPackages.is_vim} "#{pane_tty}" "#{pane_pid}"'
        bind -n C-h if-shell "$is_vim" "send-keys C-h" "select-pane -L"
        bind -n C-j if-shell "$is_vim" "send-keys C-j" "select-pane -D"
        bind -n C-k if-shell "$is_vim" "send-keys C-k" "select-pane -U"
        bind -n C-l if-shell "$is_vim" "send-keys C-l" "select-pane -R"
        bind C-l send-keys 'C-l'

        ${builtins.readFile ./tmux.conf}
      '';
    };
}
