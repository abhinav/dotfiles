{
  homeManager =
    { pkgs, ... }:
    {
      programs.zsh = {
        # Completions plugin
        plugins = [
          {
            name = "zsh-completions";
            src = pkgs.zsh-completions;
          }
        ];

        # In the middle of a word, tab completion takes both sides into account.
        setOptions = [ "COMPLETE_IN_WORD" ];

        completionInit = ''
          # Colored file lists in completion.
          if [ -n "$LS_COLORS" ]; then
            export ZLS_COLORS="$LS_COLORS"
            zmodload zsh/complist 2> /dev/null
          fi

          autoload -U bashcompinit
          bashcompinit

          # :completion:* sets a default for all completion contexts.
          # Try shell expansion, regular completion, then typo correction.
          zstyle ':completion:*' completer _expand _complete _approximate

          # List file names alphabetically.
          zstyle ':completion:*' file-sort name

          # When completing directories, skip the working directory and directories
          # already in the typed path. For example, skip foo after foo/../.
          zstyle ':completion:*' ignore-parents parent pwd directory

          # In command position, hide names that begin with an underscore.
          zstyle ':completion:*:*:-command-:*:*' ignored-patterns '_*'

          # For typo correction, insert a common prefix if it is at least as long
          # as the typed word. Open the menu when no such prefix is available.
          zstyle ':completion:*' insert-unambiguous true

          # An empty value selects Zsh's default GNU ls-style completion colors.
          zstyle ':completion:*' list-colors ""

          # Try normal matching, then let lowercase input match uppercase.
          # Next try case-insensitive matching in both directions.
          # The last pass tries partial words around . _ - and substring matches.
          zstyle ':completion:*' matcher-list \
            "" \
            'm:{[:lower:]}={[:upper:]}' \
            'm:{[:lower:][:upper:]}={[:upper:][:lower:]}' \
            'r:|[._-]=* r:|=* l:|=*'

          # Enable interactive menu selection starting at one match.
          zstyle ':completion:*' menu select=1

          # Offer the original text alongside spelling corrections.
          zstyle ':completion:*' original true

          # Show the position (%p) in standout text (%S...%s) when the menu scrolls.
          zstyle ':completion:*' select-prompt '%SScrolling active: current selection at %p%s'

          autoload -Uz compinit
          compinit

          # Let completion functions that support caching reuse data across shells.
          zstyle ':completion:*' use-cache on
          zstyle ':completion:*' cache-path ~/.zsh/cache
        '';
      };
    };
}
