<!-- PROTOTYPE - NOT FOR PRODUCTION -->
<!-- Question: With a real draw cost (sway) and a target that can flee, does charging feel like a genuine risk/reward trade-off? Does it recover the flattened peak moment from the last session? -->
<!-- Date: 2026-11-07 -->

# Concept Prototype Report: Commitment Cost

> **Date**: 2026-11-07
> **Prototype Path**: Engine (Godot 4.7, GDScript)
> **Concept File**: design/gdd/game-concept.md

---

## Hypothesis

A real draw cost (aim sway, growing with hold time) plus a target that flees if you linger too
long aiming at it will make charging feel like a genuine risk/reward trade-off, and should
recover last session's flattened peak moment ("feels nice" → "feels decent").

---

## Riskiest Assumption Tested

The cost feels punishing rather than risky-rewarding — the opposite failure mode from the prior
session's "too easy, no stakes." This was found to be real on the first pass (see Result) and
fixed live during the session, not just assumed away.

---

## Approach

Extended `bow-weight-pass-concept/` with two additions: (1) aim sway while drawing — an
oscillating screen-space offset applied to the mouse position used for both the live reticle
and the actual release-time aim point, so sway is a real mechanical cost, not just a visual
effect; (2) one "wary" target (of 5) that becomes alerted and flees if the player holds a drawn
aim on it past a threshold time. Charge continues to affect only arrow speed and reaction
intensity, never hit classification (unchanged from the prior session).

**Path chosen:** Engine
**Reason for path:** Sway/cost/flee timing feel were the hypothesis; browser latency would have
invalidated the signal.

**Shortcuts taken (intentional):**
- No separate stamina/resource bar — sway is the one new cost mechanic
- Flee target moves in a straight line away from the player — no AI pathing
- No noise/reveal mechanics, damage/health systems, menus, save, or music

**Mid-session tuning (live, in response to playtest feedback):**
1. First pass: sway scaled linearly up to 70px, with no deadzone. Playtester: "the wobble is
   way too much... it is impossible to aim at anything... it starts wobbling as I start
   holding... a little wobble when I just click without holding. It is harder to shoot while
   moving now."
2. Fixed: added a 0.15s deadzone (a quick tap now has zero sway, preserving "tap is safe but
   weak"), switched to a quadratic ease past the deadzone (most of the draw stays stable, real
   wobble only builds near full charge), and reduced the ceiling to 18px.
3. Added a live-tunable control (`[`/`]` keys, on-screen readout) per the playtester's request
   ("Make sure that wobble is configurable") so the final value could be dialed in by feel
   rather than guessed blind. **Settled value: 25px** ("settled on 25px, feels fair now").

---

## Result

**Hypothesis: CONFIRMED** — "Confirmed, feels like a real trade-off now," after the sway tuning
pass above.

**The flattened peak moment recovered, with a new best moment:** "the wary target fleeing felt
pretty satisfying, yeah once target is hit is nice." This is distinct from the prior session's
best moment ("moving and hitting at the same time") — the commitment-cost pass produced its own
genuine high point rather than merely restoring the old one.

**All three of the prior CD-PLAYTEST review's open items got direct answers this time:**
1. Mounted/galloping draw-and-shoot, specifically asked: "good."
2. Hidden R-tally read-out and compared to self-estimate (closing a gap repeated across two
   prior sessions): "I think 70-80% of time I hit" — a real number, not just "I can tell by
   feel," though not broken out by eye/body/miss specifically.
3. Worst moment: the initial too-strong sway, already fixed live in this session. No other
   issues or surprises reported.

---

## Metrics

| Metric | Value |
|--------|-------|
| Path used | Engine (Godot 4.7, GDScript) |
| Iterations to playable | 1 build + 1 mid-session tuning pass (sway deadzone/curve/ceiling) + 1 feature addition (live sway tuning controls) |
| Prototype duration | Single session |
| Playtesters | 1 internal (the user) |
| Feel assessment | Sway at 25px (tuned live, deadzone 0.15s, quadratic ease) reads as a genuine trade-off, not punishment. The wary target's alert-then-flee, followed by a successful hit, was the session's standout moment. Mounted/galloping draw-and-shoot confirmed to feel good. |
| Hypothesis verdict | CONFIRMED (presentational + stakes); charge-as-trade-off BEHAVIORALLY NOT YET WORKING — see instrumentation below |
| Actual hit rate (instrumented) | 61.8% combined (6 eye / 41 graze / 29 miss of 76 shots); self-estimate of "70-80%" overestimated this |
| Draw-time distribution (instrumented) | avg 0.24s; 76.3% quick taps (<0.3s), only 6.6% full draws (>0.9s) — confirms players rationally avoid the costed option when it has no counterbalancing benefit |

---

## Recommendation: PROCEED

The charge-buys-consequence trade-off now has real evidence behind it — tested with an actual
cost (sway) and an actual stake (a target that can be lost), not in a zero-stakes context. The
session also produced its own new best moment, closing the peak-moment-regression concern from
the prior review. Mounted draw-and-shoot was explicitly re-confirmed.

### Creative-director review (CD-PLAYTEST): CONCERNS

The creative-director reviewed this report and returned **CONCERNS** for a fourth time —
explicitly stating the correction cascade worked ("the cost is mechanical, not presentational,"
"there is now a stake," "the mounted claim no longer outruns the quote") and reframing the win:
**the session's actual best moment — a creature noticing the player and fleeing — is a Pillar
2/5 (world-reaction) signal, not a combat-feel signal**, the first such signal this program has
produced. Three remaining concerns:

1. **"Feels like a trade-off" was confirmed by sentiment, not behavior.** The build already
   timestamps every draw; nobody read out the distribution to check whether players actually
   choose the cheap tap sometimes. *(Resolved below with real instrumentation.)*
2. **Sway without a steadying mechanic inverts the intended skill curve.** With sway that only
   ever grows and no way to counter it, the most accurate shot is the fastest tap — the
   opposite of "the batyr's eye-shot is an act of composure." Needs a manageable steadying axis,
   ideally bond-gated (consistent with the "bond gates capability" decision from two reviews
   back), so holding becomes a skill to grow into rather than a pure tax.
3. **25px of screen-space sway is distance-dependent under the fixed camera** — the same
   screen-space error is a much larger world-space error against a far target than a near one,
   which could silently make eye-shots statistically harder at range regardless of skill. Needs
   expressing in world/angular terms, or explicit validation at both ends of the authored
   8–32 unit range, before `/design-system` locks in a number.

**Program-level verdict from the director: the shared verb layer is closed at four
prototypes.** All three concerns above ride forward as design constraints on
`/design-system hunting-marksmanship`, not as a fifth prototype on movement/aim/weight/combat.

**User's decisions, all three accepted:**
1. **Add a bond-gated steadying axis** to pair with sway — a design constraint for
   `/design-system hunting-marksmanship`, not built in this prototype.
2. **Read out real instrumentation** before treating the trade-off as settled — done below.
3. **Pivot the next prototype session to a zero-evidence pillar** (codex-through-play, a
   national game, or world-state persistence) rather than a fifth verb-layer session.

### Real instrumentation (added and read out per decision #2)

Draw-time logging and the existing zone-broken tally were read out together from one play
session (76 shots):

| Metric | Value |
|---|---|
| Eye-shots | 6 (7.9% of all shots) |
| Grazes (body hits) | 41 |
| Misses | 29 (38.2%) |
| Combined hit rate (eye + graze) | 61.8% |
| Average draw time | 0.24s |
| Draw time range | 0.03s – 1.2s |
| Quick taps (<0.3s) | 58 (76.3%) |
| Full draws (>0.9s) | 5 (6.6%) |
| In between | 13 (17.1%) |

**This directly confirms the director's theoretical concern, behaviorally.** 76% of all shots
were quick taps; full draws were barely used at all. With sway as a pure cost and no
counter-axis, the data shows exactly the rational-avoidance pattern predicted — players do not
naturally choose to pay a cost that has no corresponding benefit beyond the two mechanics that
required it (the wary target's alert and the arrow-speed/reaction scaling). **This is the
clearest evidence yet that the steadying-axis fix (decision #1) is not optional polish.**

**Also notable, independent of the director's concerns:** actual combined hit rate (61.8%) was
meaningfully lower than the self-reported estimate ("70-80%") from the debrief — the same
self-report-overestimates-performance pattern worth remembering for future debriefs. And the
eye-shot rate specifically (7.9% of all shots, ~13% of shots that hit anything) is low for what
the source tale treats as the hero's signature act — a real number for `/design-system` to
tune against, not a pass/fail verdict from this prototype alone.

---

## If Proceeding

- **Core tuning values discovered:**
  - Sway: deadzone 0.15s, quadratic ease past the deadzone, ceiling **25px** (screen-space,
    tuned live by feel — treat as a starting point for the real camera/resolution, not a final
    balance number)
  - Wary target: `ALERT_DRAW_TIME` 0.5s, `FLEE_DELAY` 0.4s, `FLEE_SPEED` 6.0 units/sec,
    `FLEE_DURATION` 2.5s
  - All bow weight-pass values carried forward unchanged (draw up to 1.2s, arrow speed
    18–55 units/sec)
- **Assumptions confirmed, scope corrected:** a real, feelable draw cost and a real stake
  (losing the shot) are necessary for "charge-buys-consequence" to read as a trade-off — the
  presentational-only version from the prior session was correctly identified as insufficient.
  But the instrumented draw-time distribution (76% quick taps, 6.6% full draws) shows this is
  **not yet a working trade-off behaviorally** — players rationally avoid a cost with no
  counterbalancing benefit. **Required before `/design-system` treats this as settled: a
  bond-gated steadying axis**, so holding has something to offer besides risk.
- **Assumptions confirmed:** mounted draw-and-shoot holds up under direct questioning, not just
  inference from "moving felt good" — this was the single most load-bearing open question
  carried from two reviews back.
- **New design hook — "configurable sway" as a tester workflow, worth keeping as a dev/QA
  tool:** live-tunable feel parameters with on-screen readouts let the designer dial in a value
  interactively instead of guessing blind through rebuild cycles. Worth considering as a
  standing pattern for `/design-system` tuning knobs generally, not just this prototype.
  Separately: whether players themselves should get any sway/assist tuning (e.g., accessibility
  options) is a distinct, unaddressed question — not implied by this finding.
  - **This is one data point at one screen resolution, from a prototype's grey-box camera
    framing.** 25px is a starting point, not a balanced value — revisit once real assets, the
    final camera framing, and more than one tester are in the loop.
- **Closed this session:** the zone-broken tally and draw-time distribution were read out from
  real instrumentation (see table above), not left as self-report. Eye-shot rate (7.9% of all
  shots) is a real tuning input for `/design-system`, not yet a pass/fail verdict — the source
  tale treats the eye-shot as the hero's signature act, so this number deserves attention
  during balancing, not just in a prototype footnote.
- **Also carried forward: screen-space sway is distance-dependent.** 25px reads as a much
  bigger world-space aiming error against a far target than a near one under the fixed camera.
  `/design-system` should express sway in world/angular terms, or explicitly validate it at
  both ends of the authored 8–32 unit engagement range, rather than keeping the screen-space
  pixel value as-is.

**Next steps:**
1. `/prototype codex-through-play, a national game, or world-state persistence` — confirmed
   pivot per the director's program-level verdict: the shared verb layer is closed at four
   prototypes; this session's own best moment (a creature noticing and fleeing) points directly
   at Pillar 2/5 territory that has zero evidence so far
2. `/design-review design/gdd/game-concept.md`
3. `/gate-check`
4. `/map-systems`
5. `/design-system hunting-marksmanship` — carrying forward all tuning values above, PLUS three
   required design constraints from this session: a **bond-gated steadying axis** paired with
   sway (not cost-only), sway expressed in **world/angular terms** rather than screen-space
   pixels (or explicitly validated at both ends of the 8–32 unit range), and the real
   instrumented numbers above (61.8% hit rate, 7.9% eye-shot rate) as tuning inputs rather than
   the earlier self-reported estimate

---

## Lessons Learned

- **What assumptions were broken by actually building this?** The first sway implementation
  (linear, no deadzone, 70px ceiling) was broken on first contact — confirming the riskiest
  assumption (cost feels punishing) was real, not hypothetical, and needed live tuning rather
  than a single guessed value.
- **What surprised us that didn't show up in the brainstorm?** The specific request to make a
  feel parameter live-tunable mid-session — a workflow insight about *how* to prototype feel,
  not about the game itself, but one worth carrying into future sessions.
- **What would we test differently next time?** Break the self-report down by zone (eye vs.
  body vs. miss) explicitly in the debrief question, rather than accepting a general hit-rate
  estimate — this was asked for directly and still came back as one aggregate number.

---

> *Prototype code location: `prototypes/commitment-cost-concept/`*
> *This code is throwaway. Never refactored into production.*
