# Domains select the evaluator (system, Home Manager or Nixvim).
# Profiles select scopes explicitly, independent of file paths.
{ config, lib, ... }:
let
  module = lib.mkOption {
    type = lib.types.deferredModule;
    default = { };
  };

  domains = {
    system = module;
    homeManager = module;
    nvim = module;
  };

  scopes = [
    "macos"
    "linux"
    "ubuntu"
    "nixos"
    "nixBuilder"
  ];
in
{
  # Every domain exists both unqualified (shared) and under each scope,
  # e.g. nvim, macos.nvim, linux.nvim, ubuntu.nvim, nixos.nvim, nixBuilder.nvim.
  options = domains // lib.genAttrs scopes (_: domains);

  # compose : [Scope] -> Domains
  # Select the scopes once per profile. Each domain combines the shared
  # module with the same selection using normal Nix module priorities.
  config._module.args.compose =
    selected:
    let
      combined = lib.mapAttrs (domain: _: {
        imports = map (scope: scope.${domain}) ([ config ] ++ selected);
      }) domains;
    in
    combined
    // {
      # Both standalone and embedded Home Manager evaluate Nixvim here.
      homeManager = {
        imports = [ combined.homeManager ];
        programs.nixvim.imports = [ combined.nvim ];
      };
    };
}
