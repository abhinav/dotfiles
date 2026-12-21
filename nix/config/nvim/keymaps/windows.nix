{
  keymaps = [
    {
      mode = "n";
      key = "<leader>wd";
      action = "<C-W>c";
      options = {
        desc = "Delete window";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>wv";
      action = "<C-W>v";
      options = {
        desc = "Split window vertically";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>ws";
      action = "<C-W>s";
      options = {
        desc = "Split window horizontally";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>wo";
      action = "<C-W>o";
      options = {
        desc = "Hide all other windows";
        silent = true;
      };
    }
  ];
}
