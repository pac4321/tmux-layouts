# shellcheck shell=bash

tmux_up_layout_names() {
    printf '%s\n' dev review ops
}

tmux_up_layout_exists() {
    case "${1:-}" in
        dev|review|ops) return 0 ;;
        *) return 1 ;;
    esac
}

tmux_up_layout_description() {
    case "${1:-}" in
        dev) printf '%s\n' 'Editor, shell, and application log tail' ;;
        review) printf '%s\n' 'Diff review with test runner' ;;
        ops) printf '%s\n' 'Service checks and shell' ;;
        *) return 1 ;;
    esac
}

tmux_up_layout_windows() {
    case "${1:-}" in
        dev) printf '%s\n' edit term logs ;;
        review) printf '%s\n' review tests ;;
        ops) printf '%s\n' status shell ;;
        *) return 1 ;;
    esac
}

tmux_up_window_panes() {
    local layout="${1:-}" window="${2:-}"
    case "$layout:$window" in
        dev:edit) printf '%s\n' 'nvim .' ;;
        dev:term) printf '%s\n' 'bash' ;;
        dev:logs) printf '%s\n' 'tail -f /tmp/app.log' ;;
        review:review) printf '%s\n' 'git diff --stat' ;;
        review:tests) printf '%s\n' 'tests/run-tests.sh' ;;
        ops:status) printf '%s\n' 'systemctl --no-pager --failed' 'df -h' ;;
        ops:shell) printf '%s\n' 'bash' ;;
        *) return 1 ;;
    esac
}

tmux_up_session_exists() {
    tmux has-session -t "${1:-}" 2>/dev/null
}

tmux_up_run() {
    local dry_run="$1"
    shift
    if [ "$dry_run" = "1" ]; then
        printf '+'
        printf ' %q' "$@"
        printf '\n'
    else
        "$@"
    fi
}

tmux_up_bootstrap() {
    local layout="$1"
    local session="$2"
    local dry_run="$3"
    local first_window=1
    local window pane_index pane_cmd

    while IFS= read -r window; do
        [ -n "$window" ] || continue
        if [ "$first_window" -eq 1 ]; then
            tmux_up_run "$dry_run" tmux new-session -d -s "$session" -n "$window"
            first_window=0
        else
            tmux_up_run "$dry_run" tmux new-window -t "$session:" -n "$window"
        fi
        pane_index=0
        while IFS= read -r pane_cmd; do
            [ -n "$pane_cmd" ] || continue
            if [ "$pane_index" -gt 0 ]; then
                tmux_up_run "$dry_run" tmux split-window -t "$session:$window" -h
            fi
            tmux_up_run "$dry_run" tmux send-keys -t "$session:$window.$pane_index" "$pane_cmd" C-m
            pane_index=$((pane_index + 1))
        done < <(tmux_up_window_panes "$layout" "$window")
    done < <(tmux_up_layout_windows "$layout")
    tmux_up_run "$dry_run" tmux select-window -t "$session:1"
}
