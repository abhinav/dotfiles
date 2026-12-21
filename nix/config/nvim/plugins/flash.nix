{ config, lib, ... }:
let
  # flashKeymap : { key, method, desc, mode ? } -> AttrSet
  # Bind a Flash method in normal, visual, and operator-pending modes by default.
  flashKeymap =
    {
      key,
      method,
      desc,
      mode ? [
        "n"
        "x"
        "o"
      ],
    }:
    {
      inherit key mode;
      plugin = lib.getName config.plugins.flash.package;
      action = "<Cmd>lua require('flash').${method}()<CR>";
      options.desc = desc;
    };
in
{
  plugins.flash = {
    enable = true;
    # Defer setup until the UI is ready or a Flash mapping is used.
    lazyLoad.settings.event = "DeferredUIEnter";
    settings = {
      # Don't mess with normal f/t motions.
      modes.char.enabled = false;
      highlight.matches = false;
    };
  };
  plugins.lz-n.keymaps = [
    (flashKeymap {
      key = "s";
      method = "jump";
      desc = "Flash jump";
    })
    (flashKeymap {
      key = "S";
      method = "treesitter";
      desc = "Flash treesitter";
    })
    # Use an operator followed by r and a search to apply it with a new motion.
    (flashKeymap {
      key = "r";
      method = "remote";
      mode = "o";
      desc = "Flash remote operator";
    })
    (flashKeymap {
      key = "R";
      method = "treesitter_search";
      mode = [
        "o"
        "x"
      ];
      desc = "Treesitter Search";
    })
  ];
}
