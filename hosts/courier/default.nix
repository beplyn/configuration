{ domain, wgKeys, ... }:

{
  imports = [ ./hardware.nix ./hardware-extra.nix ];

  networking.hostName = "courier";
  encryption.device = "/dev/disk/by-uuid/aa7c8ee2-7954-4fad-a669-de3676be6dc7";
  # watchtower's wg0 peer; it is reached at its DDNS name
  wireguard =
  {
    enable = true;
    address = "10.100.0.3/24";
    # a NetworkManager profile, toggled from the tray
    networkManager = true;
    peers =
    [
      {
        publicKey = wgKeys.watchtower or "";
        allowedIPs = [ "10.100.0.1/32" ];
        endpoint = "${domain}:51820";
        persistentKeepalive = 25;
      }
    ];
  };
  laptop.enable = true;
  toolbox.enable = true;
  services.xserver.xkb.layout = "us";
  console.keyMap = "us";
  monitors =
  [
    {
      name = "eDP-1";
      width = 1920;
      height = 1080;
      refresh = 60.0;
      primary = true;
    }
  ];

  system.stateVersion = "27.05";
}
