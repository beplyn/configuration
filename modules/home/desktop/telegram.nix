{ pkgs, ... }:

# Telegram desktop client
{
  home.packages =
  [
    pkgs.telegram-desktop
  ];
}
