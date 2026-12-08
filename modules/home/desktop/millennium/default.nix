{
  config,
  lib,
  inputs,
  osConfig,
  pkgs,
  subst,
  ...
}:

let
  # "#rrggbb" -> "r, g, b", the form SpaceTheme's root.css takes
  rgb = hex:
    let
      h = lib.removePrefix "#" hex;
      part = i: toString (lib.fromHexString (builtins.substring (i * 2) 2 h));
    in
    "${part 0}, ${part 1}, ${part 2}";

  palette = lib.mapAttrs (_: rgb) config.themes.palette;

  theme = pkgs.runCommand "spacetheme-for-steam" { }
    ''
      cp -r ${inputs.spacetheme} $out
      chmod -R u+w $out
      cp ${pkgs.writeText "root.css" (subst palette (builtins.readFile ./root.css))} $out/src/css/root.css
      # the upstream background is a remote image loaded on every steamcommunity page
      : > $out/src/css/custom/customBackground.css
    '';
in

{
  config = lib.mkIf osConfig.gaming.enable
  {
    home.file.".local/share/Steam/millennium/themes/SpaceTheme for Steam" =
    {
      source = theme;
      recursive = true;
    };
  };
}
