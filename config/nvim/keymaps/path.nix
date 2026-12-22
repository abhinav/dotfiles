{
  keymaps = [
    {
      mode = "n";
      key = "<leader>fy";
      options.desc = "Copy relative file path to clipboard";
      action.__raw = ''
        function()
          local filepath = vim.fn.expand("%")
          if filepath == "" then
            Snacks.notify.warn("No file path", { title = "Yank buffer path" })
            return
          end

          -- The buffer path is usually relative. Shorten absolute paths under the cwd too.
          if string.sub(filepath, 1, 1) == "/" then
            local cwd = vim.fn.getcwd() .. "/"
            if string.sub(filepath, 1, #cwd) == cwd then
              filepath = string.sub(filepath, #cwd + 1)
            end
          end

          vim.fn.setreg("+", filepath)
          Snacks.notify.info("Copied: " .. filepath, { title = "Yank buffer path" })
        end
      '';
    }
  ];
}
