{ moduleWithSystem, ... }:
{
  homeManager = moduleWithSystem (
    { extpkgs, ... }:
    { pkgs, ... }:
    let
      treehouse = extpkgs.treehouse.mkReleaseBinary {
        nativeBuildInputs = [ pkgs.makeWrapper ];

        # Apply the update policy to scripts and other callers outside the shell profile.
        postInstall = ''
          wrapProgram "$out/bin/treehouse" --set TREEHOUSE_NO_UPDATE_CHECK 1
        '';
      };
    in
    {
      home.packages = [ treehouse ];
    }
  );
}
