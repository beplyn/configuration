{
  # user service runs in every session; the tray app is the GUI, web UI at 127.0.0.1:8384
  services.syncthing =
  {
    enable = true;
    tray.enable = true;
  };
}
