{ pkgs, ... }:

# XMPP client (GTK4, libadwaita); OMEMO is on by default
{
  home.packages =
  [
    pkgs.dino
  ];
}
