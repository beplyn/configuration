# One host/theme system plus Home Manager; specialArgs are shared with HM.
{
  inputs,
  username,
  email,
  # watchtower serves it; the other hosts are its clients
  domain,
  # this repo's https URL
  repo,
  # watchtower's static LAN address, gateway and subnet; empty elsewhere
  lan,
  # wg0 public keys by host name, from the vars file; empty until filled in
  wgKeys,
  # public profile names (leetcode, typemonkey) for the dashboard streaks
  accounts,
  # every theme in the flake, for the rebuild shortcuts
  themes,
  # per-theme data, see home-manager/lib/themes.nix
  themeTable,
}:

hostname: themeName:

let
  inherit (inputs) nixpkgs home-manager;
  # optional hosts/<name>/meta.nix: headless, staticLan (docs/layout.md)
  metaFile = ../hosts + "/${hostname}/meta.nix";
  meta = if builtins.pathExists metaFile then import metaFile else { };
  headless = meta.headless or false;
  staticLan = meta.staticLan or false;
  # https://<host>/<owner>/<name>.git
  forgejoHost = builtins.head (builtins.match "https?://([^/]+)/.*" repo);
  specialArgs =
  {
    inherit
      inputs
      username
      email
      domain
      repo
      lan
      wgKeys
      accounts
      forgejoHost
      themes
      themeTable
      themeName
      headless
      staticLan
      ;
    subst = import ../home-manager/lib/subst.nix { inherit (nixpkgs) lib; };
  };
in
nixpkgs.lib.nixosSystem
{
  inherit specialArgs;
  modules =
  [
    { nixpkgs.hostPlatform = "x86_64-linux"; }
    ../modules/nixos
    ../hosts/${hostname}
    # netspd and cliamp from their flakes, shared with standalone home-manager
    { nixpkgs.overlays = [ (import ../home-manager/lib/overlay.nix inputs) ]; }
  ]
  # Steam (Millennium) only with a display
  ++ nixpkgs.lib.optional (!headless)
    { nixpkgs.overlays = [ (import ./millennium.nix) ]; }
  ++
  [
    inputs.stylix.nixosModules.stylix
    home-manager.nixosModules.home-manager
    {
      home-manager.extraSpecialArgs = specialArgs;
      home-manager.useGlobalPkgs = true;
      home-manager.useUserPackages = true;
      home-manager.backupFileExtension = "bk";
      home-manager.overwriteBackup = true;

      home-manager.sharedModules =
      [
        inputs.nixvim.homeModules.nixvim
      ];
      home-manager.users.${username}.imports = [ ../users/me ];
    }
  ];
}
