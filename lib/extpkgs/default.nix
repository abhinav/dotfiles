# loadExtpkgs { pkgs, lockFile } returns one entry per available source.
# Use entry.src and entry.version for a plugin or a custom derivation.
# For an archive containing a ready-to-run executable, use entry.mkReleaseBinary { }.
{ pkgs, lockFile }:
let
  inherit (pkgs) lib;
  system = pkgs.stdenv.hostPlatform.system;
  locked = lib.importJSON lockFile;
  available = lib.filterAttrs (
    _: pin: builtins.hasAttr system pin.variants || pin.variants ? default
  ) locked;

  loadSource =
    pname: pin:
    let
      fetch = pin.variants.${system} or pin.variants.default;
      src = pkgs.${fetch.fetcher} fetch.args;
      inherit (pin) version;
    in
    {
      inherit src version;
      mkReleaseBinary = pkgs.callPackage ./release-binary.nix { inherit pname src version; };
    };
in
lib.mapAttrs loadSource available
