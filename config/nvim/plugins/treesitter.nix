{ config, ... }:
let
  languages = [
    "bash"
    "c"
    "cpp"
    "css"
    "dot"
    "gitignore"
    "go"
    "gomod"
    "gowork"
    "graphql"
    "html"
    "java"
    "javascript"
    "json"
    "lua"
    "make"
    "markdown"
    "markdown_inline"
    "nix"
    "perl"
    "php"
    "proto"
    "python"
    "regex"
    "rust"
    "ruby"
    "sql"
    "toml"
    "typescript"
    "vim"
    "yaml"
    "zig"
  ];
in
{
  plugins.treesitter = {
    enable = true;
    grammarPackages = map (
      language: config.plugins.treesitter.package.builtGrammars.${language}
    ) languages;

    highlight.enable = true;
    indent.enable = true;
    folding.enable = true;
  };
}
