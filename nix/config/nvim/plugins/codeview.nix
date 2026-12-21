{ lib, pkgs, ... }:
import ../lazy-plugin.nix lib {
  package = pkgs.vimUtils.buildVimPlugin {
    pname = "codeview";
    version = "unstable-b48d748d";
    src = pkgs.fetchFromGitHub {
      owner = "chaosteil";
      repo = "codeview";
      rev = "b48d748d64f157e3fbdf9accccbab7f1459c68dc";
      hash = "sha256-Mp67tKwdlStmiN59qH0eVBBBWDPmipc7AtG+pMbEUuo=";
    };
  };
  cmd = "Codeview";
  after.__raw = ''
    function()
      require('codeview').setup { diff = { style = 'split' } }
    end
  '';
}
