{ lib, ... }:
let
  # withInactiveColor : String -> AttrSet
  # Style a component with Molokai's inactive section color.
  withInactiveColor =
    name:
    lib.nixvim.listToUnkeyedAttrs [ name ] // { color = lib.nixvim.mkRaw "custom_molokai.inactive.c"; };
in
{
  plugins.lualine = {
    enable = true;
    luaConfig.pre = ''
      local custom_molokai = require('lualine.themes.molokai')
      -- Get rid of the loud pink background.
      custom_molokai.normal.b = {fg = '#808080', bg = '#232526'}
    '';
    settings = {
      options.theme = lib.nixvim.mkRaw "custom_molokai";
      sections = {
        lualine_a = [ "mode" ];
        lualine_b = [
          "branch"
          "diff"
          "diagnostics"
        ];
        lualine_c = [ (withInactiveColor "filename") ];
        lualine_x = map withInactiveColor [
          "encoding"
          "fileformat"
          "filetype"
        ];
        lualine_y = [ "progress" ];
        lualine_z = [ "location" ];
      };
      inactive_sections = {
        lualine_a = [ ];
        lualine_b = [ ];
        lualine_c = [ "filename" ];
        lualine_x = [ "location" ];
        lualine_y = [ ];
        lualine_z = [ ];
      };
    };
  };
}
