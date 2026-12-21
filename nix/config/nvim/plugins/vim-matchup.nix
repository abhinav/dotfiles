{
  plugins.vim-matchup.enable = true;

  # Adjust highlighting of matching pairs to be less intrusive.
  autoCmd = [
    {
      event = "ColorScheme";
      command = "highlight MatchParen guifg=#ef5939 ctermfg=203 gui=bold";
    }
  ];
}
