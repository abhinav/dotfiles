{
  extpkgs,
  lib,
  ...
}:
{
  imports = [
    (lib.nixvim.plugins.mkNeovimPlugin {
      name = "deadcolumn";
      maintainers = [ ];
      package = lib.mkOption {
        type = lib.types.package;
        default = extpkgs.deadcolumn-nvim.mkVimPlugin { pname = "deadcolumn"; };
        description = "Deadcolumn plugin package.";
      };
    })
  ];

  plugins.deadcolumn = {
    enable = true;
    settings = {
      # This is the default modes setting plus 'n'.
      modes.__raw = ''
        function(mode)
          return mode:find('^[nictRss\x13]') ~= nil
        end
      '';
      # Highlight the column after textwidth as we approach it.
      extra.follow_tw = "+1";
    };
  };
}
