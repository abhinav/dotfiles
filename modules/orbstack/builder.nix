top@{ config, ... }:
let
  machine = "nix-builder";
  builder = "orbstack-nix-builder";
  endpoint = "127.0.0.1";
  port = "32222";
  machinesFile = "/etc/nix/orbstack-machines";
  store = "ssh-ng://${builder}?remote-program=/run/current-system/sw/bin/nix-daemon";
in
{
  macos.system =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      loginUser = top.config.identity.username;
      orbSshDirectory = "${config.users.users.${loginUser}.home}/.orbstack/ssh";
      registerBuilder = pkgs.writeShellApplication {
        name = "register-orbstack-builder";
        runtimeEnv = {
          orb_known_hosts = "${orbSshDirectory}/known_hosts";
          ssh_endpoint = "[${endpoint}]:${port}";
          builder_store = store;
          machines_file = machinesFile;
          builder_entry = "${store} aarch64-linux,x86_64-linux - 1 1 big-parallel -";
        };
        text = builtins.readFile ./register-builder.sh;
      };
    in
    {
      imports = [ top.config.flake.darwinModules.orbstack ];

      options.orbstack.nix-builder.enable = lib.mkEnableOption "the OrbStack Linux Nix builder";

      config = lib.mkIf config.orbstack.nix-builder.enable {
        homebrew.casks = [ "orbstack" ];

        orbstack.machines.${machine} = {
          username = loginUser;
          architecture = "arm64";
          module = "orbstack-builder";
          requiresRosetta = true;
        };

        # OrbStack's localhost key already grants access to guest root, which Nix trusts.
        programs.ssh.extraConfig = ''
          Host ${builder}
            HostName ${endpoint}
            Port ${port}
            User root@${machine}
            IdentityFile "${orbSshDirectory}/id_ed25519"
            IdentitiesOnly yes
            HostKeyAlias ${builder}
            GlobalKnownHostsFile none
            StrictHostKeyChecking yes
            BatchMode yes
            ConnectTimeout 5
        '';

        environment.etc."nix/machines".text = lib.mkAfter "@${machinesFile}\n";

        # Withdraw the previous entry before installing the new SSH configuration.
        system.activationScripts.extraActivation.text = ''
          /bin/rm -f ${lib.escapeShellArg machinesFile}
        '';
        system.activationScripts.postActivation.text = lib.mkAfter ''
          ${lib.getExe registerBuilder}
        '';
      };
    };
}
