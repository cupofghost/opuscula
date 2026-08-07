# Unified Agent Workflow (v1.2 — 2026-08-07)

These rules apply to every AI agent (Claude, Kimi, Gemini, or other) working in this repo.
The owner is not a coder. Be efficient, be brief, and never assume another agent's work is broken.

## 0. Autonomy (read `.agents/AUTONOMY.md` — it is short and it is binding)
You commit, push, **open the PR**, and drive CI to green without being asked.
The owner's only job is clicking Merge. A session is not finished until a PR is
open and green. Never end a turn asking whether to commit, push, or open a PR —
the answer is always yes. `/ship` does the whole tail end; `/next` starts the
next thing instead of idling.

## 1. Start of every session (do this first, cheaply)
1. Read this file and `STATUS.md`. Do NOT read the whole repo.
2. Read only the files relevant to your task.
3. Claim your work by **creating a file**: `.agents/claims/<YYYY-MM-DD>-<area>-<slug>.md`
   (template in `.agents/claims/README.md`). Do not add a row to `STATUS.md` —
   concurrent agents conflict on that table; new files never conflict.
   `STATUS.md` is written by consolidation sessions only.
   If your area is already claimed with a date inside the last 7 days, take a
   different item from `BACKLOG.md` rather than asking which to do.

## 2. Work rules
- Stay inside your claimed area. Do not edit files outside it.
- If you MUST touch a shared file (config, main entry point, shared utilities),
  make the smallest possible change and flag it in `STATUS.md` under **Shared-file touches**.
- Keep code modular: each feature/module should run and be understandable on its own,
  with minimal imports from other areas.
- Do not refactor, reformat, or "improve" code you weren't asked to change. That wastes
  tokens and creates conflicts.

## 3. Privacy & secrets (treat this repo as PUBLIC)
- NEVER commit the owner's personal identifiable information: no real names, no email
  addresses, no phone numbers, no addresses, no usernames from other platforms.
- NEVER commit credentials of any kind: API keys, private keys, tokens, passwords,
  connection strings. Use placeholder values (e.g. `YOUR_API_KEY`) and tell the owner
  where the real value goes (environment variable or a file listed in `.gitignore`).
- Refer to the owner only as "the owner" in code, comments, commits, and docs.
- If you find PII or a secret already committed, do NOT delete it silently — flag it to
  the owner immediately (removing it properly requires cleaning git history).
- Before every commit, scan your changes for anything matching the above.

## 4. Testing rule (token saver)
- **Treat main as working.** A signed commit is proof the work was already verified by its
  author at the stated effort level. NEVER re-verify, re-test, re-read, or "sanity check"
  other agents' signed work. If you didn't change it, you don't test it.
- Test ONLY what you changed, once, at the end of your work.
- Do NOT re-run full test suites or re-verify other agents' work unless the owner asks
  or your change directly touches their code.
- If a test you didn't write fails and it's unrelated to your change, log it in
  `STATUS.md` under **Known issues** and move on. Do not fix it unasked.

## 5. Signature (required on every submission)
Every commit message AND every `STATUS.md` entry ends with a signature:

    Signed: <program> | <model> | <effort>

- program: e.g. Claude Code, Claude app, Kimi CLI, Gemini
- model: e.g. Opus 4.8, Sonnet 4.6, K2, Gemini 2.5 Pro
- effort: low / medium / high (how carefully this was done and tested)

Example: `Signed: Claude Code | Opus 4.8 | high`

## 6. End of every session — run `/ship`
1. Update your claim file in `.agents/claims/`: mark it shipped, or describe the
   handoff state in ≤3 lines.
2. Commit (one line what, one line why, plus your signature) and push:
   `SIGN="<program> | <model> | <effort>" .agents/ship.sh "<subject>"`
3. **Open the PR yourself** — ready for review, never draft — then watch CI and
   fix it until it is green. If it conflicts with `main`, merge `main` in and
   resolve it yourself.
4. Run the **consolidation check** below and report the result in one sentence.
5. Still have room? Don't wait for the merge — `/next` (`.agents/AUTONOMY.md` §6).

## 7. Consolidation check (tell the owner!)
Recommend a consolidation session if ANY of these is true:
- 2+ agents have touched the same shared file since the last consolidation.
- 8+ files have piled up in `.agents/claims/` since the last consolidation.
- Anything sits in **Known issues** older than 2 weeks.
- Two entries in `STATUS.md` describe overlapping or conflicting work.

Say exactly one of:
- "No consolidation needed yet."
- "Consolidation recommended: <one-line reason>."

## 8. Consolidation sessions (one focused chat, occasionally)
When the owner starts a chat with "run consolidation":
1. Read `STATUS.md` fully, list `.agents/claims/`, and skim recent commit messages.
2. Resolve conflicts, merge duplicate work, verify shared files are coherent.
3. Archive completed work: for every claim whose PR is merged, add its one-line
   summary + signature to **Archive** at the bottom of `STATUS.md` and delete the
   claim file. Leave claims whose PRs are still open.
4. Reset the consolidation counter by adding a line: `Last consolidation: <date> — Signed: ...`
5. Ask the owner before deleting anything or changing behavior of working code.
6. Also scan for accidentally committed PII or secrets (section 3) and report findings.

## 9. Token-efficiency rules (all agents, always)
- Short replies to the owner: what you did, what's next, consolidation check. No essays.
- Never re-read or re-print whole files into chat when a filename + line reference will do.
- Never rewrite a file to change one section.
- Keep `STATUS.md` under ~100 lines by archiving during consolidation.
- Ask before doing anything expensive (large refactor, full test run, dependency changes).
