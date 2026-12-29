#!/usr/bin/env bash
# Check, test, and install every template, with the tools fetch-tools.sh
# downloaded.
set -euo pipefail

tools="${TOOLS:-.tools}"
hv="$tools/bin/happyview"
plugins=()
for dir in "$tools"/plugins/*/; do
  plugins+=(--plugin "$dir")
done

templates=()
for manifest in */template.toml; do
  templates+=("$(dirname "$manifest")")
done

for t in "${templates[@]}"; do
  echo "== $t"
  "$hv" template check "$t" "${plugins[@]}"
  "$hv" template test "$t" "${plugins[@]}"
done

echo "== every template into one project"
project="$(mktemp -d)"
trap 'rm -rf "$project"' EXIT
mkdir -p "$project/src"
: > "$project/happyview.toml"
for t in "${templates[@]}"; do
  "$hv" template add "$project" "$t"
done
"$hv" check "$project" "${plugins[@]}"
for t in "${templates[@]}"; do
  "$hv" template remove "$project" "$(basename "$t")" --keep-files
done
"$hv" check "$project" "${plugins[@]}"
