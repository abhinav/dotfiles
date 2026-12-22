{
  plugins.none-ls = {
    enable = true;
    sources = {
      diagnostics = {
        actionlint.enable = true;
        buf.enable = true;
        golangci_lint = {
          enable = true;
          settings.condition.__raw = ''
            function()
              return not vim.env.VIM_GOLANGCI_LINT_DISABLED
            end
          '';
        };
      };
      formatting = {
        buf.enable = true;
        shfmt.enable = true;
      };
    };
  };
}
