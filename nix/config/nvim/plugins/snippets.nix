{ pkgs, ... }:
{
  plugins = {
    friendly-snippets.enable = true;
    nvim-snippets = {
      enable = true;
      settings.friendly_snippets = true;
    };
  };

  extraPlugins = [ pkgs.vimPlugins.nvim-scissors ];
  extraConfigLua = "require('scissors').setup()";
}
