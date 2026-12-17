{
  system.homebrew.casks = [ "obsidian" ];

  home =
    { lib, ... }:
    {
      home.shellAliases.ob = lib.escapeShellArg "/Applications/Obsidian.app/Contents/MacOS/Obsidian";
    };
}
