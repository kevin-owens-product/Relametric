#!/bin/bash
# .claude/hooks/on-stop.sh

# Only do this in a cloud session
[ "$CLAUDE_CODE_REMOTE" = "true" ] || exit 0
cd "$CLAUDE_PROJECT_DIR" || exit 2

# One try counter and one log per repo, so two repos (or two sessions on one machine) don't share them
TRIES="${TMPDIR:-/tmp}/check-tries-$(basename "$CLAUDE_PROJECT_DIR")"
LOG="${TMPDIR:-/tmp}/check-log-$(basename "$CLAUDE_PROJECT_DIR")"

# Your checks pass, so Claude can stop
if bash scripts/check.sh > "$LOG" 2>&1 < /dev/null; then
  rm -f "$TRIES"; exit 0
fi

# Still failing after three tries, so let Claude stop
echo try >> "$TRIES"
if [ "$(wc -l < "$TRIES")" -gt 3 ]; then
  rm -f "$TRIES"
  echo '{"systemMessage": "scripts/check.sh is still failing after three tries"}'
  exit 0
fi

# Show Claude what failed, and send it back
echo "scripts/check.sh failed:" >&2
tail -n 80 "$LOG" | tail -c 8000 >&2
echo "If a check is wrong or you can't reach something, don't work around it. Say what's blocking you." >&2
echo "Checks failed"
exit 2
