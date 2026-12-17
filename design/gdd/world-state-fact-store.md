# World-State Fact Store

> **Status**: In Design
> **Author**: user + agents
> **Last Updated**: 2026-12-16
> **Last Verified**: 2026-12-16
> **Creative Director Review (CD-GDD-ALIGN)**: REVISED 2026-12-17 (CONCERNS, none blocking implementation; the telling-path entailment rule must be recorded in #21 before the #22 GDD is approved)
> **Implements Pillar**: Pillar 2 (the land remembers your passage, authored not simulated); **supports** Pillar 1 ("Miraculous in speed, earned in direction"), via Core Mechanics #2 (Bond): care is witnessed and remembered, but the store never feeds Bond or growth; Pillar 4 (myth you earn, and earn true): the codex reads earned, witnessed facts

## Summary

The world-state fact store is the game's memory: a single save-scoped record of authored facts (things the player did, cared for or was seen to do), each of which must be both witnessed and carry a stake or it is refused. It exists so that the camp, the creatures and the storyteller can remember what the player did without any simulation, ledger or score, and so that Pillar 2 ("the land remembers your passage, authored not simulated") is true across sittings. It answers only "did it happen, who saw, what was at stake", never "how much".

> **Quick reference** — Layer: `Core` · Priority: `MVP` · Key deps: `#6 Save/load`, `#8 Time` (the index row still lists only #6; Open Question 9)

## Overview

The world-state fact store is the game's memory. It is a **single, cross-act, save-scoped record of authored facts**: things the player did, cared for or were seen to do, kept so that the camp, the creatures, the storyteller and the codex can remember them. It is the payload behind Pillar 2, "the land remembers your passage, **authored not simulated**": there is no simulation of the world and no ledger of every choice, only a set of **designed facts**, each written by a specific authored beat and read by the systems that render, narrate or unlock something because of it.

Two kinds of thing live in it, and the distinction is the heart of the design. A **fact definition** is authored data, registered ahead of time: an id, the one system allowed to write it, what kind of fact it is, which witnesses may acknowledge it, what stake it carries, and the act it belongs to. A **fact record** is the occurrence: a definition that has happened, with when, who witnessed it, and what was at stake. A change only counts toward Pillar 2 when it is **both witnessed** (an NPC, a creature or the storyteller visibly acknowledges it) **and carries a stake** (something the player cares about); bare persistence with neither is not memory. So the store **refuses to record a fact that lacks either**.

It owns **what a fact is, who may write one, how a write is validated and made atomic, how an encounter's effects are staged and committed, how facts are queried, and how readers are told**. It owns **no meaning and no presentation**: what a witnessed deed *means* to the story belongs to #21, how a hub looks after it to #23, what it unlocks to #20, what it does to the player's standing to #19, and how a creature or the storyteller *acknowledges* it to #16b and #22. The store is the one shared place they agree on, and the boundary it protects is that **no reader can turn it into a score**: it answers "did this happen, who saw, what was at stake", never "how much".

It is the **most depended-on system in the project** (about twelve dependents), so two rules keep it from becoming the project's coupling point. **Fact keys are registered ids, never free strings,** each with exactly one writer, so a rename or a typo is a registration error rather than a silent miss. And **ids are language-neutral**, because Kazakh is the source language and a saved id must not change with the interface language (Pillar 4).

Every interface here is **provisional** until #4, #14, #15, #16b, #18, #19, #20, #21, #22 and #23 are designed.

→ *Becomes an ADR (not decided here):* the in-memory shape and the access seam (a thin autoload over an injectable object, per the technical director's Godot 4.7 rule). There is no engine surface in this system, so nothing here depends on an unsourced Godot 4.7 API; the Core/Persistence domain has no engine-reference module, and the save format and file behavior belong to #6.

## Player Fantasy

*Framing: indirect. The player never sees a store. They feel that someone saw what they did, and that it mattered to them.*

> You ride back into the aul and the old woman at the next yurt calls the foal Kerqula before you can, and asks if the kulan milk still agrees with him. At the spring the kulan that once scattered now only lift their heads, and the way you cleared across the ford has become the herders' crossing. At the fire the teller reaches the night of the wolf and, this time, tells it with you in it. Nobody keeps score. Someone was there, and they remember.

*(The scenes are illustrative of the kinds of beat, not authored content: the wolf, the foal and the kulan milk are concept-named beats; the cleared ford and the old woman are examples only, and "apa" and other forms of address are left out pending sourcing under Pillar 4.)*

**What this serves.** Pillar 2: memory that the player can *feel*, because it is carried by someone who was there. The earned moment in the prototypes tracked the world **reacting**, not the narration, so the reactions are the fantasy and the telling is the closing note. This adds what the camera's and save/load's fantasies lack: those are about **places** ("you can see what changed", "it is still there"); this one is about **a who**, a witness directed at the player or the foal about a specific deed. It also keeps the land warm: a creature that no longer flees is the reverse of the "creature flees" reaction two prototypes landed on.

**The boundary of the promise.** The land remembers only what was **witnessed and had a stake**. It does **not** promise that every action echoes (an unseen marmot hunt leaves no trace), that the fixed five-act tale branches, or that more deeds mean bigger reactions: this is memory, not reputation, and "nobody keeps score".

**The player moments it anchors to.** Returning to camp after an act break and having the foal greeted by name; a creature that used to scatter and now lifts its head; the storyteller retelling a deed back with the player in it.

**Alternatives considered** (creative-director, 2026-12-16):
- *"Someone saw"* alone (recognition, carried by people): warmest and strongest on stake, but all people, so creatures and the storyteller get no part and "the land" shrinks.
- *"The land answers back"* alone (approach and tending): directly fixes the "creature flees" problem and turns a change that merely persisted into a witnessed one, but the storyteller is missing, which Core Mechanics #4 forbids.
- *"The teller knows your part"* alone (retelling): truest to Pillar 4 and the codex, but the prototypes found narration is the weakest source of the earned feeling.

**Requirements this fantasy places on other systems** (provisional, like the Overview):
1. **#16b Witness emitter.** Every acknowledgement is visible in the world and **addressed** to the player or Kerqula, naming or showing the specific deed, never a generic reaction. Witness kinds must cover at least recognition, approach, tending and retelling. Fleeing or fear is allowed but never the main register (the ratio is decision W2 below). A witness fires only for a fact that was witnessed and has a stake.
2. **#22 Dialogue and storyteller.** The storyteller is a **peer witness**. The retelling names the player's actual deed in the tale's voice, comes **after** a world reaction and never instead of one, and never recites a list or a tally. Lines are authored in Kazakh first and keyed to fact ids.
3. **#23 Hubs.** Every land-memory change needs a person or creature doing something *because* of it (using, tending, greeting); a prop change alone does not satisfy Pillar 2. Each act-break return carries at least one recognition beat aimed at the foal or the player.
4. **#20 Codex.** A retrospective entry unlocked by a fact follows the in-world witness moment and never replaces it; the review screen presents the deed as told or seen, never as a count or a completion meter.
5. **#19 Standing.** Standing is felt through who recognises you, with no number shown.

**Tone and terminology.** Use "saw", "was there", "remembers", "lifts its head", "tells it with you in it". Avoid "data", "record", "database", "log", "ledger", "progress", "weight", "cinematic", "slick", "snappy". "Aul" and "kulan" go into the glossary.

## Detailed Design

### Core Rules

**Decisions recorded (2026-12-16, user):**
- **F1 — Unwitnessed deeds:** an **authored telling beat is the witness.** The store refuses a write with no valid witness, keeps nothing pending, and a definition may name an authored beat (the storyteller recounting it at camp) that becomes the witness when it actually plays (FS5).
- **F2 — Avoidance is capped at one in four:** in any act, no more than a quarter of authored witness beats may be avoidance (a creature fleeing or retreating), and a retreat must read as respect for the deed, never fear of the player (FS9).
- **F3 — Codex state is #20's own provider** (it requires #5). Facts can trigger an unlock, but an unlock is not itself a fact, so enabling entries and mini-game unlocks are not forced through the witness-and-stake gate. **This closes Save/load Open Question 6.**
- **F4 — The agreed defaults stand** (everything not marked otherwise below).

**FS1 — Definitions are authored, registered data.** A **fact definition** is project content in a data file, not code, loaded once at registration and validated when the gate closes (#39, Save/load SL2). Validation fails loudly, as a **boot error and never a load error**, on: a duplicate id; an id that breaks the naming rule; an unregistered writer; empty `witness_classes`; a stake of `NONE`; an act out of range; a successor that is not itself registered or a malformed supersession chain (FS4); a gate expression naming an unregistered id; and a registry larger than `max_facts` or a declared payload larger than `max_record_bytes`. An `UNVERIFIED` definition that is still present in a **shipping build** is a **build warning naming the ids**, not an error. The **id naming rule** is ASCII, language-neutral and namespaced, `^[a-z][a-z0-9_]*(\.[a-z0-9_]+)*$` (for example `act1.foal.saved`), and an id is **never reused**. The registry's key set is what Save/load SL11 versions.

**FS2 — The definition schema.** A definition declares: **`id`**; **`writer`** (exactly one registered system); **`kind`** (one of six, descriptive only and carrying no magnitude: `deed`, `care`, `discovery`, `recognition`, `telling`, `loss`); **`witness_classes`** (a non-empty subset of *person*, *creature*, *storyteller*, which says **who** may witness it); **`acknowledgements`** (the allowed *ways* they may acknowledge it: `recognition`, `approach`, `tending`, `telling`, `gift`, `settle`, `wary_distance`, `retreat`); **`stake`** (an object tag such as `stake.kerqula`, `stake.herd`, `stake.swans`, `stake.family`, `stake.aul`, `stake.kendebai_name`; **never** `NONE`, never a quantity, never incremented); **`act`**; **`mode`** (`ONE_SHOT`, or `SUPERSEDABLE` with its listed successor ids); an optional **`telling_beat`** id with, only when it is named, exactly one declared **`telling_writer`** (FS5); **`sourcing`** (`SOURCED` or `UNVERIFIED`, per Pillar 4, so a culturally sourced detail such as the kulan-milk practice, a riddle form or a naming ritual is never silently canon); and whitelisted **`tags`**, which are **descriptive only: a tag that carries valence or magnitude (`good`, `bad`, `major`, `minor`) is rejected at registration**, so FS10's "no valence field" cannot return through a tag (`kind: loss` is descriptive and fine). "The aul's regard" is deliberately **not** a stake (it would become a stat); the stake is the community itself.

**FS3 — The record schema.** A **fact record** holds: the definition id, the time (from #8), a **witness set** (one or more entries of witness class, witness id and acknowledgement; bounded by `max_witnesses_per_fact`), the stake reference, the id it supersedes (if any), and an optional small **payload** of primitives whose schema is declared per definition and never interpreted by the store. One deed is **one fact with one witness set**: the set decides who may react, and is **never counted, compared or exposed as a number** (a second witness adds a reaction path, not weight).

**FS4 — Write rules.** A write names the definition, the calling system, the witnesses, the stake reference and any payload. **Exactly one writer per key:** a caller that is not the definition's declared writer is rejected (the single declared exception is the telling path in FS5, which names its own writer in the same definition). A write is **rejected, with a typed result and never an exception.** The checks run **in this order and the first failure is the result:** `NOT_READY` (any read or write before the gate closes, in `Registering`), `UNKNOWN_ID`, `WRONG_WRITER`, `NO_VALID_WITNESS` (an empty set, a class or acknowledgement the definition does not allow, or more than `max_witnesses_per_fact`), `NO_VALID_STAKE` (the stake must resolve to the definition's stake object), `BAD_SUPERSESSION` (only for a supersession write), `ALREADY_TRUE` (writing the same id again, **including an id that has since been superseded**: a superseded record is never rewritten), `RECORD_TOO_LARGE` (payload over `max_record_bytes`), `STORE_FULL` (committed facts at `max_facts`) and, inside a stage, `STAGE_FULL`. A stage adds `NESTED_STAGE`, `TOO_MANY_STAGES`, `CONFLICT` and `STALE_HANDLE` (FS6), and a runaway reader chain adds `DEPTH_EXCEEDED` (FS8). A rejected write stores nothing and notifies no one. A write is **atomic**: validate, build the record, insert, then notify, and nothing is stored unless every step passes. Writing an already-true `ONE_SHOT` fact returns `ALREADY_TRUE` and changes nothing, notifies no one and does not trigger a save. Records are **append-only and never deleted.** A `SUPERSEDABLE` fact may be superseded **only** by its same writer appending a record for a **listed successor id**, which can happen only across an act boundary. A **well-formed chain** is acyclic, every successor is registered, every link has the same writer, and the act strictly increases along it; anything else is a boot error at registration, or `BAD_SUPERSESSION` at write, or a validation failure in a save; the old record stays, marked superseded, and queries return only the current head. Supersession is designed in the schema now, and is **not exercised at MVP** (Act I has no act boundary).

**FS5 — A deed with no witness (F1).** The store **refuses** a write with no valid witness or no valid stake, and **keeps nothing pending**: no queue and no hidden ledger (Pillar 2 rejects a continuous choice ledger). Stake is a property of the authored definition, so a stakeless fact cannot be registered at all. For a deed that happens unwitnessed, the definition may name a **`telling_beat`**: when that authored beat actually plays (for example the storyteller recounting the deed at camp), the definition's declared **`telling_writer`** (the beat's owner, such as #22) writes the fact with the storyteller as witness. **This is the one narrowed exception to "one writer per key" (Open Question 1):** it is declared in the definition itself, limited to that one path, and the write is rejected as `WRONG_WRITER` unless the caller is that `telling_writer` and the named beat's id matches, so the telling must be a real authored beat and **never retroactive credit**. The beat is triggered by **authored story progress held by #21** (which encounter or act has resolved), **never by a record of the unwitnessed deed**, so no deed ledger is kept anywhere in the meantime. Two **registration and authoring rules** make this a rule and not a hope: **(a) a `telling_beat` may be declared only on a definition whose deed is *necessarily true* given its trigger state** (the required story progress entails the deed), and **(b) #21 may not add progress states only to feed tellings.** If #21 recorded that an *optional* encounter had resolved, it would be holding a deed ledger under another name, and the telling would be credit laundering; an unseen optional deed (an unwitnessed hunt) therefore correctly leaves no trace. **A telling-path fact must also get a diegetic carrier at the next hub return** (#23), so the world reacts even when the first memory came through a telling, which keeps the Player Fantasy's requirement that a retelling follows a world reaction and never replaces it. Because telling-path facts follow *required* story progress, **every player gets them, so #19 treats them as part of its floor, not as earned standing** (Core Mechanics #8: only what lies beyond the floor is earned).

**FS6 — Staging (Save/load SL13).** Inside a wolf fight or a guardian attempt, effects are **staged and committed at success.** `begin_stage(owner)` returns a handle; a write into it passes the same validation as a direct write, checking duplicates and one-shot status against committed facts plus that handle's own pending facts. `commit(handle)` re-validates every pending write, then inserts them **all together or none**, and sends **one batched notification**; `discard(handle)` drops them. Stages are **flat:** a stage opened under an open one is rejected, and a cutscene inside an encounter writes into the encounter's handle. If two stages hold the same one-shot id, the first commit wins and the second **fails whole** (`CONFLICT`), so nothing is half-applied. Stages are **never saved**, so a quit or power failure discards them; **readers see nothing staged.** A handle committed twice is `STALE_HANDLE`; a stage opened under an open one is `NESTED_STAGE`; a stage past `max_pending_per_stage` is `STAGE_FULL`; and opening one past `max_concurrent_stages` is `TOO_MANY_STAGES`. **A restore voids every open stage** (a Bond rewind restores the store atomically, so nothing staged can survive it). The retry file (Save/load SL13) holds only committed state as it was on arrival, which is consistent with "stages are never saved".

**FS7 — Queries answer "did it happen, who saw, what was at stake", never "how much".** The reader interface offers `has(id)`, `get(id)`, `witnesses_of(id)`, `stake_of(id)`, and `ids_by_tag`, `ids_by_act` and `ids_by_writer`, which return **unordered sets**. **There is no count, sum, rank or weight on the reader interface** (an internal size for tests is kept off it). Authored **gates** ("act II opens when facts X and Y are true") are a small boolean expression over registered ids (`all_of`, `any_of`, `not`, `has`), with **no numeric nodes** (no thresholds, no "N of M"), validated at registration. Because nothing in the language stops a reader taking the length of a returned set, a **review and lint rule forbids using a count of facts as a score**; #17, #19 and #20 may not turn fact counts into Bond, standing or gear (Creative Director Note), and #19 reads **witnessed-deed facts only**.

**FS8 — Notification.** One `facts_committed(ids)` event per commit, sent **after the whole commit is visible**, to readers in **registration order** (readers subscribe through the store once the gate has closed, and the order is the order they subscribed; the subscription API is provisional, Open Question 6) (deterministic), so no reader ever sees a half-committed view and queries during dispatch see only committed state. A reader that writes during dispatch has its write **queued** (first in, first out) and processed after the dispatch completes, up to `notify_depth_max`, beyond which the write is rejected as `DEPTH_EXCEEDED` and logged. A restore (FS11) applies without per-fact notifications and emits one `restored` event, and readers re-read.

**FS9 — Density, variety and presentation obligations** (enforced by authoring validation and review, not at runtime, since they govern content): a hub shows **at most three remembered changes on return**, ranked by authored priority, each tied to a **diegetic carrier** (a creature's behavior, a person's line, a camp object), and **no memory list, journal, tally or "facts discovered" UI exists anywhere**; every acknowledgement is **addressed** to the player or Kerqula and shows the specific deed, never a generic reaction (Player Fantasy requirement 1); **avoidance is at most one in four of an act's authored witness beats** (F2), where **"avoidance" means the `retreat` acknowledgement only**: `wary_distance` (a creature keeps watching but does not flee) is **not** avoidance and is encouraged. Recognition, approach and tending are the dominant reactions; the storyteller is a **peer witness**, never a lesser one (Core Mechanics #4).

**The unit counted in the avoidance check is a definition, not a runtime record.** A definition is counted as **one avoidance beat if its allowed `acknowledgements` include `retreat`**, and as one witness beat otherwise; a definition allowing `approach` and `retreat` therefore counts as avoidance, which pushes authors to keep `retreat` out of any definition that does not need it. This is an **authoring-time check over definitions** and is never a count of what the player has earned. The **hub density cap** is different in kind: it selects among *committed records* at runtime, ordered by an **authored** priority, so it ranks nothing the player earns, and the selection and its presentation belong to #23, not to this store.

**FS10 — Unwelcome facts are authored beats, not a meter.** A fact may record a loss or a wrong (the sons' lie exposed, the riddle left unanswered) as a fact like any other, witnessed, staked and with a named writer. There is **no valence field and no morality score**, nothing sums good against bad, and consequences are authored beats (a cold camp, a changed line), never a penalty to Bond or standing. For MVP, witnesses acknowledge rather than judge, so the land stays warm and never accusing; any judgement belongs to #21 or #19, not to this store.

**FS11 — The provider contract (Save/load SL1).** A `REQUIRED`, `SLOT`-scope provider that **requires #8** (records hold #8's time). **Capture** returns committed records only, sorted by id, with witness entries sorted inside each record. **Validate** (pure) checks that every id is registered, every witness and stake is valid for its definition, the act is in range, sizes are within caps, and supersession chains are well formed. **An unknown fact id fails the load** and falls to the next candidate; the store **never quarantines facts**, which is consistent with Save/load because a newer file is refused by the version gate before an unknown id could appear. **Retiring or renaming an id is a schema-version bump with a migration table** for older files. **Apply** replaces the committed set and sends no per-fact notifications. The fact set is restored **together with Bond as one unit** (SL6), so a reload rewinds the facts too.

**FS12 — Ids are language-neutral; labels are not.** Kazakh is the source language (Pillar 4), so an id never changes with the interface language. Any label shown to the player is a separate localized string keyed by the id, with the Kazakh label canonical and any other language a gloss, shown only through a telling and the codex.

**FS13 — Saves fire on commit, never on a stage.** A witnessed deed triggers a checkpoint (Save/load SL4) **when it commits**, not when it is staged. The store imports nothing from #6 (SL1), so it emits its event and #6 or #39 listens.

### States and Transitions

| State | Meaning |
|---|---|
| `Registering` | Writers register definitions; reads and writes are an error |
| `Ready` | The gate has closed; idle |
| `Committing` | A write or commit is being applied (transient and atomic) |
| `Dispatching` | A commit is visible and the batched event is going to readers in order; reader writes are queued (FS8) |
| `Restoring` | A load is applying a saved set (transient); every open stage is voided |

| Stage handle | Meaning |
|---|---|
| `Open` | Accepting staged writes |
| `Committed` | Applied together; further use is `STALE_HANDLE` |
| `Discarded` | Dropped by its owner |
| `Voided` | A quit or power failure; never saved, so nothing survives |

| From | To | Trigger | Requested by |
|---|---|---|---|
| `Registering` | `Ready` | Registration gate closes; validation passes | #39 |
| `Ready` | `Committing` | A direct write, or a stage commit | Definition's writer |
| `Committing` | `Dispatching` | Success: the commit is visible | #5 |
| `Committing` | `Ready` | A typed rejection (nothing stored, no event) | #5 |
| `Dispatching` | `Ready` | The batched event is delivered and the reader queue is drained | #5 |
| `Ready` | `Restoring` | A load | #6 |
| `Restoring` | `Ready` | Apply done, one `restored` event | #6 |

**Collision rules:** a write during `Committing` or `Restoring` is queued and runs afterwards; a restore during `Committing` waits; a reader's write during dispatch is queued (FS8); two stages committing the same one-shot id resolve first-wins, second-fails-whole (FS6).

### Interactions with Other Systems

All interfaces are **provisional**: none of #4, #14, #15, #16b, #17, #18, #19, #20, #21, #22 or #23 has a GDD yet.

| System | Direction | Data | Owner of the interface |
|---|---|---|---|
| **#6 Save/load** | #5 → #6 | A `REQUIRED` provider that requires #8; commit-triggered checkpoints; restores with Bond as one unit | #5 |
| **#8 Time** | #8 → #5 | The time stamped on each record; restored first | #8 |
| **#16b Witness emitter** | #16b → #5 | The main writer: witnessed beats from creatures, people and the storyteller, with a witness set and an acknowledgement | #5 validates; #16b writes |
| **#14 Wolf fight, #15 Guardians, #18 Companion growth** | them → #5 | Stage effects earned inside an encounter; commit at success; `care` facts from care actions | #5 provides the stage; they stage |
| **#22 Dialogue and storyteller** | #22 ↔ #5 | The storyteller is a peer witness; telling beats write the fact; reads facts to retell | #22 |
| **#21 Story progression** | #5 → #21 | Reads facts for act gates (boolean composition only) and for the hook on return | #21 |
| **#23 Hubs** | #5 → #23 | Reads remembered changes (at most three on return) and renders them through a diegetic carrier | #23 |
| **#19 Kendebai progression** | #5 → #19 | Reads **witnessed-deed facts only**, never counts | #19 |
| **#20 Codex** | #5 → #20 | Reads facts as unlock triggers; keeps **its own provider** (F3) and requires #5 | #20 |
| **#4 Bond, #17 Provisioning** | none as writers | Bond is never a fact; #17 may not turn fact counts into currency | — |
| **#2 Camera** | none | — | — |

## Formulas

All formulas are pure logic on plain values, unit-testable with no scene and no disk. **None takes Bond or any gameplay value as an input.** Deliberately **not** defined here, because FS7 forbids "how much": any score, weight, rank or decay formula, and any time-based tiebreak (capture is ordered by id).

The **id_validity** formula is defined as:

`valid(id) = id matches ^[a-z][a-z0-9_]*(\.[a-z0-9_]+)*$ AND id is not in ever_registered`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| id | string | ASCII | calculated | The candidate id |
| ever_registered | set of ids | any size | calculated | Every id ever registered, **including retired ones** (an id is never reused) |

**Output Range:** valid, or a boot error. **Example:** `act1.foal.saved` and `act1.wolf_2.won` are valid. `Act1.foal` (capital), `act1..x` (empty segment), `1act.x` (leading digit), `act1.foal-saved` (hyphen) and an id with a non-ASCII letter are invalid, and a retired id re-registered is invalid.

The **write_validation** formula is defined as:

`result = the first failing check of [NOT_READY, UNKNOWN_ID, WRONG_WRITER, NO_VALID_WITNESS, NO_VALID_STAKE, BAD_SUPERSESSION, ALREADY_TRUE, RECORD_TOO_LARGE, STORE_FULL, STAGE_FULL], else OK`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| checks | ordered list | 10 | constant | The order is fixed (FS4): `NOT_READY`, `UNKNOWN_ID`, `WRONG_WRITER`, `NO_VALID_WITNESS`, `NO_VALID_STAKE`, `BAD_SUPERSESSION` (supersession writes only), `ALREADY_TRUE`, `RECORD_TOO_LARGE`, `STORE_FULL`, `STAGE_FULL` (inside a stage only) |
| max_witnesses_per_fact | int | 1 to 8, default 4 | data file | Bound on the witness set |
| max_record_bytes | int (bytes) | 128 to 1024, default 256 | data file | Bound on a record's payload |
| max_facts | int | 64 to 2048, default 512 | data file | Bound on committed records |
| max_pending_per_stage | int | 8 to 128, default 32 | data file | Bound on a stage's pending writes |

**Output Range:** exactly one typed result; a rejection stores and notifies nothing, and `ALREADY_TRUE` is not a failure and triggers no save.
**Example:**
| Write | Result |
|---|---|
| id not registered | `UNKNOWN_ID` |
| right id, wrong caller | `WRONG_WRITER` |
| a creature acknowledgement the definition does not allow | `NO_VALID_WITNESS` |
| a stake tag that differs from the definition's | `NO_VALID_STAKE` |
| a one-shot already committed (or already in the same handle) | `ALREADY_TRUE` |
| a 300-byte payload at the 256-byte cap | `RECORD_TOO_LARGE` |
| every check passes | `OK` |

The **supersession_head** formula is defined as:

`head(id) = id if id has no committed successor, else head(that successor)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| chain | list of ids | length 1 to 8 | calculated | The ordered successors |

**Output Range:** one id. A chain is **well-formed** only if it is acyclic, every successor is registered, every link has the same writer, the act strictly increases along it, and each member's mode is `SUPERSEDABLE`; a malformed chain fails registration, or the write (`BAD_SUPERSESSION`), or the load.
**Example:** `act1.camp.cold` (act 1) superseded by `act2.camp.warm` (act 2): the head is `act2.camp.warm` once it is committed, and `act1.camp.cold` stays in the store, marked superseded. A successor in the same act, or one written by a different writer, is rejected.

The **commit_conflict** formula is defined as:

`commit(h) = FAIL_WHOLE(CONFLICT) if any pending write p in h has mode ONE_SHOT and p.id is already committed, else insert all pending writes with one batched event`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| pending(h) | list | 0 to `max_pending_per_stage` | calculated | The handle's writes |

**Output Range:** all inserted with one event, or none. **Example:** stages A and B both hold `act1.wolf.slain`, plus one other fact each. A commits (2 facts). B re-validates, finds the id already true, returns `CONFLICT` and inserts nothing, including its other fact.

The **notify_queue** formula is defined as:

`depth(write) = depth(the commit that dispatched it) + 1 ; reject DEPTH_EXCEEDED if depth > notify_depth_max ; the queue is first in, first out, drained after dispatch`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| notify_depth_max | int | 1 to 8, default 4 | data file | The deepest reader-write chain |

**Output Range:** depth 1 to `notify_depth_max`; the original commit is depth 0. **Example (max 4):** W0 commits; a reader writes W1 (depth 1); W1's reader writes W2, W3, W4 (depths 2 to 4); a write W5 would be depth 5, so it is rejected `DEPTH_EXCEEDED` and logged, and W0 to W4 stay committed.

The **hub_density** formula is defined as:

`shown = the first min(hub_density_max, n) of the candidates, sorted by (priority descending, id bytewise ascending)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| hub_density_max | int | 1 to 5, default 3 | data file | The cap on remembered changes shown on return |
| priority | int | 0 to 100 | data file | Authored per change |

**Output Range:** 0 to `hub_density_max` changes. **Example:** five candidates with priorities 90, 70, 70, 40 and 10 show the 90 and the two 70s (the 70s ordered by id) and drop the rest; the dropped changes stay true and may appear on a later return.

The **avoidance_ratio** formula is defined as:

`avoid_max(act) = floor(beats / avoidance_denominator) ; pass if avoid <= avoid_max`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| beats | int | 0 and up | calculated | Authored witness beats in the act |
| avoid | int | 0 and up | calculated | Beats whose acknowledgement is `retreat` (**only** `retreat`; `wary_distance` is not avoidance) |
| avoidance_denominator | int | 4 | constant | The F2 decision |

**Output Range:** pass or fail, in integer maths rounded down, so `4 × avoid ≤ beats`. This is an **authoring-time check over definitions**, not a runtime count of records. **Example:** 12 beats allow 3; 7 allow 1; 3 allow 0; 13 beats with 4 avoidance fails and blocks the build.

The **store_size** formula is defined as:

`bytes = base_bytes + n * bytes_per_fact, with n <= max_facts ; warn above target ; refuse above hard_cap`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| n | int | 0 to `max_facts` | calculated | Committed records |
| base_bytes | int (bytes) | 20,480 | constant | Non-fact payload (an assumption, from Save/load; to be measured) |
| bytes_per_fact | int (bytes) | 100 typical, up to `max_record_bytes` | constant | Assumption; likely higher with four witnesses |

**Output Range:** 0 to a few hundred KB. **Example:** 70 authored facts give 20,480 + 7,000 = 27,480 bytes (about 27 KB, about 10% of the 256 KB target). At the cap, 512 × 100 gives 71,680 bytes and 512 × 256 gives 151,552 bytes (58% of the target and 3.6% of the 4 MB cap), so **the store cannot breach the size gate alone.** Measure the real bytes per record with four witnesses, and the real base.

The **record_capture_order** formula is defined as:

`capture = records sorted by id (bytewise) ; witnesses within a record sorted by (class, witness_id, acknowledgement)`

**Output Range:** a deterministic list, identical across runs. **Example:** `act1.foal.saved` sorts before `act1.wolf.slain`.

**Knobs (safe range, default; extremes):** `max_facts` 64 to 2048, 512 (below the authored count is a boot error; above 2048 a hostile file bloats the save); `max_record_bytes` 128 to 1024, 256 (low rejects legitimate payloads, high weakens the size bound); `max_pending_per_stage` 8 to 128, 32 (low drops an encounter's effects, high delays the atomic commit); `max_concurrent_stages` 1 to 8, 4 (at 1 a cutscene overlapping an encounter cannot stage; high hides ownership bugs); `notify_depth_max` 1 to 8, 4 (at 0 every reader write is refused; above 8, runaway chains); `max_witnesses_per_fact` 1 to 8, 4 (at 1 the storyteller cannot co-witness; high drifts toward counting).

## Edge Cases

- **If a write has no witness**: `NO_VALID_WITNESS`; nothing is stored, nothing is pending, and no event is sent.
- **If a write has no stake, or a stake that differs from the definition's**: `NO_VALID_STAKE`. A definition whose stake is `NONE` is a boot error.
- **If the caller is not the writer**: `WRONG_WRITER`.
- **If the id is unknown**: `UNKNOWN_ID`.
- **If a one-shot fact is written again**: `ALREADY_TRUE`; no change, no event and no save.
- **If a telling beat plays for a deed that was not witnessed**: valid. The definition's declared `telling_writer` writes the fact with the storyteller as witness, and the beat was triggered by authored story progress held by #21, never by a record of the deed.
- **If a system claims to be a telling writer but is not the one declared**: `WRONG_WRITER`; there is no retroactive credit.
- **If a stage is committed twice**: `STALE_HANDLE`.
- **If two stages hold the same one-shot id**: the first commit wins; the second returns `CONFLICT` and inserts nothing.
- **If a stage is opened inside a stage**: `NESTED_STAGE`; a cutscene inside an encounter writes into the open handle.
- **If a stage exceeds `max_pending_per_stage`, or too many stages are open**: `STAGE_FULL`, or the new stage is refused.
- **If the player quits mid-encounter**: the handles are `Voided`; nothing staged is saved.
- **If a load or a Bond rewind restores the store while stages are open**: every open stage is voided and the set is replaced atomically.
- **If a reader writes inside a callback**: the write is queued first in, first out and runs after dispatch; past `notify_depth_max` it is `DEPTH_EXCEEDED` and logged, and everything before it stays committed.
- **If a restore applies**: no per-fact events are sent; one `restored` event is.
- **If a save holds a retired id**: the load fails to the next candidate unless the migration table maps it.
- **If a save holds more than `max_facts`, a record over `max_record_bytes`, or a malformed supersession chain**: validation fails and the load falls to the next candidate. A write over the payload cap is `RECORD_TOO_LARGE`, and one at `max_facts` is `STORE_FULL`.
- **If a gate references an unregistered id**: a boot error.
- **If supersession is by the wrong writer or in the same or an earlier act**: rejected; a malformed chain in a save fails validation.
- **If a hub has more than three candidate changes**: the top three by authored priority are shown; the rest stay true and may appear on a later return.
- **If an act's avoidance exceeds one in four of its authored witness beats**: the authoring check fails and the build is blocked.
- **If an `UNVERIFIED` fact is present in a shipping build**: a build warning naming the ids, not an error.
- **If an id is read or written before registration closes**: an error; reads and writes are invalid in `Registering`.
- **If two facts are written in one tick**: insertion order is call order and the event lists ids in that order; capture re-sorts by id.
- **If a reader tries to count facts as a score**: forbidden by review and lint; nothing in the interface supports it, and #17, #19 and #20 may not turn a count into Bond, standing or gear.
- **If Bond could reach the store**: it cannot. Bond is never a fact, and the store takes no gameplay value as an input; the only link is that both are restored together as one unit.

## Dependencies

**Upstream (this system depends on):**

| System | Hard / soft | Nature |
|---|---|---|
| #6 Save/load | Hard | The store is a `REQUIRED` provider; a checkpoint fires on commit |
| #8 Time | Hard | Each record carries #8's time, so #8 is restored first; **the systems index lists #5 as depending only on #6 and needs an edge to #8** (Open Question 9) |

It imports **nothing from #6 beyond the provider contract** (it emits an event that #6 or #39 listens to), **nothing from #4**, and takes no gameplay value as an input.

**Downstream (these depend on this system):**

| System | Hard / soft | Nature |
|---|---|---|
| #16b Witness emitter | Hard | The main writer of witnessed facts |
| #14 Wolf fight, #15 Guardians, #18 Companion growth | Hard | Stage effects earned inside an encounter and commit them at success; `care` facts |
| #22 Dialogue and storyteller | Hard | A peer witness and the telling writer; reads facts to retell |
| #21 Story progression | Hard | Reads facts for act gates and for the hook on return; holds the authored progress that triggers a telling beat |
| #23 Hubs | Hard | Reads remembered changes (at most three on return) |
| #19 Kendebai progression | Hard | Reads witnessed-deed facts only |
| #20 Codex | Hard | Reads facts as unlock triggers; keeps its own provider and requires #5 (F3); **its GDD must record that codex counts never feed Bond, standing or gear** |
| #4 Bond | Restore only | Restored together with the store as one unit; never a writer |

**Bidirectional consistency to enforce** (none of these GDDs exists yet except #1, #2 and #6): each downstream GDD must list #5 as upstream and name the fact definitions it writes or reads; #6 already lists #5 as a `REQUIRED` provider and its restore order places #8 before #5; #22 must record that it is both a peer witness and the declared telling writer; #20 must record that its provider requires #5 and that a fact never *is* an unlock.

**Provisional assumptions** (made because the dependents are undesigned): the definition file format, the witness registry's shape, the exact set of acknowledgement kinds, the staging interface the encounter systems use, and the per-act fact counts. Each is flagged in Open Questions.

## Tuning Knobs

Every value is data-driven (a configuration resource, never a constant in code), and **none may depend on Bond or any other game state.** No knob is player-facing. All numbers are **provisional and unmeasured.**

| Knob | Type | Safe range | Default | What it affects, and the extremes |
|---|---|---|---|---|
| `max_facts` | int | 64 to 2048 | 512 | The cap on committed records (about 70 are authored in the whole game, so wide headroom). Below the authored count: a boot error. Above 2048: a hostile file can bloat the save |
| `max_record_bytes` | int (bytes) | 128 to 1024 | 256 | The cap on one record's payload. Low rejects legitimate payloads; high weakens the size bound |
| `max_witnesses_per_fact` | int | 1 to 8 | 4 | The witness set's size. At 1 the storyteller cannot co-witness; high drifts toward counting |
| `max_pending_per_stage` | int | 8 to 128 | 32 | An encounter's staged writes. Low drops a set piece's effects; high delays the atomic commit |
| `max_concurrent_stages` | int | 1 to 8 | 4 | At 1 a cutscene overlapping an encounter cannot stage; high hides ownership bugs |
| `notify_depth_max` | int | 1 to 8 | 4 | The deepest reader-write chain. At 0 every reader write is refused; above 8, runaway chains |
| `hub_density_max` | int | 1 to 5 | 3 | Remembered changes shown on return. Above 5 approaches the map-icon bloat the anti-pillar forbids |
| `avoidance_denominator` | int | fixed | 4 | The F2 decision (at most one in four); a **constant**, not a knob |
| `priority` (per change) | int | 0 to 100 | authored | Ranks candidate changes on a return |

**Interactions between knobs:** `max_facts` times `max_record_bytes` bounds the store's contribution to the save (Save/load's size gate); `max_pending_per_stage` must be at most `max_facts`; `notify_depth_max` limits how far one reader's reaction can chain into another.

**Cross-references (not duplicated here):** the save size cap, the checkpoint delay and the integer encoding limit belong to #6; the time stamp's units belong to #8; a hub's presentation of its three changes belongs to #23.

## Visual/Audio Requirements

This system has no art or sound of its own. Its requirements fall on the carriers of memory, all following from the Player Fantasy:
- **Every remembered change has a diegetic carrier:** a creature's behavior (a head lifted, an approach, a settling), a person's line or changed greeting, or a camp object being used. A prop changing on its own does not satisfy Pillar 2.
- **Acknowledgement variety is a visual and audio requirement,** not only a design one: recognition, approach, tending, a gift, a settling and a wary distance each need their own animation and cue, so the land can remember without every creature fleeing (F2). Retreat is a minority register and reads as respect for the deed.
- **No surface shows the store:** no list, journal, tally, "facts discovered" panel or memory icon exists anywhere (FS9).
- **Audio:** no sound announces a fact being recorded; the only sounds are the world's own, a creature's, a person's voice, and the storyteller's telling.

## Game Feel

*Feel is a design target here because the difference between "the land remembers" and "a flag was set" is entirely in how the world answers.*

| Target | Value | Why |
|---|---|---|
| Recording | Invisible: no icon, no sound, no hitch when a fact commits | The player never sees a store |
| Timing | A witness's acknowledgement follows the deed it answers closely enough to be read as an answer (the delay itself is owned by #16b and #22) | The earned feeling tracked the world reacting |
| Variety | Recognition, approach and tending dominate; retreat is at most one in four per act | A land that only flees reads as hostile |
| Density | At most three remembered changes on a return, each with a carrier | A checklist reads as a to-do list |
| Language | "Saw", "was there", "remembers", "lifts its head", "tells it with you in it" | The Player Fantasy's voice |

Feel is verified by playtest (the player should be able to say who noticed what they did), not by automation.

## UI Requirements

This system draws no UI, and **there is none to draw**: no list, journal, tally or "facts discovered" screen may exist (FS9). It places these requirements on others:
- **#23 Hubs:** show at most `hub_density_max` remembered changes on return, ranked by authored priority, each through a diegetic carrier.
- **#20 Codex and #22 Dialogue:** a fact is shown to the player only through a telling and the codex's retrospective entries, as the deed was told or seen, never as a count, a percentage or a completion meter.
- **#33 HUD and #35 Menus:** nothing here appears in them.

**No UX flag:** this system has no UI requirements of its own.

## Cross-References

This GDD references the following mechanics and values owned by other systems. **None of those GDDs exists yet** except #1, #2 and #6, so most are *provisional* statements of what is expected of the owner.

| This document references | Owned by | Specific thing referenced | Nature |
|---|---|---|---|
| The provider contract, key-set versioning, quarantine, staged encounter effects, the retry file, the earned-change bound | #6 Save/load (GDD exists) | SL1, SL4, SL6, SL10, SL11, SL13; `earned_save_delay_s`, `save_size_hard_cap_bytes`, `integer_encoding_limit` (registry); Open Questions 6, 10, 14 | Interface / rule |
| Bond "never decreases through play; a load starts a new timeline" | #4 Bond; `design/gdd/game-concept.md` Core Mechanics #2 | The store restores together with Bond as one unit | Rule |
| Camera and the hub's authored view | #2 Fixed camera (GDD exists) | Remembered changes must sit inside the authored view | Rule |
| Time stamped on each record | #8 Time | The clock and the restore order | Interface |
| The main writer of witnessed facts | #16b Witness emitter | Witness kinds and the acknowledgement variety | Interface |
| Encounter effects, staged and committed | #14, #15, #18 | SL13 | Interface |
| The storyteller as a peer witness and the telling writer | #22 | Core Mechanics #4 | Interface / rule |
| Authored story progress that triggers a telling beat; act gates | #21 | The hook on return; boolean gates | Interface |
| Remembered changes on return | #23 | At most three, each with a carrier | Interface |
| Witnessed-deed facts only; no score | #19; the Creative Director Note | Standing reads facts, never counts | Rule |
| Codex unlocks triggered by facts; its own provider | #20 | F3 | Interface |
| Witness AND stake required; authored not simulated; avoidance cap | `design/gdd/game-concept.md` Pillar 2 and the prototypes | The hard rule behind FS4 | Pillar / rule |
| Kazakh as the source language; sourcing discipline | `design/gdd/game-concept.md` Pillar 4 | FS2 `sourcing`, FS12 | Pillar / rule |

Source documents: `design/gdd/game-concept.md` (Pillars 2 and 4, Core Mechanics #4 and #6, the Core Loop), `design/gdd/systems-index.md` (the Creative Director Note and the TD rules), `design/gdd/save-load.md`, `prototypes/world-state-persistence-concept/REPORT.md`, `prototypes/codex-through-play-concept/REPORT.md`.

## Acceptance Criteria

*Drafted with `qa-lead` (2026-12-16). Logic and Integration are BLOCKING; Visual and UI screenshots are BLOCKING at every `qa.level`; Config is ADVISORY (`testing.strict` unset). Logic tests live in `tests/unit/world_state/fact_store_[feature]_test.gd` and use **fixture definitions, an injected clock (#8) and an injected witness registry**, with no scene, no disk and no engine API.*

### H.1 Logic (automated, BLOCKING)

**Definition validation (FS1, FS2; boot errors)**
- **L01:** **GIVEN** fixtures with a duplicate id, an unknown writer, empty `witness_classes`, stake `NONE`, an act out of range, an unregistered successor, a gate naming an unregistered id, or a registry over `max_facts`, **WHEN** the gate closes, **THEN** each fails with a boot error naming the id. A load never reports these.
- **L02 (id_validity):** `act1.foal.saved` and `act1.wolf_2.won` pass; `Act1.foal`, `act1..x`, `1act.x`, `act1.foal-saved` and a non-ASCII id fail; a retired id re-registered fails.
- **L03:** a malformed chain (a cycle, a different writer, the same act, or a non-`SUPERSEDABLE` member) fails registration; `act1.camp.cold` to `act2.camp.warm` passes, and the head is `act2.camp.warm` once it commits, with the old record kept and marked superseded.
- **L04:** an `UNVERIFIED` definition in a shipping-flag build gives a warning naming the ids, and the build passes.
- **L05:** a read or write before the gate closes returns `NOT_READY`.

**Write validation (FS3, FS4)**
- **L06 (write_validation):** the worked table gives `UNKNOWN_ID`, `WRONG_WRITER`, `NO_VALID_WITNESS` (a disallowed acknowledgement, or more than `max_witnesses_per_fact`), `NO_VALID_STAKE`, `ALREADY_TRUE`, `RECORD_TOO_LARGE` (300 bytes against a 256 cap) and `OK`; every rejection leaves the store unchanged and sends no event.
- **L07 (order):** **GIVEN** a write that fails several checks at once, **THEN** the result is the earliest in the fixed order (`NOT_READY`, `UNKNOWN_ID`, `WRONG_WRITER`, `NO_VALID_WITNESS`, `NO_VALID_STAKE`, `BAD_SUPERSESSION`, `ALREADY_TRUE`, `RECORD_TOO_LARGE`, `STORE_FULL`, `STAGE_FULL`).
- **L08 (atomic):** **GIVEN** a failure injected at each step (validate, build, insert, notify), **THEN** no partial record exists.
- **L09 (`ONE_SHOT`):** the second write returns `ALREADY_TRUE` with no event, no save request and no change, also against a handle's own pending writes and against an id that has since been superseded.
- **L10 (telling path, FS5):** the declared `telling_writer` with the matching beat id returns `OK` and the storyteller is the witness; an undeclared caller or a mismatched beat id returns `WRONG_WRITER`. **Static:** no pending queue or deed ledger exists, and a rejected write keeps nothing.
- **L11:** supersession by the wrong writer, in the same act, or to an unlisted successor returns `BAD_SUPERSESSION`.

**Staging (FS6)**
- **L12:** **GIVEN** a stage holding 3 writes, **WHEN** it commits, **THEN** all 3 are inserted and one batched event is sent; if any one fails re-validation, none is inserted; discard inserts none.
- **L13 (commit_conflict):** stages A and B both hold `act1.wolf.slain` plus one other fact each; A commits 2 facts; B returns `CONFLICT` and inserts nothing, including its other fact.
- **L14:** a stage opened under an open one returns `NESTED_STAGE`; a second commit returns `STALE_HANDLE`; staged writes past `max_pending_per_stage` return `STAGE_FULL`; opening a stage past `max_concurrent_stages` returns `TOO_MANY_STAGES`.
- **L15:** while a stage is open, `has`, `get` and the `ids_by_*` queries show nothing staged.
- **L16:** a restore voids every open stage (later use is `STALE_HANDLE`); a quit leaves the saved capture free of staged facts.

**Queries and gates (FS7)**
- **L17:** the `ids_by_*` queries return sets, and tests assert membership only, never order.
- **L18 (static):** the reader interface has no count, sum, rank or weight method, and no numeric node exists in the gate grammar.
- **L19:** a gate built from `all_of`, `any_of`, `not` and `has` evaluates to a boolean; a gate naming an unregistered id fails at registration.

**Notification (FS8)**
- **L20:** one `facts_committed(ids)` event per commit, sent only after every record is visible, and a query inside a callback sees all of them; readers are called in subscription order (using a stub subscription); two facts written in one tick are listed in call order.
- **L21 (notify_queue, max 4):** a reader's write W1 is queued first in, first out and runs after dispatch; W5 at depth 5 returns `DEPTH_EXCEEDED` and is logged, and W0 to W4 stay committed.
- **L22:** a restore sends exactly one `restored` event and no per-fact events.

**Provider (FS11) and ids (FS12)**
- **L23 (capture order):** `act1.foal.saved` sorts before `act1.wolf.slain`; witnesses sort by (class, id, acknowledgement); the result is identical across 100 runs and across insertion shuffles.
- **L24:** `validate` rejects, in separate cases, an unregistered id, an invalid witness or stake, an act out of range, over-cap sizes and a malformed chain; an unknown id fails the load and is never quarantined; a retired id fails unless the migration table maps it.
- **L25:** capture then restore gives an equal set; restore requires #8 first.
- **L26 (FS12):** the same id is stored under two locale settings; display labels are keyed by id and not stored in a record.

**Saves, authoring checks, independence**
- **L27 (FS13):** a commit emits the checkpoint event; a stage write, a rejection and `ALREADY_TRUE` emit none.
- **L28 (hub_density):** priorities 90, 70, 70, 40 and 10 show the 90 and the two 70s (ordered by id) and drop the rest; the dropped changes stay true.
- **L29 (avoidance_ratio):** 12 beats allow 3, 7 allow 1, 3 allow 0, and 13 beats with 4 `retreat` fails; `wary_distance` never counts.
- **L30 (store_size):** 70 facts give 27,480 bytes; 512 at 100 give 71,680 and 512 at 256 give 151,552.
- **L31 (static):** the store imports nothing from #6 and nothing from #4, and no function takes Bond or a gameplay value; identical writes under two fixture Bond values give identical records, and mass has no effect on any result.
- **L32 (FS10):** the schema has no valence or morality field, and a `loss` fact validates like any other.

### H.2 Integration (BLOCKING: integration test or documented playtest; blocked until the GDDs exist)

- **I1 (#6):** a real save then a cold load gives identical facts, and a Bond rewind restores facts and Bond together.
- **I2 (#16b, #14, #15, #18):** a stub encounter stages a witnessed fact, commits it on success and discards it on failure.
- **I3 (#22):** a telling beat writes through the declared path.
- **I4 (#21, #20):** a gate opens an act, and a codex unlock reads a fact without writing one.
- **I5 (#23, #19):** #23 shows at most 3 changes, and #19 reads witnessed-deed facts only.

### H.3 Manual and Visual (BLOCKING: screenshots in `production/qa/evidence/`, sign-off)

- **M1 (Visual):** hub-return screenshots, with at least 3 candidates, show at most 3 diegetic changes, each tied to a creature, a person or an object, and no list or tally.
- **M2 (UI):** a sweep of every screen touched shows no memory list, journal or "facts discovered" display.
- **M3 (playtest, with sign-off):** testers are asked, unprompted, who noticed what, and whether any reaction read as fear of the player. **Pass is at least 4 of 5 naive testers each naming a specific deed and who noticed it, unprompted, and 0 of 5 reading any reaction as fear of the player.** Testers must not have been told the hypothesis (a tester who knows it cannot give an unprompted notice; this follows the world-state-persistence playtest rule). The threshold is the creative director's recommendation (Open Question 7).

### Non-requirements

No score, no decay, no memory list, no valence, no retroactive pending ledger.

### Flags: not independently testable

1. **"The land remembers" as a felt quality** is covered only by M3.
2. **Content counts** (how many beats or facts an act has) are authoring data and not testable until content exists.
3. **I1 to I5 depend on GDDs that do not exist yet,** and their interfaces are provisional, so L10 and L24 may need revision.
4. **`base_bytes` and `bytes_per_fact` are assumptions,** so L30 proves arithmetic only.
5. **The reader subscription API is provisional,** so L20's order check needs a stub.

## Open Questions

Owners and resolution points are tied to events (no sprint plan exists yet).

| # | Question | Owner | Resolve by |
|---|---|---|---|
| 1 | **The telling-writer exception:** F1 requires that an unwitnessed deed can be remembered through a telling beat, and FS5 keeps "one writer per key" by naming exactly one declared `telling_writer` per definition, for that path alone. Confirm that this narrowed exception to the technical director's rule is acceptable, and that the creative director agrees it is not retroactive credit. | technical-director, creative-director | Before the #22 GDD is approved |
| 2 | **ADR:** the in-memory shape (a RefCounted store with typed records), the thin autoload over an injectable object, the definition file format and location (JSON in the repo is recommended, because definitions are trusted project content and diff well), and the notification mechanism (an ordered callable list rather than signals). | technical-director (decides), lead-programmer (authors) | Before the first fact-store story |
| 3 | **Measure the real bytes per record** with four witnesses (likely above Save/load's 100-byte assumption, up to the 256-byte cap) and the real base. | performance-analyst, lead-programmer | First playable MVP build |
| 4 | **The acknowledgement set and the witness registry:** confirm the eight acknowledgement kinds (`recognition`, `approach`, `tending`, `telling`, `gift`, `settle`, `wary_distance`, `retreat`), and the shape of the registry of witness ids. | #16b designer, narrative-director | Before the #16b GDD is approved |
| 5 | **The staging interface** that #14, #15, #18, #20 and #5 use for encounter effects (Save/load Open Question 14), and what "resolves" means for a quit mid-encounter (the attempt is void). | #14, #15, #18 designers | Before those GDDs are approved |
| 6 | **The reader subscription API and ordering,** and its stub for tests. | lead-programmer | Before the ADR is accepted |
| 7 | **The M3 pass threshold:** recommended as 4 of 5 naive testers naming a specific deed and 0 of 5 reading fear of the player. Confirm. | creative-director, qa-lead | Before the first hub playtest |
| 13 | **#21 must record the telling-path rules** (FS5): a `telling_beat` only on a deed necessarily true given its trigger state, and no progress states added only to feed tellings; and **#19** must treat telling-path facts as floor. | #21 and #19 designers | Before the #22 GDD is approved |
| 8 | **Content:** author the fact-definition table (about 60 to 70 facts across the game; the narrative director's 14-fact Act I example set is the starting point) after #4, #16b, #21 and #22 have beats and before #20, #19 and #23 consume it. The kulan-milk practice, the riddle form and any naming ritual are **UNVERIFIED** until a native-speaker or cultural consultant clears them (Pillar 4). | narrative-director, world-builder, localization-lead | Before `/design-system` for #20, #19 and #23 |
| 9 | **Systems index:** row #5 needs an upstream edge to #8 (records carry its time; Save/load's restore order already assumes it). **RESOLVED 2026-12-17** (row #5 now lists 6, 8). | systems-designer (via `/map-systems`) | Done |
| 10 | **RESOLVED 2026-12-17** (the four sentences were reconciled in Save/load SL4, SL6, SL10 and SL11). **Reconcile Save/load:** SL4 should say a witnessed-deed checkpoint fires on commit, never on a stage write; SL6 should say a fact is written when its beat completes or, inside an encounter, when the encounter resolves in success; SL10 and SL11 should state that facts are never quarantined and that a newer file is refused by the version gate first; and SL11 should add a migration table for a retired id. | systems-designer | With this GDD's registry and index update |
| 11 | **Unwelcome facts at MVP (FS10):** confirm that MVP witnesses acknowledge rather than judge, and that any judgement belongs to #21 or #19. | creative-director | Before the #21 GDD is approved |
| 12 | **Glossary:** `aul` and `kulan` go into the shared glossary, and display labels are keyed by fact id with Kazakh canonical. | localization-lead, narrative-director | Before the first fact label is authored |

**Resolved during this design:** the seven findings from the systems designer's review of Section C were fixed before writing Formulas: the missing result codes and the validation order are now explicit (FS4); the telling path no longer breaks one writer per key without saying so (FS2, FS5, Open Question 1); `max_facts` and `max_record_bytes` are in the gate validation (FS1); a `Dispatching` state exists and a restore voids open stages (FS6, States); "avoidance" is `retreat` only (FS9); and an `UNVERIFIED` fact in a shipping build is a warning, not an error (FS1).
