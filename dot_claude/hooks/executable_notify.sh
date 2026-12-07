#!/bin/bash
# Shows a macOS notification for a Claude Code session.
#
# Usage: notify.sh done|input
#   done   Stop hook: the session finished its turn ("Glass").
#   input  Notification hook: the session waits on a permission prompt or a
#          question ("Ping").
#
# The title is the worktree or repo directory name so parallel sessions can be
# told apart. idle_prompt and auth_success notifications are dropped because
# the Stop hook already reported the finished turn.

set -euo pipefail

KIND="${1:-}"
case "$KIND" in
  done) SOUND=Glass ;;
  input) SOUND=Ping ;;
  *)
    echo "usage: $0 done|input" >&2
    exit 2
    ;;
esac

INPUT=$(cat)

CWD=$(jq -r '.cwd // empty' <<<"$INPUT")
TYPE=$(jq -r '.notification_type // empty' <<<"$INPUT")
MESSAGE=$(jq -r '.message // empty' <<<"$INPUT")

case "$TYPE" in
  idle_prompt|auth_success) exit 0 ;;
esac

TITLE=$(basename "${CWD:-$PWD}")
if [ "$KIND" = "done" ]; then
  BODY="Done"
else
  BODY="${MESSAGE:-Needs input}"
fi

# osascript reads the strings from argv so quotes in them need no escaping.
osascript - "$TITLE" "$BODY" "$SOUND" <<'APPLESCRIPT'
on run argv
  display notification (item 2 of argv) with title "Claude: " & (item 1 of argv) sound name (item 3 of argv)
end run
APPLESCRIPT
