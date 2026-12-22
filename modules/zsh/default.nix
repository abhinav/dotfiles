{
  home =
    { config, ... }:
    {
      imports = [
        ./autosuggestions.nix
        ./completion.nix
        ./fzf-tab-completion.nix
        ./keybindings.nix
        ./powerlevel10k.nix
      ];

      programs.zsh = {
        enable = true;
        dotDir = config.home.homeDirectory;
        syntaxHighlighting.enable = true;

        profileExtra = "source ~/.profile";

        history = {
          path = "\${ZDOTDIR:-$HOME}/.zhistory";
          append = true;
          size = 10000000; # number of events to save

          extended = true; # write in ':start:elapsed;command' format
          expireDuplicatesFirst = true; # expire duplicate events first when trimming
          findNoDups = true; # don't display a previously found event
          ignoreAllDups = true; # delete old event if new event is a duplicate
          ignoreDups = true; # ignore an event that was just recorded
          ignoreSpace = true; # ignore commands that start with a space
          saveNoDups = true; # don't write duplicate event to file

          share = false; # don't share between sessions (INC_APPEND_HISTORY is set instead)
        };

        setOptions = [
          "INTERACTIVECOMMENTS" # allow inline comments next to commands
          "SH_WORD_SPLIT" # bash-like expansion of unquoted variables

          "NO_CLOBBER" # prevent accidental file overwrites through redirection
          "NO_HUP" # keep background processes running on shell exit
          "NOTIFY" # report background job status immediately
          "PROMPT_SUBST" # expand parameters and substitutions in prompts

          # directory navigation
          "AUTO_CD" # enter a directory by typing its path as a command
          "AUTO_PUSHD" # push the previous directory onto the stack when changing directories
          "PUSHD_IGNORE_DUPS" # keep duplicate directories out of the stack

          # history
          "INC_APPEND_HISTORY" # write history file immediately, not at exit
          "HIST_VERIFY" # don't execute immediately on expansion
        ];

        initContent = ''
          if [[ -f "$HOME/.zsh/rc.d/local" ]]; then
              source "$HOME/.zsh/rc.d/local"
          fi
        '';
      };
    };
}
