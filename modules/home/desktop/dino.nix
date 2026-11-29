{ pkgs, ... }:

# XMPP client (GTK4, libadwaita); OMEMO is on by default. Server: modules/nixos/services/xmpp
{
  home.packages =
  [
    pkgs.dino
  ];
}
