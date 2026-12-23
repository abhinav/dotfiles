{
  system = { pkgs, ... }: {
    homebrew.casks = [
      "1password"
      "deskpad" # virtual desktop
      "google-chrome"
      "google-drive"
      "orbstack"
    ];

    environment.systemPackages = with pkgs; [
      caffeine
    ];
  };
}
