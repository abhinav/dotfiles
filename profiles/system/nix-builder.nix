{
  inputs,
  identity,
  modulesFor,
  homeFor,
  ...
}:
let
  system = "aarch64-linux";
  home = homeFor system [ ../home/linux.nix ];
in
{
  nixosModules.orbstack-builder = {
    imports = [
      (modulesFor system).system
      inputs.home-manager.nixosModules.home-manager
    ];

    nix.settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      extra-platforms = [ "x86_64-linux" ];
      sandbox = true;
    };

    _module.args.home-manager = inputs.home-manager.packages.${system}.default;
    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      inherit (home) extraSpecialArgs;
      users.${identity.username}.imports = home.modules;
    };
  };
}
