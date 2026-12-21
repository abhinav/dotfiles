{
  plugins.mini = {
    enable = true;
    modules = {
      align = { };
      jump = { };
      surround = {
        mappings = {
          add = "<leader>sa";
          delete = "<leader>sd";
          find = "";
          find_left = "";
          highlight = "";
          replace = "<leader>sr";
          update_n_lines = "";
        };
        n_lines = 100;
      };
      trailspace = { };
    };
  };
}
