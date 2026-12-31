{
  homeManager =
    { lib, pkgs, ... }:
    let
      agentPersonas = pkgs.writeShellApplication {
        name = "agent-personas";
        runtimeInputs = [
          pkgs.coreutils
          pkgs.jq
        ];
        text = builtins.readFile ./agent-personas.sh;
      };
    in
    {
      programs.codex = {
        enable = true;
        package = null;
        context = ../../agents/AGENTS.md;
        hooks.SessionStart = [
          {
            matcher = "startup|resume";
            hooks = [
              {
                type = "command";
                command = lib.getExe agentPersonas;
                timeout = 5;
                statusMessage = "Selecting session personality";
              }
            ];
          }
        ];
      };
    };
}
