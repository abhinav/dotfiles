{
  # Yank and paste operations preceded by <leader> should use the system clipboard.
  keymaps =
    map
      (
        binding:
        binding
        // {
          mode = [
            "n"
            "v"
          ];
        }
      )
      [
        {
          key = "<leader>y";
          action = ''"+y'';
          options.desc = "Yank to clipboard";
        }
        {
          key = "<leader>p";
          action = ''"+p'';
          options.desc = "Paste from clipboard (above)";
        }
        {
          key = "<leader>P";
          action = ''"+P'';
          options.desc = "Paste from clipboard (below)";
        }
      ];

  autoCmd = [
    {
      event = "TextYankPost";
      pattern = "*";
      desc = "Highlight yanked text";
      callback.__raw = ''
        function()
          vim.hl.hl_op { higroup = "IncSearch", timeout = 350 }
        end
      '';
    }
  ];
}
