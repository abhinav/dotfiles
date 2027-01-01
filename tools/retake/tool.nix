{
  perSystem =
    { config, pkgs, ... }:
    let
      inherit (config.packages) lumiere;

      retake = pkgs.buildGoModule {
        pname = "retake";
        version = "0.1.0";
        src = ./.;
        vendorHash = null;
        nativeBuildInputs = [ pkgs.makeWrapper ];
        postFixup = ''
          mkdir -p "$out/libexec"
          mv "$out/bin/retake" "$out/libexec/retake"
          makeWrapper "$out/libexec/retake" "$out/bin/retake" \
            --prefix PATH : "${pkgs.lib.makeBinPath [ lumiere ]}"
        '';
        meta.mainProgram = "retake";
      };
    in
    {
      packages.retake = retake;
      checks.retake = retake;
      devShells.retake = pkgs.mkShell {
        packages = [
          pkgs.go
          lumiere
        ];
      };
    };
}
