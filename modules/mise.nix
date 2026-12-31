{
  homeManager = {
    programs.mise = {
      enable = true;
      enableBashIntegration = true;
      enableZshIntegration = true;
      globalConfig.settings = {
        experimental = true;
        go_set_gobin = false;
        lockfile = true;
        env_shell_expand = true;
        auto_env = true;
        disable_backends = [ "asdf" ];
      };
    };

    programs.zsh.shellAliases.mr = "mise run";
  };
}
