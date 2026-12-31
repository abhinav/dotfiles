{
  macos.system = { pkgs, ... }: {
    fonts.packages = [
      pkgs.ioskeley-mono.term-nf # Ioskeley Mono
      pkgs.nerd-fonts.fira-code # Fira Code
      pkgs.jetbrains-mono
    ];
  };
}
