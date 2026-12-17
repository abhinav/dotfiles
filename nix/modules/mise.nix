{
  home = {
    programs.mise = {
      enable = true;
      enableBashIntegration = true;
      enableZshIntegration = true;
    };

    programs.zsh.shellAliases.mr = "mise run";
  };
}
