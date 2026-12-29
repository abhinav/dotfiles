{ extpkgs, pkgs, ... }:
{
  extraPlugins = [
    (pkgs.vimUtils.buildVimPlugin {
      pname = "deadcolumn";
      inherit (extpkgs.deadcolumn-nvim) src version;
    })
  ];
  extraConfigLua = ''
    require('deadcolumn').setup {
      modes = function(mode)
        -- This is the default modes setting plus 'n'.
        return mode:find('^[nictRss\x13]') ~= nil
      end,
      extra = {
        -- Highlight the column after textwidth as we approach it.
        follow_tw = '+1',
      },
    }
  '';
}
