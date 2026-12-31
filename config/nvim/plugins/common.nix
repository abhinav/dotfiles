{
  extpkgs,
  lib,
  pkgs,
  ...
}:
{
  imports =
    map
      (
        name:
        lib.nixvim.plugins.mkVimPlugin {
          inherit name;
          maintainers = [ ];
        }
      )
      [
        "rust-vim"
        "vim-python-pep8-indent"
      ];

  plugins = {
    direnv.enable = true;
    dropbar.enable = true;
    vim-python-pep8-indent = {
      enable = true;
      lazyLoad.settings.ft = "python";
    };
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
