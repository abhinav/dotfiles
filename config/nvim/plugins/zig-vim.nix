{
  plugins.zig = {
    enable = true;
    lazyLoad.settings = {
      ft = "zig";
      # Set the autosave flag before loading the plugin's ftplugin.
      before.__raw = ''
        function()
          if vim.env.VIM_ZLS_DISABLED then
            vim.g.zig_fmt_autosave = 0
          end
        end
      '';
    };
  };
}
