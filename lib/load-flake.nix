# Assemble flake outputs from shared tools and declarative system profiles.
# The result is the merged output attrset returned by flake.nix.
#
# Arguments
#   inputs     The flake inputs, including self, nixpkgs, and nixvim.
#   identity   The local user settings supplied to system and home profiles.
#   platforms  A map from Nix system strings to directories under modules/.
#   profiles   Nix modules that define the output options below.
#   formatter  A function from a system's package set to its formatter package.
#
# Profile modules receive inputs, identity, and platforms as module arguments.
# They can use modulesFor system to select system, home, and tools modules,
# or homeFor system profileModules to assemble a Home Manager profile.
#
# An omitted output defaults to an empty map. Definitions merge by key,
# and per-system maps merge first by system and then by name. Each leaf is a
# complete value. Two definitions of that leaf at the same priority are an error.
{
  inputs,
  identity,
  platforms,
  profiles,
  formatter,
}:
let
  inherit (inputs.nixpkgs) lib;

  evaluated = lib.evalModules {
    specialArgs = {
      inherit
        inputs
        identity
        platforms
        modulesFor
        homeFor
        ;
    };
    modules = [
      outputOptions
      sharedOutputs
    ]
    ++ profiles;
  };

  outputOptions = {
    options = {
      lib = namedOutput lib.types.raw ''
        Entry points and defaults for flakes extending this configuration,
        such as loadModules and defaultIdentity.
      '';
      darwinConfigurations = namedOutput lib.types.raw ''
        Evaluated nix-darwin systems keyed by the configuration name
        passed to darwin-rebuild.
      '';
      systemConfigs = perSystemOutput lib.types.raw ''
        System Manager build outputs keyed by target system and profile
        name, such as systemConfigs.aarch64-linux.linux.
      '';
      nixosModules = namedOutput lib.types.raw ''
        Importable NixOS modules keyed by name. The OrbStack guest flake
        imports the orbstack-builder module when assembling its system.
      '';
      homeConfigurations = namedOutput lib.types.raw ''
        Standalone Home Manager configurations keyed by the profile name
        passed to home-manager switch.
      '';
      packages = perSystemOutput lib.types.package ''
        Packages exposed to nix build, including standalone tools and
        system-specific commands contributed by profiles.
      '';
      devShells = perSystemOutput lib.types.package ''
        Development shells available through nix develop.
      '';
      checks = perSystemOutput lib.types.package ''
        Check derivations run by nix flake check for the selected system.
      '';
      formatter = namedOutput lib.types.package ''
        One formatter per Nix system, used by nix fmt.
      '';
    };
  };

  namedOutput =
    type: description:
    lib.mkOption {
      type = lib.types.lazyAttrsOf type;
      default = { };
      inherit description;
    };
  perSystemOutput = type: namedOutput (lib.types.lazyAttrsOf type);

  sharedOutputs = {
    lib = {
      inherit loadModules;
      defaultIdentity = identity;
    };
    packages = lib.mapAttrs (_: outputs: outputs.packages) tools;
    devShells = lib.mapAttrs (_: outputs: outputs.devShells) tools;
    checks = lib.mapAttrs (_: outputs: outputs.checks) tools;
    formatter = lib.mapAttrs (system: _: formatter (pkgsFor system)) platforms;
  };

  loadModules = import ./load-modules.nix lib;
  platformModules = lib.genAttrs (lib.unique (lib.attrValues platforms)) (loadModules ../modules);
  modulesFor = system: platformModules.${platforms.${system}};

  tools = lib.mapAttrs (
    system: _:
    loadTools {
      pkgs = pkgsFor system;
      platformModule = (modulesFor system).tools;
    }
  ) platforms;
  loadTools = import ./load-tools.nix lib ../tools;

  pkgsFor = system: inputs.nixpkgs.legacyPackages.${system};

  # Standalone Home Manager takes this whole argument set. A NixOS profile
  # passes modules and extraSpecialArgs to its embedded Home Manager.
  homeFor = system: profileModules: {
    pkgs = pkgsFor system;
    modules = profileModules ++ [
      inputs.nixvim.homeModules.nixvim
      (modulesFor system).home
    ];
    extraSpecialArgs = {
      inherit identity;
      toolPackages = tools.${system}.packages;
      prebuiltPackages = import ../packages/prebuilt.nix { pkgs = pkgsFor system; };
    };
  };
in
evaluated.config
