#!/usr/bin/env bash
set -euo pipefail

# Keep one persistent anchor session and attach each terminal as its own
# grouped session, so clients can look at different windows independently
# while sharing the same panes and processes.
if ! tmux has-session -t main 2>/dev/null; then
  tmux new-session -d -s main
fi

exec tmux new-session -t main
