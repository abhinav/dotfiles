let
  # openTerminal : { key, position, desc } -> AttrSet
  # Open an interactive Snacks terminal on the requested side of the window.
  openTerminal =
    {
      key,
      position,
      desc,
    }:
    {
      mode = "n";
      inherit key;
      action.__raw = ''
        function()
          Snacks.terminal.open(nil, {
            win = { position = "${position}" },
            interactive = true,
          })
        end
      '';
      options = {
        inherit desc;
        silent = true;
      };
    };

  # terminalSplit : { key, desc } -> AttrSet
  # Leave terminal mode and move to the split selected by the given control key.
  terminalSplit =
    { key, desc }:
    {
      mode = "t";
      inherit key;
      action = ''<C-\><C-n><C-W>${key}'';
      options.desc = desc;
    };
in
{
  keymaps = [
    (openTerminal {
      key = "<leader>TT";
      position = "right";
      desc = "New terminal in a vertical split";
    })
    (openTerminal {
      key = "<leader>TH";
      position = "bottom";
      desc = "New terminal in a horizontal split";
    })
    {
      mode = "n";
      key = "<F9>";
      options = {
        desc = "Open tmux split in current buffer's directory";
        silent = true;
      };
      action.__raw = ''
        function()
          local in_tmux = vim.env.TMUX ~= nil and not vim.g.neovide

          local buffer_dir = vim.fn.expand("%:p:h")
          if buffer_dir == "" or buffer_dir == "." then
            buffer_dir = vim.fn.getcwd()
          end

          -- Use a tmux split when available in the terminal. Use Snacks in Neovide.
          if in_tmux then
            vim.fn.system({ "tmux", "split-window", "-h", "-c", buffer_dir })
          else
            Snacks.terminal.open(nil, {
              cwd = buffer_dir,
              win = { position = "right" },
              interactive = true,
            })
          end
        end
      '';
    }
    {
      mode = "t";
      key = "<M-Esc>";
      action = ''<C-\><C-n>'';
      options.desc = "Exit terminal insert mode";
    }
    (terminalSplit {
      key = "<C-J>";
      desc = "Move to split below";
    })
    (terminalSplit {
      key = "<C-K>";
      desc = "Move to split above";
    })
    (terminalSplit {
      key = "<C-L>";
      desc = "Move to split right";
    })
    (terminalSplit {
      key = "<C-H>";
      desc = "Move to split left";
    })
  ];

  autoCmd = [
    {
      event = "TermOpen";
      pattern = "*";
      desc = "Enter insert mode in new terminals";
      command = "startinsert";
    }
  ];
}
