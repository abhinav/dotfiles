{ lib, pkgs, ... }:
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
    pkgs.vimPlugins.vim-manpager
    pkgs.vimPlugins.vim-repeat
    pkgs.vimPlugins.vim-sleuth
    pkgs.vimPlugins.zoxide-vim

    # Plugins with explicit upstream pins.
    (pkgs.vimUtils.buildVimPlugin {
      pname = "visualrepeat";
      version = "unstable-8b79362a";
      src = pkgs.fetchFromGitHub {
        owner = "vim-scripts";
        repo = "visualrepeat";
        rev = "8b79362a6009f6433f3c147f0735bfb1d2c2c56c";
        hash = "sha256-a2bJ4p8xCbqd8SbOS9Cao7f3NtORBwa8itZiqWFEF8g=";
      };
    })
  ];
}
