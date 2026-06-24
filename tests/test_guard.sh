#!/usr/bin/env bash
set -euo pipefail

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
guard="$script_dir/../bin/git-safe-push"
passed=0
failed=0

run_case() {
    local name=$1
    local expected=$2
    shift 2
    local output status
    set +e
    output=$("$guard" --check "$@" 2>&1)
    status=$?
    set -e
    if [[ "$status" -eq "$expected" ]]; then
        printf 'ok: %s\n' "$name"
        passed=$((passed + 1))
    else
        printf 'not ok: %s (status %s, expected %s)\n' "$name" "$status" "$expected"
        printf '%s\n' "$output"
        failed=$((failed + 1))
    fi
}

run_case "plain force on main is blocked" 1 --force origin main
run_case "plain force on release is blocked" 1 -f origin release
run_case "lease force on main is allowed" 0 --force-with-lease origin main
run_case "plain force on feature is allowed" 0 --force origin feature
run_case "refspec main is blocked" 1 --force origin HEAD:main
run_case "refspec feature is allowed" 0 --force origin HEAD:feature

set +e
output=$(GIT_SAFE_PUSH_ALLOW_FORCE=1 "$guard" --check --force origin main 2>&1)
status=$?
set -e
if [[ "$status" -eq 0 ]]; then
    printf 'ok: override allows main force\n'
    passed=$((passed + 1))
else
    printf 'not ok: override allows main force\n'
    printf '%s\n' "$output"
    failed=$((failed + 1))
fi

printf '%s passed, %s failed\n' "$passed" "$failed"
[[ "$failed" -eq 0 ]]
