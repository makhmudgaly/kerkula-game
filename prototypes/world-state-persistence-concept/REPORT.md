<!-- PROTOTYPE - NOT FOR PRODUCTION -->
<!-- Question: Does an authored (not simulated) before/after world change, discovered unprompted on return, feel like "the land remembers me"? -->
<!-- Date: 2026-11-08 -->

# Concept Prototype Report: World-State Persistence

> **Date**: 2026-11-08
> **Prototype Path**: Engine (Godot 4.7, GDScript)
> **Concept File**: design/gdd/game-concept.md

---

## Hypothesis

If the player makes a specific, discrete change in a hub (clearing an obstacle) and later
returns to that same hub, an authored before/after state change (not a continuous simulation)
will feel like "the land remembers me" — we'll know this is true if the tester notices the
change unprompted on return and connects it to their own action, not just "different scenery."

---

## Riskiest Assumption Tested

Whether a cheap, authored approach (a flag-driven before/after swap, no real simulation) is
actually enough to produce the felt sense of being remembered, or reads as too thin. Pillar 2
("the land remembers your passage, authored not simulated") was deliberately resolved this way
during brainstorm to control scope — this is the first prototype evidence on whether that bet
pays off.

---

## Approach

A new, simpler scene than the four prior sessions: two small grey-box areas connected by a
single path, with on-foot-only movement (no mount, no bow — this test is not about combat).
Area A has a fallen log blocking a narrow corridor (two flanking walls make it a genuine
chokepoint, not something to walk around), clearable via a proximity-based "[F] Clear the
fallen log" prompt. Clearing disables its collision and sinks the mesh — a one-shot, authored
flag with no reset logic, not a simulation. A glowing marker sits just beyond the log. Area B
(60 units further down the path) has one unrelated interactable, a berry bush, included purely
to create a genuine task-switch before the player returns to Area A.

**Path chosen:** Engine
**Reason for path:** whether a spatial, visual change is noticed unprompted on return is a
felt/spatial question that paper or a logic-only HTML sim can't test.

**Shortcuts taken (intentional):**
- One flag, one obstacle — no general world-state system, no multiple persistent changes
- No real act/day-night transition or sense of elapsed narrative time, just physical distance
- No save/load — persistence only needs to survive within the one play session
- No dialogue, NPCs, codex UI, combat, mounted movement, or mini-games
- No on-screen flag/state readout — the only evidence was the visual change itself, so
  "unprompted noticing" was a real test, not a given

---

## Result

**The mechanical persistence worked exactly as intended and was noticed:** "yeah log was
cleared, berry changed size and color after being picked up, I walked back and forth, and state
did not change after I did my actions." The authored flag held, with no reset, across repeated
back-and-forth movement.

**But the felt payoff — the actual hypothesis — did not land.** Asked directly whether noticing
the still-cleared log felt like anything: "Honestly didn't feel like much, just noticed it was
still open." This is close to the hypothesis's own stated failure condition ("just different
scenery"), in the tester's own words.

**A concrete, fixable issue surfaced independently:** the glowing marker beyond the log had no
explained purpose — "I dont know what yellow circle is doing there" — and was confirmed as
confusing again later ("except for yellow dot"). It was meant to be the reward revealed by
clearing the log, but as an inert, unexplained sphere it carried no payoff on its own.

**What did land, unprompted:** the interact-animation timing (the log sinking, the berry
shrinking) — "the input has a nice feeling when something is done, not too fast and not too
slow, perfect speed" — and the overall movement/traversal feel, carried over from the
already-confirmed on-foot controller.

---

## Metrics

| Metric | Value |
|--------|-------|
| Path used | Engine (Godot 4.7, GDScript) |
| Iterations to playable | 1 build, no revisions needed |
| Prototype duration | Single session |
| Playtesters | 1 internal (the user) |
| Feel assessment | Mechanical persistence: solid, confirmed by repeated testing. Emotional payoff ("the land remembers me"): did not land as-built — explicitly "didn't feel like much." |
| Hypothesis verdict | PARTIALLY CONFIRMED — technically sufficient (persists, is noticed); experientially NOT YET sufficient ("the land remembers me" did not land) — corrected per creative-director CD-PLAYTEST review, see below |

---

## Recommendation: PROCEED

Per the user's verdict ("works good"). This needs a caveat the verdict label alone doesn't
carry: PROCEED here means the *mechanism* (authored, non-simulated persistence) is validated as
technically sound — not that the current implementation already delivers Pillar 2's intended
feeling. The gap between "noticed" and "felt like something" is the design problem
`/design-system` needs to solve, not a reason to abandon the approach.

### Creative-director review (CD-PLAYTEST): CONCERNS

The creative-director reviewed this report and returned **CONCERNS** — not because the pivot
to Pillar 2 was wrong, but because the report read the result as more settled than the evidence
supports. Core correction, stated precisely: **"authored-not-simulated is sufficient for Pillar
2" must not go into `/design-system` as a confirmed premise.** What this session confirmed is
that the approach is *technically* sufficient (the flag persists, the player can notice it).
Whether it is *experientially* sufficient — whether it actually produces "the land remembers
me" — is still open, and this session's own evidence ("didn't feel like much") points to no.

**The main finding, sharpened: persistence is not memory.** A world that keeps the player's
edits is normal game state, expected since Zelda. "The land remembers your passage" promises
more — the world has to bear witness, not just store state. Nothing in this build's world
registered that the change happened; the log just stayed cleared. This matches the strongest
signal from the four prior prototypes: the peak moment there was a creature *noticing the
player and fleeing* — the world reacting *to* the player — not merely storing what the player
did.

**Both of the report's proposed fixes are required together, not options to pick between:**
- **Stake** — the change must touch something the player already cares about (a named
  creature, a camp, an NPC's fate), per the Shadow of the Colossus precedent already in the
  concept doc — not a generic obstacle.
- **Witness** — on return, something in the world must acknowledge the change (a storyteller
  line, a codex entry, a creature's or NPC's reaction). A cue alone tells the player "this
  changed," not "this was noticed" — the weakest version, insufficient alone.

A stake with no witness, or a witness with no stake, will likely both still read as thin.

**Methodology gaps, also flagged:** the tester knew the hypothesis, so "I walked back and forth
and the state did not change" is someone checking state, not someone noticing it unprompted.
The task-switch (60 units, one berry bush) was too short to count as real absence — memory
needs real time away. And the change had no consequence: the thing it revealed (the inert
marker) confused the tester twice, which alone could explain the flat result independent of
the memory question — not a separate polish issue, but part of the pillar result itself.

**Scope consequence for production:** choosing authored over simulated does not remove Pillar
2's cost — it moves the cost from systems work to acknowledgment content. `/design-system`
should estimate an authored reaction (line, codex entry, NPC/creature behavior) per change that
matters, and cap how many changes get full treatment. A few remembered changes with real weight
beat many flags that persist silently.

**User's decision: correct the report and defer the proper retest.** "Witness + stake, both
required" is locked in as a hard constraint for `/design-system`, not an option — this is
addressed below rather than built in a follow-up prototype right now. A future retest (naive
tester, a real stake, a real witness, a real absence) remains valid to run after design, per
the director's own framing that this does not have to block design work.

---

## If Proceeding

- **Core tuning values discovered:** none load-bearing — this prototype was about whether the
  mechanism registers at all, not about timing/feel constants. The one qualitative result
  worth keeping: the interact-animation pacing (around 0.3–0.6s for a state-change tween) read
  as "perfect speed," consistent with feedback timing already validated in the bow prototypes.
- **Assumptions confirmed, scope corrected:** a flag-driven, non-simulated world-state change
  is **technically** sufficient and does get noticed by the player on return. Per the
  creative-director's review, this is as far as the confirmation goes — whether it is
  **experientially** sufficient is a separate, still-open question that this session's evidence
  answers "not yet."
- **Assumptions disproved — the real finding, sharpened:** bare object permanence is **not
  sufficient on its own** to produce "the land remembers me." Persistence is not memory — a
  world that keeps edits is normal game state; "the land remembers" requires the world to bear
  witness. **Required for `/design-system`, both together, not optional:**
  - **Stake** — the change must touch something the player already cares about (a named
    creature, a camp, an NPC's fate) — not a generic obstacle. Shadow of the Colossus
    precedent, already in the concept doc.
  - **Witness** — on return, something in the world must acknowledge the change (a storyteller
    line, a codex entry, a creature/NPC reaction) — a cue alone says "this changed," not "this
    was noticed," and is not sufficient by itself.
- **Scope consequence for production:** this moves Pillar 2's cost from systems work to
  acknowledgment content — budget an authored reaction per change that matters, and cap how
  many changes get full treatment, rather than flagging many changes silently.
- **Concrete fix needed:** any reward/marker revealed by a world-state change needs its own
  legible payoff (a pickup, a visible effect, a line of text) — an inert colored shape is not
  self-explanatory, confirmed twice independently by the same tester, and is itself part of
  why this session's result read flat (not a separate polish issue).
- **Methodology note for future retests:** this session's tester knew the hypothesis (checking
  state, not noticing it unprompted), the task-switch before return was too short to count as
  real absence, and the change had no consequence attached. A valid retest needs a tester who
  doesn't know what's being tested, a real stake, a real witness, and real time away before the
  return.

**Next steps:**
1. `/design-review design/gdd/game-concept.md`
2. `/gate-check`
3. `/map-systems`
4. `/design-system world-state` (or fold into the relevant hub/act system) — **"witness +
   stake, both required" is a hard constraint, not an option.** A proper retest (naive tester,
   real stake, real witness, real absence) remains valid to run after this design work, per the
   director's own framing — it does not have to block design.
5. Codex-through-play and the national games remain untested — codex-through-play specifically
   overlaps with the "witness" fix above, so the two could share one future prototype session

---

## Lessons Learned

- **What assumptions were broken by actually building this?** That "authored, not simulated"
  was the main risk in Pillar 2. It wasn't — the mechanism is fine. The real risk, invisible
  until playtested, was that persistence alone carries no emotional signal without some form of
  acknowledgment.
- **What surprised us that didn't show up in the brainstorm?** How flat "it still looks
  different" reads without any accompanying narrative or social acknowledgment — nothing in
  the pillar's original design test anticipated needing an explicit "the world noticed you"
  signal on top of the state change itself.
- **What would we test differently next time?** Test one acknowledgment mechanism (even a
  placeholder audio chime or a one-line text toast on re-entering a changed hub) alongside the
  bare state change, so this session's flat result and a "with acknowledgment" result could be
  compared directly in one pass rather than needing a follow-up session.

---

> *Prototype code location: `prototypes/world-state-persistence-concept/`*
> *This code is throwaway. Never refactored into production.*
