{ pkgs, ... }:

{
  agentPersonas = pkgs.writeShellApplication {
    name = "agent-personas";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.jq
    ];
    text = builtins.readFile ./agent-personas.sh;
  };
}
