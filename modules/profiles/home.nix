{
  config,
  inputs,
  moduleWithSystem,
  withSystem,
  ...
}:
let
  inherit (config.identity) username;
in
{
  # mkHome : System -> Profile -> HomeConfiguration
  # Build a standalone Home Manager configuration from a composed profile.
  # The NixOS builder imports profile.homeManager directly.
  _module.args.mkHome =
    system: profile:
    withSystem system (
      { pkgs, ... }:
      inputs.home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        modules = [ profile.homeManager ];
      }
    );

  system = moduleWithSystem (
    { inputs', ... }: {
      environment.systemPackages = [ inputs'.home-manager.packages.default ];
    }
  );

  macos.homeManager.home.homeDirectory = "/Users/${username}";
  linux.homeManager.home.homeDirectory = "/home/${username}";

  homeManager =
    { config, ... }:
    {
      home = {
        inherit username;

        # Keep the compatibility defaults selected when this profile was created.
        # Review the Home Manager release notes before changing this value.
        stateVersion = "26.11";

        language.base = "en_US.UTF-8";

        sessionPath = [
          "$HOME/.local/bin"
          "$HOME/.bin"
          "$HOME/bin"
          "${config.home.profileDirectory}/bin"
        ];

        sessionVariables = {
          CLICOLOR = "1";
          LANGUAGE = "en_US.UTF-8:";
          XDG_CONFIG_HOME = config.xdg.configHome;
        };
      };
    };
}
