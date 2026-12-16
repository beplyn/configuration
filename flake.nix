{
  inputs =
  {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    # the random wallpaper for GRUB and LUKS; rebuild picks it and overrides this
    # input, the placeholder is a flat frame (bootwall/boot.png)
    bootwall =
    {
      url = "path:./bootwall";
      flake = false;
    };

    home-manager =
    {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixvim =
    {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    spacetheme =
    {
      url = "github:SpaceTheme/Steam";
      flake = false;
    };

    netspd =
    {
      url = "github:TarunVishwakarma1/netspd";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    stylix =
    {
      url = "github:danth/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    catppuccin-zen =
    {
      url = "github:catppuccin/zen-browser";
      flake = false;
    };

    catppuccin-vimium =
    {
      url = "github:catppuccin/vimium";
      flake = false;
    };

    # keeps its own nixpkgs, floorp-bin was removed from ours
    floorp.url = "github:FyukMdaa/Floorp-flake";

    cliamp =
    {
      url = "github:bjarneo/cliamp";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixcord =
    {
      url = "github:4evy/nixcord";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    glass-firefox =
    {
      url = "github:ChaosMx11/Glass-Firefox-Theme";
      flake = false;
    };

    zen-browser =
    {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    # the CachyOS kernels, packaged for nix
    nix-cachyos-kernel =
    {
      url = "github:xddxdd/nix-cachyos-kernel";
    };
  };

  outputs =
    inputs@{ nixpkgs, ... }:
    let
      inherit (nixpkgs) lib;
      hosts = lib.attrNames (lib.filterAttrs (n: t: t == "directory") (builtins.readDir ./hosts));
      themeTable = import ./lib/themes.nix;
      themes = lib.attrNames themeTable;
      # who and where (docs/vars.md)
      vars = builtins.fromTOML (builtins.readFile ./vars/vars.toml);
      mkHost = import ./lib/mkHost.nix
      {
        inherit inputs themes themeTable;
        inherit (vars) username email domain repo;
        lan = vars.lan or { address = ""; gateway = ""; subnet = ""; };
        wgKeys = vars.wireguard or { };
        accounts = vars.accounts or { leetcode = ""; typemonkey = ""; };
      };
    in
    {
      nixosConfigurations = lib.listToAttrs (
        map
          (h:
          {
            name = "${h.host}-${h.theme}";
            value = mkHost h.host h.theme;
          })
          (lib.cartesianProduct { host = hosts; theme = themes; })
      );
    };
}
