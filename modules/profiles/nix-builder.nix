{
  config,
  compose,
  inputs,
  ...
}:
let
  profile = compose [
    config.linux
    config.nixos
    config.nixBuilder
  ];
  inherit (config.identity) username;
in
{
  nixBuilder.system = { pkgs, ... }: {
    nix.settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      extra-platforms = [ "x86_64-linux" ];
      sandbox = true;
    };

    programs.zsh.enable = true;
    users.users.${username}.shell = pkgs.zsh;
  };

  # OrbStack supplies the hardware configuration inside the guest.
  flake.nixosModules.orbstack-builder = {
    imports = [
      profile.system
      inputs.home-manager.nixosModules.home-manager
    ];

    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      users.${username} = profile.homeManager;
    };
  };
}
