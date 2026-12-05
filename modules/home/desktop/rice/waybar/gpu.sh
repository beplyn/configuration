# GPU busy % and VRAM of the card with the most VRAM, as waybar json
best=""
bestVram=-1
for d in /sys/class/drm/card*/device; do
  [ -r "$d/gpu_busy_percent" ] || continue
  vram=$(cat "$d/mem_info_vram_total" 2>/dev/null || echo 0)
  if [ "$vram" -gt "$bestVram" ]; then
    best=$d
    bestVram=$vram
  fi
done

if [ -z "$best" ]; then
  echo '{"text":""}'
  exit 0
fi

busy=$(cat "$best/gpu_busy_percent")
used=$(cat "$best/mem_info_vram_used")
awk -v b="$busy" -v u="$used" -v t="$bestVram" 'BEGIN {
  printf "{\"text\":\"%d%%\",\"tooltip\":\"VRAM %.1f / %.1f GiB\"}\n", b, u / 1073741824, t / 1073741824
}'
