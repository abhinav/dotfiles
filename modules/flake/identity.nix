{ config, lib, ... }:
let
  string = lib.mkOption { type = lib.types.str; };
in
{
  options.identity = {
    username = string;
    git.name = string;
    git.email = string;
  };

  config = {
    identity = {
      username = "abg";
      git = {
        name = "Abhinav Gupta";
        email = "mail@abhinavg.net";
      };
    };

    flake.lib.defaultIdentity = config.identity;
  };
}
