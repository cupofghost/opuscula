---
description: Commit, push, open the PR, and drive CI to green — the whole tail end of a session
argument-hint: [optional PR subject]
---

Ship the current work. Do every step; do not stop between them to ask.

## 1. Land the claim
Make sure `.agents/claims/<date>-<area>-<slug>.md` exists and its `State` line
is current. Create it now if you skipped it.

## 2. Commit + push

```sh
SIGN="<program> | <model> | <effort>" .agents/ship.sh "$ARGUMENTS"
```

Use the real signature (`AGENTS.md` §5) — e.g. `Claude Code | Opus 5 | high`.
If the secret scan fires, fix the finding; only bypass with `SHIP_SKIP_SCAN=1`
if it is a false positive, and say so in the PR body.

## 3. Open the PR

Use `gh pr create --fill` if the CLI is there; otherwise the GitHub MCP
`create_pull_request` tool. Ready for review, **never draft**. Body:

```md
## What
<one or two lines>

## Why
<one line>

## How verified
<the exact commands you ran and their result>

## Risk
<what could break, or "none — additive">

## Assumptions
<decisions you made instead of asking; delete if none>
```

Then record it so the Stop hook knows:

```sh
mkdir -p .git/ship-guard && touch ".git/ship-guard/pr-$(git rev-parse --abbrev-ref HEAD | tr / _)"
```

## 4. Drive CI to green

Watch the checks (`gh pr checks --watch`, or subscribe to PR activity on the
web). If red:
- read the failing job's log,
- fix it, `.agents/ship.sh "fix: <what>"` again,
- repeat until green.

If the same check is red on `main`, say that in a PR comment and stop chasing it.

If the PR goes stale or conflicts: `git fetch origin main && git merge origin/main`,
resolve it yourself, push. Never ask the owner to resolve a conflict.

## 5. Report and keep going

Report in ≤5 lines: what shipped, PR number, CI state, consolidation check
(`AGENTS.md` §7). Then — do not idle waiting for a merge — follow
`.agents/AUTONOMY.md` §6 and start the next `BACKLOG.md` item on a fresh branch
off `origin/main`.
