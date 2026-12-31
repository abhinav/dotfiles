{
  homeManager =
    { lib, pkgs, ... }:
    {
      home.packages = [ pkgs.rustc ];

      programs.cargo = {
        enable = true;
        settings.registries.crates-io.protocol = "sparse";
      };

      # Keep cargo install commands available after the Nix toolchain on PATH.
      home.sessionPath = lib.mkAfter [ "$HOME/.cargo/bin" ];
    };
}
