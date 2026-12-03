{
  config,
  lib,
  pkgs,
  domain,
  subst,
  ...
}:

# Prosody: small, maintained Lua XMPP server. OMEMO (end-to-end) needs only PEP, MAM and
# carbons, all built in. Extra plugins go in xmpp.plugins; see docs/xmpp.md.
let
  cfg = config.xmpp;
  # the wildcard from proxy.nix covers xmpp.<domain> and upload.<domain>
  certDir = "/var/lib/acme/${domain}";

  # theme.css filled from the palette; the shades the palette has no name for are mixed
  colour = import ../../../../lib/colour.nix { inherit lib; };
  pal = config.themes.palette;
  themeCss = pkgs.writeText "theme.css" (subst
  {
    inherit (pal) background mantle muted subtext foreground brightest red blue accent;
    crust = colour.mix 57 pal.background "#000000";
    shade = colour.mix 80 pal.background "#000000";
    sky = colour.mix 50 pal.cyan pal.blue;
    pink = colour.mix 50 pal.red pal.purple;
    sansFont = config.stylix.fonts.sansSerif.name;
  } (builtins.readFile ./theme.css));

  # browser client at chat.<domain>; the release from npm, with our page on top
  indexHtml = pkgs.writeText "index.html" (subst { inherit domain; } (builtins.readFile ./index.html));
  converse = pkgs.stdenvNoCC.mkDerivation
  {
    pname = "converse-js";
    version = "14.0.1";
    src = pkgs.fetchurl
    {
      url = "https://registry.npmjs.org/converse.js/-/converse.js-14.0.1.tgz";
      hash = "sha512-9z+cqAxTwvBTFEmomCTsnA+d0drP4sS/NyE6mRPh7+4nVdv6cJMayFdYs54lL6fSJX4jJ9mX2FbyDnNdsApd1A==";
    };
    installPhase = ''
      runHook preInstall
      mkdir -p $out
      cp -r dist/. $out/
      cp ${indexHtml} $out/index.html
      cp ${themeCss} $out/theme.css
      runHook postInstall
    '';
  };
in
{
  options.xmpp =
  {
    enable = lib.mkEnableOption "the Prosody XMPP server at xmpp.<domain>, uploads at upload.<domain>";

    plugins = lib.mkOption
    {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      example = [ "auth_external" ];
      description = "Community modules to install (prosody-modules, without the mod_ prefix).";
    };

    dnsOnly = lib.mkOption
    {
      type = lib.types.listOf lib.types.str;
      readOnly = true;
      default = lib.optional cfg.enable "xmpp";
      description = "Names ddns points here without Cloudflare's proxy: XMPP is not HTTP.";
    };
  };

  config = lib.mkIf cfg.enable
  {
    services.prosody =
    {
      enable = true;
      package = pkgs.prosody.override { withCommunityModules = cfg.plugins; };
      admins = [ "admin@${domain}" ];
      # accounts are made by hand: sudo -u prosody prosodyctl register <user> <domain>
      allowRegistration = false;
      ssl =
      {
        key = "${certDir}/key.pem";
        cert = "${certDir}/fullchain.pem";
      };
      # clients reach 5222/5269 directly; HTTP stays on loopback for the upload proxy
      httpInterfaces = [ "127.0.0.1" ];
      httpsInterfaces = [ "127.0.0.1" ];
      httpFileShare.domain = "upload.${domain}";
      virtualHosts.${domain} =
      {
        domain = domain;
        enabled = true;
      };
      muc = [ { domain = "conference.${domain}"; } ];
      # the browser client connects over a websocket at /xmpp-websocket
      modules.websocket = true;
      extraConfig = subst { inherit domain; } (builtins.readFile ./prosody.lua);
    };

    # prosody reads the acme key through the nginx group, as nginx does
    users.users.${config.services.prosody.user}.extraGroups = [ config.services.nginx.group ];

    networking.firewall.allowedTCPPorts = [ 5222 5269 ];

    # uploads: nginx terminates TLS (and Cloudflare, 100 MB), prosody serves them
    proxy.hosts.upload =
    {
      port = 5280;
      auth = false;
      maxBodySize = "100m";
    };

    # chat: the public name; a loopback nginx serves the page and passes the websocket on
    proxy.hosts.chat =
    {
      port = 8081;
      auth = false;
      websockets = true;
    };
    services.nginx.virtualHosts."xmpp-web" =
    {
      listen = [ { addr = "127.0.0.1"; port = 8081; } ];
      root = converse;
      locations."/xmpp-websocket" =
      {
        proxyPass = "http://127.0.0.1:5280";
        proxyWebsockets = true;
        # prosody routes by Host, which must be the XMPP domain, not chat.<domain>
        recommendedProxySettings = false;
        extraConfig = "proxy_set_header Host ${domain};";
      };
    };
  };
}
