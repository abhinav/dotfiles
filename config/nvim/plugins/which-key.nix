{ lib, ... }:
let
  # leaderSpec : String -> AttrSet -> AttrSet
  # Define a WhichKey entry under <leader> for normal and visual modes.
  leaderSpec =
    suffix: options:
    lib.nixvim.listToUnkeyedAttrs [ "<leader>${suffix}" ]
    // {
      mode = [
        "n"
        "v"
      ];
    }
    // options;
in
{
  plugins.which-key = {
    enable = true;
    settings.spelling.enabled = true;
    settings.spec = [
      (leaderSpec "a" { group = "+ai"; })
      (leaderSpec "g" { group = "git"; })
      (leaderSpec "gd" { group = "+diff"; })
      (leaderSpec "gb" { desc = "+change base"; })
      (leaderSpec "gB" { desc = "+change base (buffer)"; })
      (leaderSpec "gh" { desc = "+hunk"; })
      (leaderSpec "e" { group = "+edit"; })
      (leaderSpec "ea" { group = "+alternate"; })
      (leaderSpec "T" { group = "+terminals"; })
      (leaderSpec "b" { group = "+buffer"; })
      (leaderSpec "f" { group = "+find"; })
      (leaderSpec "j" { group = "+join/split"; })
      (leaderSpec "q" { group = "+quit"; })
      (leaderSpec "u" { group = "+toggles"; })
      (leaderSpec "ul" { group = "+lsp"; })
      (leaderSpec "ug" { group = "+git"; })
      (leaderSpec "s" { group = "+surround"; })
      (leaderSpec "t" { group = "+tabs"; })
      (leaderSpec "w" { group = "+windows"; })
      (leaderSpec "x" { group = "+diagnostics"; })
    ];
  };
}
