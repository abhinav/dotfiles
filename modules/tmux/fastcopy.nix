{ moduleWithSystem, ... }:
{
  homeManager = moduleWithSystem (
    { extpkgs, self', ... }:
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      fastcopyPackage = extpkgs.tmux-fastcopy.mkReleaseBinary { };
      tmuxExe = lib.getExe config.programs.tmux.package;

      # Leave the matched text selected in the original pane's copy mode.
      selectScript = pkgs.writeShellScript "tmux-fastcopy-select" ''
        set -euo pipefail
        IFS=$'\n\t'

        matchText="$1"
        paneId="$FASTCOPY_TARGET_PANE_ID"

        ${tmuxExe} \
          copy-mode -t "$paneId" ';' \
          send-keys -t "$paneId" -X search-backward-text "$matchText" ';' \
          send-keys -t "$paneId" -X begin-selection ';' \
          send-keys -t "$paneId" -X -N "$((''${#matchText} - 1))" cursor-right ';' \
          send-keys -t "$paneId" -X end-selection
      '';

      settings = {
        key = "f"; # <prefix> + f to trigger fastcopy

        action = [
          (lib.getExe self'.packages.clip)
          "set"
        ]; # copy to clipboard
        shiftAction = [
          "${selectScript}"
          "{}"
        ]; # shift + hint to select

        regexes = {
          url = ''https?:\/\/[-\w@:%.\+~#=]{1,256}\.[\w()]{1,6}\b(?:[-\w()@:%\+.~#?&//=]*)'';
          bazel-target = ''(?:@\w+)?/(?:/[\w\d\-._]+)+(?::[\w\d\-._]+)?'';
        };
      };

      # Convert structured settings above into kv pairs
      # for the tmux configuration.
      settingsPairs = {
        action = lib.escapeShellArgs settings.action;
        shift-action = lib.escapeShellArgs settings.shiftAction;
      }
      // lib.mapAttrs' (name: lib.nameValuePair "regex-${name}") settings.regexes;

      # quoteTmuxArg : String -> String
      # Escape the characters tmux treats specially inside double quotes.
      quoteTmuxArg = value: ''"${lib.escape [ "\\" "\"" "$" ] value}"'';

      fastcopyCommand = lib.escapeShellArgs [
        (lib.getExe fastcopyPackage)
        "-tmux"
        tmuxExe
      ];
    in
    {
      home.packages = [ fastcopyPackage ];

      programs.tmux.extraConfig = ''
        # ============================================= #
        # tmux-fastcopy
        # ============================================= #
        bind-key ${quoteTmuxArg settings.key} run-shell -b ${quoteTmuxArg fastcopyCommand}
        ${lib.concatLines (
          lib.mapAttrsToList (name: value: "set -g @fastcopy-${name} ${quoteTmuxArg value}") settingsPairs
        )}
        # ============================================= #
      '';
    }
  );
}
