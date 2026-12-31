{ lib, ... }:
{
  imports = [
    (lib.nixvim.plugins.mkNeovimPlugin {
      name = "go-nvim";
      moduleName = "go";
      maintainers = [ ];
    })
  ];

  plugins.go-nvim = {
    enable = true;
    lazyLoad.settings = {
      ft = [
        "go"
        "gomod"
      ];
      # Set up the Go commands when the command line opens, even before a Go buffer.
      event = "CmdlineEnter";
    };
    settings = {
      trouble = true;
      lsp_inlay_hints.enable = false;
    };
  };
}
