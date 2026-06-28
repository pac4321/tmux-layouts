# tmux-layouts

Versioned tmux layouts with a small session bootstrap CLI. Layout definitions live in `lib/layouts.sh`; the catalog in `layouts/standard.json` is validated in tests.

## Quick start

```sh
git clone https://github.com/pac4321/tmux-layouts.git
cd tmux-layouts
chmod +x bin/tmux-up tests/run-tests.sh
bin/tmux-up --layout dev --session work
```

The command creates a detached session named `work` using the `dev` layout. If the session already exists it exits 0 without changing it.

## Flags

| Flag | Default | Description |
| --- | --- | --- |
| `--layout NAME` | `dev` | Layout to apply: `dev`, `review`, or `ops`. |
| `--session NAME` | `tmux-up` | Target session name. |
| `--dry-run` | off | Print tmux commands without running them. |
| `--list` | off | List known layouts and exit. |
| `-h`, `--help` | off | Show usage text. |

Environment variables are read before flags:

| Variable | Description |
| --- | --- |
| `TMUX_UP_LAYOUT` | Default layout when `--layout` is absent. |
| `TMUX_UP_SESSION` | Default session when `--session` is absent. |

## Sample run

```sh
$ bin/tmux-up --layout review --session pr-142 --dry-run
tmux new-session -d -s pr-142 -n review
tmux send-keys -t pr-142:review.0 'git diff --stat' C-m
tmux new-window -t pr-142: -n tests
tmux send-keys -t pr-142:tests.0 'tests/run-tests.sh' C-m
```

## Exit codes

| Code | Meaning |
| --- | --- |
| `0` | Session created, listed, or already present. |
| `2` | Invalid flag, unknown layout, or missing argument. |
| `3` | `tmux` is not available on `PATH`. |

## Tests

```sh
tests/run-tests.sh
```

The test script checks shell syntax, validates `layouts/standard.json` with Python's standard library, and exercises layout lookup and dry-run output.

## Layout catalog

`layouts/standard.json` describes the same names as `lib/layouts.sh`. Keep both in sync when adding a layout; `tests/run-tests.sh` fails when a name is missing from either side.
