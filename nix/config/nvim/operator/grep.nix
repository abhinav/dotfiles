{
  extraFiles."lua/grep_operator.lua".source = ./grep.lua;

  keymaps = [
    {
      mode = "n";
      key = "gs";
      options = {
        desc = "Search";
        expr = true;
      };
      action.__raw = ''
        function()
          vim.go.operatorfunc = "v:lua.require'grep_operator'.search"
          return "g@"
        end
      '';
    }
  ];
}
