# GENESIS — PIANOLA (op. XXXII, provisional) · Nancarrow's tempo canons

**Design brief. No machine code here** — this is the master plan for a build
session. Directory `pianola/` and the concept are claimed; the opus numeral is
provisional until the maintainer stamps it at merge (take the current value of
`node dev/check.mjs --next` when you build, and flag it provisional in the PR).

**Read first:** the lean top matter of `HANDOFF.md`; start from
`dev/template/index.html` (the house shell — leave the SHARED blocks
verbatim). For finish level and for the synthesis technique family, study
**DIAMOND** (op. XV) — a reference machine whose struck voices (marimbas,
bowls) are the additive-partials-with-exponential-decay school this piano
voice belongs to. For the formal-system framing, RICERCAR and TESSERA are the
catalogue's cousins — know they exist; don't read their code. Every machine
is standalone, per house law.

---

## Grounding

**Conlon Nancarrow** (1912, Texarkana — 1997, Mexico City) fought in Spain
with the Abraham Lincoln Brigade, was hounded for it at home, and moved to
Mexico City in 1940, where he spent four decades composing in near-total
obscurity for an instrument nobody considered an instrument: the **player
piano**. From the late 1940s he punched piano rolls by hand — a manual
punching machine, months of work per minute of music — because paper doesn't
care what human hands can reach. When György Ligeti stumbled on the records
in 1980 he called Nancarrow's music some of the most significant of the
century; Kyle Gann's *The Music of Conlon Nancarrow* (1995) is the standard
study and the source of the terms used here.

Nancarrow's great form is the **tempo canon**: one line played against
itself at different *speeds*. Where Bach's canons offset a subject in time
and pitch (RICERCAR's world), Nancarrow offsets it in **tempo** — the voices
are the same music living at rates like 4:5, or 17:18:19:20 (Study No. 36),
or the irrational **2:√2** (No. 33), or **e:π** (No. 40); in "Canon X"
(No. 21) one voice accelerates continuously while the other decelerates,
and they cross. The structural drama is the **convergence point** — the
single calculated instant where the staggered voices align — approached,
hit, and left behind. And the *pianola* itself is a sound: Nancarrow's two
Ampico reproducing pianos were modified (hammers hardened, one set covered
in metal), a bright, hard, honky-tonk-adjacent bark, driven at densities —
glissando sheets, chords at machine-gun repetition — that no pianist could
survive.

The name: **pianola**, the Aeolian Company's 1900s trade name that became
the world's generic word for the instrument, in the parlor-trade English
that is this music's mother tongue (as DIAMOND is named in Partch's). Tuning
here is **12-ET** — the one law the piano itself imposes; where the
tradition is exact, the house rule is not to approximate, and the pianola's
tradition is exactly equal temperament (as AMADINDA's is exactly 5-ET).
Everything is synthesized — strings, hammers, the pneumatic machine itself —
no samples.

## The law (the interface)

The law is **the ratio and the meeting point**: the user sets the tempo
relationships between the voices and where they converge; the machine writes
a subject and performs the canon the arithmetic demands. Nothing is played
by hands; the roll is the score.

Controls (each a constraint, not a knob on a sound):

- **CANON** — the tempo-ratio family, seven of them:
  - `4:5` — close rational, two voices; the beating of tempos.
  - `3:4:5` — three voices, the triad of rates.
  - `12:15:20` — three voices, pairwise-related (after Study No. 19's
    class).
  - `VECINOS` — very close ratios, four voices (the 17:18:19:20 class):
    near-unison tempos slowly shearing apart — phasing at the scale of
    minutes.
  - `2:√2` — irrational: the voices never re-lock; alignment exists only at
    the convergence point.
  - `e:π` — transcendental, two voices (after Study No. 40).
  - `X` — one voice accelerates smoothly, the other decelerates, crossing
    mid-piece (after Study No. 21).
- **VOCES** — voice count where the family allows (2–4); slower voices sit
  lower (Nancarrow's habit: the bass moves slow, the treble streaks).
- **APEX** (0–100) — *where the convergence point falls* in the piece:
  0 = at the start (voices diverge from a unison bang), 100 = at the end
  (the whole piece is one long convergence — the classic Nancarrow arc),
  middle = an arch, in and out. The entire schedule is computed backward
  from this instant.
- **MATERIA** — the subject's grammar, three of them:
  - `BOOGIE` — Nancarrow began in jazz: swung blues-boogie figures,
    walking-bass cells, riff repetition (the early-Studies world).
  - `ESTUDIO` — angular chromatic lines, wide leaps, staccato cells,
    additive rhythmic groupings (the mature abstract world).
  - `OSTINATO` — short looped isorhythmic cells that expose the tempo
    shear nakedly (the pedagogical setting; VECINOS + OSTINATO is pure
    process music).
- **FURIA** (0–100) — how far past human hands: at 0 a pianist could almost
  play it; rising adds doubled octaves, chord thickenings, grace-note
  clusters, and — at the top — the signature glissando sheets and repeated
  notes at mechanical rates. Density is generated, never improvised: same
  seed, same fury.
- **TEMPO** — the base rate the ratios multiply.
- **r** = aliud (new subject, same law), per house keys.

The law stays out of TIMBRE: ratios, subject grammars, convergence
arithmetic, density rules are model, not voicing.

## Generation — the subject and the arithmetic

All seeded (`mulberry32`), run once per pressing, cached; the URL hash is
the pressing.

1. **Subject.** One event list `{beat, dur, pitch, vel, kind}` written by
   the MATERIA grammar: phrase-structured (cells, sequences, varied
   repeats), length scaled so the *slowest* voice states it exactly once
   over the piece duration. Velocities are quantized to a few mechanical
   tiers (a punched roll's dynamics are steps, not curves). FURIA
   elaborations are part of the subject (deterministic), so every voice
   carries identical music.
2. **Voice schedules.** Voice *i* plays the subject at rate `r_i` (the CANON
   ratios), transposed by seeded octaves (slow = low). Alignment: choose the
   subject anchor beat `b*` (a marked structural downbeat, e.g. the first
   beat of the final phrase for APEX→100); solve start offsets so all voices
   sound `b*` at the same wall-clock instant `t_c = APEX% · duration`. Exact
   arithmetic: keep time in beats-as-rationals where the family is rational;
   for `2:√2` / `e:π` compute in float but derive every onset from
   `t_c − (b* − beat)/ (TEMPO·r_i)` so the convergence is exact by
   construction, not accumulated.
3. **Canon X.** Tempo as a continuous function: voice A's rate ramps
   `r0→r1`, voice B's `r1→r0`, linear in log-tempo; onset times by the
   closed-form integral of the rate function (no per-tick accumulation —
   determinism and the offline render depend on closed form). The crossing
   is the convergence point; APEX places it.
4. **Form.** A pianola piece is one span, not verses: brief mechanical
   pre-roll (the pump starts, the paper leader hiss), the canon, and after
   the last voice finishes, the mechanism wheezes down. VECINOS earns the
   longest durations; the piece length adapts to CANON so the slowest voice
   completes.

Change-while-playing: FURIA / TEMPO re-vibe at the next phrase off
`ac.currentTime`; CANON / VOCES / APEX / MATERIA / SEED regenerate (the
whole schedule is one solved object — say so in-page, a regenerate here is
honest, not lazy).

## The voice — a synthesized player piano

One voice class, built well (describe → build). Per note:

- **String**: 5–7 partials with true piano **inharmonicity** (partial *n* at
  `n·f·√(1+B·n²)`, B a TIMBRE param rising into the treble), each an osc
  through its own exponential-decay gain — upper partials die faster; a
  two-stage decay (fast attack bloom, long tail) on the fundamental. Bass
  notes get a slight detuned-unison pair (real pianos are multi-strung).
- **Hammer**: a few ms of filtered noise thump (bandpass tracking pitch) +
  a key-action click; a **TACK** TIMBRE param morphs toward Nancarrow's
  metal-covered hammers (raises strike noise, tilts partial balance up,
  shortens decay — the bright bark).
- **Damper**: note-off = fast damped release; the top octaves ring
  undamped (real pianos have no dampers up there).
- **The machine itself**: a quiet pneumatic bed — seeded pump/motor rumble
  and paper hiss, felt more than heard, TIMBRE-leveled; roll start/stop
  wheezes at the form boundaries. This is what makes it a *pianola*, not a
  MIDI piano.
- **CPU at FURIA**: this machine's worst case is dozens of notes/sec.
  Per-note spawn = oscs + gains only (no per-note filters except the hammer
  band, which can come from a small pre-baked set); hard polyphony cap with
  oldest-quietest stealing; glissando sheets thin their partial count
  automatically. Verify headless at max density.
- **Master**: voices + machine bed → gentle shaper → compressor → out; a
  small dry room send (Nancarrow's studio was a concrete room, nearly dry).
  Clip-safe at four-voice FURIA 100 — the offline verify checks peak.

## TIMBRE sketch

`TIMBRE.id='pianola'`. Groups (params illustrative — builder finalizes;
factory values must equal the literals they replace; the law — ratios,
grammars, convergence math — stays out):

- `string`: partialCount · inharmonicityB · brightTilt · decayFast ·
  decayTail · unisonDetune · level
- `hammer`: thumpLevel · thumpMs · clickLevel · tack (0–1 morph)
- `damper`: releaseMs · undampedFromMidi
- `machine`: pumpLevel · hissLevel · wheezeLevel
- `room`: send · len
- `master`: gain

**OFFICINA bridge duplicated verbatim** from a current machine (the ~25-line
IIFE; only `TIMBRE.id` differs — `dev/check.mjs` enforces byte-identity).
Wire `TIMBRE.touch` (ramp running nodes; string/hammer edits apply to notes
spawned next — say so in the group doc) and `TIMBRE.demo(group)` — ► HEAR
plays a short figure of just that voice through the real graph in a private
context (`string`/`hammer`: a bare octave run; `machine`: the pump alone).
Add the chip `['XXXII','pianola','PIANOLA']` to officina's `MACHINES`.

## Canvas

House economy — and this machine's canvas is a gift: **the roll is the
score.**

- **The scrolling roll** — the centerpiece: a paper roll scrolling past a
  fixed tracker-bar line, every note a punched slot (pitch = x, time = y),
  **one color per canon voice**. Because every voice is the same subject at
  a different rate, the eye sees identical constellations at different
  vertical stretches — the law, literally visible.
- **The convergence line**: `t_c` drawn across the roll ahead of time; as
  playback reaches it, the colored constellations align for one instant.
  Mark it; let the eye anticipate it. In `X`, also draw the two tempo
  curves crossing at the margin.
- A small keyboard strip at the tracker bar, keys flashing on strike (the
  ghost pianist); a ratio readout (`4 : 5`, `2 : √2`) as the one piece of
  chrome text.
- Layer-cache the punched roll (it's static per pressing — draw once,
  scroll the layer); `prefers-reduced-motion`: no scroll — a static full-
  piece roll map with a moving position tick, keys still flashing.

Shell chrome: parlor-trade palette (paper cream on dark wood, one dry red
accent). "on this music" panel: the Grounding in plain language — Texarkana
to Mexico City, the punching machine, tempo canon and convergence point,
Gann's terms, Ligeti's discovery, the Aeolian trade name — and one line on
why this machine is 12-ET in a just-intonation catalogue.

## Keys & hash

Space play/stop · **p** pause · **r** aliud · **c** cut WAV (house keys);
per-machine: **1–7** CANON · **v** VOCES cycle · **m** MATERIA cycle ·
**a**/**A** APEX nudge. Hash:
`#canon.seed36.voces.apex.materia.furia.tempo` — full round-trip; the hash
*is* the pressing.

## Gotchas (day-one requirements)

- **iOS audio + Media Session from day one**: the template's SHARED blocks
  verbatim; `playback` session; resume across interruption/visibility; test
  pause (RILLE pause gotcha in HANDOFF).
- **Offline render** reuses the same closed-form scheduling against an
  `OfflineAudioContext`; WAV 16-bit; render twice → byte-identical. Canon X
  especially must come from the closed-form integral, or offline and
  realtime will disagree.
- **No `Math.random()` anywhere**; the machine bed and hammer noise come
  from seeded baked buffers.
- **Float discipline**: derive every onset from the convergence instant
  (subtraction from `t_c`), never by accumulating deltas — accumulation
  drift would silently break the one moment the piece exists for.
- Polyphony cap + partial thinning under FURIA; verify headless at the
  worst case (4 voices, FURIA 100, VECINOS) for dropouts and clipping.
- The roll layer redraws only on regenerate; scrolling must not repaint
  punches per frame.
- Registry sync (landing card, README row, HANDOFF table, officina chip) as
  minimal diffs, re-checked against `origin/main` at the rebase-before-PR.

## Considered and rejected

- **Samples / soundfonts** — house law; the additive-inharmonic string +
  tack morph is the right cost and the right (deliberately mechanical)
  sound.
- **Quoting Nancarrow's actual Studies** — the machine writes its own
  subjects in the *manner* of the grammars; distinctive lines from specific
  Studies are off-limits (same originality law as FRESH's lyrics).
- **MIDI-file import / roll scans** — breaks closed determinism and drags
  rights questions in; rejected.
- **Human rubato / velocity curves** — the mechanical steadiness is the
  instrument (PERSONA's lesson); dynamics stay stepped.
- **Just-intonation option** — tempting house move, but the pianola's law
  is 12-ET; a retuned player piano is a different (possible future)
  machine.
- **Full acceleration-canon families beyond X** (geometric accelerandi,
  Study 27's clock lines) — a second pressing of this concept someday;
  scope creep now.
- **Visual piano-roll editor** — the user sets the law, not the notes;
  against the catalogue's whole grammar.

## Verify gauntlet (all headless, zero page errors)

1. **Model enumeration** (node, `scratchpad/`): for a spread of seeds ×
   {7 canons × 3 materias}: every voice's event list is an exact rate-scaled
   copy of the subject (map back and compare); all voices sound the anchor
   beat within float epsilon of `t_c` (exact where rational); APEX 0/50/100
   place `t_c` correctly; Canon X's closed-form onsets are monotonic and its
   crossing lands at `t_c`; same seed → identical JSON; two seeds →
   different; FURIA density stays under the polyphony cap's budget.
2. **Transport smoke** (Chromium headless, `node dev/verify.mjs pianola`):
   loads clean · bench schema (`id==='pianola'`) · plays · cuts a WAV; plus
   ≥ 10 s in `4:5`, `VECINOS`, and `X` at high FURIA (no dropouts/errors),
   pause/resume, aliud, hash round-trip, `?factory` bypass, ► HEAR per
   group.
3. **Offline render**: cut twice → byte-identical; peak < 0 dBFS at the
   worst case; RMS above a non-silence floor; a render at FURIA 0 PAREJA-
   equivalent (2 voices) confirms the bare canon path.

Add a `pianola/expected.json` (group/param counts, required substrings —
see `dev/template/expected.json`).

## Build stages (ship in this order; each independently shippable)

1. **The canon engine** — shell from the template, subject generator
   (ESTUDIO first), rational two-voice canon with APEX math, the piano
   voice (string + hammer + damper), roll canvas + convergence line, hash,
   TIMBRE + verbatim bridge + touch/demo, iOS/Media Session, offline WAV,
   gauntlet smoke. *Shippable as a two-voice tempo-canon machine.*
2. **The full law** — all seven CANON families (irrational, e:π, Canon X
   closed form), VOCES 3–4, BOOGIE + OSTINATO grammars, FURIA elaborations
   with the CPU cap, machine bed + tack morph, full gauntlet.
3. **Polish** — pre-roll/wheeze form edges, "on this music", reduced-motion
   roll map, final registry sync. Degrade path if the token budget bites:
   ship stages 1–2 well and log the rest in `pianola/THREADS.md`.

## Registration checklist (build PR)

- [ ] Claim the build in `STATUS.md` (Active work row + signature) at start;
      update at end — per `AGENTS.md`
- [ ] `pianola/index.html` — the machine, single file, zero deps
- [ ] Landing `index.html`: card (copy a recent card's shape; own `--bg`;
      `op. XXXII · MMXXVI`, provisional per `check.mjs --next`)
- [ ] `README.md`: catalogue row (house prose density)
- [ ] `HANDOFF.md`: file-table line (minimal diff)
- [ ] `officina/index.html`: `MACHINES` chip `['XXXII','pianola','PIANOLA']`
- [ ] `pianola/THREADS.md`: build record at top; **delete this GENESIS.md**
      and fold its outcome in
- [ ] `node dev/verify.mjs pianola` + `node dev/check.mjs` green; rebase
      onto `origin/main` before PR; re-verify; opus numeral flagged
      provisional
