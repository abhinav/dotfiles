{
  home =
    { extpkgs, pkgs, ... }:
    {
      programs.nixvim = {
        enable = true;
        imports = [ ../config/nvim ];
        _module.args = { inherit extpkgs; };
      };

      home.sessionVariables = {
        EDITOR = "nvim";
        HOMEBREW_EDITOR = "nvim";
        MANPAGER = "nvim -c 'set ts=8 nolist nonu nornu noru ls=1' +Man!";

        NEOVIDE_MULTIGRID = "1";
        NEOVIDE_FRAME = if pkgs.stdenv.hostPlatform.isDarwin then "transparent" else "none";
      };

      home.shellAliases = {
        vi = "nvim";
        vim = "nvim";
        vimdiff = "nvim -d";
      };
    };
}
