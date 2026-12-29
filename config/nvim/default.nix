{ lib, config, ... }:
let
  inherit (import ../../lib lib) readModules;
  runtimeFiles = lib.concatMap lib.filesystem.listFilesRecursive [
    ./after
    ./ftdetect
    ./ftplugin
    ./lua
    ./plugin
  ];
in
{
  nixpkgs.source = config.flake.inputs.nixpkgs;
  imports = [
    ./options.nix
    ./spell.nix
    ./colorscheme.nix
    ./neovide.nix
    ./operator/grep.nix
  ]
  ++ readModules ./keymaps [ ]
  # Put install-only plugins in common.nix. Configured plugins have their own
  # .nix file or a directory with default.nix for accompanying Lua files.
  ++ readModules ./plugins [ ];

  globals.netrw_liststyle = 3; # Use the tree listing.

  autoCmd = [
    {
      event = [
        "FocusGained"
        "BufEnter"
      ];
      desc = "Check for external file changes on focus or buffer change";
      command = "checktime";
    }
  ];

  keymaps = [
    {
      mode = "n";
      key = "<leader>xn";
      action = "<Cmd>lua vim.diagnostic.jump({ count = 1, wrap = false })<CR>";
      options.desc = "Next diagnostic";
    }
    {
      mode = "n";
      key = "<leader>xN";
      action = "<Cmd>lua vim.diagnostic.jump({ count = -1, wrap = false })<CR>";
      options.desc = "Previous diagnostic";
    }
  ];

  wrapRc = false;

  # Link runtime files individually so other modules can add files in the same directories.
  extraFiles = lib.listToAttrs (
    map (
      source:
      lib.nameValuePair (lib.removePrefix "${toString ./.}/" (toString source)) {
        inherit source;
      }
    ) runtimeFiles
  );
}
