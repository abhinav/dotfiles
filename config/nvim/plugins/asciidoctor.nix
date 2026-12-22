{ lib, pkgs, ... }:
{
  imports = [
    (import ../lazy-plugin.nix lib {
      package = pkgs.vimUtils.buildVimPlugin {
        pname = "vim-asciidoctor";
        version = "unstable-d45364d6";
        src = pkgs.fetchFromGitHub {
          owner = "habamax";
          repo = "vim-asciidoctor";
          rev = "d45364d662489e0ffcad0e2bc6f41c859ba58799";
          hash = "sha256-dTC+a4VmmmUtKUPwFwc9Gwd9ZyxfhQS2oMp7eFBm9Tw=";
        };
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
