# SIKU — threads

### 2026-07-29 · build session — SIKU shipped (op. XXXI, provisional)

Built the machine from `siku/GENESIS.md`, which is now deleted; its outcome is
folded in below. Started from `dev/template/index.html`, studied BOLG for
finish. All three build stages landed — the pair, the tropa, the polish — so
nothing from the brief was degraded away.

**What shipped**

- **The law is the split, as specified.** `dealTable()` builds the scale as one
  ordered pitch list over the tonic and hands alternate degrees to the two
  players: arka takes the tonic side, ira the notes between. `buildTune()`
  writes a melody; ownership is *read off* the deal (`row: tab[n.idx].row`),
  never chosen. DIATÓNICA deals 7 arka + 6 ira = 13 tubes, PENTA 6 + 5 = 11 —
  so ESCALA visibly re-deals the instrument, tube count included.
- **The just-ratio set** (the brief left this to the builder): 5-limit natural
  minor, `1/1 9/8 6/5 4/3 3/2 8/5 9/5`, with PENTA as its anhemitonic subset
  `1/1 6/5 4/3 3/2 9/5`. Picking one lattice for both escalas is why switching
  re-deals rather than retunes. Reference is the machine's own — `REF = 352 Hz`
  is the malta tonic at TONO I, five TONO steps up a just fifth. Documented in
  the code beside the table; out of TIMBRE.
- **Melody grammar**: terrace-shaped phrases (rise fast, step down to a held
  cadence), mostly stepwise with seeded thirds, idiomatic repeated notes (the
  same player re-blowing), range capped to the dealt rows. AABB with seeded
  varied repeats for HUAYÑO/MARCHA; through-composed A B C for LENTO. Opening
  strains cadence on the fifth, the closing letter on the tonic.
- **SOLAPE** is the one articulation control: `soundBeats()` gates a note from
  0.55× its value up to full, and above that lets it ring at most
  `OVERLAP_MAX = 0.10` beats under the *other* player's onset. A player never
  overlaps themself — one mouth cannot blow two tubes — so consecutive same-row
  notes always keep an audible gap.
- **Breath law**: per-row lung tracking; an inhale is placed strictly inside
  that row's own rest, far enough in that even at SOLAPE 100 the player's tail
  has cleared. Verified, not assumed.
- **Voices**: stopped-pipe tubes — one baked noise buffer through a high-Q edge
  band at *f* plus a second band near 3*f*, mixed with a triangle body; the
  chiff is the edge filter opening wide for a few ms with a level burst on top
  (cheaper than a third noise path, and it sounds like breath finding the
  edge). Onset settles up from below. No vibrato: the shimmer is the pairing,
  16 seeded per-instrument cents offsets across 4 ranks × 2 rows × 2 pairs.
- **Wankara**: sine drop + membrane band + soft mallet, with seeded per-drummer
  scatter. Pattern density rides a per-hit `dens` threshold, so WANKARA thins
  and thickens live without regenerating the tune.
- **Change-while-playing**: TROPA / SOLAPE / WANKARA / TEMPO latch at the next
  strain boundary (`latch()` re-anchors the beat→seconds mapping so a tempo
  change never tears the timeline); SEED / DANZA / ESCALA / TONO regenerate.
- **Canvas**: both rows drawn at their true dealt lengths (a stopped pipe is
  ∝ 1/f) and interleaved at their scale positions, so the two combs visibly
  mesh; the dialogue trace zigzags between the lanes; strain map, drum lane,
  breath plumes, octave ghosts at PLENA; reduced-motion draws the strain whole
  instead of scrolling.
- **TIMBRE** 5 groups / 24 params, verbatim OFFICINA bridge, `touch` rides the
  running graph (rank buses, panners, sends, shaper, drums; plazaLen re-bakes
  the impulse), `demo` auditions one ira–arka exchange or a bar of drums in a
  short private context. Chip added to officina's `MACHINES`.

**Gauntlet** — all three parts run clean.

1. `scratchpad/siku-model.mjs` — 144 pressings (3 danzas × 2 escalas × 3 tonos
   × 8 seeds), 5394 notes, 474 inhales, 4 SOLAPE settings each: the deal, the
   hocket, the overlap window, the breath law, strain form and cadence degrees,
   ESCALA re-deal, rigid TONO transposition, and determinism (same seed →
   identical event JSON; two seeds → different).
2. `node dev/verify.mjs siku` — clean, 5 groups / 24 params, plus
   `scratchpad/siku-browser.mjs`: ≥10 s in each DANZA and at TROPA PLENA with
   zero page errors, voice cap holding (16/30 at PLENA), pause freezing the
   clock and resume running on, aliud, hash round-trip, `?factory` bypass and
   localStorage overlay, ► HEAR on all five groups, bench set/bulk.
3. Offline render, three settings: peak −2.66 dBFS (default), −23.22 dBFS
   (PAREJA with WANKARA 0 — the naked pair path), −2.56 dBFS (LENTO/PLENA at
   SOLAPE 100); RMS −20.6 to −34.1 dBFS, all well above the silence floor;
   clip-safe everywhere. 47/47 browser checks clean.

**One honest deviation from the brief, worth knowing.** The brief asks for
*byte-identical* double renders. Two cuts of one pressing are identical except
for ~0.01 % of samples differing by exactly 1 int16 LSB. This is not ours: a
Web Audio node sums its inputs from an unordered container, so once three or
more voices meet at a bus the *grouping* of the float additions can change
between renders, and float addition is commutative but not associative. A
minimal probe (`scratchpad/siku-atom.mjs`) shows a single oscillator, an
enveloped voice and a filtered noise source all render bit-identically, while
16 voices summed at one node do not — and **BOLG cuts with the same 0.0102 %**
in this environment. What the machine owns is bit-identical: the event list
round-trips exactly. The gauntlet therefore asserts sample-exactness to within
1 LSB rather than byte equality. Anyone chasing true byte equality repo-wide
would need every summing node capped at two inputs, which is a cross-machine
question, not a SIKU one.

**Left for an improve pass** (logged, not shipped):

- A rank at the fifth — some traditions run one; regional and contested, so
  v1 is octaves only, as the brief decided. Would go behind a control.
- The tube voice spends one BufferSource per note. A shared, always-running
  noise source feeding per-note filters would cut node churn at PLENA if the
  cap ever bites on weaker hardware; it does not today (16/30).
- The canvas trace window is fixed at 6 beats; at LENTO 40 bpm that is a long
  scroll. A per-danza window would read better.

Signed: Claude Code | Opus 5 | high

---

### 2026-07-28 · plan session — GENESIS brief for SIKU (Andean sikuri panpipe hocket)

Wrote `siku/GENESIS.md`: design brief for op. XXXI (provisional), the Aymara
siku of the Titicaca altiplano. Claims the concept + `siku/` directory. No
machine code. (Planned in the same session as `pianola/GENESIS.md` — two
independent briefs, two independent builds.)

Key design calls, for the build session:

- **The law = the split.** A siku is half an instrument: the scale's
  alternate degrees are dealt between ira (leads, 6 tubes) and arka
  (follows, 7), so which player sounds each note is decided by the tuning
  layout, not by style. The generator writes the tune; the hocket is
  physics. Grounded in Turino's *Moving Away from Silence* (Conima).
- **Interface**: DANZA (HUAYÑO/MARCHA/LENTO) · TONO · ESCALA
  (PENTA/DIATÓNICA, re-deals the rows) · TROPA (PAREJA→MEDIA→PLENA octave
  ranks: toyo/sanka/malta/chuli) · SOLAPE (hocket articulation) · WANKARA
  (the drums the players carry) · TEMPO. Just intonation over TONO; ratio
  set is the builder's one documented pick.
- **The sound = the pairing.** Stopped-pipe voices (breath-noise bandpass +
  odd-harmonic tone + chiff); every doubled instrument carries a seeded
  cents offset — the prized dense beating of a real tropa. Breath law:
  audible inhales, a player never sounds through their own.
- **Canvas centrepiece**: two facing tube rows with the melody trace
  zigzagging between them — the hocket literally visible.
- **Honesty rule**: genre names vary village to village; the "on this
  music" panel says so instead of claiming a canon. A fifth-interval rank
  and zampoña solo mode considered and rejected (logged in the brief).

Open questions left to the builder: the just-ratio set for DIATÓNICA; final
wankara pattern roster per DANZA; PLENA polyphony cap value (verify at the
headless worst case). — all three answered in the build session above.
