# STATUS

Last consolidation: (never)

## Active work
| Date | Area / files | Task & state (≤3 lines) | Signature |
|------|--------------|-------------------------|-----------|
| 2026-07-28 | siku/, pianola/ (GENESIS.md + THREADS.md only) | Plan session: design briefs for two new machines — SIKU (Andean sikuri hocket) and PIANOLA (Nancarrow tempo canons). Done; PR open, awaiting merge, then two build sessions pick the briefs up. | Signed: Claude Code \| Fable 5 \| high |
| 2026-07-29 | siku/ (+ registry rows) | Build session: SIKU (op. XXXI provisional) built from its GENESIS brief — all 3 stages, full gauntlet green, brief deleted and folded into siku/THREADS.md. Done; merged. | Signed: Claude Code \| Opus 5 \| high |
| 2026-07-29 | pianola/ + registry rows | Build session: PIANOLA (Nancarrow tempo canons) built from `pianola/GENESIS.md`; brief deleted, outcome folded into `pianola/THREADS.md`. **Done** — verify + check green, gauntlet 1972/1972 + 34/34, PR open. | Signed: Claude Code \| Opus 5 \| high |
| 2026-07-29 | index.html, README.md, HANDOFF.md, officina/index.html, STATUS.md, THREADS.md | Merge-conflict fix: SIKU merged first and took op. XXXI, so PIANOLA is renumbered to **op. XXXII** (was provisional XXXI) across all four registries; resolved the resulting merge conflicts against main and rebumped the spelled-out machine count to thirty-two. | Signed: Claude Code \| Sonnet 5 \| medium |
| 2026-08-07 | VERSION, index.html, HANDOFF.md | Re-did the VERSION-number PR (#30 went stale/dirty against main after SIKU + PIANOLA merged): root `VERSION` file (maintainer-facing tracking number, starting `0.7`) mirrored in the `index.html` footer; documented the bump convention in HANDOFF.md. Does not gate `dev/check.mjs`. Done; PR open. | Signed: Claude Code \| Sonnet 5 \| low |

## Shared-file touches
- index.html / README.md / HANDOFF.md / officina/index.html — added the SIKU
  row/card/chip (op. XXXI provisional) and bumped the spelled-out machine count
  thirty → thirty-one, which `dev/check.mjs` enforces. Signed: Claude Code | Opus 5 | high
- `index.html`, `README.md`, `HANDOFF.md`, `officina/index.html` — added the PIANOLA row/card/chip and bumped the spelled-out machine count to thirty-two (op. XXXII, after SIKU claimed XXXI). Minimal diffs, no reordering. — Signed: Claude Code | Sonnet 5 | medium
- `THREADS.md` (root) — one new cross-cutting entry: a live polyphonic Web Audio graph cannot cut a byte-identical WAV twice in Chromium (oscillator ULP drift + nondeterministic input-summing order). Finding only; no other machine touched. — Signed: Claude Code | Opus 5 | high
- `index.html`, `HANDOFF.md` — added the `VERSION` file + footer display + convention note, rebased clean on current main. Signed: Claude Code | Sonnet 5 | low

## Known issues
- Offline renders are not byte-identical across two cuts: ~0.01% of samples
  differ by 1 int16 LSB. Web Audio sums a node's inputs from an unordered
  container, so with 3+ voices at a bus the float-add grouping varies; BOLG
  shows the same 0.0102%. Repo-wide and environmental, not per-machine.
  Noticed 2026-07-29 while verifying siku. Signed: Claude Code | Opus 5 | high

## Archive
(completed entries moved here during consolidation — one line each)
