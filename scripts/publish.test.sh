#!/usr/bin/env bash
# publish.sh against a stand-in registry and hpy: which templates it
# publishes, to which track, and when it stops.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

mkdir -p "$work/bin" "$work/tools/plugins/db" "$work/tools/plugins/record"
# fetch-tools.sh writes the release tag, with its v.
echo "v3.0.0-beta.60" > "$work/tools/happyview-version"
for t in alpha beta; do
  mkdir -p "$work/repo/$t"
  printf '[template]\nid = "%s"\nversion = "1.2.0"\n' "$t" > "$work/repo/$t/template.toml"
done

# Holds alpha 1.2.0; answers $REGISTRY_ANSWER (VersionNotFound by default) for anything else.
cat > "$work/bin/curl" <<'STUB'
#!/usr/bin/env bash
out="" name=""
while [ $# -gt 0 ]; do
  case "$1" in
    -o) out="$2"; shift ;;
    name=*) name="${1#name=}" ;;
  esac
  shift
done
if [ "$name" = alpha ]; then
  echo '{}' > "$out"; printf 200
elif [ -n "${REGISTRY_ANSWER:-}" ]; then
  echo '{"error":"InternalServerError"}' > "$out"; printf 500
else
  echo '{"error":"VersionNotFound","message":"no version"}' > "$out"; printf 400
fi
STUB
cat > "$work/bin/hpy" <<'STUB'
#!/usr/bin/env bash
echo "$*" >> "$HPY_LOG"
STUB
chmod +x "$work/bin/curl" "$work/bin/hpy"

run() {
  (cd "$work/repo" && PATH="$work/bin:$PATH" HPY_LOG="$work/hpy.log" TOOLS="$work/tools" \
    PUBLISHER_DID=did:plc:test HPY_CREDENTIAL=x "$@" "$root/scripts/publish.sh")
}
fail() { echo "FAIL: $*" >&2; exit 1; }

: > "$work/hpy.log"
run env BRANCH=main > "$work/out" 2>&1 || fail "a main run exited $?: $(cat "$work/out")"
grep -q "alpha 1.2.0 is already in the registry" "$work/out" || fail "alpha wasn't skipped"
[ "$(wc -l < "$work/hpy.log")" -eq 1 ] || fail "expected one publish, got: $(cat "$work/hpy.log")"
expected="registry template publish -C beta --version 1.2.0 --track latest --happyview-version 3.0.0-beta.60 --plugin $work/tools/plugins/db --plugin $work/tools/plugins/record --wait --no-input --yes --json"
[ "$(cat "$work/hpy.log")" = "$expected" ] || fail "published with: $(cat "$work/hpy.log")"

: > "$work/hpy.log"
run env BRANCH=beta > /dev/null 2>&1 || fail "a beta run failed"
grep -q -- "--track beta " "$work/hpy.log" || fail "beta didn't publish to the beta track"

if run env BRANCH=feat/x > "$work/out" 2>&1; then fail "a feature branch published"; fi
grep -q "no registry track for branch 'feat/x'" "$work/out" || fail "the branch refusal said: $(cat "$work/out")"

: > "$work/hpy.log"
if run env BRANCH=main REGISTRY_ANSWER=500 > "$work/out" 2>&1; then fail "a registry error was ignored"; fi
grep -q "the registry answered 500" "$work/out" || fail "the registry error said: $(cat "$work/out")"
[ ! -s "$work/hpy.log" ] || fail "published after a registry error"

if (cd "$work/repo" && TOOLS="$work/tools" BRANCH=main PUBLISHER_DID=did:plc:test HPY_CREDENTIAL='' "$root/scripts/publish.sh") > "$work/out" 2>&1; then
  fail "ran without a credential"
fi
grep -q "HPY_CREDENTIAL is required" "$work/out" || fail "the missing credential said: $(cat "$work/out")"

echo "ok: publish.sh"
