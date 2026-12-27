{
  system = { pkgs, ... }: {
    homebrew.casks = [
      "1password"
      "deskpad" # virtual desktop
      "google-chrome"
      "google-drive"
    ];

    environment.systemPackages = with pkgs; [
      caffeine
    ];
  };
}
