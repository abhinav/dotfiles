{
  extpkgs,
  lib,
  pkgs,
  ...
}:
let
  codeview = pkgs.vimUtils.buildVimPlugin {
    pname = "codeview";
    inherit (extpkgs.codeview) src version;
  };
in
{
  imports = [
    (lib.nixvim.plugins.mkNeovimPlugin {
      name = "codeview";
      maintainers = [ ];
      package = lib.mkOption {
        type = lib.types.package;
        default = codeview;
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
