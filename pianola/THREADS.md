# PIANOLA — threads

### 2026-07-29 · build session — PIANOLA shipped (op. XXXI provisional, stamped XXXII at merge)

Built the machine from `pianola/GENESIS.md`, which is now **deleted**; its
outcome is folded in here. All three of the brief's build stages shipped: the
canon engine, the full law (seven CANON families, VOCES 2–4, three MATERIA
grammars, FURIA with its density budget, the machine bed and the tack morph),
and the polish (pre-roll/wheeze form edges, "on this music", reduced-motion
roll map, registry sync). Numeral **XXXI** taken from `node dev/check.mjs
--next` and flagged provisional — the brief said XXXII, but SIKU is not built
yet and `check.mjs` fails on a gap, so XXXI is what was free. SIKU merged
first and took XXXI, so this PR was renumbered to **op. XXXII** — the
numeral the brief originally called for — while resolving the resulting
merge conflict against `main`.

**The one piece of arithmetic.** Each voice has a closed-form beat→seconds map
`T_i(b)`; APEX picks an anchor beat `b*` on a phrase head; `t_c = max_i
T_i(b*)`; every onset is `t_c + (T_i(b) − T_i(b*))`. Derived by subtraction
from the meeting instant, never accumulated. The voice with the largest
`T_i(b*)` starts at 0 and states the subject once across the whole piece; the
others are squeezed around `t_c`. One formulation covers rational, irrational
and Canon X alike — no special cases — and the enumeration measures the
convergence residual at exactly **0.00e+0 s** across 5 seeds × 7 canons × 3
materias × 5 apexes.

Where the build refined the brief (all deliberate, all verified):

- **Canon X's crossing IS the convergence.** The brief says so, but a rate ramp
  `r0→r1` over the subject crosses at the subject midpoint, which is not
  generally `t_c`. Made the two tempos `m^±(u−u*)` — log-symmetric about the
  *anchor* — so the tempo curves cross exactly where the voices meet, at any
  APEX. Onsets are the closed-form integral of that ramp; the reduced-motion
  ruler draws the two curves crossing on the convergence line.
- **The density budget lives in beat space, on the subject.** First cut rationed
  onsets per-voice against wall-clock density, which quietly broke the canon —
  each voice lost different ornaments and the voices stopped being the same
  music. The budget now thins the elaborated subject **once**, in beats, sized
  at the fastest voice and the fastest tempo the slider allows, so (a) every
  voice plays a byte-identical copy and (b) TEMPO stays a pure time-scaling of
  the solved schedule. Two passes: priority-first candidate selection, then an
  exact in-order sweep where a full window yields to a higher-priority arrival
  (the subject displaces its own ornament, never the reverse).
- **Octave folding, not clamping.** Voices are transposed by whole octaves;
  clamping to the 88 keys piled notes on the top key and broke the octave
  relation between voices. Folding keeps both the keyboard range and the canon.
- **TEMPO/FURIA re-vibe immediately, not at the next phrase.** The brief said
  next phrase. But TEMPO is a pure linear time-scale of the solved schedule and
  FURIA only adds/removes elaborations on an unmoved skeleton, so re-splicing
  from `ac.currentTime` is seamless *and* more correct than waiting; the piece
  keeps its musical position and the convergence keeps its place. CANON / VOCES
  / APEX / MATERIA / SEED regenerate and restart, as the brief intended — the
  schedule is one solved object.

**The voice, and a finding worth the whole repo's attention.** The brief asked
for per-note oscillator stacks with a polyphony cap. Built that first; it
sounded right and passed the model gauntlet, but failed two things badly:

1. *Renders were not byte-identical.* Bisected it to **Chromium's
   `OscillatorNode`** (1 float32 ULP between renders, reproducible with three
   fixed notes), and then, after switching to baked buffers, to a second and
   more general cause: **Chromium mixes a node's simultaneous input
   connections in an order that varies between renders.** Float addition is not
   associative, so *any* machine here that sums dozens of live voices into one
   bus cuts a WAV that differs in its last bit render to render. Worth a
   dedicated look across the catalogue — DIAMOND's whole-piece JS mix sidesteps
   it, a live polyphonic graph does not.
2. *A full-FURIA cut took 155 s.* An `OfflineAudioContext` pays per node per
   render quantum, so ~15 nodes a note over a 68 s piece was the cost, not the
   DSP.

Both fixed by moving to a **baked note kit**: each key is synthesized once per
pressing, at two velocity tiers, into a `Float32Array` (additive inharmonic
partials, two-stage bloom-and-tail on the fundamental, detuned bass unison,
hammer and action click folded in), played back at rate 1.0. Live playback
spawns one buffer source + one gain per note; the **cut sums the whole roll in
JS** and sends one buffer through the same master chain. Worst case went
**155 s → 3.9 s** and both renders are now bit-identical. `strike()` holds the
striking rules (cap, oldest-quietest steal, damper) over an abstract sink, so
the live path and the cut cannot drift apart. The kit is a function of TIMBRE
and pitch alone, never of the schedule — which is why change-while-playing
survived the rewrite, and why string/hammer edits land on the notes struck next.

**Verified.** `node dev/verify.mjs pianola` green (6 groups / 21 params,
`expected.json`); `node dev/check.mjs` green. Machine-specific gauntlet in
scratchpad, all clean: model enumeration **1972/1972** (voices are exact
rate-scaled copies; APEX 0/50/100 place `t_c`; X's crossing lands on `t_c`;
determinism; the density bound holds at exactly 14 onsets/200 ms; every pitch a
real key), and transport + render **34/34** (10 s at FURIA 95 / tempo 168 in
4:5, VECINOS and X; pause/resume; aliud; hash round-trip; `?factory` bypass;
► HEAR on all six groups; worst case −1.6 dBFS and byte-identical twice).

Open threads for a later pass:

- The kit bakes two velocity tiers. Real stepped-roll dynamics are four; a
  third/fourth tier costs memory (~13 MB a tier on a busy pressing) and bake
  time. Worth revisiting if the two-tier crossfade ever reads as a step.
- No stereo placement — voices are mono into the bus, width comes only from the
  room. Nancarrow had *two* pianos; panning the canon voices is tempting but
  would need the same treatment in both the live and mixed paths.
- BOOGIE is the densest grammar and hits the budget first at four voices; its
  turnaround runs are the first thing rationed away. Could earn a per-grammar
  budget weight.
- The Chromium summation-order finding above is a repo-wide item, not a PIANOLA
  one. Logged in the root `THREADS.md`.

Signed: Claude Code | Opus 5 | high

### 2026-07-28 · plan session — GENESIS brief for PIANOLA (Nancarrow's tempo canons)

Wrote `pianola/GENESIS.md`: design brief for op. XXXII (provisional), Conlon
Nancarrow's player-piano tempo canons run as a formal system. Claims the
concept + `pianola/` directory. No machine code. (Planned in the same session
as `siku/GENESIS.md` — two independent briefs, two independent builds.)

Key design calls, for the build session:

- **The law = the ratio and the meeting point.** CANON picks the tempo-ratio
  family (4:5 · 3:4:5 · 12:15:20 · VECINOS close-ratios · 2:√2 · e:π · X,
  the accel/decel crossing); APEX places the convergence point anywhere in
  the piece and the whole schedule is solved backward from that instant
  (onsets derived by subtraction from t_c, never accumulated — float
  discipline is a day-one gotcha). MATERIA (BOOGIE/ESTUDIO/OSTINATO) sets
  the subject grammar; FURIA rations how far past human hands.
- **12-ET on purpose** — the piano's own law, argued in the brief the same
  way AMADINDA argues 5-ET; one line in "on this music" owns it.
- **The voice**: additive inharmonic string (DIAMOND's technique family) +
  hammer thump with a TACK morph toward Nancarrow's metal-covered hammers +
  a quiet pneumatic machine bed (pump, paper hiss, wheezes) so it reads as
  a pianola, not a MIDI piano. CPU worst case is dozens of notes/sec:
  polyphony cap + partial thinning, verified headless.
- **Canvas centerpiece**: the roll is the score — scrolling punched roll,
  one color per voice, the convergence line drawn ahead of time so the eye
  anticipates the alignment. Roll layer drawn once per pressing.
- **Originality rule**: subjects are written in the *manner* of the
  grammars; no quoting of Nancarrow's actual Studies (same law as FRESH's
  lyrics).

Open questions left to the builder: exact partial counts / inharmonicity B
per register; piece-length policy per CANON (VECINOS earns the longest);
whether APEX nudge keys (a/A) survive UI review.
