{
  plugins.todo-comments = {
    enable = true;
    settings = {
      signs = false; # Don't clutter the gutter.
    };
  };
  keymaps = [
    {
      mode = "n";
      key = "<leader>fT";
      action = "<Cmd>lua Snacks.picker.todo_comments()<CR>";
      options.desc = "Find TODO comments";
    }
    {
      mode = "n";
      key = "]t";
      action = "<Cmd>lua require('todo-comments').jump_next()<CR>";
      options.desc = "Next TODO comment";
    }
    {
      mode = "n";
      key = "[t";
      action = "<Cmd>lua require('todo-comments').jump_prev()<CR>";
      options.desc = "Previous TODO comment";
    }
  ];
}
