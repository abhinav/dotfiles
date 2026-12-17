# { pkgs : Pkgs } -> AttrSet<Package>
# Expose catalog derivations for the selected Nixpkgs host system.
{ pkgs }:
let
  inherit (pkgs) lib;
  system = pkgs.stdenv.hostPlatform.system;
  catalog = builtins.fromTOML (builtins.readFile ./prebuilt.toml);
  available = lib.filterAttrs (_: release: builtins.hasAttr system release.platforms) catalog;

  # buildPackage : String -> AttrSet -> Package
  # Install the catalog entry's executable as bin/<name> from its pinned archive.
  buildPackage =
    name: release:
    let
      platform = release.platforms.${system};
      url =
        lib.replaceStrings
          [ "{version}" "{target}" ]
          [
            release.version
            (platform.target or system)
          ]
          release.url-template;
      executable = release.executable or name;
    in
    pkgs.stdenvNoCC.mkDerivation {
      pname = name;
      inherit (release) version;

      src = pkgs.fetchurl {
        inherit url;
        inherit (platform) hash;
      };

      # Release archives can place files directly at the top level.
      sourceRoot = ".";
      dontConfigure = true;
      dontBuild = true;
      # Keep the upstream executable byte-for-byte, including macOS signatures.
      dontFixup = true;

      installPhase = ''
        runHook preInstall
        install -Dm755 ${lib.escapeShellArg "./${executable}"} "$out/bin/${name}"
        runHook postInstall
      '';

      meta.mainProgram = name;
    };
in
lib.mapAttrs buildPackage available
