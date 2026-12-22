{
  system = { home-manager, pkgs, ... }: {
    environment.systemPackages = [
      home-manager
    ];
  };

  home =
    {
      pkgs,
      prebuiltPackages,
      ...
    }:
    {
      programs.gh.enable = true;

      home.packages = [
        # Core
        pkgs.age
        pkgs.dua
        pkgs.fd
        pkgs.hyperfine # CLI benchmarks
        pkgs.pv
        pkgs.scc
        pkgs.watch

        # Text and friends
        pkgs.hexyl
        pkgs.jq
        pkgs.pandoc
        pkgs.tree-sitter

        # Git and friends
        pkgs.difftastic
        pkgs.git-absorb # automatix fixup

        # Development
        pkgs.python3
        pkgs.zig

        # Terminal
        pkgs.asciinema
        pkgs.asciinema-agg
        pkgs.vhs
        prebuiltPackages.betamax
      ];
    };
}
