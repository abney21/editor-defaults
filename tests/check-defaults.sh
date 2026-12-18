#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
REPO_ROOT=$(dirname -- "$SCRIPT_DIR")
APPLY="$REPO_ROOT/bin/apply-editor-defaults.sh"

fail() {
  printf 'not ok: %s\n' "$1" >&2
  exit 1
}

pass() {
  printf 'ok: %s\n' "$1"
}

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

"$APPLY" --print > "$tmp/printed"
cmp -s "$REPO_ROOT/.editorconfig" "$tmp/printed" || fail "print matches source"
pass "print matches source"

"$APPLY" --target "$tmp" > "$tmp/install.out"
[ -f "$tmp/.editorconfig" ] || fail "installs config"
cmp -s "$REPO_ROOT/.editorconfig" "$tmp/.editorconfig" || fail "installed content"
pass "installs config"

"$APPLY" --target "$tmp" --check > "$tmp/check.out"
grep -q 'status: current' "$tmp/check.out" || fail "check current"
pass "check current"

printf '\n# drift\n' >> "$tmp/.editorconfig"
if "$APPLY" --target "$tmp" --check > "$tmp/drift.out"; then
  fail "check detects drift"
fi
grep -q 'status: drift' "$tmp/drift.out" || fail "drift message"
pass "check detects drift"

"$APPLY" --target "$tmp" --force > "$tmp/force.out"
cmp -s "$REPO_ROOT/.editorconfig" "$tmp/.editorconfig" || fail "force replaces"
[ -f "$tmp/.editorconfig.bak" ] || fail "force creates backup"
pass "force replaces"

printf 'all checks passed\n'
