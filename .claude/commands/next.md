---
description: Pull the next unclaimed item off BACKLOG.md and ship it, on a fresh branch off main
argument-hint: [optional area to prefer]
---

Do not wait for the owner to hand you work. Pick the next thing and run it end
to end.

1. `git fetch origin main` and cut a **fresh** branch from `origin/main`:
   `git switch -c agent/<area>-<slug> origin/main`.
   Never stack this on top of a branch that has an open PR.

2. Choose the item: the top `- [ ]` line in `BACKLOG.md` that is **not** already
   claimed in `.agents/claims/` and not covered by an open PR. If `$ARGUMENTS`
   names an area, prefer items in that area. If nothing is unclaimed, say so in
   one line and stop — do not invent scope.

3. Claim it: create `.agents/claims/<YYYY-MM-DD>-<area>-<slug>.md`, and tick the
   backlog line to `- [~]` with your branch name.

4. Do the work. Read only the files in your area (`AGENTS.md` §1–2). Trust
   everything already on `main` — do not re-verify other agents' work.

5. Test only what you changed.

6. Run `/ship`.

Then repeat this command as long as there is room in the session and unclaimed
items in the backlog. Several small green PRs beat one large one.
