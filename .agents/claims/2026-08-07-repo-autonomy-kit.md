# repo — autonomy kit: agents ship without being asked

- Branch: claude/autonomous-agent-workflow-yssyzt
- Started: 2026-08-07
- State: shipped (PR open)
- Shared files touched: AGENTS.md (§0 added, §1/§6/§7/§8 amended), .gitignore

Three layers so a session never parks waiting to be told to open a PR: the
contract (`.agents/AUTONOMY.md`), the `Stop` hook that enforces it, and two
GitHub workflows that repair PRs when no session is alive. Claims move from the
`STATUS.md` table to one-file-per-task, which concurrent agents cannot conflict
on. Portable to the owner's other repos via `.agents/install.sh`.

Signed: Claude Code | Opus 5 | high
