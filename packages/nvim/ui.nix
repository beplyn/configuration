{
  host,
  lib,
  subst,
  ...
}:
let
  p = host.palette;
  transparent = lib.mkForce "NONE";
  # what Stylix's nixvim target set: mini.base16 in the scheme, see-through behind text and numbers
  clear = { bg = "none"; ctermbg = "none"; };
in
{
  plugins.mini =
  {
    enable = true;
    modules.base16.palette = host.base16;
  };
  opts.guifont = "${host.font.name}:h${toString host.font.size}";

  # the cursor glides to where it goes, leaving a smear in the accent colour, in any
  # terminal; WezTerm draws the legacy computing block glyphs itself, so the smear's
  # edges come out smooth
  plugins.smear-cursor =
  {
    enable = true;
    settings =
    {
      cursor_color = p.accent;
      stiffness = 0.7;
      trailing_stiffness = 0.4;
      distance_stop_animating = 0.3;
      smear_between_buffers = true;
      smear_between_neighbor_lines = true;
      smear_insert_mode = true;
      legacy_computing_symbols_support = true;
    };
  };

  opts.termguicolors = true;
  highlightOverride =
  {
    # Stylix's see-through background; Normal and LineNr are under Transparency
    NonText = clear;

    # the start screen (snacks.dashboard)
    SnacksDashboardHeader.fg = p.cyan;
    SnacksDashboardKey.fg = p.accent;
    SnacksDashboardIcon.fg = p.accent;
    SnacksDashboardDesc.fg = p.subtext;
    SnacksDashboardTitle.fg = p.blue;
    SnacksDashboardFooter.fg = p.muted;

    # --- Punctuation (comments: lua/highlights.lua) ---
    "@punctuation.delimiter".fg = p.subtext;
    "@punctuation.bracket".fg = p.cyan;
    "@punctuation.special".fg = p.purple;

    # --- Identifiers ---
    "@variable".fg = p.foreground;
    "@variable.builtin".fg = p.purple;
    "@variable.builtin".bold = true;
    "@variable.parameter".fg = p.red;
    "@variable.member".fg = p.blue;
    "@property".fg = p.yellow;
    "@field".fg = p.yellow;

    # --- Keywords ---
    "@keyword".fg = p.purple;
    "@keyword".bold = true;
    "@operator".fg = p.purple;
    "@type".fg = p.yellow;
    "@function".fg = p.blue;
    "@function.builtin".fg = p.blue;
    "@function.builtin".bold = true;

    # --- Literals ---
    "@string".fg = p.green;
    "@string.special".fg = p.cyan;
    "@string.special.path".fg = p.cyan;
    "@string.special.uri".fg = p.cyan;
    "@escape".fg = p.red;
    "@boolean".fg = p.orange;
    "@boolean".bold = true;
    "@number".fg = p.orange;
    "@constant".fg = p.orange;
    "@embedded".fg = p.yellow;

    # --- Transparency ---
    Normal =
    {
      bg = transparent;
      ctermbg = transparent;
    };
    NormalNC =
    {
      bg = transparent;
      ctermbg = transparent;
    };
    # NormalFloat, FloatBorder: lua/highlights.lua
    FoldColumn.bg = transparent;
    EndOfBuffer.bg = transparent;
    WinSeparator =
    {
      bg = transparent;
      fg = p.surface;
    };

    # --- Treesitter context ---
    TreesitterContext.bg = transparent;
    TreesitterContextLineNumber =
    {
      bg = transparent;
      fg = p.subtext;
    };
    TreesitterContextBottom =
    {
      underline = false;
      bg = transparent;
    };

    # transparent gutter, keep diff colours
    GitSignsAddNr =
    {
      bg = transparent;
      fg = p.green;
    };
    GitSignsChangeNr =
    {
      bg = transparent;
      fg = p.blue;
    };
    GitSignsDeleteNr =
    {
      bg = transparent;
      fg = p.red;
    };
    SignColumn.bg = transparent;
    LineNr.bg = transparent;
    LineNrAbove.bg = transparent;
    LineNrBelow.bg = transparent;
    CursorLine.bg = transparent;
    CursorLineNr =
    {
      bg = transparent;
      fg = p.accent;
      bold = true;
    };
    CursorLineSign.bg = transparent;
    CursorLineFold.bg = transparent;
    TabLine.bg = transparent;
    TabLineFill.bg = transparent;
    TabLineSel =
    {
      bg = transparent;
      fg = p.accent;
    };

    BufferLineDevIconNix.bg = transparent;
    BufferLineDevIconNixSelected.bg = transparent;
    BufferLineDevIconDefault.bg = transparent;
    BufferLineDevIconDefaultSelected.bg = transparent;
    DevIconNix =
    {
      bg = transparent;
      fg = p.blue;
    };
  };
  autoCmd =
  [
    {
      event =
      [
        "ColorScheme"
        "VimEnter"
      ];
      pattern = [ "*" ];
      callback =
      {
        __raw = subst p (builtins.readFile ./lua/highlights.lua);
      };
    }
  ];

  plugins =
  {
    # the start screen: shortcuts on the left; recent files, projects and the repo's
    # git status on the right
    snacks =
    {
      enable = true;
      settings.dashboard =
      {
        enabled = true;
        preset =
        {
          header = ''
                  _     _
             _ _ (_)_ _| |_ __ _ _ __  ___
            | ' \| \ \ /  _/ _` | '_ \/ -_)
            |_||_|_/_\_\\__\__,_| .__/\___|
                                |_|
          '';
          keys =
          [
            { icon = " "; key = "n"; desc = "New file"; action = ":ene | startinsert"; }
            { icon = "󰈞 "; key = "f"; desc = "Find file"; action = ":Telescope find_files"; }
            { icon = "󰄉 "; key = "r"; desc = "Recent files"; action = ":Telescope oldfiles"; }
            { icon = "󰊄 "; key = "g"; desc = "Live grep"; action = ":Telescope live_grep"; }
            { icon = " "; key = "s"; desc = "Restore session"; action = ":AutoSession restore"; }
            { icon = " "; key = "c"; desc = "Config"; action = ":cd /etc/nixos | e flake.nix"; }
            { icon = "󰩈 "; key = "q"; desc = "Quit"; action = ":qa"; }
          ];
        };
        sections =
        [
          { section = "header"; }
          { section = "keys"; gap = 1; padding = 1; }
          { section = "startup"; }
          {
            pane = 2;
            icon = " ";
            title = "Recent files";
            section = "recent_files";
            indent = 2;
            padding = 1;
          }
          {
            pane = 2;
            icon = " ";
            title = "Projects";
            section = "projects";
            indent = 2;
            padding = 1;
          }
          {
            pane = 2;
            icon = " ";
            title = "Git status";
            section = "terminal";
            enabled.__raw = "function() return Snacks.git.get_root() ~= nil end";
            cmd = "git status --short --branch --renames";
            height = 5;
            padding = 1;
            ttl = 300;
            indent = 3;
          }
        ];
      };
    };

    lualine =
    {
      enable = true;
      settings =
      {
        options =
        {
          globalstatus = true;
          # no fills; the mode shows as accent-coloured text
          theme =
          let
            mode = fg:
            {
              a =
              {
                inherit fg;
                bg = "NONE";
                gui = "bold";
              };
              b =
              {
                fg = p.subtext;
                bg = "NONE";
              };
              c =
              {
                fg = p.subtext;
                bg = "NONE";
              };
            };
          in
          {
            normal = mode p.accent;
            insert = mode p.green;
            visual = mode p.yellow;
            replace = mode p.red;
            command = mode p.orange;
            terminal = mode p.cyan;
            inactive = mode p.muted;
          };
          component_separators = "";
          section_separators = "";
        };
      };
    };

    bufferline =
    {
      enable = true;
      settings.options =
      {
        mode = "buffers";
        # own the highlights; mini.base16 otherwise overrides them
        themable = false;
        diagnostics = "nvim_lsp";
        indicator.style = "none";
        separator_style = "thin";
        show_buffer_close_icons = false;
        show_close_icon = false;
      };
      settings.highlights =
      {
        fill.bg = "NONE";
        background.bg = "NONE";
        tab.bg = "NONE";
        tab_selected =
        {
          bg = "NONE";
          fg = p.accent;
        };
        separator_selected =
        {
          fg = "NONE";
          bg = "NONE";
        };
        separator =
        {
          fg = "NONE";
          bg = "NONE";
        };
        buffer_selected =
        {
          bg = "NONE";
          fg = p.accent;
          bold = true;
        };
        buffer_visible.bg = "NONE";
        indicator_selected =
        {
          fg = "NONE";
          bg = "NONE";
        };
        indicator_visible =
        {
          fg = "NONE";
          bg = "NONE";
        };
        modified_selected.bg = "NONE";
      };
    };

    web-devicons.enable = true;
  };
}
