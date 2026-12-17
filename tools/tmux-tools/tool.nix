{ pkgs, ... }:
let
  manifest = pkgs.lib.importTOML ./Cargo.toml;
  packages = pkgs.lib.genAttrs [ "tmux-smart-attach" "topen" ] (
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
  );
in
{
  inherit packages;

  devShells.tmux-tools = pkgs.mkShell {
    packages = [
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
}
