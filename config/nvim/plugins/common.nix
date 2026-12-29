{
  extpkgs,
  lib,
  pkgs,
  ...
}:
let
  lazyPlugin = import ../lazy-plugin.nix lib;
in
{
  imports = [
    (lazyPlugin {
      package = pkgs.vimPlugins.vim-python-pep8-indent;
      ft = "python";
    })
  ];

  plugins = {
    direnv.enable = true;
    dropbar.enable = true;
  };

  extraPlugins = [
    pkgs.vimPlugins.vim-abolish
    pkgs.vimPlugins.vim-fetch
    pkgs.vimPlugins.vim-husk
    pkgs.vimPlugins.vim-repeat
    pkgs.vimPlugins.vim-sleuth
    pkgs.vimPlugins.zoxide-vim

    # Plugins with explicit upstream pins.
    (pkgs.vimUtils.buildVimPlugin {
      pname = "visualrepeat";
      inherit (extpkgs.visualrepeat) src version;
    })
  ];
}
