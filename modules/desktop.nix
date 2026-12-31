{
  macos.system = { config, lib, ... }: {
    system.keyboard = {
      enableKeyMapping = true;
      remapCapsLockToEscape = true;
    };

    system.defaults = {
      dock = {
        autohide = true;
        orientation = "bottom";
        show-recents = false;
        mru-spaces = false;
        tilesize = 60;
        wvous-br-corner = 1; # Disable the default Quick Note hot corner.

        persistent-others = [
          {
            folder = {
              path = "${config.system.primaryUserHome}/Downloads";
              arrangement = "date-added";
              displayas = "folder";
              showas = "fan";
            };
          }
        ];
      };

      finder.NewWindowTarget = "Home";
      screencapture.location = "~/Downloads";

      trackpad = {
        Clicking = true;
        TrackpadRightClick = true;
        TrackpadThreeFingerDrag = true;
        TrackpadThreeFingerHorizSwipeGesture = 0; # Disabled.
        TrackpadFourFingerHorizSwipeGesture = 2; # Swipe between Spaces.
      };

      hitoolbox.AppleFnUsageType = "Do Nothing";

      CustomUserPreferences."com.apple.symbolichotkeys".AppleSymbolicHotKeys =
        let
          # setEnabled : Bool -> [String] -> AttrSet
          # Build an AppleSymbolicHotKeys dictionary keyed by shortcut ID.
          # Each entry has an enabled field set to the supplied state.
          setEnabled =
            enabled: ids:
            lib.genAttrs ids (_: {
              inherit enabled;
            });
        in
        setEnabled false [
          "65" # opt+cmd+space: search in finder
          "164" # unassigned: start dictation
        ];

      WindowManager = {
        EnableStandardClickToShowDesktop = false; # Only in Stage Manager
        EnableTiledWindowMargins = false;
      };

      NSGlobalDomain = {
        AppleInterfaceStyle = "Dark";
        AppleTemperatureUnit = "Celsius";

        # Use 24-hour time as the macOS default.
        AppleICUForce24HourTime = true;

        # Leave lowercase letters as typed at the start of sentences.
        NSAutomaticCapitalizationEnabled = false;

        # Turn off inline suggestions that complete words or phrases.
        NSAutomaticInlinePredictionEnabled = false;

        # Keep two spaces from turning into a period followed by a space.
        NSAutomaticPeriodSubstitutionEnabled = false;

        # Keep double hyphens (--) from turning into em dashes.
        NSAutomaticDashSubstitutionEnabled = false;

        # Keep straight single and double quotes from turning into curly quotes.
        NSAutomaticQuoteSubstitutionEnabled = false;

        # Leave spelling corrections to the user.
        NSAutomaticSpellingCorrectionEnabled = false;
      };

      menuExtraClock = {
        ShowDate = 0; # When space allows
        ShowDayOfWeek = true;
      };
    };
  };
}
