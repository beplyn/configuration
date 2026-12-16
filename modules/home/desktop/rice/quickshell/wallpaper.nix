# hyprpaper draws, Mod+W picks, rebuild runs `wallpaper random`
{
  config,
  lib,
  osConfig,
  pkgs,
  subst,
  themeName,
  themeTable,
  ...
}:

let
  hyprctl = lib.getExe' osConfig.programs.hyprland.package "hyprctl";

  # uncoloured sources; git skips an empty folder
  sources = lib.optionalString (builtins.pathExists ./wallpapers) "${./wallpapers}";
  cache = "${config.xdg.cacheHome}/wallpapers";

  # recoloured wallpapers and thumbnails, built once per theme
  recoloured = pkgs.runCommand "wallpapers-${themeName}"
  {
    nativeBuildInputs = [ pkgs.lutgen pkgs.imagemagick ];
  }
  ''
    export HOME="$TMPDIR"
    mkdir -p "$out/thumbs"
    ${lib.optionalString (sources != "") ''
      for src in ${sources}/*; do
        stem="$(basename "''${src%.*}")"
        lutgen apply -p ${themeTable.${themeName}.scheme} -o "$out/$stem.jpg" "$src"
      done
    ''}
    for img in "$out"/*.jpg; do
      magick "$img" -resize 640x360^ -gravity center -extent 640x360 -quality 85 "$out/thumbs/$(basename "$img")"
    done
  '';

  wallpaper = pkgs.writeShellApplication
  {
    name = "wallpaper";
    runtimeInputs = [ pkgs.coreutils pkgs.findutils ];
    text = subst { inherit cache hyprctl; } (builtins.replaceStrings [ "#!/usr/bin/env bash\n" ] [ "" ] (builtins.readFile ../../../../../dotfiles/bin/.local/bin/wallpaper));
  };

  # recolor [-o DIR] IMAGE...: one copy per theme, for trying new ones
  recolor = pkgs.writeShellApplication
  {
    name = "recolor";
    runtimeInputs = [ pkgs.lutgen ];
    text = ''
      out=
      if [ "''${1:-}" = "-o" ]; then
        out="$2"
        shift 2
        mkdir -p "$out"
      fi
      if [ $# -eq 0 ]; then
        echo "usage: recolor [-o DIR] IMAGE..." >&2
        exit 1
      fi
      for img in "$@"; do
        stem="$(basename "''${img%.*}")"
        dir="''${out:-$(dirname "$img")}"
        ${lib.concatLines (lib.mapAttrsToList (name: t: ''
          lutgen apply -p ${t.scheme} -o "$dir/$stem-${name}.png" "$img"
        '') themeTable)}
      done
    '';
  };
in
{
  home.packages = [ pkgs.lutgen recolor wallpaper ];

  # file by file, so the folder stays writable for current.jpg; a theme
  # switch swaps the links, and current.jpg follows by name
  xdg.cacheFile."wallpapers" =
  {
    source = recoloured;
    recursive = true;
  };

  # until the first pick (rebuild's `wallpaper random`), the first recoloured one
  home.activation.wallpaper = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    [ -e "${cache}/current.jpg" ] || run ln -sfn "$(find ${recoloured} -maxdepth 1 -name "*.jpg" | sort | head -n1)" "${cache}/current.jpg"
  '';

  # the sources in the checkout, so new ones land in the repo
  home.file."Pictures/Wallpapers".source =
    config.lib.file.mkOutOfStoreSymlink "/etc/nixos/modules/home/desktop/rice/quickshell/wallpapers";

  lib.haku.wallpaper =
  {
    inherit cache;
    bin = lib.getExe wallpaper;
  };
}
