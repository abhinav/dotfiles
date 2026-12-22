{ lib, ... }:
{
  imports = import ../../../lib/read-modules.nix lib ./. [ "default.nix" ];

  keymaps = [
    {
      mode = "n";
      key = "<leader>qq";
      action = ":qa<CR>";
      options.desc = "Quit all";
    }
    # Disable Ex mode from Q.
    {
      mode = "n";
      key = "Q";
      action = "<Nop>";
    }
    # Clear highlight after search.
    {
      mode = "n";
      key = "<CR>";
      action = ":nohlsearch<CR><CR>";
      options.silent = true;
    }
  ]
  # Disable horizontal mouse scrolling.
  ++
    map
      (key: {
        mode = [
          "i"
          "v"
          "n"
        ];
        inherit key;
        action = "<Nop>";
      })
      [
        "<ScrollWheelLeft>"
        "<ScrollWheelRight>"
        "<S-ScrollWheelLeft>"
        "<S-ScrollWheelRight>"
      ];
}
