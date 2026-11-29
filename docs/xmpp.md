# XMPP

Chat on beacon, with [Prosody](https://prosody.im) (`modules/nixos/services/xmpp`). Clients use
[Dino](https://dino.im) (`modules/home/desktop/dino.nix`). OMEMO, the end-to-end encryption
standard (XEP-0384), is on by default in Dino and needs nothing extra on the server.

| Name                    | Use                                         |
|-------------------------|---------------------------------------------|
| `<domain>`              | Accounts: `alice@<domain>`                  |
| `xmpp.<domain>`         | Where clients connect (DNS only)            |
| `upload.<domain>`       | File uploads, through nginx (proxied)       |
| `chat.<domain>`         | Browser client ([Converse.js](https://conversejs.org)) |
| `conference.<domain>`   | Group chats (MUC)                           |

## First-time setup

1. Rebuild beacon (`rebuild`). The `xmpp` name is added to the DDNS list, so the DDNS job starts
   keeping it current.
2. Cloudflare DNS. Add these, DNS only (grey cloud), since XMPP is not HTTP:
   - `A` record `xmpp` pointing at your public IP. DDNS updates it from then on.
   - `SRV` `_xmpp-client._tcp` to `xmpp.<domain>` port `5222`.
   - `SRV` `_xmpp-server._tcp` to `xmpp.<domain>` port `5269`, for federation.
3. Router. Forward TCP `5222` and `5269` to beacon's LAN address (`lan.address` in `vars.toml`).
4. Admin and accounts, on beacon. Registration is off, so accounts are made by hand:

   ```sh
   sudo -u prosody prosodyctl register alice <domain>
   ```

   The admin is `admin@<domain>`, set in `modules/nixos/services/xmpp/default.nix`.
5. Client. In Dino, add an account `alice@<domain>`. Leave the server field empty, since the
   SRV records find `xmpp.<domain>`. Open a chat and check the lock: OMEMO is on by default.

At home, AdGuard resolves `xmpp.<domain>` to beacon's LAN address, so the router forward is only
needed for clients outside.

## Browser

Open `https://chat.<domain>` and log in as `alice@<domain>`. It needs no DNS or router step
beyond the `chat` name that the `*.<domain>` wildcard already covers. The page is Converse.js 14,
packaged in `modules/nixos/services/xmpp/default.nix` from the npm release. It reaches Prosody
over a websocket at `/xmpp-websocket`, through a loopback nginx.

## Checks

- Uploads: send a file in Dino. The link should be `https://upload.<domain>/...`. If it fails,
  check `journalctl -u prosody` and the `upload` vhost in nginx.
- Archive: log in on a second client. Message history should sync (MAM).

## Plugins

Server plugins come from [prosody-modules](https://modules.prosody.im). List them in
`xmpp.plugins` (without the `mod_` prefix); the package is rebuilt with them. Built in already:
MAM, carbons, PEP (OMEMO's key store), MUC, HTTP upload, push, and stream resumption (smacks).

Ideas to add, names unverified, check them on modules.prosody.im first:

- **Login through Pocket ID** (`mod_http_oauth2`-style OAuth/OIDC), so one login covers the
  apps in [apps.md](apps.md).
- **Archive for group chats**, so MUC history is stored as well as one-to-one (`muc_mam`-style).

## Mobile

- Android: [Conversations](https://conversations.im), OMEMO built in.
- iOS: [Monal](https://monal.im), OMEMO built in.
