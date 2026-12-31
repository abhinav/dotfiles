{ config, ... }:
{
  homeManager.programs.git.settings = {
    user = config.identity.git;
    init.defaultBranch = "main";
    branch.autoSetupRebase = "always";
    fetch.prune = true;
    color.ui = "auto";
    commit.verbose = true;

    core = {
      editor = "nvim";
      commentString = "#:";
    };

    log = {
      abbrevCommit = true;
      date = "iso-local";
      decorate = true;
    };

    push = {
      default = "simple";
      # Set the upstream on push when there is no upstream tracking branch.
      autoSetupRemote = true;
    };

    rerere = {
      autoupdate = true;
      enabled = true;
    };

    diff = {
      algorithm = "histogram";
      renames = "copies";
      colorMoved = "default";
      tool = "vimdiff";
    };

    merge = {
      conflictStyle = "diff3";
      tool = "vimdiff";
    };

    mergetool.vimdiff = {
      # Use nvim as the merge tool and put the "MERGED" file,
      # which names the file to which we're writing the result to the bottom.
      cmd = "nvim -d \"$LOCAL\" \"$BASE\" \"$REMOTE\" \"$MERGED\" -c '$wincmd w' -c 'wincmd J'";
    };

    column.ui = "auto";
    apply.whitespace = "fix";

    rebase = {
      stat = true;
      autoSquash = true;
      # Update refs affected by a rebase by default.
      updateRefs = true;
      instructionFormat = "%s%d";
    };

    pager = {
      branch = false;
      tag = false;
    };

    # Sort tags as version numbers instead of alphanumeric.
    tag.sort = "version:refname";
  };
}
