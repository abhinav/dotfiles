{
  macos.system.homebrew.casks = [ "obsidian" ];

  macos.homeManager =
    { lib, ... }:
    {
      home.shellAliases.ob = lib.escapeShellArg "/Applications/Obsidian.app/Contents/MacOS/Obsidian";
    };
}
