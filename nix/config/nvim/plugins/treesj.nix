{
  plugins.treesj = {
    enable = true;
    settings.use_default_keymaps = false;
  };

  keymaps = [
    {
      mode = "n";
      key = "<leader>jj";
      action = "<Cmd>TSJToggle<CR>";
      options.desc = "Toggle";
    }
    {
      mode = "n";
      key = "<leader>js";
      action = "<Cmd>TSJSplit<CR>";
      options.desc = "Split";
    }
    {
      mode = "n";
      key = "<leader>jJ";
      action = "<Cmd>TSJJoin<CR>";
      options.desc = "Join";
    }
  ];
}
