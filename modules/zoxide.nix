{
  homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      programs.zoxide = {
        enable = true;
        enableZshIntegration = true;
      };

      # Override zoxide's completion after its Home Manager init (order 851).
      programs.zsh.initContent = lib.mkOrder 950 ''
        __zoxide_z_complete() {
          # Only show completions when the cursor is at the end of the line.
          [[ "''${#words[@]}" -eq "''${CURRENT}" ]] || return 0

          # Keep each path literal. Zoxide has already matched the query.
          local matches
          matches=$(${lib.getExe config.programs.zoxide.package} query -l --exclude "$(__zoxide_pwd)" -- "''${words[2,-1]}") || return 1

          [[ -n "$matches" ]] || return 1
          local -a directories=("''${(@f)matches}")
          compadd -U -a directories
        }

        # fzf-tab matches these styles against the command typed at the prompt.
        zstyle ':completion::*:z::*' \
          fzf-completion-opts --preview='eval ${lib.getExe pkgs.eza} -1 --color=always {1}'
        zstyle ':completion::*:z::*' \
          fzf-completion-keybindings enter:accept:'zle accept-line'
      '';
    };
}
