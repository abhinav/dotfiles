{
  plugins.rust-vim = {
    enable = true;
    lazyLoad.settings.ft = "rust";
  };

  globals.rustfmt_autosave = 1;
}
