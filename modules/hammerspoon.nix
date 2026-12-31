{
  macos.system.homebrew.casks = [ "hammerspoon" ];

  macos.homeManager =
    { config, ... }:
    {
      targets.darwin.defaults = {
        "org.hammerspoon.Hammerspoon" = {
          # Put config in XDG_CONFIG_HOME instead of ~/.hammerspoon.
          MJConfigFile = "${config.xdg.configHome}/hammerspoon/init.lua";
        };
      };

      xdg.configFile.hammerspoon = {
        source = ../config/hammerspoon;

        # Hammerspoon creates Spoons/ alongside init.lua
        # so symlink individually instead of the whole directory.
        recursive = true;
      };
    };
}
