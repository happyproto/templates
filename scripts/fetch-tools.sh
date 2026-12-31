#!/usr/bin/env bash
# Download the HappyView binary and the plugins the templates need into
# .tools/, for CI and for running the checks locally.
set -euo pipefail

dest="${1:-.tools}"
happyview="${HAPPYVIEW_VERSION:-}"
plugins=(
  "happyview-typescript-v1.0.0:typescript"
  "happyview-db-v1.0.0:db"
  "happyview-record-v1.0.0:record"
)

case "$(uname -s)-$(uname -m)" in
  Linux-x86_64) target=x86_64-unknown-linux-gnu ;;
  Linux-aarch64) target=aarch64-unknown-linux-gnu ;;
  Darwin-arm64) target=aarch64-apple-darwin ;;
  Darwin-x86_64) target=x86_64-apple-darwin ;;
  *) echo "no HappyView build for $(uname -s) $(uname -m)" >&2; exit 2 ;;
esac

if [ -z "$happyview" ]; then
  happyview=$(gh release list -R gamesgamesgamesgamesgames/happyview --limit 20 --json tagName \
    --jq '[.[] | select(.tagName | startswith("v3."))][0].tagName')
fi

mkdir -p "$dest/bin" "$dest/plugins"
gh release download "$happyview" -R gamesgamesgamesgamesgames/happyview \
  -p "happyview-$target.tar.xz" -D "$dest" --clobber
tar -xJf "$dest/happyview-$target.tar.xz" -C "$dest"
find "$dest" -type f -name happyview -perm -u+x -not -path "$dest/bin/*" -exec mv {} "$dest/bin/happyview" \;

for entry in "${plugins[@]}"; do
  tag="${entry%%:*}"
  dir="$dest/plugins/${entry##*:}"
  mkdir -p "$dir"
  gh release download "$tag" -R happyproto/plugins -D "$dir" --clobber
done

echo "$happyview" > "$dest/happyview-version"
echo "happyview $happyview in $dest/bin, plugins in $dest/plugins"
