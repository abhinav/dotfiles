{
  homeManager =
    let
      navigation = ''
        # Move up to the nearest parent with a repository or project marker.
        cdup() {
          local -a boundaries=(
            .git
            build.zig
            Cargo.toml
            Gemfile
            go.mod
            Makefile
            package.json
            pyproject.toml
            yarn.lock
          )

          local dir boundary
          dir=$(dirname "$(pwd)")
          while [[ "$dir" != / ]]; do
            for boundary in "''${boundaries[@]}"; do
              if [[ -e "$dir/$boundary" ]]; then
                cd "$dir" || return 1
                return 0
              fi
            done
            dir=$(dirname "$dir")
          done
        }
      '';
    in
    {
      home.shellAliases = {
        "..." = "cdup";
        cdroot = "cd $(git rev-parse --show-toplevel)";
      };

      programs.bash.bashrcExtra = navigation;
      programs.zsh.initContent = navigation;
    };
}
