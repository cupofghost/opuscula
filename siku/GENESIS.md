# GENESIS — SIKU (op. XXXI, provisional) · Andean sikuri panpipe hocket

**Design brief. No machine code here** — this is the master plan for a build
session. Directory `siku/` and the concept are claimed; the opus numeral is
provisional until the maintainer stamps it at merge (take the current value of
`node dev/check.mjs --next` when you build, and flag it provisional in the PR).

**Read first:** the lean top matter of `HANDOFF.md`; start from
`dev/template/index.html` (the house shell — it passes the harness from commit
one; leave the SHARED blocks verbatim). For finish level, study **BOLG**
(op. VI) — a reference machine and the repo's closest cousin: a wind
instrument over drums-free texture, chiff and breath, just intonation. Reuse
its *technique* by reading it, not by sharing code — every machine is
standalone, per house law. Do not read other machines.

---

## Grounding

The **siku** is the double-row panpipe of the Aymara altiplano around Lake
Titicaca (Puno in Peru, La Paz department in Bolivia — Italaque is a famous
sikuri center). The tradition's one great idea, and this machine's whole law:
**a siku is half an instrument.** The tubes of one scale are split between two
players — **ira** ("the one who leads", commonly six tubes) holds one
alternating half of the scale, **arka** ("the one who follows", commonly
seven) holds the other — so *neither player can play the melody alone*. Every
tune hockets note-by-note between two people. The Aymara frame it as dialogue
and mutual dependence; ethnomusicologist Thomas Turino (*Moving Away from
Silence*, 1993, on the community of Conima, Puno) documents it as a musical
image of the andean communal ideal: nobody solos, the tune exists only
between people.

A **tropa** (troupe) multiplies the pair across octave ranks — one common
Conima naming, largest to smallest: **toyo**, **sanka**, **malta** (the lead
rank), **chuli** — playing the same hocketed melody in parallel octaves, a
dozen or more players at fiestas, with the players themselves beating big
double-headed drums (**wankara** / bombo) as they play. The prized sound is
*dense*: paired instruments are deliberately not tuned identical, and the
slight mistuning between doubled pipes makes the whole tropa shimmer and
beat. Repertoire is tied to the fiesta calendar; the core dance-song form of
the region is the **huayño** (wayñu), short AABB strains descending to the
tonic.

Names and genre labels vary village to village; the "on this music" panel
should say so plainly rather than claim one canon. Everything is synthesized
— breath, tubes, drums — no samples, per house law.

## The law (the interface)

The law is **the split itself**: the scale's alternate degrees live in
different hands, so interlock is not a stylistic choice the machine makes —
it is forced by the instrument. The generator writes a melody; *which player
sounds each note is decided by which row owns that pitch.* The user sets the
frame; the machine composes the tune and the dialogue falls out.

Controls (each a constraint, not a knob on a sound):

- **DANZA** — the genre frame, three of them:
  - `HUAYÑO` — the dance: moderate-quick, duple, short AABB strains,
    descending cadences, drums driving.
  - `MARCHA` — processional: steady walking pulse, squarer phrases, full
    tropa, drums on the beat.
  - `LENTO` — slow ceremonial style (the long-breathed Italaque manner):
    broad phrases, sparser drums, the beating of the paired pipes fully
    audible.
  Each sets tempo range, phrase lengths, drum pattern family, and melodic
  pacing.
- **TONO** — tonic/register of the scale (a handful of steps; tropas tune to
  themselves, not A440 — the machine's reference is its own).
- **ESCALA** — the pitch alphabet the rows share: `PENTA` (minor-pentatonic
  frame) or `DIATÓNICA` (the six-plus-seven diatonic layout of the standard
  malta pair). Changing ESCALA re-maps the rows and therefore re-deals which
  notes belong to ira vs arka — the law made audible.
- **TROPA** — ensemble density: `PAREJA` (one ira + one arka, the naked
  dialogue) → `MEDIA` (malta rank doubled, one octave rank) → `PLENA` (toyo,
  sanka, malta, chuli all sounding, paired within each rank).
- **SOLAPE** (0–100) — the machine's own control for hocket articulation:
  0 = fully detached alternation, every handoff a clean gap; high = each
  player's note rings slightly under the other's onset, the seamless braided
  legato of a practiced pair. (Frame in-page as the machine's control, not a
  claimed native term.)
- **WANKARA** (0–100) — the drums the players carry: 0 = none, upward adds
  the wankara pulse, then accents and cadence rolls.
- **TEMPO** — clamped to the chosen DANZA's plausible range.
- **r** = aliud (new tune, same law), per house keys.

The law stays out of TIMBRE: scales, row layouts, phrase grammars, drum
patterns are model, not voicing.

## Generation — the tune and the deal

All seeded (`mulberry32`), run once per pressing, cached; the URL hash is the
pressing.

1. **Row layout.** Build the scale as an ordered pitch list over TONO, then
   deal alternate degrees to arka (taking the tonic side, 7 slots in
   DIATÓNICA) and ira (6 slots), spanning roughly two octaves per rank.
   This table *is* the instrument; draw it on the canvas exactly as dealt.
   Tuning: derive the scale from exact just ratios over the tonic (the house
   default; a hand-tied bamboo rank is anything but 12-ET) — builder picks
   the ratio set once, documents it in the code near the table, and keeps it
   out of TIMBRE.
2. **Melody grammar.** Per DANZA: strain-based form (AABB with seeded varied
   repeats for HUAYÑO/MARCHA; through-composed arcs for LENTO). Phrases are
   terrace-shaped — rise quickly, step down to a long tonic — cadences land
   on the tonic or its lower neighbor; mostly stepwise with seeded thirds;
   repeated-note pulses are idiomatic (same player re-blows). Range capped
   to the dealt rows.
3. **The deal (the hocket).** For each melody note, ownership = the row
   holding that pitch. Consecutive notes in one row are that player
   re-articulating; scale steps alternate hands by construction. Emit per
   note: `{t, dur, pitch, row(ira|arka), rank}` — the event list every rank
   of the tropa doubles at its octave.
4. **Breath law.** Each virtual player tracks lung: phrases end in audible
   inhales (filtered noise swell) during rests; a player never sounds
   through their own inhale. In PAREJA this is exposed and lovely; in PLENA
   it becomes the tropa's surf.
5. **Drums.** Seeded wankara patterns per DANZA: steady deep pulse,
   paired-accent figures, cadence rolls at strain ends; density from the
   WANKARA control.

Change-while-playing: TROPA / SOLAPE / WANKARA / TEMPO re-vibe at the next
strain boundary off `ac.currentTime`; SEED / DANZA / ESCALA / TONO
regenerate.

## The voices — breath-excited tubes

A panpipe tube is a **stopped pipe**: strong odd harmonics, a broad breathy
noise band around the fundamental, a chiff of pure breath at the onset. Per
sounding note (describe → build): one seeded noise buffer source (baked once,
reused) → narrow bandpass at f (high Q — the "edge tone") summed with a
second bandpass near 3f at lower gain → mixed with a clean fundamental
(triangle or sine+3rd partial) → per-note envelope with a soft but distinct
chiff (a few ms of wider-band noise at onset) → rank gain → master. Slight
seeded onset pitch settle (a few cents from below). No vibrato — the
shimmer comes from the pairing, not the player.

**The pair detune is the sound.** Every doubled instrument in a rank carries
its own small seeded cents offset (spread is a TIMBRE param); the beating
between pairs — slow in the toyos, faster up in the chulis — is the prized
density from the Grounding. Ranks double at ×½ / ×2 (and the toyo at ×¼).
CPU: per-note spawn = noise source + 2 filters + osc + gains only; cap
simultaneous tube voices with oldest-note stealing; PLENA must stay real-time
on a laptop.

**Wankara**: sine drop (tuned low, fast pitch fall) + short membrane noise
band + a soft mallet thump; slight seeded timing scatter across the virtual
troupe so PLENA drums read as many hands, not one machine.

**Master**: voice ranks + drums → gentle shaper → compressor → out, with a
modest outdoor-plaza reverb send (short, dark — fiestas happen outdoors);
clip-safe. The pair must stay on top in PAREJA; the tropa must not mud in
PLENA — set levels per rank, not one bus fader.

## TIMBRE sketch

`TIMBRE.id='siku'`. Groups (params illustrative — builder finalizes; factory
values must equal the literals they replace; the law — scales, row deals,
patterns — stays out):

- `tubo`: toneMix (noise↔tone) · edgeQ · thirdPartial · chiffLevel ·
  chiffMs · atk · rel · settleCents · breathLevel (inhales)
- `tropa`: pairDetuneCents · levelToyo/Sanka/Malta/Chuli · width (stereo
  spread of players)
- `wankara`: tune · decay · thumpLevel · scatterMs · level
- `space`: plazaSend · plazaLen
- `master`: gain

**OFFICINA bridge duplicated verbatim** from a current machine (the ~25-line
IIFE; only `TIMBRE.id` differs — `dev/check.mjs` enforces byte-identity).
Wire `TIMBRE.touch` (ramp running nodes) and `TIMBRE.demo(group)` — ► HEAR
plays a few notes of just that voice through the real graph in a short
private context (`tubo`: one ira–arka exchange; `wankara`: a bar of drums).
Add the chip `['XXXI','siku','SIKU']` to officina's `MACHINES`.

## Canvas

House economy — the model made visible, layer-cached, sleeping when idle:

- **Two facing players**: ira's row of tubes drawn above, arka's below,
  mirrored (as the pair faces each other); tube lengths true to the dealt
  pitch table; each tube lights as it sounds, a breath plume on the lit tube.
- **The dialogue trace** — the centerpiece: the melody drawn as one line
  scrolling horizontally that **zigzags between the two rows**, up to ira,
  down to arka — the hocket, the machine's law, literally visible. In TROPA
  PLENA the trace thickens with faint octave ghosts.
- A small strain map (A A B B) with the current strain lit; drum pulse as a
  dot lane.
- `prefers-reduced-motion`: no scroll/plumes; tubes highlight per note, the
  trace draws strain-by-strain.

Shell chrome: altiplano palette (dark ground, one woven hot accent —
textile-band motif as a thin border, kept restrained). "on this music" panel:
the Grounding section in plain language — the half-instrument, ira/arka,
Conima and Turino, tropa ranks, the dense beating ideal, fiesta and wankara —
with the variability caveat, and a pointer to the collection's other
interlock machine (AMADINDA) for the family resemblance.

## Keys & hash

Space play/stop · **p** pause · **r** aliud · **c** cut WAV (house keys);
per-machine: **1–3** DANZA · **e** ESCALA · **t** TONO step · **o** TROPA
step · **b** wankara burst. Hash:
`#danza.seed36.tono.escala.tropa.solape.wankara.tempo` — full round-trip;
the hash *is* the pressing.

## Gotchas (day-one requirements)

- **iOS audio + Media Session from day one**: the template's `__iosAudio` /
  Media Session SHARED blocks verbatim; `playback` session; resume across
  interruption/visibility; test pause (RILLE pause gotcha in HANDOFF).
- **Offline render** reuses the same scheduling functions against an
  `OfflineAudioContext`; WAV 16-bit; render twice in verify → byte-identical.
- **No `Math.random()` anywhere** — noise buffers seeded and baked once; all
  choices from the seeded rng (pair detunes and drum scatter included, or
  two renders won't match).
- The breath/inhale noise must come from the same baked buffer family — no
  live noise nodes.
- Voice-count discipline: PLENA at tempo is the CPU worst case; cap and
  steal, verify no dropouts headless.
- Keep the row-deal table and the melody grammar in the model, out of
  TIMBRE; changing ESCALA must visibly re-deal the canvas tubes.
- Registry sync (landing card, README row, HANDOFF table, officina chip) as
  minimal diffs, re-checked against `origin/main` at the rebase-before-PR.

## Considered and rejected

- **Samples** — house law; the breath-noise + bandpass tube is the right
  cost and the right sound.
- **Free melody input** — breaks seeded determinism; the machine writes the
  tune, the law writes the dialogue.
- **A fifth-interval rank** (some traditions run a rank at the fifth) —
  regional and contested; octaves only for v1, note it in THREADS as a
  possible improve-pass behind a control.
- **Choreography / procession panning** (walking the tropa around the
  stereo field) — charming, but motion sickness in headphones and it fights
  the mix; a subtle static player spread instead.
- **Zampoña solo mode** (one player, both rows) — real practice in urban
  folklórica, but it deletes the machine's whole law; rejected on concept.
- **Claiming precise native genre taxonomies** — sources conflict village to
  village; three honest frames (HUAYÑO/MARCHA/LENTO) with a stated caveat
  beat a fake canon.

## Verify gauntlet (all headless, zero page errors)

1. **Model enumeration** (node, `scratchpad/`): for a spread of seeds ×
   {3 danzas × 2 escalas}: every melody pitch exists in exactly one row and
   the emitted `row` matches the deal; adjacent different-row notes never
   overlap beyond the SOLAPE window; strains are well-formed (AABB where the
   danza says so); same seed → identical event-list JSON; two seeds →
   different.
2. **Transport smoke** (Chromium headless, `node dev/verify.mjs siku`):
   loads clean · bench schema (`id==='siku'`) · plays · cuts a WAV; plus
   play ≥ 10 s in each DANZA and at TROPA PLENA (no dropouts/errors),
   pause/resume, aliud, hash round-trip, `?factory` bypass, ► HEAR per group.
3. **Offline render**: cut twice → byte-identical; peak < 0 dBFS; RMS above
   a non-silence floor; PAREJA render with wankara at 0 confirms the naked
   pair path is exercised.

Add a `siku/expected.json` (group/param counts, required substrings — see
`dev/template/expected.json`).

## Build stages (ship in this order; each independently shippable)

1. **The pair** — shell from the template, row deal + melody grammar +
   hocket for PAREJA, the tube voice, breath law, canvas rows + dialogue
   trace, hash, TIMBRE + verbatim bridge + touch/demo, iOS/Media Session,
   offline WAV, gauntlet smoke. *Shippable as the naked ira–arka dialogue.*
2. **The tropa** — octave ranks + pair detune shimmer, TROPA control,
   wankara drums, SOLAPE, all three DANZAs, full gauntlet.
3. **Polish** — "on this music", strain map, reduced-motion, final registry
   sync. Degrade path if the token budget bites: ship stages 1–2 well and
   log the rest in `siku/THREADS.md`.

## Registration checklist (build PR)

- [ ] Claim the build in `STATUS.md` (Active work row + signature) at start;
      update at end — per `AGENTS.md`
- [ ] `siku/index.html` — the machine, single file, zero deps
- [ ] Landing `index.html`: card (copy a recent card's shape; own `--bg`;
      `op. XXXI · MMXXVI`, provisional per `check.mjs --next`)
- [ ] `README.md`: catalogue row (house prose density)
- [ ] `HANDOFF.md`: file-table line (minimal diff)
- [ ] `officina/index.html`: `MACHINES` chip `['XXXI','siku','SIKU']`
- [ ] `siku/THREADS.md`: build record at top; **delete this GENESIS.md** and
      fold its outcome in
- [ ] `node dev/verify.mjs siku` + `node dev/check.mjs` green; rebase onto
      `origin/main` before PR; re-verify; opus numeral flagged provisional
