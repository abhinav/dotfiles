{
  perSystem =
    { pkgs, ... }:
    let
      manifest = pkgs.lib.importTOML ./Cargo.toml;
      clip = pkgs.rustPlatform.buildRustPackage {
        pname = "clip";
        inherit (manifest.package) version;
        src = ./.;
        cargoLock.lockFile = ./Cargo.lock;
        doCheck = false;
        meta.mainProgram = "clip";
      };
    in
    {
      packages.clip = clip;

      devShells.clip = pkgs.mkShell {
        packages = [
          pkgs.cargo
          pkgs.rustc
        ];
      };

      checks.clip = clip.overrideAttrs (_: {
        doCheck = true;
      });
    };
}
