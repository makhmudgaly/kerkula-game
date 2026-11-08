# Game Concept: Qarasu

*Created: 2026-11-07*
*Status: Draft*

---

## Elevator Pitch

> It's a grounded nomadic life-sim where you hunt, herd, play the national games and raise a
> wild foal into a legendary horse — and also an authentic Kazakh epic that pulls you into a
> mythic underworld quest, taught entirely through what you do, never through a menu.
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
| **Session Length** | 30–90 min — day/night cycles in early acts, journey-legs in later acts |
| **Monetization** | Premium (one-time purchase; not yet validated against market research) |
| **Estimated Scope** | Large (36–60 months, solo) |
| **Comparable Titles** | Red Dead Redemption 2, Shadow of the Colossus, Assassin's Creed Odyssey (bond/weight feel); Hades (camera/presentation) |

---

## Core Fantasy

You are the one who raises a legend — both the horse beneath you and the man you become —
while carrying your people's memory forward through every creature fought, story heard, and
game won.

This is not "you are a chosen hero granted power." The tale itself insists on the opposite: a
poor hunter's son whose horse starts as a foal he personally saves from a wolf and raises on
kulan milk. The core fantasy is **authorship of a legend from its most ordinary beginning** —
every stage of Kerqula's growth and every page of the codex exists because the player did
something specific to earn it, not because a cutscene declared it so.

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
| **Sensation** (sensory pleasure) | 3 | "Weight of Hand" tactile hunting/riding/combat; hand-painted, pigment-dye palette; ground-adaptive IK on Kerqula's gait |
| **Fantasy** (make-believe, role-playing) | 1 | Raising a legendary horse, becoming a batyr, carrying a people's myth forward |
| **Narrative** (drama, story arc) | 5 | The 5-act Kendebai tale; storyteller-told lore; a seeded hook at the end of every session |
| **Challenge** (obstacle course, mastery) | 6 | Eye-shot marksmanship, mounted boss encounters (giant, lion, witch), mini-game mastery |
| **Fellowship** (social connection) | 4 | The raised bond with Kerqula; reuniting the shepherd boy's family |
| **Discovery** (exploration, secrets) | 2 | ~40-entry codex unlocked via encounter / storyteller / object / mini-game; hub exploration; cosmology (Baiterek, Samruk) |
| **Expression** (self-expression, creativity) | N/A | No customization or creation tools planned — not a design priority for this concept |
| **Submission** (relaxation, comfort zone) | 7 | The early-act day/night life-sim rhythm (hunting, herding, feeding your people) persists as a low-stress baseline through every act (Pillar 5) |

### Key Dynamics (Emergent player behaviors)

- Players will develop a personal, non-fungible attachment to Kerqula's specific growth
  history, since growth tracks their own actions rather than a universal timer.
- Players will treat codex completion percentages (e.g. "Creatures 6/9") as a secondary
  goal-chain, pulling them into optional storyteller and mini-game content.
- Players will read hunting and riding as skills to master before approaching combat, since
  the shared verb layer means mastery transfers directly into boss encounters.
- Players will anticipate each act's dusk/dawn "hook" moment (the swans' riddle, the sea of
  fire) as a deliberate session-ending beat, and plan their next sitting around it.

### Core Mechanics (Systems we build)

1. **Companion growth system** — Kerqula advances through act-aligned stages (foal → full
   horse → tulpar); each stage unlocks a real traversal/combat ability, not a cosmetic change.
2. **Shared verb layer** — one input/state/hit-resolution system serving hunting, herding,
   mounted travel, and boss combat alike; guardians are built as tests of these grounded verbs
   (a mounted charge, a timed parry, a trust-and-strike check), not bespoke subsystems.
3. **Codex unlock service** — a single data-driven system with four unlock emitters (encounter,
   storyteller, object, mini-game) feeding one reviewable, in-menu codex. Unlock is always
   in-fiction; the codex screen is for *review*, never for browsing a menu dump.
4. **Four national mini-games** — asyk atu, togyzkumalak, kokpar, baige — each a small
   standalone system, built on the shared verb layer wherever possible (baige reuses the riding
   controller; kokpar reuses mounted/carry verbs).
5. **Hub-based world with authored land-memory** — one hub per act, each visibly carrying
   forward the story's beats and the season, rather than a continuously simulated open world.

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
saddle, wrestle a wolf's tail, calm a nervous foal. Feedback comes from weight and precision —
a true hit lands differently than a graze — not from flashy combos.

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
gated on care. *Art test*: Kerqula's model, coat and animation must visibly reflect care stage —
no legendary silhouette before the bond is earned.

### Pillar 2: The land remembers your passage, authored not simulated

Camps and the steppe visibly carry forward the story's beats and the seasons — not a
continuous player-choice ledger.

*Design test*: debating a persistent-choice simulation vs. an authored before/after per act,
this pillar picks authored per-act change.

### Pillar 3: Weight delivers the spectacle, it doesn't ban it

Every action feels physical and consequential, including the mythic ones — the giant is
terrifying *because* it has mass, the fire-river *because* the horse's footing is real.

*Design test*: debating a canned invincible set-piece vs. a committed, interruptible action
with real momentum even at mythic scale, this pillar picks committed and interruptible.

### Pillar 4: Myth you earn, and earn true

Culture unlocks through play, never a menu dump — unlock is always in-fiction; the codex is
where you *review* what you've already earned. Named cultural elements survive contact with
production unchanged (Samruk stays Samruk; the water-word stays spoken).

*Design test*: debating renaming or genericizing a named element for convenience vs. keeping it
and solving the convenience problem another way, this pillar picks keeping it. Content floor:
18 entries delivered in-fiction beats 40 delivered by menu.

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

**MDA ranking recorded to prevent silent drift**: Fantasy > Discovery > Sensation > Fellowship
> Narrative > Challenge > Submission. Pillar 3's weight-first instinct must not be allowed to
reorder production toward Challenge-first by default.

---

## Inspiration and References

| Reference | What We Take From It | What We Do Differently | Why It Matters |
| ---- | ---- | ---- | ---- |
| Red Dead Redemption 2 | Grounded, tactile frontier-life feel | A mythic Kazakh epic is layered on top, not a sandbox crime story | Validates that grounded weight and open-world-adjacent life-sim can coexist with real narrative stakes |
| Shadow of the Colossus | A single raised companion (Agro) as emotional anchor | The companion's growth is itself a mechanical system (foal → tulpar), not a static ally | Validates the bond-with-one-companion hook as a proven driver of attachment |
| Assassin's Creed Odyssey | A discovery-driven exploration and knowledge layer | The knowledge layer (the codex) is earned through play, never toured passively | Validates that a knowledge layer sells discovery-oriented players |
| Hades | Genuinely weighty, physical-feeling action despite a fixed/locked isometric camera | We apply the same fixed-camera discipline to a mounted companion and grounded hunting, not just melee combat | Validates that "Weight of Hand" (Pillar 3) does not require a free 3D camera to land |

**Non-game inspirations**: the Kazakh epic "Kerqula atty Kendebai" itself (source text and
scene notes); Kazakh nomadic material culture (yurts, kerege lattice framing, dombyra and
kobyz music); Kazakh national games (asyk atu, kokpar, togyzkumalak, baige).

---

## Target Player Profile

| Attribute | Detail |
| ---- | ---- |
| **Age range** | 16–35 |
| **Gaming experience** | Mid-core |
| **Time availability** | 30–90 minute sessions on weeknights, longer sessions on weekends |
| **Platform preference** | PC (Steam / Epic) |
| **Current games they play** | Red Dead Redemption 2, Assassin's Creed Odyssey, Divinity: Original Sin 2, Stardew Valley |
| **What they're looking for** | Authentic cultural immersion and an earned emotional bond, not available elsewhere |
| **What would turn them away** | Menu-dumped lore, PvP or competitive pressure, a companion that turns out to be cosmetic only |

---

## Technical Considerations

| Consideration | Assessment |
| ---- | ---- |
| **Recommended Engine** | Godot — the user's existing preference, already pinned at 4.7 in this repo; TD-FEASIBILITY review confirmed nothing in this concept requires Unity or Unreal, and the hub-based world removes Unreal's main large-world-tooling advantage |
| **Key Technical Challenges** | Mounted quadruped locomotion across 3 growth-stage morphologies (2–4 months of iteration alone, per TD review); bespoke animation with no asset-store fit for the "Weight of Hand" style; togyzkumalak and kokpar AI opponents built from scratch; a trilingual (kk/ru/en) content pipeline with verified Kazakh-Cyrillic font coverage; a shared verb layer across hunting/herding/combat to avoid a "two stitched-together games" seam |
| **Art Style** | 2.5D — 3D models and environments with a fixed/constrained camera angle (Hades / Octopath Traveler style, confirmed with the user 2026-11-07, correcting an earlier unconfirmed free-3rd-person-3D assumption). "Weight of Hand": hand-crafted, kerege-lattice shape language; natural pigment-dye color palette |
| **Art Pipeline Complexity** | High (custom 3D, bespoke quadruped animation across 3 morphologies, no asset-store shortcuts fit the style) |
| **Audio Needs** | Moderate-to-heavy — küi/kobyz-driven adaptive score, culturally sourced SFX |
| **Networking** | None (single-player) |
| **Content Volume** | 5 acts/hubs, ~40 codex entries, 4 mini-games, 3 boss guardians plus the mare-foal thief sequence, 3 companion growth stages; roughly 15–25+ hours for a focused playthrough |
| **Procedural Systems** | None planned — all content is hand-authored, consistent with Pillar 2 ("authored, not simulated") |

---

## Risks and Open Questions

### Design Risks

- The sim/mythic tonal shift (Pillar 5) could still feel disjointed if the shared verb layer
  isn't committed to early in architecture.
- Reading the three guardians as bespoke multi-phase encounters instead of verb-tests would
  quietly reintroduce the "two registers" problem the technical-director flagged.

### Technical Risks

- The mounted controller's feel is a high-iteration problem, not a fixed implementation task —
  the top pillar depends on it (2–4 months minimum, per TD-FEASIBILITY, citing Shadow of the
  Colossus/RDR2-level effort).
- Bespoke quadruped animation across 3 morphologies (foal, horse, tulpar), with no
  asset-store shortcut matching the chosen art style.
- Togyzkumalak and kokpar both need AI built from scratch (minimax/heuristic tuning for
  togyzkumalak; multi-agent mounted steering for kokpar) — open-ended tuning risk, not
  schedulable as a fixed story.
- Kazakh-Cyrillic font coverage and text-expansion-tolerant UI must be solved before the first
  screen is built, or a later font/layout retrofit breaks every screen.
- The confirmed fixed/constrained 2.5D camera (vs. the earlier unconfirmed free 3rd-person 3D
  assumption) partially reduces — but does not eliminate — the quadruped animation-fidelity
  bar above; a locked camera angle is more forgiving of imperfect rigs at a distance, but
  3 growth-stage morphologies still need bespoke animation.
- The installed Godot editor version versus the pinned 4.7 reference is **NOT DETERMINED**
  (`docs/engine-reference/godot/VERSION.md`); IK (`SkeletonModifier3D`) and the Shader Baker
  both depend on being on Godot 4.5/4.6+.

### Market Risks

- Niche cultural subject matter in a crowded action-adventure genre — a real differentiator,
  but one that needs deliberate visibility and marketing work, not organic genre discovery.
- Cultural-authenticity stakes mean machine-translated Kazakh or Russian text is not a polish
  defect but a credibility-ending one — native-speaker translation and review is a real budget
  line, not an afterthought.

### Scope Risks

- The full vision (4 mini-games, 3 guardians, 5 acts, ~40 codex entries) now targets a 3–5
  year solo timeline rather than the originally hoped-for 1–2 years, per both the
  technical-director's and producer's independent reviews.
- The "last 10%" (store page, settings, controller support, localization QA) is unbudgeted in
  every estimate produced so far and should be reserved as its own phase regardless of which
  tier ships.

### Open Questions

- Should the three guardians be built strictly as tests of the shared verb layer (cheap) or as
  bespoke encounters (expensive)? Resolve via an ADR before any guardian is implemented
  (`/create-architecture`, `/architecture-decision`).
- Cyrillic-only, or Cyrillic plus Latin, Kazakh orthography for in-game text? Needs a
  deliberate decision before UI text is authored.
- Should the three languages ship simultaneously at launch, or staged (pipeline built at MVP,
  content staged — Kazakh and English first, Russian as a post-launch update)? Flagged by the
  producer; not yet decided.
- What is the actual installed Godot editor version? `/setup-engine` §3 resolves this; several
  technical plans (IK, Shader Baker) depend on the answer.

---

## MVP Definition

**Core hypothesis**: Players find grounded hunting-and-riding intrinsically satisfying, and
raising Kerqula from a foal creates a bond strong enough to carry them into the wider quest.

**Required for MVP**:
1. On-foot and mounted character controller, with hunting (eye-shot marksmanship) and the
   Act I wolf encounter
2. Kerqula's foal-stage growth, tied to specific care actions (kulan milk, riding, protecting)
3. One mini-game (asyk atu) and the first in-fiction codex unlocks (Act I's 9 entries)

**Explicitly NOT in MVP** (defer to later):
- Acts II–V, the remaining 3 mini-games (togyzkumalak, kokpar, baige), the 3 boss guardians,
  and the remaining ~31 codex entries
- Full trilingual content — the MVP ships pipeline-ready, but language staging is an open
  question above, not yet decided

### Scope Tiers

Every tier below is a complete, shippable product in its own right — the original "ends on a
cliffhanger" fallback the producer flagged has been replaced with real endings at every tier.

| Tier | Content | Features | Timeline |
| ---- | ---- | ---- | ---- |
| **MVP** | Act I systems only | Hunting, foal-stage Kerqula, the wolf fight, asyk atu, 9 codex entries | ~10–14 months |
| **Vertical Slice** | Act I complete, ending at scene 7 "Departure" | A real ending — Kendebai is named a batyr and rides out; a complete short-game arc | ~12–18 months |
| **Alpha** | All 5 hubs playable | Placeholder guardian encounters, partial codex, rough mini-games | ~24–36 months |
| **Full Vision** | All 5 acts polished | 40 codex entries, 4 mini-games, 3 guardians plus the thief sequence, full post-game | 36–60 months |

---

## Next Steps

- [ ] Get concept approval from creative-director
- [ ] Fill in CLAUDE.md technology stack based on engine choice (`/setup-engine`)
- [ ] Create game pillars document (`/design-review` to validate)
- [ ] **Prototype core idea** (`/prototype [core-mechanic]`) — before writing GDDs, validate the concept is worth designing
- [ ] If prototype PROCEEDS: Decompose concept into systems (`/map-systems`)
- [ ] Design each system (`/design-system [system-name]`) — use prototype learnings in Tuning Knobs and Formulas sections
- [ ] Build vertical slice in Pre-Production (`/vertical-slice`) — validate full game loop before committing to Production
- [ ] Validate core loop with playtest (`/playtest-report`)
- [ ] Plan first milestone (`/sprint-plan new`)
