{
  system =
    {
      lib,
      options,
      pkgs,
      ...
    }:
    let
      hasTerminfoModule = options.environment ? enableAllTerminfo;
    in
    {
      environment.systemPackages = lib.optional hasTerminfoModule pkgs.ghostty.terminfo;
      environment.etc = lib.optionalAttrs (!hasTerminfoModule) {
        "terminfo/x/xterm-ghostty".source = "${pkgs.ghostty.terminfo}/share/terminfo/x/xterm-ghostty";
      };
    };
}
