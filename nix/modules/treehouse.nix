{
  home =
    { pkgs, prebuiltPackages, ... }:
    let
      treehouse = prebuiltPackages.treehouse.overrideAttrs (old: {
        nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ pkgs.makeWrapper ];

        # Apply the update policy to scripts and other callers outside the shell profile.
        postInstall = (old.postInstall or "") + ''
          wrapProgram "$out/bin/treehouse" --set TREEHOUSE_NO_UPDATE_CHECK 1
        '';
      });
    in
    {
      home.packages = [ treehouse ];
    };
}
