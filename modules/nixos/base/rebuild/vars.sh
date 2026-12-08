#!/usr/bin/env bash
# vars.sh TEMPLATE DIR STATIC SELF: ask for missing values, save root-only in DIR/vars.toml.
# STATIC=true (staticLan hosts) asks for lan.*; DHCP hosts skip them.
# SELF (this machine) gets its own wg0 key made, never asked for.
set -euo pipefail
template="$1"
dir="$2"
static="$3"
self="${4:-}"
file="$dir/vars.toml"
repo="$(cd "$(dirname "$template")/.." && pwd)"

current=""
if sudo test -f "$file"; then
  current="$(sudo cat "$file")"
fi
updated="$current"

# each leaf as its dotted name and the placeholder, shown as an example
while IFS=$'\t' read -r name example; do
  # the template's own marker, never a real value
  [ "$name" != placeholder ] || continue
  # DHCP hosts have no use for it
  [[ "$name" != lan.* || "$static" == true ]] || continue
  # set already
  if yq -p toml -e ".${name} != null" <<< "$current" > /dev/null 2>&1; then
    continue
  fi
  # this machine's own key is made below
  [[ "$name" != "wireguard.$self" ]] || continue
  # other peers' keys are optional: empty skips the peer until its key is known
  if [[ "$name" == wireguard.* ]]; then
    read -rp "$name (public key from that host, empty to skip): " value < /dev/tty
    [ -n "$value" ] || { echo "$name skipped; add it later with scripts/wireguard/peer.sh" >&2; continue; }
    updated="$(V="$value" yq -p toml -o toml ".${name} = strenv(V)" <<< "$updated")"
    continue
  fi
  # a default Enter accepts: the login name, and the checkout's https remote
  def=""
  case "$name" in
    username) def="${USER:-$(id -un)}" ;;
    repo)
      def="$(git -C "$repo" remote get-url origin 2>/dev/null || true)"
      [[ "$def" =~ ^https?:// ]] || def=""
      ;;
  esac
  while true; do
    if [ -n "$def" ]; then
      read -rp "$name [$def]: " value < /dev/tty
      value="${value:-$def}"
    else
      read -rp "$name (e.g. $example): " value < /dev/tty
    fi
    [ -n "$value" ] && break
    echo "$name is needed" >&2
  done
  updated="$(V="$value" yq -p toml -o toml ".${name} = strenv(V)" <<< "$updated")"
done < <(yq -p toml -o tsv '[.. | select(tag != "!!map") | [(path | join(".")), .]] | .[]' "$template")

# this machine's wg0 public key: made by scripts/wireguard/genkey.sh (reuses an existing key)
# only hosts listed under [wireguard] in the template have one
if [ -n "$self" ] && yq -p toml -e ".wireguard.${self}" "$template" > /dev/null 2>&1 \
  && [ -z "$(yq -p toml ".wireguard.${self} // \"\"" <<< "$updated")" ]; then
  pub="$(bash "$repo/scripts/wireguard/genkey.sh")" || { echo "could not make the wg0 key for $self" >&2; exit 1; }
  updated="$(V="$pub" yq -p toml -o toml ".wireguard.${self} = strenv(V)" <<< "$updated")"
  echo "wg0 key for $self made" >&2
fi

[ "$updated" != "$current" ] || exit 0
sudo install -d -m 0700 -o root -g root "$dir"
printf '%s\n' "$updated" | sudo install -m 0600 -o root -g root /dev/stdin "$file"
echo "saved to $file" >&2
