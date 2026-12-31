{ moduleWithSystem, ... }:
{
  macos.system = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.ghostty-bin ];
  };

  nixos.system = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.ghostty.terminfo ];
  };

  # System Manager has no terminfo module to populate the system database.
  ubuntu.system = { pkgs, ... }: {
    environment.etc."terminfo/x/xterm-ghostty".source =
      "${pkgs.ghostty.terminfo}/share/terminfo/x/xterm-ghostty";
  };

  macos.homeManager = moduleWithSystem (
    { self', ... }:
    {
      config,
      lib,
      ...
    }:
    {
      programs.ghostty = {
        enable = true;
        package = null; # Provided by nix-darwin.
        enableBashIntegration = true;
        enableZshIntegration = true;
        clearDefaultKeybinds = true;

        settings = {
          theme = "candy";
          font-family = "IoskeleyMonoTerm Nerd Font";
          font-size = 14;

          window-decoration = true;
          resize-overlay = "never";
          macos-option-as-alt = true;
          macos-titlebar-style = "hidden";

          # Add some padding on top to make room for the rounded corners
          # where the title bar normally would be.
          window-padding-y = "7,0";

          # Finder launches Ghostty without the Home Manager profile on PATH.
          command =
            "shell:env PATH=\"${lib.makeBinPath [ config.programs.tmux.package ]}:$PATH\" "
            + lib.getExe' self'.packages.tmux-tools "tmux-smart-attach";

          shell-integration-features = "cursor,sudo,title,ssh-env,ssh-terminfo,path";
          palette-generate = true;
          split-divider-color = "#444444";

          # Make comments in Zsh readable against the black background.
          bold-color = "bright";

          keybind = [
            "super+plus=increase_font_size:1"
            "super+equal=increase_font_size:1"
            "super+zero=reset_font_size"
            "super+minus=decrease_font_size:1"

            "super+enter=toggle_fullscreen"
            "super+n=new_window"
            "super+q=quit"
            "super+shift+comma=reload_config"
            "super+alt+shift+w=close_all_windows"
            "super+w=close_surface"
            "super+shift+w=close_window"
            "super+c=copy_to_clipboard"
            "super+alt+i=inspector:toggle"

            "super+home=scroll_to_top"
            "super+a=select_all"
            "super+page_up=scroll_page_up"
            "super+page_down=scroll_page_down"
            "super+end=scroll_to_bottom"
            "super+v=paste_from_clipboard"

            # tmux's Ctrl+B prefix is encoded as \x02.

            # Alt+[Shift]+Tab switches tmux tabs.
            ''alt+shift+tab=text:\x02p''
            ''alt+tab=text:\x02n''

            # Cmd+Shift+bracket switches tmux tabs.
            ''super+shift+left_bracket=text:\x02p''
            ''super+shift+right_bracket=text:\x02n''

            # Cmd+T opens a tmux tab.
            ''super+t=text:\x02c''

            # Cmd+D splits vertically and Cmd+Shift+D splits horizontally.
            ''super+d=text:\x02\x1c''
            ''super+shift+d=text:\x02\x1f''

            # Cmd+1–9 selects the corresponding tmux tab.
            ''super+physical:one=text:\x02\x31''
            ''super+physical:two=text:\x02\x32''
            ''super+physical:three=text:\x02\x33''
            ''super+physical:four=text:\x02\x34''
            ''super+physical:five=text:\x02\x35''
            ''super+physical:six=text:\x02\x36''
            ''super+physical:seven=text:\x02\x37''
            ''super+physical:eight=text:\x02\x38''
            ''super+physical:nine=text:\x02\x39''
          ];
        };

        themes.candy = {
          background = "#000000";
          palette = [
            "0=#000000"
            "1=#ec392c"
            "2=#b3e439"
            "3=#fea525"
            "4=#cfa3ff"
            "5=#fd4285"
            "6=#76dff3"
            "7=#f4f4f4"
            "8=#676767"
            "9=#ff4036"
            "10=#c5fa41"
            "11=#ffb450"
            "12=#dfc2ff"
            "13=#ff679f"
            "14=#9aefff"
            "15=#feffff"
          ];
        };
      };

      # Refresh Ghostty's shell integration environment when attaching to tmux.
      programs.tmux.extraConfig = ''
        set -ag update-environment "GHOSTTY_RESOURCES_DIR GHOSTTY_SHELL_FEATURES GHOSTTY_BIN_DIR TERMINFO"
      '';
    }
  );
}
