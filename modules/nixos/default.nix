{ lib, headless, ... }:

{
  imports =
  [
    ./base
    ./services
    ./security
    ../../home-manager/theme
  ]
  # servers: no GUI
  ++ lib.optionals (!headless) [ ./desktop ];
}
