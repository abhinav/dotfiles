# Run as the macOS OrbStack user to create a NixOS guest or switch an
# existing guest with the same distro, architecture, and default username.
# Requires orbctl and jq on PATH and OrbStack Mac file sharing.
#
# Required environment variables supplied by the OrbStack Nix module
#   username          macOS login name and default guest username.
#   machine           OrbStack machine name and nixosConfigurations entry name.
#   architecture      Guest userspace architecture, arm64 or amd64.
#   image_release     OrbStack NixOS image release used for first creation.
#   requires_rosetta  true or false for the Rosetta preflight check.
#   guest_flake       Absolute macOS path to the guest flake.nix.

main() {
  [[ $(id -un) == "$username" ]] || fail "Run this command as $username."
  command -v orbctl >/dev/null || fail 'Install OrbStack through the macOS configuration and finish its first launch.'
  if [[ $(orbctl status) != Running ]]; then
    orbctl start
  fi
  if [[ $requires_rosetta == true && $(orbctl config get rosetta) != true ]]; then
    fail 'Enable Rosetta in OrbStack before provisioning this machine.'
  fi

  local guest
  guest=$(orbctl list --format json | jq -c --arg name "$machine" '.[] | select(.name == $name)')
  if [[ -z $guest ]]; then
    orbctl create --arch "$architecture" --user "$username" \
      --config "$guest_flake#$machine" "nixos:$image_release" "$machine"
    return
  fi

  # Reject a name collision before replacing an existing guest's flake.
  jq -e --arg arch "$architecture" --arg user "$username" \
    '.image.distro == "nixos" and .image.arch == $arch and .config.default_username == $user' \
    <<< "$guest" >/dev/null \
    || fail "OrbStack already has a machine named $machine. Expected NixOS ($architecture) with user $username."
  if [[ $(jq -r .state <<< "$guest") != running ]]; then
    orbctl start "$machine"
  fi
  update_guest
}

update_guest() {
  orbctl run -m "$machine" -u root install -C -m 0644 "/mnt/mac$guest_flake" /etc/nixos/flake.nix
  # The guest flake reads OrbStack's machine-local defaults from /etc/nixos.
  orbctl run -m "$machine" -u root /run/current-system/sw/bin/nixos-rebuild \
    switch --impure --flake "path:/etc/nixos#$machine"
}

fail() {
  printf '%s\n' "$1" >&2
  exit 1
}

main
