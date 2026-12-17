# Game Concept: Qarasu

*Created: 2026-11-07*
*Status: Draft — revised 2026-11-28 (two `/design-review` rounds, after 8 concept prototypes)*

---

## Elevator Pitch

> It's a grounded nomadic life-sim where you hunt, herd, play the national games and raise a
> wild foal into a legendary horse — and also an authentic Kazakh epic that pulls you into a
> mythic underworld quest, taught through what you do, in the world, never as a menu dump.
> *(Reworded 2026-11-28 per `/design-review`: "taught entirely through what you do" was an
> overpromise — togyzkumalak's validated per-move explanation and kokpar's control-literacy
> need both involve real in-world teaching, just never a menu. See Core Mechanics #4 (the
> Codex service) and #5 (the mini-games' own teaching needs).)*
>
> Test: a player who has never heard of the game understands in 10 seconds that they live a
> nomadic life, raise a horse, and get drawn into a myth. Passes.

---

## Core Identity

| Aspect | Detail |
| ---- | ---- |
| **Genre** | Action-adventure / life-sim hybrid — a narrative-driven mythic adventure |
| **Platform** | PC (Steam / Epic) |
| **Target Audience** | Story & Discovery players who want earned bonds and authentic cultural immersion (see Target Player Profile) |
| **Player Count** | Single-player |
| **Session Length** | 30–90 min (early acts, day/night cycles) up to 120 min (later acts, journey-legs) — see Core Loop's Session-Level section |
| **Monetization** | Premium (one-time purchase; not yet validated against market research) |
| **Estimated Scope** | Large (36–60 months, solo) |
| **Comparable Titles** | Red Dead Redemption 2, Shadow of the Colossus, Assassin's Creed Odyssey (bond/weight feel); Hades (camera/presentation) |

---

## Visual Identity Anchor

**One-line rule:** *Weight of Hand* — everything the player touches should look hand-made,
not generated: the world reads as believably built and worn by hands, never procedurally
smooth or sterile.

Supporting principles:
1. **Kerege-lattice shape language** — structural and decorative silhouettes (yurts, saddles,
   tools, UI frames) echo the collapsible lattice-and-felt logic of a yurt: visible joints,
   lashings and modular repeated struts, never a seamless single-cast shape.
2. **Natural pigment-dye palette** — colors read as dyed wool, tanned leather, ochre and plant
   pigment, not digital-saturated RGB; desaturated, warm, material-true hues over vibrant/neon
   contrast.
3. **2.5D fixed/constrained camera** (Hades / Octopath Traveler precedent) — 3D models and
   environments, but the camera never frees into full 3rd-person; confirmed with the user
   2026-11-07, correcting an earlier unconfirmed free-3D assumption. **Corrected 2026-11-28,
   round 2 — this previously overclaimed what was tested:** the 8 engine prototypes validated
   this camera discipline for *mechanics and presentation* (aiming, mounted movement, mini-game
   readability); they did not test the final "Weight of Hand" *art style* itself, which remains
   unbuilt. The Hades precedent is evidence the discipline is *compatible* with a hand-crafted
   look, not proof this project's specific style has been validated under it.
4. **Mythic escalation stays material, never synthetic** *(added 2026-11-29 per `/gate-check`'s
   AD-PHASE-GATE — this clause existed in the original brainstorm visual-anchor proposal and was
   dropped when this section was written up)*: the mythic register (Samruk, the giant, the
   fire-river) intensifies principle 2's palette rather than abandoning it — richer pigment,
   gold leaf, felt, bone and smoke — but never goes neon, glow-lit, or emissive. This resolves a
   tension the panel flagged: Pillar 3 ("weight delivers the spectacle, it doesn't ban it")
   requires the mythic moments to read as spectacle, and this principle is how that happens
   without breaking "hand-made, not generated."
5. **Gameplay readability is value- and shape-driven, not hue-driven** *(added 2026-11-29)*:
   because principle 2's palette is desaturated and material-true, targets, pieces and threats
   (hunting marks, mini-game pieces, mythic threats) must stand out through light-against-dark
   contrast and silhouette, with at most 1-2 reserved signal pigments — never by pushing overall
   saturation up, which would break the anchor. Verify with a grayscale pass on art once
   produced.

**Open, deferred to `/design-system companion-growth`:** Pillar 1's "a visibly lesser, less
fully realized Kerqula at the same stage" needs its own visual vocabulary (2-3 named axes of
bond quality — e.g. coat/mane condition, tack, posture — each built from hand-made materials so
it reads as *care*, not as a stat bar) before that GDD sets visual acceptance criteria. Not
resolved here; flagged so the art bible or that GDD addresses it explicitly rather than
inventing one ad hoc.

(`/gate-check`'s Concept → Systems Design gate requires this section at `rigor: full` — added
2026-11-28 during `/design-review`; the "Weight of Hand" pick itself was made during
`/brainstorm` on 2026-11-07 but had not yet been written up as its own section.)

---

## Core Fantasy

You are the one who raises a legend — both the horse beneath you and the man you become —
while carrying your people's memory forward through every creature fought, story heard, and
game won.

This is not "you are a chosen hero granted power." The tale itself insists on the opposite: a
poor hunter's son whose horse starts as a foal he personally saves from a wolf and raises on
kulan milk. The core fantasy is **earning a legend from its most ordinary beginning** —
every stage of Kerqula's growth and every page of the codex exists because the player did
something specific to earn it, not because a cutscene declared it so. *(Reworded from
"authorship of a legend" 2026-11-28 per `/design-review` — the tale is a largely fixed 5-act
epic, not something the player authors in the sense of diverging or creating; "earning" is
what the mechanics in this document actually deliver, and matches the Elevator Pitch's own
"the one who raises a legend" framing.)*

What the player can do here that they can't do anywhere else: live inside an authentic,
specific, underrepresented mythology (Kazakh, not a fantasy pastiche of it), and watch a
companion's literal physical form change in response to how they played, not a menu choice.

---

## Unique Hook

It's like Shadow of the Colossus's bond with a raised companion, and also an entire authentic
Kazakh epic you live and earn rather than a menu you browse.

"And also" test: a Shadow of the Colossus fan hears "raised companion" and already wants in;
"and also an entire mythology you earn, not read" adds genuine curiosity about *what* that
mythology is, since almost no other game has told this story. The hook is explainable in one
sentence, connected directly to the core fantasy, and it affects gameplay (growth stages gate
real ability, codex unlocks gate real knowledge) rather than being cosmetic.

---

## Player Experience Analysis (MDA Framework)

### Target Aesthetics (What the player FEELS)

| Aesthetic | Priority | How We Deliver It |
| ---- | ---- | ---- |
| **Sensation** (sensory pleasure) | 3 | Pillar 3 weight in tactile hunting/riding/combat; "Weight of Hand" hand-made, pigment-dye palette; ground-adaptive IK on Kerqula's gait |
| **Fantasy** (make-believe, role-playing) | 1 | Raising a legendary horse, becoming a batyr, carrying a people's myth forward |
| **Narrative** (drama, story arc) | 5 | The 5-act Kendebai tale; storyteller-told lore; a seeded hook at the end of every session |
| **Challenge** (obstacle course, mastery) | 6 | Eye-shot marksmanship, mounted boss encounters (giant, lion, witch), mini-game mastery |
| **Fellowship** (social connection) | 4 | The raised bond with Kerqula; reuniting the shepherd boy's family |
| **Discovery** (exploration, secrets) | 2 | ~40-entry codex unlocked via encounter / storyteller / object / mini-game; hub exploration; cosmology (Baiterek, Samruk) |
| **Expression** (self-expression, creativity) | N/A | No customization or creation tools planned — not a design priority for this concept |
| **Submission** (relaxation, comfort zone) | 7 | The early-act day/night life-sim rhythm (hunting, herding, feeding your people) persists as a low-stress baseline through every act (Pillar 5) |

### Key Dynamics (Emergent player behaviors)

- Players will develop a personal, non-fungible attachment to Kerqula's specific growth
  history, since growth-stage *form* tracks their own actions, not a universal timer — stage
  *timing* is act-aligned (see Core Mechanics #1), but what each stage looks and plays like is
  earned. *(Reworded 2026-11-28, round 2, to match the floor/form split added to Pillar 1.)*
- Players will treat codex completion percentages (e.g. "Creatures 6/9") as a secondary
  goal-chain, pulling them into optional storyteller and mini-game content.
- Players will read hunting and riding as skills to master before approaching combat, *if*
  the shared verb layer's guardian-verb transfer holds — **unvalidated**: no guardian verb
  (mounted charge-strike, timed parry, trust/deception check) has been prototyped, so "mastery
  transfers directly into boss encounters" is the design intent, not yet a demonstrated dynamic.
- Players will anticipate each act's dusk/dawn "hook" moment (the swans' riddle, the sea of
  fire) as a deliberate session-ending beat, and plan their next sitting around it.
- Players will register being witnessed — a creature noticing them and reacting — as the
  strongest emotional beat in the game. Added 2026-11-28: this is the strongest signal actually
  observed across the entire verb-layer prototype series, stronger than any combat-feel moment;
  see Core Mechanics #4's witness requirement.

### Core Mechanics (Systems we build)

1. **Companion growth system** — Kerqula advances through act-aligned stages (foal → full
   horse → tulpar) as a **floor**: the story always advances on schedule, and each stage
   unlocks the traversal/combat ability its act requires — that minimum is never withheld by
   under-care. *What* goes beyond that floor (coat, animation quality, and anything Bond gates
   — see below) tracks care, never a timer alone: under-caring yields a visibly lesser,
   less-capable companion at the same stage, but never a blocked act and never a stage that
   looks identical regardless of how it was earned. *(Clarified 2026-11-28, round 2: the floor
   covers story-required capability; Bond covers everything above it — see Pillar 1.)*
2. **Bond system** *(added 2026-11-28 per `/design-review` — this was previously an unnamed,
   load-bearing gap)* — a gating quantity, read by every other system that needs to gate earned
   capability beyond companion growth's floor (above). **Split 2026-11-29, per `/gate-check`'s
   director panel — this was a real contradiction (hunting-marksmanship cleared to proceed now,
   while also needing Bond before aiming could be designed):** Bond's **external read
   interface** — a single normalized gating value every reader queries (range 0–1, **normalized
   against the whole game, not per-act** — confirmed 2026-11-29, so one magnitude stays valid
   for kokpar and aiming-steadiness tuning across every act; monotonic non-decreasing across the
   whole game, read-only to callers) — is fixed now, as a Foundation contract, specifically so
   hunting-marksmanship, kokpar and any other Bond-reading system can proceed against it
   immediately. **Monotonicity confirmed 2026-11-29 as a Foundation rule, not left open for the
   prototype:** Bond itself never drops — under-caring is expressed through slower gain, never a
   fall, and any future "visible neglect" look lives on a separate cosmetic channel (coat, mane,
   tack condition), never on the gating value. **"Never decreases" means through play (added 2026-12-16 per the save/load GDD):** a load that restores an earlier save starts a new timeline and is not a decrease, so restoring a lower value is not an exception to this rule. Only Bond's **internal shape** — whether that
   value is backed by a continuous scalar, a stage enum, or both (a stage that unlocks a scalar
   range) — is an **open question for `/design-system companion-growth`**, resolved once the
   Bond/foal-care prototype reports; this document deliberately does not commit to the internal
   shape. Any system built against the interface before then must not assume which internal
   shape backs it. Two
   independent prototypes converged on the controlling rule before this system was ever named:
   mounted movement's "bond gates capability, never responsiveness" and kokpar's pull/brace
   contest ("magnitude must come from bond/growth, never input rate — a mash-mechanic was
   rejected for this exact reason"). Eye-shot aiming's "charge buys consequence, never accuracy
   or forgiveness" is a related sibling principle, not a third Bond finding — it governs what a
   given draw *does*, while a Bond-gated steadying axis (see Shared verb layer, next) governs
   how steady the player's aim can *be*; the two work together but are not the same rule.
3. **Shared verb layer** — **provisional**, not settled: a shared input/state contract with
   per-verb resolvers (not literally "one system") for hunting, herding, mounted travel, and
   boss combat. All 4 prototypes testing this layer (mounted movement, eye-shot aiming, bow
   weight pass, commitment cost) returned creative-director CONCERNS; the program was closed at
   4 prototypes by director ruling, not because the layer was validated. Known unresolved
   constraints carried into `/design-system`: a Bond-gated steadying axis for aiming (sway
   expressed in world/angular terms, never screen-space pixels — distance-dependent under the
   fixed camera); an on-foot weight floor; the costed draw is instrumentally shown to be
   rationally avoided without a counterbalancing benefit. **Guardian verbs do not exist yet** —
   none of the 3 guardians' required verbs (a mounted charge-strike, a timed parry, a
   trust/deception check) has any prototype evidence. **The Act I wolf fight's combat verb is a
   4th untested verb** (ships in MVP, distinct from the 3 guardian verbs — it is the first
   combat verb to appear in ordinary play, and a candidate host for a guardian verb under the
   rule below). Rule for `/design-system`: any verb a guardian needs must first appear in
   ordinary play (e.g., the wolf fight) before the guardian is built on it — "verb tests are
   cheap" is only true once the verb exists.
4. **Codex unlock service** — **not literally one system**: a thin unlock registry (id,
   condition, idempotent unlock, persistence, review UI) plus four separately-evaluated
   emitters (encounter, storyteller, object, mini-game). The mini-game emitter consumes the
   shared result interface mini-games publish through (see #5 below) rather than defining its
   own schema. All four read from the world-state fact store (see #6, split out below —
   round-1 wrongly implied each hub owned its own). Unlock is always in-fiction; the codex
   screen is for *review*, never for browsing a menu dump. **Required, from the
   codex-through-play and world-state-persistence prototypes:** the storyteller emitter gets
   its own witness behavior (it must remember what the player did and reference it) and must
   never be demoted to a lesser role than a reactive creature; a change only counts toward
   Pillar 2 when it is both witnessed (an NPC/creature/storyteller acknowledges it) and carries
   a stake (something the player cares about) — persistence with neither is not memory. Each
   entry must be classified **enabling** (knowledge the player needs before acting — e.g. a
   mini-game's rules) or **retrospective** (a reward delivered after the fact), with a real
   consequence per class, not just a label: an **enabling** entry must be deliverable in the
   world at or before the player's first need for it, and never gated behind the review
   screen; a **retrospective** entry may live solely in the codex. Classifying every entry is
   an **acceptance criterion** for any story that authors codex content — an unclassified entry
   is not story-complete. This distinction exists because enabling entries are exactly where
   "teaching crowds out play" has already failed twice (codex-through-play, togyzkumalak).
5. **Four national mini-games** — **per-game systems that each publish results through one
   shared result interface** (decided 2026-11-28 per `/design-review`, over forcing a shared
   mounted/aim contract: this matches what was actually built and tested) — but "isolated" was
   overstated in the first revision; two of the four have real dependencies, named below:
   - **Togyzkumalak** — fully separate: a turn-based board-state machine plus a depth-limited
     search AI, with no shared input/movement/aim code at all. Stand-in rules, UNVERIFIED
     pending a native-speaker/federation source check; 9×9 stone structure protected, never a
     tuning knob; a detailed per-move explanation must stay available by default.
   - **Kokpar** — **depends on** the mounted-movement resolver (#3, itself provisional — a
     future change there invalidates kokpar's existing soak results and requires a re-soak) and
     on Bond (#2 — its read interface is fixed now, but contest-strength tuning cannot be
     finalized until Bond's internal shape resolves) for contest-strength magnitude, never input
     rate. Adds a
     new hand-rolled, role-based multi-agent steering AI (turn-aware steering required; naive
     steering measurably fails to contest). Resolved 2026-11-28 to a **toi-framed hybrid**: the
     real-rulebook's placement-inside-circle scoring and Zhekpe-Zhek stalemate restart are
     protected requirements (not yet built); federation apparatus (referees, cards, VAR) is
     stripped; team size is loosened and explicitly stylized, not historical, pending a
     cultural consultant. The soak's "no stalemates" result is scale-dependent (prototype's
     shrunk pitch only, at the prototype's then-fixed 4v4 size) — a re-soak at real
     220m×70m/3m-circle scale, **and at whatever team size the now-loosened ruleset actually
     uses**, is required before treating steering cost or contest behavior as validated at spec.
   - **Baige** — assumed **dependency on** the riding controller (#3); untested. The weight
     floor and "never the structurally weakest rider" requirement (from kokpar's review) apply
     here most directly, since a race makes relative speed central.
   - **Asyk atu** — form not yet sourced or prototyped at all (see MVP note below); relation to
     the aim/steadying verb, if any, is unspecified.
   *(Whether all four should additionally be framed in-fiction as communal/festival **toi**
   set-pieces — following kokpar's resolved toi framing — and whether asyk atu, baige, **and
   togyzkumalak** (aligned with Open Questions, round 2) need the same "which-form" sourcing
   scrutiny kokpar received, are both recorded as open questions — see Open Questions below,
   where this revision adds the actual entry the first draft only pointed at.)*
6. **World-state fact store** *(split out 2026-11-28, round 2 — previously miscast as
   belonging to Hub-based world, which wrongly implied each of the 5 hubs owns its own)* — a
   single persistent, cross-act, save-scoped service: NPCs, creatures and the storyteller write
   witnessed beats into it; the codex service (#4) and hubs both read from it. Hubs render the
   authored land-memory this store holds; they do not each own a separate store. Houses the
   witnessed-deed and stake records Pillar 2 and the codex's witness requirement (#4) both
   depend on.
7. **Hub-based world with authored land-memory** — one hub per act, each visibly carrying
   forward the story's beats and the season (reading from the fact store, #6 above), rather
   than a continuously simulated open world.
8. **Kendebai's progression / batyr-standing system** *(added 2026-11-29 per `/gate-check`'s
   CD-PHASE-GATE — this was a real gap: the Core Fantasy promises growth in "both the horse
   beneath you and the man you become," and Long-Term Progression already names "batyr standing
   (gear, words of power, petition rights)," but no system here owned it)*. Tracks Kendebai's
   own standing (distinct from Kerqula's growth/Bond, #1-2) through gear, words of power earned
   in-fiction, and petition rights, **read from the world-state fact store (#6) — the same
   witnessed-deed and stake records the codex's witness requirement (#4) depends on — added
   2026-11-29 per `/gate-check`'s TD-PHASE-GATE, since #8 named no source for what it reads.**
   **Earning rule, added 2026-11-29 per `/gate-check`'s
   CD-PHASE-GATE — #8 named what standing produces but not what earns it, which is exactly how
   an XP system re-enters under a new name:** standing is earned only through witnessed,
   in-fiction deeds — Pillar 2's witness+stake rule applies here exactly as it does to the codex
   (#4); gear is awarded or gifted in-fiction, never purchased or unlocked with hunt yield or any
   other currency; the player is never shown a single standing number. The Act V batyr-naming
   beat is a **floor** Kendebai reaches on a fixed schedule regardless of earned standing —
   mirroring Companion Growth's own floor/form split (#1) — only what lies beyond that floor is
   earned, never scheduled. ("Words of power" is a new named cultural element — UNVERIFIED
   pending sourcing and a glossary entry, per Pillar 4's sourcing discipline.) **Constrained by
   the Anti-Pillar "NOT a skill tree or XP shop for Kerqula or Kendebai"** — without a named
   system here, that anti-pillar had nothing concrete to constrain, and the genre default (an XP
   tree) would have filled the gap by default. `/map-systems` must list this as its own system.

**Design-order requirements for `/map-systems` and `/design-system`, added 2026-11-29 per
`/gate-check`'s director panel (binding, not advisory):**
- **The shared verb layer (#3), Bond (#2), and the localization pipeline are Foundation/Core
  systems** — design them early, together, not split apart into later per-feature GDDs. The
  verb layer exists specifically to avoid a "two stitched-together games" seam; splitting it
  early would build the seam in.
- **`/design-system companion-growth` (which resolves Bond's shape) and `/design-system
  asyk-atu` must wait for their own prototypes** — a Bond/foal-care prototype and a short asyk
  atu prototype, respectively (see Next Steps). **Decided 2026-11-29: the Bond/foal-care
  prototype runs first, in parallel with the Foundation GDDs above** — Bond is read by nearly
  every other system (growth, aiming, mounted capability, mini-game contest strength), so
  locking its shape on zero evidence is the single most expensive mistake available at this
  phase.
- **May proceed now, without waiting on any prototype:** the world-state fact store (#6), the
  codex unlock service (#4), hub/land-memory (#7), hunting-marksmanship (carrying its prototype
  constraints, and built against Bond's fixed read interface — see #2 — never its
  still-undecided internal shape), togyzkumalak (carrying its own corrections), and **Kendebai's
  progression/batyr-standing system (#8, added 2026-11-29 — it reads only the fact store (#6)
  and the codex (#4), neither of which is Bond- or verb-layer-gated, so it has no blocking
  dependency)**.
- **Kokpar waits on its real-scale re-soak** (already required above) before `/design-system
  kokpar` treats the prototype's steering results as validated at spec.

---

## Player Motivation Profile

### Primary Psychological Needs Served

| Need | How This Game Satisfies It | Strength |
| ---- | ---- | ---- |
| **Autonomy** | Choosing hunt vs. main quest vs. mini-game vs. codex side-path; dialogue and petition wording choices | Core |
| **Competence** | Marksmanship, horsemanship, reading each guardian's pattern, mini-game mastery | Core |
| **Relatedness** | The raised bond with Kerqula; reuniting the shepherd boy's family; cultural relatedness via the codex's sourced real-world notes | Core |

### Player Type Appeal (Bartle Taxonomy)

Bartle's four categories don't fully capture the Quantic Foundry "Story & Discovery" motivation
this game leads with (closer to "Storyteller"/Fantasy-driven); mapped onto Bartle's set:

- [x] **Achievers** (goal completion, collection, progression) — How: codex category
  completion counters, mini-game records, batyr standing
- [x] **Explorers** (discovery, understanding systems, finding secrets) — How: cosmology
  (Baiterek, Samruk), hub secrets, the codex's real-world notes
- [ ] **Socializers** (relationships, cooperation, community) — Minimal by design: single-player,
  no community mechanics
- [ ] **Killers/Competitors** (domination, PvP, leaderboards) — Explicitly excluded (anti-pillar)

### Flow State Design

- **Onboarding curve**: Act I teaches hunting and the day/night rhythm before introducing
  Kerqula, and introduces Kerqula before any boss-scale threat exists.
- **Difficulty scaling**: hunting precision and mounted control ramp per act; guardians escalate
  in verb complexity (the giant: repetition under pressure; the lion: a single timing window;
  the witch: a trust/deception check) rather than raw stat bloat.
- **Feedback clarity**: tactile, weighty hit feedback; visible codex % counters per category;
  a visibly changing model/animation set as Kerqula's growth stage advances.
- **Recovery from failure**: failing a hunt or mini-game costs time, not permanent loss; a
  failed guardian attempt returns to a readable retry point, never a punishing backtrack —
  consistent with Pillar 3's "committed, not punishing" design test.

---

## Core Loop

### Moment-to-Moment (30 seconds)

A grounded, tactile action: draw and loose an arrow for an eye-shot, swing into Kerqula's
saddle, wrestle a wolf's tail, calm a nervous foal — **or a witness beat**: a creature noticing
you and reacting (fleeing, bristling, settling once it recognizes you). Added 2026-11-28 — the
strongest emotional signal across the entire verb-layer prototype series was a witness moment,
not a combat-feel one, and it belongs here as a first-class 30-second beat, not an afterthought.
Feedback comes from weight and precision — a true hit lands differently than a graze — not
from flashy combos. **A binding constraint from the aiming prototypes, carried into
`/design-system hunting-marksmanship` (not yet run — this is a requirement for that session,
not a validated-and-shipped rule): charge buys consequence, never accuracy or forgiveness** —
a longer draw changes what happens on a hit, not whether the shot lands.

### Short-Term (5–15 minutes)

Hunt → carry the kill home → feed a household or Kerqula → talk to someone in camp → maybe a
quick skill check (an asyk toss, a short race). The "one more" pull is a near-miss: almost
landed the eye-shot, almost won the race, the storyteller almost finished the legend before
dusk.

### Session-Level (30–120 minutes)

Early acts run on a day/night cycle — hunt, herd, visit a storyteller, and something waits at
dusk (the swans' riddle). Later acts run on a journey leg — travel to a landmark, face a
guardian or obstacle, return with a trophy. Stopping points land at dawn/dusk or on arrival at
a new hub; the hook into the next session is always a seeded thread (the riddle unanswered,
the sons' lie not yet exposed, one guardian trophy still missing).

### Long-Term Progression

Three visible tracks run in parallel: Kerqula's physical growth (foal → full horse → tulpar,
act-aligned, each stage unlocking real traversal/combat ability), Kendebai's batyr standing
(gear, words of power, petition rights), and codex completion (category counters, e.g.
"Creatures 6/9"). The game's narrative climax is the Act V feast; post-game catches the loose
threads (six swans, the dungeon key, tale variants) for completionists.

### Retention Hooks

- **Curiosity**: an unanswered riddle, an unexplored hub corner, a codex entry whose unlock
  condition hasn't been found yet.
- **Investment**: Kerqula's specific growth history, batyr standing earned through specific
  acts, trophies carried in the saddlebag.
- **Social**: not a design focus — this is a single-player, non-competitive experience by
  design (see Anti-Pillars).
- **Mastery**: marksmanship, horsemanship, guardian patterns, and the four national mini-games.

---

## Game Pillars

### Pillar 1: Miraculous in speed, earned in direction

Kerqula's and Kendebai's growth happens at mythic speed, true to the tale — but *what* they
become tracks the specific acts of care and courage the player performs (kulan milk,
protecting the foal, riding it, each hunt), never a timer or a shortcut purchase.

*Design test*: debating a time-skip vs. growth gated on actual care actions, this pillar picks
gated on care. *Art test* (reworded 2026-11-28, round 2 — see below): no *fully realized*
legendary silhouette before the bond is earned.

**Resolved 2026-11-28 (`/design-review`), refined in round 2:** growth-stage *timing* is
act-aligned — a floor, the story always advances on schedule, and that floor guarantees
whatever traversal/combat capability the act's story requires (see Core Mechanics #1). What
goes *beyond* that floor — the fully realized coat/silhouette, animation quality, and anything
Bond gates (Core Mechanics #2) — is what tracks care. A player who under-cares does not get
blocked from the story and never loses the capability a story beat requires; they get a
visibly lesser, less fully realized Kerqula at the same stage instead — never a stage that
looks and plays identically regardless of how it was earned. The exact numeric line between
"floor capability" and "Bond-gated capability" is deferred to `/design-system
companion-growth`, not settled here.

### Pillar 2: The land remembers your passage, authored not simulated

Camps and the steppe visibly carry forward the story's beats and the seasons — not a
continuous player-choice ledger.

*Design test*: debating a persistent-choice simulation vs. an authored before/after per act,
this pillar picks authored per-act change.

**Required constraint (world-state-persistence prototype, hard `/design-system` rule, added
2026-11-28):** a change only satisfies this pillar when it is **both** witnessed (an NPC,
creature or the storyteller visibly acknowledges it) **and** carries a stake (something the
player cares about) — bare persistence with neither is not memory, and does not count.

### Pillar 3: Weight delivers the spectacle, it doesn't ban it

*(Note, added 2026-11-29 per `/gate-check`'s CD-PHASE-GATE: this pillar's "Weight" is physical
mass and commitment — a different commitment from the Visual Identity Anchor's "Weight of
Hand" (hand-made materiality). Always use the full phrase "Weight of Hand" for the visual rule
in GDDs and the art bible; never shorten it to "weight," or the two will be conflated.)*

Every action feels physical and consequential, including the mythic ones — the giant is
terrifying *because* it has mass, the fire-river *because* the horse's footing is real. **This
applies on foot, not just mounted** (added 2026-11-29 — three verb-layer prototypes in a row
found weight applied unevenly: mounted felt genuinely heavy, on-foot felt instant): the on-foot
weight floor carried in Core Mechanics #3 as a constraint is this pillar's requirement, not an
implementation detail — Pillar 5's standing baseline depends on the ordinary, on-foot verbs
feeling weighted too, not just the mythic mounted ones.

*Design test*: debating a canned invincible set-piece vs. a committed, interruptible action
with real momentum even at mythic scale, this pillar picks committed and interruptible.

### Pillar 4: Myth you earn, and earn true

Culture unlocks through play, never a menu dump — unlock is always in-fiction; the codex is
where you *review* what you've already earned. Named cultural elements survive contact with
production unchanged (Samruk stays Samruk; the water-word stays spoken).

*Design test*: debating renaming or genericizing a named element for convenience vs. keeping it
and solving the convenience problem another way, this pillar picks keeping it. **Tie-breaker
test** (reworded 2026-11-28 — this is a priority rule for trade-off decisions, not a content
target): given a choice between fewer entries delivered in-fiction (as few as 18) or more
delivered by menu (40), this pillar always picks fewer-but-earned. The actual content target
remains ~40 entries (see Content Volume).

**Required mechanism (added 2026-11-28 — this pillar previously had no way to verify itself):**
1. **Sourcing discipline, matching the togyzkumalak/kokpar precedent:** every named cultural
   element is labelled sourced or stand-in/UNVERIFIED at design time; a native-speaker or
   cultural-consultant verification pass is a gate before ship, not before design — prototyping
   and `/design-system` may proceed on labelled-unverified material.
2. **A shared glossary is required, not optional.** Terminology is *already* drifting across
   just two prototypes (kokpar's own review found "kazan" used inconsistently against "Mare
   circle" — an authored-content drift; togyzkumalak's authored spelling is "tuzdyq", though one
   playtester's quote in that prototype's report used "tuzdyk" — a single tester's spelling, not
   a second authored variant, but still exactly the kind of drift the glossary exists to catch
   before it becomes one). One canonical spelling per term, per script (kk-Cyrillic/kk-Latin/
   ru/en), with its source, is required before any further mini-game or codex-entry content is
   authored. **Owners assigned 2026-11-28, round 2** (this pillar previously left the glossary
   itself unowned a second time — "TBD" is not an owner): **narrative-director owns the
   canonical term content and its sourcing; localization-lead owns the glossary's structure,
   per-script forms, and the translation/native-speaker review chain** (see Market Risks). Both
   flag before any new named element enters `/design-system`; the glossary may hold UNVERIFIED
   entries consistent with the sourcing-discipline rule above (#1) — "canonical" here means
   *consistent*, not yet *verified*.
3. **Source-language decision: RESOLVED 2026-11-29** (user's call, at the Concept → Systems
   Design gate) — **Kazakh is the canonical source language.** A term's authoritative form is
   authored/sourced in Kazakh first; Russian and English forms are translations of it, never
   the other way around. This matches this pillar's own premise that Kazakh is the authentic
   original, and must be in place before the localization system's GDD (and any Narrative/UI
   GDD that defines string or glossary data) is written — see Core Mechanics for the
   localization pipeline as a Foundation system.

### Pillar 5: The ordinary never leaves

The sim verbs — hunting, herding, feeding your people — stay available and meaningful through
every act, including the mythic ones, so legendary moments land against a standing baseline
rather than replacing it.

*Design test*: debating dropping the life-sim layer once the quest escalates vs. keeping it
reachable throughout, this pillar picks keeping it reachable.

### Anti-Pillars (What This Game Is NOT)

- **NOT open-world checklist density or map-icon bloat**: would compromise Pillar 2 (authored
  land-memory) and Pillar 5 (a legible, ordinary baseline).
- **NOT a skill tree or XP shop for Kerqula or Kendebai**: would compromise Pillar 1 (growth
  tracks care, not currency).
- **NOT an educational product** — not a language course, not a museum exhibit: would
  compromise Pillar 4 (myth is earned by playing, not taught at you).

**MDA ranking recorded to prevent silent drift** (reflowed 2026-11-28, round 2, to fix a
Markdown line-wrap that rendered as an accidental blockquote): Fantasy, then Discovery, then
Sensation, then Fellowship, then Narrative, then Challenge, then Submission, in that priority
order. Pillar 3's weight-first instinct must not be allowed to reorder production toward
Challenge-first by default.

---

## Inspiration and References

| Reference | What We Take From It | What We Do Differently | Why It Matters |
| ---- | ---- | ---- | ---- |
| Red Dead Redemption 2 | Grounded, tactile frontier-life feel | A mythic Kazakh epic is layered on top, not a sandbox crime story | Validates that grounded weight and open-world-adjacent life-sim can coexist with real narrative stakes |
| Shadow of the Colossus | A single raised companion (Agro) as emotional anchor | The companion's growth is itself a mechanical system (foal → tulpar), not a static ally | Validates the bond-with-one-companion hook as a proven driver of attachment |
| Assassin's Creed Odyssey | A discovery-driven exploration and knowledge layer | The knowledge layer (the codex) is earned through play, never toured passively | Validates that a knowledge layer sells discovery-oriented players |
| Hades | Genuinely weighty, physical-feeling action despite a fixed/locked isometric camera | We apply the same fixed-camera discipline to a mounted companion and grounded hunting, not just melee combat | Shows that physical weight (Pillar 3) can land under a fixed camera — compatible with, not proof of, this project's own "Weight of Hand" visual anchor, which remains untested (see Visual Identity Anchor) |

**Non-game inspirations**: the Kazakh epic "Kerqula atty Kendebai" itself (source text and
scene notes); Kazakh nomadic material culture (yurts, kerege lattice framing, dombyra and
kobyz music); Kazakh national games (asyk atu, kokpar, togyzkumalak, baige).

---

## Target Player Profile

| Attribute | Detail |
| ---- | ---- |
| **Age range** | 16–35 |
| **Gaming experience** | Mid-core |
| **Time availability** | 30–90 minute sessions on weeknights (up to 120 min in later acts), longer sessions on weekends |
| **Platform preference** | PC (Steam / Epic) |
| **Current games they play** | Red Dead Redemption 2, Assassin's Creed Odyssey, Divinity: Original Sin 2, Stardew Valley |
| **What they're looking for** | Authentic cultural immersion and an earned emotional bond, not available elsewhere |
| **What would turn them away** | Menu-dumped lore, PvP or competitive pressure, a companion that turns out to be cosmetic only |

---

## Technical Considerations

| Consideration | Assessment |
| ---- | ---- |
| **Recommended Engine** | Godot — the user's existing preference, already pinned at 4.7 in this repo; TD-FEASIBILITY review confirmed nothing in this concept requires Unity or Unreal, and the hub-based world removes Unreal's main large-world-tooling advantage |
| **Key Technical Challenges** | Mounted quadruped **animation integration** across 3 growth-stage morphologies (controller *logic* was validated cheaply in one prototype session; the real cost is matching gait/IK to code-driven rate-limited turns and a brake, now also needing per-Bond-tier visual readability — see Technical Risks); bespoke animation with no asset-store fit for the "Weight of Hand" style; togyzkumalak's search and kokpar's steering are both measured, but neither is simply "cheap": togyzkumalak's deeper search exceeds a typical frame budget run synchronously (needs threading/time-slicing), and kokpar's cost figures are scoped to the prototype's pitch and team size, not validated at spec — difficulty calibration, rules verification and kokpar's real-scale re-soak all remain open (see Technical Risks); a trilingual (kk/ru/en) content pipeline with Kazakh-Cyrillic font coverage **sample-checked, not yet verified** (one text sample, system-font fallback, Linux only — a custom font, Windows export and text-expansion check are still required); a shared verb layer across hunting/herding/combat to avoid a "two stitched-together games" seam — **provisional, see Core Mechanics #3** |
| **Art Style** | 2.5D — 3D models and environments with a fixed/constrained camera angle (Hades / Octopath Traveler style, confirmed with the user 2026-11-07, correcting an earlier unconfirmed free-3rd-person-3D assumption). "Weight of Hand": hand-crafted, kerege-lattice shape language; natural pigment-dye color palette |
| **Art Pipeline Complexity** | High (custom 3D, bespoke quadruped animation across 3 morphologies, no asset-store shortcuts fit the style) |
| **Audio Needs** | Moderate-to-heavy — küi/kobyz-driven adaptive score, culturally sourced SFX |
| **Networking** | None (single-player) |
| **Content Volume** | 5 acts/hubs, ~40 codex entries, 4 mini-games, 3 boss guardians plus the mare-foal thief sequence, 3 companion growth stages; roughly 15–25+ hours for a focused playthrough. **Unsized additions found by prototyping, to be sized at `/map-systems`** (added 2026-11-28): a toi/festival content unit (kokpar's resolved in-fiction setting — possibly shared with baige and other games, see Core Mechanics #5); two separate teaching systems (kokpar's control-literacy need and togyzkumalak's rules-teaching need are explicitly NOT one shared framework); the Zhekpe-Zhek stalemate-restart procedure (protected real-rule scope, unbuilt) |
| **Procedural Systems** | None planned — all content is hand-authored, consistent with Pillar 2 ("authored, not simulated") |

---

## Risks and Open Questions

### Design Risks

- The sim/mythic tonal shift (Pillar 5) could still feel disjointed if the shared verb layer
  isn't committed to early in architecture.
- Reading the three guardians as bespoke multi-phase encounters instead of verb-tests would
  quietly reintroduce the "two registers" problem the technical-director flagged. **Sharpened
  2026-11-28:** "verb-tests are cheap" is only true once the verbs exist — none of the 3
  guardians' required verbs (mounted charge-strike, timed parry, trust/deception check) has
  any prototype evidence yet, nor does the Act I wolf fight's combat verb (MVP). The ADR
  (Open Questions, below) must require any guardian verb to first appear in ordinary play.

### Technical Risks

- **Mounted controller — split 2026-11-28, now that it's partly measured.** Controller *logic*
  (direct-direction input, speed-gated turn rate, opposed-input braking) was validated cheaply
  in a single prototype session — about 3-6 weeks of production work, not months. The real
  cost moved to **animation integration**: matching a quadruped rig's gait/IK to the
  code-driven, rate-limited turns and brake, across 3 morphologies, now also needing each
  Bond level/range (see Core Mechanics #2) to be *visually readable* — about 1.5-3 months for the
  foal and horse together (tulpar deferred to Alpha tier, where it already sits by scope). An
  ADR is needed first: code-driven movement with animation matching, vs. root motion. **Deadline
  corrected 2026-11-29, per `/gate-check`'s TD-PHASE-GATE:** previously due "before
  `/design-system companion-growth` is finalized," which is too late now that the shared verb
  layer (which includes this mounted-movement resolver) is a Foundation system designed first —
  due instead **before the shared verb layer GDD's movement section is approved**.
- Bespoke quadruped animation across 3 morphologies (foal, horse, tulpar), with no
  asset-store shortcut matching the chosen art style.
- **AI costs — corrected 2026-11-28, the original framing overstated compute and understated
  what's actually still open.** Togyzkumalak's plain depth-limited search is cheap and measured
  (~0.1ms at depth 1, ~76-100ms at depth 5) — **refined round 2:** this is measured, not
  "retired" as risk — depth 3 and depth 5 both exceed a typical per-frame AI budget if run
  synchronously on the main thread, so the shipped AI needs to run off the frame-critical path
  (a background thread, time-sliced, or an in-fiction "thinking" beat), and search depth is
  itself a difficulty-tuning knob, not a fixed cost. What remains open: difficulty calibration
  (untested against real human play), the rules themselves are UNVERIFIED stand-ins pending a
  native-speaker/federation check, and session length couples to AI strength (solve via a mercy
  rule, never fewer than 9 stones). Kokpar's hand-rolled role-based steering AI is validated at
  **prototype pitch scale and prototype (4v4) team size only** (~66µs average per tick, 936µs
  peak) — a re-soak at the real 220m×70m/3m-circle scale **and at whatever team size the
  now-loosened, stylized ruleset actually settles on** is required before treating either "no
  stalemates" or the cost figures as validated at spec, and the real rulebook's Zhekpe-Zhek
  stalemate-restart procedure is protected, unbuilt scope this document did not previously
  mention. Asyk atu and baige have zero AI/mechanic validation of any kind.
- Kazakh-Cyrillic font coverage and text-expansion-tolerant UI must be solved before the first
  screen is built, or a later font/layout retrofit breaks every screen. **Corrected 2026-11-28:
  the font-coverage claim elsewhere in this document was "sample-checked" (one text sample,
  system-font fallback, Linux editor only), not "verified"** — a custom font, a Windows export,
  and a text-expansion/line-break check are still required. **Owner assignment, round 2:** no
  individual is named at concept stage, but the producer is responsible for assigning one (likely
  ui-programmer, working with localization-lead) before the first UI story — this was left as a
  dangling "no owner assigned yet" in the first revision pass.
- The confirmed fixed/constrained 2.5D camera (vs. the earlier unconfirmed free 3rd-person 3D
  assumption) partially reduces — but does not eliminate — the quadruped animation-fidelity
  bar above; a locked camera angle is more forgiving of imperfect rigs at a distance, but
  3 growth-stage morphologies still need bespoke animation. **Kokpar-specific addition:** a
  220m pitch does not obviously fit this fixed-camera discipline; kokpar needs its own camera
  behaviour (e.g. following the carcass/scrum), not yet designed.
- ~~The installed Godot editor version versus the pinned 4.7 reference is **NOT DETERMINED**~~
  **RESOLVED** (corrected 2026-11-28 — this was stale): `docs/engine-reference/godot/VERSION.md`
  confirms 4.7.2 installed, matching the 4.7 pin, verified via `/setup-engine` §3 on
  2026-11-07. IK (`SkeletonModifier3D`) and the Shader Baker are both available. Remaining,
  smaller follow-ups: whether Godot's restored IK modifiers give acceptable quadruped foot
  placement is still an open spike (owner: technical-artist, 1-2 days), and the CI command in
  `coding-standards.md` assumes a bare `godot` binary on PATH, which a Flatpak install does not
  provide — a devops-engineer fix needed before the first production story, not before
  `/map-systems`.
- **New, added 2026-11-28:** no Windows export or run has been validated yet — all evidence to
  date is from a Linux Flatpak editor. Add a first-Windows-export validation pass before
  Vertical Slice.

### Market Risks

- Niche cultural subject matter in a crowded action-adventure genre — a real differentiator,
  but one that needs deliberate visibility and marketing work, not organic genre discovery.
- Cultural-authenticity stakes mean machine-translated Kazakh or Russian text is not a polish
  defect but a credibility-ending one — native-speaker translation and review is a real budget
  line, not an afterthought. **Sharpened 2026-11-28, owner assigned round 2:** this has grown
  from one budget line into several separate gated dependencies — togyzkumalak's rules check
  (before its next playtest), kokpar's form/team-size/terminology check (before ship), and
  general kk/ru translation review — matching Pillar 4's glossary split:
  **narrative-director owns sourcing the content for each check; localization-lead owns running
  the actual translation/native-speaker review chain.** The producer tracks both as gating
  dependencies against the schedule.

### Scope Risks

- The full vision (4 mini-games, 3 guardians, 5 acts, ~40 codex entries) now targets a 3–5
  year solo timeline rather than the originally hoped-for 1–2 years, per both the
  technical-director's and producer's independent reviews. **Note added 2026-11-28:** this
  headline range still holds after 8 concept prototypes, but it has no velocity data behind it
  (8 single-session prototypes don't calibrate production speed) — re-baseline from actual Act
  I velocity once it exists, and watch the MVP/Vertical-Slice end of the range in particular,
  since the untested aim-layer and Bond system both sit on that critical path.
- The "last 10%" (store page, settings, controller support, localization QA) is unbudgeted in
  every estimate produced so far and should be reserved as its own phase regardless of which
  tier ships. **Added 2026-11-28:** also add Windows export validation and the Flatpak/CI
  toolchain (gdUnit4, export templates) to this list explicitly.
- ~~**Added 2026-11-28:** "every tier is a complete, shippable product" (see Scope Tiers) is not
  true for Alpha...~~ **RESOLVED, round 2:** fixed directly in Scope Tiers below (Alpha is now
  explicitly labelled an internal milestone, not a shippable fallback).
- **Added 2026-11-28, round 2:** the new unsized content found by prototyping (the toi/festival
  content unit, two separate teaching systems, the Zhekpe-Zhek restart — see Content Volume in
  Technical Considerations) is new scope beyond this document's original estimates — any of
  these may push the MVP/Vertical-Slice timeline ranges above once sized at `/map-systems`.

### Open Questions

- Should the three guardians be built strictly as tests of the shared verb layer (cheap) or as
  bespoke encounters (expensive)? Resolve via an ADR before any guardian is implemented
  (`/create-architecture`, `/architecture-decision`). **Sharpened 2026-11-28:** the ADR should
  explicitly require that any verb a guardian needs is added to the shared layer and
  demonstrated in ordinary play (e.g. the wolf fight) before the guardian is built on it —
  otherwise "verb test" is cheap in name only.
- Cyrillic-only, or Cyrillic plus Latin, Kazakh orthography for in-game text? Needs a
  deliberate decision before UI text is authored.
- Should the three languages ship simultaneously at launch, or staged (pipeline built at MVP,
  content staged — Kazakh and English first, Russian as a post-launch update)? Flagged by the
  producer; not yet decided.
- ~~Source-language decision: which language is a term's canonical form authored in first?~~
  **RESOLVED 2026-11-29** — see Pillar 4: Kazakh is the canonical source language.
- ~~What is the actual installed Godot editor version?~~ **RESOLVED 2026-11-28** — see
  Technical Risks above; 4.7.2 confirmed.
- **New, added 2026-11-28 (ai-programmer, technical-director):** what is the real-scale
  behaviour of kokpar's steering AI (220m×70m, placed-inside scoring, the Zhekpe-Zhek
  restart)? A re-soak is required before `/design-system kokpar` treats the prototype's
  results as validated at spec.
- **New, added 2026-11-28 (narrative-director):** asyk atu and baige have not had the
  "which-form" sourcing scrutiny kokpar received (modern-codified vs. traditional/festival), and
  **togyzkumalak hasn't either** (added round 2 — the first draft of this bullet named only
  asyk atu and baige, while Core Mechanics #5 separately said togyzkumalak "hasn't been checked"
  too; both should name the same three) — needed before `/map-systems` freezes all four
  national games as uniform.
- **Added 2026-11-28, round 2 — this was previously only a dangling cross-reference in Core
  Mechanics #5 with no actual entry here:** should all four national mini-games additionally be
  framed in-fiction as communal/festival **toi** set-pieces (following kokpar's resolved toi
  framing), rather than four separate standalone mini-game screens? Recorded for `/map-systems`
  to size, not decided here.

---

## MVP Definition

**Core hypothesis**: Players find grounded hunting-and-riding intrinsically satisfying, and
raising Kerqula from a foal creates a bond strong enough to carry them into the wider quest.
**Both halves need a pass/fail signal before Vertical Slice (added 2026-11-28):** hunting has
partial evidence (4 prototypes, all CD CONCERNS — presentational weight holds, the commitment
trade-off does not yet); the **bond half has zero prototype evidence** — no session has tested
foal care or Bond at all. State an explicit signal for it (e.g.: do players name or
unprompted-protect the foal; is Bond's effect on capability visible to a naive player).

**Required for MVP** — **all 3 items below are unvalidated critical-path risk** (corrected
round 2: the original flag only named items 1 and 3, but item 2's Bond dependency is at least
as unvalidated as either), flagged 2026-11-28, not newly added scope:
1. On-foot and mounted character controller, with hunting (eye-shot marksmanship) and the
   Act I wolf encounter. **The wolf encounter's combat verb has no prototype evidence** — it is
   a 4th untested verb, distinct from (and the first in ordinary play ahead of) the 3 guardian
   verbs (see Core Mechanics #3, Open Questions).
2. Kerqula's foal-stage growth, tied to specific care actions (kulan milk, riding, protecting).
   **The Bond system this depends on (Core Mechanics #2) is itself undesigned and untested —
   this is the MVP's single biggest unvalidated item.** A short Bond/foal-care prototype is
   recommended before `/design-system companion-growth` locks this in.
3. One mini-game (asyk atu) and the first in-fiction codex unlocks (Act I's 9 entries).
   **Decision (2026-11-28, `/design-review`): keep asyk atu, but mark it explicitly
   unvalidated — it is the one national game of the four with zero prototyping, while the two
   that ARE validated (togyzkumalak, kokpar) are excluded from MVP below.** Run a short, cheap
   asyk atu prototype before `/design-system asyk-atu` to close this gap — do not treat its
   MVP inclusion as de-risked by the other prototypes' results, which don't transfer to it.

**Explicitly NOT in MVP** (defer to later):
- Acts II–V, the remaining 3 mini-games (togyzkumalak, kokpar, baige), the 3 boss guardians,
  and the remaining ~31 codex entries
- Full trilingual content — the MVP ships pipeline-ready, but language staging is an open
  question above, not yet decided

### Scope Tiers

**Corrected 2026-11-29 per `/gate-check`'s PR-PHASE-GATE** — only **Vertical Slice** and **Full
Vision** are genuinely complete, shippable products with a real ending. **MVP is Act I systems
only with no ending** (it stops mid-story) and **Alpha** ships "placeholder" and "rough"
content by its own description — both are internal milestones, not shipping candidates. Treat
**Vertical Slice as the first real fallback** if the full timeline doesn't land.

**MVP/Vertical-Slice timelines are not yet re-estimated against this review's findings**
(flagged by the producer): the ~10–14 / ~12–18 month figures predate four critical-path items
being confirmed as having zero prototype evidence (Bond/foal-care, asyk atu, the wolf-fight
verb) and the new unsized scope this review found (toi/festival unit, two teaching systems,
Zhekpe-Zhek). Re-estimate once `/map-systems` sizes the new scope and the Bond prototype
reports — do not treat these figures as a firm commitment until then.

| Tier | Content | Features | Timeline |
| ---- | ---- | ---- | ---- |
| **MVP** (internal milestone, no ending) | Act I systems only | Hunting, foal-stage Kerqula, the wolf fight, asyk atu, 9 codex entries — **the bond half and the wolf-fight combat verb are unvalidated, see MVP Definition above** | ~10–14 months (unestimated against new scope, see above) |
| **Vertical Slice** (first real shipping candidate) | Act I complete, ending at scene 7 "Departure" | A real ending — Kendebai is named a batyr and rides out; a complete short-game arc | ~12–18 months (unestimated against new scope, see above) |
| **Alpha** (internal milestone) | All 5 hubs playable | Placeholder guardian encounters, partial codex, rough mini-games — **not independently shippable** | ~24–36 months |
| **Full Vision** (shippable) | All 5 acts polished | 40 codex entries, 4 mini-games, 3 guardians plus the thief sequence, full post-game | 36–60 months |

---

## Next Steps

**Rewritten 2026-11-28, round 2 — the list below was still the generic post-brainstorm
template and didn't reflect anything the 8 concept prototypes or this document's two
`/design-review` rounds had actually found.**

- [x] Engine configured (`/setup-engine` → Godot 4.7, GDScript)
- [x] 8 concept prototypes run (mounted movement, eye-shot aiming, bow weight pass, commitment
      cost, world-state persistence, codex-through-play, togyzkumalak, kokpar) — see
      `prototypes/index.md`
- [x] `/design-review` of this document, 2 rounds (2026-11-28) — Visual Identity Anchor added,
      Bond system named, verb layer/codex/mini-games sections corrected, MVP critical-path
      risk flagged, kokpar's form resolved
- [x] `/gate-check` (Concept → Systems Design), 2026-11-29 — verdict CONCERNS (no blockers), full
      4-director panel; see `production/gate-checks/` for the full report and
      `production/risk-register.md` for the open questions it surfaced, now tracked with owners
- [x] Source-language decision resolved (Kazakh) and Bond-prototype-timing decision made (runs
      first, parallel with Foundation GDDs) — both at the gate, see Pillar 4 and below
- [ ] **Producer assigns the font-coverage follow-up owner** before the first UI story (see
      Technical Risks) — the glossary and the cultural-verification review chain already have
      named owners (Pillar 4, Market Risks)
- [ ] **Run the Bond/foal-care prototype first, in parallel with the Foundation GDDs below**
      (decided 2026-11-29 — companion-growth's biggest unvalidated item, and Bond is read by
      nearly every other system) — then a short asyk atu prototype (the MVP's only mini-game,
      currently zero evidence) before `/design-system asyk-atu`
- [ ] **Re-soak kokpar's steering AI at real scale** (220m×70m, 3m placed-inside circles, and
      whatever team size the toi-hybrid ruleset settles on) before `/design-system kokpar`
- [ ] Decompose concept into systems (`/map-systems`) — carrying forward every constraint named
      in this document's Core Mechanics, Pillars, Risks and Open Questions sections, **in this
      order: Foundation systems first (shared verb layer, Bond, localization pipeline, world-state
      fact store, codex registry) — alongside the Bond prototype above — then the
      Kendebai-progression system (Core Mechanics #8), then systems that may proceed without a
      prototype (hub/land-memory, hunting-marksmanship, togyzkumalak), then asyk atu and kokpar
      once their prototypes/re-soak land**
- [ ] Design each system (`/design-system [system-name]`) — use prototype learnings in Tuning
      Knobs and Formulas sections
- [ ] Build vertical slice in Pre-Production (`/vertical-slice`) — validate full game loop
      before committing to Production
- [ ] Validate core loop with playtest (`/playtest-report`)
- [ ] Plan first milestone (`/sprint-plan new`)
