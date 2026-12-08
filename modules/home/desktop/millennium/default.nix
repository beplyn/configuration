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

  # same variables as the theme's root.css, forced over Millennium's saved values
  overrides = pkgs.writeText "millennium-quick.css"
    (lib.replaceStrings [ ";" ] [ " !important;" ] (subst palette (builtins.readFile ./root.css)));
  dest = lib.escapeShellArg "${config.xdg.configHome}/millennium/quick.css";

  theme = pkgs.runCommand "spacetheme-for-steam" { }
    ''
      cp -r ${inputs.spacetheme} $out
      chmod -R u+w $out
      cp ${pkgs.writeText "root.css" (subst palette (builtins.readFile ./root.css))} $out/src/css/root.css
      # the upstream background is a remote image loaded on every steamcommunity page
      : > $out/src/css/custom/customBackground.css
    '';

  # Millennium plugins, from their release zips
  plugins =
  {
    extendium = pkgs.fetchzip
    {
      url = "https://github.com/BossSloth/Extendium/releases/download/v2.0.5/extendium-2.0.5.zip";
      hash = "sha256-xLgXWSU06onhi5JACcxbTh3qrgVqtkNRco1dbvcWLtk=";
    };
    hltb-for-millennium = pkgs.fetchzip
    {
      url = "https://github.com/jcdoll/hltb-millennium-plugin/releases/download/v2.3.0/hltb-for-millennium-2.3.0.zip";
      hash = "sha256-OTL60eBpinffKqAVAWMwPKJKxBvf1DzSUnZY4yGuEfY=";
    };
  };
in

{
  config = lib.mkIf osConfig.gaming.enable
  {
    home.file =
    {
      ".local/share/Steam/millennium/themes/SpaceTheme for Steam" =
      {
        source = theme;
        recursive = true;
      };
    }
    // lib.mapAttrs' (name: src: lib.nameValuePair ".local/share/millennium/plugins/${name}"
    {
      source = src;
      recursive = true;
    }) plugins;

    # Millennium reads this on Linux; a store symlink would not reload, so copy it
    home.activation.millenniumQuickCss = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      run mkdir -p "$(dirname ${dest})"
      if [ -L ${dest} ]; then
        run rm ${dest}
      fi
      if [ -e ${dest} ]; then
        run chmod u+w ${dest}
      fi
      run cp --no-preserve=mode ${overrides} ${dest}
    '';
  };
}
