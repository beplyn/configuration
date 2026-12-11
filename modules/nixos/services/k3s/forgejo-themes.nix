# Forgejo's custom theme CSS: one theme-<name>.css per scheme in home-manager/lib/themes.nix, generated
# from each scheme's base16 palette (see forgejo-themes/gen.py). Adding or removing a scheme
# in home-manager/lib/themes.nix changes this directory; nothing else needs editing.
{ pkgs, themeTable }:

let
  themes = builtins.mapAttrs (_: t: { inherit (t) scheme; primary = t.primary or null; }) themeTable;
  themesJson = pkgs.writeText "forgejo-themes.json" (builtins.toJSON themes);
in
pkgs.runCommand "forgejo-themes"
{
  nativeBuildInputs = [ (pkgs.python3.withPackages (p: [ p.pyyaml ])) ];
}
''
  python3 ${./forgejo-themes/gen.py} ${pkgs.base16-schemes}/share/themes ${themesJson} $out
''
