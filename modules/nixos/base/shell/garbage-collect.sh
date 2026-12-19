# delete nix leftovers, old journal logs, temp files, coredumps and stale caches, then report what was freed
total=0

# bytes used on / (the nix store lives there)
used() { df --output=used -B1 / | tail -n 1; }

# print a step's freed bytes, add them to the total
row() {
  local n=$2
  if (( n < 0 )); then n=0; fi
  total=$((total + n))
  printf '%-11s %12s\n' "$1" "$(numfmt --to=iec-i --suffix=B "$n")"
}

# delete the paths (as root after --sudo), print the bytes they held
drop() {
  local bytes=0 run=()
  if [[ ${1:-} == --sudo ]]; then run=(sudo); shift; fi
  if (( $# == 0 )); then echo 0; return; fi
  bytes=$("${run[@]}" du -sb -- "$@" 2>/dev/null | awk '{ s += $1 } END { print s + 0 }') || true
  "${run[@]}" rm -rf -- "$@" 2>/dev/null || true
  echo "${bytes:-0}"
}

free_before=$(df --output=avail -B1 / | tail -n 1)

printf '%-11s %12s\n' step freed

before=$(used)
sudo nix-collect-garbage --delete-older-than 14d > /dev/null
row nix $((before - $(used)))

jbefore=$(sudo du -sb /var/log/journal 2>/dev/null | cut -f1) || true
sudo journalctl --vacuum-time=14d > /dev/null
jafter=$(sudo du -sb /var/log/journal 2>/dev/null | cut -f1) || true
row journal $(( ${jbefore:-0} - ${jafter:-0} ))

# everything in /tmp and /var/tmp, any owner or age, but what is in use: open by a
# process (fd or cwd), holding a socket (tmux, X11, kdeconnect) or a service's PrivateTmp
declare -A busy=()
while IFS= read -r p; do
  if [[ -n $p ]]; then busy[$p]=1; fi
done < <(sudo find /proc/[0-9]*/fd /proc/[0-9]*/cwd -maxdepth 1 \( -lname '/tmp/*' -o -lname '/var/tmp/*' \) \
  -printf '%l\n' 2>/dev/null | awk -F/ '$2 == "tmp" { print "/tmp/" $3 } $2 == "var" { print "/var/tmp/" $4 }')
tmp=()
while IFS= read -r -d '' e; do
  [[ -n ${busy[$e]:-} ]] && continue
  [[ -n $(sudo find "$e" -type s -print -quit 2>/dev/null) ]] && continue
  tmp+=("$e")
done < <(sudo find /tmp /var/tmp -mindepth 1 -maxdepth 1 ! -name 'systemd-private-*' \
  ! -name '.X*' ! -name '.*-unix' -print0 2>/dev/null)
row temp "$(drop --sudo "${tmp[@]}")"

mapfile -d '' cores < <(sudo find /var/lib/systemd/coredump -mindepth 1 -maxdepth 1 -print0 2>/dev/null)
row coredumps "$(drop --sudo "${cores[@]}")"

mapfile -d '' thumbs < <(find "$HOME/.cache/thumbnails" -mindepth 1 -maxdepth 1 -print0 2>/dev/null)
row thumbnails "$(drop "${thumbs[@]}")"

# cache entries untouched for a month, regenerated on demand
mapfile -d '' cache < <(find "$HOME/.cache" -mindepth 1 -maxdepth 1 -mtime +30 -print0 2>/dev/null)
row cache "$(drop "${cache[@]}")"

printf '%-11s %12s\n' total "$(numfmt --to=iec-i --suffix=B "$total")"
free_after=$(df --output=avail -B1 / | tail -n 1)
printf 'free on /: %s -> %s\n' \
  "$(numfmt --to=iec-i --suffix=B "$free_before")" \
  "$(numfmt --to=iec-i --suffix=B "$free_after")"
