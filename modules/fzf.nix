{ moduleWithSystem, ... }:
{
  homeManager = moduleWithSystem (
    { self', ... }:
    {
      lib,
      pkgs,
      ...
    }:
    let
      # Ripgrep exits nonzero even when the search simply has no candidates.
      fileSearchRoutes = [
        "${lib.getExe' pkgs.ripgrep "rg"} --hidden -g '!.git/' --files"
        "${lib.getExe' pkgs.git "git"} ls-tree -r --name-only HEAD"
        "find . -path '*/.*' -prune -o -type f -print -o -type l -print | sed 's/^..//'"
      ];
      fileSearch = "(${lib.concatStringsSep " || " fileSearchRoutes}) 2>/dev/null";
    in
    {
      # Bind Tab and Shift-Tab inside fzf completion, including `**<Tab>`.
      home.sessionVariables.FZF_COMPLETION_OPTS = "--bind=tab:down --bind=btab:up";

      programs.fzf = {
        enable = true;
        enableZshIntegration = true;

        defaultOptions = [ "--cycle" ];
        defaultCommand = fileSearch;

        fileWidget = {
          command = fileSearch;
          options = [ "--preview '${lib.getExe pkgs.bat} --color=always {}'" ];
        };

        changeDirWidget = {
          command = lib.getExe self'.packages.fzf-extra-dir-list;
          options = [ "--preview '${lib.getExe pkgs.eza} -1 --color=always {}'" ];
        };
      };
    }
  );
}
