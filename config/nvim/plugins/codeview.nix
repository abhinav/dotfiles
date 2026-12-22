{ lib, pkgs, ... }:
let
  codeview = pkgs.vimUtils.buildVimPlugin {
    pname = "codeview";
    version = "unstable-b48d748d";
    src = pkgs.fetchFromGitHub {
      owner = "chaosteil";
      repo = "codeview";
      rev = "b48d748d64f157e3fbdf9accccbab7f1459c68dc";
      hash = "sha256-Mp67tKwdlStmiN59qH0eVBBBWDPmipc7AtG+pMbEUuo=";
    };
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
