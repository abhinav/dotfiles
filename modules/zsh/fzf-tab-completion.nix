{ moduleWithSystem, ... }:
{
  homeManager = moduleWithSystem (
    { extpkgs, ... }:
    {
      lib,
      pkgs,
      ...
    }:
    {
      # Load after Home Manager's fzf integration and the zoxide completion.
      programs.zsh.initContent = lib.mkOrder 990 ''
        source ${extpkgs.fzf-tab-completion.src}/zsh/fzf-zsh-completion.sh

        # The plugin uses GNU awk's -W interactive, which macOS awk lacks.
        _fzf_bash_completion_awk=${lib.getExe' pkgs.gawk "gawk"}
        _fzf_bash_completion_grep=${lib.getExe' pkgs.gnugrep "grep"}

        # For cd, use eza to show previews of directories.
        zstyle ':completion::*:cd::*' \
          fzf-completion-opts --preview='eval ${lib.getExe pkgs.eza} -1 --color=always {1}'

        # Completion previews for files.
        zstyle ':completion::*:(ls|eza|vim|nvim)::*' fzf-completion-opts --preview='
          P=$(eval echo {1})
          if [ -f "$P" ]; then
            ${lib.getExe pkgs.bat} --color=always "$P"
          else
            ${lib.getExe pkgs.eza} -1 --color=always "$P"
          fi
        '

        # For file paths, use / to accept the selection and keep completing.
        zstyle ':completion::*:(cd|ls|eza|vim|nvim|cat|bat|less)::*' \
          fzf-completion-keybindings /:accept:'repeat-fzf-completion'

        # Show log previews for git-log.
        zstyle ':completion::*:git::git,log,*' fzf-completion-opts \
          --preview='eval ${lib.getExe' pkgs.git "git"} log --oneline --color=always {1}'
      '';
    }
  );
}
