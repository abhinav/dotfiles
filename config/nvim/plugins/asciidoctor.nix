{
  extpkgs,
  lib,
  pkgs,
  ...
}:
let
  asciidoctor = pkgs.vimUtils.buildVimPlugin {
    pname = "vim-asciidoctor";
    inherit (extpkgs.vim-asciidoctor) src version;
  };
in
{
  imports = [
    (lib.nixvim.plugins.mkVimPlugin {
      name = "vim-asciidoctor";
      maintainers = [ ];
      package = lib.mkOption {
        type = lib.types.package;
        default = asciidoctor;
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
