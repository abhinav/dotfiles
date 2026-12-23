{
  system = { pkgs, ... }: {
    environment.systemPackages = [
      pkgs.git
    ];
  };

  home =
    { config, identity, ... }:
    {
      home.shellAliases.g = "git";

      programs.git = {
        enable = true;
        lfs.enable = true;

        package = null; # system package

        ignores = import ./ignore.nix;
        settings = import ./settings.nix { inherit identity; };

        includes = [
          { path = "${config.xdg.configHome}/git/config.d/local"; }
        ];
      };
    };
}
