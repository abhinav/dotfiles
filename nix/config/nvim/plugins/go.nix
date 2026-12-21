{ lib, pkgs, ... }:
import ../lazy-plugin.nix lib {
  package = pkgs.vimPlugins.go-nvim;
  ft = [
    "go"
    "gomod"
  ];
  # Set up the Go commands when the command line opens, even before a Go buffer.
  event = "CmdlineEnter";
  after.__raw = ''
    function()
      require('go').setup {
        trouble = true,
        lsp_inlay_hints = { enable = false },
      }
    end
  '';
}
