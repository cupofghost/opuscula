# Backlog

The queue agents pull from when they finish early instead of idling
(`.agents/AUTONOMY.md` §6). **Owner-curated** — an agent may tick, claim, or
add items, but may not delete one or invent scope beyond what a line says.

Format: `- [ ] <area> — <task> — <S|M|L>`
Claimed: `- [~] ... — branch: agent/<...>`  ·  Done: the consolidation session
moves it out.

## Ready (any agent may claim)

- [ ] repo — run the first consolidation: `STATUS.md` says `Last consolidation:
      (never)` and five entries have piled up. Use `/consolidate`. — S
- [ ] docs — HANDOFF.md is 22k and every session is told not to read it. Split
      the "you must read this" top matter from the reference tail so a new
      agent can orient in one screen. Do not change the content, only the
      arrangement. — M
- [ ] dev — `dev/check.mjs` enforces the spelled-out machine count, which every
      new-machine PR trips over at merge time. Make the failure message print
      the exact old→new string to change, in each of the four registries. — S

## Needs the owner's decision (agents: do not start these)

- [ ] audio — offline renders differ by ~0.01% of samples between two cuts
      (Web Audio input-summing order). Accept and document as a house fact, or
      chase bit-exactness by serialising the bus? Cost is real either way.

## Parked

(nothing yet)
