{
  system = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.ripgrep ];
  };

  home.programs.ripgrep = {
    enable = true;
    package = null; # provided by system
    arguments = [ "--smart-case" ];
  };
}
