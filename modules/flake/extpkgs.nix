{
  perSystem = { pkgs, ... }: {
    _module.args.extpkgs = import ../../lib/extpkgs {
      inherit pkgs;
      lockFile = ../../packages/sources.lock.json;
    };
  };
}
