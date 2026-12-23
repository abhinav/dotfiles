{ lib, pkgs, ... }:
let
  hooks = pkgs.callPackage ./hooks { };
in
{
  imports = [ ./skills ];

  programs.codex = {
    enable = true;
    package = null;
    context = ./AGENTS.md;
    hooks.SessionStart = [
      {
        matcher = "startup|resume";
        hooks = [
          {
            type = "command";
            command = lib.getExe hooks.agentPersonas;
            timeout = 5;
            statusMessage = "Selecting session personality";
          }
        ];
      }
    ];
  };
}
