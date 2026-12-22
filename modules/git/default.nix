{
  home =
    { config, identity, ... }:
    {
      home.shellAliases.g = "git";

      programs.git = {
        enable = true;
        lfs.enable = true;

        ignores = import ./ignore.nix;
        settings = import ./settings.nix { inherit identity; };

        includes = [
          { path = "${config.xdg.configHome}/git/config.d/local"; }
        ];
      };
    };
}
