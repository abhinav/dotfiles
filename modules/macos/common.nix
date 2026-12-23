{
  system = { pkgs, ... }: {
    homebrew.casks = [
      "1password"
      "google-chrome"
      "google-drive"
      "orbstack"
    ];

    environment.systemPackages = with pkgs; [
      caffeine
    ];
  };
}
