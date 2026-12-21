{
  plugins.neogit = {
    enable = true;
    settings = {
      remember_settings = false;
      graph_style = "kitty";
      # also works in Ghostty
      # Don't auto-enter insert mode when committing.
      disable_insert_on_commit = true;
      integrations = {
        diffview = true;
        snacks = true;
      };
    };
  };
  keymaps = [
    {
      mode = "n";
      key = "<leader>gg";
      action = "<Cmd>lua require('neogit').open({ cwd = vim.fn.expand('%:p:h') })<CR>";
      options.desc = "Open neogit";
    }
  ];
}
