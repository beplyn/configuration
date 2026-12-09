# shellcheck shell=bash
# auto-rebuild URL BRANCH CONFIG VARS: switch to BRANCH's newest commit, once.
# Remembers the last good and failed commit, so a broken one alerts only once.
# Builds the pushed commit, never the checkout: a failed build leaves the system running.
set -euo pipefail
url="$1"
branch="$2"
config="$3"
vars="$4"
: "${STATE_DIRECTORY:?set by systemd}"
done="$STATE_DIRECTORY/rev"
failed="$STATE_DIRECTORY/failed"
last_pull="$STATE_DIRECTORY/last-pull"

record_pull() {
  local tmp="$STATE_DIRECTORY/.last-pull.tmp"
  date +%s > "$tmp"
  mv -f "$tmp" "$last_pull"
}

# a hung network fails the run (and alerts) instead of blocking the timer
rev="$(timeout 60 git ls-remote "$url" "refs/heads/$branch" | cut -f1)"
if [ -z "$rev" ]; then
  # nothing pushed there yet: not an error, or it would alert every few minutes
  echo "no $branch branch at $url, nothing to do"
  exit 0
fi

if [ "$(cat "$done" 2>/dev/null)" = "$rev" ]; then
  record_pull
  echo "$branch is at $rev, already switched to"
  exit 0
fi
if [ "$(cat "$failed" 2>/dev/null)" = "$rev" ]; then
  record_pull
  echo "$branch is at $rev, which failed; waiting for the next push"
  exit 0
fi

# only a commit Forgejo verified: signed by any key on an account there
rest="${url#*://}"
repo_path="${rest#*/}"
api="${url%%://*}://${rest%%/*}/api/v1/repos/${repo_path%.git}/git/commits/$rev?stat=false&files=false"
# unreachable fails the run without marking the commit, so the next run asks again
verification="$(timeout 60 curl -fsS "$api" | jq -r '.commit.verification | "\(.verified)\u001f\(.reason)\u001f\(.signer.name // "")"')"
IFS=$'\x1f' read -r verified reason signer <<< "$verification"
if [ "$verified" != "true" ]; then
  echo "$rev is not verified by Forgejo ($reason), not switching" >&2
  printf '%s\n' "$rev" > "$failed"
  record_pull
  exit 1
fi
echo "$rev signed by $signer ($reason)"

# without them it would build the placeholders (example.com and all)
if [ ! -f "$vars/vars.toml" ]; then
  echo "no $vars/vars.toml: run rebuild once to set the values" >&2
  exit 1
fi

echo "$branch moved to $rev, switching"
if nixos-rebuild switch --flake "git+$url?ref=$branch&rev=$rev#$config" --override-input vars "path:$vars"; then
  printf '%s\n' "$rev" > "$done"
  record_pull
  rm -f "$failed"
else
  printf '%s\n' "$rev" > "$failed"
  record_pull
  exit 1
fi
