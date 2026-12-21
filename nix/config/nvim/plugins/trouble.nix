{
  plugins.trouble = {
    enable = true;
    settings = {
      auto_close = true;
      auto_preview = false;
      keys = {
        q = "close";
        "<esc>" = "cancel";
        P = "toggle_preview";
      };
      # Don't complain if there are no diagnostics.
      warn_no_results = false;
      open_no_results = true;
    };
  };
  keymaps = [
    {
      mode = "n";
      key = "<leader>xx";
      action = "<Cmd>Trouble diagnostics toggle<CR>";
      options.desc = "Diagnostics list";
    }
    {
      mode = "n";
      key = "<leader>xl";
      action = "<Cmd>Trouble loclist toggle<CR>";
      options.desc = "Location list";
    }
    {
      mode = "n";
      key = "<leader>xq";
      action = "<Cmd>Trouble qflist toggle<CR>";
      options.desc = "Quickfix list";
    }
  ];
}
