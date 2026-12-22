{ config, ... }:
{
  imports = [ ../agents/skills ];

  # Keep the compatibility defaults selected when this profile was created.
  # Review the Home Manager release notes before changing this value.
  home.stateVersion = "26.11";

  home.language.base = "en_US.UTF-8";

  home.sessionPath = [
    "$HOME/.local/bin"
    "$HOME/.bin"
    "$HOME/bin"
    "${config.home.profileDirectory}/bin"
  ];

  home.sessionVariables = {
    CLICOLOR = "1";
    LANGUAGE = "en_US.UTF-8:";
    XDG_CONFIG_HOME = config.xdg.configHome;
  };
}
