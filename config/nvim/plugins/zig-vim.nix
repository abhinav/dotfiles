{ lib, pkgs, ... }:
import ../lazy-plugin.nix lib {
  package = pkgs.vimPlugins.zig-vim;
  ft = "zig";
  # Set the autosave flag before loading the plugin's ftplugin.
  before.__raw = ''
    function()
      if vim.env.VIM_ZLS_DISABLED then
        vim.g.zig_fmt_autosave = 0
      end
    end
  '';
}
