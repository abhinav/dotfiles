{
  macos.system.homebrew.casks = [ "rex-app" ];

  macos.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      rex = lib.escapeShellArg "${config.home.sessionVariables.HOMEBREW_PREFIX}/bin/rex";
    in
    {
      programs.codex.hooks.SessionStart = lib.mkAfter [
        {
          hooks = [
            {
              type = "command";
              command = "${rex} __internal session-start --agent codex 2>/dev/null || true";
              timeout = 5;
            }
          ];
        }
      ];

      xdg.configFile.rex = {
        source = ../config/rex;
        recursive = true;
      };

      # The local builder uses the cask installed by darwin-rebuild.
      # The generated skill reads the guide from the current CLI at use time.
      agents.skills.rex = pkgs.runCommandLocal "rex-skill" { } ''
        ${rex} skill setup \
          --project --session-naming
        mv .agents/skills/rex "$out"
      '';
    };
}
