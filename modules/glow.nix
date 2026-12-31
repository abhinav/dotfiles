{
  homeManager =
    { lib, pkgs, ... }:
    let
      # Use the current terminal width unless the caller supplies a width.
      glowFunction = ''
        glow() {
          local arg
          for arg in "$@"; do
            case "$arg" in
              --) break ;;
              -w|-w?*|--width|--width=*)
                command ${lib.getExe pkgs.glow} "$@"
                return
                ;;
            esac
          done

          if (( ''${COLUMNS:-0} > 3 )); then
            command ${lib.getExe pkgs.glow} -w "$((COLUMNS - 3))" "$@"
          else
            command ${lib.getExe pkgs.glow} "$@"
          fi
        }
      '';
    in
    {
      home.packages = [ pkgs.glow ];

      programs.bash.bashrcExtra = glowFunction;
      programs.zsh.initContent = glowFunction;

      xdg.configFile."glow/glow.yml".text = ''
        style: "auto"
        mouse: true
        pager: true
        width: 80
        all: false
      '';
    };
}
