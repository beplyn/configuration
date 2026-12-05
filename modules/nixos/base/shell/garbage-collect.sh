# delete nix leftovers, old journal logs, own temp files and stale caches
sudo nix-collect-garbage --delete-older-than 14d
sudo journalctl --vacuum-time=14d

# own files in /tmp and /var/tmp older than a day (skips root's and system sockets)
find /tmp /var/tmp -mindepth 1 -maxdepth 1 -user "$USER" -mtime +1 -exec rm -rf {} + 2>/dev/null

# cache entries untouched for a month, regenerated on demand
find "$HOME/.cache" -mindepth 1 -maxdepth 1 -mtime +30 -exec rm -rf {} + 2>/dev/null
