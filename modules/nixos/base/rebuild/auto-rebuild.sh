# shellcheck shell=bash
# auto-rebuild URL BRANCH HOST THEME VARS: switch to BRANCH's newest commit, once.
# THEME is the running one; a verified "theme" tag on the repo overrides it.
# Remembers the last good and failed commit, so a broken one alerts only once.
# Builds the pushed commit, never the checkout: a failed build leaves the system running.
set -euo pipefail
url="$1"
branch="$2"
host="$3"
running="$4"
vars="$5"
: "${STATE_DIRECTORY:?set by systemd}"
done="$STATE_DIRECTORY/rev"
failed="$STATE_DIRECTORY/failed"
last_pull="$STATE_DIRECTORY/last-pull"
body="$STATE_DIRECTORY/.api.json"

rest="${url#*://}"
repo_path="${rest#*/}"
api="${url%%://*}://${rest%%/*}/api/v1/repos/${repo_path%.git}"

record_pull() {
  local tmp="$STATE_DIRECTORY/.last-pull.tmp"
  date +%s > "$tmp"
  mv -f "$tmp" "$last_pull"
}

# api_get PATH: the HTTP code; the body lands in $body
api_get() {
  timeout 60 curl -sS -o "$body" -w '%{http_code}' "$api/$1"
}

# a hung network fails the run (and alerts) instead of blocking the timer
rev="$(timeout 60 git ls-remote "$url" "refs/heads/$branch" | cut -f1)"
if [ -z "$rev" ]; then
  # nothing pushed there yet: not an error, or it would alert every few minutes
  echo "no $branch branch at $url, nothing to do"
  exit 0
fi

# the shared theme: the tag's message, if Forgejo verified its signature
theme="$running"
code="$(api_get tags/theme)"
case "$code" in
  200)
    tag_id="$(jq -r '.id' "$body")"
    tag_verified=false
    tag_theme=
    if [ "$(api_get "git/tags/$tag_id")" = 200 ]; then
      IFS=$'\x1f' read -r tag_verified tag_theme \
        < <(jq -r '"\(.verification.verified)\u001f\(.message | split("\n")[0])"' "$body") || true
    fi
    if [ "$tag_verified" = true ] && [[ "$tag_theme" =~ ^[a-z0-9-]+$ ]]; then
      theme="$tag_theme"
    else
      echo "theme tag ($tag_theme) is unverified or no theme name, keeping $running" >&2
    fi
    ;;
  # no shared theme yet
  404) ;;
  *) echo "Forgejo answered $code for the theme tag" >&2; exit 1 ;;
esac

if [ "$(cat "$done" 2>/dev/null)" = "$rev" ] && [ "$theme" = "$running" ]; then
  record_pull
  echo "$branch is at $rev in $theme, already switched to"
  exit 0
fi
if [ "$(cat "$failed" 2>/dev/null)" = "$rev $theme" ]; then
  record_pull
  echo "$branch is at $rev in $theme, which failed; waiting for the next push"
  exit 0
fi

# only a commit Forgejo verified: signed by any key on an account there
# unreachable fails the run without marking the commit, so the next run asks again
verification="$(timeout 60 curl -fsS "$api/git/commits/$rev?stat=false&files=false" \
  | jq -r '.commit.verification | "\(.verified)\u001f\(.reason)\u001f\(.signer.name // "")"')"
IFS=$'\x1f' read -r verified reason signer <<< "$verification"
if [ "$verified" != "true" ]; then
  echo "$rev is not verified by Forgejo ($reason), not switching" >&2
  printf '%s\n' "$rev $theme" > "$failed"
  record_pull
  exit 1
fi
echo "$rev signed by $signer ($reason)"

# without them it would build the placeholders (example.com and all)
if [ ! -f "$vars/vars.toml" ]; then
  echo "no $vars/vars.toml: run rebuild once to set the values" >&2
  exit 1
fi

echo "switching to $rev in $theme"
if nixos-rebuild switch --flake "git+$url?ref=$branch&rev=$rev&submodules=1#$host-$theme" --override-input vars "path:$vars"; then
  printf '%s\n' "$rev" > "$done"
  record_pull
  rm -f "$failed"
else
  printf '%s\n' "$rev $theme" > "$failed"
  record_pull
  exit 1
fi
