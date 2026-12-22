{
  system = { pkgs, ... }: {
    environment.etc."terminfo/x/xterm-ghostty".source =
      "${pkgs.ghostty.terminfo}/share/terminfo/x/xterm-ghostty";
  };
}
