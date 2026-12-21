# lazyPlugin : Lib -> { package : Derivation, ... } -> AttrSet
# Put a package without a dedicated Nixvim module in pack/opt.
# The remaining attributes are its lz.n triggers and hooks.
lib:
{ package, ... }@spec:
{
  extraPlugins = [
    {
      plugin = package;
      optional = true;
    }
  ];

  plugins.lz-n.plugins = [
    (builtins.removeAttrs spec [ "package" ] // { __unkeyed-1 = lib.getName package; })
  ];
}
