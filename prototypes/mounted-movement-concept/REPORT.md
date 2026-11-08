<!-- PROTOTYPE - NOT FOR PRODUCTION -->
<!-- Question: Does mounted movement feel weighty/grounded rather than floaty? -->
<!-- Date: 2026-11-07 -->

# Concept Prototype Report: Mounted Movement

> **Date**: 2026-11-07
> **Prototype Path**: Engine (Godot 4.7, GDScript)
> **Concept File**: design/gdd/game-concept.md

---

## Hypothesis

If the player rides Kerqula and lines up an eye-shot while hunting on foot or mounted,
movement and aiming will feel grounded and weighty rather than floaty or arcade-light — we'll
know this is true if testers can consistently distinguish a clean eye-shot from a graze by
feel/feedback alone, and describe the horse's turning/stopping as having real momentum, within
a 10–15 minute session.

This prototype narrowed to the riskiest slice only: **mounted locomotion itself** (hunting/aiming
was explicitly out of scope).

---

## Riskiest Assumption Tested

The technical-director's feasibility review flagged mounted movement feel as the single
highest-iteration risk in the whole concept — "if this does not feel right, nothing else in the
game matters." This prototype tested exactly that, in isolation, before any other system work.

---

## Approach

Built a minimal `CharacterBody3D` controller on grey-box terrain (flat ground, 2 ramps, 4
obstacle boxes), with a toggle between on-foot and mounted movement profiles. Iterated through
3 control-scheme revisions in one session based on direct playtest feedback.

**Path chosen:** Engine
**Reason for path:** Feel was the hypothesis; browser latency would have invalidated any signal
about momentum/weight.

**Shortcuts taken (intentional):**
- Entire scene built procedurally in `_ready()` — no hand-authored `.tscn` resources beyond a
  one-line scaffold
- Primitive capsule meshes only (blue = on foot, brown = mounted), no real art or animation
- No hunting/aiming, mini-games, codex, growth stages, save system, menus, or combat
- Debug on-screen text (speed, turn rate, mode) — not polish, directly supports feel-testing

---

## Result

Three iterations, each driven by specific playtester feedback:

1. **Free 3rd-person camera + tank/vehicle controls (throttle + steer).** Playtester: "it feels
   fine" — but this build also surfaced an unconfirmed assumption: the game had been designed
   around a full free-camera 3D presentation that was never actually confirmed with the user.
   Corrected to 2.5D with a fixed, non-rotating isometric-style camera (Hades/Octopath Traveler
   reference) before continuing.
2. **Fixed camera + tank/vehicle controls.** Playtester: "I feel the weight, but I don't like the
   controls, it goes forward only with W... I feel like controls would feel better if character
   moves where I press similar to classic 2D games." Rebuilt to absolute-direction input: the
   horse turns to face wherever the player points, but the turn is rate-limited by speed (slow
   at a gallop, near-instant at a trot/standstill) — preserving weight without tank steering.
3. **Direct-direction controls, no brake handling.** Playtester identified a real control gap:
   "if I am accelerated how do I stop... when I go straight full speed, and press S it tries to
   turn backwards with the same speed. What is industry practice here?" Added brake detection:
   input more than 100° opposed to current facing, while still moving, decelerates hard without
   turning (reins), rather than spinning to face backward. Turning/reversing resumes once speed
   drops near zero.

Final playtester assessment: "Mounted movement felt weighty and responsive once braking was
fixed." On-foot control was reported as feeling "perfect" and "instant" throughout, giving a
clear contrast baseline against the mounted weight.

**Direct quotes on the final build:**
- "good"
- "gallop turning felt heavy, foot control felt instant"
- "On foot feels perfect"

---

## Metrics

| Metric | Value |
|--------|-------|
| Path used | Engine (Godot 4.7, GDScript) |
| Iterations to playable | 3 control-scheme revisions + 1 unrelated camera/presentation correction |
| Prototype duration | Single session |
| Playtesters | 1 internal (the user) |
| Feel assessment | Mounted: weighty, turn rate visibly tightens at low speed / widens at a gallop, braking reads as "reining in," not a snap-turn. On foot: instant, used successfully as the contrast baseline. |
| Hypothesis verdict | CONFIRMED (mounted locomotion only); eye-shot feedback legibility UNTESTED — corrected per creative-director CD-PLAYTEST review, see below |

---

## Recommendation: PROCEED

Mounted movement reads as genuinely weighty and distinct from on-foot movement once the braking
behavior was added — the playtester's own words were "felt weighty and responsive once braking
was fixed," confirming the hypothesis this prototype was built to test. The riskiest assumption
in the whole concept (per the technical-director's review) held up. Hunting/aiming remains
untested and should be prototyped separately before being treated as validated.

### Creative-director review (CD-PLAYTEST): CONCERNS

The creative-director reviewed this report against the game's pillars and returned **CONCERNS**
— the PROCEED recommendation itself was not rejected, but it flagged real pillar-drift risk this
report's framing did not surface on its own:

- **Two-tier feel (the primary concern).** On-foot reads as "instant/perfect," mounted reads as
  "heavy." Pillar 3 ("Weight delivers the spectacle") says *every* action should feel physical,
  including the on-foot hunting/herding verbs Pillar 5 ("the ordinary never leaves") depends on
  as a baseline. An arcade-light ordinary layer under a weighty mythic layer is exactly the
  "two stitched-together games" seam the shared-verb-layer mechanic (Core Mechanic 2) exists to
  prevent.
- **Hypothesis overclaim.** The original Metrics line read "CONFIRMED" without noting that
  eye-shot feedback legibility — the other half of the stated hypothesis — was never tested.
  Corrected above.
- **Camera-dependent risk for the untested half.** Eye-shot aiming under the new fixed 2.5D
  camera is a materially different problem than under a free camera (depth judgment along the
  camera axis). This should be its own prototype hypothesis, not inherited validation.
- **Bond→control needs a guardrail.** The user's bond-modulates-control idea is strong Pillar 1
  material, but scaling input *responsiveness* down at low bond will read to players as broken
  controls, not an earned bond. Recommends **capability, not responsiveness**: low bond = wider
  turn radius, no brake authority, fewer gaits — input latency/animation responsiveness stay
  constant throughout (RDR2 and Shadow of the Colossus precedent).
- **Evidence weight.** n=1, and the tester is also the designer — Pillar 3 is *de-risked*, not
  *proven*, until an outside tester rides it.

**User's decision: "Weight floor + capability bond."** Both constraints below are accepted and
carried forward as explicit design requirements, not just notes:
1. **On-foot weight floor** — on-foot movement must get an explicit acceleration ramp and turn
   settle (lighter than mounted, never zero/instant) before the on-foot controller leaves
   grey-box. Cheap now; expensive to re-feel later.
2. **Bond is capability, not responsiveness** — Kerqula's bond/growth level must gate turn
   radius, brake authority, and gait availability, never raw input latency or animation
   responsiveness. Each bond-driven change should be visually legible (gait, posture, carriage),
   per Pillar 1's own art test.

---

## If Proceeding

- **Core tuning values discovered:**
  - Horse: max speed 14.0, accel 6.0, passive decel 3.0, **active brake decel 10.0** (new —
    not in the original plan), turn rate 1.0 (at speed) to 4.0 (near-stop) rad/s
  - Foot: max speed 5.0, accel/decel 20.0, turn rate 6.0 rad/s (effectively instant,
    confirmed as the right contrast baseline)
  - Brake trigger threshold: input opposed to current facing by more than 100°, while speed is
    above ~0.1 — below this angle, input is steering, not braking
- **Assumptions confirmed:** Momentum-based weight (slow accel/decel vs. foot) does produce a
  felt difference testers can articulate without prompting.
- **Assumptions disproved:** The game-concept.md's "free 3rd-person 3D" art style assumption —
  this was never actually confirmed with the user and was corrected to 2.5D (fixed/constrained
  camera) during this session. Tank/vehicle-style steering (throttle + separate steer) was also
  assumed to be the natural control scheme for a mount; the user strongly preferred absolute
  direct-direction input instead, closer to classic top-down games.
- **Emergent mechanics — new design hook, not yet in any GDD:** The user explicitly connected
  control difficulty to the bond/growth system: *"I guess that would depend on the bond between
  character and horse. The better the bond the better the control... we need to make sure that
  when bond increases, control gets even more easier."* Per the creative-director's review
  above, this must be specced as **capability** (turn radius, brake authority, gaits) and never
  as raw input responsiveness. **This should be captured explicitly as a tuning knob when
  `/design-system` covers the companion-growth system — it was not in the original pillar's
  design test and is a genuine addition.**
- **New design constraint — on-foot weight floor:** per the creative-director's review, on-foot
  movement needs an explicit (if lighter than mounted) acceleration ramp and turn settle before
  the on-foot controller leaves grey-box, so the shared verb layer (Core Mechanic 2) does not
  develop a feel-seam between the ordinary and mythic registers.
- **Brake-as-feature:** what started as a reported control bug (no way to stop) resolved into
  something the user described as "a nice mechanic" in its own right — reining in a horse at
  speed. Worth keeping as designed behavior, not just a fix.

**Next steps:**
1. `/prototype eye-shot aiming under a fixed 2.5D camera` — the untested half of the original
   hypothesis, and camera-dependent per the creative-director's review; test before treating
   marksmanship feel as validated
2. `/design-review design/gdd/game-concept.md`
3. `/gate-check`
4. `/map-systems`
5. `/design-system companion-growth` (capability-based bond gating — turn radius, brake
   authority, gaits, never input responsiveness) and `/design-system mounted-movement` (tuning
   values above, plus the on-foot weight-floor constraint)

---

## Lessons Learned

- **What assumptions were broken by actually building this?** The art style (free 3rd-person 3D)
  had been written into `design/gdd/game-concept.md` during brainstorm without ever being
  confirmed directly with the user — it surfaced only once the user saw the actual prototype
  running. Camera/presentation assumptions should be confirmed explicitly, not inferred from
  comparable-game references alone.
- **What surprised us that didn't show up in the brainstorm?** The bond-modulates-control idea.
  Nothing in the brainstorm's pillars or core loop discussion anticipated that control
  difficulty itself could be a growth-gated mechanic — it only emerged from playing the
  controller and noticing the mounted mode felt harder than expected.
- **What would we test differently next time?** Build the braking/stopping case into the first
  pass of any momentum-based controller rather than discovering it live — "how do I stop" is a
  predictable question for any input scheme layered on top of velocity/momentum.

---

> *Prototype code location: `prototypes/mounted-movement-concept/`*
> *This code is throwaway. Never refactor into production.*
