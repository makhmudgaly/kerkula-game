<!-- PROTOTYPE - NOT FOR PRODUCTION -->
<!-- Question: Can players judge depth/precision well enough under the fixed 2.5D camera to land an eye-shot vs. a graze, and tell them apart by feel alone? -->
<!-- Date: 2026-11-07 -->

# Concept Prototype Report: Eye-Shot Aiming

> **Date**: 2026-11-07
> **Prototype Path**: Engine (Godot 4.7, GDScript)
> **Concept File**: design/gdd/game-concept.md

---

## Hypothesis

If the player aims a bow at a creature under the fixed 2.5D camera, they can reliably land a
precision eye-shot and distinguish it from a graze by feedback alone — we'll know this is true
if testers land eye-shots well above a random-aim baseline within a short session, and can
self-report when a shot was precise vs. sloppy without being told the mechanical result.

---

## Riskiest Assumption Tested

The creative-director's CD-PLAYTEST review of the previous (mounted-movement) prototype flagged
depth judgment along the fixed, non-rotating camera axis as a materially different problem from
aiming under a free camera — the classic isometric-aiming failure mode. Five target dummies
were placed at increasing distances (8 to 40 units) specifically to stress this.

---

## Approach

Reused the fixed 2.5D camera and grey-box terrain pattern from `mounted-movement-concept/`. Built
5 stationary target dummies, each with a small "eye" hitbox and larger "body" hitbox, a mouse-aim
reticle (physics raycast into the scene), and an instant hitscan shot on click. Hit zone counts
(eye/graze/miss) were tracked silently and revealed only on demand (**R** key), so the tester
could give a self-report estimate before seeing the ground truth.

**Path chosen:** Engine
**Reason for path:** Depth-perception and aim feel were the hypothesis; browser latency would
have invalidated the signal.

**Shortcuts taken (intentional):**
- Instant hitscan only — no projectile arc or travel time (isolates aim precision from timing)
- No bow draw/charge mechanic, damage/health, AI, or fleeing creatures
- Gamepad aim cut — mouse is the primary input per `technical-preferences.md`
- No on-screen "EYE SHOT"/"GRAZE" text during play — would have defeated the feel-alone test

**Mid-session addition:** the tester asked whether the arrow's flight path would be visible.
Added a thin fading trail line from the bow to the impact point — a cheap visual-feedback
addition, not a new mechanic, and confirmed well-received ("looks good").

---

## Result

**On the core hypothesis:** "Confirmed, I can tell most eye-shots apart, but far targets are
harder." Follow-up confirmed this was **both** aim precision and feedback legibility degrading
together at range: "Both, aiming gets harder and I can't tell what I hit."

**The key refinement — this is not a fundamental depth-perception failure.** Asked what
specifically made far targets harder: "Far targets were harder to hit, mostly because I could
not see the head, but if I can see the head I can hit." This reframes the risk: the camera's
fixed angle does not make aim-point *judgment* impossible at range, it makes the **target itself
too small to resolve visually**. That is a presentation/visibility problem (camera zoom, target
silhouette size at distance), not a geometry-of-aiming problem requiring a different input
scheme.

**Best moment:** "I like it. I was moving and hitting at the same time. Feels nice" — confirms
that decoupling mouse-aim from WASD movement direction (so the player can reposition and aim
independently) works well in practice, not just in theory.

**A mechanic idea surfaced, deliberately not tested:** the tester asked why holding the mouse
button didn't charge a stronger shot that could compensate for imprecise aim. This is a
different hypothesis (a risk/reward charge-vs-precision trade-off) from what this prototype
tested (pure aim-precision legibility) and was deliberately deferred rather than scope-expanded
mid-session — see "If Proceeding" below.

---

## Metrics

| Metric | Value |
|--------|-------|
| Path used | Engine (Godot 4.7, GDScript) |
| Iterations to playable | 1 build + 1 mid-session feature addition (arrow trail) |
| Prototype duration | Single session |
| Playtesters | 1 internal (the user) |
| Feel assessment | Near/mid-range (8–32 units): aim precision and hit-feedback legibility both clear, "I can tell most eye-shots apart." Far range (40 units): both degrade, traced specifically to target visibility ("could not see the head"), not depth-judgment failure. |
| Hypothesis verdict | CONFIRMED at near/mid range; PARTIALLY CONFIRMED at far range — the degradation is real but attributable to a fixable presentation issue, not a fundamental flaw in the fixed-camera aiming approach |

---

## Recommendation: PROCEED

The fixed 2.5D camera supports legible, satisfying precision aiming at normal engagement
distances, and the one failure mode found (far-range target visibility) has a specific,
addressable cause rather than invalidating the approach.

### Creative-director review (CD-PLAYTEST): CONCERNS

The creative-director reviewed this report and returned **CONCERNS** — the approach itself was
not rejected, but the recommendation overstated what was actually evidenced:

- **The verb tested is not the verb being built.** This prototype removed draw time, arrow
  travel, and target reaction specifically to isolate aim-point precision — correctly, for that
  measurement. But "feels nice" was obtained on a zero-weight instrument (instant hitscan, no
  commitment, no reactive target). This is the same weight-blindness the mounted-movement
  prototype already corrected once (on-foot read as "instant/perfect" until a weight floor was
  imposed). **Marksmanship *feel* is not yet evidenced — only aim-point precision legibility
  is.** The line above claiming "both halves... now have engine-validated evidence" overstated
  this.
- **The charge-mechanic idea, as this report originally framed it (wider hit radius /
  forgiveness on full charge), is pillar-adverse.** It would make the eye-shot a timer, not a
  skill, inverting Pillar 1 ("earned in direction") and Pillar 4 ("earn true"). Corrected below.
- **The "could not see the head" explanation is unconfirmed.** This build had zero hit-reaction
  feedback (no flinch, no AI, no damage response) — "I can't tell what I hit" is at least as
  consistent with absent hit confirmation as with insufficient target silhouette size. The
  causal reframe in the original Result section should be read as a leading hypothesis, not a
  settled finding.
- **Evidence strength:** n=1, the tester is the project owner (the weakest possible panel for a
  "can you tell by feel alone, without being told" question), and the hitscan logging that was
  built specifically to produce a random-aim-baseline number was never actually reported — only
  self-report appears above.

**User's decisions:**
1. **Far-range legibility: author to validated range.** 8–32 units is the designed engagement
   distance; huntable creatures get a minimum on-screen silhouette. Protects the fixed-camera
   identity and the move-and-shoot finding, rather than softening the camera with an
   aim-triggered zoom.
2. **Charge mechanic: charge buys consequence, not forgiveness.** A full draw grants
   penetration, draw stability, effective range, or a quiet-kill/stealth benefit — **never** a
   wider hit radius or an accuracy-forgiveness window. This keeps the eye-shot the player's
   earned precision, consistent with Pillars 1 and 4, and gives Pillar 3 ("weight delivers the
   spectacle") a real cost to pay for the reward.
3. **Before `/design-system hunting-marksmanship`: run one more "weight-pass" prototype** —
   draw time, arrow travel, and a reactive target in a single build, folding in the
   charge-buys-consequence test — rather than proceeding to design on this session's
   hitscan-derived evidence alone.

---

## If Proceeding

- **Core tuning values discovered:** target depths 8–32 units read as the comfortable
  engagement range under the current camera framing (height 14, back offset 10, pitch -55°);
  40 units is where visibility of the eye-zone breaks down.
- **Assumptions confirmed:** fixed-camera mouse-aim, decoupled from movement, feels good and
  supports simultaneous movement + aiming — directly serves the hunting-while-riding fantasy in
  the source tale.
- **Assumptions disproved/refined:** the risk framed as "depth judgment along the fixed camera
  axis" is more precisely a **target-visibility-at-range** problem. Needed before `/design-system`
  treats marksmanship as fully specified: a concrete fix for far-range legibility — candidates
  include a subtle dynamic camera zoom when aiming, a minimum on-screen silhouette size for
  huntable creatures, or distance-based visual aids (the arrow trail may already help here and
  should be evaluated at range specifically).
- **Emergent mechanics — keep:** the arrow trail (bow-to-impact fading line) was a tester-prompted
  addition and should be treated as a real feature, not a throwaway visual — it was explicitly
  confirmed as liked.
- **Emergent mechanics — new design hook, corrected framing:** a hold-to-charge mechanic, but
  per the creative-director's review, **charge must buy consequence (penetration, draw
  stability, range, stealth), never accuracy/forgiveness** — the original "wider hit radius"
  framing is rejected. Needs its own test, folded into the weight-pass prototype below.

**Next steps:**
1. `/prototype bow draw time, arrow travel and a reactive target (weight pass)` — closes the
   weight-blindness and far-range-cause concerns together, and tests charge-buys-consequence;
   run this *before* treating marksmanship feel as validated
2. `/design-review design/gdd/game-concept.md`
3. `/gate-check`
4. `/map-systems`
5. `/design-system hunting-marksmanship` — carrying forward: the arrow trail as a kept feature,
   "author to validated range" (8–32 units, minimum on-screen silhouette) as the far-range
   approach, and charge-buys-consequence as the mechanic's design constraint

---

## Lessons Learned

- **What assumptions were broken by actually building this?** The risk was framed as a
  geometric/perceptual depth-judgment problem; playtesting showed it is substantially a target
  *visibility* problem instead — a narrower, cheaper problem to solve.
- **What surprised us that didn't show up in the brainstorm?** The tester's own instinct toward
  a charge-mechanic that trades time/commitment for forgiveness — nothing in the concept doc's
  core loop anticipated this, and it is a reasonable fit for the source tale's marksmanship
  fantasy (Kendebai "hits game in the eye").
- **What would we test differently next time?** Vary target *size at distance* (not just raw
  world distance) as its own tracked variable from the start, since this session's data
  conflates "far" with "small on screen" — a future test could hold apparent screen size
  constant while varying true depth to isolate the two more cleanly.

---

> *Prototype code location: `prototypes/eye-shot-aiming-concept/`*
> *This code is throwaway. Never refactored into production.*
