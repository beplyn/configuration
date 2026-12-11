{
  config,
  lib,
  pkgs,
  themeName,
  themeTable,
  ...
}:

# OpenRGB server, every LED in the theme's colour
let
  cfg = config.services.hardware.openrgb;
  # the pastel accents wash out to near white on LEDs, so home-manager/lib/themes.nix
  # has darker, saturated takes on them
  inherit (themeTable.${themeName}.leds) main keyboard;

  openrgb-stylix = pkgs.writeShellApplication
  {
    name = "openrgb-stylix";
    runtimeInputs = [ cfg.package pkgs.coreutils pkgs.gnugrep ];
    text = builtins.readFile ./openrgb-stylix.sh;
  };
in
{
  options.openrgb.enable = lib.mkEnableOption "OpenRGB with the LEDs in the theme's colour";

  config = lib.mkIf config.openrgb.enable
  {
    services.hardware.openrgb =
    {
      enable = true;
      motherboard = lib.mkDefault "amd";
    };

    # the CLI only talks to the local server, which the GUI uses as well
    environment.systemPackages = [ openrgb-stylix ];

    # once the server has detected everything; the scheme changes on rebuild
    systemd.services.openrgb-stylix =
    {
      description = "Paint the RGB LEDs in the theme's colour";
      wantedBy = [ "openrgb.service" ];
      after = [ "openrgb.service" ];
      bindsTo = [ "openrgb.service" ];
      # a server restart resets the LEDs, so repaint after it too
      partOf = [ "openrgb.service" ];
      restartTriggers = [ main keyboard ];
      serviceConfig =
      {
        Type = "oneshot";
        RemainAfterExit = true;
        ExecStart = "${lib.getExe openrgb-stylix} ${main} ${keyboard}";
        DynamicUser = true;
        # OpenRGB keeps a config dir in $HOME
        StateDirectory = "openrgb-stylix";
        Environment = "HOME=%S/openrgb-stylix";
      };
    };

    # the GUI in the tray at login, a client of the server
    systemd.user.services.openrgb-gui =
    {
      description = "OpenRGB GUI in the tray";
      wantedBy = [ "graphical-session.target" ];
      partOf = [ "graphical-session.target" ];
      after = [ "graphical-session.target" ];
      serviceConfig =
      {
        # skip the greeter, whose home is read-only /var/empty
        ExecCondition = "${pkgs.coreutils}/bin/test -w %h";
        # only a client of the server, which holds the colours
        ExecStart = "${lib.getExe cfg.package} --startminimized --nodetect";
        Restart = "on-failure";
      };
    };

    # some controllers forget their colours over suspend
    powerManagement.resumeCommands = "${config.systemd.package}/bin/systemctl restart --no-block openrgb-stylix.service";
  };
}
