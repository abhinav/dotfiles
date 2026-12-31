# Run as root after guest provisioning and the system SSH configuration.
# Verify the guest store over SSH and publish the Nix builder entry.
#
# Required environment variables supplied by nix-darwin
#   orb_known_hosts    Absolute path to OrbStack's known_hosts file.
#   ssh_endpoint       OrbStack SSH server in [host]:port form.
#   builder_store      ssh-ng store URI with the remote-program query parameter.
#   machines_file      Absolute path where the verified builder entry is published.
#   builder_entry      First seven fields of the Nix machines entry.

main() (
  local public_key host_key registration
  public_key=$(ssh-keygen -F "$ssh_endpoint" -f "$orb_known_hosts" |
    awk '$2 == "ssh-ed25519" && !found { print $2, $3; found = 1 }') \
    || fail "Could not read OrbStack's host key for $ssh_endpoint."
  [[ -n $public_key ]] || fail "OrbStack has no Ed25519 host key for $ssh_endpoint in $orb_known_hosts."
  host_key=$(printf '%s' "$public_key" | base64 | tr -d '\n')

  # Use the same host key for the probe and the daemon's builder entry.
  /nix/var/nix/profiles/default/bin/nix store info --json \
    --store "$builder_store&base64-ssh-public-host-key=$host_key" > /dev/null \
    || fail 'Could not verify the OrbStack Nix store. Resolve the error above and rerun darwin-rebuild switch.'

  registration=$(mktemp "$machines_file.XXXXXX")
  trap 'rm -f "$registration"' EXIT
  printf '%s %s\n' "$builder_entry" "$host_key" > "$registration"
  chmod 0644 "$registration"
  mv -f "$registration" "$machines_file"
)

fail() {
  printf '%s\n' "$1" >&2
  exit 1
}

main
