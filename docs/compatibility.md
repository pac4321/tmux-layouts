# Compatibility

`tmux-up` is a bash script. The bootstrap library uses process substitution and local variables, so run it with bash 4.2 or newer.

## Runtime

- `bash` 4.2+
- `tmux` 3.0+ for session creation and inspection
- `python3` 3.8+ only for `tests/run-tests.sh` JSON validation

## Dry runs

`--dry-run` does not call `tmux` and can be used on machines without tmux installed. This is the recommended way to inspect layout changes in CI.

## Session names

Session names may contain letters, digits, dot, underscore, and hyphen. Spaces and shell metacharacters are rejected before any tmux command runs.

## Layout sync

`lib/layouts.sh` is the runtime source of truth. `layouts/standard.json` is the reviewable catalog. The test suite checks that both files expose `dev`, `review`, and `ops`.
