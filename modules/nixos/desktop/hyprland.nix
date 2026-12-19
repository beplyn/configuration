{ lib, pkgs, ... }:

# the desktop; its config is dotfiles/hyprland, stowed into ~. The module
# brings the portal (xdph), polkit and the session file.
{
  programs.hyprland =
  {
    enable = true;
    xwayland.enable = true;
  };

  # hide hyprland-uwsm.desktop, hyprland.lua runs the session
  environment.sessionVariables.XDG_DATA_DIRS = lib.mkBefore
  [
    "${pkgs.writeTextDir "share/wayland-sessions/hyprland-uwsm.desktop" ''
      [Desktop Entry]
      Name=Hyprland (uwsm-managed)
      Type=Application
      Hidden=true
    ''}/share"
  ];

  # other hypr tools; the daemons are user units (dotfiles/services)
  environment.systemPackages =
  [
    pkgs.hyprpicker
    # the shell's OCR picker (Super+Shift+t): text out of a screen region
    (pkgs.tesseract.override { enableLanguages = [ "eng" "hun" ]; })
    pkgs.hyprsysteminfo
    pkgs.hyprpwcenter
    pkgs.hyprshutdown
  ];

  # the shell's instant replay (Super+Alt+r saves the last minute); the
  # module's setcap wrapper captures a monitor with no portal prompt
  programs.gpu-screen-recorder.enable = true;

  # portal only: no DCC, or Chromium screen shares fail on radeonsi
  systemd.user.services.xdg-desktop-portal-hyprland.environment.AMD_DEBUG = "nodcc";

  # Electron on Wayland
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  # hyprlock's PAM service
  security.pam.services.hyprlock = { };
}
