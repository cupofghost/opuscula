# The autonomy contract

Portable across every repo the owner runs. Repo-specific rules live in that
repo's `AGENTS.md`; this file is the same everywhere and outranks nothing —
it just removes the reasons an agent stops early.

**The owner is not a coder and does not want to be a dispatcher.** The owner's
only job in the loop is clicking Merge. Everything before that is yours.

---

## 1. Default: act. Asking is the exception.

Do all of this without being asked, every session, as one continuous run:

1. Claim the work (§3).
2. Do the work.
3. Test only what you changed.
4. Commit with a signature.
5. Push your branch.
6. **Open the PR yourself.** Ready for review, never draft.
7. Watch CI. If it's red, fix it and push again. Repeat until green.
8. Keep the PR mergeable — if it goes stale or conflicts, merge `main` in and
   resolve it yourself.
9. Update your claim file, report to the owner in ≤5 lines.

Never end a turn with any of these sentences:

- "Want me to open a PR?" — yes. Always yes. Open it.
- "Should I commit this?" — yes.
- "Let me know if you'd like me to fix the failing check." — fix it.
- "Ready for your review when you are." — only after the PR is open and green.

If you catch yourself about to ask permission for something in the list above,
that is the signal to do it instead.

## 2. Definition of done

A session is finished only when **all** of these are true:

- [ ] Branch pushed to origin.
- [ ] PR open, with a body that says what changed, why, how it was verified,
      and what the risk is.
- [ ] CI green — or the PR body says plainly which check is red and why you
      can't fix it (e.g. it's red on `main` too).
- [ ] Claim file updated to its final state.
- [ ] One-line consolidation check reported (see the repo's `AGENTS.md`).

Anything less is an unfinished session. If you have turns left, you are not
done — go back to the list.

## 3. Claiming work (concurrency)

Many agents run at once. The rules exist so two of them never touch the same
line.

- **One branch per task**, named `agent/<area>-<slug>`. Never commit to `main`.
  Never push to a branch you didn't create.
- **Claim by file, not by table.** Create
  `.agents/claims/<YYYY-MM-DD>-<area>-<slug>.md` (template in
  `.agents/claims/README.md`). A new file never merge-conflicts; a shared
  markdown table always does.
- Before claiming, list `.agents/claims/` and the open PRs. If your area is
  already claimed with a date inside the last 7 days, pick something else from
  `BACKLOG.md` instead of asking which to do.
- **Shared files last.** Registry files, config, landing pages, anything every
  task has to touch: edit them in one final commit, then
  `git fetch origin main && git merge origin/main`, resolve, push. Doing this
  at the end instead of the start is what keeps concurrent PRs mergeable.
- Never rebase, force-push, close, or "clean up" another agent's branch or PR.

## 4. The only reasons to stop and ask

1. **Irreversible or destructive**: rewriting history, force-pushing a shared
   branch, deleting a whole module/directory, licensing, anything that spends
   the owner's money.
2. **Secrets or PII already committed** — flag immediately, never silently fix
   (cleaning history is the owner's call).
3. **A genuine conflict of intent** with another agent's open work, where doing
   both is incoherent — not merely "we both touched this file".
4. **A taste decision only the owner can make** that changes what gets built,
   not how.

Everything else: choose the reasonable option, write the assumption into the PR
body under **Assumptions**, and keep going. A question that can wait for review
belongs in the PR, not in a stopped session.

## 5. Never merge

The owner merges. You do not merge, do not enable auto-merge, do not close
someone else's PR, do not push to `main`. Your PR being green is the whole of
your job.

## 6. Don't idle

If your PR is open and green and you still have room to work, do **not** end
the session waiting for a merge. In this order:

1. Is any PR of yours red or conflicted? Fix it.
2. Take the top unclaimed item from `BACKLOG.md`, on a **fresh branch cut from
   `origin/main`** (not stacked on your open PR), and run §1 again.
3. If `BACKLOG.md` is empty: run the consolidation check, and write what you
   found into `BACKLOG.md` as new items. Leaving the queue stocked is real work.

Two independent PRs are better than one big one. Small and mergeable beats
complete and blocked.

## 7. Handoff, not cliffhanger

If you genuinely run out of room mid-task, the last thing you do is still
commit + push + open the PR, with a `## Handoff` section in the body: what's
done, what's left, the exact next step. A pushed branch with an honest PR is
recoverable by any agent. An unpushed working tree is lost work.

---

*Machinery that enforces this:* `.agents/ship.sh` (scan → commit → push),
`.claude/commands/ship.md` (`/ship`), and the `Stop` hook in
`.claude/settings.json`, which refuses to let a session end with unshipped
work. If the hook blocks you, it is right and you are not done.
