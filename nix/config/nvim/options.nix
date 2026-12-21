{
  globals.mapleader = " "; # Space is leader.

  # Don't use Python integration.
  # It just wreaks havoc anytime a virtualenv gets involved.
  withPython3 = false;
  withRuby = false; # unnecessary

  opts = {
    compatible = false; # No backwards compatibility with vi.

    backup = false; # Don't back up edited files.
    writebackup = true; # Temporarily back up files before overwriting.

    backspace = [
      "indent"
      "eol"
      "start"
    ]; # Sane backspace handling.

    ruler = true; # Show the cursor position.
    laststatus = 2; # Always show the status line.
    showcmd = true; # Show incomplete commands.
    hidden = true; # Allow hiding buffers without saving.

    history = 50; # History of : commands.
    wildmenu = true; # Show options for : completion.

    number = false; # Show the line number of the current line.
    relativenumber = false; # Show relative numbers for other lines.

    # Use 8 tabs for indentation.
    expandtab = false;
    softtabstop = 0;
    shiftwidth = 8;
    tabstop = 8;

    textwidth = 79; # Default to narrow text.
    virtualedit = "all"; # Use virtual spaces.
    scrolloff = 5; # Lines below the cursor when scrolling.

    # Preserve existing indentation as much as possible.
    copyindent = true;
    preserveindent = true;
    autoindent = true;

    incsearch = true; # Show search results incrementally.
    wrap = false; # Don't wrap long lines.

    # Ignore casing when searching, except when uppercase is specified.
    ignorecase = true;
    smartcase = true;
    tagcase = "followscs"; # Follow the same rules for tag searches.

    # Show :s results incrementally and highlight search results.
    inccommand = "split";
    hlsearch = true;

    lazyredraw = true; # Don't redraw while running macros.
    visualbell = true; # Don't beep.
    mouse = "a"; # Support the mouse.

    termguicolors = true;

    # New splits should go below or to the right of the current window.
    splitbelow = true;
    splitright = true;

    foldmethod = "marker"; # Fold by markers.
    foldenable = false; # Open files unfolded.
    foldlevel = 5; # Keep folds through level 5 open when folding is enabled.

    # Timeout for partial key sequences.
    # Needed for which-key.
    timeout = true;
    timeoutlen = 500;

    # Show tabs and trailing spaces.
    list = false;
    listchars = {
      tab = "» ";
      trail = ".";
    };

    # Patterns to ignore in wildcard expansions.
    wildignore = [
      "*/cabal-dev"
      "*/dist"
      "*.o"
      "*.class"
      "*.pyc"
      "*.hi"
    ];

    completeopt = [
      "noinsert"
      "menuone"
      "noselect"
      "preview"
    ];
  };

  diagnostic.settings = {
    virtual_text = false;

    # Show multi-line diagnostics only for the current line.
    virtual_lines.only_current_line = true;
  };

  extraConfigLuaPre = ''
    -- When showing diffs, fill deleted lines with this.
    vim.opt.fillchars:append {diff = '·'}
  '';
}
