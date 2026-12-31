{
  homeManager = {
    programs.eza = {
      enable = true;
      icons = "auto";
    };

    home.shellAliases = {
      l = "ls";
      # Home Manager also provides lt. Keep the existing tree command.
      tree = "eza --tree";
    };
  };
}
