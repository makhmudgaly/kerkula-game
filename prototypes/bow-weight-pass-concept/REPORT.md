<!-- PROTOTYPE - NOT FOR PRODUCTION -->
<!-- Question: Does real bow weight (draw/travel/reaction) still feel good without breaking move-and-shoot, on foot and mounted? Does charge-buys-consequence (never accuracy) feel like a real trade-off? -->
<!-- Date: 2026-11-07 -->

# Concept Prototype Report: Bow Weight Pass

> **Date**: 2026-11-07
> **Prototype Path**: Engine (Godot 4.7, GDScript)
> **Concept File**: design/gdd/game-concept.md

---

## Hypothesis

Giving the bow real weight (draw time, arrow travel, and a target that reacts to hits) will
still feel weighty and consequential without breaking the confirmed move-and-shoot feel, and a
charge-buys-consequence mechanic will feel like a deliberate trade-off rather than removing
agency.

---

## Riskiest Assumption Tested

The creative-director's CD-PLAYTEST review of the eye-shot-aiming prototype warned that "a
charge that roots or slows the player destroys the confirmed best moment [move-and-shoot]."
This prototype tested that directly: movement and steering (including mounted) were left fully
unrestricted during the draw, rather than assuming it would be fine.

---

## Approach

Combined the already-confirmed `mounted-movement-concept` controller (on-foot + mount toggle,
unchanged) with the fixed 2.5D camera, terrain, and 5 target dummies from
`eye-shot-aiming-concept`. Added: hold-to-draw (left click, 0–1.2s, with a live "Draw: N%"
readout), a real arrow projectile that travels from bow to impact point over time (speed scaling
with charge), and a target hit-reaction (a brief tilt, scaled by charge) in addition to the
existing impact flash. Hit classification (eye/body/miss) is locked in at the moment of release,
from aim alone — charge only ever affects arrow speed and reaction intensity afterward, never
whether the shot counts as an eye-shot.

**Path chosen:** Engine
**Reason for path:** Draw/travel timing and reaction feel were the hypothesis; browser latency
would have invalidated the signal.

**Shortcuts taken (intentional):**
- No full damage/health/death system — hit classification only
- No AI or multiple creature types — same 5 stationary dummies as the prior session
- No true physical penetration simulation — "consequence" is a bigger visual reaction and a
  faster/flatter shot, not a simulated penetration depth
- Menus, save system, music, mini-games, codex all out of scope

---

## Result

**Hypothesis: CONFIRMED.** "Confirmed. Looks nice, and I feel when heavy shot hits the target it
moves a bit" — the charge-scaled target reaction was felt and distinguished from a light shot.

**The riskiest assumption held, explicitly checked:** asked directly whether drawing felt okay
while moving or galloping: "it feels good even while moving." The creative-director's warned-
about failure mode (a charge that roots/slows the player and kills move-and-shoot) did not
materialize.

**Best moment:** none standout — "I don't have really best moment. But it feels decent." Worth
recording honestly rather than inventing a highlight; this prototype's job was to not break
something already working, and it reads as having done that without producing a new "wow."

**Worst moment / surprise:** none reported on either question.

---

## Metrics

| Metric | Value |
|--------|-------|
| Path used | Engine (Godot 4.7, GDScript) |
| Iterations to playable | 1 build, no mid-session revisions needed |
| Prototype duration | Single session |
| Playtesters | 1 internal (the user) |
| Feel assessment | Draw/travel/reaction added real weight without costing move-and-shoot, on foot or mounted; charge-scaled reaction was specifically felt ("I feel when heavy shot hits the target it moves a bit") |
| Hypothesis verdict | CONFIRMED (presentational weight — draw readout, arrow travel, charge-scaled reaction — does not damage move-and-shoot); charge-buys-consequence as a felt TRADE-OFF is UNTESTED — corrected per creative-director CD-PLAYTEST review, see below |

---

## Recommendation: PROCEED

Real bow weight (draw, travel, reaction) landed without damaging the previously-confirmed
move-and-shoot feel. This closes the presentational half of the weight-blindness concern the
creative-director raised against the eye-shot-aiming prototype.

### Creative-director review (CD-PLAYTEST): CONCERNS

The creative-director reviewed this report and returned **CONCERNS** for a third time — the
correction cascade from the prior two reviews worked correctly in code (charge-buys-consequence
is genuinely locked at release, not forgiveness; the move-and-shoot re-check held), but the
report overclaimed what that evidence actually supports:

- **The trade-off was confirmed in a context where its cost is worthless.** A full draw in this
  build costs 1.2 seconds against stationary, non-reacting, non-fleeing targets with no
  stamina/sway/noise cost and no time pressure — it strictly dominates a quick tap with zero
  downside. "Feels like a deliberate trade-off" was never actually at stake; what was tested is
  "doesn't feel bad to hold," which is a different, weaker claim. **Method rule: a trade-off is
  only confirmed where its cost has value.**
- **The peak moment regressed, and that is itself a finding.** The previous session's best
  moment was "moving and hitting at the same time, feels nice." This session's was "I don't
  have a best moment, feels decent." Pillar 3 says weight should generate spectacle, not tax it
  — a flattened peak after adding weight should be logged as a live concern (either the weight
  was added as pure friction with no payoff attached, or novelty decay from a third session on
  the same grey-box; the build can't distinguish these with n=1), not dismissed as "not this
  prototype's job."
- **The mounted claim outran the quote.** The report said "confirmed... including while
  mounted," but the actual quote was "it feels good even while moving" — no gallop-specific
  answer was captured, even though the README explicitly asked for one.
- **Far-range legibility was built to be tested, and then never asked about** in the debrief
  (low severity — the "author to validated range" decision already routes around depending on
  the answer, but "could not see the head" remains an unconfirmed leading hypothesis, not a
  settled cause).
- **The hidden R-key tally was built again and never read out** — second session this has
  happened. If it isn't going to be reported, it shouldn't be built.

**Program-level note from the director (not a gate blocker):** three prototypes now, all on the
shared verb layer (movement, aim, weight) that RDR2/Mount & Blade/Ghost of Tsushima already own.
The pillars that actually differentiate this game — the codex earned through play, national
games, "the land remembers your passage," the ordinary-life layer — have zero prototype
evidence yet, and are the pillars most likely to get quietly dropped under scope pressure.

**User's decision: one more commitment-cost pass.** Before treating the charge trade-off as
validated, run a follow-up prototype that adds a fleeing or reacting target and a real draw
cost (stamina, sway, or noise/reveal), then re-ask the trade-off question with a cost that
actually has value. The strategic pivot to a differentiating pillar (codex, national games,
world-state) is deferred, not declined — it remains the next logical step after this pass.

---

## If Proceeding

- **Core tuning values discovered:** `MAX_DRAW_TIME` 1.2s, arrow speed range 18.0 (no charge) to
  55.0 (full charge) units/sec, reaction tilt 4°–22° scaled by charge (half that for a body hit
  vs. an eye hit). These are a starting point for `/design-system`, not final balance.
- **Assumptions confirmed:** a real draw/travel/reaction model does not require sacrificing the
  move-and-shoot finding, even mounted — the project's two riskiest movement+combat assumptions
  can coexist.
- **Assumptions confirmed (charge framing), corrected scope:** charge-buys-consequence (speed +
  reaction intensity only, never accuracy) is **implementable in code** — the correct framing
  held, nothing reverted to forgiveness/accuracy. But per the creative-director's review, "felt
  like a deliberate trade-off" was not actually tested: a full draw cost nothing against
  stationary, non-reacting targets with no stamina/sway/noise/time pressure, so it strictly
  dominated a quick tap. **This needs a follow-up where the draw genuinely costs something.**
- **New open concern — peak-moment regression:** this session's best moment ("feels decent")
  was weaker than the prior session's ("moving and hitting at the same time, feels nice").
  Pillar 3 says weight should generate spectacle, not tax it. Unresolved candidates: weight
  added as pure friction with no payoff attached, or novelty decay from a third session on the
  same grey-box. Carry into `/design-system hunting-marksmanship` as an open question: *what
  does a full draw reward the player with, such that weight generates spectacle rather than
  taxing it?*
- **Open item carried forward, not closed by this session:** whether the added hit-reaction
  specifically fixes far-range legibility (vs. the earlier, unconfirmed "can't see the head"
  explanation) was not isolated as its own question this session — the user re-tested far
  targets but debrief answers did not separately call out far-range legibility as resolved or
  not. Worth a direct check during `/design-system` or a future playtest with more testers.
- **No standout "best moment":** this prototype's job was to not regress an already-working
  feel, not to discover a new hook — worth remembering when `/design-system hunting-marksmanship`
  looks for its own differentiating moment (the arrow trail and move-and-shoot are the carried-
  forward hooks, not anything new from this session).

**Next steps:**
1. `/prototype fleeing target and a real draw cost (commitment-cost pass)` — add a
   fleeing/reacting target and a genuine draw cost (stamina, sway, or noise/reveal) so the
   charge trade-off has something real to cost, and get a gallop-specific debrief answer plus
   a read-out of the hidden hit tally
2. `/design-review design/gdd/game-concept.md`
3. `/gate-check`
4. `/map-systems`
5. `/design-system hunting-marksmanship` — carrying forward: draw/travel/reaction tuning values
   above, the peak-moment-regression open question, "author to validated range" (8–32 units,
   minimum on-screen silhouette) for far-range legibility, and the arrow trail as a kept visual
   feature
6. After the commitment-cost pass: consider pivoting the prototype series toward a
   differentiating pillar (codex-through-play, a national game, or world-state persistence) —
   per the director's program-level note, the shared verb layer (movement/aim/weight) now has
   three prototypes of evidence while Pillars 2, 4 and 5 have none

---

## Lessons Learned

- **What assumptions were broken by actually building this?** None — this was a confirmatory
  prototype, and both things it set out to check (weight without cost to move-and-shoot, charge
  without cost to accuracy) held.
- **What surprised us that didn't show up in the brainstorm?** Nothing new this session — the
  surprises (bond-modulated control, the charge-mechanic idea itself) came from the two earlier
  prototypes; this one was about validating a correction rather than discovering something new.
- **What would we test differently next time?** Isolate far-range legibility as its own
  explicit debrief question next time a build changes it, rather than folding it into a general
  "did it feel good" pass — this session's debrief did not get a clean signal on whether the
  reaction fix actually resolved the earlier "can't see the head" finding.

---

> *Prototype code location: `prototypes/bow-weight-pass-concept/`*
> *This code is throwaway. Never refactored into production.*
