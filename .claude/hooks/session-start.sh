#!/usr/bin/env bash
# SessionStart hook — ~15 lines of orientation so an agent doesn't spend turns
# rediscovering the branch, the open claims, and the queue. Deliberately cheap:
# no file contents, no repo walk.
set -uo pipefail
cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || exit 0
git rev-parse --git-dir >/dev/null 2>&1 || exit 0

out="AUTONOMY: read .agents/AUTONOMY.md before ending your first turn.
You commit, push, open the PR, and fix CI without being asked. The owner merges.

branch: $(git rev-parse --abbrev-ref HEAD 2>/dev/null)"

claims="$(ls -1 .agents/claims/*.md 2>/dev/null | grep -v 'README' | tail -8)"
[ -n "$claims" ] && out="$out
open claims:
$(printf '%s\n' "$claims" | sed 's|.agents/claims/|  - |')"

if [ -f BACKLOG.md ]; then
  next="$(grep -m3 '^- \[ \]' BACKLOG.md 2>/dev/null)"
  [ -n "$next" ] && out="$out
backlog (top 3):
$(printf '%s\n' "$next" | sed 's/^- \[ \]/  -/')"
fi

if command -v jq >/dev/null 2>&1; then
  jq -n --arg c "$out" \
    '{hookSpecificOutput:{hookEventName:"SessionStart", additionalContext:$c}}'
else
  printf '%s\n' "$out"
fi
