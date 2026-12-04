{
  config,
  lib,
  pkgs,
  subst,
  inputs,
  ...
}:

let
  # GRUB draws one mode: the primary monitor's, 1080p on hosts without monitors
  primary = lib.findFirst (m: m.primary) (lib.head (config.monitors ++ [ null ])) config.monitors;
  screen = if primary != null then { inherit (primary) width height; } else { width = 1920; height = 1080; };
in
{
  boot.loader.systemd-boot.enable = false;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.timeout = 3;

  boot.loader.grub =
  {
    enable = true;
    device = "nodev";
    efiSupport = true;
    # falls back when the firmware has no such mode
    gfxmodeEfi = lib.mkIf (primary != null) "${toString screen.width}x${toString screen.height},auto";
    # older generations: nixos-rebuild --rollback
    configurationLimit = 10;
    # other installed OSes (Windows, other distros), found at rebuild time
    useOSProber = true;
    # anything with an EFI loader, found at boot time (USB sticks too)
    extraEntries = builtins.readFile ./grub-removable.cfg;
    # the detected ones on top, the NixOS generations below them
    extraEntriesBeforeNixOS = true;
    theme = import ./grub-theme.nix { inherit config lib pkgs subst screen inputs; };
  };

  # the NixOS installer patched in its own file, from the module's own source
  nixpkgs.overlays =
  [
    (final: prev:
    {
      # j, k and space in the menu, as well as the arrows: NixOS builds its GRUB from grub2
      grub2 = prev.grub2.overrideAttrs (old:
      {
        patches = (old.patches or [ ]) ++ [ ./grub-menu-keys.patch ];
      });

      # the installer, with two changes: the generations submenu is titled "previous generations",
      # and the reboot and shut down entries are added last, after the OS-prober entries
      replaceVars = path: args:
        prev.replaceVars
          (if baseNameOf (toString path) == "install-grub.pl" then
            let
              tail = prev.writeText "grub-power-tail.pl" ''
                # the reboot and shut down entries, last in the menu
                open(my $pw, "<", "${./grub-power.cfg}") or die "cannot read the power entries: $!\n";
                my $powerText = do { local $/; <$pw> };
                close $pw;
                open(my $tf, ">>", $tmpFile) or die "cannot append to $tmpFile: $!\n";
                print $tf $powerText;
                close $tf;

              '';
            in
            prev.runCommand "install-grub.pl" { nativeBuildInputs = [ prev.gawk ]; } ''
              grep -q '^# Atomically switch to the new config' ${path} || { echo "installer changed: no anchor for the power entries" >&2; exit 1; }
              sed -e 's/@distroName@ - All configurations/previous generations/' ${path} > installer.pl
              awk -v snip="${tail}" '/^# Atomically switch to the new config/ { while ((getline line < snip) > 0) print line } { print }' installer.pl > $out
            ''
          else path)
          args;
    })
  ];

  # the boot menu in a window, to look at the theme without rebooting
  environment.systemPackages =
  [
    (import ./grub-preview.nix
    {
      inherit pkgs subst screen;
      theme = config.boot.loader.grub.theme;
    })
  ];
}
