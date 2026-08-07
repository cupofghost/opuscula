#!/usr/bin/env bash
# install.sh — drop the autonomy kit into any repo of the owner's.
#
#   cd <repo>
#   curl -fsSL https://raw.githubusercontent.com/cupofghost/opuscula/main/.agents/install.sh | bash
#
# Flags (pass with `| bash -s -- <flags>`):
#   --with-workflows   also install .github/workflows/pr-refresh.yml + agent-sweeper.yml
#   --ref <branch>     install from a branch other than main (for testing the kit)
#   --force            overwrite files the kit owns even if you edited them
#
# Idempotent. Never overwrites AGENTS.md, CLAUDE.md, STATUS.md, BACKLOG.md or an
# existing PR template — it appends a pointer or leaves them alone. Writes
# nothing outside .agents/, .claude/ and .github/.
set -euo pipefail

REF=main; WORKFLOWS=0; FORCE=0
while [ $# -gt 0 ]; do
  case "$1" in
    --with-workflows) WORKFLOWS=1 ;;
    --force) FORCE=1 ;;
    --ref) REF="$2"; shift ;;
    *) echo "unknown flag: $1" >&2; exit 1 ;;
  esac; shift
done

RAW="https://raw.githubusercontent.com/cupofghost/opuscula/$REF"
cd "$(git rev-parse --show-toplevel)" || { echo "not a git repo" >&2; exit 1; }
say() { printf '  %s\n' "$*"; }

fetch() { # <path> [dest]
  local src="$1" dest="${2:-$1}"
  if [ -e "$dest" ] && [ "$FORCE" != 1 ] && ! grep -q 'AUTONOMY KIT' "$dest" 2>/dev/null; then
    case "$dest" in
      .agents/*|.claude/hooks/*|.claude/commands/*) : ;;   # kit-owned, refresh anyway
      *) say "kept  $dest (already exists)"; return 0 ;;
    esac
  fi
  mkdir -p "$(dirname "$dest")"
  curl -fsSL "$RAW/$src" -o "$dest" && say "wrote $dest"
}

echo "autonomy kit <- $RAW"

# 1. kit-owned files ---------------------------------------------------------
fetch .agents/AUTONOMY.md
fetch .agents/ship.sh
fetch .agents/claims/README.md
fetch .claude/hooks/ship-guard.sh
fetch .claude/hooks/session-start.sh
fetch .claude/commands/ship.md
fetch .claude/commands/next.md
fetch .claude/commands/consolidate.md
chmod +x .agents/ship.sh .claude/hooks/*.sh

# 2. settings.json — merge, don't clobber ------------------------------------
curl -fsSL "$RAW/.claude/settings.kit.json" -o .claude/settings.kit.json
if [ -f .claude/settings.json ] && [ -s .claude/settings.json ]; then
  if command -v jq >/dev/null 2>&1; then
    jq -s '
      .[0] as $cur | .[1] as $kit |
      $cur
      | .permissions.allow = ((($cur.permissions.allow // []) + ($kit.permissions.allow // [])) | unique)
      | .permissions.deny  = ((($cur.permissions.deny  // []) + ($kit.permissions.deny  // [])) | unique)
      | .hooks = (($cur.hooks // {}) + ($kit.hooks // {}))
    ' .claude/settings.json .claude/settings.kit.json > .claude/settings.json.new \
      && mv .claude/settings.json.new .claude/settings.json \
      && say "merged .claude/settings.json (kit hooks win; your permissions kept)"
  else
    say "!! jq missing — merge .claude/settings.kit.json into .claude/settings.json by hand"
  fi
else
  cp .claude/settings.kit.json .claude/settings.json
  say "wrote .claude/settings.json"
fi

# 3. seed files, only if absent ----------------------------------------------
if [ ! -f BACKLOG.md ]; then
  cat > BACKLOG.md <<'EOF'
# Backlog

The queue agents pull from when they finish early instead of idling
(`.agents/AUTONOMY.md` §6). **Owner-curated** — an agent may tick, claim, or add
items, but may not delete one or invent scope beyond what a line says.

Format: `- [ ] <area> — <task> — <S|M|L>`

## Ready (any agent may claim)

- [ ] repo — nothing queued yet; add the first item.

## Needs the owner's decision (agents: do not start these)

## Parked
EOF
  say "wrote BACKLOG.md"
fi

if [ ! -f .github/pull_request_template.md ] && [ ! -f .github/PULL_REQUEST_TEMPLATE.md ]; then
  fetch .github/pull_request_template.md
fi

if [ "$WORKFLOWS" = 1 ]; then
  fetch .github/workflows/pr-refresh.yml
  fetch .github/workflows/agent-sweeper.yml
fi

# 4. point the repo's agent docs at the contract -----------------------------
POINTER='Every agent also follows `.agents/AUTONOMY.md` — commit, push, open the PR, and drive CI to green without being asked. The owner only merges.'
for f in AGENTS.md CLAUDE.md GEMINI.md; do
  [ -f "$f" ] || continue
  grep -q '.agents/AUTONOMY.md' "$f" && { say "kept  $f (already points at the contract)"; continue; }
  printf '\n%s\n' "$POINTER" >> "$f"
  say "appended the contract pointer to $f"
done
if [ ! -f AGENTS.md ] && [ ! -f CLAUDE.md ]; then
  printf '# Agents\n\n%s\n' "$POINTER" > AGENTS.md
  say "wrote AGENTS.md"
fi

# 5. keep the guard's bookkeeping out of the repo ----------------------------
if [ -f .gitignore ] && ! grep -q '^\.agents/no-ship$' .gitignore; then
  printf '\n.agents/no-ship\n' >> .gitignore
  say "ignored .agents/no-ship"
fi

cat <<'EOF'

done. next:
  1. review the diff, then commit it on a branch and merge it yourself
  2. start a session and check the Stop hook fires: touch a file, try to end
     the turn — the agent should be told to ship instead
  3. optional, once per repo:
       gh secret set AGENT_PAT        # so auto-updated PRs re-run CI
       /install-github-app            # so @claude works in PR comments
EOF
