{ lib, ... }:
{
  # Window management submode.
  plugins.hydra = {
    enable = true;
    hydras = [
      {
        name = "Window";
        mode = "n";
        body = "<C-w>";
        heads = [
          # Navigate
          [
            "h"
            ("<Cmd>wincmd h<CR>")
            {
              exit = true;
            }
          ]
          [
            "j"
            ("<Cmd>wincmd j<CR>")
            {
              exit = true;
            }
          ]
          [
            "k"
            ("<Cmd>wincmd k<CR>")
            {
              exit = true;
            }
          ]
          [
            "l"
            ("<Cmd>wincmd l<CR>")
            {
              exit = true;
            }
          ]
          # Resize
          [
            "<C-h>"
            (lib.nixvim.mkRaw "function() require('smart-splits').resize_left(10) end")
          ]
          [
            "<C-l>"
            (lib.nixvim.mkRaw "function() require('smart-splits').resize_right(10) end")
          ]
          [
            "<C-j>"
            (lib.nixvim.mkRaw "function() require('smart-splits').resize_down(10) end")
          ]
          [
            "<C-k>"
            (lib.nixvim.mkRaw "function() require('smart-splits').resize_up(10) end")
          ]
          [
            "="
            ("<Cmd>wincmd =<CR>")
            {
              desc = "Equalize splits";
              exit = true;
            }
          ]
          # Split
          [
            "s"
            ("<Cmd>split<CR>")
          ]
          [
            "v"
            ("<Cmd>vsplit<CR>")
          ]
          # Others
          [
            "c"
            ("<Cmd>close<CR>")
          ]
          [
            "o"
            ("<Cmd>wincmd o<CR>")
            {
              exit = true;
            }
          ]
        ];
      }
    ];
  };
}
