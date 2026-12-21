{ lib, pkgs, ... }:
{
  plugins.diffview = {
    enable = true;
    # Use the same fork that Neogit and the diff mappings expect.
    package = pkgs.vimPlugins.diffview-plus-nvim;
    settings = {
      use_icons = true;
      enhanced_diff_hl = true;
      keymaps = {
        view = [
          {
            mode = "n";
            key = "q";
            action = ":DiffviewClose<CR>";
            description = "Close diffview";
          }
          {
            mode = "n";
            key = "]f";
            action = lib.nixvim.mkRaw "actions.select_next_entry";
            description = "Open the diff for the next file";
          }
          {
            mode = "n";
            key = "[f";
            action = lib.nixvim.mkRaw "actions.select_prev_entry";
            description = "Open the diff for the previous file";
          }
        ];
        file_panel = [
          {
            mode = "n";
            key = "q";
            action = ":DiffviewClose<CR>";
            description = "Close diffview";
          }
          {
            mode = "n";
            key = "]f";
            action = lib.nixvim.mkRaw "actions.select_next_entry";
            description = "Open the diff for the next file";
          }
          {
            mode = "n";
            key = "[f";
            action = lib.nixvim.mkRaw "actions.select_prev_entry";
            description = "Open the diff for the previous file";
          }
        ];
        file_history_panel = [
          {
            mode = "n";
            key = "]f";
            action = lib.nixvim.mkRaw "actions.select_next_entry";
            description = "Open the diff for the next file";
          }
          {
            mode = "n";
            key = "[f";
            action = lib.nixvim.mkRaw "actions.select_prev_entry";
            description = "Open the diff for the previous file";
          }
        ];
      };
    };
    luaConfig.pre = ''
      local actions = require('diffview.actions')
    '';
  };

  extraFiles."lua/diffview_actions.lua".source = ./actions.lua;

  keymaps = [
    {
      mode = "n";
      key = "<leader>gdd";
      action.__raw = "require('diffview_actions').open_with_gitsigns_base";
      options.desc = "Diffview";
    }
    {
      mode = "n";
      key = "<leader>gda";
      action.__raw = "require('diffview_actions').prompt_for_base";
      options.desc = "Diffview (prompt)";
    }
    {
      mode = "n";
      key = "<leader>gdu";
      action = "<Cmd>DiffviewOpen @{upstream}<CR>";
      options.desc = "Diffview (upstream)";
    }
    {
      mode = "n";
      key = "<leader>gdp";
      action = "<Cmd>DiffviewOpen HEAD~<CR>";
      options.desc = "Diffview (parent commit)";
    }
    {
      mode = "n";
      key = "<leader>gdq";
      action = "<Cmd>DiffviewClose<CR>";
      options.desc = "Close Diffview";
    }
    {
      mode = "n";
      key = "<leader>gdh";
      action = "<Cmd>DiffviewFileHistory<CR>";
      options.desc = "File history";
    }
    {
      mode = "n";
      key = "<leader>gdf";
      action.__raw = "require('diffview_actions').open_current_file_history";
      options.desc = "File history (current buffer)";
    }
  ];
}
