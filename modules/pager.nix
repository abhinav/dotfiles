{
  homeManager =
    { config, lib, ... }:
    {
      programs.less = {
        enable = true;

        # -S truncates long lines. Toggle it at runtime to wrap them.
        # -M enables verbose prompts.
        # -R passes through ANSI color sequences.
        # -c repaints from the top of the screen.
        # -i ignores case in lowercase searches.
        # --mouse enables mouse support.
        options = [
          "-SMRci"
          "--mouse"
        ];
      };

      home.sessionVariables = {
        PAGER = lib.getExe config.programs.less.package;
        # Git supplies its own defaults when LESS is unset.
        LESS = lib.concatStringsSep " " config.programs.less.options;
      };

      programs.bash.profileExtra = ''
        # Colors for less, especially useful for man pages
        export LESS_TERMCAP_mb=$'\E[01;31m'    # begin blinking
        export LESS_TERMCAP_md=$'\E[01;31m'    # begin bold
        export LESS_TERMCAP_me=$'\E[0m'        # end mode
        export LESS_TERMCAP_so=$'\E[01;44;30m' # begin standout-mode - info box and search matches
        export LESS_TERMCAP_se=$'\E[0m'        # end standout-mode
        export LESS_TERMCAP_us=$'\E[01;32m'    # begin underline
        export LESS_TERMCAP_ue=$'\E[0m'        # end underline

        # Upgrade some of the colors in 256 color terminals
        if [ "$(tput colors 2>/dev/null)" = 256 ] || [[ "$TERM" == *-256color ]]; then
          export LESS_TERMCAP_md=$'\E[01;38;5;74m'
          export LESS_TERMCAP_so=$'\E[38;5;220m'
          export LESS_TERMCAP_us=$'\E[04;38;5;146m'
        fi
      '';
    };
}
