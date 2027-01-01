#!/usr/bin/env bash
# Publish each template whose template.toml version the registry doesn't have
# yet, with the HappyView and plugins fetch-tools.sh downloaded. A version the
# registry already holds is skipped, so a rerun picks up where a failed one
# stopped. CI runs this on a merge to main, beta, or alpha.
#
# Environment:
#   BRANCH          main, beta, or alpha: the latest, beta, or alpha track
#   PUBLISHER_DID   the account HPY_CREDENTIAL signs in as
#   HPY_CREDENTIAL  from `hpy registry login --export`
#   REGISTRY_URL    default https://api.happyproto.at
#   TOOLS           default .tools
#   HPY             default hpy
set -euo pipefail

: "${PUBLISHER_DID:?PUBLISHER_DID is required}"
: "${HPY_CREDENTIAL:?HPY_CREDENTIAL is required: export one with hpy registry login --export}"
registry="${REGISTRY_URL:-https://api.happyproto.at}"
tools="$(cd "${TOOLS:-.tools}" && pwd)"
hpy="${HPY:-hpy}"

case "${BRANCH:-}" in
  main) track=latest ;;
  beta) track=beta ;;
  alpha) track=alpha ;;
  *) echo "no registry track for branch '${BRANCH:-}' (expected main, beta, or alpha)" >&2; exit 2 ;;
esac

# A release tag, such as v3.0.0-beta.57; hpy takes the version.
happyview="$(cat "$tools/happyview-version")"
happyview="${happyview#v}"
plugins=()
for dir in "$tools"/plugins/*/; do
  plugins+=(--plugin "${dir%/}")
done

field() {
  python3 -c 'import sys, tomllib; print(tomllib.load(open(sys.argv[1], "rb"))["template"][sys.argv[2]])' "$1" "$2"
}

held() {
  local body code
  body="$(mktemp)"
  code=$(curl -sS -G "$registry/xrpc/at.happyproto.registry.getVersion" \
    --data-urlencode "did=$PUBLISHER_DID" --data-urlencode "name=$1" --data-urlencode "version=$2" \
    -o "$body" -w '%{http_code}')
  case "$code" in
    200) rm -f "$body"; return 0 ;;
    400)
      if grep -qE '"error":"(VersionNotFound|ProjectNotFound)"' "$body"; then
        rm -f "$body"
        return 1
      fi
      ;;
  esac
  echo "the registry answered $code asking for $1 $2: $(cat "$body")" >&2
  rm -f "$body"
  exit 1
}

for manifest in */template.toml; do
  dir="$(dirname "$manifest")"
  id="$(field "$manifest" id)"
  version="$(field "$manifest" version)"
  if held "$id" "$version"; then
    echo "== $id $version is already in the registry; skipping"
    continue
  fi
  echo "== publishing $id $version to $track"
  HPY_NO_UPDATE_CHECK=1 "$hpy" registry template publish -C "$dir" \
    --version "$version" --track "$track" --happyview-version "$happyview" "${plugins[@]}" \
    --wait --no-input --yes --json
done
