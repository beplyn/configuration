# The bar's calendar: events in ~/.local/share/calendars/local (quickshell calls it)
{ pkgs }:

pkgs.writers.writePython3Bin "haku-calendar"
{
  libraries = with pkgs.python3Packages;
  [
    icalendar
    python-dateutil
    recurring-ical-events
  ];
  flakeIgnore = [ "E501" ];
}
  (builtins.readFile ./haku-calendar.py)
