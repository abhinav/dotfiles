{
  keymaps = [
    {
      mode = "n";
      key = "<leader>tt";
      action = ":tabnew<CR>";
      options = {
        desc = "New tab";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>td";
      action = ":tabclose<CR>";
      options = {
        desc = "Close tab";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>tn";
      action = ":tabnext<CR>";
      options = {
        desc = "Next tab";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>tN";
      action = ":tabprevious<CR>";
      options = {
        desc = "Previous tab";
        silent = true;
      };
    }
  ];
}
