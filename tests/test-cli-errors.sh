#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)

expect_status() {
    local expected="$1"
    shift
    local actual=0
    set +e
    "$@" >/dev/null 2>&1
    actual=$?
    set -e
    [ "$actual" -eq "$expected" ] || {
        printf 'expected exit %s, got %s: %s\n' "$expected" "$actual" "$*" >&2
        exit 1
    }
}

expect_status 2 "$ROOT_DIR/bin/tmux-up" --layout missing
expect_status 2 "$ROOT_DIR/bin/tmux-up" --layout dev --session "bad name"
expect_status 0 "$ROOT_DIR/bin/tmux-up" --list
printf 'ok - cli error paths\n'
