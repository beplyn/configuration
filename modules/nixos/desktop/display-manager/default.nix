# SDDM on Wayland, logging into Hyprland, in the shell's look
{
  config,
  lib,
  pkgs,
  username,
  ...
}:

let
  p = config.themes.palette;
  # same blur rebuild applies to wallpaper-pick's result
  fallback = pkgs.runCommand "greeter-wallpaper.png" { nativeBuildInputs = [ pkgs.imagemagick ]; } ''
    magick ${config.stylix.image} -resize 1920x1080^ -filter Gaussian -blur 0x20 -level 0%,100%,0.85 "png24:$out"
  '';
  snowflake = "${pkgs.nixos-icons}/share/icons/hicolor/256x256/apps/nix-snowflake.png";

  # #AARRGGBB, the alpha goes in front of the hex
  withAlpha = alpha: colour: "#${alpha}${lib.removePrefix "#" colour}";

  # the accent is the palette's primary, which lib/themes.nix sets per scheme
  # (the shell uses it too), so each variant picks its own colour
  themeQml = pkgs.writeText "Theme.qml" ''
    import QtQuick 2.15

    // generated from the Stylix palette, see modules/nixos/desktop/display-manager/default.nix
    QtObject
    {
        readonly property color background: "${p.background}"
        readonly property color mantle: "${p.mantle}"
        readonly property color surface: "${p.surface}"
        readonly property color subtext: "${p.subtext}"
        readonly property color foreground: "${p.foreground}"
        readonly property color bright: "${p.bright}"
        readonly property color red: "${p.red}"
        readonly property color primary: "${p.primary}"
        readonly property color scrim: "${withAlpha "b3" p.background}"
        readonly property color hover: "${withAlpha "24" p.primary}"
        readonly property string sans: "${config.stylix.fonts.sansSerif.name}"
        readonly property string mono: "${config.stylix.fonts.monospace.name}"
    }
  '';
  # sddm looks for themes under share/sddm/themes
  theme = pkgs.runCommand "sddm-theme-rice" { } ''
    dir=$out/share/sddm/themes/rice
    mkdir -p $dir
    cp ${./sddm-theme/Main.qml} $dir/Main.qml
    cp ${themeQml} $dir/Theme.qml
    cp ${./sddm-theme/metadata.desktop} $dir/metadata.desktop
    cp ${./sddm-theme/theme.conf} $dir/theme.conf
  '';
in
{
  # the greeter's cursor theme has to be installed system-wide, the same as the shell's
  environment.systemPackages = [ theme config.stylix.cursor.package ];

  # rebuild fills these (the greeter can't read homes); Stylix art until then
  systemd.tmpfiles.rules =
  [
    "d /var/lib/wallpaper 0755 root root -"
    "C /var/lib/wallpaper/current.png 0644 root root - ${fallback}"
    "d /var/lib/AccountsService/icons 0775 root root -"
    "C /var/lib/AccountsService/icons/${username} 0644 root root - ${snowflake}"
  ];

  # weston reads the cursor from its environment, not from sddm's config
  systemd.services.display-manager.environment =
  {
    XCURSOR_THEME = config.stylix.cursor.name;
    XCURSOR_SIZE = toString config.stylix.cursor.size;
    XCURSOR_PATH = "${config.stylix.cursor.package}/share/icons";
  };

  services.displayManager =
  {
    sddm =
    {
      enable = true;
      wayland.enable = true;
      theme = "rice";
      settings.Theme =
      {
        CursorTheme = config.stylix.cursor.name;
        CursorSize = config.stylix.cursor.size;
      };
    };
    defaultSession = "hyprland";
  };
}
