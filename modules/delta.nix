{
  homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      delta = lib.getExe config.programs.delta.package;

      # Use side-by-side diffs when the pager opens at 140 columns or wider.
      pager = pkgs.writeShellScript "git-delta-pager" ''
        columns=$(${lib.getExe' pkgs.ncurses "tput"} cols 2>/dev/null) || columns=0
        if [ "$columns" -ge 140 ]; then
          exec ${delta} --side-by-side "$@"
        fi
        exec ${delta} "$@"
      '';
    in
    {
      programs.delta.enable = true;

      programs.git.settings = {
        core.pager = "${pager}";
        interactive.diffFilter = "${delta} --color-only";
        delta = {
          navigate = true;
          line-numbers = true;
          hunk-header-style = "syntax";
          hunk-header-decoration-style = "auto auto ul";
          file-decoration-style = "auto auto box";
          paging = "always";
        };
      };
    };
}
