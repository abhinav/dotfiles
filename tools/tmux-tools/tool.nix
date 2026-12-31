{
  perSystem =
    { pkgs, lib, ... }:
    let
      manifest = pkgs.lib.importTOML ./Cargo.toml;
      zig = pkgs.zig_0_17;

      is_vim = pkgs.stdenv.mkDerivation {
        pname = "is_vim";
        version = "0.1.0";
        src = lib.fileset.toSource {
          root = ./.;
          fileset = pkgs.lib.fileset.unions [
            ./src
            ./include
            ./build.zig
            ./build.zig.zon
          ];
        };

        nativeBuildInputs = [ zig ];
        doCheck = false;

        meta.mainProgram = "is_vim";
      };

      packages =
        pkgs.lib.genAttrs [ "tmux-smart-attach" "topen" ] (
          name:
          pkgs.rustPlatform.buildRustPackage {
            pname = name;
            inherit (manifest.package) version;
            src = ./.;
            cargoLock.lockFile = ./Cargo.lock;
            cargoBuildFlags = [ "--bin=${name}" ];
            doCheck = false;
            meta.mainProgram = name;
          }
        )
        // {
          inherit is_vim;
        };
    in
    {
      inherit packages;

      devShells.tmux-tools = pkgs.mkShell {
        packages = [
          zig
          pkgs.zls

          pkgs.cargo
          pkgs.rustc
        ];
      };

      checks.tmux-tools = packages.tmux-smart-attach.overrideAttrs (_: {
        doCheck = true;

        postInstall = ''
          fixture=$(mktemp -d)
          cat >"$fixture/tmux.conf" <<'EOF'
          set -g default-shell ${pkgs.runtimeShell}
          set -g default-command '${pkgs.coreutils}/bin/sleep 30'
          EOF
          cat >"$fixture/tmux" <<EOF
          #!${pkgs.runtimeShell}
          exec ${pkgs.tmux}/bin/tmux -S "$fixture/socket" -f "$fixture/tmux.conf" "\$@"
          EOF
          chmod +x "$fixture/tmux"
          ln -s ${pkgs.coreutils}/bin/true "$fixture/osascript"

          (
            unset TMUX
            export PATH="$fixture:$PATH"
            trap 'tmux kill-server >/dev/null 2>&1 || true' EXIT

            "$out/bin/tmux-smart-attach" cold-attach -d
            tmux has-session -t '=cold-attach'
            tmux kill-server

            ${pkgs.lib.getExe packages.topen} -s cold-open -n opened "$fixture"
            tmux list-windows -t '=cold-open' -F '#W' | grep -Fx opened
          )
        '';
      });
    };
}
