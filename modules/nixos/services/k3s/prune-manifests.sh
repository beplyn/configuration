#!/usr/bin/env bash
# prune-manifests.sh KEEP: NixOS links each manifest into k3s's folder but never removes
# one, so a dropped app stays deployed. Each store link not named in KEEP (one file name per
# line) loses its k3s AddOn, which takes the app's objects with it, then the link itself.
# Namespaces stay: delete those by hand. k3s's own files there aren't links, so they stay.
set -euo pipefail
keep="$1"
dir="${K3S_DIR:-/var/lib/rancher/k3s}/server/manifests"

if [ ! -s "$keep" ]
then
    echo "empty keep list: pruning nothing" >&2
    exit 1
fi

stale=()
for f in "$dir"/*.yaml
do
    [ -L "$f" ] || continue
    case "$(readlink "$f")" in
        /nix/store/*) ;;
        *) continue ;;
    esac
    name="$(basename "$f")"
    grep -qxF "$name" "$keep" || stale+=("$name")
done
[ "${#stale[@]}" -gt 0 ] || exit 0

# the AddOn goes first: with the link gone, a failed delete would never be retried
for _ in $(seq 60)
do
    k3s kubectl get --raw /readyz >/dev/null 2>&1 && break
    sleep 5
done
for name in "${stale[@]}"
do
    addon="${name%.yaml}"
    k3s kubectl delete addon -n kube-system "$addon" --ignore-not-found
    rm "$dir/$name"
    echo "pruned $addon (its namespace stays)"
done
