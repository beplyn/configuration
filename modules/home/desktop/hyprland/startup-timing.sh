# startup-timing: log Hyprland's events with their times, for slow starts.
# Written to ~/.cache/hypr-startup.log, overwritten at each login.
log="${XDG_CACHE_HOME:-$HOME/.cache}/hypr-startup.log"
sock="${XDG_RUNTIME_DIR:?}/hypr/${HYPRLAND_INSTANCE_SIGNATURE:?}/.socket2.sock"

mkdir -p "$(dirname "$log")"
for _ in $(seq 300); do
  [ -S "$sock" ] && break
  sleep 0.1
done

# the event socket is up: from here, every event gets a time
{
  echo "socket up $(date +%T.%N)"
  timeout 120 socat -u UNIX-CONNECT:"$sock" - | while IFS= read -r line; do
    echo "$(date +%T.%N) $line"
  done
} > "$log" 2>&1
