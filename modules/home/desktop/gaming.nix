{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:

let
  p = config.themes.palette;
in

{
  config = lib.mkIf osConfig.gaming.enable
  {
    programs.prismlauncher =
    {
      enable = true;
      settings =
      {
        IconTheme = "flat";
        # the system locale is empty under this session, so Prism asks every launch
        UseSystemLocale = false;
        Language = "en_GB";
        MaxMemAlloc = 18432;
        MenuBarInsteadOfToolBar = false;
      };
      themes.theme =
      {
        theme =
        {
          name = "theme";
          widgets = "Fusion";
          colors =
          {
            AlternateBase = p.muted;
            Base = p.background;
            BrightText = p.foreground;
            Button = p.surface;
            ButtonText = p.foreground;
            Highlight = p.accent;
            HighlightedText = p.background;
            Link = p.blue;
            Text = p.foreground;
            ToolTipBase = p.background;
            ToolTipText = p.foreground;
            Window = p.background;
            WindowText = p.foreground;
            fadeAmount = 0.5;
            fadeColor = p.muted;
          };
        };
      };
    };

    home.activation.prismlauncherUpdateConfig = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      ${lib.getExe pkgs.crudini} --set \
        "${config.xdg.dataHome}/PrismLauncher/prismlauncher_update.cfg" \
        "" auto_check false
    '';
  };
}
