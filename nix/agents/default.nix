{
  imports = [ ./skills ];

  programs.codex = {
    enable = true;
    package = null;
    context = ./AGENTS.md;
  };
}
