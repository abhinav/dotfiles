{ lib, ... }:
let
  # keymap : { mode ?, suffix, action, desc } -> AttrSet
  # Declare a Gitsigns binding under <leader>g. Defaults to normal mode.
  keymap =
    {
      mode ? "n",
      suffix,
      action,
      desc,
    }:
    {
      inherit mode action;
      key = "<leader>g${suffix}";
      options = {
        inherit desc;
        silent = true;
      };
    };

  # git : { suffix, command, desc } -> AttrSet
  # Bind a :Gitsigns command in normal mode.
  git =
    {
      suffix,
      command,
      desc,
    }:
    keymap {
      inherit suffix desc;
      action = "<Cmd>Gitsigns ${command}<CR>";
    };

  # luaAction : String -> RawLua
  # Resolve a callback from actions.lua for a Nixvim keymap.
  luaAction = expression: lib.nixvim.mkRaw ''require("gitsigns_actions").${expression}'';
in
{
  plugins.gitsigns = {
    enable = true;
    luaConfig.post = "require('gitsigns_actions').setup_toggles()";
  };

  extraFiles."lua/gitsigns_actions.lua".source = ./actions.lua;

  keymaps = [
    (keymap {
      suffix = "n";
      action = luaAction "next_hunk";
      desc = "Next hunk";
    })
    (keymap {
      suffix = "p";
      action = luaAction "previous_hunk";
      desc = "Previous hunk";
    })
    (git {
      suffix = "m";
      command = "blame_line full=true";
      desc = "Blame current line";
    })

    (git {
      suffix = "ha";
      command = "stage_hunk";
      desc = "Stage hunk";
    })
    (git {
      suffix = "hr";
      command = "reset_hunk";
      desc = "Reset hunk";
    })
    # In Visual mode, `:` passes the selected line range to Gitsigns.
    (keymap {
      mode = "v";
      suffix = "ha";
      action = ":Gitsigns stage_hunk<CR>";
      desc = "Stage hunk";
    })
    (keymap {
      mode = "v";
      suffix = "hr";
      action = ":Gitsigns reset_hunk<CR>";
      desc = "Reset hunk";
    })
    (git {
      suffix = "hp";
      command = "preview_hunk";
      desc = "Preview hunk";
    })
    (git {
      suffix = "hA";
      command = "stage_buffer";
      desc = "Stage buffer";
    })
    (git {
      suffix = "hR";
      command = "reset_buffer";
      desc = "Reset buffer";
    })

    # gb changes the base globally. gB changes it for the current buffer.
    (git {
      suffix = "bb";
      command = "reset_base true";
      desc = "Set base to index";
    })
    (git {
      suffix = "bu";
      command = "change_base @{upstream} true";
      desc = "Set base to upstream";
    })
    (git {
      suffix = "bp";
      command = "change_base HEAD~ true";
      desc = "Set base to parent commit";
    })
    (keymap {
      suffix = "ba";
      action = luaAction "prompt_base(true)";
      desc = "Set base to argument";
    })

    (git {
      suffix = "Bb";
      command = "reset_base";
      desc = "Set base to index (buffer)";
    })
    (git {
      suffix = "Bu";
      command = "change_base @{upstream}";
      desc = "Set base to upstream (buffer)";
    })
    (git {
      suffix = "Bp";
      command = "change_base HEAD~";
      desc = "Set base to parent commit (buffer)";
    })
    (keymap {
      suffix = "Ba";
      action = luaAction "prompt_base(false)";
      desc = "Set base to argument (buffer)";
    })
  ];
}
