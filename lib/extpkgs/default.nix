# loadExtpkgs { pkgs, lockFile } returns one entry per available source.
# Use entry.src and entry.version for a custom derivation.
# For a Vim or Neovim plugin, use entry.mkVimPlugin { }.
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
    name: pin:
    let
      fetch = pin.variants.${system} or pin.variants.default;
      upstream = pkgs.${fetch.fetcher} fetch.args;
      src =
        if pin ? patches then
          pkgs.applyPatches {
            src = upstream;
            patches = map (path: builtins.dirOf lockFile + "/${path}") pin.patches;
          }
        else
          upstream;
      inherit (pin) version;
    in
    {
      inherit src version;

      # mkVimPlugin : { pname ? String } -> Package
      # Override pname when the plugin name differs from the source key.
      mkVimPlugin =
        {
          pname ? name,
        }:
        pkgs.vimUtils.buildVimPlugin {
          inherit pname src version;
        };

      mkReleaseBinary = pkgs.callPackage ./release-binary.nix {
        pname = name;
        inherit src version;
      };
    };
in
lib.mapAttrs loadSource available
