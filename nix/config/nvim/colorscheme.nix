{ lib, pkgs, ... }:
{
  colorscheme = "molokai-dark";
  opts.background = "dark";

  extraPlugins = [
    (pkgs.vimUtils.buildVimPlugin {
      pname = "molokai-dark";
      version = "unstable-5c176cc5";
      src = pkgs.fetchFromGitHub {
        owner = "pR0Ps";
        repo = "molokai-dark";
        rev = "5c176cc50a44c0e356f7f15b97857e78236c0194";
        hash = "sha256-7tgKhkOtnbtbDeTTf52q4aTLfT+LvfnxGbgdnAlC2OA=";
      };
    })
  ];

  # Codeview uses these backgrounds while preserving syntax foregrounds.
  # Register the hook before Nixvim loads the colorscheme for the first time.
  extraConfigVim = lib.mkBefore ''
    augroup DiffBackgrounds
      autocmd!
      autocmd ColorScheme * highlight DiffAdd guibg=#244032 ctermbg=22
      autocmd ColorScheme * highlight DiffDelete guibg=#50252a ctermbg=52
    augroup END
  '';

  highlightOverride = {
    # Invisible vertical split.
    VertSplit = {
      fg = "bg";
      bg = "bg";
      update = true;
    };

    # Add a line below the Tree-sitter context.
    TreesitterContextBottom = {
      underline = true;
      sp = "gray";
      cterm.__empty = null;
    };

    # Make Neogit diff highlights more readable.
    NeogitDiffAdd = {
      fg = "white";
      ctermfg = 15;
    };
    NeogitDiffAddHighlight = {
      fg = "#2bff2b";
      ctermfg = 47;
    };

    # Highlight typos more visibly while keeping the colorscheme's underline.
    SpellBad = {
      bg = "#660000";
      update = true;
    };
  };

  extraConfigLuaPost = ''
    -- Use the Search highlight for IncSearch too.
    vim.api.nvim_set_hl(0, "IncSearch", vim.api.nvim_get_hl(0, { name = "Search" }))
  '';

  # Palette for Neovim's embedded terminals.
  globals = {
    terminal_color_0 = "#000000"; # black
    terminal_color_1 = "#ec392c"; # red
    terminal_color_2 = "#b3e439"; # green
    terminal_color_3 = "#fea525"; # yellow
    terminal_color_4 = "#cfa3ff"; # blue
    terminal_color_5 = "#fd4285"; # magenta
    terminal_color_6 = "#76dff3"; # cyan
    terminal_color_7 = "#f4f4f4"; # white
    terminal_color_8 = "#676767"; # bright black
    terminal_color_9 = "#ff4036"; # bright red
    terminal_color_10 = "#c5fa41"; # bright green
    terminal_color_11 = "#ffb450"; # bright yellow
    terminal_color_12 = "#dfc2ff"; # bright blue
    terminal_color_13 = "#ff679f"; # bright magenta
    terminal_color_14 = "#9aefff"; # bright cyan
    terminal_color_15 = "#feffff"; # bright white
  };
}
