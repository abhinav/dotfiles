{ lib, ... }:
{
  plugins.snacks = {
    enable = true;
    settings = {
      bigfile.enabled = true; # Disable expensive features for big files.
      notifier.enabled = true; # Prettier notifications.
      scratch.enabled = true; # Easily create scratch buffers.
      quickfile.enabled = true; # Render files before loading plugins.
      terminal.enabled = true;
      toggle.enabled = true;

      # Sidebar file explorer. Oil handles directory buffers.
      explorer.replace_netrw = false;

      # Fuzzy finder.
      picker = {
        win.input.keys."<Esc>" = {
          __unkeyed-1 = "close";
          mode = [
            "n"
            "i"
          ];
        };
        sources.explorer = {
          # In input mode, clear the search and focus the list.
          # In normal mode, leave the explorer open on Esc.
          win.input.keys."<Esc>" = {
            __unkeyed-1 = lib.nixvim.mkRaw ''
              function()
                local current = Snacks.picker.get({source = 'explorer'})[1]
                current.input:set("")
                current:refresh()
                Snacks.picker.actions.focus_list(current)
              end
            '';
            mode = [ "i" ];
          };
          win.list.keys."<Esc>" = false;
        };
      };

      # Kitty image protocol support.
      image.math.enabled = false;

      # Link to the current file in its Git repository.
      gitbrowse = {
        enabled = true;
        notify = false;
        open = lib.nixvim.mkRaw ''
          function(url)
            -- Copy the URL to the clipboard and notify the user.
            vim.fn.setreg('+', url)
            Snacks.notify.info('Copied to clipboard:\n' .. url, { title = 'gitbrowse' })
          end
        '';
      };
    };

    luaConfig.post = ''
      -- Never animate.
      vim.g.snacks_animate = false

      -- In terminals Ctrl+/ often sends Ctrl+_. Use Super+/ in Neovide,
      -- where Ctrl+/ can beep. https://github.com/neovide/neovide/issues/2984
      do
        local key = vim.g.neovide and '<D-/>' or '<C-_>'
        vim.keymap.set('n', key, function()
          Snacks.explorer.open()
        end, { desc = 'Show file explorer' })
      end

      -- :Notifications to view past notifications.
      vim.api.nvim_create_user_command('Notifications', function()
        Snacks.notifier.show_history()
      end, {desc = 'Show past notifications'})

      -- Toggle shortcuts under <leader>u.
      Snacks.toggle.option('spell', {name = 'Spell checking'}):map('<leader>uz')
      Snacks.toggle.diagnostics():map('<leader>ux')
      Snacks.toggle.inlay_hints():map('<leader>uli')
      Snacks.toggle.indent():map('<leader>ui')
      Snacks.toggle.dim():map('<leader>ud')
    '';
  };

  keymaps = [
    {
      mode = [
        "n"
        "v"
      ];
      key = "<leader>gy";
      action = "<Cmd>lua Snacks.gitbrowse()<CR>";
      options.desc = "Git: Copy link to file";
    }
    {
      mode = "n";
      key = "<leader>.";
      action = "<Cmd>lua Snacks.scratch()<CR>";
      options.desc = "Toggle scratch buffer";
    }
    {
      mode = "n";
      key = "<leader>f.";
      action = "<Cmd>lua Snacks.scratch.select()<CR>";
      options.desc = "Toggle scratch buffer";
    }
    # File, buffer, help, recent, and Tree-sitter pickers under <leader>f.
    {
      mode = "n";
      key = "<leader>ff";
      action = "<Cmd>lua Snacks.picker.files()<CR>";
      options.desc = "Find files";
    }
    {
      mode = "n";
      key = "<leader>FF";
      action = "<Cmd>lua Snacks.picker.files({ cwd = vim.fn.expand('%:p:h') })<CR>";
      options.desc = "Find files (buffer directory)";
    }
    {
      mode = "n";
      key = "<leader>fb";
      action = lib.nixvim.mkRaw ''
        function()
          Snacks.picker.buffers({
            current = false,
            win = { input = { keys = { ['<C-d>'] = { 'bufdelete', mode = { 'n', 'i' } } } } },
          })
        end
      '';
      options.desc = "Find buffers";
    }
    {
      mode = "n";
      key = "<leader>fh";
      action = "<Cmd>lua Snacks.picker.help()<CR>";
      options.desc = "Find help";
    }
    {
      mode = "n";
      key = "<leader>fr";
      action = "<Cmd>lua Snacks.picker.recent()<CR>";
      options.desc = "Find recent files";
    }
    {
      mode = "n";
      key = "<leader>ft";
      action = "<Cmd>lua Snacks.picker.treesitter()<CR>";
      options.desc = "Find treesitter symbols";
    }
    {
      mode = "n";
      key = "<leader>/";
      action = "<Cmd>lua Snacks.picker.grep()<CR>";
      options.desc = "Find in files";
    }
    {
      mode = "n";
      key = "<leader>?";
      action = "<Cmd>lua Snacks.picker.grep({ dirs = { vim.fn.expand('%:p:h') } })<CR>";
      options.desc = "Find in files (buffer directory)";
    }
    {
      mode = "n";
      key = "<leader>:";
      action = "<Cmd>lua Snacks.picker.commands()<CR>";
      options.desc = ''Find ":" commands'';
    }
  ];
}
