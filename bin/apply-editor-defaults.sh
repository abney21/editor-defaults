#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: apply-editor-defaults.sh [--target DIR] [--check] [--force] [--print]
  --target DIR  destination directory (default: .)
  --check       compare without writing
  --force       replace an existing .editorconfig
  --print       print the bundled config
EOF
}

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
REPO_ROOT=$(dirname -- "$SCRIPT_DIR")
SOURCE="$REPO_ROOT/.editorconfig"

target="."
check=0
force=0
print_only=0

while [ "$#" -gt 0 ]; do
  case "$1" in
    --target)
      if [ "$#" -lt 2 ]; then
        usage >&2
        exit 2
      fi
      target=$2
      shift 2
      ;;
    --check)
      check=1
      shift
      ;;
    --force)
      force=1
      shift
      ;;
    --print)
      print_only=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      printf 'unknown option: %s\n' "$1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

if [ ! -f "$SOURCE" ]; then
  printf 'missing source: %s\n' "$SOURCE" >&2
  exit 2
fi

if [ "$print_only" -eq 1 ]; then
  cat "$SOURCE"
  exit 0
fi

if [ ! -d "$target" ]; then
  printf 'target is not a directory: %s\n' "$target" >&2
  exit 2
fi

dest="$target/.editorconfig"

if [ "$check" -eq 1 ]; then
  if [ ! -f "$dest" ]; then
    printf 'target: %s\nstatus: missing\n' "$target"
    exit 1
  fi
  if cmp -s "$SOURCE" "$dest"; then
    printf 'target: %s\nstatus: current\n' "$target"
    exit 0
  fi
  printf 'target: %s\nstatus: drift\n' "$target"
  exit 1
fi

if [ -f "$dest" ] && cmp -s "$SOURCE" "$dest"; then
  printf 'target: %s\nconfig: %s\naction: unchanged\nbackup: none\n' "$target" "$SOURCE"
  exit 0
fi

if [ -f "$dest" ] && [ "$force" -ne 1 ]; then
  printf 'target: %s\nconfig: %s\naction: blocked\nbackup: none\n' "$target" "$SOURCE"
  printf 'use --force to replace existing .editorconfig\n' >&2
  exit 1
fi

backup="none"
if [ -f "$dest" ]; then
  backup="$dest.bak"
  cp "$dest" "$backup"
fi

cp "$SOURCE" "$dest"
printf 'target: %s\nconfig: %s\naction: installed\nbackup: %s\n' "$target" "$SOURCE" "$backup"
