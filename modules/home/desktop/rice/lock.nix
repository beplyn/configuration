{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:

# hyprlock over the picked wallpaper; colours from the palette.
let
  p = config.themes.palette;
  innerRadius = config.themes.shell.innerRadius;
  rgb = color: "rgb(${lib.removePrefix "#" color})";
  # the shell's panels: 94% base00
  panel = "rgba(${lib.removePrefix "#" p.background}ee)";
  font = config.stylix.fonts.monospace.name;
  hyprlock = lib.getExe config.programs.hyprlock.package;
  pidof = lib.getExe' pkgs.procps "pidof";
  loginctl = lib.getExe' pkgs.systemd "loginctl";
  hyprctl = lib.getExe' osConfig.programs.hyprland.package "hyprctl";
  # the Lua config takes a Lua dispatcher
  dpms = action: "${hyprctl} dispatch 'hl.dsp.dpms({ action = \"${action}\" })'";
  avatar = "${config.xdg.cacheHome}/pfp.png";

  # ~/.pfp (set at rebuild) -> square png; snowflake if missing or unreadable
  pfp = pkgs.writeShellApplication
  {
    name = "pfp";
    runtimeInputs = [ pkgs.imagemagick pkgs.coreutils ];
    text = ''
      mkdir -p "$(dirname "${avatar}")"
      tmp="$(mktemp "${avatar}.XXXXXX")"
      if ! magick "$HOME/.pfp[0]" -resize 256x256^ -gravity center -extent 256x256 "png:$tmp" 2>/dev/null; then
        cp -f ${pkgs.nixos-icons}/share/icons/hicolor/256x256/apps/nix-snowflake.png "$tmp"
      fi
      mv -f "$tmp" "${avatar}"
    '';
  };
in
{
  # rebuild also runs it, for the greeter's copy
  home.packages = [ pfp ];

  programs.hyprlock =
  {
    enable = true;
    settings =
    {
      general =
      {
        hide_cursor = true;
        ignore_empty_input = true;
      };

      animations.enabled = true;

      # set by `wallpaper`; hyprlock falls back to the colour if missing
      background =
      {
        path = lib.mkForce "${config.lib.haku.wallpaper.cache}/current.jpg";
        # slight blur, like the greeter
        blur_passes = 2;
        blur_size = 4;
      };

      label =
      [
        {
          text = "$TIME";
          color = rgb p.foreground;
          font_size = 96;
          font_family = "${font} Bold";
          position = "0, 250";
          halign = "center";
          valign = "center";
        }
        {
          text = ''cmd[update:60000] date +"%A, %d %B"'';
          color = rgb p.subtext;
          font_size = 20;
          font_family = font;
          position = "0, 160";
          halign = "center";
          valign = "center";
        }
        {
          text = "$USER";
          color = rgb p.foreground;
          font_size = 18;
          font_family = font;
          position = "0, -20";
          halign = "center";
          valign = "center";
        }
        {
          # under the field while Caps Lock is on, read from the keyboard's LED
          text = ''cmd[update:500] if grep -qs 1 /sys/class/leds/*capslock/brightness; then echo "Caps Lock is on"; fi'';
          color = rgb p.yellow;
          font_size = 13;
          font_family = font;
          position = "0, -100";
          halign = "center";
          valign = "center";
        }
        {
          # the keyboard layout, bottom right
          text = "$LAYOUT";
          color = rgb p.subtext;
          font_size = 13;
          font_family = font;
          position = "-32, 32";
          halign = "right";
          valign = "bottom";
        }
      ];

      image =
      [
        {
          path = avatar;
          size = 96;
          rounding = -1;
          border_size = 2;
          border_color = rgb p.primary;
          position = "0, 70";
          halign = "center";
          valign = "center";
        }
      ];

      # attrset so it merges with Stylix
      input-field =
      {
        size = "300, 46";
        outline_thickness = 1;
        rounding = -1;
        inner_color = lib.mkForce (panel);
        outer_color = lib.mkForce (rgb p.surface);
        font_color = lib.mkForce (rgb p.foreground);
        check_color = lib.mkForce (rgb p.blue);
        fail_color = lib.mkForce (rgb p.red);
        dots_size = 0.22;
        dots_spacing = 0.4;
        dots_center = true;
        fade_on_empty = false;
        placeholder_text = "<i>Password</i>";
        fail_text = "<i>Wrong password</i>";
        font_family = font;
        position = "0, -60";
        halign = "center";
        valign = "center";
      };
    };
  };

  # inhibit_sleep: lock is up before suspend
  services.hypridle =
  {
    enable = true;
    settings =
    {
      general =
      {
        # pfp re-renders first, so a changed ~/.pfp shows on the next lock
        lock_cmd = "${pidof} hyprlock || { ${lib.getExe pfp}; ${hyprlock}; }";
        before_sleep_cmd = "${loginctl} lock-session";
        after_sleep_cmd = "${dpms "on"}";
        inhibit_sleep = 3;
      };
      listener =
      [
        {
          timeout = 300;
          on-timeout = "${loginctl} lock-session";
        }
        {
          timeout = 600;
          on-timeout = "${dpms "off"}";
          on-resume = "${dpms "on"}";
        }
      ];
    };
  };
}
