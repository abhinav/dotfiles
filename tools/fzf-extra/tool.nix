{
  perSystem =
    { pkgs, ... }:
    let
      zig = pkgs.zig_0_17;
      dirList = pkgs.stdenv.mkDerivation {
        pname = "fzf-extra-dir-list";
        version = "0.1.0";
        src = ./.;

        nativeBuildInputs = [ zig ];
        doCheck = false;

        meta.mainProgram = "fzf-extra-dir-list";
      };
    in
    {
      packages.fzf-extra-dir-list = dirList;

      devShells.fzf-extra = pkgs.mkShell {
        packages = [ zig ];
      };

      checks.fzf-extra-dir-list = dirList.overrideAttrs (_: {
        doCheck = true;
        nativeCheckInputs = [
          pkgs.git
          pkgs.findutils
        ];

        postCheck = ''
          # Exercise the directory picker where git ls-tree cannot run successfully.
          outside_git=$(mktemp -d)
          mkdir "$outside_git/pick-me"
          helper="$PWD/zig-out/bin/fzf-extra-dir-list"
          candidates=$(cd "$outside_git" && "$helper")
          diff -u <(printf 'pick-me\n') <(printf '%s\n' "$candidates")
        '';
      });
    };
}
