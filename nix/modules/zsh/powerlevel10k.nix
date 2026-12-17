{ lib, pkgs, ... }:
{
  programs.zsh.initContent = lib.mkMerge [
    # Instant prompt redirects terminal I/O during startup. Direnv's export
    # runs at order 450 so it can still use the terminal.
    # https://github.com/romkatv/powerlevel10k#how-do-i-configure-instant-prompt
    (lib.mkBefore ''
      if [[ -r "''${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-''${(%):-%n}.zsh" ]]; then
          source "''${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-''${(%):-%n}.zsh"
      fi
    '')

    # Load the theme after session setup (550) and before compinit (570).
    (lib.mkOrder 555 ''
      source ${pkgs.zsh-powerlevel10k}/share/zsh-powerlevel10k/powerlevel10k.zsh-theme
    '')

    # Apply the prompt settings after the shell's local overrides.
    (lib.mkOrder 1050 ''
      source ${./p10k.zsh}
    '')
  ];
}
