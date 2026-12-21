{ pkgs, ... }:
{
  extraPlugins = [ pkgs.vimPlugins.other-nvim ];
  extraConfigLua = ''
    require('other-nvim').setup {
      mappings = {'golang', 'python', 'rust'},
      showMissingFiles = true,
      style = { newFileIndicator = '(+)' },
    }
  '';
  keymaps = [
    {
      mode = "n";
      key = "<leader>eaa";
      action = "<Cmd>Other<CR>";
      options.silent = true;
      options.desc = "Open alternate file";
    }
    {
      mode = "n";
      key = "<leader>eav";
      action = "<Cmd>OtherVSplit<CR>";
      options.silent = true;
      options.desc = "Open alternate file (vertical split)";
    }
    {
      mode = "n";
      key = "<leader>eas";
      action = "<Cmd>OtherSplit<CR>";
      options.silent = true;
      options.desc = "Open alternate file (split)";
    }
    {
      mode = "n";
      key = "<leader>eat";
      action = "<Cmd>OtherTabNew<CR>";
      options.silent = true;
      options.desc = "Open alternate file (tab)";
    }
  ];
}
