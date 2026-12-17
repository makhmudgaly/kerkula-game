# Input & Control Mapping

> **Status**: In Design
> **Author**: user + agents
> **Last Updated**: 2026-12-16
> **Last Verified**: 2026-12-16
> **Implements Pillar**: Pillar 3 (weight delivers the spectacle) and Pillar 1 (miraculous in speed, earned in direction), the latter via Core Mechanics #2's rule that Bond gates capability, never responsiveness
> **Creative Director Review (CD-GDD-ALIGN)**: REVISED 2026-12-16 (CONCERNS, none blocking; six wording and contract edits applied)

## Summary

Input & control mapping turns the player's keyboard and mouse into a fixed vocabulary of named intents, decides which system receives them (open world, dialogue, menu, mini-game or pause), and guarantees one rule above all: input is never delayed, smoothed or reshaped by Bond, growth stage or mass. It exists so that the weight the game promises lives in the horse and the world and never in the controls, which is how a miss stays the player's own timing and a foal answers exactly as asked. It ships keyboard-and-mouse only at MVP, with hold/toggle choices and written accessibility requirements, and defers gamepad and the rebinding screen to Vertical Slice.

> **Quick reference** — Layer: `Foundation` · Priority: `MVP` · Key deps: `None` (soft: #6 Save/load, Vertical Slice only)

## Overview

Input & control mapping is the layer between the player's hands and every verb the game resolves. It defines the **vocabulary of player intents** (move, aim, draw, loose, mount/dismount, brake, interact, call Kerqula, open the codex, pause, and so on), the **default bindings** for keyboard-and-mouse (the only shipped scheme at MVP; a gamepad scheme is deferred to Vertical Slice, decision D1), the **rules for rebinding** them, and the **routing rules** that decide which system receives an intent at any moment (open world, a menu, a dialogue, or a mini-game). It also exposes which device the player is currently using, so that prompts and focus behavior can match it.

It owns *what the player can express, when, and how reliably*. It deliberately owns **no gameplay meaning**: what a draw costs, how steady an aim holds, how sharply Kerqula turns are all decided by the shared verb layer (#3), the resolvers it feeds (#10–#14), and Bond (#4). The one rule this system *does* own on their behalf is a prohibition that two prototypes converged on: **input is read as the player's direction and commitment, and is never delayed, filtered, damped or reshaped by Bond, growth stage, mass or any other game state.** Bond may gate capability (turn radius, brake authority, gaits) but never input responsiveness. A foal and a tulpar receive the same input on the same frame; they differ in what the world lets that input do.

Every other system depends on this one: the verb layer reads it, the HUD shows its prompts, the menus are navigated with it, and accessibility (#37) is largely a question of what it permits. Because it sits at the bottom of the dependency graph and is read by four systems with no GDD yet, the interface defined here is **provisional** until #3, #33, #35 and #37 are designed, and this document records that.

Scope boundaries, to keep the system from absorbing neighbours:
- **Owned here:** the intent vocabulary, default bindings per device, the rebinding contract, input contexts and their routing, device-type reporting, and the input-side accessibility requirements written for MVP (remapping, alternative to hold, and so on, see Open Questions for the pending accessibility-requirements document).
- **Not owned here:** aim sway and the weight floor (#3), brake and turn capability (#11), camera behavior (#2), on-screen prompt art and focus visuals (#33, #35), and saving bindings to disk (#6 owns persistence; this system hands over its bindings under the registration contract).

→ *Becomes an ADR (not decided here):* whether the input service is exposed to other systems as a thin autoload over an injectable object, per the technical director's boundary rule for Godot 4.7. Recorded in the systems index Review Notes.

## Player Fantasy

*Framing: indirect. The player never feels this system. They feel what it refuses to do.*

> The first time you lean a half-grown foal into a turn, it answers the instant you ask, even though it can't yet turn as tightly as you'd like. You always know where your will ends and the animal's body begins. When an arrow misses the wolf's eye, it was your timing, never the controls. Raising Kerqula means watching that limit move outward, never fighting your own hands.

**What this serves.** Ownership. When something goes well, the player did it. When something goes wrong, the cause was the horse's body, the world, or their own judgment, and never the controls. This is the player-facing side of the one rule this system owns: input is never delayed, filtered, damped or reshaped by Bond, growth stage or mass (Pillar 1, via Core Mechanics #2's rule that Bond gates capability, never responsiveness). It also protects Pillar 3, because the weight the game promises must live in the horse and the world, not in input lag. If the player feels weight as lag, both pillars fail at once.

**The player moments it anchors to.** Steering a heavy foal that answers exactly as asked but cannot yet do what was hoped (mounted, Pillars 1 and 3); an eye-shot miss that was unmistakably the player's own timing (on foot and aiming, Pillar 3's on-foot floor); and, later, the first full gallop after growth, which should read as the horse finally catching up to what the player always meant (carried to the companion-growth GDD, #18, where it belongs).

**Alternatives considered** (creative-director, 2026-12-16):
- *"No one to blame but the hand"* alone: strongest on competence, but combat-centric and punitive in tone, which this game's warmth does not want. One line of it is kept.
- *"The same hands, foal to tulpar"* alone: truest to the Core Fantasy ("earning a legend from its most ordinary beginning"), but its payoff comes late and gives no early anchor. Its idea survives as the closing clause above and belongs in #18.

**Tone and terminology constraints for later sections.**
- Use "answers", "asks", "your hands". Avoid "precise", "snappy", "slick", which promise the frictionless feel the Visual Identity Anchor rejects.
- "Weight" in this document means Pillar 3's physical mass. It never refers to hand-made texture, which is "Weight of Hand" (the visual rule). The fantasy text avoids the word entirely.

**Requirement carried into Game Feel and Acceptance Criteria.** For this fantasy to hold, the body must visibly acknowledge an input on the frame it arrives (a head turn, the rider's lean, the string starting to draw), even when mass then takes time to follow through. Without that cue, players read heavy momentum as input lag and the fantasy fails even if the code is correct. Recorded as an acceptance criterion: every intent produces visible acknowledgement within one frame. The visual itself is owned by #9 and #11.

## Detailed Design

### Core Rules

**Decisions recorded (2026-12-16, user):**
- **D1 — Device scope at MVP: keyboard and mouse only.** Gamepad is deferred to Vertical Slice, not cut. The architecture is device-agnostic from day one (R2), so adding the gamepad later is data and UX work, not a rewrite. This overrides the "Gamepad Support: Partial" line in `.claude/docs/technical-preferences.md`; the reconciliation is an Open Question.
- **D2 — Hold/toggle:** every hold-type intent has a player-selectable toggle mode. **Default is hold.**
- **D3 — Brake:** brake is **derived** by #11 from the opposed-input rule (the prototype-validated behavior) **and** the player may enable an optional `brake_hold` intent. It ships **disabled by default**.

**R1 — Intents are the only interface.** Every player action is a named intent. No gameplay code reads a raw key, mouse button or axis. (Accessibility requirement A1; HIGH retrofit cost, so it holds from the first line of code.)

**R2 — Bindings are stored per device family.** Two families exist in the data model, `kbm` and `gamepad`. An intent may have up to 2 bindings per family. At MVP only `kbm` has shipped defaults; `gamepad` is reserved and empty. A binding records a device **family** and event type, **never a device ID** (4.7 changed device IDs).

**R3 — Bond invariance (Pillar 1, via Core Mechanics #2's rule; the one rule this system owns).** An intent's timing, magnitude and delivery are identical at every Bond level, growth stage and mass. No deadzone, buffer window, hold threshold or smoothing may depend on any game state. Input is also **not pre-smoothed**: smoothing would either hide mass or fake it, and mass belongs to #10 and #11. Capability limits (turn radius, brake authority, gaits) live in the resolvers.

**R4 — Intent vocabulary (MVP, keyboard and mouse defaults).**

| Context | Intent | Kind | Default binding | Notes |
|---|---|---|---|---|
| On foot / mounted | `move_up` `move_down` `move_left` `move_right` | Axis (direct-direction) | W A S D, arrows secondary | Absolute, screen-space direction; no brake logic here |
| On foot / mounted | `sprint` | Hold (toggle-capable) | Left Shift | |
| On foot / mounted | `mount_toggle` | Tap (buffered) | F | Mount or dismount; whether it is allowed is #10/#11's call |
| On foot / mounted | `call_mount` | Tap (buffered) | Q | Call Kerqula |
| Mounted | `brake_hold` | Hold (toggle-capable) | Left Ctrl | **Disabled by default** (D3). Brake is otherwise derived by #11 |
| Aiming | `aim_point` | Pointer | Mouse cursor | Raw. No smoothing, no sway (sway is #3's) |
| Aiming | `draw` | Hold (toggle-capable) | Left mouse button | Emits press, held duration, and a **released** edge (the "loose"). In toggle mode the second press is the released edge |
| Aiming | `draw_cancel` | Tap | Right mouse button | Aborts a draw with no shot. **Required whenever draw toggle is on** |
| Interaction | `interact` | Tap, hold-capable (buffered) | E | Tap/hold threshold: Tuning Knobs |
| Dialogue | `dialogue_advance` | Tap | Space, left click | |
| Dialogue | `dialogue_choice_1` … `dialogue_choice_4` | Tap | 1 2 3 4 | |
| Dialogue | `dialogue_skip` | Tap | Left Ctrl (provisional, #22) | |
| Menus / codex | `open_codex` | Tap | Tab | |
| Menus / codex | `pause` | Tap | Esc | **Reserved**, not rebindable |
| Menus / codex | `ui_up` `ui_down` `ui_left` `ui_right` | Tap, auto-repeat | Arrows, W A S D | Repeat rate adjustable (A10) |
| Menus / codex | `ui_accept` `ui_back` | Tap | Enter, Space / Esc, Backspace | Enter and Esc fallbacks **reserved** |
| Menus / codex | `ui_tab_prev` `ui_tab_next` | Tap | Q / E | |
| Mini-game | `minigame_primary` `minigame_secondary` `minigame_pointer` | Generic | Provisional | Defined by #24 and each mini-game GDD |

- **No mash intent exists.** The kokpar prototype used mashed keys; that is rejected (Pillar 1, via Core Mechanics #2: magnitude comes from bond and growth, never from input rate). Anything repeatable is also available as a hold (A4).
- **`loose` is not a separate intent.** It is the released edge of `draw`.
- **The MVP list is complete for this GDD, but not closed against #3.** Core Mechanics #3 requires a Bond-gated **steadying axis** for aim. If #3 makes steadiness player-activated (a breath-hold, for example), #3 **may add aim intents** to this vocabulary, as an additive extension recorded here and in L04. Steadiness is a *capability* decided in #3 (how steady the aim can be, gated by Bond), not an input shaping, so adding the intent does not breach R3. When it is added, re-check A6's limit of two simultaneous inputs (besides movement) against draw + steady + move.

**R5 — Hold and toggle (D2).** Each hold-type intent (`sprint`, `brake_hold`, `draw`) has a per-intent mode, **hold** by default. The input layer owns the toggle state, so consumers only ever see "active" and behave identically in either mode. Toggled `draw` means press to start, press again to loose, and the existing draw cost (the 0–1.2 s cap, sway growth, the wary-target flee timer) still applies because it is owned by #3 and #12. `draw_cancel` must remain bound, or toggling would trap the player in a draw.

**R6 — Brake (D3).** `brake_hold` is a plain hold intent. When enabled and active, it asks #11 to brake; #11 defines how this combines with the derived opposed-input brake and applies the same Bond-gated brake authority to both, so `brake_hold` is never a way around capability. This system carries no facing, speed or angle: the 100° rule and speed gate belong to #11 (a duplicate here would leak facing and capability into input).

**R7 — Movement output.** This system emits a unit-clamped `move_vector` in **screen-intent space**. Converting it to a world direction uses the fixed camera's basis, which #2 provides to #10 and #11. This keeps #1 free of any upstream dependency, as the systems index records it.

**R8 — Timing.** Edges are captured as they occur and latched, then delivered once per physics tick, so there is exactly one defined "pressed this tick" for every system, with no missed or doubled edges. The latency budget is **at most one physics tick (16.7 ms at 60 Hz) from the operating-system event to the intent being readable**, and any added smoothing, queueing or signal chain that adds a frame is a defect. Where a tick boundary can drop a press is **NOT SOURCEABLE** from `docs/engine-reference/godot/modules/input.md` (see Open Questions).

**R9 — Buffering.** Only **tap-type** intents are buffered (`mount_toggle`, `interact`, `call_mount`). The window is a fixed constant (default 0.10 s), identical at every Bond level. A buffer stores the player's request; it never delays an input that arrives when the verb is available. Continuous intents (`move_*`, `sprint`, `brake_hold`, `draw`) are **never** buffered, because a stale brake would fire later when speed rises. A buffered intent older than the window, or whose context no longer accepts it, is discarded.

**R10 — Rebinding contract (written at MVP, implemented at Vertical Slice).**
- A binding that is already used inside the same **context group** (open world including mounted, menu/UI, dialogue, mini-game) is reported as "conflicts with X", with swap, replace (leaves X unbound) or cancel. The default is cancel. Cross-group duplicates are allowed (Space may mean advance in dialogue and something else in play).
- A rebind that would leave a mandatory intent with no binding in a family is rejected. "Reset to default" always works, per intent, per family, and for all, each with confirmation.
- **Not rebindable:** `pause` (Esc), the Enter/Esc UI fallbacks, and debug keys.
- Capture happens in a **listening** state; Esc or a timeout cancels it.
- Only **overrides** are persisted (so later default changes reach players who never touched a binding), as plain data (an intent id mapped to a list of family, event type and code), validated against a whitelist of known intents and event types on load. Unknown or corrupt entries fall back to the default for that intent, with a one-time notice. Persistence goes through #6's registration contract; whether bindings belong in a save slot or a per-install settings file is #6's question.

**R11 — Device tracking.** The active device family is the last one to produce non-noise input; thresholds are Tuning Knobs. It is exposed as a queryable value plus a change notification, so prompts and focus follow it. Mouse/touch focus and keyboard/gamepad focus are separate in 4.6, so prompts follow the **last-used device**, not the focus owner. At MVP only `kbm` has bindings, so a gamepad plugged in mid-play does nothing and raises no prompt.

**R12 — Ownership boundary (summary).** Owned here: intent vocabulary, defaults, rebinding contract, contexts and routing, device tracking, toggle state, buffering. **Not** owned here: the draw clock, sway, weight floor and hit lock (#3, #12), brake threshold, speed gate and decel (#11), turn radius (#11), camera relativity (#2), prompt art and focus visuals (#33, #35), and persistence mechanics (#6).

### States and Transitions

**Contexts** (what receives input right now):

| Context | Kind | Notes |
|---|---|---|
| `OnFoot` | Base | Default gameplay context |
| `Mounted` | Base | Peer of `OnFoot` |
| `Drawing` | Sub-state of `OnFoot` or `Mounted` | Not a peer: aiming overlays either locomotion mode (confirmed by the commitment-cost prototype), so movement stays live while drawing |
| `Dialogue` | Modal | Requested by #22 / #39 |
| `MiniGame` | Modal | Requested by #24 / #39 |
| `Menu` | Modal | Pause menu, codex, settings. Includes the `RebindingCapture` listening sub-state, which consumes all input except cancel |
| `Paused` | Modal | Highest priority |

**Priority (highest wins):** `Paused` > `Menu` > `Dialogue` > `MiniGame` > `Drawing` > `Mounted` / `OnFoot`. The top context consumes; those below receive nothing.

**Valid transitions:**

| From | To | Trigger | Requested by |
|---|---|---|---|
| `OnFoot` | `Mounted` and back | `mount_toggle` accepted | #10 / #11 (verb layer decides), applied here |
| `OnFoot` / `Mounted` | `Drawing` | `draw` pressed | player intent, applied here |
| `Drawing` | origin | Released edge (loose), `draw_cancel`, or forced cancel | player / forced |
| any gameplay | `Dialogue` / `MiniGame` | Orchestrator request | #39 (on request from #22 / #24) |
| any gameplay | `Menu` | `open_codex` or `pause` | player |
| any | `Paused` | `pause`, or focus loss | player / forced |
| `Dialogue` / `MiniGame` / `Menu` | previous | Closed | requester / player |

`Menu` → `Paused` is not allowed: pause opens only the pause menu. Settings are reached from it.

**Collision rules (one frame):**
- Two requests collide: the higher priority wins and the loser is **dropped, not queued**. The one exception is pause, which is always honored.
- Two requests of equal priority: one from #39 beats a player intent.
- `draw` and `mount_toggle` on the same frame: **draw wins**, mount is dropped.

**Context change rule.** It applies to **entering or leaving a modal context** (`Dialogue`, `MiniGame`, `Menu`, `Paused`) and to a forced focus loss. It does **not** apply to `OnFoot` ↔ `Mounted` or to entering or leaving the `Drawing` sub-state: mounting, dismounting and drawing never interrupt a held movement key (aiming overlays movement). On a modal entry:
- every held intent receives a **cancelled** edge (not a released edge), toggle states reset to inactive, and the buffer is cleared;
- **action and draw intents** (`draw`, `interact`, `mount_toggle`, and the like) held across the change are ignored until released and pressed again, so nothing "sticks" or fires on return;
- **continuous intents** (`move_*`, `sprint`) **resume from the physical key state** when the modal closes, with no re-press needed. This is a default chosen to avoid the feel of input lag after a dialogue; it is an Open Question to confirm in playtest.

The distinction between cancelled and released matters: a draw interrupted by a pause or an alt-tab is **cancelled, never loosed**, so no hit is resolved.

### Interactions with Other Systems

All interfaces below are **provisional**: #3, #33, #35 and #37 have no GDD yet, and this document defines the contract they will be written against. Each consumer reads an immutable **per-tick intent snapshot** (pressed, just-pressed, just-released, just-cancelled, axis value, held duration, pointer position, active device family, active context), which is also what makes replay testing possible without a singleton.

| System | Direction | Data | Owner of the interface |
|---|---|---|---|
| **#3 Verb layer** | #1 → #3 | `draw` edges and held duration, `aim_point`, `move_vector`, `sprint`; **#3 owns the draw clock** | #1 defines the snapshot; #3 defines meaning |
| **#10 / #11** | #1 → them | `move_vector`, `sprint`, `brake_hold`, `mount_toggle`, `call_mount`; **#11 derives brake from facing**, #1 never sees facing | #1 / #10 / #11 |
| **#12 Hunting** | via #3 | `draw` released edge resolves the hit | #3 / #12 |
| **#33 HUD** | #1 → #33 | Active device family and a binding label per intent, so prompts follow the last-used device | #1 supplies, #33 renders (never color-only, room for kk/ru/en expansion) |
| **#35 Menus** | #1 ↔ #35 | `ui_*` intents; **#35 must set focus explicitly on open** (separate mouse and keyboard focus in 4.6); #35 hosts the rebinding screen | #35 |
| **#37 Accessibility** | #37 ← #1 | The requirements below, consumed by id | #1 until #37 is authored |
| **#39 Flow** | #39 → #1 | Requests to push or pop `Dialogue`, `MiniGame` and `Menu` contexts | #39 requests, #1 applies |
| **#6 Save/load** | #1 → #6 | Binding overrides and the hold/toggle and `brake_hold` settings, as a versioned settings blob | #6 |
| **#2 Camera** | none | #1 emits screen-intent space; #2's basis is applied by #10 / #11 | — |
| **#4 Bond** | **none, by rule** | No interface exists, and none may be added (R3) | — |
| **#22 Dialogue**, **#24 Mini-game interface** | #1 → them | `dialogue_*` and `minigame_*` intents | #22 / #24 |

### Accessibility Requirements (MVP)

*Written here at MVP, with stable ids, so #37 consumes them by id. They migrate to `design/accessibility-requirements.md` when #37 is authored; a stub is deliberately not created now, because the gate checks look for that exact path. "Retrofit" is the cost of changing it late.*

| Id | Requirement | Level | Retrofit | Status at MVP |
|---|---|---|---|---|
| A1 | Every intent is a named action; no gameplay code reads raw input | MUST | HIGH | Applies from day one |
| A2 | Every gameplay and menu intent is rebindable on keyboard and mouse (gamepad when it ships) | MUST | HIGH | Architecture only; UI at Vertical Slice |
| A3 | Hold-type intents have a hold/toggle setting; the input layer owns toggle state | MUST | HIGH | Applies (D2) |
| A4 | No intent requires rapid repeated presses; anything repeatable is also a hold | MUST | MEDIUM | Applies |
| A5 | No input-only action needs a timing window under about 500 ms; windows are tuning knobs. (Resolver skill timing in #10–#14 is separate) | SHOULD | MEDIUM | Applies |
| A6 | The default scheme needs at most 2 simultaneous inputs besides movement; aim, draw and loose works with one hand plus the mouse | MUST | HIGH | Applies |
| A7 | Every gameplay action can be bound to one half of the keyboard plus the mouse (checked by a bindability audit, not a mode) | SHOULD | MEDIUM | Audit at Vertical Slice |
| A8 | Separate settings for stick deadzone and curve, and mouse sensitivity | MUST | LOW | Reserved; no stick at MVP |
| A9a | Menus and dialogue are fully operable from the keyboard alone, with a visible focus | MUST | MEDIUM | Applies |
| A9b | Menus and dialogue are fully operable from the gamepad alone | MUST | MEDIUM | **Deferred to Vertical Slice with D1** |
| A10 | Holding a key never triggers repeated actions, except menu auto-repeat, whose rate is adjustable | SHOULD | LOW | Applies |
| A11 | Prompts are never color-only, are rendered from a binding label, and tolerate text expansion (kk/ru/en) | MUST | MEDIUM | Applies (#33 renders) |
| A12 | The same intent gives the same result on the same frame at every Bond stage (R3) | MUST | HIGH | Applies |

**Exception list** (decisions, not gaps): the entire gamepad family is deferred to Vertical Slice (D1). **No aim assist at MVP, and a standing constraint beyond it:** assist is a gameplay-meaning decision that belongs to #3, not to input, but it is **bound by the eye-shot rule (charge buys consequence, never accuracy or forgiveness)**. Any assist, including the pressure that stick aim will create when gamepad ships at Vertical Slice, may never buy accuracy or forgiveness. It is not an open design question.

## Formulas

All time math is in physics ticks (one tick is 1/60 s), so results do not depend on frame rate. **No formula in this system takes a Bond, growth-stage or mass input (R3).** Each worked example below can be re-run with different Bond values and gives the same output; that is the testable form of A12.

The **move_vector** formula is defined as:

`x = move_right - move_left ; y = move_down - move_up ; v = (x, y) ; move_vector = v if |v| <= 1 else v / |v|`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| move_up / move_down / move_left / move_right | bool (0/1) | {0, 1} | calculated | Latched held state of each directional intent this tick |
| x, y | int | -1 to 1 | calculated | Axis sums; opposed keys cancel to 0 |
| move_vector | Vector2 | length 0 to 1 | calculated | Screen-intent space (R7); y is positive downward |

**Output Range:** length 0 to 1, never above 1. (0, 0) with no keys or fully opposed keys; length 1 for any single key; each axis 0.7071 on a diagonal. This is the only clamp, and no smoothing is applied.
**Example:** D+S held gives v = (1, 1), |v| = 1.414, so move_vector = (0.707, 0.707). A+D+W gives x = 0, y = -1, so (0, -1). **Bond check:** the same keys at Bond 0.1 and Bond 0.9 give (0.707, 0.707) both times, because Bond is not a variable.

The **hold_classification** formula is defined as:

`hold_ticks = ceil(hold_threshold_s * physics_hz) ; age = tick_now - tick_press ; class = HOLD once age >= hold_ticks, TAP if released with age < hold_ticks`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| hold_threshold_s | float | 0.10 to 0.40, default 0.20 | data file | Tap vs. hold boundary; used by `interact` |
| physics_hz | int | 60 | constant | Project physics rate |
| age | int (ticks) | 0 and up | calculated | Ticks since the press edge |

**Output Range:** TAP or HOLD; hold_ticks is 6 to 24 (default 12). HOLD fires while the key is still down, without waiting for release.
**Example:** at 0.20 s, hold_ticks = 12. A release at age 11 (0.183 s) is a TAP; age 12 (0.200 s) is a HOLD.

The **buffer_validity** formula is defined as:

`buffer_ticks = round(buffer_s * physics_hz) ; valid = (tick_now - tick_press <= buffer_ticks) AND (context_now == context_at_press) AND NOT consumed`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| buffer_s | float | 0 to 0.20, default 0.10 | data file | Tap-intent buffer window; 0 disables buffering |
| context_at_press | enum | the contexts in States and Transitions | calculated | Context when the press was stored |

**Output Range:** bool. buffer_ticks is 0 to 12 (default 6). Applies to `mount_toggle`, `interact` and `call_mount` only (R9).
**Example:** a press at tick 100 whose verb becomes available at tick 105 has age 5, so it is valid and fires. At tick 107 it has age 7 and is discarded. An input arriving while the verb is available fires at age 0, with no delay.

The **toggle_state** formula is defined as:

`active' = raw_down if mode == HOLD ; active' = (active XOR press_edge) AND NOT cancel if mode == TOGGLE`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| mode | enum | HOLD, TOGGLE | data file | Per-intent setting (D2); default HOLD |
| raw_down | bool | 0/1 | calculated | Physical state |
| press_edge | bool | 0/1 | calculated | Latched press this tick |
| cancel | bool | 0/1 | calculated | `draw_cancel`, a modal context entry, or focus loss |

| Mode | Event | `active`, before to after | Edge emitted |
|------|-------|---------------------------|--------------|
| HOLD | press / release | 0 to 1 / 1 to 0 | just-pressed / just-released |
| TOGGLE | press | 0 to 1 | just-pressed |
| TOGGLE | press | 1 to 0 | just-released (the loose) |
| TOGGLE | physical release | unchanged | none |
| either | cancel | 1 to 0 | just-cancelled |

**Output Range:** bool; consumers see only `active`.
**Example:** toggled `draw` pressed at tick 10 gives active = 1. A second press at tick 40 emits the loose with a held duration of 30 ticks.

The **latency_budget** formula is defined as:

`latency_ticks = ceil((t_readable - t_os_event) * physics_hz) ; defect if latency_ticks > 1`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| t_os_event, t_readable | float (s) | 0 and up | calculated | OS event time, and the time the intent first appears in a snapshot |
| budget_ms | float | 16.67 | constant | 1000 / 60 (R8). Not a tuning knob |

**Output Range:** 0 or 1 tick passes; anything else is a defect. A latched edge arrives at the next tick boundary, so the worst case is 16.67 ms.
**Example:** an event 3 ms into a tick is readable 13.7 ms later (1 tick) and passes. A snapshot delayed to the second tick after the event (about 20 ms) fails.

The **stick_response** formula is defined as (**RESERVED for Vertical Slice**, D1):

`m = |s| ; r = clamp((m - dz_in) / (dz_out - dz_in), 0, 1) ; stick_out = (s / m) * r ^ curve_exp  (0 if m <= dz_in)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| dz_in | float | 0.05 to 0.30, default 0.15 | data file | Inner deadzone |
| dz_out | float | 0.90 to 1.00, default 0.97 | data file | Magnitude at which output saturates |
| curve_exp | float | 1.0 to 2.0, default 1.0 | data file | 1.0 is linear |

**Output Range:** length 0 to 1. The knob ranges guarantee dz_out - dz_in is at least 0.60, so there is no division by zero.
**Example:** s = (0.6, 0) with defaults gives r = 0.45 / 0.82 = 0.549. With exponent 1.0 the output is (0.549, 0); with 1.5 it is (0.407, 0).

The **device_switch_filter** formula is defined as (the gamepad branch is **RESERVED**; its three knobs are **PROPOSED, not yet approved**):

`switch_to(F) = (F != active_family) AND qualifies(event) AND (t_now - t_last_switch >= dwell_s)` where `qualifies = a key or button press, OR stick |s| >= dz_in + hyst, OR accumulated mouse movement >= mouse_px`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| hyst | float | 0.02 to 0.15, default 0.05 | data file | Stick noise margin (proposed) |
| mouse_px | int | 2 to 16, default 6 | data file | Mouse jitter filter (proposed) |
| dwell_s | float | 0 to 0.5, default 0.25 | data file | Anti-flap hold-off (proposed) |

**Output Range:** bool. At MVP, `gamepad` events never qualify (D1), so only the `kbm` branch is live.
**Example:** stick drift at 0.18 is below 0.15 + 0.05 = 0.20, so no switch; a stick at 0.25 qualifies.

## Edge Cases

- **If opposed keys are held (A+D)**: x = 0 and move_vector is (0, 0). Last-pressed-wins is not used, because it would feel like steering lag and hide intent. The snapshot still exposes the raw axis states, so #11 can read them (Open Question 1).
- **If window focus is lost during a draw**: `Paused` is entered, `draw` gets a **cancelled** edge, and no loose is emitted. After refocus the still-held button is ignored until it is released and pressed again.
- **If the mouse leaves the window while drawing**: the draw persists, and releasing outside the window still emits the loose. If that release is never delivered, focus loss cancels the draw (Open Question 2).
- **If a rebind targets a reserved key (Esc, an Enter fallback, a debug key)**: it is rejected with a notice and the old binding is kept.
- **If two intents share a key in the same context group**: a conflict prompt offers swap, replace or cancel, and the default is cancel. **In different groups** (Space for advance and another action; Left Ctrl for `dialogue_skip` and `brake_hold`) the duplicate is allowed.
- **If a movement or sprint key is held across a modal context entry and exit**: movement resumes from the physical key state with no re-press (Section C's context-change rule). **If an action or draw key is held across it**: it is ignored until released and pressed again.
- **If the player mounts, dismounts or starts a draw while holding a movement key**: the key stays live; none of these is a modal context.
- **If a buffered intent is stale (age beyond buffer_ticks) or the context changed**: it is silently discarded, with no verb call and no error feedback.
- **If `draw` and `mount_toggle` arrive on the same frame**: draw wins and mount is dropped, not queued.
- **If `draw_cancel` and `draw` arrive in the same tick**: cancel wins.
- **If toggled `draw` is active and `draw_cancel` is pressed**: active becomes 0, a cancelled edge is emitted, there is no loose, and the next `draw` press starts a fresh draw.
- **If `pause` is pressed during a draw**: `Paused` is entered and the draw is **cancelled, never loosed**. `pause` is honored even when another request collides in the same frame.
- **If #39 requests `Dialogue` or `MiniGame` while the rebinding screen is open**: `Menu` outranks both, so the request is **rejected, not queued**, the capture state is untouched, and the refusal is reported to #39, which owns any retry.
- **If a rebind or unbind would leave a mandatory intent with no binding in a family**: the whole operation is rejected, including a "replace" that unbinds the other intent.
- **If saved bindings are corrupt**: each bad intent falls back to its default with a one-time notice; unknown intents and event types are ignored. An unparseable blob or an unknown version resets all bindings to defaults. Nothing crashes.
- **If mouse and keyboard both send input**: the mouse produces no `move_vector` at MVP (no click-to-move). It only drives `aim_point`, so the two never conflict.
- **If two movement keys form a diagonal**: the vector is normalized, so a diagonal is no faster than a straight line (0.707 per axis).
- **If a tap is shorter than one physics tick**: press and release are latched, and one snapshot carries both just-pressed and just-released with held duration 0, classified TAP. Nothing is lost.
- **If a gamepad, or a second one, is plugged in at MVP**: it is ignored. No state change, no device switch and no prompt (R11).
- **If `brake_hold` is enabled and the derived brake also fires**: #1 emits `brake_hold` unmodified and never merges it. The combination is #11's call (Open Question 4).
- **If a resolver refuses an input because of Bond (turn too tight, gait locked)**: the snapshot still carries the full input value. #1 exposes no Bond field and imports nothing from #4; a static check should assert that.

## Dependencies

**Upstream (this system depends on):** none. This is a Foundation system and, by design, imports nothing. In particular it has **no dependency on #2** (it emits screen-intent space, R7) and **none on #4 Bond** (R3 forbids one).

**One soft upstream the index does not list.** Persisting rebinds and the hold/toggle and `brake_hold` settings goes through **#6 Save/load's registration contract** (R10). It is **soft** and Vertical Slice only: at MVP there is no rebinding UI, so nothing needs saving. The systems index currently shows #1 with no dependencies; the index row should gain a soft edge #1 → #6 when it is next updated.

**Downstream (these depend on this system):**

| System | Hard / soft | Nature of the dependency |
|---|---|---|
| #3 Shared verb layer | Hard | Reads `draw`, `aim_point`, `move_vector`, `sprint` from the per-tick snapshot |
| #10 On-foot movement, #11 Mounted travel | Hard | Read `move_vector`, `sprint`, `brake_hold`, `mount_toggle`, `call_mount`; #11 also reads raw opposed-axis states (Open Question 1) |
| #12 Hunting-marksmanship | Hard (via #3) | Resolves the hit on the `draw` released edge |
| #22 Dialogue & storyteller, #24 Mini-game interface | Hard | Read `dialogue_*` and `minigame_*` intents |
| #33 HUD | Hard | Reads the active device family and a binding label per intent |
| #35 Menus/settings | Hard | Reads `ui_*` intents; hosts the rebinding screen; must set focus explicitly on open |
| #37 Accessibility | Soft | Consumes requirements A1–A12 by id; migrates them to `design/accessibility-requirements.md` |
| #39 Scene/flow | Control | Requests context pushes and pops; #1 applies them and reports refusals |

**Bidirectional consistency to enforce** (none of these GDDs exists yet, so each author must record the edge): #3, #10, #11, #22, #24, #33, #35, #37 and #39 must each list #1 as an upstream dependency; #6 must list #1 as a registrant of a settings blob; #39 must record that a refused context request is reported back to it.

**Provisional assumptions** (made because the dependents are undesigned): the shape of the per-tick intent snapshot, the exact set of mini-game intents, and the `dialogue_skip` binding are all provisional until #3, #24 and #22 are written. Each is flagged in Open Questions.

## Tuning Knobs

Every value below is data-driven (an external settings resource, never hardcoded), per the coding standard, and **none may ever depend on Bond, growth stage, mass or any other game state (R3)**. "Player-facing" means the player can change it in settings; "designer" means it is a project-level default only.

| Knob | Type | Safe range | Default | Who changes it | What it affects, and the extremes |
|---|---|---|---|---|---|
| `hold_threshold_s` | float (s) | 0.10 to 0.40 | 0.20 | Designer | Tap-vs-hold boundary for `interact`. Too low: taps read as holds. Too high: holds feel sluggish. Feeds `hold_classification` |
| `buffer_s` | float (s) | 0 to 0.20 | 0.10 | Designer | Tap-intent buffer window. 0 disables buffering. Too high: stale actions fire late. Feeds `buffer_validity` |
| `mode` per hold intent (`sprint`, `brake_hold`, `draw`) | enum | HOLD / TOGGLE | HOLD | Player | How a hold-type intent is read (D2). Toggled `draw` requires `draw_cancel` to stay bound |
| `brake_hold_enabled` | bool | on / off | **off** | Player | Whether the optional `brake_hold` intent is live (D3). Off by default |
| Binding overrides | data | per intent, up to 2 per family | shipped defaults | Player | Rebinding (R10); implementation at Vertical Slice |
| Menu auto-repeat rate and delay | float | provisional | provisional | Player | `ui_*` repeat (A10); the values belong to #35 |
| `dz_in`, `dz_out`, `curve_exp` | float | 0.05–0.30 / 0.90–1.00 / 1.0–2.0 | 0.15 / 0.97 / 1.0 | Player | **Reserved for Vertical Slice** (D1). Feed `stick_response`; low `dz_in` lets drift move the horse, high loses fine steering |
| `hyst`, `mouse_px`, `dwell_s` | float / int / float | 0.02–0.15 / 2–16 / 0–0.5 | 0.05 / 6 / 0.25 | Designer | **Proposed, not yet approved.** Device-switch noise filter; low values make the active device flap |

**Not knobs, on purpose:** the physics rate (60 Hz) and the latency budget (one tick) are constants. Mouse sensitivity is not a knob at MVP: aiming is by absolute cursor position, so sensitivity applies only to a relative-mouse or gamepad aim that does not exist yet (Open Question 8).

**Interactions between knobs:** `buffer_s` and `hold_threshold_s` are independent, but setting `buffer_s` above `hold_threshold_s` would let a buffered tap outlive the point at which the same press would have been classified a hold; keep `buffer_s` below `hold_threshold_s`. `dz_out - dz_in` must stay at least 0.60 (the safe ranges already guarantee it).

**Cross-references (not duplicated here):** the draw time cap of 1.2 s, aim sway, the weight floor and hit lock belong to #3 and #12; the brake angle (100°), speed gate and brake deceleration belong to #11. They are tuning knobs of those systems, and changing them is never an input-layer change.

## Visual/Audio Requirements

This system has no art or sound of its own; it creates two requirements on others.
- **Visible acknowledgement within one frame (Player Fantasy).** On the frame an intent becomes readable, the body must show the player's ask: a head turn, the rider's lean, or the bowstring starting to draw, even when mass then takes time to follow through. Owned by #9 (animation) and #11; the observable is defined there (acceptance criterion I1). Cues should read as hand-made and relational, not as UI flashes (Visual Identity Anchor).
- **Audio acknowledgement.** The MVP audio stub (#36, per the Creative Director Note) includes a draw creak and Kerqula's vocal reaction to being called; these are the audible half of "it answered the instant I asked" and must fire on the same tick as the intent, never gated by Bond.
- **Prompts** are covered under UI Requirements.

## Game Feel

*Feel is a design target here because input is the first thing the player touches. The controls add nothing; the body carries the weight.*

| Target | Value | Why |
|---|---|---|
| Input-to-readable latency | At most 1 physics tick (16.7 ms at 60 Hz), no added smoothing | Heaviness must never read as lag (Pillars 1 and 3) |
| Responsiveness across Bond and growth | Identical | The foal and the tulpar answer the same ask on the same frame (R3) |
| Directional input | Raw, direct-direction, no acceleration curve in the input layer | Mass belongs to #10 and #11, so smoothing here would hide it or fake it |
| Draw | Press-to-draw begins on the same tick; the loose is the released edge; cancelling never fires a shot | A miss must be unmistakably the player's own timing |
| Tap actions | A fixed 0.10 s buffer stores a request, identical at every Bond level; it never softens a consequence | Bond-blind by R3 (Pillar 1, via Core Mechanics #2); it removes dropped requests, not stakes |
| Language and tone | "Answers", "asks", "your hands"; avoid "snappy", "precise", "slick" | Matches the hand-made anchor |

Feel is verified by the manual playtests M3 and M4 and the one-frame acknowledgement check I1, not by automation (feel is explicitly not automated, per the testing standards).

## UI Requirements

This system supplies data to screens; it does not draw them. The requirements it places on #33 and #35:
- **#33 HUD:** show a prompt per intent from the binding label and the active device family, never color-only (A11), with room for kk/ru/en text expansion. **Bond must not be shown as a meter** (Creative Director Note); this system exposes no Bond value.
- **#35 Menus/settings:** fully operable from the keyboard alone with a visible focus (A9a); focus set explicitly on open (separate mouse and keyboard focus in 4.6); a controls screen listing every intent with its binding, per-intent hold/toggle, and the `brake_hold` enable switch; the rebinding screen at Vertical Slice (listening state, Esc or timeout cancels, conflict prompt with swap, replace or cancel, reset per intent, per family and all, each confirmed).
- **Mini-game screens** receive `minigame_*` intents only through #24.

> **📌 UX Flag: Input & control mapping.** This system has UI requirements. In Pre-Production, run `/ux-design` to create a UX spec for each screen or HUD element it contributes to (the controls screen, the rebinding screen, and the prompt display) **before** writing epics. Stories that reference UI should cite `design/ux/[screen].md`, not the GDD directly.

## Cross-References

This GDD references the following mechanics and values owned by other systems. **None of those GDDs exists yet**, so each reference is a *provisional* statement of what is expected of the owner.

| This document references | Owned by | Specific thing referenced | Nature |
|---|---|---|---|
| Brake derived from opposed input | #11 Mounted travel | Input more than 100° from facing while moving (speed above about 0.1) is a brake; facing and speed never enter #1 | Value / rule |
| Draw clock, cap and cost | #3 Verb layer, #12 | 0–1.2 s draw; sway growth; wary-target flee timer; hit classification locked at the released edge | Rule |
| Aim sway and the weight floor | #3 | World/angular sway, never screen-space; on-foot weight floor | Rule |
| Bond capability gating | #4 Bond | Bond gates turn radius, brake authority and gaits, never input responsiveness; #1 has no interface to Bond | Rule (prohibition) |
| Screen-to-world conversion | #2 Camera | Fixed-camera basis applied by #10 and #11 to the screen-intent `move_vector` | Interface |
| Binding persistence | #6 Save/load | Registration contract: versioned settings blob of overrides | Interface |
| Context requests | #39 Scene/flow | Pushes and pops of `Dialogue`, `MiniGame`, `Menu`; refusals reported back | Interface |
| Mini-game intents and result interface | #24 | `minigame_*` intents; no mash intent | Interface |
| Dialogue skip binding | #22 | `dialogue_skip` default is provisional | Value |
| Hold/toggle and the draw cost | #3 and #12 | Toggled draw must still cost elapsed time, not physical strain | Rule |

Source documents: `design/gdd/game-concept.md` (Pillars 1 and 3, Core Mechanics #2 and #3), `design/gdd/systems-index.md` (Review Notes and the Creative Director Note), `prototypes/mounted-movement-concept/REPORT.md`, `prototypes/eye-shot-aiming-concept/REPORT.md`, `prototypes/bow-weight-pass-concept/REPORT.md`, `prototypes/commitment-cost-concept/REPORT.md`, `.claude/docs/technical-preferences.md`, `docs/engine-reference/godot/modules/input.md`.

## Acceptance Criteria

*Drafted with `qa-lead` (2026-12-16). Test levels follow `.claude/docs/coding-standards.md` with `testing.strict` unset: **Logic and Integration are BLOCKING**; UI and Visual screenshots are BLOCKING at every `qa.level`; Config is ADVISORY. Logic tests live in `tests/unit/input/input_[feature]_test.gd` and use a scripted intent source that feeds timestamped events by tick, with no real device. Ticks are 1/60 s. Snapshot field names are provisional until #3 and #33 exist, so L03, L12 and E10 will need revision then.*

### H.1 Logic (automated, BLOCKING)

- **L01 (R1, A1):** **GIVEN** the gameplay code root, **WHEN** a static scan looks for raw device reads (`Input.is_key_pressed`, `InputEventKey`, `get_axis` and similar) outside the input layer, **THEN** there are 0 matches.
- **L02 (R2):** **GIVEN** the default binding data, **WHEN** it is loaded, **THEN** each intent has at most 2 bindings per family, no binding has a device-ID field, and the `gamepad` family is empty for every intent.
- **L03 (R3, A12 — Bond invariance):** **GIVEN** one scripted trace (move, sprint, draw, loose, tap), **WHEN** it is replayed with Bond 0.1 and Bond 0.9 (and two different stage and mass values) set in the surrounding context, **THEN** the per-tick snapshot sequences are identical, field for field. **Static:** no file in the input layer imports, preloads or names any #4 path or symbol, and the snapshot has no Bond field.
- **L04 (R4):** **GIVEN** the intent registry, **WHEN** it is enumerated, **THEN** it matches the R4 table **plus any aim intents #3 has added as a recorded extension**: `pause` is flagged reserved, `loose` and any mash intent do not exist, and `brake_hold` is disabled.
- **L05 (R5, D2):** **GIVEN** `sprint`, `brake_hold` and `draw`, **WHEN** the default mode is read, **THEN** each is HOLD. **WHEN** `draw` is set to TOGGLE while `draw_cancel` has no binding, **THEN** the change is rejected.
- **L06 (R6, D3):** **GIVEN** `brake_hold` is disabled (the default), **WHEN** Left Ctrl is held, **THEN** the snapshot carries no `brake_hold`. **GIVEN** it is enabled, **WHEN** Ctrl is held, **THEN** `brake_hold` is active and unmodified, and the snapshot never contains facing, speed or angle fields.
- **L07 (R7):** covered by F1 (the output is a unit-clamped screen-intent vector with no camera input).
- **L08 (R8, latch):** **GIVEN** a press at tick 10.3 and a release at tick 10.6 (both inside one tick), **WHEN** the snapshot for tick 11 is read, **THEN** it carries both just-pressed and just-released with held duration 0, classified TAP. A press mid-tick appears in exactly one snapshot, never zero and never two.
- **L09 (R9):** **GIVEN** `sprint`, `brake_hold`, `draw` or `move_*`, **WHEN** pressed while the verb is unavailable, **THEN** nothing is stored. **GIVEN** `mount_toggle`, `interact` or `call_mount`, **THEN** the press is buffered.
- **L10 (R10):** **GIVEN** a rebind of `pause`, an Enter or Esc fallback, or a debug key, **WHEN** it is attempted, **THEN** it is rejected and the old binding is kept. A same-group conflict defaults to cancel. A rebind or unbind that would leave a mandatory intent unbound is rejected whole. A corrupt blob falls back to defaults per intent, and an unknown version resets all, with no crash. *Deferred to Vertical Slice (contract only at MVP); the validator is pure data and testable once it exists.*
- **L11 (R11):** **GIVEN** the active family is `kbm`, **WHEN** a gamepad button or axis event is injected, **THEN** the family stays `kbm`, no change notification fires, and the snapshot is unchanged.
- **L12 (R12):** **GIVEN** the snapshot schema, **WHEN** it is inspected, **THEN** it has no draw clock, sway, weight, brake threshold, turn radius or camera field.

**Formula criteria**
- **F1 (move_vector):** D+S gives (0.707, 0.707); A+D+W gives (0, -1); A+D, or no keys, gives (0, 0); a single key gives length 1; the length is never above 1. Repeating D+S at Bond 0.1 and 0.9 gives identical output.
- **F2 (hold_classification):** **GIVEN** a 0.20 s threshold (hold_ticks = 12), **WHEN** a key is released at age 11, **THEN** it is a TAP; at age 12 it is a HOLD (and fires while still down). At 0.10 s hold_ticks is 6; at 0.40 s it is 24.
- **F3 (buffer_validity):** **GIVEN** a press at tick 100 whose verb opens at tick 105 (age 5), **THEN** it fires. At tick 107 (age 7) it is discarded. A press when the verb is available fires at age 0. With `buffer_s` = 0, buffering is off. A context change between press and use discards it.
- **F4 (toggle_state):** **GIVEN** toggled `draw` pressed at tick 10, **THEN** active = 1. **WHEN** pressed again at tick 40, **THEN** the loose is emitted with held duration 30. A physical release in TOGGLE emits no edge. A cancel emits just-cancelled and sets active = 0. In HOLD mode, press and release emit just-pressed and just-released.
- **F5 (latency_budget):** **GIVEN** an event 3 ms into a tick, **THEN** it is readable in the next snapshot (about 13.7 ms, 1 tick) and passes; readable only in the second tick (about 20 ms) fails. *Scoped to the scripted source's tick stamps only; see Flags.*
- **F6 (stick_response), deferred (D1):** s = (0.6, 0) with defaults gives (0.549, 0); with `curve_exp` 1.5 it gives (0.407, 0).
- **F7 (device_switch_filter):** at MVP, gamepad events never qualify. The stick examples are deferred because the knobs are unapproved.

**Edge-case criteria**
- **E01:** with A+D held, the snapshot still exposes both raw axis states while `move_vector` is (0, 0).
- **E02:** focus loss mid-draw enters `Paused`, gives `draw` a cancelled edge and no loose; after refocus the held button is ignored until released and pressed again.
- **E03:** `pause` during a draw cancels it, never looses it, and `pause` is honored when another request collides in the same frame.
- **E04:** `draw` and `mount_toggle` on the same frame: draw wins and mount is dropped, not queued.
- **E05:** `draw_cancel` and `draw` in the same tick: cancel wins.
- **E06:** toggled draw plus `draw_cancel`: active = 0, a cancelled edge is emitted, there is no loose, and the next press starts a fresh draw.
- **E07:** on modal entry, held intents get cancelled edges, toggles reset and the buffer clears; on exit a held `move_*` or `sprint` resumes with no re-press, and a held `draw` or `interact` is ignored until re-pressed.
- **E08:** mounting, dismounting or starting a draw while a movement key is held leaves `move_vector` unchanged across the transition.
- **E09:** #39 requests `Dialogue` while `Menu` (rebinding capture) is open: the request is rejected, the refusal is reported to #39, and the capture state is untouched.
- **E10:** a stub resolver refuses an action because of Bond: the snapshot still carries the full input value.
- **E11:** mouse and keyboard together: the mouse never produces `move_vector`.
- **E12 (Config, ADVISORY):** a configuration with `buffer_s` at or above `hold_threshold_s` is flagged by data validation.

**Accessibility (Logic).** A3 is covered by L05 and F4. A4: the registry has no mash or rate-count intent, and every repeatable intent also has a hold form. A10: a held key emits one just-pressed, and only `ui_*` auto-repeats, at an adjustable rate. A12 is covered by L03.

**Non-requirements.**
- **N1 (no gamepad at MVP):** shipped defaults contain 0 gamepad bindings, and injected pad events change nothing (L11).
- **N2 (no mash):** 20 alternating presses of `sprint` or `draw` produce no more magnitude than one hold.
- **N3 (no aim assist):** `aim_point` equals the injected pointer position exactly, even with a target placed within 1 px.

### H.2 Integration (BLOCKING: integration test or documented playtest)

- **I1 (one-frame acknowledgement; owned jointly with #9 and #11):** **GIVEN** a scripted input at tick N, **WHEN** rendered, **THEN** the rider, horse or bow shows a visible state change (head turn, lean, string start) on the first rendered frame after the intent is readable, at Bond 0.1 and 0.9. **Blocked:** "frame" is undefined (render frame or physics tick) and #9 and #11 have no cue to assert on (see Flags).
- **I2 (#39):** pushing and popping `Dialogue`, `MiniGame` and `Menu` follows the priority and transition tables, and a refusal is reported back.
- **I3 (#3 and #12):** a loose resolves exactly once, and a cancelled draw resolves no hit. Blocked until the #3 GDD exists.
- **I4 (#33 and #35):** the active family and the label per intent reach the HUD, and #35 sets focus explicitly on open.

### H.3 Manual / UI (BLOCKING: retained screenshots in `production/qa/evidence/`)

- **M1 (A9a):** every menu and dialogue screen is navigated with the keyboard alone, with a screenshot of visible focus on each.
- **M2 (A11):** prompts are not color-only, and they show the label at kk, ru and en text lengths, one screenshot each.
- **M3 (A6):** a playtest log confirms aim, draw and loose with one hand plus the mouse, and at most 2 simultaneous inputs besides movement.
- **M4:** a playtest of movement resuming after a dialogue (the Open Question 3 default).

### Flags: not independently testable

1. **Real OS-event-to-readable latency (R8, F5) is NOT SOURCEABLE.** Automation proves only the latch design against scripted tick stamps. Real-device latency needs manual measurement on the target machine (ADVISORY).
2. **Physics-tick edge dropping is NOT SOURCEABLE.** L08 verifies our latch, not Godot's behavior.
3. **Mouse release outside the window is NOT SOURCEABLE.** The fallback (focus loss cancels, E02) is testable; delivery of the release must be checked manually on each target operating system.
4. **I1 is blocked** until the owners of #9 and #11 define the observable (an animation-state flag) and what "frame" means.
5. **A5 ("about 500 ms")** is fuzzy and is a review-checklist item. **A7 and the A2 UI** are deferred to Vertical Slice. **A9b** is deferred (D1). **A6 "one hand"** is subjective and playtest-only.
6. **F7 and the `hyst`, `mouse_px`, `dwell_s` knobs** are unapproved, so those criteria are blocked.

## Open Questions

Owners and resolution points are tied to events (no sprint plan exists yet).

| # | Question | Owner | Resolve by |
|---|---|---|---|
| 1 | Does #11's derived brake need the **raw opposed-axis states**, or only `move_vector` plus facing? Recommendation: expose raw axes in the snapshot. | #11 designer | Before the #11 GDD is approved |
| 2 | Does Godot 4.7 deliver a mouse button release when the cursor is outside the window? **NOT SOURCEABLE** from `modules/input.md`. Fallback is already specified: focus loss cancels the draw. | technical-director, lead-programmer | Before implementation; check manually per target OS |
| 3 | Should held **movement and sprint keys resume** after a modal closes with no re-press? Default written: yes. Confirm in playtest M4. | game-designer | First playable MVP build |
| 4 | `brake_hold` and the derived brake: combine as **OR, not stacked**, with the same Bond-gated brake authority? An additive answer would let the player brake beyond what Bond allows. **Prerequisite for approving #11, expected answer: yes, OR.** | #11 designer | Before the #11 GDD is approved |
| 5 | Approve or change the proposed `hyst`, `mouse_px`, `dwell_s` device-switch values. | user, game-designer | Before gamepad ships (Vertical Slice) |
| 6 | **Reconcile D1 with `.claude/docs/technical-preferences.md`**, which says "Gamepad Support: Partial" and "UI must support both keyboard/mouse and gamepad navigation". D1 defers gamepad to Vertical Slice and A9b with it. Not edited here. | user | Before `/gate-check technical-setup` |
| 7 | Confirm Godot's behavior for `is_action_just_pressed` against the physics tick, the `InputMap` runtime-rebinding API surface, and the persistence format. All **NOT SOURCEABLE** from the engine reference; the design assumes the per-tick latch makes the first one moot. | technical-director | Before the input ADR |
| 8 | Aim is by absolute cursor position at MVP, so **mouse sensitivity does not apply**. Should a relative-mouse aim (or gamepad stick aim) exist later, and who owns its sensitivity? | game-designer, #3 designer | Before gamepad aim is considered |
| 9 | Are binding overrides stored **per save slot or per install**? Rebinds are per-install in practice. | #6 owner | Before the #6 GDD is approved |
| 10 | **ADR:** expose the input service as a thin autoload over an injectable object (technical-director's Godot 4.7 rule), plus an `IntentSource` seam for scripted replay. | technical-director | Before the first input story |
| 11 | Does a **toggled draw** still cost elapsed time (cap, sway growth, flee timer), never physical strain, and gain nothing from removing it? **Prerequisite for approving #3, expected answer: yes, the costs are identical.** | #3 and #12 designers | Before the #3 GDD is approved |
| 12 | Define the **observable and the frame** for one-frame acknowledgement (acceptance criterion I1). **A hard condition on the #9 and #11 GDDs, not an optional follow-up:** without it, heavy momentum reads as input lag and Pillars 1 and 3 fail together. | #9 and #11 designers | Before those GDDs are approved |
| 13 | `dialogue_skip` default binding and the `minigame_*` intent set are provisional. | #22 and #24 designers | Before those GDDs are approved |
| 14 | The systems index row for #1 lacks a **soft edge to #6** (binding persistence). | systems-designer (via `/map-systems`) | Next index update |
| 15 | **Pillar 4 watch item.** Intent display names that use cultural terms (Kerqula's name in `call_mount`, kokpar or asyk atu intents) must use the glossary forms with Kazakh as the source language, and the controls screen must remain a controls screen, never a tutorial for those terms. | #35 designer, localization-lead | Before the controls screen is specced |
| 16 | If #3 makes steadiness player-activated, which aim intent is added, and does A6's two-simultaneous-input limit still hold for draw + steady + move? | #3 designer | Before the #3 GDD is approved |

**Resolved during this design:** the Overview's mention of a "partial gamepad scheme" contradicted D1 and was corrected (2026-12-16).
