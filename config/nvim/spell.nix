{ hmConfig, ... }:
{
  opts = {
    spell = true;
    spelloptions = [
      "noplainbuffer" # Don't check spelling in plain buffers.
      "camel" # Check camelCase words.
    ];

    # By default, only add the user-level spellfile.
    # An autocommand adds the project-local file.
    spellfile = "${hmConfig.xdg.configHome}/nvim/spell/en.utf-8.add";
  };

  autoCmd = [
    {
      event = "FileType";
      pattern = [
        "help"
        "man"
        "qf"
        "oil"
        "gitrebase"
      ];
      command = "setlocal nospell";
      desc = "Disable spell checking for utility buffers";
    }
    {
      event = "TermOpen";
      command = "setlocal nospell";
      desc = "Disable spell checking in terminals";
    }
    {
      event = "BufReadPost";
      desc = "Set up project-local spell file";
      callback.__raw = ''
        function(event)
          local root_dir = vim.fs.root(event.buf, ".git")

          -- If the repository is HOME, use only the user-level spellfile.
          if root_dir == vim.env.HOME then
            return
          end

          -- Use the project dictionary, or look in the current directory outside a repository.
          local project_spellfile = ".vimspell.en.utf-8.add"
          if root_dir then
            project_spellfile = vim.fs.joinpath(root_dir, project_spellfile)
          end

          -- Include a new dictionary so the built-in zg can create it.
          local buffer_options = vim.bo[event.buf]
          buffer_options.spellfile = project_spellfile .. "," .. buffer_options.spellfile
        end
      '';
    }
  ];

  keymaps = [
    {
      mode = "n";
      key = "<leader>zg";
      options.desc = "Add as good word (global list)";
      action.__raw = ''
        function()
          -- The user-level spellfile is last, after any project dictionary.
          local dictionary = #vim.opt_local.spellfile:get()
          local badword = vim.fn.spellbadword()[1]
          if badword ~= "" then
            vim.cmd(dictionary .. "spellgood " .. badword)
          end
        end
      '';
    }
    {
      mode = "n";
      key = "<leader>zw";
      options.desc = "Add as bad word (global list)";
      action.__raw = ''
        function()
          local dictionary = #vim.opt_local.spellfile:get()
          local word = vim.fn.expand("<cword>")
          vim.cmd(dictionary .. "spellwrong " .. word)
        end
      '';
    }
  ];

  extraConfigLuaPre = ''
    -- Use dictionary for completion suggestions.
    vim.opt.complete:append('kspell')
  '';
}
