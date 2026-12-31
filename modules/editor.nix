{ inputs, moduleWithSystem, ... }:
{
  # These files are native Nixvim modules. Their config and lib come from Nixvim.
  nvim = inputs.import-tree ../config/nvim;

  homeManager = moduleWithSystem (
    { extpkgs, ... }:
    {
      imports = [ inputs.nixvim.homeModules.nixvim ];
      programs.nixvim = {
        enable = true;
        _module.args = { inherit extpkgs; };
      };

      home.sessionVariables = {
        EDITOR = "nvim";
        HOMEBREW_EDITOR = "nvim";
        MANPAGER = "nvim -c 'set ts=8 nolist nonu nornu noru ls=1' +Man!";

        NEOVIDE_MULTIGRID = "1";
      };

      home.shellAliases = {
        vi = "nvim";
        vim = "nvim";
        vimdiff = "nvim -d";
      };
    }
  );

  macos.homeManager.home.sessionVariables.NEOVIDE_FRAME = "transparent";
  linux.homeManager.home.sessionVariables.NEOVIDE_FRAME = "none";
}
