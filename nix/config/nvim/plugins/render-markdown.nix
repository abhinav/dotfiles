{
  plugins.render-markdown = {
    enable = true;
    settings = {
      completions.lsp.enabled = true;
      preset = "obsidian";
      pipe_table.style = "normal";
      heading = {
        sign = false;
        icons = [ ];
      };
    };
  };
}
