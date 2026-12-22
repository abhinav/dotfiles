{ lib, ... }:
{
  plugins.smart-splits = {
    enable = true;
    settings.move.at_edge = lib.nixvim.mkRaw "require('pane_navigation')";
  };
  keymaps = [
    {
      mode = "n";
      key = "<C-h>";
      action = "<Cmd>lua require('smart-splits').move_cursor_left()<CR>";
      options.silent = true;
      options.desc = "Navigate left";
    }
    {
      mode = "n";
      key = "<C-j>";
      action = "<Cmd>lua require('smart-splits').move_cursor_down()<CR>";
      options.silent = true;
      options.desc = "Navigate down";
    }
    {
      mode = "n";
      key = "<C-k>";
      action = "<Cmd>lua require('smart-splits').move_cursor_up()<CR>";
      options.silent = true;
      options.desc = "Navigate up";
    }
    {
      mode = "n";
      key = "<C-l>";
      action = "<Cmd>lua require('smart-splits').move_cursor_right()<CR>";
      options.silent = true;
      options.desc = "Navigate right";
    }
  ];
}
