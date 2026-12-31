{ moduleWithSystem, ... }:
{
  homeManager = moduleWithSystem (
    { self', ... }:
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      bashExe = lib.getExe config.programs.bash.package;
      clipExe = lib.getExe self'.packages.clip;
      tmuxExe = lib.getExe config.programs.tmux.package;
    in
    {
      home.packages = [ pkgs.tig ];

      xdg.configFile."tig/config".text = ''
        bind main <Ctrl-R> <git rebase --autosquash -i %(commit)
        bind main = !git commit --fixup=%(commit)

        # Copy commit hash to clipboard.
        bind main Y +${bashExe} -c "printf '%s' %(commit) | tee >(${clipExe} set)"

        # Copy commit or file name to clipboard.
        bind diff Y +${bashExe} -c "( [ -n '%(file)' ] && echo '%(file)' || echo '%(commit)' ) | tee >(${clipExe} set)"

        # Branch checkouts.
        bind main b !git checkout -b "%(prompt Enter branch name: )" %(commit)
        bind main B !git checkout -B "%(prompt Enter branch name: )" %(commit)

        # Detached checkout of a commit.
        bind main D ?<git checkout --detach %(commit)

        bind main <Ctrl-p> ?git push "%(prompt Enter remote name: )" %(commit):"%(prompt Enter branch name: )"

        # Unbind Ctrl-L (screen-redraw) because if set, then coupled with the Ctrl-l
        # binding below, we get:
        #   tig warning: ~/.config/tig/config:27: Key binding for screen-redraw and run
        #   request conflict; keys using Ctrl are case insensitive
        bind generic <Ctrl-L> none

        # When vim is spawned from inside tmux, the {pane_current_command} for tmux is
        # still tig, so the standard "is_vim" detectin in tmux.conf won't work. It has
        # to also match on "tig", but that means that when we're inside plain tig, we
        # receive a meaningless C-{h,j,k,l}. Turn these back into tmux pane commands in
        # that case.
        bind generic <Ctrl-j> @${tmuxExe} select-pane -D
        bind generic <Ctrl-k> @${tmuxExe} select-pane -U
        bind generic <Ctrl-l> @${tmuxExe} select-pane -R
        bind generic <Ctrl-h> @${tmuxExe} select-pane -L

        # Ctrl-h is backspace on some systems.
        bind generic <Backspace> @${tmuxExe} select-pane -L

        # Optimizations for large repos
        set commit-order = default
        set log-options =
        set main-options = -n 1000
        set show-changes = no
      '';
    }
  );
}
