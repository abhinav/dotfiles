{
  system = { home-manager, pkgs, ... }: {
    environment.systemPackages =
      with pkgs;
      [
        dotslash
      ]
      ++ [ home-manager ];
  };

  home =
    {
      pkgs,
      extpkgs,
      ...
    }:
    let
      betamax = extpkgs.betamax.mkReleaseBinary { };
    in
    {
      programs.gh.enable = true;

      home.packages =
        with pkgs;
        [
          # Core
          age
          dua
          fd
          hyperfine # CLI benchmarks
          pv
          scc
          watch

          # Text and friends
          hexyl
          jq
          pandoc
          tree-sitter

          # Git friends
          difftastic
          git-absorb # automatix fixup
          git-sizer

          # Development
          python3
          zig
          fh

          # Terminal
          asciinema
          asciinema-agg
          vhs
        ]
        ++ [
          betamax
        ];
    };
}
