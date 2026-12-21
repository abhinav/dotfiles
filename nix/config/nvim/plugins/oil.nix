{
  plugins.oil = {
    enable = true;
    settings = {
      skip_confirm_for_simple_edits = true;
      prompt_save_on_select_new_entry = false;
      use_default_keymaps = false;
      # Notify the LSP when files are renamed.
      lsp_file_methods.enabled = true;
      view_options = {
        show_hidden = true;
      };
      keymaps = {
        "g?" = "actions.show_help";
        "<CR>" = "actions.select";
        "<C-v>" = "actions.select_vsplit";
        "<C-s>" = "actions.select_split";
        "<C-t>" = "actions.select_tab";
        "<C-p>" = "actions.preview";
        "<C-c>" = "actions.close";
        "<C-r>" = "actions.refresh";
        "-" = "actions.parent";
        "`" = "actions.cd";
        "." = "actions.toggle_hidden";
      };
    };
    luaConfig.post = ''
      -- https://github.com/stevearc/oil.nvim/issues/234
      vim.api.nvim_create_autocmd("BufLeave", {
        pattern  = "oil:///*",
        callback = function ()
          vim.cmd("cd .")
        end
      })

      -- https://github.com/stevearc/oil.nvim/issues/44
      vim.cmd.cabbr({ args = {
        "<expr>",
        "%",
        "&filetype == 'oil' ? bufname('%')[6:-2] : '%'",
      } })
    '';
  };
  keymaps = [
    {
      mode = "n";
      key = "-";
      action = "<Cmd>Oil<CR>";
      options.desc = "Open parent directory";
    }
  ];
}
