{
  config,
  lib,
  osConfig,
  pkgs,
  subst,
  ...
}:

let
  css = pkgs.writeText "millennium-quick.css" (subst config.themes.palette (builtins.readFile ./quick.css));
  dest = lib.escapeShellArg "${config.xdg.configHome}/millennium/quick.css";
in

{
  config = lib.mkIf osConfig.gaming.enable
  {
    # Millennium reads this on Linux; a store symlink would not reload, so copy it
    home.activation.millenniumQuickCss = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      run mkdir -p "$(dirname ${dest})"
      if [ -L ${dest} ]; then
        run rm ${dest}
      fi
      if [ -e ${dest} ]; then
        run chmod u+w ${dest}
      fi
      run cp --no-preserve=mode ${css} ${dest}
    '';
  };
}
