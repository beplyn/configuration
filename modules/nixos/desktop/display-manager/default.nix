# SDDM on Wayland, logging into Hyprland, in the shell's look
{
  config,
  lib,
  pkgs,
  subst,
  username,
  ...
}:

let
  p = config.themes.palette;
  radius = config.themes.shell.radius;
  # same blur rebuild applies to wallpaper-pick's result
  fallback = pkgs.runCommand "greeter-wallpaper.png" { nativeBuildInputs = [ pkgs.imagemagick ]; } ''
    magick ${config.stylix.image} -resize 1920x1080^ -filter Gaussian -blur 0x20 -level 0%,100%,0.85 "png24:$out"
  '';
  snowflake = "${pkgs.nixos-icons}/share/icons/hicolor/256x256/apps/nix-snowflake.png";

  # #AARRGGBB, the alpha goes in front of the hex
  withAlpha = alpha: colour: "#${alpha}${lib.removePrefix "#" colour}";
  main = pkgs.writeText "Main.qml" (subst
  {
    background = p.background;
    card = withAlpha "f0" p.background;
    scrim = withAlpha "b3" p.background;
    surface = p.surface;
    foreground = p.foreground;
    subtext = p.subtext;
    blue = p.blue;
    red = p.red;
    hover = withAlpha "24" p.blue;
    radius = toString radius;
    sans = config.stylix.fonts.sansSerif.name;
    mono = config.stylix.fonts.monospace.name;
  } (builtins.readFile ./sddm-theme/Main.qml));
  # sddm looks for themes under share/sddm/themes
  theme = pkgs.runCommand "sddm-theme-rice" { } ''
    dir=$out/share/sddm/themes/rice
    mkdir -p $dir
    cp ${main} $dir/Main.qml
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
