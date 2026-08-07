#!/usr/bin/env bash
# ship.sh — the deterministic half of shipping: scan, commit, push.
#
#   .agents/ship.sh "subject line" ["body line"]
#
# Opening the PR is the agent's job afterwards (gh CLI locally, GitHub MCP on
# the web) — see .claude/commands/ship.md. This script refuses to run on the
# default branch, blocks obvious secrets/PII, requires a signature, and retries
# a flaky push.
#
# Env:
#   SIGN="Claude Code | Opus 5 | high"   required — the AGENTS.md signature
#   SHIP_SKIP_SCAN=1                     bypass the secret scan (say why in the PR)
set -uo pipefail

die() { printf '\033[31mship: %s\033[0m\n' "$*" >&2; exit 1; }
say() { printf '\033[36mship:\033[0m %s\n' "$*"; }

cd "$(git rev-parse --show-toplevel 2>/dev/null)" || die "not a git repo"

subject="${1:-}"
[ -n "$subject" ] || die 'usage: .agents/ship.sh "subject" ["body"]'
body="${2:-}"
sign="${SIGN:-}"
[ -n "$sign" ] || die 'set SIGN="<program> | <model> | <effort>" (AGENTS.md §5)'

branch="$(git rev-parse --abbrev-ref HEAD)"
case "$branch" in
  main|master|HEAD) die "on '$branch' — cut a branch first: git switch -c agent/<area>-<slug>" ;;
esac

# ---------------------------------------------------------------- secret scan
scan() {
  local base added
  git fetch --quiet origin main 2>/dev/null || git fetch --quiet origin master 2>/dev/null || true
  base="$(git merge-base origin/main HEAD 2>/dev/null || git merge-base origin/master HEAD 2>/dev/null || true)"
  if [ -n "$base" ]; then added="$(git diff "$base" | grep '^+' | grep -v '^+++')"
  else added="$(git diff --cached | grep '^+' | grep -v '^+++')"; fi
  [ -n "$added" ] || return 0

  local hits=""
  check() { # <label> <extended-regex>
    local m; m="$(printf '%s\n' "$added" | grep -nEi "$2" | head -3)"
    [ -n "$m" ] && hits="${hits}
  [$1]
$(printf '%s\n' "$m" | sed 's/^/    /' | cut -c1-160)"
  }
  check "private key"   'BEGIN[ A-Z]*PRIVATE KEY'
  check "github token"  '(ghp|gho|ghu|ghs|ghr)_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}'
  check "anthropic key" 'sk-ant-[A-Za-z0-9_-]{20,}'
  check "openai key"    'sk-[A-Za-z0-9]{32,}'
  check "aws key"       'AKIA[0-9A-Z]{16}'
  check "slack token"   'xox[baprs]-[A-Za-z0-9-]{10,}'
  check "secret assign" '(api[_-]?key|secret|passwd|password|access[_-]?token)["'"'"' ]*[:=][ ]*["'"'"'][^"'"'"']{12,}'
  # any email that isn't an obvious placeholder or a noreply address
  local mails
  mails="$(printf '%s\n' "$added" \
    | grep -oEi '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}' \
    | grep -viE 'noreply|no-reply|example\.(com|org|net)|your[_.-]?(email|address)|user@host|@sentry|\.png|\.svg' \
    | sort -u | head -3)"
  [ -n "$mails" ] && hits="${hits}
  [email address]
$(printf '%s\n' "$mails" | sed 's/^/    /')"

  [ -n "$hits" ] || return 0
  printf '\033[31mship: possible secret or PII in your diff:\033[0m%s\n\n' "$hits" >&2
  printf 'Fix it, or re-run with SHIP_SKIP_SCAN=1 and say why in the PR body.\n' >&2
  return 1
}

git add -A
if [ "${SHIP_SKIP_SCAN:-}" != "1" ]; then
  scan || exit 1
else
  say "secret scan skipped (SHIP_SKIP_SCAN=1)"
fi

# -------------------------------------------------------------------- commit
if git diff --cached --quiet; then
  say "nothing new to commit"
else
  msg="$subject"
  [ -n "$body" ] && msg="$msg

$body"
  msg="$msg

Signed: $sign"
  git commit -q -m "$msg" || die "commit failed"
  say "committed: $subject"
fi

# ---------------------------------------------------------------------- push
delay=2
for attempt in 1 2 3 4 5; do
  if git push -u origin "$branch" 2>&1 | sed 's/^/  /'; then
    say "pushed $branch"
    echo
    say "next: open the PR (gh pr create --fill, or the GitHub MCP tool),"
    say "      then watch CI until it is green. Do not stop before that."
    exit 0
  fi
  [ "$attempt" = 5 ] && die "push failed after 5 attempts"
  say "push failed, retrying in ${delay}s"
  sleep "$delay"; delay=$((delay * 2))
done
