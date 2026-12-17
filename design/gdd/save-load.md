# Save/Load

> **Status**: In Design
> **Author**: user + agents
> **Last Updated**: 2026-12-16
> **Last Verified**: 2026-12-16
> **Implements Pillar**: Pillar 2 (the land remembers your passage, via the save-scoped fact store); Pillar 1 (growth), via Core Mechanics #2 (Bond): care-earned growth and Bond must survive a quit; Pillar 5 (the ordinary never leaves): an interrupted hunt costs only time, and the earned unit is the kill carried home
> **Creative Director Review (CD-GDD-ALIGN)**: REVISED 2026-12-16 (CONCERNS with two blocking contradictions, both resolved: encounter effects commit at resolution (SL13), and the collision rule is limited to routine checkpoints)

## Summary

Save/load keeps the player's progress between sittings by letting every system with state worth keeping register a state provider, then writing them into one versioned, checksummed file and restoring them in a safe order, all-or-nothing, so a half-restored world can never exist. It exists so that what the player earned (the horse they raised, the deeds the land witnessed) is never lost to a quit, a crash or a bad file, while a hunt in progress may be. It is a one-slot checkpoint with a manual save at MVP, with three slots, a per-install settings store and migration at Vertical Slice.

> **Quick reference** — Layer: `Foundation` · Priority: `MVP` · Key deps: `None` (it imports nothing from any registrant)

## Overview

Save/load keeps the player's progress between sittings. It is a **registration contract**, not a service that knows about the game: every system that has state worth keeping (the world-state fact store, Bond, growth stage, the time of day, the player's standing, the story's act, and later the player's settings) registers a **state provider** with a stable id, a schema version, and a pair of operations to hand over its state and to take it back. Save/load collects those, wraps them in a versioned envelope, writes them, and on load reads, validates, migrates and hands each provider its own state back, in a defined order. It never reaches into a registrant, and a registrant never reaches into another's saved data. That inversion is deliberate: a save system that knows about every system becomes a god object that depends on everything, and every new system would have to edit it.

It owns **when** a save happens (the checkpoint rules), **how many** saves exist (the slot model), **what the file is** (format, location, versioning, integrity), **what happens when it goes wrong** (a missing, corrupt, unreadable or too-new file), and **in what order** state is restored. It owns **no meaning**: what Bond or a witnessed deed *is* belongs to the registrant; what the player sees (a save indicator, a continue screen) belongs to #35 and #39; the camera's state is derived and is never saved.

One rule governs the format: **a save file is untrusted input.** Whatever is written must be data only, never something the engine could execute when it is read, and every value read back is validated against what its provider declares before it is applied. A hand-edited, truncated or foreign file must fail safely and leave the player's previous progress intact.

The payload that matters most is the **fact store** (#5): Pillar 2's "the land remembers your passage" is only true across sessions if what the player did, witnessed and cared about survives a quit. The second is the earned growth of the companion (Bond and stage), which Pillar 1 says is earned and so must not be lost. At **MVP this is a stub**: one slot and a checkpoint, with the full save system (multiple slots, a settings store, migration tooling) at Vertical Slice.

Every interface here is **provisional** until #4, #5, #8, #18, #19, #21, #35 and #39 are designed.

→ *Becomes an ADR (not decided here):* exposing the save service as a thin autoload over an injectable object (the technical director's Godot 4.7 rule), and the choice of on-disk encoding (JSON or a bytes encoding without objects). File location, atomic-write behavior, encryption and corruption behavior in Godot 4.7 are **NOT SOURCEABLE** from `docs/engine-reference/`, which has no coverage of the Core and Persistence domain.

## Player Fantasy

*Framing: indirect. The player never thinks about saving. They feel that what they raised stays raised, and that the world is where they left it.*

> You stop at dusk and come back a week later. The camp is where you left it, and Kerqula is at his tether, exactly as grown as your care made him; the riddle still waits. Lose a hunt to a power cut and you lose the hunt, never the milk you gave or the trust you earned. Fall to a guardian and you stand again at its threshold, with everything you carried and everything you learned.

**What this serves.** Pillar 1 (growth), via Core Mechanics #2 (Bond): what the player earned through care (Bond, growth, standing) is the payload they most fear losing, and the fantasy makes that loss impossible by design. Pillar 2: the land remembers your passage across sittings, because the fact store survives a quit. The promise is deliberately bounded: **what was *earned* is never lost; what was only *attempted* may be.** A hunt under way when the power fails is fair to lose, the milk already given to the foal is not. Without that limit the first power cut would prove the fantasy false.

**The player moments it anchors to.** Returning after a week away; a power cut in the middle of a hunt; a failed guardian attempt (the fall returns the player to the guardian's threshold with everything they carried).

**Alternatives considered** (creative-director, 2026-12-16):
- *"The camp keeps your place"* alone: serves Pillar 2 and comes almost free from the camera GDD's hub-arrival image, but it is about places, and the companion is only one item in the scene. It becomes the scene the return plays in.
- *"The tale resumes where the teller paused"* alone: the only framing that makes a retry feel natural to the story, but the rewinding-narrator device is already strongly associated with *Prince of Persia: The Sands of Time* and *Bastion*, it needs a narrated line on every load (which the MVP stub cannot deliver), and it turns saving into a scene the player notices. Only its idea of the retry point survives, as the guardian's threshold.
- On the hearth: a "rest at the fire to save" ritual is a cliché (the bonfire) and makes the player think about saving. The smoke rising from the yurt's roof-ring (shanyraq) is welcome as set dressing in the return scene, never as the point where saving happens.

**Requirements this fantasy places on other systems** (provisional, like the Overview):
1. **Earned changes are kept the moment they happen, or soon after** (this GDD's checkpoint rules own this; see Core Rules). A change to Bond, growth or a witnessed fact may not wait for dusk or a hub. Losing an attempt in progress is explicitly allowed.
2. **The player returns into a scene, not a void.** Loading puts the player in an authored view (the fixed camera, #2) at a hub or camp, with Kerqula in frame at his current stage and Bond-quality look (#9, #18). The continue screen (#35, #39) is a single action at MVP, with no list of choices.
3. **The open thread is readable again on return:** the riddle, the lie or the missing trophy planted at the end of the last session must be visible in the first look or first exchange, through an object in view or a line from an NPC or the storyteller (#21, #39), which also meets Pillar 2's "witnessed" condition.
4. **Time of day is restored.** Stopping at dusk means resuming at dusk, because "something waits at dusk" is the hook into the next session (#8).
5. **The guardian retry point is the guardian's threshold,** with the gear, trophies and Bond the player arrived with, and failing never costs Bond, growth or standing (#15, #18, #21).
6. **No frightening failure screen.** A corrupt or unreadable file falls back to the last good progress and lands the player in the same kind of readable return scene; the player never meets "data" or "corrupt" wording (copy belongs to #35 and #39).
7. **Saving is never ritualised or announced.** No diegetic save altar or hearth. A save indicator, if one exists (#35), is minimal and outside the fiction.

**Tone and terminology.** Use "keeps", "as you left it", "waits", "remembers", "stays raised". Avoid "safe", "secure", "progress", "slot", "data" in player-facing text, and "weight", "cinematic", "slick", "snappy".

## Detailed Design

### Core Rules

**Decisions recorded (2026-12-16, user):**
- **S1 — Autosave plus a manual save.** Autosave checkpoints always run; the player also has a manual save in the pause menu (SL5). *This differs from the recommended autosave-only model; its fit with the Player Fantasy is resolved in SL5.*
- **S2 — Slots:** one at MVP, **three at Vertical Slice**, each its own playthrough with its own fact store.
- **S3 — "New game" asks for confirmation, then archives the previous playthrough as a recoverable backup** instead of deleting it.
- **S4 — The agreed defaults stand** (everything not marked otherwise below).

**SL1 — The provider contract.** Each system with state worth keeping registers a **state provider**, which declares:
- an **id** (stable, namespaced, never reused), a **schema version** (an integer, 1 or more), a list of provider ids it **requires** at restore time, a **criticality** (`REQUIRED` or `OPTIONAL`), and a **scope** (`SLOT` or `SETTINGS`);
- and implements: **capture** (hand over its state as plain data only, meaning booleans, integers, floats, strings, arrays and dictionaries, never an object, resource or callable), **validate** (pure, no side effects), **migrate** (one version step at a time), **apply** (called only after validation has passed) and **reset to default**.
Save/load calls these on providers; providers never call each other's saved data; and **save/load imports nothing from any registrant**, so a new system never edits it. At MVP every `SLOT` provider is `REQUIRED`. **Providers register only persistent state:** transient activity state (an in-progress hunt, a draw, a mini-game) is never registered, so "earned state only" (SL5) is structural, not a mode.

**SL2 — Registration timing.** Providers register as they initialise. #39 closes registration once boot completes. Loading before the gate closes is an error; registering after it is rejected and logged; a second registration of an existing id is rejected and logged; and a dependency cycle or an unknown `requires` is a registration-time error, caught when the gate closes and never at load.

**SL3 — Two scopes.** `SLOT` providers live inside a slot's file and follow the all-or-nothing rule (SL10). `SETTINGS` providers (the input system's binding overrides and hold/toggle modes, the options screen's values, language and volume) live in a **per-install settings file outside every slot**, loaded at boot before any slot is chosen, and fall back **per provider** to defaults because nothing couples them to world state. **This answers the input GDD's Open Question 9: bindings are stored per install, not per slot,** so a new game or a different slot keeps them. At MVP the settings scope has no registrants (the input system has no rebinding UI yet), so it is built at Vertical Slice.

**SL4 — Autosave checkpoints.** A checkpoint is written at: dawn and dusk transitions; arrival at a hub or journey-leg landmark; a codex unlock; a witnessed deed **committed** to the fact store (the checkpoint fires on commit, never on a stage write, because staged effects are not yet earned; the store emits its event and imports nothing from this system); before a guardian attempt or the Act I wolf fight (the retry point, SL13); and after a mini-game ends. Rules:
- **Routine checkpoints, and the position anchor they record, are set only at calm moments**, never mid-draw or mid-action. A request made during an action, a scene transition or a mini-game is deferred to the next safe moment, with safe moments defined by #39. **Earned-change saves are exempt from that deferral** (next bullet): they capture persistent data only, never an activity, plus the last safe anchor, so the bound holds even during a long mini-game.
- **Earned changes are saved soon after they happen** (the Player Fantasy's requirement 1): a change to Bond, growth, standing or a witnessed fact schedules a save that must run within `earned_save_delay_s` (default 10 s), even if the routine cooldown has not elapsed and even if no safe moment has come. Losing an *attempt* in progress is allowed; losing *earned* care is not.
- Routine checkpoints are coalesced by a **cooldown** (`checkpoint_cooldown_s`, default 60 s): a request inside it becomes one pending save that runs when it ends. Quitting to the menu bypasses the cooldown.

**SL5 — Manual save (S1).** The pause menu offers a manual save. It is a **forced checkpoint**: it bypasses the cooldown and is available at any time while the service is `Ready` (not saving or loading), because earned state is persistent data only. It captures **only persistent state** (the earned state, namely Bond, growth, standing, the fact store and the codex, plus the story's act and the time of day, which are persistent but not earned) and **never an activity in progress**. Because the player asked for it, a manual save gives a **quiet in-menu acknowledgement** (copy and timing owned by #35); autosave stays invisible. The creative director's preference is that the manual save stays "keep it now" on the same slot, since a separately retained manual file would turn it into a rewind habit (Open Question 4). On reload the player returns to the safe anchor of the hub or camp they were in, not to the exact spot. This keeps the fantasy's promise honest: a manual save mid-hunt keeps the milk, not the hunt, and #35's copy says so in the game's voice (it keeps what was earned) without ritual, altar or announcement. At MVP it writes the same single slot as autosave; whether manual saves get their own file at Vertical Slice is an Open Question.

**SL6 — Quitting and reloading.** Quitting at any time loses **only the activity in progress**: a hunt under way resets (a kill not yet carried home is lost, only time is lost), a draw or mini-game attempt is void with no result recorded, and a dialogue reloads from its start. **A fact is written atomically when its witnessed beat completes, or, inside an encounter, when the encounter resolves in success (SL13), never partially**, so no half-written memory can exist. When a state is restored, whether from the retry file, from a fallback to a backup, or from another slot at Vertical Slice, it **rewinds the fact store, Bond, growth, standing, the codex and the time of day together, as one unit from one file**, so memory can never contradict itself; there is no separate memory layer outside the save. **"Continue" uses only the newest valid file;** there is no list of earlier checkpoints to load, because that would bring back save-scumming and make the player think about saves (#35 must not build one). Reloading before an encounter restores the trophies and Bond the player arrived with. Ironman and permadeath are **not wanted, not even as an opt-in**: the concept's Flow State Design "Recovery from failure" rule (which invokes Pillar 3's "committed, not punishing") forbids a punishing backtrack, and Pillar 1 says earned care must survive a quit.

**SL7 — Slots and New game (S2, S3).** MVP has one slot; Vertical Slice has three. "Continue" resumes the most recently used slot. "New game" asks for confirmation and then **archives** the previous playthrough as a single recoverable backup (at MVP, a `.prev` copy of the slot) rather than deleting it. **The archive is recoverable once:** a second "New game" replaces the first archive, and the confirmation (copy owned by #35) says so. If archiving fails, "New game" is aborted and nothing is deleted.

**SL8 — The file.** An **envelope** holds: a magic marker, an envelope version, the game build (informational), a saved-at time (informational), the slot id (inside the envelope, never only in the filename), the payload length and a checksum, followed by the payload `{provider id: {version, data}}`. The encoding is **JSON with a typed codec and sorted keys** (explicit tags for vectors and colours, large integers as strings, enums as stable names, string-only dictionary keys); the final choice, and the thin autoload over an injectable object, are an ADR. The checksum **detects truncation and bit rot; it is not anti-cheat** (this is single-player and a player can recompute it), and there is **no encryption and no compression**. Files are never loaded as resources. Filenames are constructed by the system, never taken from player input.

**SL9 — The save procedure** (behaviour, and the safe-write steps must not be deferred at MVP): capture everything to memory and serialize first, so a failed serialization never touches the disk; write to a temporary file, checking every write result; flush and close; **read the file back and verify** its length, checksum and parse; then rotate the current file to a backup (shifting older backups) and replace it with the temporary file. **Only a file that validated is rotated into a backup**; a known-corrupt slot file is renamed `*.corrupt` instead, so a bad file never displaces a good backup. A crash between the two renames can leave no slot file at all; the load order (SL10) tolerates that by falling to the first backup. If any step fails, **the previous file is untouched**, the temporary file is deleted, a typed error (disk full, denied, locked, read-only, or generic) is returned to the caller, the game carries on with its state in memory, #35 and #39 show a persistent "not saved" indication, and the next checkpoint retries. There is no tight retry loop; a locked file gets one or two short retries. A stale temporary file is deleted at boot. Whether the replace step is atomic, and whether a flush forces data to disk, are **NOT SOURCEABLE**: the read-back verification and the backups are the safety net, so neither is assumed.

**SL10 — The load procedure.** Checks run in this order: a **size cap** (a huge file is rejected before it is parsed), the magic marker, the length, the checksum, the parse, then the envelope version. Then:
- try the slot file, then the first backup, then the second; on any parse, checksum or validation failure, fall to the next. **If all fail, offer New game and never auto-overwrite;** the unreadable files are kept, renamed `*.corrupt`. **A load never writes or alters save data**; its only permitted file operation is that rename, which preserves an unreadable file rather than changing it. A file whose envelope slot id differs from the slot it was loaded as (a copied file) loads normally, is logged, and is re-stamped with the slot it was loaded as on the next save.
- **Two phases.** Phase 1 validates and migrates every provider's data into **staging**, touching no live state. Phase 2 applies in an order derived by a **topological sort over `requires`** (ties broken by id, so the order is deterministic), not enumerated here. The expected order today is #8, #5, #4, #18, #19, #21.
- **All-or-nothing for `SLOT` scope:** one failing provider fails the load, because a half-restored world (fact store restored, Bond defaulted) is worse than a refused load and would break Pillars 1 and 2 silently. A failure *inside* apply is a bug, not a data case: roll back by resetting every provider already applied, and report a failed load.
- **Versions:** a file newer than the build (envelope or a `REQUIRED` provider) is **refused, with no fallback to older backups**, never migrated down and never overwritten, with a "made with a newer version" message. Falling back and then saving would rotate the newer file away in effect, so the player is offered only "update the game" or "New game", and "New game" archives the newer file (SL7). An unknown provider id is **quarantined**, kept verbatim and written back on the next save, never applied. **Facts are never quarantined:** an unknown fact id fails the fact store's validation (SL11), which is consistent only because a newer file is refused by the version gate before an unknown id could appear. A missing `OPTIONAL` provider is reset to default; a missing `REQUIRED` one makes the slot invalid. An `OPTIONAL` provider whose version is newer than the code is likewise reset to default, with its raw block quarantined, and never blocks the slot. Migration is applied in staging only and written back on the next save, never on load.

**SL11 — A save file is untrusted input.** Whatever is read is data only and is validated against what its provider declares before it is applied: types, ranges, enum whitelists, maximum lengths, maximum collection sizes, required and optional fields, and unknown keys rejected. A fact id that no registrant knows is a validation failure for the fact store, and the load fails; it is not silently dropped. **A content change that adds, removes or renames a provider's keys or fact ids requires a schema-version bump** (enforced by a test over the key set), and **retiring or renaming a fact id also needs an entry in that provider's migration table** so that older files still load, so an unknown key in a same-version file is genuinely corruption or tampering, and an older build refuses a newer file by the version gate instead of failing on an unknown key. A hand-edited file with a recomputed checksum and absurd values is caught by `validate`, not by this system.

**SL12 — Camera and other derived state is never saved.** The camera's state is derived (fixed-camera GDD), and so is anything a provider can recompute.

**SL13 — The retry point is its own retained file.** On a single slot, a later autosave or manual save would overwrite the pre-attempt checkpoint, and the backups hold only older rewinds. So the checkpoint written **before a guardian attempt or the Act I wolf fight** is also kept as a separate **retry file**, retained until the encounter resolves (success, or the player leaving it) and then deleted. **Nothing earned is committed during an unresolved encounter (decided 2026-12-16):** effects that would be earned inside the wolf fight or a guardian attempt (a Bond rise from protecting the foal, a witnessed fact, a codex unlock, a trophy) are **staged by their owners (#14, #15, #18, #20, #5) and committed when the encounter resolves in success**, so a failed attempt has nothing earned to lose, and the earned-change loss window does not apply to staged effects (they are not yet earned). This keeps "one file, one unit" and matches the rule that a fact is written when its witnessed beat completes. A failed attempt reloads the retry file, which restores the gear, trophies and Bond the player arrived with and returns them to the encounter's threshold (Player Fantasy requirement 5). The retry file is never a candidate for "Continue", which uses the slot and its backups; a quit mid-attempt resumes from the slot's last safe anchor. At MVP it covers the wolf fight; it extends to guardians with #15.

### States and Transitions

| State | Meaning |
|---|---|
| `Registering` | Providers register as systems initialise; loading is an error |
| `Ready` | The gate has closed; idle |
| `Saving` | A save is in progress (capture, write, verify, replace) |
| `Loading` | A load is in progress (the two phases) |
| `LoadFailed` | No slot file nor backup is valid; New game is offered |

| From | To | Trigger | Requested by |
|---|---|---|---|
| `Registering` | `Ready` | Boot complete, registration gate closed | #39 |
| `Ready` | `Saving` | A checkpoint, an earned-change save, or a manual save | #39 (safe moments), #35 (manual) |
| `Saving` | `Ready` | Success, or a typed failure with the previous file intact | #6 |
| `Ready` | `Loading` | Continue, load or boot | #39 / #35 |
| `Loading` | `Ready` | Both phases succeed | #6 |
| `Loading` | `LoadFailed` | Every candidate file fails | #6 |
| `LoadFailed` | `Ready` | New game chosen | #35 |

**Collision rules:** a save requested during `Saving` or `Loading` is **coalesced** into one pending save and runs afterwards; a load requested during `Saving` waits for it; quitting during `Saving` leaves an orphaned temporary file, which is ignored and deleted at the next boot, and the previous file is used. **A routine checkpoint** requested during a scene transition or a mini-game is deferred to the next safe moment; an earned-change, manual or quit save is **not** deferred (SL4).

### Interactions with Other Systems

All interfaces are **provisional**: none of #4, #5, #8, #18, #19, #20, #21, #35 or #39 has a GDD yet.

| System | Direction | Data | Owner of the interface |
|---|---|---|---|
| **#39 Flow** | #39 ↔ #6 | Closes the registration gate; triggers saves and loads; defines safe moments; restores the hub scene, the anchor position and the time of day; receives typed errors | #39 triggers, #6 executes |
| **#35 Menus** | #35 ↔ #6 | Manual save, Continue, New game (with the archive), the continue screen's slot summary, the "not saved" indication, and the settings screens | #35 presents, #6 supplies |
| **#4 Bond** | #4 → #6 | A `REQUIRED` provider. **Restoring Bond on a reload may set a lower value than the live one** (a rewind). That is not a decrease: the concept now words the rule as "never decreases through play; a load starts a new timeline" (Core Mechanics #2), so the provider needs an explicit restore path that bypasses the write rule (Open Question 5) | #4 |
| **#5 Fact store** | #5 → #6 | A `REQUIRED` provider; restores only registered keys; an unknown key fails validation | #5 |
| **#8 Time** | #8 → #6 | A `REQUIRED` provider; restored first | #8 |
| **#18 Companion growth** | #18 → #6 | Stage and care state; requires #4 and #5 | #18 |
| **#19 Kendebai progression** | #19 → #6 | Standing; requires #5 | #19 |
| **#21 Story progression** | #21 → #6 | The act id and a stable `hook_for_resume`; requires #5 and #8 | #21 |
| **#20 Codex service** | #20 → #6 | The unlocked entries and their classifications, either as its own provider or inside #5's store (Open Question 6) | #20 |
| **#1 Input** | #1 → #6 | `SETTINGS` scope: binding overrides, hold/toggle modes, `brake_hold` enable; Vertical Slice only | #1 |
| **#2 Camera** | none | Camera state is derived and never saved | — |

## Formulas

All formulas are pure math or logic on plain values, so they are unit-testable with no scene and no disk. **None takes Bond or any gameplay value as an input**; provider data is opaque to this system. How Godot 4.7 behaves for atomic rename, flush to disk, JSON number parsing and sorted-key output is **NOT SOURCEABLE** from `docs/engine-reference/`.

The **save_deadline** formula is defined as:

`routine_due = max(t_req, t_last + checkpoint_cooldown_s) ; earned_due = t_earned + earned_save_delay_s ; manual_due = quit_due = t_now ; run_at(routine) = first safe moment at or after routine_due ; run_at(earned, manual, quit) = its due time, with no safe-moment wait`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| t_req | float (s) | 0 and up | calculated | Time a routine checkpoint is requested |
| t_earned | float (s) | 0 and up | calculated | Time of the first unsaved earned change |
| t_last | float (s) | 0 and up | calculated | Start of the last successful save (negative infinity if none) |
| t_now | float (s) | 0 and up | calculated | The current time |
| checkpoint_cooldown_s | float (s) | 15 to 300, default 60 | data file | Routine coalescing window |
| earned_save_delay_s | float (s) | 2 to 30, default 10 | data file | Bound on how long an earned change may stay unsaved |
| write_s | float (s) | 0 and up | calculated | Capture, write, verify and rotate time (unmeasured) |

**Output Range:** the pending save runs at the earliest of its pending dues. The **earned-change loss window is `earned_save_delay_s + write_s`** (default 10 s plus the write), because earned saves are exempt from safe-moment deferral (SL4); the **routine loss window is `cooldown + safe_wait + write_s`**. The bound holds only if the write succeeds. Too low a delay (under 2 s) means a write for every Bond tick; above 30 s breaks the Player Fantasy's requirement 1. A cooldown below the delay makes the delay moot.
**Example:** last save at t = 100. A codex unlock at t = 110 gives `routine_due` = 160. Bond rises at t = 112, so `earned_due` = 122 and the pending save runs at 122; that resets the cooldown, so the next routine due is 182 or later. A quit at t = 130 runs at once, bypassing the cooldown. A manual save at t = 125, during the cooldown, runs at once and clears pending requests.

The **backup_rotation** formula is defined as:

`delete bak_N ; for i = N down to 2: bak_i <- bak_(i-1) ; bak_1 <- slot (only if slot validated; otherwise slot is renamed *.corrupt) ; slot <- tmp ; .prev and .retry are never rotated`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| backup_count (N) | int | 1 to 5, default 2 | data file | Numbered backups kept |
| slot, bak_i, tmp | file | n/a | constant | Current file, rotated backups, the verified temporary file |
| .prev, .retry | file | n/a | constant | The New game archive (SL7) and the retry file (SL13), outside the rotation |

**Output Range:** at most N + 3 files per slot (the slot, N backups, `.prev`, `.retry`). N of 1 gives one fallback; above 5 only adds stale rewinds. `.prev` and `.retry` are never load candidates for "Continue".
**Example (N = 2):** save 1: slot = A. Save 2: slot = B, bak1 = A. Save 3: C, B, A. Save 4: D, C, B (A is dropped).

The **size_gate** formula is defined as:

`reject if bytes > hard_cap ; warn if bytes > target ; facts_to_cap = (hard_cap - base_bytes) / bytes_per_fact`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| hard_cap | int (bytes) | 1 to 16 MB, default 4 MB (4,194,304) | data file | A larger file is refused before parsing |
| target | int (bytes) | 64 KB to 1 MB, default 256 KB (262,144) | data file | Warning only |
| base_bytes | int (bytes) | 20,480 (assumption) | constant | Non-fact payload; to be measured |
| bytes_per_fact | int (bytes) | 100 (assumption) | constant | To be measured |

**Output Range:** reject, warn, or ok. The same cap applies on write, so a file the loader would refuse is never written. A cap below the target makes the warning dead; one set too high lets a hostile file exhaust memory.
**Example:** (4,194,304 − 20,480) / 100 = 41,738 facts reach the cap; (262,144 − 20,480) / 100 = 2,416 facts reach the target.

The **integer_encoding** formula is defined as:

`encode(n) = n if |n| <= 2^53 - 1, else the decimal string of n ; decode accepts an integral number in range, or a string matching ^-?[0-9]+$ that fits a 64-bit integer`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| n | int | 64-bit | calculated | An integer field |
| limit | int | 9,007,199,254,740,991 | constant | 2^53 − 1 |

**Output Range:** a number or a decimal string. A fractional or out-of-range number, a non-numeric string, or an overflow fails the provider's validation.
**Example:** 42 encodes as `42`. 9,007,199,254,740,992 encodes as `"9007199254740992"` and decodes to the same integer. The round trip `decode(encode(n)) == n` holds for every 64-bit integer.

The **restore_order** formula is defined as:

`order = Kahn topological sort over each provider's requires ; among ready providers, take the smallest id ; a cycle exists if the sorted count is less than the registered count`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| id, requires | string, list | registered ids | calculated | The provider graph |

**Output Range:** a permutation of every provider, or a registration-time error naming the leftover ids (raised when the gate closes). An unknown `requires` is also an error.
**Example (ids compared as the numbers shown, for illustration):** with #5 requiring #8, #4 requiring #5, #18 requiring #4 and #5, #19 requiring #5, and #21 requiring #5 and #8: ready = {#8}, take #8; then #5; ready = {#4, #19, #21}, take #4; then #18 joins, ready = {#18, #19, #21}, take them in order. The result is #8, #5, #4, #18, #19, #21. If #5 also required #18, none of #5, #4 or #18 could be sorted and the gate would fail. Real ids are namespaced strings compared bytewise, so the exact sequence may differ; tests assert "every provider appears after its requires" and determinism.

The **load_candidates** formula is defined as:

`candidates = [slot, bak_1 .. bak_N] ; loaded = the first that passes size, magic, length, checksum, parse, version and validate ; told_fallback = (index > 0)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| index | int | 0 to N | calculated | Which candidate loaded |

**Output Range:** an index from 0 to N, or `LoadFailed`. Index 0 is the normal return. A greater index uses the same return scene, with the file's saved-at time on the continue screen and no "corrupt" wording. A candidate refused for being **newer** ends the search (SL10) rather than falling through. `.prev` and `.retry` are never tried.
**Example:** the slot file is truncated and the first backup is valid: the backup loads and the player sees the earlier time.

The **load_time_budget** formula is defined as:

`t_load = candidates_tried * (t_read + t_parse + t_validate) + t_apply, required to be at most load_budget_ms`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| load_budget_ms | int (ms) | 100 to 1000, default 250 | data file | Target, unmeasured |

**Output Range:** pass or fail against the budget. **Example:** 3 tries at 40 ms each plus 30 ms to apply is 150 ms, which passes. Too low a budget fails on slow disks; above 1 s the continue screen stalls and #39 needs a loading state.

## Edge Cases

- **If a file is truncated mid-write**: the length and checksum checks fail, the load falls to the next candidate, and the previous file is untouched because the write went to a temporary file.
- **If the disk is full**: a typed error is returned, the temporary file is deleted, the old file is kept, "not saved" shows, and the next checkpoint retries without a loop.
- **If the player quits during a save**: the orphaned temporary file is ignored and deleted at the next boot, and the slot (or a backup) loads.
- **If a routine checkpoint falls inside the cooldown**: it becomes one pending save that runs at `t_last + cooldown`.
- **If an earned change happens during a long mini-game or transition**: its save runs at `earned_due` regardless, capturing persistent data and the last safe anchor (SL4).
- **If a manual save is made during the cooldown**: it runs at once and clears pending requests.
- **If a manual save is made mid-hunt**: only earned state is captured, and a reload returns the player to the hub's safe anchor with the hunt gone.
- **If two providers register the same id**: the second is rejected and logged.
- **If a provider registers after the gate**: it is rejected and logged.
- **If a `REQUIRED` provider is missing in code**: the gate close fails with a registration error.
- **If a file holds an unknown provider id**: it is quarantined and rewritten verbatim on the next save, never applied.
- **If a file holds an unknown fact key**: fact-store validation fails, the load fails, and it falls to the next candidate. A content change that adds keys must have bumped the schema version (SL11).
- **If a file has a newer envelope version, or a newer `REQUIRED` provider version**: it is refused with no fallback to older backups and never overwritten; the player is offered "update the game" or "New game", and "New game" archives the newer file.
- **If an `OPTIONAL` provider has a newer version**: that provider resets to default and its raw block is preserved in quarantine.
- **If a hand-edited file has a valid checksum and absurd values**: the provider's `validate` fails and the load falls to the next candidate.
- **If a save is requested during a scene transition or mini-game**: a routine checkpoint is deferred to the next safe moment; an earned-change, manual or quit save runs at its due time.
- **If every candidate fails**: `LoadFailed` is entered, New game is offered, nothing is overwritten automatically, and the unreadable files are renamed `*.corrupt`.
- **If it is the first boot and no save exists**: there is no candidate, which is a normal new game, not `LoadFailed`.
- **If New game is chosen while a playthrough exists**: after confirmation the slot is copied to `.prev`, replacing any earlier `.prev`; if archiving fails, New game is aborted, the player is told, and nothing is deleted.
- **If an earlier checkpoint with a lower Bond is reloaded**: the lower value is restored as a rewind, with no clamp (the Bond interface's no-decrease rule governs play, not a restore).
- **If a failed guardian attempt or wolf fight is reloaded**: the retry file restores the gear, trophies and Bond the player arrived with and returns them to the encounter's threshold; later autosaves during the attempt did not overwrite it, and nothing earned inside the attempt was committed, so nothing earned is lost (SL13).
- **If the player quits or the power fails mid-encounter**: the attempt is void; staged effects are discarded, never committed; "Continue" resumes from the slot's last safe anchor (SL13).
- **If a load is requested during a save**: it waits for the save to finish.
- **If the settings file is corrupt while the slot is fine**: each `SETTINGS` provider resets to its default and the slot loads.
- **If the settings file is missing**: all defaults apply and it is created on the next settings change.
- **If the username or path is non-ASCII**: filenames are constructed by the system and the path is used as given; behavior is **NOT SOURCEABLE** and needs a manual test on each target OS.
- **If a stale temporary file exists at boot**: it is deleted.
- **If a crash happens between the two renames of a rotation**: no slot file may exist; the load falls to the first backup.
- **If the build is downgraded**: a newer envelope or `REQUIRED` provider is refused (above), and an older file loads.
- **If a save is copied between machines, or two valid files conflict (a Steam Cloud conflict)**: a file whose envelope slot id differs from the slot it is loaded as loads normally and is re-stamped on the next save; two valid files are never auto-merged. Which one wins is an Open Question.

## Dependencies

**Upstream (this system depends on):** none. This is a Foundation system. It imports nothing from any registrant (SL1), has **no dependency on #2** (camera state is derived and never saved, SL12) and none on #4 beyond treating its provider as opaque data.

**Soft inputs received at runtime** (data, not dependencies): the closing of the registration gate and the definition of safe moments from #39, and the providers that register themselves. If no provider registers, the save contains only the envelope.

**Downstream (these depend on this system):**

| System | Hard / soft | Nature of the dependency |
|---|---|---|
| #4 Bond, #5 Fact store, #8 Time, #18 Companion growth, #19 Kendebai progression, #21 Story progression | Hard | Each registers a `REQUIRED` `SLOT` provider; restore order is derived from their `requires` |
| #20 Codex service | Hard | Registers its own provider, or stores its state inside #5 (Open Question 6) |
| #39 Scene/flow | Hard | Closes the registration gate, triggers saves and loads, defines safe moments, restores the scene, anchor and time, receives typed errors |
| #35 Menus/settings | Hard | Manual save, Continue, New game, the slot summary, the "not saved" indication, and the settings screens |
| #1 Input | Soft | A `SETTINGS` provider (binding overrides and modes) at Vertical Slice only |
| #15 Guardians | Soft | The retry file extends from the wolf fight to guardians (SL13) |

**Bidirectional consistency to enforce** (none of these GDDs exists yet except #1 and #2, so each author must record the edge): #4, #5, #8, #18, #19, #20, #21 must list #6 as upstream and state their provider's id, version, `requires` and criticality; #39 must record that it closes the gate and defines safe moments; #35 must record the manual save, New game and "not saved" requirements; #1's GDD already lists #6 as a soft upstream.

**Provisional assumptions** (made because the dependents are undesigned): the shape of the provider interface, the safe-moment definition, the continue screen's content, and the set of providers. Each is flagged in Open Questions.

## Tuning Knobs

Every value is data-driven (a configuration resource, never a constant in code), and **none may depend on Bond or any other game state**. "Designer" means a project-level default. Nothing here is player-facing except the settings that belong to the input and options providers. All numbers are **provisional and unmeasured**.

| Knob | Type | Safe range | Default | What it affects, and the extremes |
|---|---|---|---|---|
| `checkpoint_cooldown_s` | float (s) | 15 to 300 | 60 | Coalescing window for routine checkpoints. Too low: write spam and hitching. Too high: a crash loses a lot |
| `earned_save_delay_s` | float (s) | 2 to 30 | 10 | The bound on how long an earned change may stay unsaved. Under 2: a write per Bond tick. Over 30: breaks the Player Fantasy's requirement 1. Below the cooldown it overrides it; above it, it is moot |
| `backup_count` | int | 1 to 5 | 2 | Numbered backups kept. 0 would mean one bad write loses everything; more than 5 is clutter |
| `slot_count` | int | MVP 1; Vertical Slice 3 (range 1 to 10) | 1 / 3 | UI and validation cost per slot |
| `size_hard_cap` | int (bytes) | 1 to 16 MB | 4 MB | A larger file is refused unparsed, and never written. Too high: a hostile file can exhaust memory |
| `size_target` | int (bytes) | 64 KB to 1 MB | 256 KB | A warning only; an unbounded fact store is the likely cause of exceeding it |
| `load_budget_ms` | int (ms) | 100 to 1000 | 250 | A check. Over 1 s, #39 needs a loading state |
| `write_retry_count` | int | 0 to 3 | 2 | Short retries on a locked file, then fail. No tight loop |
| Hold interval of the "not saved" indication | owned by #35 | — | — | Copy and timing belong to #35, not here |

**Constants, not knobs:** the envelope's magic marker, the integer-encoding limit (2^53 − 1), and the order of load checks.

**Interactions between knobs:** `earned_save_delay_s` below `checkpoint_cooldown_s` is intended (earned changes override the cooldown); the reverse makes the delay moot. `size_hard_cap` must exceed `size_target`, and the size gate also applies on write. `backup_count` plus the slot count multiply the number of files per install.

**Cross-references (not duplicated here):** the file layout, safe-moment definition and scene restore belong to #39; the continue screen and the "not saved" copy belong to #35; the contents of each provider belong to its owner.

## Visual/Audio Requirements

This system has no art or sound of its own. It places these requirements on others, all following from the Player Fantasy:
- **The return scene** (owned by #23, #9, #18, #39): on loading, the player stands in an authored view at a hub or camp, with Kerqula in frame at his current stage and Bond-quality look, the camp as it was left, and the open thread readable in the first look. Smoke rising from the yurt's roof-ring (the shanyraq) is welcome set dressing; it is **never** the point where saving happens.
- **No diegetic save altar, hearth ritual or announcement.** Saving is not shown in the fiction (Player Fantasy requirement 7).
- **Audio:** no jingle or sound announces a save. The "not saved" indication, if it has a sound at all, is a quiet, non-diegetic cue owned by #35 and #36.

## Game Feel

*Feel is a design target here because the best save is one the player never notices, and the worst is one that makes them think about data.*

| Target | Value | Why |
|---|---|---|
| Notice | A successful **autosave** is invisible: no hitch the player can see, no icon, no sound. A **manual** save the player asked for gets one quiet in-menu acknowledgement (owned by #35), which is acknowledging a request, not announcing a save | Saving is never ritualised or announced |
| Hitch | Capture and serialization stay within the frame budget on the main thread at a calm moment (**unmeasured**; threading is **NOT SOURCEABLE**) | A routine save at a calm moment, and an earned-change save during action, must not drop a visible frame |
| Return | The player is back in a readable scene within the load budget (250 ms, plus #39's scene load) | A return should feel like walking back into camp |
| Failure | A failed save is a quiet, persistent "not saved" mark, never a modal | A frightening screen breaks the fantasy |
| Failed load | The same kind of readable return scene, from a backup, with the earlier time on the continue screen | "Corrupt" and "data" are never the player's words |
| Language | "Keeps", "as you left it", "waits", "remembers", "stays raised" | The Player Fantasy's voice |

Feel is verified by playtest and by the manual checklist in Acceptance Criteria, not by automation.

## UI Requirements

This system draws no UI. It places these requirements on #35 and #39:
- **The continue screen** is a single action at MVP, with no list of choices. It shows the act, the hub or leg, the time of day, and **the seeded hook as one in-fiction line** (the unanswered riddle, the missing trophy), never a quest log (which would pressure the anti-pillar against map-icon bloat). #21 exposes a stable act id and a `hook_for_resume`.
- **A manual save** in the pause menu, with copy that is honest about what it keeps (what was earned, not a hunt in progress) and in the game's voice, without ritual or announcement.
- **A "not saved" indication** that is minimal, persistent until the next success, and outside the fiction.
- **New game** asks for confirmation, states that the previous playthrough is kept once and that an earlier kept one is replaced, and aborts if archiving fails.
- **Failure and version messages** use in-voice copy: a file from a newer version ("made with a newer version of the game") offers "update the game" or "New game"; an all-backups failure offers "New game" and never says "corrupt" or "data".
- **At Vertical Slice,** a three-slot screen where each slot shows its summary line; settings (bindings, language, volume) are stored per install and are not part of any slot.

> **📌 UX Flag: Save/load.** This system has UI requirements. In Pre-Production, run `/ux-design` to create a UX spec for each screen it contributes to (the continue screen, the pause-menu save, the "not saved" indication, the New game confirmation, the failure messages, and the slot screen) **before** writing epics. Stories that reference UI should cite `design/ux/[screen].md`, not the GDD directly.

## Cross-References

This GDD references the following mechanics and values owned by other systems. **None of those GDDs exists yet** except #1 and #2, so most are *provisional* statements of what is expected of the owner.

| This document references | Owned by | Specific thing referenced | Nature |
|---|---|---|---|
| Binding overrides and hold/toggle modes as a versioned settings blob; Open Question 9 | #1 Input (GDD exists) | Stored per install, answered here (SL3) | Interface / decision |
| Camera state is derived and never saved | #2 Fixed camera (GDD exists) | "Camera state: none" row | Rule |
| Bond "never decreases through play; a load starts a new timeline" | #4 Bond; `design/gdd/game-concept.md` Core Mechanics #2 | A restore may set a lower value as a rewind, through an explicit restore path (Open Question 5) | Rule |
| The fact store, one writer per key, registered ids, witness and stake | #5 | Restores only registered keys; an unknown key fails validation | Rule |
| Time of day restored first | #8 | A `REQUIRED` provider; the "something waits at dusk" hook | Interface |
| Growth stage and care state | #18 | A `REQUIRED` provider; requires #4 and #5 | Interface |
| Standing | #19 | A `REQUIRED` provider; requires #5 | Interface |
| Act id and `hook_for_resume` | #21 | A `REQUIRED` provider; requires #5 and #8 | Interface |
| Codex unlock state | #20 | Own provider, or inside #5 (Open Question 6) | Interface |
| Safe moments, the registration gate, scene and anchor restore | #39 | Triggers saves and loads | Interface |
| Continue screen, manual save, New game, "not saved" | #35 | Copy and layout | Interface |
| The retry point | #15 Guardians; the Act I wolf fight (#14) | SL13 | Rule |
| "A failed guardian attempt returns to a readable retry point, never a punishing backtrack" | `design/gdd/game-concept.md` (Core Loop) | The design test behind SL13 | Pillar / rule |
| Pillar 1 (earned care survives a quit) and Pillar 2 (the land remembers) | `design/gdd/game-concept.md` | The Player Fantasy | Pillar |

Source documents: `design/gdd/game-concept.md` (Core Loop, Pillars 1 and 2, Core Mechanics #6), `design/gdd/systems-index.md` (Review Notes, the technical director's rules), `design/gdd/input-control-mapping.md` (R10, Open Question 9), `design/gdd/fixed-camera.md` (Interactions), `docs/engine-reference/godot/breaking-changes.md` (the only sourced engine fact: `FileAccess.store_*` returns `bool` since 4.4).

## Acceptance Criteria

*Drafted with `qa-lead` (2026-12-16). Logic and Integration are BLOCKING; UI screenshots are BLOCKING at every `qa.level`; Config is ADVISORY (`testing.strict` unset, coding-standards defaults). Logic tests live in `tests/unit/save_load/save_[feature]_test.gd` and use an **in-memory store and a scripted clock**, with no scene, no disk and no real device. Engine behavior (atomic rename, flush, JSON number parsing, `user://`) is NOT SOURCEABLE, so unit tests prove only our own logic.*

### H.1 Logic (automated, BLOCKING)

- **L01 (SL1, SL11):** **GIVEN** a stub provider, **WHEN** it is captured, **THEN** every value is a boolean, int, float, string, array or dictionary; a captured object, resource or callable is rejected; a provider missing an id, a version of 1 or more, `requires`, criticality or scope is rejected.
- **L02 (SL2):** **GIVEN** a gate not yet closed, **THEN** load is an error. After it closes, a registration is rejected and logged; a duplicate id is rejected and logged; a cycle (#5 requiring #18) or an unknown `requires` fails at gate close, naming the leftover ids; a missing `REQUIRED` provider fails gate close.
- **L03 (restore_order):** **GIVEN** the worked graph, **THEN** every provider comes after its `requires`, and the order is identical across 100 runs and across registration shuffles. The id-ordered illustration is checked only with test ids that compare that way.
- **L04 (SL10, two-phase and rollback):** **GIVEN** a failing `validate` in any one provider, **WHEN** loading, **THEN** no live state changes and the load fails. **GIVEN** `apply` throws in the third of six providers, **THEN** the three already applied are reset to default and a failed load is reported.
- **L05 (SL10, `OPTIONAL`):** a missing `OPTIONAL` provider resets to default; a missing `REQUIRED` one invalidates the slot; an `OPTIONAL` provider with a newer version resets to default and its raw block is quarantined.
- **L06 (save_deadline):** **GIVEN** a last save at 100, **WHEN** a codex unlock happens at 110, **THEN** `routine_due` is 160; a Bond rise at 112 saves at 122; a quit at 130 saves at 130; a manual save at 125 saves at 125 and clears pending requests.
- **L07 (SL4, loss window):** **GIVEN** a scripted clock and a 600 s mini-game with routine saves deferred, **WHEN** Bond rises at t, **THEN** a save runs at t + `earned_save_delay_s` and captures persistent data plus the last safe anchor; a routine checkpoint made during the mini-game runs only at the next safe moment. The loss window is no more than `earned_save_delay_s + write_s`, and holds only if the write succeeds.
- **L08 (SL4, cooldown):** two routine requests inside 60 s coalesce into one save at `t_last + cooldown`; quitting bypasses the cooldown; a request during `Saving` or `Loading` is coalesced; a load requested during `Saving` waits.
- **L09 (SL5, manual save):** a manual save is accepted in `Ready` and refused in `Saving` or `Loading`. With a hunt, draw or mini-game in progress, the payload contains only registered persistent providers (**static:** no activity state is registered), and a reload gives the hub anchor and no hunt.
- **L10 (SL6, rewind):** **GIVEN** checkpoint A (Bond 40) and live state at Bond 55, **WHEN** A is reloaded, **THEN** the fact store, Bond, growth, standing, codex and time all equal A together, Bond is 40 with no clamp, and reloading a file that fails validation changes none of them.
- **L11 (SL6, quit):** a quit mid-activity leaves the previous file intact and records no result for the activity; a fact is written whole or not at all (a failure injected between a fact's two halves leaves no partial fact).
- **L12 (SL7, New game):** after confirmation the slot is copied to `.prev`, replacing any earlier `.prev`; **GIVEN** an injected archive failure, **THEN** New game aborts and no file is deleted or changed.
- **L13 (SL9, save procedure):** a serialization failure leaves the disk untouched; an injected failure at each step (write, flush, read-back, rotate) leaves the previous file untouched and the temporary file deleted; each failure returns its typed error (full, denied, locked, read-only, generic); the next checkpoint retries with no tight loop; a locked file gets at most `write_retry_count` short retries; a stale temporary file is deleted at boot.
- **L14 (backup_rotation, N = 2):** after saves 1 to 4, slot = D, bak1 = C and bak2 = B (A is dropped); a slot file that failed validation is renamed `*.corrupt` and not rotated into a backup; rotation never touches `.prev` or `.retry`; the file count is at most N + 3.
- **L15 (SL10, candidates):** a truncated slot with a valid bak1 loads bak1 (index 1) with no "corrupt" wording; if all candidates fail the state is `LoadFailed`, nothing is overwritten and the files are renamed `*.corrupt`; a crash between the two renames leaves no slot file, so bak1 loads; `.prev` and `.retry` are never candidates. **Spy:** a load's only file operation is the `*.corrupt` rename.
- **L16 (SL10, versions):** a newer envelope or newer `REQUIRED` provider is refused with no fallback to older backups and no overwrite; only "update" or "New game" is offered, and "New game" archives the newer file; an unknown provider id is quarantined and written back verbatim on the next save, never applied.
- **L17 (SL13, retry file):** the pre-attempt checkpoint is also kept as `.retry`; three autosaves during the attempt leave `.retry` unchanged; a reload restores the arrival gear, trophies, Bond and threshold; `.retry` is deleted on resolution or on leaving the encounter; "Continue" ignores `.retry`. **GIVEN** a stub encounter that stages a Bond rise, a witnessed fact and a codex unlock, **WHEN** the attempt fails and the retry file reloads, **THEN** none of the three was committed and the state equals the arrival state; **WHEN** it succeeds, **THEN** all three commit together. **GIVEN** a quit mid-encounter, **THEN** the staged effects are discarded.
- **L18 (size_gate):** 4,194,304 bytes is ok and 4,194,305 is rejected before parsing; the same cap applies on write, so no over-cap file is written; above 262,144 bytes only warns; 41,738 facts reach the cap and 2,416 reach the target.
- **L19 (integer_encoding):** 42 encodes as `42`; 2^53 encodes as the string `"9007199254740992"`; `decode(encode(n)) == n` holds for 2^53 − 1, 2^53, 2^63 − 1 and −2^63; a fractional number, a non-numeric string or an overflow fails validation.
- **L20 (SL11, untrusted input):** each of these fails `validate`: wrong type, out-of-range value, enum not whitelisted, over-length string, over-size collection, unknown key, and unknown fact id (the load fails and falls through, never a silent drop); a recomputed checksum with absurd values is caught by `validate`. **Static:** a key-set test fails if a provider's keys or fact ids change without a schema-version bump.
- **L21 (SL8, SL12, static):** the save layer imports, preloads and names nothing from any registrant; there is no `load`, `preload` or resource-loader call on a save path, and no `.tres`, `.res` or object is ever loaded from a save; no camera state is a provider; filenames are built by the system only.
- **L22 (SL3, settings):** a corrupt settings file resets each `SETTINGS` provider to its default and the slot still loads; a missing settings file means defaults; a New game or another slot keeps the bindings; one provider failing resets only that provider.
- **L23 (first boot):** no candidates means a normal new game, not `LoadFailed`.
- **E01 (Config, ADVISORY):** the `load_budget_ms` check: 3 tries at 40 ms plus 30 ms apply is 150 ms and passes against 250 ms; run it against the real file store, not the in-memory one.

### H.2 Integration (BLOCKING: integration test or documented playtest)

- **I1 (SL1, SL10; #4, #5, #8, #18, #19, #21):** the real providers register, save and cold-load to identical state in the restore order, and Bond rewinds below the live value. Blocked per provider until its GDD exists.
- **I2 (SL9, real file store):** a save-and-load round trip on disk; a deleted slot falls to a backup; a truncated file and a flipped byte are each refused by the checksum.
- **I3 (SL4; #39):** safe-moment deferral, the registration gate and typed errors reach #39. Blocked until #39 exists.
- **I4 (#35):** Continue, manual save, the New game confirmation and the "not saved" indication are driven through the menus. Blocked until #35 exists.

### H.3 Manual and UI (BLOCKING: retained screenshots in `production/qa/evidence/`, sign-off)

- **M1 (UI; #35, #39):** screenshots of the continue screen, the "not saved" indication, the New game confirmation (stating that the archive is recoverable once), the newer-version message, and the fallback return scene. None shows "data", "corrupt" or "slot".
- **M2 (manual checklist, engine-programmer; each run logged):** kill the process mid-write; truncate a file; flip a byte; fill a small disk; a read-only directory; a non-ASCII path; the Flatpak path; a Steam Cloud conflict.
- **M3 (return scene):** a screenshot of the first look after a return shows the open thread, Kerqula at his stage, and the saved time of day.

### Non-requirements

No encryption; no anti-cheat (the checksum detects truncation and rot only); no ironman or permadeath; no cloud code; no diegetic save altar or hearth; no compression; no "Continue" from `.prev` or `.retry`.

### Flags: not independently testable

1. **Atomic rename, flush, JSON number parsing and `user://` behavior are NOT SOURCEABLE.** L13, L14 and I2 prove only our logic, so M2 is the real check.
2. **`write_s` and the file-size constants are unmeasured,** so L18 and E01 use assumptions, and whether the loss bound holds on a real disk is untestable until `write_s` is measured.
3. **"Safe moment" is defined by #39,** so L07 needs a stub for it.
4. **The Steam Cloud winner, and whether manual saves get their own file,** are Open Questions.
5. **Snapshot and provider field names are provisional** until the registrants' GDDs exist, so L01 and L20 will need revision then.

## Open Questions

Owners and resolution points are tied to events (no sprint plan exists yet).

| # | Question | Owner | Resolve by |
|---|---|---|---|
| 1 | **ADR:** expose the save service as a thin autoload over an injectable object, with an injectable store (a memory store for tests); the on-disk encoding (JSON with a typed codec and sorted keys is recommended); provider id naming; and where the key-set versioning test lives. | technical-director (decides), lead-programmer (authors) | Before the first save story |
| 2 | **Godot 4.7 file and serialization behavior is NOT SOURCEABLE** from `docs/engine-reference/`: `user://` location per OS (including the Flatpak sandbox), atomic rename, whether a flush reaches disk, JSON number parsing and `sort_keys`, hashing for the checksum, and threading. The reference has no Core/Persistence module. | technical-director, engine-programmer | Before the ADR is accepted; consider extending the engine reference |
| 3 | **Measure** `write_s`, `base_bytes`, `bytes_per_fact`, the file size and the load time on the first playable build. Every number in the formulas is an assumption until then. | lead-programmer, performance-analyst | First playable MVP build |
| 4 | **Do manual saves get their own file at Vertical Slice?** On a single slot file, a later autosave overwrites a manual save (the backups hold only earlier states). S1 added the manual save; whether it is a separate retained file, or "Save as" to another slot, is open. **The creative director prefers it stays "keep it now" on the same slot:** a separately retained file would turn it into a rewind tool and a habit. | game-designer, #35 designer | Before the Vertical Slice slot screen is specced |
| 14 | **Staged encounter effects (SL13):** #14, #15, #18, #20 and #5 must stage anything earned inside an encounter and commit it at success; define the staging interface, and what "resolves" means for a quit mid-encounter (the attempt is void). | #14, #15, #18 designers | Before those GDDs are approved |
| 5 | **Bond restore as a rewind:** the Bond rule is now worded upstream as "never decreases through play; a load starts a new timeline" (Core Mechanics #2, edited 2026-12-16), so a restore is not an exception to it. The #4 GDD must still give its provider an explicit restore path that bypasses the write rule. | #4 designer | Before the #4 GDD is approved |
| 6 | **Codex unlock state:** its own provider, or stored inside #5's fact store. **RESOLVED 2026-12-17** (fact-store decision F3): #20 keeps its own provider and requires #5, so an unlock is never itself a fact. | #20 and #5 designers | Done |
| 7 | **#39:** define safe moments, close the registration gate, restore the scene, anchor and time, and receive typed errors. | #39 designer | Before the #39 GDD is approved |
| 8 | **#21:** expose a stable act id and a `hook_for_resume`; the hook must be readable in the first look on return. | #21 designer | Before the #21 GDD is approved |
| 9 | **Steam Cloud conflicts:** which file wins when two valid files differ (the proposal is: the newer saved-at wins, and the other is renamed `*.conflict`, never auto-merged). Epic's cloud setup is unsourced. | producer, engine-programmer | Before the first Steam build |
| 10 | **(Addressed 2026-12-17 in the fact-store GDD, FS1 and FS12: ids follow an ASCII naming rule and never change with language; labels are separate localized strings keyed by id. Localization-lead to confirm.)** **Saved fact ids must be language-neutral** (Pillar 4: Kazakh is the source language, and a saved id must not change with the interface language). | #5 designer, localization-lead | Before the #5 GDD is approved |
| 11 | **Retry file lifetime:** exactly when "the player leaving the encounter" deletes `.retry`, for the wolf fight (MVP) and for guardians (#15). | #14 and #15 designers | Before those GDDs are approved |
| 12 | **Systems index:** rows #8, #18, #19 and #20 register providers, so each needs an upstream edge to #6. **RESOLVED 2026-12-16** (rows updated). | systems-designer (via `/map-systems`) | Done |
| 13 | **Settings file format and location,** and its Steam Cloud policy (per install; not cloud-synced by default). Built at Vertical Slice. | #35 designer, engine-programmer | Before Vertical Slice |

**Resolved during this design:** ten findings from the systems-designer's review of Section C were fixed before writing Formulas: earned-change saves are exempt from safe-moment deferral (SL4); "earned state only" is structural, because activities are never registered (SL1); the retry point is its own retained file (SL13); a load never alters save data and may only rename an unreadable file (SL10); a newer-version file is refused with no fallback (SL10); only a validated file is rotated into a backup, and a crash between renames is tolerated (SL9); the second New game replaces the first archive and says so (SL7); a content change to a provider's keys requires a schema-version bump (SL11); manual save is available whenever the service is `Ready` (SL5); and a copied file's slot id is re-stamped on the next save (SL10).
