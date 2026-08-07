#!/usr/bin/env bash
# Stop hook — refuses to end a session that has unshipped work.
#
# This is the mechanical half of .agents/AUTONOMY.md: the contract tells the
# agent to commit / push / open the PR without being asked; this makes ending
# the turn without doing it impossible.
#
# Fails open on purpose: anything unexpected exits 0. It only ever reads git
# state — it never writes to the repo.
set -uo pipefail

input="$(cat 2>/dev/null || true)"
jq_get() { command -v jq >/dev/null 2>&1 && printf '%s' "$input" | jq -r "$1 // empty" 2>/dev/null; }

root="${CLAUDE_PROJECT_DIR:-$(jq_get .cwd)}"
[ -n "$root" ] && cd "$root" 2>/dev/null || exit 0
git rev-parse --git-dir >/dev/null 2>&1 || exit 0

# escape hatches -------------------------------------------------------------
[ "${SHIP_GUARD:-on}" = "off" ] && exit 0
[ -e .agents/no-ship ] && exit 0

branch="$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo HEAD)"
case "$branch" in main|master|HEAD) exit 0 ;; esac

# fail open after 3 nudges in one session, so a session can never get stuck
sid="$(jq_get .session_id)"; sid="${sid:-nosession}"
countfile="${TMPDIR:-/tmp}/ship-guard-${sid//[^A-Za-z0-9]/_}"
count="$(cat "$countfile" 2>/dev/null || echo 0)"
[ "$count" -ge 3 ] 2>/dev/null && exit 0

block() {
  echo $((count + 1)) > "$countfile" 2>/dev/null
  if command -v jq >/dev/null 2>&1; then
    jq -n --arg r "$1" '{decision:"block", reason:$r}'
  else
    printf '%s\n' "$1" >&2; exit 2
  fi
  exit 0
}

tail_="Do it now — see .agents/AUTONOMY.md §1. (Genuinely need to stop with work
in progress? \`touch .agents/no-ship\` and say why.)"

# 1. uncommitted work --------------------------------------------------------
if [ -n "$(git status --porcelain 2>/dev/null)" ]; then
  block "Unshipped work: the tree is dirty on \`$branch\`.

Commit and push it:  SIGN=\"<program> | <model> | <effort>\" .agents/ship.sh \"<subject>\"

$tail_"
fi

# 2. never pushed / commits ahead of origin ----------------------------------
if ! git rev-parse --abbrev-ref '@{u}' >/dev/null 2>&1; then
  block "Unshipped work: \`$branch\` has never been pushed.

Push it:  SIGN=\"<program> | <model> | <effort>\" .agents/ship.sh \"<subject>\"
Then open the PR and watch CI until it is green.

$tail_"
fi

ahead="$(git rev-list --count '@{u}..HEAD' 2>/dev/null || echo 0)"
if [ "$ahead" -gt 0 ] 2>/dev/null; then
  block "Unshipped work: $ahead commit(s) on \`$branch\` are not on origin.

Push them:  git push -u origin $branch

$tail_"
fi

# 3. pushed, but no PR confirmed yet (asked once per branch) -----------------
marker=".git/ship-guard/pr-${branch//\//_}"
if [ ! -e "$marker" ]; then
  block "\`$branch\` is pushed but no PR has been confirmed for it this session.

Open it (\`gh pr create --fill\` or the GitHub MCP create_pull_request tool),
check that CI is green, then record it:  mkdir -p .git/ship-guard && touch $marker

If the PR already exists and CI is green, just create that marker and stop.

$tail_"
fi

exit 0
