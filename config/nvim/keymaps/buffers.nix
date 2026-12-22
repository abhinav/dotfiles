{
  keymaps = [
    {
      mode = "n";
      key = "<leader>bd";
      action.__raw = "function() Snacks.bufdelete() end";
      options = {
        desc = "Delete buffer";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>bD";
      action.__raw = "function() Snacks.bufdelete({ force = true }) end";
      options = {
        desc = "Delete buffer (force)";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>bn";
      action = ":bn<CR>";
      options = {
        desc = "Next buffer";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>bN";
      action = ":bN<CR>";
      options = {
        desc = "Previous buffer";
        silent = true;
      };
    }
  ];
}
