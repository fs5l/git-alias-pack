#!/usr/bin/env bash
set -euo pipefail

repo_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
include_path="$repo_dir/git/aliases.gitconfig"

if [[ ! -f "$include_path" ]]; then
    printf 'missing alias file: %s\n' "$include_path" >&2
    exit 1
fi

existing=$(git config --global --get-all include.path 2>/dev/null || true)
if printf '%s\n' "$existing" | grep -Fxq "$include_path"; then
    printf 'include already present: %s\n' "$include_path"
    exit 0
fi

git config --global --add include.path "$include_path"
printf 'added include: %s\n' "$include_path"
printf 'run: git aliases\n'
