{
  plugins.visual-multi.enable = true;
  keymaps = [
    {
      mode = [ "n" ];
      key = "<M-S-j>";
      action = "<Plug>(VM-Add-Cursor-Down)";
      options.desc = "Add cursor (down)";
    }
    {
      mode = [ "n" ];
      key = "<M-S-k>";
      action = "<Plug>(VM-Add-Cursor-Up)";
      options.desc = "Add cursor (up)";
    }
    {
      mode = [
        "n"
        "v"
      ];
      key = "<C-n>";
      action = "<Plug>(VM-Find-Under)";
      options.desc = "Add cursor (matching)";
    }
    {
      mode = [ "n" ];
      key = "\\\\A";
      action = "<Plug>(VM-Visual-All)";
      options.desc = "Select all matching";
    }
    {
      mode = [ "n" ];
      key = "\\\\/";
      action = "<Plug>(VM-Visual-Regex)";
      options.desc = "Select all matching regex";
    }
  ];
}
