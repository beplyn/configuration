{ lib, headless, ... }:

{
  imports =
  [
    ./base
    ./services
    ./security
    ./user
    ../theme
  ]
  # servers: no GUI
  ++ lib.optionals (!headless) [ ./desktop ];
}
