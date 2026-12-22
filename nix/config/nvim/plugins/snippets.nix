{
  plugins = {
    friendly-snippets.enable = true;
    nvim-snippets = {
      enable = true;
      settings = {
        friendly_snippets = true;
        search_paths = [ "${../snippets}" ];
      };
    };
  };
}
