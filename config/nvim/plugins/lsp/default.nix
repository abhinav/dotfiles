{ lib, pkgs, ... }:
{
  plugins.lspconfig.enable = true;
  extraPlugins = [ pkgs.vimPlugins.lsp-colors-nvim ];

  lsp = {
    servers = {
      "*".config = {
        # Nixvim's automatic cmp capability setup targets the legacy LSP API.
        capabilities.__raw = "require('cmp_nvim_lsp').default_capabilities()";
        # Don't spam LSP with changes. Wait a second between updates.
        flags.debounce_text_changes = 1000;
      };
    }
    //
      lib.mapAttrs
        (
          _: server:
          {
            # Always prefer language servers already on PATH.
            packageFallback = true;
          }
          // server
        )
        {
          bashls.enable = true;
          pylsp.enable = true;

          gopls = {
            enable = true;
            config = {
              cmd = [
                "gopls"
                "-remote=auto"
              ];
              settings.gopls = {
                gofumpt = true;
                staticcheck = true;
                hints = {
                  compositeLiteralFields = true;
                  parameterNames = true;
                };
                analyses = {
                  # "x.foo = y" when x is a struct value
                  # and not propagated or used afterwards.
                  unusedwrite = true;
                  # Finds some common nil deref issues. This check is resource-heavy.
                  nilness = true;
                };
              };
            };
          };

          zls.enable = true;
          rust_analyzer = {
            enable = true;
            config.settings."rust-analyzer" = {
              completion.postfix.enable = false;
              checkOnSave = true;
            };
          };
        }
    //
      lib.mapAttrs
        (
          _: server:
          {
            # Optional servers that are not installed by default.
            # To use, they must be installed on PATH or via nixpkgs.
            package = null;
          }
          // server
        )
        {
          starpls.enable = true;
        };

    # Use LSP omnifunc even if a filetype plugin set its own.
    onAttach = "vim.bo[bufnr].omnifunc = 'v:lua.vim.lsp.omnifunc'";

    keymaps =
      lib.nixvim.keymaps.mkKeymaps
        {
          mode = "n";
          options.silent = true;
        }
        [
          {
            key = "gd";
            lspBufAction = "definition";
            options.desc = "Go to definition";
          }
          {
            key = "gD";
            action = "<Cmd>vsplit<CR><Cmd>lua vim.lsp.buf.definition()<CR>";
            options.desc = "Go to definition (vertical)";
          }

          # Remap Neovim's built-in LSP mappings to take advantage of Snacks picker.
          {
            key = "grr";
            action = "<Cmd>lua Snacks.picker.lsp_references()<CR>";
            options.desc = "Find references";
          }
          {
            key = "gri";
            action = "<Cmd>lua Snacks.picker.lsp_implementations()<CR>";
            options.desc = "Find implementations";
          }
          {
            key = "gO";
            action = "<Cmd>lua Snacks.picker.lsp_symbols()<CR>";
            options.desc = "Find symbols (document)";
          }

          # Built-in mappings also include K for documentation, grn for rename,
          # gra for code actions, and Ctrl-S for signature help.
          {
            key = "grf";
            lspBufAction = "format";
            options.desc = "Reformat file";
          }
        ];
  };
}
