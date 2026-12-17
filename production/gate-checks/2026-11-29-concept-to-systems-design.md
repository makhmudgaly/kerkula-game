# Gate Check: Concept → Systems Design

**Date**: 2026-11-29
**Checked by**: gate-check skill

### Required Artifacts: 3/3 present
- [x] `design/gdd/game-concept.md` — exists, real content (revised through 2 `/design-review` rounds)
- [x] Game pillars defined — 5 pillars + anti-pillars + MDA ranking
- [x] Visual Identity Anchor section exists — one-line rule ("Weight of Hand") + supporting principles

### Recommended (not blocking): present
- [x] Concept prototype(s) with PROCEED verdict — 8 of them (see `prototypes/index.md`)

### Quality Checks: 4/4 passing
- [x] `/design-review` verdict: APPROVED
- [x] Core loop described
- [x] Target audience identified
- [x] Visual Identity Anchor has a one-line rule + 2+ principles

### Director Panel Assessment

Creative Director: CONCERNS
  Pillars sharpened well through review; core fantasy and mechanics connect cleanly. New
  finding: "the man you become" — Kendebai's own progression — had no named system (now
  added, Core Mechanics #8). Makes "wait for its prototype" a hard sequencing rule for
  `companion-growth` and `asyk-atu` specifically. Flags the on-foot weight floor missing from
  Pillar 3's own text (now added). Flags "Weight of Hand" vs. "Weight" (Pillar 3) as two
  commitments under one word that departments will conflate (now clarified).

Technical Director: CONCERNS
  Engine fit confirmed; measured risks are real numbers now. 7 items to carry into
  `/map-systems`: verb layer/Bond/localization as Foundation systems (now recorded); source
  language before string/glossary data (now resolved: Kazakh); togyzkumalak's AI needs to run
  off the main thread; kokpar's 3 unsized pieces go in as a system entry, not assumed; the
  root-motion-vs-code-driven ADR before movement GDDs assume an answer; Bond's interface fixed
  early.

Producer: CONCERNS
  Scope/risk picture is honest. Carry forward: fix "every tier is shippable" (now corrected —
  only Vertical Slice and Full Vision qualify); re-estimate MVP/Vertical-Slice timelines once
  new scope is sized (now flagged in Scope Tiers); sequence Bond/asyk-atu prototypes against
  the design order (now recorded, Bond runs first per user decision); create a risk register
  (now done: `production/risk-register.md`); native-speaker consultant has no real person
  identified yet; `team.size: studio` vs. solo throughput will overcommit early sprints.

Art Director: CONCERNS
  Visual Identity Anchor is good enough to start decomposition. Carry forward: palette
  principle conflicted with Pillar 3's mythic spectacle (now resolved — principle 4 added,
  "mythic escalation stays material, never synthetic"); Pillar 1's "less fully realized"
  companion has no visual vocabulary yet (flagged as deferred to `/design-system
  companion-growth`); readability under a desaturated palette needs a value/shape-based plan
  (now added, principle 5).

### Blockers
None.

### Recommendations (status after this session's follow-up work)
1. Add a Kendebai progression system to the decomposition — DONE (Core Mechanics #8)
2. Sequence `companion-growth` and `asyk-atu` to wait for their prototypes — DONE (binding
   design-order note added; Bond prototype decided to run first)
3. Make the verb layer, Bond, and localization Foundation/Core systems — DONE (recorded)
4. Create a risk register — DONE (`production/risk-register.md`)
5. Add a mythic-escalation sentence to the Visual Identity Anchor — DONE (principle 4)
6. Fix the Scope Tiers shippability claim; flag timelines for re-estimate — DONE
7. Decide the source-language question — DONE (Kazakh, user's call)

### Verdict: CONCERNS

Chain-of-Verification: 5 questions checked — verdict unchanged (CONCERNS; no blocker found;
all concerns resolvable within Systems Design, several already addressed same-session).

### Accepted Risks (only when the user advanced on CONCERNS)

Not applicable this run — the user chose "address concerns first" rather than advancing with
accepted risks. All 7 recommendations above were addressed directly in `game-concept.md` and
`production/risk-register.md` in the same session. Two items remain genuinely open for
Systems Design to carry (not blockers): the native-speaker consultant has no real person
identified yet, and the MVP/Vertical-Slice timeline re-estimate waits on `/map-systems` sizing
the new scope. A re-run of `/gate-check` is recommended before advancing `project.stage`, now
that the concept doc has changed again.
