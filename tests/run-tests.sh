#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)

# shellcheck source=../lib/layouts.sh
. "$ROOT_DIR/lib/layouts.sh"

fail() {
    printf 'not ok - %s\n' "$*" >&2
    exit 1
}

assert_eq() {
    local expected="$1"
    local actual="$2"
    local label="$3"
    [ "$expected" = "$actual" ] || fail "$label: expected [$expected], got [$actual]"
}

bash -n "$ROOT_DIR/bin/tmux-up" "$ROOT_DIR/lib/layouts.sh" "$ROOT_DIR/tests/run-tests.sh" || fail 'bash syntax'

python3 - "$ROOT_DIR/layouts/standard.json" <<'PY' || fail 'layout json'
import json
import sys

path = sys.argv[1]
with open(path, encoding='utf-8') as handle:
    data = json.load(handle)

layouts = data.get('layouts')
assert isinstance(layouts, dict) and layouts, 'layouts object is required'
for name in ('dev', 'review', 'ops'):
    assert name in layouts, f'missing layout: {name}'
    windows = layouts[name].get('windows')
    assert isinstance(windows, list) and windows, f'windows missing for {name}'
    for window in windows:
        assert window.get('name'), f'window name missing in {name}'
        assert isinstance(window.get('panes'), list) and window['panes'], f'panes missing in {name}'
PY

assert_eq 'dev review ops' "$(tmux_up_layout_names | tr '\n' ' ' | sed 's/ $//')" 'layout names'
if ! tmux_up_layout_exists review; then fail 'review layout should exist'; fi
if tmux_up_layout_exists missing; then fail 'missing layout should not exist'; fi
assert_eq 'edit term logs' "$(tmux_up_layout_windows dev | tr '\n' ' ' | sed 's/ $//')" 'dev windows'
assert_eq 'systemctl --no-pager --failed df -h' "$(tmux_up_window_panes ops status | tr '\n' ' ' | sed 's/ $//')" 'ops status panes'

output=$("$ROOT_DIR/bin/tmux-up" --list)
case "$output" in
    *"dev"*"review"*"ops"*) : ;;
    *) fail 'list output missing layouts' ;;
esac

dry=$("$ROOT_DIR/bin/tmux-up" --layout review --session test-session --dry-run)
case "$dry" in
    *"tmux new-session -d -s test-session -n review"*) : ;;
    *) fail 'dry run missing new-session' ;;
esac
case "$dry" in
    *"tmux send-keys -t test-session:review.0"*) : ;;
    *) fail 'dry run missing send-keys' ;;
esac

printf 'ok - layout tests\n'
