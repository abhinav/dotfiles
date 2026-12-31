{ moduleWithSystem, ... }:
{
  homeManager = moduleWithSystem (
    { extpkgs, self', ... }:
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      resurrect = pkgs.tmuxPlugins.resurrect.overrideAttrs (_: {
        inherit (extpkgs.tmux-resurrect) src version;
      });

      continuum = pkgs.tmuxPlugins.continuum.overrideAttrs (_: {
        inherit (extpkgs.tmux-continuum) src version;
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
        self'.packages.tmux-smart-attach
        self'.packages.topen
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
        is_vim='${lib.getExe self'.packages.is_vim} "#{pane_tty}" "#{pane_pid}"'
        bind -n C-h if-shell "$is_vim" "send-keys C-h" "select-pane -L"
        bind -n C-j if-shell "$is_vim" "send-keys C-j" "select-pane -D"
        bind -n C-k if-shell "$is_vim" "send-keys C-k" "select-pane -U"
        bind -n C-l if-shell "$is_vim" "send-keys C-l" "select-pane -R"
        bind C-l send-keys 'C-l'

        ${builtins.readFile ./tmux.conf}
      '';
    }
  );
}
