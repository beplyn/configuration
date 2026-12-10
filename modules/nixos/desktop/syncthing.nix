{
  # sync 22000 (tcp+udp), local discovery 21027 (udp)
  networking.firewall =
  {
    allowedTCPPorts = [ 22000 ];
    allowedUDPPorts = [ 21027 22000 ];
  };
}
