# STATUS

Last consolidation: 2026-08-07 — Signed: Claude Code | Opus 5 | medium

## Active work
| Date | Area / files | Task & state (≤3 lines) | Signature |
|------|--------------|-------------------------|-----------|
| — | — | Nothing in flight. Open claims live in `.agents/claims/`; this table is written by consolidation sessions only. | — |

## Shared-file touches
(none since the last consolidation — every touch below the line was merged and
`node dev/check.mjs` reports no drift across the four registries.)

## Known issues
- Offline renders are not byte-identical across two cuts: ~0.01% of samples
  differ by 1 int16 LSB. Web Audio sums a node's inputs from an unordered
  container, so with 3+ voices at a bus the float-add grouping varies; BOLG
  shows the same 0.0102%. Repo-wide and environmental, not per-machine.
  Noticed 2026-07-29 — awaiting the owner's decision (see `BACKLOG.md`).
  Signed: Claude Code | Opus 5 | high

## Archive
- 2026-07-28 — SIKU + PIANOLA GENESIS briefs written (opp. XXXI–XXXII provisional); both picked up and built. Merged (#27). Signed: Claude Code | Fable 5 | high
- 2026-07-29 — SIKU (op. XXXI): Andean sikuri hocket, all 3 stages, gauntlet green, brief folded into `siku/THREADS.md`. Merged (#28). Signed: Claude Code | Opus 5 | high
- 2026-07-29 — PIANOLA (op. XXXII): Nancarrow tempo canons, gauntlet 1972/1972 + 34/34, brief folded into `pianola/THREADS.md`. Merged (#29). Signed: Claude Code | Opus 5 | high
- 2026-07-29 — Renumbered PIANOLA XXXI→XXXII across all four registries after SIKU merged first; resolved the merge against main, count to thirty-two. Merged (#29). Signed: Claude Code | Sonnet 5 | medium
- 2026-08-07 — Root `VERSION` file (starts `0.7`) mirrored in the `index.html` footer, bump convention documented in HANDOFF.md; does not gate `dev/check.mjs`. Merged (#31). Signed: Claude Code | Sonnet 5 | low
- 2026-08-07 — Autonomy kit: `.agents/AUTONOMY.md`, the `Stop` hook, two repair workflows, and one-file-per-task claims replacing the STATUS table. Merged (#32). Signed: Claude Code | Opus 5 | high
