# Systems Index: Qarasu

> **Status**: Draft
> **Created**: 2026-12-16
> **Last Updated**: 2026-12-16
> **Source Concept**: design/gdd/game-concept.md
> **Gates run**: TD-SYSTEM-BOUNDARY — CONCERNS (changes applied, see Review Notes). PR-SCOPE — OPTIMISTIC (adjustments applied, see Review Notes). CD-SYSTEMS — CONCERNS (accepted by the user; recorded as the Creative Director Note under Priority Tiers).
> **Project stage at writing**: Concept. The 2026-11-29 `/gate-check` (Concept → Systems Design) returned CONCERNS, none blocking, and the stage has not been advanced.

---

## Overview

Qarasu is a single-player, hand-authored, 2.5D nomadic life-sim built around a mounted-and-on-foot hunter and the horse he raises from a foal. Its mechanical scope falls into six groups. This index decomposes the concept into **40 systems**.

**1. The shared substrate.** Input, a fixed camera, time, save/load, localization, and scene/flow orchestration carry no gameplay of their own. Every other system stands on them. Localization is a Foundation system, not a late feature, because the game is trilingual (kk/ru/en) and Kazakh-Cyrillic font coverage must be solved before the first screen.

**2. The verb layer and its resolvers.** The shared verb layer (#3) is a contract, not a feature. It defines the input/state schema, commitment and cost rules, world-space sway and the on-foot weight floor. On-foot movement (#10), mounted travel (#11), hunting-marksmanship (#12), herding (#13) and the wolf fight (#14) each resolve their own verb against it. The concept's binding note forbids splitting the layer into later per-feature GDDs, because that would build a "two stitched-together games" seam. So #3, #10 and #11 are designed together.

**3. Bond and the companion.** Bond (#4) is a single read-only gating value that every capability system queries. Its interface is fixed now: normalized over the whole game, monotonic non-decreasing, read-only to callers. Its internal shape (scalar, stage enum, or both) is deferred to `/design-system companion-growth` (#18) and waits for the Bond/foal-care prototype. This is the one most expensive open question in the project.

**4. Memory.** The world-state fact store (#5) is the persistence backbone of Pillar 2 ("the land remembers your passage"). The codex service (#20), hubs (#23), Kendebai's standing (#19) and the storyteller (#22) all read from it. Creatures and NPCs write witnessed beats into it through the witness emitter (#16b). Each fact must carry both a witness and a stake, or it does not count.

**5. Narrative and world.** Story/act progression (#21), dialogue and the storyteller (#22), and the hub world (#23) deliver the five-act tale. The storyteller is a first-class witness, never a lesser role than a reactive creature.

**6. The four national games.** Togyzkumalak, kokpar, baige and asyk atu are per-game systems that publish through one shared result interface (#24). They are not one mini-game framework. Kokpar is deliberately split into three entries (rules, steering AI, toi/festival framework). The two teaching systems (#31, #32) are separate on purpose: kokpar needs control-literacy teaching and togyzkumalak needs rules-teaching, and the concept explicitly says they are not one shared framework.

Presentation (HUD, codex review UI, menus, audio) and the meta layer (accessibility, post-game threads) wrap the above.

**Why the tiers fall where they do.** MVP is Act I with no ending, so it is an internal milestone, not a shipping candidate. It is large (27 of 40 systems) because the substrate is shared. Almost nothing playable runs without the Foundation, Core and verb systems. Vertical Slice is the first real fallback: Act I complete, ending at scene 7 "Departure". Alpha and Full Vision carry the remaining acts, guardians and mini-games.

**Design order vs. dependency layer.** Where the two differ, the concept's binding design-order note wins. Companion growth (#18) is a Core system by dependency, but its GDD waits on the Bond/foal-care prototype. Kendebai progression (#19) is built at Vertical Slice, but its GDD is written early, immediately after Foundation, as the binding note requires.

### Systems, in one line each (rationale and relationships)

- **#1 Input & control mapping** (inferred) — gamepad and remapping appear in the unbudgeted "last 10%"; the verb layer and HUD both read it. Accessibility requirements for remapping are written into this GDD at MVP.
- **#2 Fixed camera** (inferred) — the 2.5D locked camera is part of the visual anchor. World-space sway in the verb layer exists because pixel-space sway breaks under it. Kokpar's 220 m pitch needs its own camera behavior, still undesigned.
- **#3 Shared verb layer** — provisional; all four prototypes testing it returned CONCERNS. Owns the steadying axis, weight floor and costed-draw/commitment rules (TD-recommended edge 3→4).
- **#4 Bond (read interface)** — Foundation contract. One writer (#18), and the interface itself rejects any decrease.
- **#5 World-state fact store** — most-depended-on system (about 12 dependents). Fact keys are registered IDs, not free strings; one writer per key; every key carries witness and stake.
- **#6 Save/load** — a registration contract: each system hands over its own state; #6 must not reach into every system. Save format is JSON or `var_to_bytes` without objects, never loaded `.tres`.
- **#7 Localization pipeline & glossary** — kk/ru/en, source language Kazakh, the shared glossary named in Pillar 4, font coverage.
- **#8 Time, day/night & journey-leg structure** — the session shape from the Core Loop.
- **#9 Animation & IK integration** — the project's biggest technical cost. Depends on #11, #4, #18, and (per TD) #10 and #14. The root-motion ADR is a prerequisite.
- **#10 On-foot movement** — carries the weight floor (mounted felt heavy, on-foot felt instant, in three prototypes).
- **#11 Mounted travel** — the mounted-movement resolver; kokpar and baige depend on it. Needs the root-motion ADR before its GDD is approved.
- **#12 Hunting-marksmanship** — carries "charge buys consequence, never accuracy or forgiveness". Built against Bond's read interface only. Steadying-axis tuning is provisional until Bond's shape resolves.
- **#13 Herding** — the life-sim rhythm of early acts (Pillar 5).
- **#14 Wolf fight** — Act I's ordinary-play combat verb, with zero prototype evidence. Any guardian verb must first appear here.
- **#15 Guardians + mare-foal thief sequence** — verb tests on the shared layer (giant, lion, witch), pending the guardian-verb ADR.
- **#16a Creature behavior AI** — flocking for herding, wolves, prey. (Split from #16 per TD.)
- **#16b Witness emitter** — thin writer of witnessed beats to #5. The storyteller depends on this and not on #16a. Kept as a thin MVP system.
- **#17 Household provisioning** — carry the kill home, feed the household; gives the hunt its purpose.
- **#18 Companion growth (incl. care actions)** — foal → horse → tulpar as a story floor, with form tracking care. Waits on the Bond prototype.
- **#19 Kendebai progression / batyr standing** — earned only through witnessed in-fiction deeds. Gear is gifted, never bought. No visible standing number. The batyr-naming is a floor.
- **#20 Codex unlock service** — registry plus four separate emitters (encounter, storyteller, object, mini-game). Every entry is classified enabling or retrospective.
- **#21 Story/act progression & scripted set-pieces** — act state, seeded hooks, scenes such as the swans' riddle and the Act V feast.
- **#22 Dialogue & storyteller** — petition wording choices, storyteller witness behavior.
- **#23 Hubs & authored land-memory** — five hubs, one per act, rendering what #5 holds.
- **#24 Mini-game result interface** — the thin shared contract the codex's mini-game emitter consumes.
- **#25 Togyzkumalak** — turn-based board plus a depth-limited search AI. 9×9 structure protected. Rules are stand-ins, UNVERIFIED.
- **#26 Kokpar rules** — placement-inside scoring and the Zhekpe-Zhek restart are protected. Needs a real-scale re-soak before its GDD.
- **#27 Kokpar steering AI** — hand-rolled, role-based; turn-aware steering required.
- **#28 Toi/festival framework** — in-fiction setting for kokpar and possibly the other games; still an open question (register row 7).
- **#29 Baige** — untested; depends on the riding controller.
- **#30 Asyk atu** — zero prototype evidence. Its prototype must report before its GDD.
- **#31 Togyzkumalak rules-teaching / #32 Kokpar control-literacy** — two separate teaching systems.
- **#33 HUD** — minimal reticle at MVP. **#34 Codex review UI** — minimal list at MVP. **#35 Menus/settings** — start, quit, volume at MVP.
- **#36 Audio** — SFX-bus stub at MVP; adaptive küi/kobyz score at Vertical Slice.
- **#37 Accessibility** — written requirements inside the Input, HUD and Dialogue GDDs at MVP; implementation at Vertical Slice.
- **#38 Post-game threads** — six swans, the dungeon key, tale variants.
- **#39 Scene/flow orchestration** (added per TD) — moves between hubs, mini-game scenes and toi set-pieces, passing context in and results out through #24. Without it, each mini-game invents its own entry and exit.

---

## Systems Enumeration

| # | System Name | Category | Priority | Status | Design Doc | Depends On |
|---|-------------|----------|----------|--------|------------|------------|
| 1 | Input & control mapping (inferred) | Core | MVP | Designed | design/gdd/input-control-mapping.md | — (soft: 6, Vertical Slice binding persistence) |
| 2 | Fixed camera (inferred) | Core | MVP | Designed | design/gdd/fixed-camera.md | — |
| 3 | Shared verb layer | Core | MVP | Not Started | — | 1, 2, 4 |
| 4 | Bond (read interface) | Core | MVP | Not Started | — | 6 |
| 5 | World-state fact store | Persistence | MVP | Designed | design/gdd/world-state-fact-store.md | 6, 8 |
| 6 | Save/load & persistence (inferred) | Persistence | MVP | Designed | design/gdd/save-load.md | — |
| 7 | Localization pipeline & glossary | Core | MVP | Not Started | — | — |
| 8 | Time, day/night & journey-leg structure | Core | MVP | Not Started | — | 6 |
| 9 | Quadruped animation & IK integration | Gameplay | MVP | Not Started | — | 4, 10, 11, 14, 18 (soft: 2, larger stage must read larger on screen) |
| 10 | On-foot movement | Gameplay | MVP | Not Started | — | 1, 2, 3 |
| 11 | Mounted travel resolver | Gameplay | MVP | Not Started | — | 2, 3, 4 |
| 12 | Hunting-marksmanship | Gameplay | MVP | Not Started | — | 2, 3, 4, 10, 11, 16a |
| 13 | Herding | Gameplay | Vertical Slice | Not Started | — | 3, 11, 16a |
| 14 | Wolf fight (ordinary-play combat verb) | Gameplay | MVP | Not Started | — | 3, 10, 16a |
| 15 | Guardian encounters + mare-foal thief sequence | Gameplay | Alpha | Not Started | — | 3, 4, 11, 14, 21 |
| 16a | Creature behavior AI | Gameplay | MVP | Not Started | — | 5 |
| 16b | Witness emitter | Narrative | MVP | Not Started | — | 5 |
| 17 | Household provisioning (inferred) | Economy | MVP | Not Started | — | 5, 10, 12 |
| 18 | Companion growth (incl. care actions) | Progression | MVP | Not Started | — | 4, 5, 6, 11 |
| 19 | Kendebai progression / batyr standing | Progression | Vertical Slice | Not Started | — | 5, 6, 20 |
| 20 | Codex unlock service | Progression | MVP | Not Started | — | 5, 6, 24 |
| 21 | Story/act progression & set-pieces (inferred) | Narrative | MVP | Not Started | — | 5, 6, 8 |
| 22 | Dialogue & storyteller | Narrative | MVP | Not Started | — | 5, 7, 16b |
| 23 | Hubs & authored land-memory | Narrative | MVP | Not Started | — | 2, 5, 21 |
| 24 | Mini-game result interface | Core | MVP | Not Started | — | 5 |
| 25 | Togyzkumalak (board + search AI) | Gameplay | Alpha | Not Started | — | 7, 24 |
| 26 | Kokpar rules | Gameplay | Alpha | Not Started | — | 4, 11, 24, 28 |
| 27 | Kokpar steering AI | Gameplay | Alpha | Not Started | — | 11, 26 |
| 28 | Toi/festival framework | Narrative | Alpha | Not Started | — | 22, 23, 24 |
| 29 | Baige | Gameplay | Alpha | Not Started | — | 11, 24 |
| 30 | Asyk atu | Gameplay | MVP | Not Started | — | 24, plus 3 or 12 (tentative) |
| 31 | Togyzkumalak rules-teaching | Meta | Alpha | Not Started | — | 20, 22, 25 |
| 32 | Kokpar control-literacy teaching | Meta | Alpha | Not Started | — | 11, 26 |
| 33 | HUD & core UI framework (inferred) | UI | MVP | Not Started | — | 1, 3, 4, 7 |
| 34 | Codex review UI | UI | MVP | Not Started | — | 7, 20, 33 |
| 35 | Menus, settings & options (inferred) | UI | MVP | Not Started | — | 1, 6, 7 |
| 36 | Audio (adaptive küi/kobyz score, SFX) | Audio | Vertical Slice | Not Started | — | 8, 16a, 21 |
| 37 | Accessibility (inferred) | Meta | Vertical Slice | Not Started | — | 1, 7, 33, 35 |
| 38 | Post-game loose threads | Narrative | Full Vision | Not Started | — | 5, 20, 21 |
| 39 | Scene/flow orchestration (inferred; added per TD) | Core | MVP | Not Started | — | 6, 21, 24 |

**MVP scope notes (per PR-SCOPE, 2026-12-16):** these MVP systems are **stub-scope**, with the full version deferred to Vertical Slice. Save/load is a one-slot checkpoint. Localization is a string-key pipeline plus kk/en keys, "pipeline-ready" with no content pass. Menus are start, quit and volume. Time is two authored states unless hunting needs a cycle. Animation & IK settles the root-motion ADR first, with foot IK as polish. Hubs is one authored hub with a handful of fact-driven changes. HUD is a minimal reticle. Codex UI is a minimal list. **Pulled into MVP as thin items:** an audio stub (SFX bus plus placeholder hunt, hoof and bow sounds) and written accessibility requirements inside the Input, HUD and Dialogue GDDs.

---

## Categories

| Category | Description | Systems here |
|----------|-------------|--------------|
| **Core** | Foundation systems everything depends on | 1, 2, 3, 4, 7, 8, 24, 39 |
| **Gameplay** | The systems that make the game fun | 9–15, 16a, 25–27, 29, 30 |
| **Progression** | How the player and companion grow | 18, 19, 20 |
| **Economy** | Resource creation and consumption | 17 |
| **Persistence** | Save state and continuity | 5, 6 |
| **UI** | Player-facing information displays | 33, 34, 35 |
| **Audio** | Sound and music | 36 |
| **Narrative** | Story and dialogue delivery | 16b, 21, 22, 23, 28, 38 |
| **Meta** | Systems outside the core loop | 31, 32, 37 |

---

## Priority Tiers

| Tier | Definition | Target Milestone | Design Urgency | Count |
|------|------------|------------------|----------------|-------|
| **MVP** | Required for the core loop to function (Act I, no ending; internal milestone, not shippable) | First playable | Design FIRST | 27 |
| **Vertical Slice** | One complete, polished area — Act I complete, ending at scene 7 "Departure"; first real shipping candidate | Vertical slice / demo | Design SECOND | 4 |
| **Alpha** | All five hubs, rough mini-games; not independently shippable | Alpha | Design THIRD | 8 |
| **Full Vision** | Polish and content-complete features | Beta / Release | Design as needed | 1 |

> **Creative Director Note** (CD-SYSTEMS: CONCERNS, 2026-12-16 — accepted by the user; the system set is unchanged at 40, and these are carried into the named GDDs):
> - **(MVP) No system owns the foal's behavior when it isn't being ridden.** In Act I the foal cannot be ridden, so the bond is felt through how an unmounted companion follows, comes when called, shies and reacts to danger. #16a covers wolves, prey and flocks, and #18 covers growth and care actions, and neither covers this. **Decide in `/design-system companion-growth` (#18) whether foal behavior lives in #18's scope or becomes a new #16c Companion behavior**, and have the Bond/foal-care prototype test it.
> - **(MVP) #14 Wolf fight has no link to #18.** "Protecting the foal" is a named care action, and #18 is Bond's only writer. The #14 and #18 GDDs must define a **care event sent by #14 and consumed by #18**, or the MVP combat beat cannot count as care.
> - **(MVP) XP-shop back doors.** #17 Household provisioning is categorised Economy, which makes hunt yield read as a currency. #19 reads the codex (#20), so codex counts (e.g. "Creatures 6/9") could become standing. The #17, #19 and #20 GDDs must state that **hunt yield and codex counts never feed Bond, standing or gear**, and that standing reads witnessed-deed facts from #5 only.
> - **(MVP) Bond must not be a meter.** #33 HUD reads Bond (#4), which invites a Bond bar, and a Bond bar is an XP bar. The #33 GDD must show Bond through Kerqula's form and behavior (#9, #18), not a number. The MVP pass signal ("is Bond's effect visible to a naive player?") then tests the right thing.
> - **(MVP) Audio stub scope.** Add **Kerqula's vocal reactions (answering a call, alarm, distress during the wolf fight) and creature alert cues** to the MVP audio stub, because that is how the player notices being witnessed. Placeholder hoof, bow and hunt sounds are otherwise enough to test commitment, so the adaptive küi/kobyz score staying at Vertical Slice is fine.
> - **(Vertical Slice and later) Pillar 5 in Acts II–V.** Herding (#13) is at Vertical Slice, which is acceptable because hunting and provisioning carry Pillar 5 in the MVP. The #13 and #17 GDDs must **each name a stake for every act**, or the "ordinary never leaves" test has nothing to check against.
> - **(MVP) In-fiction onboarding for the core verbs.** Nothing owns teaching hunting, riding and foal care. Give it a home in the #21 or #22 GDD, so it does not become a menu tutorial, which Pillar 4 forbids.
> - **(Full Vision) #38 Post-game threads** is the weakest link to Pillar 4 and Discovery, and is acceptable at its tier.

> **Producer Note (PR-SCOPE: OPTIMISTIC, 2026-12-16):** MVP holds 68% of systems with about 25% of the full timeline. The stated 10–14 month MVP and 12–18 month Vertical Slice figures predate the fact store, witness emitter, time and flow systems being made explicit, and are **provisional until risk-register row 9 closes**. The producer's suggested Vertical Slice re-baseline is about **18–24 months, with an explicit 2–3 month "last 10%" phase**. This is recorded here as a note and has **not** been written into the concept doc's Scope Tiers table, which stays flagged for re-estimate. Alpha and Full Vision should be re-derived from velocity measured over the first 2–3 sprints. If Alpha slips, cut Baige (#29) before Kokpar. No sprint data exists yet, so nothing here is calibrated to measured throughput.

---

## Dependency Map

### Foundation Layer (no system dependencies)

1. **Input (#1)** — read by the verb layer, HUD, menus.
2. **Fixed camera (#2)** — world-space sway and hubs depend on it.
3. **Save/load (#6)** — registration contract; Bond, fact store, time, growth, standing, and story all hand it state.
4. **Localization (#7)** — Foundation because UI text and fonts are fixed before the first screen.
5. **Time/day-night (#8)** — the session shape.
6. **Bond read interface (#4)** — needs only a place to be saved (#6). Interface fixed now; shape deferred.

### Core Layer

1. **Verb layer (#3)** — depends on: 1, 2, 4
2. **Fact store (#5)** — depends on: 6
3. **On-foot movement (#10)** — depends on: 1, 2, 3
4. **Mounted travel (#11)** — depends on: 3, 4
5. **Creature behavior AI (#16a)** — depends on: 5
6. **Witness emitter (#16b)** — depends on: 5
7. **Companion growth (#18)** — depends on: 4, 5, 11
8. **Story/act progression (#21)** — depends on: 5, 6, 8
9. **Mini-game result interface (#24)** — depends on: 5
10. **Codex unlock service (#20)** — depends on: 5, 24
11. **Scene/flow orchestration (#39)** — depends on: 6, 21, 24

### Feature Layer

1. **Animation & IK (#9)** — depends on: 4, 10, 11, 14, 18
2. **Hunting-marksmanship (#12)** — depends on: 3, 4, 10, 11, 16a
3. **Herding (#13)** — depends on: 3, 11, 16a
4. **Wolf fight (#14)** — depends on: 3, 10, 16a
5. **Guardians + thief (#15)** — depends on: 3, 4, 11, 14, 21
6. **Household provisioning (#17)** — depends on: 5, 10, 12
7. **Kendebai progression (#19)** — depends on: 5, 20
8. **Dialogue & storyteller (#22)** — depends on: 5, 7, 16b
9. **Hubs (#23)** — depends on: 2, 5, 21
10. **Togyzkumalak (#25)** — depends on: 7, 24
11. **Kokpar rules (#26)** — depends on: 4, 11, 24, 28
12. **Kokpar steering AI (#27)** — depends on: 11, 26
13. **Toi framework (#28)** — depends on: 22, 23, 24
14. **Baige (#29)** — depends on: 11, 24
15. **Asyk atu (#30)** — depends on: 24, plus 3 or 12 (tentative)
16. **Togyzkumalak teaching (#31)** — depends on: 20, 22, 25
17. **Kokpar control-literacy (#32)** — depends on: 11, 26

### Presentation Layer

1. **HUD (#33)** — depends on: 1, 3, 4, 7
2. **Codex review UI (#34)** — depends on: 7, 20, 33
3. **Menus/settings (#35)** — depends on: 1, 6, 7
4. **Audio (#36)** — depends on: 8, 16a, 21

### Polish Layer

1. **Accessibility (#37)** — depends on: 1, 7, 33, 35 (its *requirements* are written into the Foundation GDDs earlier)
2. **Post-game threads (#38)** — depends on: 5, 20, 21

**Bottlenecks:** fact store (#5, about 12 dependents), verb layer (#3), Bond (#4), localization (#7), result interface (#24). All sit in Foundation or Core.

**Leaf nodes, safe to design late:** #38, #37, #36, #34, #32, #29.

---

## Recommended Design Order

The concept doc's **binding** design-order note governs where it differs from a pure dependency sort: Foundation systems and the Bond/foal-care prototype run first and in parallel; Kendebai progression is next; then the systems that may proceed without a prototype; then asyk atu and kokpar once their prototypes or re-soak land.

| Order | System | Priority | Layer | Agent(s) | Est. Effort |
|-------|--------|----------|-------|----------|-------------|
| 1 | #1 Input & control mapping (+ a11y requirements) | MVP | Foundation | game-designer, ui-programmer | S |
| 2 | #2 Fixed camera | MVP | Foundation | game-designer, technical-artist | S |
| 3 | #6 Save/load (registration contract) | MVP | Foundation | systems-designer, lead-programmer | M |
| 4 | #5 World-state fact store (key rules) | MVP | Core | systems-designer, narrative-director | L |
| 5 | #7 Localization pipeline & glossary | MVP | Foundation | localization-lead, narrative-director | L |
| 6 | #8 Time, day/night & journey legs | MVP | Foundation | game-designer | S |
| 7 | #4 Bond read interface | MVP | Foundation | game-designer, systems-designer | M |
| 8 | #3 Shared verb layer (with #10, #11) | MVP | Core | game-designer, gameplay-programmer | L |
| 9 | #10 On-foot movement | MVP | Core | game-designer | M |
| 10 | #11 Mounted travel resolver (after root-motion ADR) | MVP | Core | game-designer, godot-specialist | L |
| 11 | #39 Scene/flow orchestration | MVP | Core | lead-programmer | M |
| 12 | #24 Mini-game result interface | MVP | Core | systems-designer | S |
| 13 | #16b Witness emitter | MVP | Core | systems-designer, narrative-director | S |
| 14 | #19 Kendebai progression (per binding note) | Vertical Slice | Feature | game-designer, narrative-director | M |
| 15 | #20 Codex unlock service | MVP | Core | systems-designer, narrative-director | L |
| 16 | #23 Hubs & authored land-memory | MVP | Feature | level-designer, narrative-director | L |
| 17 | #16a Creature behavior AI | MVP | Core | ai-programmer | M |
| 18 | #12 Hunting-marksmanship | MVP | Feature | game-designer | L |
| 19 | #21 Story/act progression | MVP | Core | narrative-director | M |
| 20 | #22 Dialogue & storyteller | MVP | Feature | narrative-director, writer | L |
| 21 | #14 Wolf fight | MVP | Feature | game-designer | M |
| 22 | #17 Household provisioning | MVP | Feature | economy-designer | M |
| 23 | #18 Companion growth (after Bond/foal-care prototype) | MVP | Core | game-designer, systems-designer | L |
| 24 | #9 Animation & IK (after ADR and #18) | MVP | Feature | technical-artist | L |
| 25 | #30 Asyk atu (after its prototype) | MVP | Feature | game-designer | M |
| 26 | #33 HUD | MVP | Presentation | ux-designer | M |
| 27 | #34 Codex review UI | MVP | Presentation | ux-designer | S |
| 28 | #35 Menus/settings | MVP | Presentation | ux-designer | S |
| 29 | #13 Herding | Vertical Slice | Feature | game-designer | M |
| 30 | #36 Audio | Vertical Slice | Presentation | audio-director | M |
| 31 | #37 Accessibility | Vertical Slice | Polish | accessibility-specialist | M |
| 32 | #15 Guardian encounters + thief | Alpha | Feature | game-designer, level-designer | L |
| 33 | #25 Togyzkumalak (may proceed any time; no prototype gate) | Alpha | Feature | game-designer, ai-programmer | L |
| 34 | #31 Togyzkumalak rules-teaching | Alpha | Feature | ux-designer, narrative-director | M |
| 35 | #28 Toi/festival framework | Alpha | Feature | narrative-director, game-designer | M |
| 36 | #26 Kokpar rules (after real-scale re-soak) | Alpha | Feature | game-designer | L |
| 37 | #27 Kokpar steering AI | Alpha | Feature | ai-programmer | L |
| 38 | #32 Kokpar control-literacy teaching | Alpha | Feature | ux-designer | M |
| 39 | #29 Baige | Alpha | Feature | game-designer | M |
| 40 | #38 Post-game loose threads | Full Vision | Polish | narrative-director | S |

Effort: S = 1 session, M = 2–3 sessions, L = 4+ sessions.

**Parallel track (not a GDD):** the Bond/foal-care prototype starts alongside orders 1–8. Its report unblocks #18, resolves Bond's internal shape (register row 13), and feeds the timeline re-estimate (row 9).

---

## Circular Dependencies

- **Bond (#4) ↔ Companion growth (#18).** Growth writes Bond through care actions, while Bond's internal shape is decided in growth's GDD. **Resolution:** Bond's read interface is a fixed Foundation contract. The #4 GDD must state that exactly one writer exists (owned by #18) and that the interface itself rejects any decrease. #18 then designs the shape behind the interface after the prototype, without any reader changing. Readers must not cache derived thresholds.
- **Animation (#9) and Mounted travel (#11)** are coupled by the root-motion ADR (register row 2), not a true cycle. **Resolution:** #9 depends on #11. The ADR is a prerequisite of #11's GDD.

---

## High-Risk Systems

| System | Risk Type | Risk Description | Mitigation |
|--------|-----------|-----------------|------------|
| #4 Bond / #18 Companion growth | Design | Bond's internal shape is open, and every Bond-reading system depends on it. The bond half of the core hypothesis has zero prototype evidence. | Bond/foal-care prototype first, parallel with Foundation GDDs (register rows 13, 14). |
| #3 Shared verb layer | Design | Provisional; all four prototypes returned CONCERNS. The layer's scope against #10–#14 needs a clean line. | Design #3 with #10 and #11. #3 owns the shared constraints; resolvers own only how each verb resolves. |
| #14 Wolf fight | Design | A 4th untested verb, and the first one guardians must build on. | Small spike beside the Bond prototype. Add a register row. |
| #30 Asyk atu | Design | Zero prototype evidence; kept in MVP by user decision (2026-11-28). | Short asyk atu prototype before `/design-system asyk-atu`. |
| #19 Kendebai progression | Design | XP-shop drift against the anti-pillar. | The earning rule in Core Mechanics #8, restated in its GDD. |
| #11 Mounted travel / #9 Animation & IK | Technical | Quadruped gait/IK matched to code-driven turns across 3 morphologies. | Root-motion ADR (register row 2) before #11's GDD. IK foot-placement spike (technical-artist, 1–2 days). |
| #27 Kokpar steering AI / #26 rules | Technical | Soak results are valid only at prototype scale and 4v4. | Real-scale re-soak before `/design-system kokpar`. |
| #7 Localization & fonts | Technical | Kazakh-Cyrillic font coverage is only sample-checked; a retrofit breaks every screen. | Solve before the first screen. Producer assigns an owner (register row 12). |
| #5 Fact store / #6 Save/load | Technical | Coupling through shared string keys; a god-object save system. | Registered fact IDs, one writer per key; save as a registration contract. |
| #25 Togyzkumalak search | Technical | Search at depth 3–5 exceeds a frame budget if run synchronously. | Worker thread over a copied board inside #25. |
| #28 Toi/festival framework | Scope | Unsized; framing for all four games is an open question (register row 7). | Size at this stage and decide before #26/#28 GDDs. |
| #15 Guardians | Scope | Bespoke multi-phase encounters would be expensive. | Build them strictly as verb tests; guardian-verb ADR (register row 1). |
| #31 / #32 Teaching systems | Scope | Two separate systems, unsized. | Size each in its own GDD; keep separate. |
| All tiers | Scope | The "last 10%" (store page, settings, controller support, localization QA, Windows export, CI) is unbudgeted. | Re-baseline Vertical Slice with an explicit 2–3 month phase (producer note above). |

---

## Review Notes

**TD-SYSTEM-BOUNDARY — CONCERNS (2026-12-16); changes applied with the user's approval:**
- Added **#39 Scene/flow orchestration**; without it each mini-game invents its own entry and exit.
- Split **#16** into **#16a Creature behavior AI** and **#16b Witness emitter**. #22 now depends on #16b only.
- Added edges **3→4, 4→6, 9→10, 9→14**. Made the **root-motion ADR a prerequisite of #11**.
- GDD rules recorded: **Bond (#4)** has one writer and the interface rejects decreases. **Fact store (#5)** uses registered IDs, with one writer per key and witness plus stake on every key. **Save/load (#6)** is a registration contract.
- **Godot 4.7 implementation rules:** autoloads only as thin access points over injectable `RefCounted` objects (preserving dependency injection); togyzkumalak's search on `WorkerThreadPool` over a copied board, never touching the scene tree; saves as JSON or `var_to_bytes` without objects, never loaded `.tres`/`.res`.
- Minor, left open: #30's edge (3 or 12) until its prototype reports; the 26→28 edge until the toi-framing decision (register row 7).

**PR-SCOPE — OPTIMISTIC (2026-12-16); user decisions:**
- Eight MVP systems recorded as **stub-scope** (see Systems Enumeration notes). **Accepted.**
- Audio stub and written accessibility requirements **pulled into MVP.** **Accepted.**
- **Asyk atu and the result interface stay in MVP** (the 2026-11-28 decision stands). The producer's risk note is recorded.
- **Witness emitter (#16b) kept as a thin MVP system**; the producer's "fold for MVP" option was declined.
- **Not yet done:** dates on the three unvalidated prototypes, register rows for the wolf-fight and asyk atu prototypes, and the Scope Tiers re-estimate.

**Open item for `/design-system` (carried from the gate):** Core Mechanics #8 calls the batyr-naming an "Act V" fixed floor, but the Vertical Slice row puts "named a batyr" at the end of Act I, scene 7 "Departure". This affects #19 and #21. Resolve it before either GDD, either by correcting #8 to Act I or by stating two stages (naming at departure, recognition at the Act V feast).

---

## Progress Tracker

| Metric | Count |
|--------|-------|
| Total systems identified | 40 |
| Design docs started | 4 |
| Design docs reviewed | 0 |
| Design docs approved | 0 |
| MVP systems designed | 4/27 |
| Vertical Slice systems designed | 0/4 |

---

## Next Steps

- [ ] Review and approve this systems enumeration (CD-SYSTEMS pending)
- [ ] Start the **Bond/foal-care prototype** in parallel with the Foundation GDDs (`/prototype`)
- [ ] Settle the root-motion ADR (register row 2) before `/design-system mounted-travel`
- [ ] Design Foundation-layer systems first, in the order above (`/design-system [system-name]`)
- [ ] Run `/design-review` on each completed GDD
- [ ] Resolve the batyr-naming Act I vs. Act V item before `/design-system kendebai-progression` and `/design-system story-progression`
- [ ] Add register rows and dates for the wolf-fight and asyk atu prototypes; re-estimate tiers (register row 9)
- [ ] Run `/gate-check technical-setup` when the MVP systems are designed
- [ ] Validate the highest-risk systems with `/vertical-slice` before committing to Production
