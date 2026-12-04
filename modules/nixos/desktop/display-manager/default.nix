# SDDM on Wayland, logging into Hyprland, in the shell's look
{
  config,
  lib,
  pkgs,
  ...
}:

let
  p = config.themes.palette;
  # what sddm's weston gets by default, with the keyboard from the host
  westonIni = pkgs.writeText "weston.ini" ''
    [keyboard]
    keymap_layout=${config.services.xserver.xkb.layout}

    [libinput]
    enable-tap=true
  '';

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
        readonly property int radius: ${toString config.themes.shell.radius}
        readonly property int innerRadius: ${toString config.themes.shell.innerRadius}
        readonly property color muted: "${p.muted}"
        readonly property color red: "${p.red}"
        readonly property color yellow: "${p.warning}"
        readonly property color primary: "${p.primary}"
        readonly property color scrimTop: "${withAlpha "59" p.background}"
        readonly property color scrimBottom: "${withAlpha "e6" p.background}"
        readonly property color card: "${withAlpha "d9" p.mantle}"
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
  # `sddm-preview`: the greeter in a window on this session, with the rice theme, to
  # look at changes without logging out. Test mode: its login and power calls
  # don't reach the system, but leave the power buttons alone all the same.
  # the preview's copy of the theme: the power calls only print a line, so a preview
  # never suspends or shuts anything down
  previewTheme = pkgs.runCommand "sddm-theme-rice-preview" { }
  ''
    mkdir -p $out/share/sddm/themes/rice
    cp ${theme}/share/sddm/themes/rice/* $out/share/sddm/themes/rice/
    chmod -R u+w $out
    sed -i \
      -e 's/sddm\.suspend();/console.log("preview: suspend (not run)");/' \
      -e 's/sddm\.reboot();/console.log("preview: reboot (not run)");/' \
      -e 's/sddm\.powerOff();/console.log("preview: shut down (not run)");/' \
      $out/share/sddm/themes/rice/Main.qml
  '';

  preview = pkgs.writeShellApplication
  {
    name = "sddm-preview";
    text = ''
      export QT_QPA_PLATFORM="''${QT_QPA_PLATFORM:-wayland}"
      exec ${config.services.displayManager.sddm.package}/bin/sddm-greeter-qt6 --test-mode --theme ${previewTheme}/share/sddm/themes/rice "$@"
    '';
  };
in
{
  # the greeter's cursor theme has to be installed system-wide, the same as the shell's
  environment.systemPackages = [ theme preview config.stylix.cursor.package ];

  # rebuild fills these (the greeter can't read homes); Stylix art until then
  systemd.tmpfiles.rules =
  [
    "d /var/lib/wallpaper 0755 root root -"
    "C /var/lib/wallpaper/current.jpg 0644 root root - ${config.stylix.image}"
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
      settings =
      {
        Theme =
        {
          CursorTheme = config.stylix.cursor.name;
          CursorSize = config.stylix.cursor.size;
        };
        # the greeter client draws its own cursor, from its own environment
        General.GreeterEnvironment = lib.concatStringsSep "," [
          "XCURSOR_THEME=${config.stylix.cursor.name}"
          "XCURSOR_SIZE=${toString config.stylix.cursor.size}"
          "XCURSOR_PATH=${config.stylix.cursor.package}/share/icons"
        ];
      };
      # the cursor is set on weston's own command line, sddm's helper doesn't pass the env on
      wayland.compositorCommand = lib.concatStringsSep " " [
        "${pkgs.coreutils}/bin/env"
        "XCURSOR_THEME=${config.stylix.cursor.name}"
        "XCURSOR_SIZE=${toString config.stylix.cursor.size}"
        "XCURSOR_PATH=${config.stylix.cursor.package}/share/icons"
        "${pkgs.weston}/bin/weston --shell=kiosk -c ${westonIni}"
      ];
    };
    defaultSession = "hyprland";
  };
}
