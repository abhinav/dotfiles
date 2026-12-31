{
  homeManager =
    { config, lib, ... }:
    {
      programs.direnv = {
        enable = true;
        enableZshIntegration = true;
        nix-direnv.enable = false;
      };

      # Load the starting directory's environment before Powerlevel10k's instant
      # prompt redirects terminal I/O. The preamble in zsh/powerlevel10k.nix runs at
      # order 500. Home Manager's hook handles subsequent prompts and cd calls.
      # https://github.com/romkatv/powerlevel10k#how-do-i-initialize-direnv-when-using-instant-prompt
      programs.zsh.initContent = lib.mkOrder 450 ''
        emulate zsh -c "$(${lib.getExe config.programs.direnv.package} export zsh)"
      '';
    };
}
