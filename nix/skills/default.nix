{ lib, ... }:
let
  directories = lib.filterAttrs (_: type: type == "directory") (builtins.readDir ./.);
in
{
  agents.skills = lib.mapAttrs (name: _: ./. + "/${name}") directories;
}
