---
description: Fold finished claims into STATUS.md, resolve overlaps, restock the backlog
---

A consolidation session. Follow `AGENTS.md` §8, plus the claim-file mechanics:

1. Read `STATUS.md`, list `.agents/claims/`, and skim `git log --oneline -30`.
   Do not read the whole repo.

2. For every claim whose PR is **merged**: add its one-line summary + signature
   to the `## Archive` section of `STATUS.md` and delete the claim file.
   For claims still open: leave the file, and check the PR is not stale — if it
   is behind `main` or conflicted, that is a finding for step 5.

3. Resolve overlaps: two entries describing the same work, a shared file touched
   by two agents, anything in **Known issues** older than two weeks. Fix what is
   mechanical; list what needs a decision.

4. Verify the shared files are coherent (in this repo: `node dev/check.mjs`).

5. Restock `BACKLOG.md` with what you found: stale PRs to rebase, known issues
   worth fixing, follow-ups agents deferred. Small, self-contained items only —
   each one should be a single session's work in a single area.

6. Add `Last consolidation: <date> — Signed: ...` to `STATUS.md`.

7. Scan for committed PII or secrets (`AGENTS.md` §3) and report findings —
   never fix them silently.

8. `/ship` the result. Ask the owner before deleting anything or changing the
   behaviour of working code.
