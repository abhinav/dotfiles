{
  system.homebrew.casks = [ "rex-app" ];

  home =
    { config, pkgs, ... }:
    {
      xdg.configFile.rex = {
        source = ./config;
        recursive = true;
      };

      # The local builder uses the cask installed by darwin-rebuild.
      # The generated skill reads the guide from the current CLI at use time.
      agents.skills.rex = pkgs.runCommandLocal "rex-skill" { } ''
        ${config.home.sessionVariables.HOMEBREW_PREFIX}/bin/rex skill setup \
          --project --session-naming
        mv .agents/skills/rex "$out"
      '';
    };
}
