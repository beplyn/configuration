-- global settings; the domain placeholder is filled in by lib/subst.nix
http_external_url = "https://upload.@domain@/"
-- how long the server keeps messages for MAM sync
archive_expires_after = "1y"
-- TLS ends at nginx, so the websocket is secure from prosody's side too
consider_websocket_secure = true
