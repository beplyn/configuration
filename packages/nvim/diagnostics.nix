{
  # nvim 0.11+ hides virtual text by default; show messages inline
  diagnostic.settings =
  {
    virtual_text = true;
    severity_sort = true;
  };

  plugins.trouble =
  {
    enable = true;
    settings =
    {
      auto_close = true;
      auto_preview = true;
      focus = true;
      use_diagnostic_signs = true;
    };
  };
}
