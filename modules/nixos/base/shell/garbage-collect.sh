# delete nix leftovers, old journal logs, own temp files and stale caches, then report what was freed
total=0

# bytes used on / (the nix store lives there)
used() { df --output=used -B1 / | tail -n 1; }

# print a step's freed bytes, add them to the total
row() {
  local n=$2
  if (( n < 0 )); then n=0; fi
  total=$((total + n))
  printf '%-10s %12s\n' "$1" "$(numfmt --to=iec-i --suffix=B "$n")"
}

# delete the paths, print the bytes they held
drop() {
  local bytes=0
  if (( $# == 0 )); then echo 0; return; fi
  bytes=$(du -sb -- "$@" 2>/dev/null | awk '{ s += $1 } END { print s + 0 }') || true
  rm -rf -- "$@"
  echo "${bytes:-0}"
}

free_before=$(df --output=avail -B1 / | tail -n 1)

printf '%-10s %12s\n' step freed

before=$(used)
sudo nix-collect-garbage --delete-older-than 14d > /dev/null
row nix $((before - $(used)))

jbefore=$(sudo du -sb /var/log/journal 2>/dev/null | cut -f1) || true
sudo journalctl --vacuum-time=14d > /dev/null
jafter=$(sudo du -sb /var/log/journal 2>/dev/null | cut -f1) || true
row journal $(( ${jbefore:-0} - ${jafter:-0} ))

# own files in /tmp and /var/tmp older than a day (skips root's and system sockets)
mapfile -d '' tmp < <(find /tmp /var/tmp -mindepth 1 -maxdepth 1 -user "$USER" -mtime +1 -print0 2>/dev/null)
row temp "$(drop "${tmp[@]}")"

# cache entries untouched for a month, regenerated on demand
mapfile -d '' cache < <(find "$HOME/.cache" -mindepth 1 -maxdepth 1 -mtime +30 -print0 2>/dev/null)
row cache "$(drop "${cache[@]}")"

printf '%-10s %12s\n' total "$(numfmt --to=iec-i --suffix=B "$total")"
free_after=$(df --output=avail -B1 / | tail -n 1)
printf 'free on /: %s -> %s\n' \
  "$(numfmt --to=iec-i --suffix=B "$free_before")" \
  "$(numfmt --to=iec-i --suffix=B "$free_after")"
