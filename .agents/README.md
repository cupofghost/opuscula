# The autonomy kit

A portable answer to one problem: **sessions stop early and wait to be asked.**
The owner vibecodes across many repos, many agents run at once, and the owner's
only job is clicking Merge. Every hour a session spends parked on "want me to
open a PR?" is usage burned for nothing.

Three layers, each one covering the previous layer's failure:

| layer | what it is | catches |
|---|---|---|
| **contract** | `.agents/AUTONOMY.md` — read by every agent | the agent that *would* stop to ask |
| **enforcement** | the `Stop` hook in `.claude/settings.json` | the agent that stops anyway |
| **repair** | `.github/workflows/` | the PR that goes red or stale with no session alive |

## The pieces

```
.agents/AUTONOMY.md        the contract: act, don't ask; done = green PR
.agents/ship.sh            scan for secrets -> commit -> push, with retries
.agents/claims/            one file per agent-task (tables conflict, files don't)
.agents/install.sh         put all of this in another repo
.claude/settings.kit.json  portable permissions + hooks (repo-agnostic)
.claude/hooks/ship-guard.sh    Stop hook: refuses to end with unshipped work
.claude/hooks/session-start.sh orientation: branch, open claims, top of backlog
.claude/commands/ship.md       /ship  — commit, push, PR, drive CI to green
.claude/commands/next.md       /next  — take the next backlog item, fresh branch
.claude/commands/consolidate.md /consolidate — fold claims into STATUS.md
BACKLOG.md                 the queue an idle agent pulls from
.github/workflows/pr-refresh.yml    hourly: update behind PRs, label clean/conflicted
.github/workflows/agent-sweeper.yml every 6h: fix red or conflicted agent PRs
```

## How a session runs under it

1. `SessionStart` prints the branch, open claims, and the top of the backlog.
2. The agent claims a file in `.agents/claims/`, works on `agent/<area>-<slug>`.
3. `/ship`: secret scan, commit with signature, push, **open the PR**, watch CI,
   fix red, resolve conflicts.
4. Still has room? `/next` — fresh branch off `origin/main`, next backlog item.
   It does not sit and wait for a merge.
5. Tries to stop with a dirty tree, unpushed commits, or no PR? The `Stop` hook
   blocks and tells it exactly what to run. It fails open after three nudges, so
   a session can never get stuck in a loop.

The owner merges. Nothing in here merges, force-pushes, or touches `main`.

## Escape hatches

- `touch .agents/no-ship` — the Stop hook goes quiet in this repo (gitignored).
- `SHIP_GUARD=off` — same, for one session.
- `SHIP_SKIP_SCAN=1 .agents/ship.sh ...` — bypass the secret scan on a false
  positive (say so in the PR body).

## Installing it in another repo

```sh
cd <that repo>
curl -fsSL https://raw.githubusercontent.com/cupofghost/opuscula/main/.agents/install.sh | bash
# or, with the GitHub Actions layer:
curl -fsSL https://raw.githubusercontent.com/cupofghost/opuscula/main/.agents/install.sh | bash -s -- --with-workflows
```

Idempotent, and conservative about files it doesn't own: it merges into an
existing `.claude/settings.json` rather than replacing it, appends a one-line
pointer to an existing `AGENTS.md`/`CLAUDE.md` instead of rewriting it, and
leaves an existing `BACKLOG.md` or PR template alone. Re-run it any time to pull
kit updates.

Per-repo extras, both optional and both one-time:

- `gh secret set AGENT_PAT` (fine-grained token, contents + pull-requests write)
  so branch updates made by `pr-refresh` re-trigger CI.
- `/install-github-app` in Claude Code so `@claude` works in PR comments, and so
  `agent-sweeper` has a credential. API-key runs are billed per token,
  separately from a Claude subscription — the sweeper no-ops without one.
