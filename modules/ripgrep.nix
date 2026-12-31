{
  system = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.ripgrep ];
  };

  homeManager.programs.ripgrep = {
    enable = true;
    package = null; # provided by system
    arguments = [ "--smart-case" ];
  };
}
