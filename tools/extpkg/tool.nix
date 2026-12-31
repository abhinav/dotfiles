{ inputs, ... }:
{
  perSystem =
    { pkgs, ... }:
    let
      # nurl evaluates fetchers against the same Nixpkgs revision as the flake.
      nixpkgsPath = inputs.nixpkgs.outPath;
      extpkg = pkgs.buildGoModule {
        pname = "extpkg";
        version = "0.1.0";
        src = ./.;
        vendorHash = "sha256-zqZb9z74p+GFLrm7j5tEyq2Zplu079tbKywZmLxq1uw=";
        nativeBuildInputs = [ pkgs.makeWrapper ];
        postFixup = ''
          wrapProgram "$out/bin/extpkg" \
            --prefix PATH : "${pkgs.lib.makeBinPath [ pkgs.nurl ]}" \
            --set EXTPKG_NIXPKGS "${nixpkgsPath}"
        '';
        meta.mainProgram = "extpkg";
      };
    in
    {
      packages.extpkg = extpkg;
      checks.extpkg = extpkg;
      devShells.extpkg = pkgs.mkShell {
        packages = [
          extpkg
          pkgs.go
          pkgs.nurl
        ];
        EXTPKG_NIXPKGS = nixpkgsPath;
      };
    };
}
