{
  macos.system.homebrew.casks = [ "karabiner-elements" ];

  macos.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      configDir = lib.escapeShellArg "${config.xdg.configHome}/karabiner";
      karabinerConfig = (pkgs.formats.json { }).generate "karabiner.json" {
        global.show_in_menu_bar = false;
        profiles = [
          {
            name = "Default profile";
            selected = true;

            complex_modifications.rules = [
              {
                description = "Change right_command+hjkl to arrow keys";
                manipulators =
                  lib.mapAttrsToList
                    (key: arrow: {
                      type = "basic";
                      from = {
                        key_code = key;
                        modifiers = {
                          mandatory = [ "right_command" ];
                          optional = [ "any" ];
                        };
                      };
                      to = [ { key_code = arrow; } ];
                    })
                    {
                      h = "left_arrow";
                      j = "down_arrow";
                      k = "up_arrow";
                      l = "right_arrow";
                    };
              }
            ];

            virtual_hid_keyboard = {
              country_code = 0;
              keyboard_type_v2 = "ansi";
            };
          }
        ];
      };
    in
    {
      # Karabiner needs a user-owned file and cannot detect changes through a file symlink.
      # See https://karabiner-elements.pqrs.org/docs/manual/misc/configuration-file-path/
      home.activation.installKarabinerConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        run /bin/mkdir -p -m 0700 ${configDir}
        run /usr/bin/install -C -m 0600 ${karabinerConfig} ${configDir}/karabiner.json
      '';
    };
}
