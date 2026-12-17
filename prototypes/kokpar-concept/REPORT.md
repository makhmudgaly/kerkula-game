<!-- PROTOTYPE - NOT FOR PRODUCTION -->
<!-- Question: Can a hand-rolled steering AI on the weighty mounted-movement model produce a believable kokpar team contest? -->
<!-- Date: 2026-11-10 -->

# Concept Prototype Report: Kokpar

> **Date**: 2026-11-10
> **Prototype Path**: Engine (Godot 4.7, GDScript)
> **Concept File**: design/gdd/game-concept.md

> **Rules note:** this build's rules started as unverified stand-ins and were partially
> corrected mid-session against the real **World Kokpar Association "Rules of the Sport of
> Kokpar"** (supplied by the user as `RULES-OF-THE-SPORT-OF-KOKPAR-1.pdf`). Team size (4v4)
> now matches the source; pitch/goal scale, scoring semantics, the Zhekpe-Zhek restart, and
> passing are still simplified or unsourced — see `README.md` "Known gaps" for the full,
> cited list. This report's findings are about AI steering behaviour on a heavy horse, not
> about whether the match plays like authentic kokpar.

---

## Hypothesis

A hand-rolled steering AI (chase the loose carcass, pursue the carrier, escort a teammate,
keep apart from the crowd) driving the same validated mounted-movement model produces a
believable team contest. Shown by behaviour: in a headless AI-vs-AI soak both teams score,
possession changes hands regularly, and there are no long stalemates, permanent pile-ups or
stuck riders; and a human can read who has the carcass and what to do, and contribute (grab
or pull it) within a couple of minutes.

---

## Riskiest Assumption Tested

The validated horse is deliberately weighty — slow to turn at speed. The technical-director
warned that steering AI tuned for nimble agents tends to overshoot a loose carcass, orbit
without committing, or all converge into one jammed pile, and that navigation avoidance alone
would not produce possession-contest behaviour. Tested directly by running the identical team
AI in two steering modes — **naive** (seek at full speed, ignores turn radius) and
**turn-aware** (speed-limits to what the turn radius allows, brakes, matches speed on
arrival) — and measuring the difference.

---

## Approach

A pure-GDScript simulation (`kokpar_sim.gd`, no scene nodes) reusing the mounted-movement
model's horse constants verbatim, a hand-rolled team AI (`kokpar_ai.gd`: role assignment —
chase/support/defend, escort/screen, pull/defend — plus seek/arrive/separation steering), a
headless self-test + soak runner (`soak.gd`), and a playable 3D build (`main.gd`) with a
minimap and, after two live redesigns, a mash-to-fill pull/brace contest.

**Path chosen:** Engine
**Reason for path:** both halves of the hypothesis — AI-vs-AI behaviour at scale, and whether
a human can read a multi-rider scrum under the real engine's physics and camera — needed the
real thing; the AI half also ran headless and fast-forwarded with no human required at all.

**Shortcuts taken (intentional):** no art/audio/menus, no fouls or penalty area, no roster or
substitutions, difficulty levels, a physics carcass, or codex hookup. Pitch and goal circles
are scaled down from the real dimensions (tuned for the AI comparison, not to spec). Scoring
is "carry into the circle" rather than the real "place it fully inside the circle."

**Pre-tester verification:**
- Self-test (`-- --selftest`): horse acceleration/top-speed/brake parity with the validated
  mounted-movement controller, pickup, lone-puller success, two-escort defence, teammate
  cannot pull, scoring for both teams, own-kazan does not score, the human-only
  `pull_weight`/`brace_bonus` wiring (two dedicated assertions), determinism, and
  bounds/speed/carcass invariants checked every tick across full AI-vs-AI matches in both
  steering modes. **0 failures**, reconfirmed after every change this session.
- Soak (`-- --soak N`): 20-30 match batches per steering mode, aggregating goals, pickups,
  pulls, possession changes, longest loose/possession/pile-up stretches, stuck-rider events,
  wall hits, and AI cost per tick.
- Visual, by eye: rendered frames (`--write-movie`) before any play, plus two further
  targeted checks (`--demo-meter`, `--demo-log`) added specifically to visually verify the
  two UI iterations headlessly, since neither can be driven by real OS key input in that mode.

---

## Result

**Soak (4v4, 20 matches × 180s per mode — see `soak-results.txt`):** no stuck riders, no
pile-up over ~2.2s, carcass never loose for more than 1.8s, both teams scored in nearly every
match — **at this prototype's shrunk pitch/goal scale** (see CD review below: the real
rulebook's Zhekpe-Zhek restart procedure exists specifically because stalemates DO happen at
real scale, so this is validated at prototype scale, not spec). The weight *did* hurt naive
steering, but differently than predicted: naive pullers overshoot and were in actual pull
range only **27%** of their chase time (vs **57%** turn-aware), so naive matches became
runaway carries (**~17.8 total goals/match, a goal every ~10s**; 14.2 pulls/match) rather than
jammed piles, while turn-aware genuinely contested more (**~7.2 total goals/match, ~25s/goal**,
**36.8 pulls/match** — 2.6× the pulls, but also 45 possession changes/match, worth checking
against "believable" rather than "ping-pong"). AI cost averaged ~60-66 µs/tick but **peaked at
936 µs** (turn-aware) — the average alone understates the worst case. *(Corrected 2026-11-10
after the CD review — the original version of this report misread the per-team goal numbers
as a combined range and understated the naive runaway rate by about 2x.)*

**Two sim bugs found and fixed via the soak**, both of which initially looked like "the AI
can't handle the weight" and were not: a per-tick (not per-second) collision drag that pinned
carriers near 2 m/s, and an uncapped avoidance push that cancelled a carrier's goal direction
and braked it to a stop.

**Designer playtest (three passes), instrumented via a hidden behaviour log:**
- **Pass 1** surfaced that the pull/brace mechanic (a marker oscillating across a bar, held
  inside a zone) was unreadable: *"not very good... not intuitive, do I need to hold when I
  see the scale, or do I need to press something... right now it just shows white line in
  between zones."* The designer also asked whether real kokpar supports passing to a
  teammate — the supplied rulebook was checked in full (19 pages) and does not codify a
  distinct pass action, only carrying restrictions and contact fouls; this is noted as
  general knowledge, not sourced from the document.
- Given a choice between adding a pass action or redesigning the contest mechanic, the
  designer chose to redesign the contest: **mash SPACE/E repeatedly** (not hold) to fill a
  power bar that decays if you stop, next to a second bar showing the real tug-of-war
  progress. This only ever changes the human rider's `pull_weight`/`brace_bonus` — AI riders
  always use the flat baseline, confirmed unaffected by two new self-test assertions.
- **Pass 2** confirmed the redesign: *"mashing feels much clearer now... fight for carcase
  feel real, now I know what I should do to win the fight."*
- **Worst moment, both passes:** the controls — specifically, *"I am a lot slower than any
  bot."* Checked against the code: no hard speed-cap difference exists between human and AI
  riders (identical constants). The likely explanation is that AI steering is computed
  optimally every tick with zero hesitation, while the human is reacting, correcting heading
  under the deliberately weighty turn model, and now also mashing a button — all of which
  cost real speed. Human-vs-AI average speed logging was added so this is checkable with real
  numbers on a future play pass, not left as an inference.
- **Surprise (the one genuinely unexpected finding):** not a mechanic, a UI bug — the
  behaviour-log panel only covered its own auto-sized text box, so the match-result screen
  and the 3D world stayed simultaneously visible and readable behind it: *"that there
  [were] multiple views."* Fixed: the panel is now a full-screen, near-opaque overlay, and
  the match now pauses while it is open.

---

## Metrics

| Metric | Value |
|--------|-------|
| Path used | Engine (Godot 4.7, GDScript) |
| Iterations to playable | 1 build + 2 live mechanic redesigns (pull/brace contest v1→v2) + 1 live UI bug fix (log panel), all with self-test/soak reconfirmation |
| Prototype duration | Single session, 2026-11-10 |
| Playtesters | 1 (designer, self-report, n=1) — no external/naive tester this round |
| Instrumented behaviour | Soak: 20-30 matches/mode, 0 stalls/pile-ups/stuck riders either mode; pull-range contact 27% naive vs 57% turn-aware; 2.6× more pulls turn-aware. Hidden log tracks human pickups/pulls/carry time/first-contribution time/speed vs AI speed, written to disk every event |
| AI cost (GDScript) | ~60-66 µs/physics tick for both teams combined (4v4) |
| Hypothesis verdict | **Split per CD review.** AI half: CONFIRMED at prototype pitch/goal scale — no pile-ups/stuck riders in either mode, naive-vs-turn-aware contact-rate gap (27% vs 57%) is real and measured. Human half: PROVISIONAL — n=1, designer, sentiment-based ("mashing feels much clearer"); the collected log data (pickups, `first_contribution_s`, carry time, speed-vs-AI) was never actually read out against the "contribute within a couple of minutes" criterion, and no naive external tester was run this round. |

---

## Recommendation: PROCEED

The riskiest assumption — that weighty movement breaks simple steering AI — held in a
specific, falsifiable, measured way (naive steering really does fail to contest, 27% vs 57%
in-range time) rather than the predicted way (no pile-ups or stuck riders occurred in either
mode). The human half of the hypothesis required two rounds of live iteration to actually
hold — the first contest mechanic was rejected outright — and now reads as legible in the
player's own words, though the CD review correctly notes that claim is sentiment-based, not
read out against the log data that was already collected. PROCEED stands, with the
corrections below as required conditions on what gets carried into `/design-system kokpar`.

### Creative-director review (CD-PLAYTEST): CONCERNS

The director accepted the AI half of the hypothesis on its own terms — the naive-vs-turn-aware
comparison was a real test, not just a demo, and two sim bugs were caught before anyone
blamed the AI, which is the right discipline. It raised concerns everywhere the report built
on top of that result. Full review on file; summary of findings and required corrections:

**What the evidence actually supports:**
- The AI comparison: CONFIRMED, at this prototype's pitch/goal scale (see correction 3).
- The human half: overclaimed. It rests on "mashing feels clearer," not on the
  `first_contribution_s`/pickups/pulls/carry-time log data this build already collects, and
  on n=1 (the designer, who also drove the redesign being judged).
- This report's own soak numbers were misread (now corrected above) — a factual error, not a
  judgment call, caught by the director re-deriving the rate from `soak-results.txt`.

**Pillar drift, specifically:**
- **The mash contest risks Pillar 1 and the MDA ranking (Challenge ranks 6th of 7).**
  Gating pull/brace *strength* by tap rate makes contest outcome a function of finger speed,
  not Kerqula's earned bond/growth stage — the same rule already set in the eye-shot review
  ("a charge may not buy accuracy"). The legibility lesson (v1's unreadable meter failing)
  is real and should be kept; "mash" specifically should not.
- **"Slower than bots" is an agency question, not a speed-parity one.** Candidate fixes must
  include AI fallibility (reaction delay, imperfect commitment), not only human-side assists —
  otherwise this becomes a parity race rather than a test of whether the player has meaningful
  agency in the scrum.
- **A refinement to the cross-session "witness" thread:** this prototype's peak moment came
  from the *opponent resisting* (agency from the other party), not from the *world
  acknowledging* the player, which is what Pillar 2/4's moments had in common before. Kokpar
  validated the resistance half of that thread and has zero of the acknowledgment half (no
  aul, no storyteller reaction to a win) — flagged as a real gap, not yet a failure.
- **Pillar 5 (moderate risk):** kokpar read here as a standalone contest mode. It needs an
  explicit place in the communal/festival rhythm, not a bolt-on sport minigame.

**On the tutorial requirement:** rescoped from "validated, carry forward" to "requested by
one player, not tested" — and split from togyzkumalak's *rules-teaching* need into kokpar's
distinct *control-literacy* need, since merging them risks a generic framework that serves
neither (the same "teaching crowds out play" failure mode codex-through-play and togyzkumalak
already found once each).

**On the real rules:** the WKA source is already in hand and cited (stronger position than
togyzkumalak had at this stage) — the gap isn't sourcing, it's protection. Placement scoring
(Art. 10.4) and the Zhekpe-Zhek restart (Art. 10.1) should move from "known gap, open" to
"protected requirement," matching how togyzkumalak's 9-stone count was protected rather than
treated as a tuning knob.

**The open question only the user could answer:** modern WKA rules (sourced, 4v4 already
matches) vs. a looser traditional/festival form that may better fit the epic-era setting —
unverified which the story's period actually calls for.

**User's decision:** Accept with noted concerns. PROCEED stands; all corrections below are
recorded as required conditions for `/design-system kokpar`, not re-litigated now. On the
kokpar-form question: **defer until sourced** — narrative-director researches
traditional/festival forms before `/design-system kokpar` begins; this prototype's protected-
structure findings apply to whichever form is ultimately chosen.

### Required corrections (from the CD review, carried into "If Proceeding" below)

1. Soak readout corrected (done, see "Result" above): total goals/match, not per-team range;
   `puller_contact_ticks` labelled as a post-hoc metric; 936µs peak reported alongside the
   66µs average.
2. Hypothesis verdict split (done, see "Metrics" above): AI half CONFIRMED at prototype
   scale, human half PROVISIONAL.
3. Re-soak the turn-aware AI at real pitch/goal scale (220m x 70m, 3m placed-inside circles)
   before treating "no stalemates" as validated rather than scale-dependent. If stalemates
   appear at real scale, that is the Zhekpe-Zhek design input, not a prototype failure.
4. Strike "mash contest as the validated active-input shape" from "If Proceeding." Replace
   with: active/legible input for contested possession is validated; pull/brace *magnitude*
   must come from Kerqula's bond/growth stage and positioning, never from input rate; any
   repeated-tap input needs a non-repetitive accessibility alternative.
5. Reframe "slower than bots" as an agency question for `/design-system`: measure the real
   gap first (logging already added), and require AI fallibility as a candidate fix alongside
   any human-side assist. Acceptance test: the player is never structurally the weakest rider
   on the field purely from the weight model.
6. Rescope the tutorial requirement: control-literacy for contact riding (kokpar-specific),
   distinct from togyzkumalak's rules-teaching need — not one shared framework yet, and
   "requested," not "validated." First-line answer is in-mechanic feedback (mash v2 already
   showed this works); any further teaching must be in-fiction, short, skippable.
7. Protect kokpar's defining structure for `/design-system kokpar`: placement-inside-circle
   scoring (Art. 10.4) and the Zhekpe-Zhek restart (Art. 10.1) are protected requirements, not
   tuning knobs. Pitch/goal scale may be adapted, but as an explicit documented decision, not
   an inherited prototype shortcut. Fix terminology to one sourced name per element (kazan,
   not "Mare circle," unless the chosen kokpar-form decision says otherwise).
8. Which-kokpar decision: **RESOLVED 2026-11-28.** The narrative-director researched
   traditional vs. modern kokpar (WebSearch, no files written, findings relayed to the user).
   Key finding: modern WKA codification is itself recent (Kazakh federation rules ~1966,
   this project's WKA document only formalized 2017-2019) — a federation sport apparatus
   (drone VAR, written protests, insurance paperwork) with no pre-modern equivalent found in
   any source. Sourced, Kazakh-specific: games including kokpar were played at a **toi**
   (communal wedding/feast) alongside baige and kures (e-history.kz); pre-codification team
   sizes were loose and variable, no single traditional number is sourced. NOT found despite
   searching: a named, distinct "traditional Kazakh kokpar" ruleset (the only clean analogy,
   Afghan buzkashi's tūdabarāy/qarajāy split, is a different country/era and not safe to
   transplant), any dispute-resolution convention, or reliable sourcing for a claimed
   historical scoring difference (flagged unreliable, not used).
   **Direction adopted: a hybrid.** Keep the two sourced, already-validated mechanics from
   this prototype (placement-inside scoring, the Zhekpe-Zhek stalemate restart — unchanged
   from correction 7's protection). Strip everything distinctively *federation* rather than
   *game* (referee committees, cards, VAR, precise pipe-marked field geometry, written
   protests). Loosen team size from the fixed 4v4 roster system. Frame it explicitly as a
   toi event with the aul as spectator/witness, not a stadium crowd — this directly answers
   correction 9's "needs a place in the festival rhythm" gap with the one claim in the
   research that has a solid Kazakh-specific citation. Team size and any dispute-resolution
   beat are to be drafted as explicitly **stylized for this fiction, not historically
   documented**, not presented as researched fact.
   **Still needs a native-speaker/cultural consultant before ship** (gate, not blocker, same
   as togyzkumalak's precedent): whether a "traditional Kazakh kokpar" is a meaningful
   historical category at all; a non-fabricated team size; whether any elder/dispute beat is
   culturally plausible; and terminology (salym/serke/kazan/toi) in a correct pre-modern
   register rather than borrowed uncritically from the modern federation document.
9. Require a witness and a place in the life rhythm in the kokpar design: placed in a
   communal/festival moment (not a standalone mode), with an in-world acknowledgment of the
   outcome (aul reaction, storyteller beat, and/or codex entry). This prototype validated only
   the resistance half of the witness thread, not the acknowledgment half.

---

## If Proceeding

**Superseded by the CD-PLAYTEST review above where noted** — this section reflects the
corrected, post-review constraints, not the prototype's original framing.

- **Core finding for `/design-system`, confirmed at prototype pitch/goal scale (re-soak at
  real scale is correction 3, required before treating this as spec-validated):** a
  hand-rolled role-based steering AI (not generic navigation/avoidance) produces a measurably
  more contested scrum under turn-aware steering than naive (57% vs 27% in-range time, 2.6x
  the pulls) with trivial per-tick cost (~66us avg, 936us peak). Turn-aware steering (speed
  capped to turn radius, braking, arrive behaviour) is required — naive seek steering
  measurably fails to contest.
- **Required design constraint for `/design-system kokpar` (CORRECTED — mash specifically
  rejected, not carried forward):** a contested-possession action needs an active, legible
  player input with its own visible feedback — that part is validated (a passive hold, and an
  unexplained oscillating meter, were both rejected live before a visible fill-bar worked).
  But pull/brace **magnitude must come from Kerqula's bond/growth stage and positioning, never
  from input rate** — a mash contest makes earned capability a function of finger speed,
  which is Pillar 1 / MDA-Challenge drift. Any repeated-tap input also needs a non-repetitive
  accessibility alternative regardless.
- **Required for `/ux-design`, RESCOPED (not "validated, carry forward" — "requested by one
  player, not tested"):** kokpar needs *control-literacy* teaching (how to engage/brace under
  contact riding), which is a different need from togyzkumalak's *rules-teaching* — do not
  design one shared tutorial framework for both before `/map-systems` shows how many systems
  actually need it. First-line answer is in-mechanic feedback, which the mash-v2 iteration
  already showed works; any further teaching must be in-fiction, short, and skippable (the
  anti-pillar "NOT an educational product" applies directly here).
- **Reframed per CD review:** "slower than the bots" is an agency question, not a speed-parity
  one — candidate fixes must include AI fallibility (reaction delay, imperfect commitment),
  not only human-side assists. Acceptance test for `/design-system`: the player must never be
  structurally the weakest rider on the field purely from the weight model. Logging was added
  (`human_speed_sum`/`ai_speed_sum` in `main.gd`) to measure the real gap first.
- **Protected requirements from the WKA rulebook (CORRECTED — moved from "known gap" to
  protected, matching how togyzkumalak's 9-stone count was protected):** real scoring requires
  placing the serke fully inside a 3m circle, not just carrying it in (Art. 10.4); the
  Zhekpe-Zhek restart procedure for when nobody can lift the carcass (Art. 10.1). Pitch/goal
  scale may still be adapted, but as an explicit documented decision. See `README.md` "Known
  gaps" for the complete, cited list.
- **New requirement from the CD review — witness and place in the life rhythm:** kokpar must
  be placed in a communal/festival moment (not a standalone contest mode), with an in-world
  acknowledgment of the outcome (aul reaction, storyteller beat, and/or codex entry). This
  prototype validated only the "opponent resists you" half of the project's recurring witness
  thread, not the "world acknowledges you" half.
- **RESOLVED (was deferred) — which form of kokpar to build toward:** hybrid — sourced
  mechanics kept (placement scoring, Zhekpe-Zhek restart), federation apparatus stripped,
  framed as a toi event, team size loosened and explicitly labeled stylized not historical.
  See correction 8 above for the full research summary and reasoning. Consultant
  verification is a pre-ship gate, not a pre-design one.
- **Open, unsourced design question:** whether to add an explicit pass-to-teammate action.
  The supplied rulebook does not codify one; general knowledge says it's a real tactic. Worth
  a dedicated small prototype if the team wants it tested rather than assumed.

**Next steps:**
1. Narrative-director sources traditional/festival kokpar forms (deferred which-kokpar
   decision above)
2. `/design-review design/gdd/game-concept.md`
3. `/gate-check`
4. `/map-systems`
5. `/design-system kokpar` — carrying forward the corrected constraints above: turn-aware
   role-based steering as the validated AI approach (re-soak at real scale first), active/
   legible-but-bond-gated input as the validated contest shape (not mash), control-literacy
   teaching as its own scoped need, protected real-rule structure, and the witness/life-rhythm
   requirement
6. The remaining national games (asyk atu, baige) are still untested, lower priority now that
   two (togyzkumalak, kokpar) have real evidence

---

## Lessons Learned

- **What assumptions were broken by actually building this?** The predicted failure mode for
  naive steering (pile-ups, overshoot chaos) didn't happen — the soak's invariant checks
  never found a stuck rider or a long pile-up in either mode. The actual failure mode (low
  pull-range contact time, runaway scoring) was only visible through the `puller_contact_ticks`
  metric added specifically to measure it — a metric that didn't exist in the original plan
  and was added mid-session once the first soak numbers looked surprising.
- **What surprised us that didn't show up in the brainstorm?** Both live redesigns this
  session were about the contest *input scheme*, not the AI or the physics — the riskiest
  assumption (weighty movement vs. steering AI) held fine on the first build; what actually
  needed two rounds of iteration was giving the human player a legible way to participate in
  a mechanic the AI already handled correctly.
- **What would we test differently next time?** Get a naive external tester this round, not
  just the designer — the controls/speed-perception question in particular would benefit from
  a second, unbiased data point, and the project's own standing lesson (sentiment is weaker
  evidence than instrumented behaviour) applies here too: the "slower than bots" claim is
  still an inference from code reading, not a measured number, even though the logging now
  exists to measure it.

---

> *Prototype code location: `prototypes/kokpar-concept/`*
> *This code is throwaway. Never refactored into production.*
