{
  homeManager.programs.git.ignores = [
    ".vscode/"
    ".DS_Store"

    # Always intended to be local-only.
    ".mise.local.toml"
    "mise.local.toml"
    "mise.local.lock"

    # Local spell files for Vim.
    ".vimspell.en.utf-8.add"
    ".vimspell.en.utf-8.add.spl"

    # Coverage data in Go.
    "cover.cov"

    # Claude
    "**/CLAUDE.local.md"
    "**/.claude/settings.local.json"
  ];
}
