{ pkgs, ... }:
{
  extraPlugins = [
    (pkgs.vimUtils.buildVimPlugin {
      pname = "deadcolumn";
      version = "unstable-3610f79f";
      src = pkgs.fetchFromGitHub {
        owner = "Bekaboo";
        repo = "deadcolumn.nvim";
        rev = "3610f79f69d0a1c5be2f00c567474a4577bd4ca8";
        hash = "sha256-w7rNw6nZvZQzjyqzX2DJ3a+n1c1re6KFFZx3KoB1vHk=";
      };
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
