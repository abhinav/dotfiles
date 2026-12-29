{
  extpkgs,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    (import ../lazy-plugin.nix lib {
      package = pkgs.vimUtils.buildVimPlugin {
        pname = "vim-asciidoctor";
        inherit (extpkgs.vim-asciidoctor) src version;
      };
      ft = [
        "asciidoc"
        "asciidoctor"
      ];
    })
  ];

  # Register the optional plugin's filetypes before its first FileType event.
  extraConfigLuaPre = ''
    vim.filetype.add({ extension = { adoc = 'asciidoctor', asciidoc = 'asciidoctor' } })
  '';
}
