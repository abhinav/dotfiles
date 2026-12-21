{
  extraConfigLuaPre = ''
    if vim.g.neovide then
      vim.opt.guifont = "IoskeleyMonoTerm Nerd Font:h14"
      vim.opt.linespace = -1
      vim.g.neovide_cursor_animation_length = 0.00
      vim.g.neovide_cursor_animate_command_line = false
      vim.g.neovide_scroll_animation_length = 0.1
      -- Treat alt as Meta instead of sending special characters.
      vim.g.neovide_input_macos_option_key_is_meta = "both"
      vim.g.neovide_input_use_logo = true -- Use Win/MacOS/Super key

      -- Support adjusting scale factor with Cmd = and Cmd -.
      local function adjust_scale_factor(delta)
        vim.g.neovide_scale_factor = vim.g.neovide_scale_factor * delta
      end
      vim.keymap.set('n', '<D-=>', function()
        adjust_scale_factor(1.25)
      end, { desc = "Increase scale factor" })
      vim.keymap.set('n', '<D-->', function()
        adjust_scale_factor(1/1.25)
      end, { desc = "Decrease scale factor" })
      vim.keymap.set('n', '<D-0>', function()
        vim.g.neovide_scale_factor = 1.0
      end, { desc = "Reset scale factor" })

      -- Super+C/V for copy-paste.
      vim.keymap.set({'n', 'v'}, '<D-c>', '"+y')
      vim.keymap.set({'n', 'v'}, '<D-v>', '"+p')
      vim.keymap.set({'c', 'i'}, '<D-v>', '<ESC>"+p')
      vim.keymap.set('t', '<D-v>', [[<C-\><C-n>"+Pi]])

      -- Super+T, W, Left, Right for tab navigation.
      vim.keymap.set('n', '<D-t>', ':tabnew<CR>', { desc = "New tab" })
      vim.keymap.set('n', '<D-w>', ':tabclose<CR>', { desc = "Close tab" })
      vim.keymap.set('n', '<D-Left>', ':tabprevious<CR>', { desc = "Previous tab" })
      vim.keymap.set('n', '<D-Right>', ':tabnext<CR>', { desc = "Next tab" })
    end
  '';
}
