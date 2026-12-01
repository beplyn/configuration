# SDDM on Wayland, logging into Hyprland
{
  config,
  pkgs,
  username,
  ...
}:

let
  # same blur rebuild applies to wallpaper-pick's result
  fallback = pkgs.runCommand "greeter-wallpaper.png" { nativeBuildInputs = [ pkgs.imagemagick ]; } ''
    magick ${config.stylix.image} -resize 1920x1080^ -filter Gaussian -blur 0x20 -level 0%,100%,0.85 "png24:$out"
  '';
  snowflake = "${pkgs.nixos-icons}/share/icons/hicolor/256x256/apps/nix-snowflake.png";
in
{
  # rebuild fills these (the greeter can't read homes); Stylix art until then
  systemd.tmpfiles.rules =
  [
    "d /var/lib/wallpaper 0755 root root -"
    "C /var/lib/wallpaper/current.png 0644 root root - ${fallback}"
    "d /var/lib/AccountsService/icons 0775 root root -"
    "C /var/lib/AccountsService/icons/${username} 0644 root root - ${snowflake}"
  ];

  services.displayManager =
  {
    sddm =
    {
      enable = true;
      wayland.enable = true;
    };
    defaultSession = "hyprland";
  };
}
