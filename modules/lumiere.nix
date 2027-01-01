{ moduleWithSystem, ... }:
{
  perSystem =
    { extpkgs, pkgs, ... }:
    {
      packages.lumiere = pkgs.rustPlatform.buildRustPackage {
        pname = "lumiere";
        inherit (extpkgs.lumiere) src version;
        cargoHash = "sha256-sdo5ipA4hjRwB9R7RuoPVN6GspmPy7zSde96QBGeC+Y=";
        nativeBuildInputs = [ pkgs.pkg-config ];
        dontCargoUseSystemLibs = true;
        doCheck = false;
      };
    };

  homeManager = moduleWithSystem (
    { self', ... }:
    {
      home.packages = [ self'.packages.lumiere ];
    }
  );
}
