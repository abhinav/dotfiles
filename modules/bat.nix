{
  homeManager = { pkgs, ... }: {
    home.packages = [ pkgs.bat ];

    xdg.configFile."bat/config".text = ''
      --plain
      --paging=always
    '';
  };
}
