#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
REPO_ROOT=$(dirname -- "$SCRIPT_DIR")
APPLY="$REPO_ROOT/bin/apply-editor-defaults.sh"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

if "$APPLY" --target "$tmp/missing" --check > "$tmp/missing.out" 2>&1; then
  printf 'missing target should fail\n' >&2
  exit 1
fi
grep -q 'target is not a directory' "$tmp/missing.out"

if "$APPLY" --unknown > "$tmp/unknown.out" 2>&1; then
  printf 'unknown option should fail\n' >&2
  exit 1
fi
grep -q 'unknown option' "$tmp/unknown.out"

printf 'usage checks passed\n'
