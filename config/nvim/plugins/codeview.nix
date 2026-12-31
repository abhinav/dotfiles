{
  extpkgs,
  lib,
  ...
}:
{
  imports = [
    (lib.nixvim.plugins.mkNeovimPlugin {
      name = "codeview";
      maintainers = [ ];
      package = lib.mkOption {
        type = lib.types.package;
        default = extpkgs.codeview.mkVimPlugin { };
        description = "Codeview plugin package.";
      };
    })
  ];

  plugins.codeview = {
    enable = true;
    lazyLoad.settings.cmd = "Codeview";
    settings.diff.style = "split";
  };
}
