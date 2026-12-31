{
  homeManager.programs.zsh = {
    autosuggestion.enable = true;

    localVariables = {
      ZSH_AUTOSUGGEST_USE_ASYNC = "1"; # Fetch suggestions in the background.
      ZSH_AUTOSUGGEST_MANUAL_REBIND = "1"; # Bind widgets once at the first prompt.
    };
  };
}
