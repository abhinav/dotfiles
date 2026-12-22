{
  plugins.cmp-cmdline.enable = true;
  plugins.cmp = {
    enable = true;
    luaConfig.pre = builtins.readFile ./mappings.lua;

    settings = {
      completion.keyword_length = 3;
      preselect = "cmp.PreselectMode.None";
      mapping = {
        "<Down>" = "{ i = cmp.mapping.select_next_item() }";
        "<C-n>" = "{ i = cmp.mapping.select_next_item() }";
        "<Up>" = "{ i = cmp.mapping.select_prev_item() }";
        "<C-p>" = "{ i = cmp.mapping.select_prev_item() }";

        # Ctrl-u/d: scroll docs of completion item if available.
        "<C-u>" = "cmp.mapping(cmp.mapping.scroll_docs(-4), { 'i', 'c' })";
        "<C-d>" = "cmp.mapping(cmp.mapping.scroll_docs(4), { 'i', 'c' })";

        # Tab/Shift-Tab: select or confirm a completion when the menu is visible,
        # otherwise jump between snippet positions or fall back to normal behavior.
        "<Tab>" = "cmp.mapping({ i = handleTab, s = handleTab })";
        "<S-Tab>" = "cmp.mapping(handleShiftTab, { 'i', 's' })";

        # Ctrl-Space: force completion.
        "<C-Space>" = "cmp.mapping(cmp.mapping.complete(), { 'i', 'c' })";

        # Ctrl-c: cancel completion.
        "<C-c>" =
          "cmp.mapping({ i = handleCancel(cmp.mapping.abort()), c = handleCancel(cmp.mapping.close()) })";

        # Enter: confirm completion.
        "<CR>" = "cmp.mapping.confirm({ select = false })";
      };
      sources = [
        {
          name = "nvim_lsp";
          group_index = 1;
        }
        {
          name = "nvim_lsp_signature_help";
          group_index = 1;
        }
        {
          name = "snippets";
          group_index = 1;
        }
        {
          name = "path";
          group_index = 2;
        }
        {
          name = "buffer";
          group_index = 2;
        }
        {
          name = "tmux";
          group_index = 2;
        }
      ];
    };

    filetype.markdown.sources = [
      {
        name = "omni";
        trigger_characters = [ "[[" ];
        keyword_length = 0;
        keyword_pattern = ''[[\w+]]'';
        group_index = 1;
      }
      {
        name = "snippets";
        group_index = 1;
      }
      {
        name = "buffer";
        group_index = 1;
      }
      {
        name = "tmux";
        group_index = 1;
      }
    ];
  };
}
