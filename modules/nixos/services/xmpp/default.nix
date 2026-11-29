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
  };
}
