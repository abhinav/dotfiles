{
  homeManager = { lib, ... }: {
    programs.bash = {
      enable = true;

      profileExtra = lib.mkAfter ''
        if [ -f ~/.profile.d/local ]; then
          source ~/.profile.d/local
        fi
      '';
    };
  };
}
