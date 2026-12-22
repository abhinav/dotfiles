{ system-manager, ... }:
{
  # Leave the Nix installation and user accounts to the host.
  nix.enable = false;
  services.userborn.enable = false;

  environment.systemPackages = [ system-manager ];
}
