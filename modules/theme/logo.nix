# The NixOS logomark in the palette's colours: $logo/logo.{png,svg} (fastfetch, LUKS, forgejo).
{ config, lib, pkgs, ... }:

let
  p = config.themes.palette;

  logoSrc = pkgs.fetchurl
  {
    url = "https://brand.nixos.org/logos/nixos-logomark-rainbow-gradient-recommended.svg";
    hash = "sha256-7ocmPegGstz/0Mp2LCstJ6mPeq3lqvvx4dU9J28Hr5g=";
  };

  # each gradient of the rainbow logo, by the stop colours it uses, to a palette colour
  families =
  [
    { from = [ "#9e0000" "#af0000" "#c10100" ]; to = p.red; }
    { from = [ "#dc5500" "#ee5e00" "#ff6705" ]; to = p.orange; }
    { from = [ "#db9917" "#eca412" "#fdb00b" ]; to = p.yellow; }
    { from = [ "#007f2d" "#008d34" "#029b3b" ]; to = p.green; }
    { from = [ "#0270a8" "#007cba" "#0088cc" ]; to = p.blue; }
    { from = [ "#452397" "#4f2da8" "#5a37bb" ]; to = p.purple; }
  ];

  recolour = lib.concatMapStringsSep " " (s: "-e ${lib.escapeShellArg s}")
    (lib.concatMap (f: map (h: "s/${h}/${f.to}/g") f.from) families);

  logo = pkgs.runCommand "nixos-logo"
  {
    nativeBuildInputs = [ pkgs.imagemagick ];
  }
  ''
    mkdir -p $out
    sed ${recolour} ${logoSrc} > $out/logo.svg
    magick -background none -density 600 $out/logo.svg -trim +repage -resize 256x256 PNG32:$out/logo.png
  '';
in
{
  options.themes.logo = lib.mkOption
  {
    type = lib.types.package;
    readOnly = true;
    description = "The NixOS logomark as logo.png and logo.svg, in the palette's colours.";
  };

  config.themes.logo = logo;
}
