{
  extpkgs,
  lib,
  ...
}:
{
  imports = [
    (lib.nixvim.plugins.mkVimPlugin {
      name = "vim-asciidoctor";
      maintainers = [ ];
      package = lib.mkOption {
        type = lib.types.package;
        default = extpkgs.vim-asciidoctor.mkVimPlugin { };
        description = "Vim Asciidoctor plugin package.";
      };
    })
  ];

  plugins.vim-asciidoctor = {
    enable = true;
    lazyLoad.settings.ft = [
      "asciidoc"
      "asciidoctor"
    ];
  };

  # Register the optional plugin's filetypes before its first FileType event.
  extraConfigLuaPre = ''
    vim.filetype.add({ extension = { adoc = 'asciidoctor', asciidoc = 'asciidoctor' } })
  '';
}
