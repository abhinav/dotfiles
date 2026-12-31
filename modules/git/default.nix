{
  system = { pkgs, ... }: {
    environment.systemPackages = [
      pkgs.git
    ];
  };

  homeManager =
    { config, ... }:
    {
      home.shellAliases.g = "git";

      programs.git = {
        enable = true;
        lfs.enable = true;

        package = null; # system package

        includes = [
          { path = "${config.xdg.configHome}/git/config.d/local"; }
        ];
      };
    };
}
