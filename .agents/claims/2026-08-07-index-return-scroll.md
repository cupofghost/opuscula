# index — leaving a work lands you back on its card

- Branch: agent/index-return-scroll
- Started: 2026-08-07
- State: shipped (PR open)
- Shared files touched: index.html (32 card ids + one CSS line), every machine's
  index.html (links home now carry `#folder`), dev/template/index.html

The owner asked to stop re-scrolling the wall after every work. Each card got an
`id` matching its folder, and every link home inside a work points at
`../#folder`. Plain fragment navigation — no script on the landing page, which
stays pure HTML + CSS.

Signed: Claude Code | Opus 5 | medium
