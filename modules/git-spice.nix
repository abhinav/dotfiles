{
  homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      # Use pkgs.git-spice directly once the locked Nixpkgs installs bin/git-spice.
      # https://github.com/NixOS/nixpkgs/pull/604896
      upstream = pkgs.runCommand "git-spice-command" { } ''
        mkdir -p "$out/bin"
        ln -s ${lib.getExe pkgs.git-spice} "$out/bin/git-spice"
      '';
      gitSpice = config.programs.git-spice.package;
    in
    {
      options.programs.git-spice.package = lib.mkOption {
        type = lib.types.package;
        default = upstream;
        description = "Package providing bin/git-spice for both the profile and Zsh completion.";
      };

      config = {
        home.packages = [ gitSpice ];
        home.shellAliases.gs = "git-spice";

        # Use git-spice's Bash-style completion through the existing bashcompinit setup.
        programs.zsh.initContent = ''
          complete -C ${gitSpice}/bin/git-spice git-spice
        '';

        programs.git.settings.spice = {
          shorthand = {
            can = "ca --no-edit";
            la = "ls -a";
            lla = "ll -a";
          };

          submit.navigationCommentSync = "downstack";
          branchCreate.generatedBranchNameLimit = 64;
          branchCheckout.showUntracked = true;
          branchPrompt.sort = "committerdate";
          merge.method = "squash";
          log.pushStatusFormat = "aheadBehind";
          repoSync.detachWorktrees = true;

          experiment = {
            commitFixup = true;
            commitPick = true;
            merge = true;
          };
        };
      };
    };
}
