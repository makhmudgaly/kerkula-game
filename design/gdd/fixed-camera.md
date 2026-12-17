# Fixed Camera

> **Status**: In Design
> **Author**: user + agents
> **Last Updated**: 2026-12-16
> **Last Verified**: 2026-12-16
> **Implements Pillar**: Pillar 3 (weight delivers the spectacle); Pillar 1 (via Core Mechanics #2: framing keys off the growth stage, never Bond); Pillar 2 (a fixed, authored view places witnessed change where the player sees it); Visual Identity Anchor principles 3 (2.5D fixed camera), 4 (no synthetic or emissive effects) and 5 (readability by value and shape)
> **Creative Director Review (CD-GDD-ALIGN)**: REVISED 2026-12-16 (CONCERNS, none blocking; wording, K1 default and Open Question 2 guard applied)

## Summary

The fixed camera is the player's one view of the world: a fixed-angle, never-rotating 2.5D camera that follows the horse with a bounded, deliberate lag, keeps targets and text readable at distance, and never zooms, shakes or kicks to fake mass. It also owns the single screen-to-world basis that input, movement, aiming and sway all share. It exists so that the horse's weight and growth are judged from how the horse moves and how large it stands in an unchanging view, and so that a fixed angle keeps the project's costliest animation work forgiving at a distance.

> **Quick reference** — Layer: `Foundation` · Priority: `MVP` · Key deps: `None`

## Overview

The fixed camera defines the player's one view of the world: a **fixed-angle, non-rotating, constrained 2.5D camera** (Hades and Octopath Traveler precedent) over 3D models and environments. It follows the player's position but never changes its viewing angle to match the player's facing, and it never frees into a full third-person camera. This was confirmed with the user on 2026-11-07, correcting an earlier unconfirmed free-3D assumption, and every one of the eight concept prototypes was built under it.

This system owns four things. **The view:** the viewing angle and distance, and any authored variation of them, such as a per-hub framing. **The follow rule:** how the camera tracks the player, so that camera motion is never mistaken for input lag. **The framing rules:** what must stay readable on screen, namely the player, the aim target at range, and text at the camera's distance. **The screen-to-world relationship:** the single basis that turns a screen-space direction or cursor position into a world direction or ray. #10 and #11 apply it to the input system's `move_vector` (input GDD R7), #12 applies it to the aim point, and #3 uses it to express aim sway in world or angular terms rather than screen pixels.

It owns no input, no aim sway and no on-screen art. What a draw costs is #3's; what the cursor does is #1's; HUD and text rendering are #33's. Two cases are handed off by name: **kokpar** (a 220 m pitch that does not obviously fit a fixed-camera discipline) needs its own camera behavior, specified in the kokpar GDD (#26), and **the foal-to-tulpar growth in scale** across three morphologies means the camera must hold its readability promise at every stage, a constraint this document states and #9 and #18 must meet.

It exists for three reasons the concept makes explicit. A locked angle is **more forgiving of imperfect quadruped rigs at a distance**, which directly reduces the project's largest technical cost (bespoke animation across three morphologies). It carries the **hand-made, 2.5D identity** (Visual Identity Anchor, principle 3). And it keeps **weight readable**: because the camera never swings, the player judges the mass of the horse by how the horse moves, not by how the view moves. The one prototype finding that bears on it directly is that far targets were hard to hit "mostly because I could not see the head", a visibility problem the camera must solve, not a geometry problem.

Every interface in this document is **provisional** until #3, #10, #11, #12, #23 and #33 are designed.

→ *Becomes an ADR (not decided here):* whether the shipped camera uses a perspective or an orthographic projection. The prototypes used an unconfigured perspective camera, and the choice changes sway math, depth reading and the look. It is recorded as an Open Question and needs a technical-director decision informed by the art direction. Camera projection, field of view and follow behavior in Godot 4.7 are **NOT SOURCEABLE** from `docs/engine-reference/godot/`, which has no camera coverage.

## Player Fantasy

*Framing: indirect. The player never notices the camera; they notice what it shows them and what it never makes them fight.*

> The first time the half-grown foal breaks into a gallop, the view doesn't lurch with it. The steppe holds still, and you see the legs dig in, the overshoot at the turn, the effort of stopping. Seasons later, in the same view, the horse fills more of it than it once did, and you know without a number that it has grown. Riding home, the camp lies before you like an unrolled felt rug, what changed since you left in plain sight.

**What this serves.** A camera that stays out of the way becomes a source of meaning. Because the view does not swing, the player judges mass from how the horse moves (Pillar 3), and because the view does not zoom to compensate, a growing horse literally takes up more of the same view, a ruler the player measures growth against without a number (the Core Fantasy's "watch a companion's literal physical form change"). The closing image serves Pillar 2: a fixed, authored view lets designers place a witnessed change where the player will see it, and the same one view holds throughout (Pillar 5): every override returns to the follow view, and there is one distance on foot and mounted (K2). Only the changes Pillar 2 counts, witnessed and carrying a stake, are promised a place in that view, never every change at once, and a hub's view is limited (about 13 m tall and 22 m wide at the 11 m extent with the largest hub multiplier), so the camp is read in a look, not catalogued.

**The player moments it anchors to.** The foal's first gallop, then the same view at a later growth stage; and returning to a hub after an act break and reading what changed in a single look.

**Alternatives considered** (creative-director, 2026-12-16):
- *"The steppe laid out like a felt rug"* alone: strongest on identity and Pillar 2, but a horse on a rug looks like a toy, which works against Pillar 3. The image is therefore reserved for hub arrivals, in one sentence, and kept away from action moments. ("Map" is avoided because it pulls toward map-icon density; "table" or "diorama" would make the world look like miniatures.)
- *"You can always see the eye"* alone: answers the prototype finding directly, but repeats the ownership fantasy of #1 and centres on combat. It is carried as a **requirement** (below), not as the fantasy.

**Requirements this fantasy places on other systems** (provisional, like the Overview):
1. **Growth must show as scale, not be zoomed away.** If the camera pulls back as the horse grows, growth becomes invisible and the fantasy fails. This system owns the rule that limits how camera distance may change with growth stage (Core Rules); #9 and #18 must keep the larger stage reading as larger on screen.
2. **Mass lives in the animation, not the camera.** The camera adds no lag, sway or bob to stand in for mass, and its follow must never read as input lag, which matches the input GDD's one-frame visible acknowledgement (#1, criterion I1).
3. **A target's head or eye must stay readable at the maximum effective aim range** (#12, creature art, Visual Identity Anchor principle 5), by contrast and silhouette rather than by hue, and checked with a grayscale pass. Carried into Acceptance Criteria.
4. **Act changes must sit inside the authored view** (Pillar 2; hub and world-state GDDs): a witnessed, stakeful change may not be placed on the camera's blind side.
5. **Text must stay legible at camera distance** (#33), already established in the Overview.
6. **Mythic set pieces define their own framing, as kokpar does.** A constant view sits uneasily with a giant that must feel huge. They hand off to their own GDDs, still under principle 3 (no free third-person camera), recorded in Open Questions.

**Tone and terminology.** Use "holds still", "the same view", "in plain sight", "laid out". Avoid "weight" (reserved for Pillar 3's physical mass; "Weight of Hand" is the visual rule), "cinematic", "slick", "snappy", "precise", and "map".

## Detailed Design

### Core Rules

**Decisions recorded (2026-12-16, user):**
- **K1 — Growth framing: a capped range, and the larger stage still reads larger.** Camera distance may vary across the foal, horse and tulpar stages only within about ±10%, and the tulpar must still read visibly larger on screen than the foal (a ratio verified in playtest). Growth shows as scale in the same view.
- **K2 — One distance on foot and mounted.** There is no speed-driven pull-back. The follow rule's look-ahead shows the road ahead.
- **K3 — The agreed defaults stand:** narrow-FOV perspective with orthographic behind a config switch, a fixed angle with limited per-hub variation, no aim zoom and a 24 px head floor, deadzone follow with look-ahead, all view-side effects banned, constant vertical extent with a 21:9 cap.

**C1 — The camera is data first.** The camera is a pure description (position, orientation, projection parameters, viewport size) from which every conversion is computed; the live engine camera is a view of that data, set from it. Consequences: the screen-to-world basis is deterministic and unit-testable with no scene, and the projection can be switched by configuration. **Every camera value comes from configuration**, never from constants as in the prototypes.

**C2 — View and angle.** One camera, **perspective with a narrow vertical field of view** as the working default (25–35°; default 30°, provisional), with an orthographic projection available by configuration until the projection ADR (Open Question 1). The field of view must be set explicitly; an unset value is a defect. **Pitch is fixed at about −55°** (working range −45° to −60°: shallower hides the rider and the target's head behind the horse's body, steeper collapses the quadruped into a top-down shape and loses the side profile that carries gait). **Yaw is fixed for the whole game and never rotates.** The camera is defined by the **visible vertical extent** at the look-at point (how much world the player sees, a design quantity), the field of view (the look) and the pitch; the framing distance **follows from** them. **Do not carry the prototype's distance over to a narrow field of view.** The prototype's height 14 and back offset 10 are about 17.2 m at about 54.5°, but its field of view was never set, so at a 30° field of view that distance would show only about 9 m of world, far less than the prototype showed. The default visible extent is **to be set by a measured prototype pass** (Open Question 2); the readability floors in C8 bound it from above (a 0.25 m head at 24 px caps it near 11 m at 1080p and 30°, see Formulas).

**C3 — No player control and no free camera.** The player cannot rotate, zoom or reposition the camera, and there is no intent for it in the input GDD. The camera never frees into third person (Visual Identity Anchor, principle 3).

**C4 — Per-hub and per-stage framing, with one combined clamp.** A hub may offset the camera position and scale the framing distance by about ±15% (pitch and yaw stay constant, so there is one basis for #10 and #11). Growth stage applies its own distance multiplier within about ±10% (K1), **defaulting to 1.0 at every stage**: a rising multiplier zooms away up to about 18% of the growth that the Player Fantasy depends on, so the ±10% is used only where a measured readability floor in C8 forces it, never to keep a stage's on-screen size constant. Framing follows **Pillar 1 (via Core Mechanics #2)**: a visibly lesser companion at the same stage lives in the model, not the view. The **combined multiplier is clamped to about 0.75–1.30** (provisional; with the stated hub and stage ranges the product spans only about 0.765–1.265, so the clamp is a defensive data-validation bound that never binds with valid data), and **every readability floor in C8 must hold at both ends of the clamp and at every stage.** Framing keys off the **growth stage only, never off Bond**: stage is a deterministic story floor, while Bond is earned and varies at the same stage, so keying framing on it would let capability leak into the view.

**C5 — Follow rule.** The camera follows the player's (rider-and-mount's) already-moved position, updated at one documented point in the frame after movement, with these properties, all of which exist so that camera motion is never mistaken for input lag or fake mass:
- a small **deadzone** around the target, then **exponential (first-order) follow**, **frame-rate independent** (an exponential form, not a multiply-by-delta, which is only approximately frame-rate independent; a second-order critically damped form is the alternative, Open Question 5);
- a bounded **steady-state lag of at most one body length** of the current mount, measured **from the camera to the player** (not to the look-ahead point), so the player never leaves the frame;
- a **look-ahead** derived from the target's velocity (default 0.4 s of velocity, capped), which is zero when the target is still, so **the camera never moves before the horse does**;
- no exaggerated response to stops or turns, and no bob or sway.
The input-to-velocity path never passes through the camera.

**C6 — The basis contract (what other systems receive).** The camera exposes, as plain data and pure functions:
- **Movement basis (constant):** the camera's forward and right axes flattened onto the ground plane and normalized, used by #10 and #11 to turn `move_vector` (screen-intent space, y down) into a world direction. Because yaw is fixed this is a constant, needs no raycast, and slopes never change speed.
- **Aim ray:** from a screen position to a world ray, intersected with terrain by a raycast, falling back to the ground plane when there is no hit. #12 uses it for the aim point.
- **World-to-screen,** and a **pixels-per-world-metre conversion at a given point**, so #3 can specify aim sway **in world metres at the target plane** and have it converted. This works under either projection and answers the prototype finding that 25 px of screen-space sway is distance-dependent.
- All of these recompute when the viewport size changes.

**C7 — Aiming does not touch the camera.** No zoom and no reframe during a draw. A zoom would read as a weight-free shortcut (Pillar 3) and would soften the draw cost that #3 charges in time. A target's visibility is solved by the readability floors below, and by reducing maximum range if they cannot be met, never by moving the camera.

**C8 — Readability floors** (starting numbers from the art director, **unsourced recommendations to validate in a playtest**, not yet checked against an art bible, which does not exist):

| Item | Floor, at 1080p | Notes |
|---|---|---|
| A hunting target's eye or head, at the **maximum engagement range** | At least 24 px across (24–32) | The prototype's "I could not see the head" finding argues for the upper end. A value-separated head or eye marker may be added; if value alone fails, one of the 1–2 reserved signal pigments |
| Body parts that carry meaning (head, hoof, saddle, bow arm) | At least 16–20 px in the shortest dimension, with a distinct value against the ground | |
| Text, body | At least 24 px; secondary text no smaller than 20 px | Rendered in screen space by #33, never in world space at camera distance (prototype finding); confirm against the accessibility document when it exists |

If a floor cannot be met, **reduce the maximum range or enlarge the model's head, not the camera**. Each floor is re-verified at every growth stage and at both ends of the C4 clamp, and checked with the grayscale pass from the Visual Identity Anchor.

**C9 — Aspect ratio.** The **vertical extent is constant**, so a wider screen reveals more to the sides, **capped at 21:9, with pillarbox beyond.** Below the minimum supported ratio (provisional, about 4:3), a minimum horizontal extent is held. Targets' spawn and alert distances never depend on the visible area, so an ultrawide display is not a hunting advantage. Test at 4:3, 16:10, 16:9 and 21:9. (Which axis Godot 4.7 holds constant by default is **NOT SOURCEABLE** from the engine reference.)

**C10 — Occlusion.** First, **authored sightline clearance**: levels keep cover from sitting between the camera and a target at hunting range, which is the cheapest option and feeds back to level design. Second, for the player and the current aim target only, a **coarse, authored fade or cutaway** (a felt-edged hole or a woven dither pattern, not screen-door noise). **Banned:** outline-through-wall X-ray, glow silhouettes and emissive highlights, which break Visual Identity Anchor principle 4.

**C11 — No view-side effects.** Banned: positional screen shake, FOV kick, depth of field, vignette, motion blur, chromatic aberration, camera-side hit-stop and zoom punches. Weight lives in the horse's animation and in its **cast shadow**, which is the primary ground-contact cue and a requirement on the art. An exception may be reconsidered only as a player-selectable accessibility option, not at MVP.

**C12 — Camera overrides.** Some contexts need their own framing: the **togyzkumalak board view** (owned by #25), **kokpar** (owned by #26, whose 220 m pitch does not fit a fixed camera), and **mythic set pieces** such as the giant (their own GDDs, still under principle 3). #2 owns only the **override contract**: a sanctioned system may hold the camera, one holder at a time, with a **blended transition** in and out (default 1.0 s, provisional) and a guaranteed return to follow on release. **Override holders are bound by C11 too:** no shake, FOV kick, depth of field, vignette, motion blur or zoom punch, and the view-side-effects ban is not suspended for a set piece or a mini-game. Within a scene the camera blends and **never cuts**; a cut is allowed across a scene change (#39). Dialogue: **no cut and, by default, no push-in**; a gentle push-in of up to 10% is allowed only if #22 requests it (provisional).

### States and Transitions

| State | Meaning | Notes |
|---|---|---|
| `Following` | Default gameplay framing | Hub offsets and the current stage multiplier are applied here |
| `Reframing` | A blend between framings | Growth stage change, hub entry, or override entry/exit; always a blend, never a cut within a scene |
| `Overridden` | A sanctioned system holds the camera | #25, #26 or a set piece; one holder at a time |

| From | To | Trigger | Requested by |
|---|---|---|---|
| `Following` | `Reframing` | Growth stage change, or hub entry | #18 / #23 |
| `Following` | `Reframing` → `Overridden` | Override requested | #39 sanctions it, the owning system holds it |
| `Overridden` | `Reframing` → `Following` | Override released, or the context exits | The holder / #39 |
| any | (new scene) | Scene change | #39; a cut is allowed |

**Collision rules:** a second override request while one is held is **rejected, not queued**, and the refusal is reported to #39. A growth-stage change during an override is **recorded and applied on return** to `Following`.

### Interactions with Other Systems

All interfaces are **provisional**: none of #3, #9, #10, #11, #12, #18, #23, #25, #26, #33 or #39 has a GDD yet.

| System | Direction | Data | Owner of the interface |
|---|---|---|---|
| **#1 Input** | none | #1 emits screen-intent space and has no dependency on #2 (input GDD R7) | — |
| **#10 On-foot, #11 Mounted** | #2 → them | The constant movement basis; the target position the camera follows | #2 defines; they apply |
| **#3 Verb layer** | #2 → #3 | World-to-screen and pixels-per-metre conversion, so sway is in world metres | #2 supplies; #3 owns the sway |
| **#12 Hunting** | #2 → #12 | The aim ray and terrain intersection; the head-floor guarantee | #2 / #12 |
| **#9 Animation, #18 Companion growth** | #18 → #2 | The growth **stage** (never Bond), which selects the distance multiplier; #9 must keep the larger stage reading larger | #2 defines the clamp |
| **#23 Hubs** | #23 → #2 | Per-hub position offset and distance multiplier | #23 supplies; #2 clamps |
| **#25, #26, set pieces** | them → #2 | Override requests, with a blend | #2 owns the contract |
| **#33 HUD** | #2 → #33 | Screen-space text is the HUD's; the camera supplies the 1080p floors | #33 |
| **#39 Flow** | #39 ↔ #2 | Sanctions overrides, receives refusals; scene changes may cut | #39 |
| **#6 Save/load** | none | Camera state is derived and never saved | — |
| **#4 Bond** | **none, by rule** | Framing keys off the stage, never Bond (C4) | — |

## Formulas

All formulas are pure math on plain values, so they are unit-testable with no scene (C1). **No formula takes a Bond, growth-stage-Bond or mass input**; stage enters only through `stage_mult`, and Bond never enters (C4). Anything about how Godot 4.7 behaves (axis convention, which axis stays constant on resize, physics interpolation) is **NOT SOURCEABLE** from `docs/engine-reference/` and is marked where it matters.

The **camera_placement** formula is defined as:

`D_base = E_v / (2 * tan(fov_v / 2)) ; D = D_base * m ; height = D * sin(|pitch|) ; back = D * cos(|pitch|)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| E_v | float (m) | **TBD, see Open Question 2**; floors cap it near 11 m | data file | Visible vertical extent at the look-at point, the design quantity |
| fov_v | float (deg) | 25 to 35, default 30 | data file | Vertical field of view; must be set explicitly |
| pitch | float (deg) | -45 to -60, default -55 | data file | Fixed downward angle |
| m | float | 0.75 to 1.30 | calculated | `framing_multiplier` below |
| D | float (m) | > 0 | calculated | Framing distance to the look-at point |
| height, back | float (m) | > 0 | calculated | Camera offsets from the look-at point |

**Output Range:** height is 0.71 D to 0.87 D and back is 0.50 D to 0.71 D across the pitch range.
**Example (two candidate extents, to show the tension in Open Question 2):** at pitch 55° and fov 30°, an extent of **11.25 m** gives D = 20.99, height 17.19, back 12.04, and a 0.25 m head of 24 px. An extent of **26.4 m** (what the prototype showed only *if* it ran Godot's default 75° field of view, which is **NOT SOURCEABLE** here and unmeasured) gives D = 49.26, height 40.35, back 28.26, and the same head at only **about 10 px**. The prototype's own height 14 and back 10 give D about 17.2, which at 30° shows only 9.2 m.

The **framing_multiplier** formula is defined as:

`m = clamp(hub_mult * stage_mult, 0.75, 1.30)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| hub_mult | float | 0.85 to 1.15 | data file | Per-hub distance scale, supplied by #23 |
| stage_mult | float | 0.90 to 1.10, **default 1.0 at every stage** | data file | By growth **stage** (never Bond), supplied through #18 (K1); moved off 1.0 only where a measured C8 floor forces it |

**Output Range:** 0.75 to 1.30, but with the stated ranges the product spans 0.765 to 1.265, so the clamp **never binds with valid data** (a defensive bound).
**Example:** 0.85 × 0.90 = 0.765; 1.15 × 1.10 = 1.265. A bad datum of 1.20 × 1.15 = 1.38 clamps to 1.30 and logs a warning.

The **movement_basis** formula is defined as:

`fwd = (-sin(yaw), 0, -cos(yaw)) ; right = (cos(yaw), 0, -sin(yaw)) ; world_dir = right * mv.x + fwd * (-mv.y)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| yaw | float (deg) | one fixed value | data file | Never rotates |
| mv | Vector2 | length 0 to 1 | calculated | `move_vector` from #1, screen-intent space, **y positive down** |
| world_dir | Vector3 | length 0 to 1, y = 0 | calculated | Ground-plane direction |

**Output Range:** the basis is orthonormal, so |world_dir| = |mv|. It is constant, computed once, never raycast; slope, Bond and stage have no effect.
**Example:** yaw 0, mv (0, -1) (screen up) gives (0, 0, -1). Yaw 90°, mv (0, -1) gives (-1, 0, 0), and mv (1, 0) gives (0, 0, -1). This assumes a right-handed, Y-up rotation about Y; the engine's axis convention is **NOT SOURCEABLE** and is verified in the integration test.

The **follow_step** formula is defined as:

`e = target - cam ; e_eff = e * max(|e| - r_d, 0) / |e| ; a = 1 - exp(-dt / tau) ; cam = cam + a * e_eff ; then clamp |player - cam| <= max_follow_lag`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| target | Vector2 (ground) | any | calculated | Player position plus the look-ahead `lead` |
| r_d | float (m) | 0 to 0.6, default 0.3 | data file | Deadzone radius |
| tau | float (s) | 0.15 to 0.40, default 0.25 | data file | Follow time constant |
| dt | float (s) | 0 and up | calculated | Frame time |
| max_follow_lag | float (m) | at least one mount body length, default 2.0 (assumption) | data file | Hard clamp on camera-to-**player** distance |

**Output Range:** the camera never moves away from the target. It is first-order exponential; a true second-order form at the same tau would lag about twice as much (Open Question 5). `dt = 0` gives `a = 0` (no change), and a large `dt` gives `a < 1` (no overshoot).
**Example:** a target at 6 m/s, `r_d = 0`, `tau = 0.25`. At 60 fps `a = 0.0645` and the camera-to-target lag approaches 1.4505 m (1.424 m after 1 s); at 144 fps `a = 0.0274`, approaching 1.4796 m (1.453 m after 1 s). The two differ by about 0.03 m at 1 s, both near the continuous limit v × tau = 1.5 m.

The **look_ahead** formula is defined as:

`lead = v_vec * look_ahead_s, with its length capped at max_lead_m (zero when v_vec = 0)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| v_vec | Vector2 (m/s) | any | calculated | Target velocity, read after movement |
| look_ahead_s | float (s) | 0.2 to 0.6, default 0.4 | data file | Look-ahead time |
| max_lead_m | float (m) | 1 to 3, default 2.0 | data file | Cap on the lead length |

**Output Range:** length 0 to max_lead_m. **Example:** v = 6 m/s gives 2.4 m, capped to 2.0 m; v = 0 gives 0, so **the camera never moves before the horse does**.

The **steady_state_lag** formula is defined as:

`lag = v * tau + r_d - |lead| ; require lag <= L_body`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| v | float (m/s) | 0 to v_max | calculated | Speed along a straight line |
| L_body | float (m) | per mount | data file | Mount body length (2.0 m is an assumption until the models exist) |

**Output Range:** from -max_lead_m (camera ahead of the player) up to v_max × tau + r_d, **measured camera-to-player**.
**Example:** an assumed v_max of 12 m/s gives 3.0 + 0.3 − 2.0 = 1.3 m, within 2.0 m. Without look-ahead the lag would be 3.3 m and fail, which is why the look-ahead cap and `max_follow_lag` matter at a gallop. At 15 m/s the lag is 2.05 m and the clamp binds.

The **projected_size_px** formula is defined as:

`px = size_m * (viewport_h / 2) / (depth * tan(fov_v / 2))` (perspective) ; `px = size_m * viewport_h / ortho_height_m` with `ortho_height_m = E_v * m` (orthographic)

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| size_m | float (m) | > 0 | data file | Feature size; **0.25 m for a head is an assumption** until creature art exists |
| depth | float (m) | > 0 | calculated | Distance along the view axis |
| fov_v | float (deg) | 25 to 35 | data file | As above |
| viewport_h | int (px) | 1 and up | calculated | 1080 for the floors |

**Output Range:** px falls as depth rises. The head floor `px >= 24` gives `depth <= size_m * (H/2) / (24 * tan(fov/2))`, which is **20.99 m** for a 0.25 m head, equal to an extent `E_v` of **11.25 m**.
**Example:** at depth 17.2, px = 29.3. At m = 1.265 (depth 21.76), px = 23.2 and the floor fails. A target further up-screen is deeper by 0.574 m per ground metre. Orthographic with the same extent gives the same 29.3 px, independent of depth.

The **world_metres_to_pixels** formula (for #3's sway) is defined as:

`ppm_x = viewport_h / (2 * depth * tan(fov_v / 2)) (perspective) ; ppm_x = viewport_h / ortho_height_m (orthographic) ; ppm_y_ground = ppm_x * sin(|pitch|)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| ppm_x | float (px/m) | > 0 | calculated | Horizontal pixels per world metre at that depth |
| ppm_y_ground | float (px/m) | > 0 | calculated | Along the ground's depth axis, foreshortened |

**Output Range:** above 0. **Example:** at depth 17.2 and fov 30°, ppm_x = 117.2 and ppm_y_ground = 96.0, so #3's 0.1 m of sway at the target plane is 11.7 px horizontally. In perspective it varies across the screen, which is why #3 specifies metres and this system converts.

The **aspect_extent** formula is defined as:

`E_h = E_v * clamp(W / H, 4/3, 21/9) ; bar_px = max(W - H * 21/9, 0) / 2` (below 4/3, hold E_h and raise E_v to E_h / (W / H))

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| W, H | int (px) | 1 and up | calculated | Viewport size |
| 4/3, 21/9 | float | — | constant | Provisional minimum and maximum supported ratio |

**Output Range:** the horizontal extent spans 1.33 to 2.33 times E_v. **Example:** 3440 × 1440 (2.389) renders 3360 px wide with a 40 px bar each side; 3840 × 1080 renders 2520 px with 660 px each side; 5:4 (1.25) raises E_v by 6.7%, so a head drops from 29.3 to 27.5 px. Which axis Godot 4.7 holds constant on resize is **NOT SOURCEABLE**.

The **screen_to_aim_point** formula is defined as (described, not engine-bound):

`nx = 2*sx/W - 1 ; ny = 1 - 2*sy/H ; dir = normalize(fwd_cam + nx*tan(fov/2)*(W/H)*right_cam + ny*tan(fov/2)*up_cam)` ; use the terrain hit if there is one, otherwise the ground-plane point `t = (y0 - o.y) / dir.y`, valid only if `dir.y < -eps` and `t > 0`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| sx, sy | float (px) | any | calculated | Cursor position from #1 |
| fwd_cam, right_cam, up_cam | Vector3 | unit | calculated | The camera's axes |
| y0 | float (m) | any | calculated | Ground-plane height for the fallback |

**Output Range:** a world point, or "no aim point". **Example:** the screen centre with the camera at height 14 gives `dir.y = -0.819` and `t = 17.1`, the look-at point. Under orthographic the origin is offset by `nx * E_h / 2` and `ny * E_v / 2` and the direction is `fwd_cam`.

**Bond independence check:** at the Horse stage with `hub_mult` 1.0, Bond 20 and Bond 80 give the same `m = 1.0`, `D`, placement, basis and extents. Follow output is identical for the same target trajectory; speed itself is the movement systems' concern (Open Question 6).

**Tuning defaults** (listed again under Tuning Knobs): blend duration 1.0 s (range 0.5 to 1.5), pitch −55° (−45° to −60°), fov 30° (25° to 35°).

## Edge Cases

- **If the target teleports, or a scene changes**: the camera snaps to the target with no blend. A within-scene teleport counts as a scene change only if #39 says so; otherwise `follow_step` with `max_follow_lag` clamps the lag.
- **If a second override is requested while one is held**: it is rejected, not queued, and the refusal is reported to #39.
- **If an override is requested during a stage-change blend**: the blend is abandoned and the camera blends from its current pose into the override. The stage change is recorded and applied on return.
- **If the growth stage changes during an override**: it is recorded and applied as a blend on return to `Following`.
- **If a hub is entered while `Reframing`**: the blend retargets from the current pose to the new framing over the full duration; nothing restarts from the old pose.
- **If the follow target dies, despawns, mounts or dismounts**: the camera holds its last position and acquires the new target. Rider and horse positions swap through the normal follow, with no cut and no pop.
- **If the viewport resizes mid-draw**: all conversions recompute that frame. The draw is unaffected.
- **If the aspect ratio is wider than 21:9**: pillarbox bars per `aspect_extent`; the view is never wider.
- **If the aspect ratio is narrower than 4:3**: E_h is held and E_v rises; the head floor is re-checked at the larger extent.
- **If the terrain raycast misses (sky)**: the ground-plane point is used.
- **If the ray is parallel to the plane, points away from it, or `t <= 0`**: no aim point is returned and #12 keeps the last valid aim.
- **If the cursor is outside the window**: the aim point holds its last valid value.
- **If the target outruns the lag clamp**: the camera is held at `max_follow_lag` from the player, with no overshoot.
- **If velocity reverses**: the lead passes through zero and changes sign, and the follow smoothing absorbs it. The camera never leads before the horse moves.
- **If `dt` is 0 or a frame hitches**: `dt = 0` gives no change; a large `dt` gives `a < 1`, so there is no overshoot.
- **If the head floor is not met at maximum range**: enlarge or stylise the model's head or add a value-separated eye marker first; reducing the maximum range is not accepted alone and must respect #12's minimum engagement range (Open Question 2). **The camera does not move** (C7). With a 0.25 m head at 1080p and 30° the floor binds at the look-at depth and targets further up-screen fail first (Open Question 2).
- **If the combined multiplier is out of range**: it is clamped to 0.75–1.30 and a data warning is logged.
- **If an occluder sits between the camera and the target with no authored clearance**: the authored fade or cutaway applies to the player and the aim target only. No outline or X-ray.
- **If a dialogue push-in is requested while overridden**: it is rejected. The default is no push-in, and a request while `Following` is capped at 10%.
- **If another system requests a banned view effect**: it is rejected and logged. There is no per-request exception.
- **If Bond could reach the camera**: it cannot reach framing (C4). The only path is the target's velocity (look-ahead and lag), which is the movement systems' output, not read from Bond.

## Dependencies

**Upstream (this system depends on):** none. This is a Foundation system and imports nothing. In particular it has **no dependency on #1** (#1 emits screen-intent space, input GDD R7), **none on #4 Bond** (C4: framing keys off the growth stage only), and **none on #6** (camera state is derived and never saved).

**Soft inputs received at runtime** (data, not dependencies): the growth *stage* from #18, per-hub framing from #23, and sanctioned override requests via #39. If none arrives, the camera uses its configured defaults and `Following`.

**Downstream (these depend on this system):**

| System | Hard / soft | Nature of the dependency |
|---|---|---|
| #3 Verb layer | Hard | World-to-screen and pixels-per-metre conversion, so sway is in world metres |
| #10 On-foot movement, #11 Mounted travel | Hard | The constant movement basis that turns `move_vector` into a world direction; the follow target |
| #12 Hunting-marksmanship | Hard | The aim ray and terrain intersection; the head-readability floor |
| #23 Hubs & land-memory | Hard | Per-hub framing (offset and distance multiplier, clamped here); changes placed inside the authored view |
| #9 Animation & IK | Soft | The larger growth stage must read larger on screen; the cast shadow as the ground-contact cue |
| #18 Companion growth | Soft | Supplies the stage that selects `stage_mult` |
| #25 Togyzkumalak, #26 Kokpar, set pieces | Soft (override) | Hold the camera through the override contract |
| #33 HUD | Soft | Text is screen-space and rendered by #33; the camera supplies the 1080p size floors |
| #39 Scene/flow | Control | Sanctions overrides, receives refusals, may cut across scenes |

**Bidirectional consistency to enforce** (none of these GDDs exists yet, so each author must record the edge): #3, #10, #11, #12 and #23 must list #2 as an upstream dependency; #18 must record that it supplies a stage, not Bond, to #2; #25, #26 and any set-piece GDD must record the override contract; #39 must record that it sanctions overrides and receives refusals; **the systems index row for #3 already lists #2, but rows for #12 and #11 should gain the edge too** (Open Question 9).

**Provisional assumptions** (made because the dependents are undesigned): the exact shape of the basis API, the override request and refusal protocol, and the stage-multiplier values. Each is flagged in Open Questions.

## Tuning Knobs

Every value is data-driven (a camera configuration resource, never a constant in code), and **none may depend on Bond or any other game state** except the growth *stage* and the hub, which select a multiplier. "Designer" means a project-level default only. No camera setting is player-facing at MVP, because there is no camera control (C3).

| Knob | Type | Safe range | Default | What it affects, and the extremes |
|---|---|---|---|---|
| `E_v` (visible vertical extent at the look-at point) | float (m) | **TBD**, capped near 11 m by the head floor with a 0.25 m head | **TBD, measured in a prototype pass** (Open Question 2) | How much world the player sees. Too large: heads and parts fall under the floors. Too small: not enough room to hunt |
| `fov_v` | float (deg) | 25 to 35 | 30 | The look. Narrower flattens depth toward orthographic; wider distorts the horse's foreshortening and makes the lattice converge. **Must be set explicitly** |
| `pitch` | float (deg) | -45 to -60 | -55 | Shallower hides the rider and head behind the horse; steeper loses the side profile that carries gait |
| `yaw` | float (deg) | one fixed value | project-wide | Never rotates; fixes the movement basis |
| `projection` | enum | perspective / orthographic | perspective | A configuration switch until the projection ADR |
| `hub_mult` | float | 0.85 to 1.15 | 1.0 | Per-hub distance scale, set by #23 |
| `stage_mult` | float | 0.90 to 1.10 | **1.0 at every stage** | Growth-stage distance scale (K1); moved off 1.0 only where a measured readability floor forces it, and the larger stage must still read larger on screen |
| `m_min`, `m_max` | float | fixed | 0.75, 1.30 | Defensive clamp on the combined multiplier (never binds with valid data) |
| `r_d` (deadzone radius) | float (m) | 0 to 0.6 | 0.3 | Follow. Too large: the view stays still too long. Too small: the camera twitches |
| `tau` (follow time constant) | float (s) | 0.15 to 0.40 | 0.25 | Follow. Too large: the player nears the frame edge. Too small: the camera looks rigid and twitchy. The lag exists for comfort and to keep the player in frame, never to stand in for mass |
| `look_ahead_s` | float (s) | 0.2 to 0.6 | 0.4 | Velocity look-ahead. Always zero at rest |
| `max_lead_m` | float (m) | 1 to 3 | 2.0 | Cap on the look-ahead |
| `max_follow_lag` | float (m) | at least one mount body length | 2.0 (assumption) | Hard clamp on camera-to-player distance |
| `blend_s` | float (s) | 0.5 to 1.5 | 1.0 | Override and reframe blend duration |
| Head-floor px | int | 24 to 32 | 24 | Readability floor for a target's eye or head at the maximum engagement range |
| Parts-floor px | int | 16 to 20 | 16 | Body parts that carry meaning |
| Text floors px | int | 24 body, 20 secondary | 24, 20 | Screen-space text, rendered by #33 |
| `a_min`, `a_max` | float | provisional | 4/3, 21/9 | Supported aspect range; pillarbox beyond `a_max` |

**Interactions between knobs:** `E_v`, `fov_v`, `m` and the head size together decide the head's pixel size (the `projected_size_px` formula), so changing any of them re-opens the C8 floors at every stage and both clamp ends. `tau`, `look_ahead_s`, `max_lead_m` and the mount's top speed together decide the steady-state lag, which must stay within `max_follow_lag` (the `steady_state_lag` formula).

**Cross-references (not duplicated here):** the draw time and sway belong to #3 and #12; speeds belong to #10 and #11; the input latency budget belongs to #1 (`input_latency_budget_ticks`), and the camera sits outside the input-to-velocity path.

## Visual/Audio Requirements

*Drafted with the art director (2026-12-16). No art bible exists yet (not expected before Pre-Production), so none of this is checked against one. The art bible must inherit the decisions below and may not have to reverse one.*

**Depth and weight cues the camera depends on** (without them the fixed view loses the sense of mass, since the view itself never moves):
- A **cast shadow under the horse** is the primary ground-contact and weight cue.
- **Ground detail** (tracks, trampled grass, felt-texture scale) gives motion and distance.
- **Atmospheric value shift:** lighter and less contrasty with distance, kept inside the dyed palette; no volumetric fog and no bloom.
- **Repeated known-size objects** (yurts, fence struts, lattice repetition) give scale for free.

**Readability.** The floors in C8 must hold under the chosen projection with the **grayscale pass** from the Visual Identity Anchor: value and shape carry the read, not hue. A target's head or eye gets a value-separated marker, and only if value alone fails, one of the 1–2 reserved signal pigments.

**Occlusion** follows C10: authored clearance first, then a coarse authored cutaway or woven-pattern dither for the player and aim target. Outline X-ray, glow and emissive highlights are rejected (they break the anchor's principle 4).

**Banned effects** follow C11 (screen shake, FOV kick, depth of field, vignette, motion blur, chromatic aberration, camera-side hit-stop). If an impact needs emphasis, it uses a brief hand-feel cue on the horse or world (dust, a short held frame owned by Game Feel in the owning system), never the view.

**Handoff to the art bible:** the final projection, field of view and pitch range; the silhouette-size minimums by depth band and the grayscale test under the chosen projection; the shadow and ground-contact rule and the occlusion policy; the banned-effects list; which signal pigment marks a target head; the text size floor, tied to the accessibility document; the foal-to-tulpar framing multipliers (K1); and kokpar's separate framing, owned by #26.

**Audio.** This system has no audio of its own. It adds no sound for camera motion.

> 📌 **Asset Spec** — Visual/Audio requirements are defined. After the art bible is approved, run `/asset-spec system:fixed-camera` to produce per-asset visual descriptions, dimensions and generation prompts from this section.

## Game Feel

*Feel is a design target here because a camera that lags, leads or jars is the quickest way to make heavy movement read as lag.*

| Target | Value | Why |
|---|---|---|
| Camera and input | The camera is outside the input-to-velocity path | A camera lag is not an input lag (the input GDD's latency budget is untouched) |
| Steady-state lag | At most one mount body length, camera to player | The player never leaves the frame. The lag is for comfort only; mass lives in the horse's animation and its cast shadow (Fantasy Requirement 2, C11) |
| Look-ahead | Zero at rest; derived from velocity; capped | The camera never moves before the horse does |
| Stops and turns | No exaggerated response, no bob, no sway | Mass lives in the horse's animation, not the view |
| Within a scene | Blend, never cut | A cut reads as a loading event, not as the world |
| Aiming | The view does not move when a draw begins | The draw costs time (#3); a zoom would soften it |
| Language | "Holds still", "the same view", "in plain sight" | The Player Fantasy's voice; avoid "cinematic", "slick", "snappy" |

Feel is verified by playtest (the camera must never be described as "laggy" or "swimmy"), not by automation.

## UI Requirements

This system draws no UI. It places these requirements on #33 and #35:
- **Text is screen-space.** Narration and prompts are rendered by #33 in screen space with the C8 text floors, never as world-space text at camera distance (the codex prototype's finding).
- **Pillarbox bars** (beyond 21:9, and the small bars the formula yields at 21:9 itself) are a #33/#35 visual decision. They must look like part of the hand-made frame, not a glowing or pure-black synthetic edge.
- **Safe areas:** HUD elements are laid out against the constant-vertical-extent view, so a wider display extends the sides and the HUD anchors to the screen edges, not to a fixed 16:9 box.
- **No camera setting is exposed to the player at MVP** (C3); if a future accessibility option for view-side effects is added, it belongs to #35 and is recorded in Open Questions.

> **📌 UX Flag: Fixed camera.** This system has UI requirements. In Pre-Production, run `/ux-design` to create a UX spec for each screen or HUD element it contributes to (the text floors, the pillarbox treatment and the HUD anchoring) **before** writing epics. Stories that reference UI should cite `design/ux/[screen].md`, not the GDD directly.

## Cross-References

This GDD references the following mechanics and values owned by other systems. **None of those GDDs exists yet** except #1, so most are *provisional* statements of what is expected of the owner.

| This document references | Owned by | Specific thing referenced | Nature |
|---|---|---|---|
| `move_vector` in screen-intent space, y positive down | #1 Input (GDD exists; registry entry `move_vector`) | Unit-clamped; converted to a world direction by this system's movement basis (R7) | Value / interface |
| Absolute cursor aim and `aim_point` | #1 Input | Raw cursor position that the aim ray consumes | Interface |
| `input_latency_budget_ticks` = 1 | #1 Input (registry) | The camera is outside that path | Value |
| Aim sway in world metres, the draw cost | #3 Verb layer | #3 specifies sway in metres at the target plane; this system converts | Rule |
| Aim point and hit resolution | #12 Hunting-marksmanship | Uses the aim ray; the head floor must hold at maximum range | Rule |
| Mount speeds and body length | #10, #11 | Feed the steady-state lag check | Value |
| Growth stage and its visual scale | #18, #9 | Supplies the stage; the larger stage must read larger on screen | Rule |
| Per-hub framing and authored change placement | #23 | Offset and multiplier within the clamp; changes inside the authored view | Interface |
| Board view, kokpar and set-piece framing | #25, #26, set-piece GDDs | Override contract | Interface |
| Screen-space text | #33 | Floors from C8 | Interface |
| Bond capability gating | #4 | Framing keys off the stage, never Bond (C4) | Rule (prohibition) |
| Visual Identity Anchor, principles 3, 4, 5 | `design/gdd/game-concept.md` | 2.5D fixed camera; mythic escalation stays material; readability by value and shape | Pillar / rule |

Source documents: `design/gdd/game-concept.md` (Visual Identity Anchor, Pillars 2, 3 and 5, Core Mechanics #3, Technical Risks camera bullet), `design/gdd/systems-index.md`, `design/gdd/input-control-mapping.md` (R7, Interactions), `design/registry/entities.yaml`, `prototypes/mounted-movement-concept/REPORT.md`, `prototypes/eye-shot-aiming-concept/REPORT.md`, `prototypes/commitment-cost-concept/REPORT.md`, `prototypes/codex-through-play-concept/REPORT.md`.

## Acceptance Criteria

*Drafted with `qa-lead` (2026-12-16). Logic and Integration are BLOCKING; Visual and UI screenshots are BLOCKING at every `qa.level`; Config is ADVISORY (`testing.strict` unset, coding-standards defaults). Logic tests live in `tests/unit/camera/camera_[feature]_test.gd` and need no scene (C1). `E_v` is TBD (Open Question 2), so tests pass it as a fixture and never assert a default.*

### H.1 Logic (automated, BLOCKING)

- **L01 (C1, camera_placement):** **GIVEN** `E_v` 11.25, fov 30, pitch −55 and `m` 1.0, **WHEN** placement is computed with no scene, **THEN** D = 20.99, height = 17.19, back = 12.04; at `m` 1.265, D scales by exactly 1.265. **Static:** no camera literal (fov, pitch, yaw, distance) exists outside the configuration loader, and an unset `fov_v` is rejected.
- **L02 (C2):** configuration values outside fov 25–35 or pitch −45 to −60 are flagged; across 1000 ticks of arbitrary target motion, yaw and pitch never change.
- **L03 (C3, N1):** no camera rotate, zoom or reposition intent exists in the input registry, and the camera has no public setter for yaw, pitch or zoom.
- **L04 (C4, framing_multiplier):** 0.85 × 0.90 gives 0.765; 1.15 × 1.10 gives 1.265; 1.20 × 1.15 gives 1.30 with one logged warning.
- **L05 (C4, Bond independence):** **GIVEN** the same stage, hub and target trajectory, **WHEN** run at Bond 20 and Bond 80, **THEN** `m`, D, placement, basis, extents and every per-tick follow output are identical. **Static:** nothing in the camera layer imports, preloads or names a #4 path or symbol, and the camera's input structure has no Bond field.
- **L06 (C5, follow_step frame-rate independence):** **GIVEN** 6 m/s, `r_d` 0 and `tau` 0.25, **THEN** `a` = 0.0645 at 60 fps and 0.0274 at 144 fps; the lag after 1 s is 1.424 m and 1.453 m; they differ by at most 0.04 m and both stay under 1.5 m. `dt` 0 gives no change, and a hitch `dt` gives `a` < 1 with no overshoot.
- **L07 (C5, deadzone and clamp):** a target within `r_d` leaves the camera still; a target faster than the clamp allows holds camera-to-player at `max_follow_lag` with no overshoot.
- **L08 (C5, look_ahead):** 6 m/s gives 2.4 m, capped to 2.0 m; v = 0 gives lead 0 and an unchanged camera; on a velocity reversal the lead passes through zero. **A target that has not moved means the camera has not moved, at any tick** (no camera before horse).
- **L09 (C5, steady_state_lag):** v 12 gives 1.3 m (passes); v 15 gives 2.05 m (the clamp binds); without look-ahead it is 3.3 m (fails).
- **L10 (C6, movement_basis):** yaw 0, mv (0, −1) gives (0, 0, −1); yaw 90°, mv (0, −1) gives (−1, 0, 0) and mv (1, 0) gives (0, 0, −1); |world_dir| = |mv|, y = 0, and the result is the same at any slope, Bond or stage.
- **L11 (C6, conversions):** at depth 17.2 and fov 30, `ppm_x` = 117.2, `ppm_y_ground` = 96.0, and 0.1 m of sway is 11.7 px; on a viewport change the basis, aim ray and conversions recompute the same frame.
- **L12 (projected_size_px):** at depth 17.2 a 0.25 m head is 29.3 px; at `m` 1.265 (depth 21.76) it is 23.2 px and the floor check fails; orthographic at the same extent gives 29.3 px at any depth.
- **L13 (screen_to_aim_point):** the screen centre at height 14 gives `dir.y` = −0.819 and `t` = 17.1; a parallel or away-facing ray, or `t` ≤ 0, returns "no aim point"; a terrain miss falls back to the ground plane.
- **L14 (C9, aspect_extent):** 3440 × 1440 gives 3360 px wide with 40 px bars; 3840 × 1080 gives 2520 px with 660 px bars; 5:4 raises `E_v` by 6.7% (head 29.3 to 27.5 px); 16:10 and 16:9 leave `E_v` unchanged; 4:3 gives `E_h` = 1.33 × `E_v` with no raise.
- **L15 (C7, N2):** across a draw start, hold and loose, the camera pose, fov and distance are unchanged on every tick.
- **L16 (C11):** a request for shake, FOV kick, depth of field, vignette, motion blur, chromatic aberration, hit-stop or zoom punch is rejected and logged, with no per-request exception and no API entry point.
- **L17 (C12, collisions):** a second override request while one is held is rejected, not queued, and the refusal is reported; a stage change during an override is recorded and applied as a blend on return; a dialogue push-in is capped at 10% and rejected while overridden.
- **L18 (C12, no cut):** blends for stage change, hub entry and override in or out are continuous (per-tick pose delta below a bound); only a scene change may snap; the default blend is 1.0 s.
- **E01 (Config, ADVISORY):** the L12 floor check re-runs for every stage at `m` 0.75 and 1.30 and flags any violation.

### H.2 Integration (BLOCKING: integration test or documented playtest)

- **I1 (C12; #39, #25, #26):** one holder at a time; a refusal reaches #39; a scene change cuts and an in-scene change blends. Blocked until #39 exists.
- **I2 (C6; #10, #11):** the real body moves in the expected world direction at yaw 0 and at a non-zero yaw. This is the only real-engine axis-convention check.
- **I3 (C4; #18, #23, K2):** a stage change and a hub entry trigger a blend to the expected `m`; mounted and on-foot distance are equal for the same stage and hub (no pull-back).
- **I4 (C9):** the window is resized through 4:3, 16:10, 16:9, 21:9 and 32:9, and the extent and pillarbox are checked as in L14. This is the real-engine check for which axis is held on resize.

### H.3 Visual / Manual (BLOCKING: retained screenshots in `production/qa/evidence/`, lead sign-off)

- **M1 (C8):** at 1080p, at `m` 0.75 and 1.30, for foal, horse and tulpar, a screenshot shows head ≥ 24 px, parts ≥ 16–20 px, body text ≥ 24 px and secondary text ≥ 20 px, each repeated as a grayscale pass. **Cannot be signed off until `E_v` is measured (Open Question 2).**
- **M2 (K1):** **GIVEN** the same hub and ground, **THEN** the tulpar's on-screen body length divided by the foal's is **at least 1.25**. This is a starting number, to be tuned in playtest.
- **M3 (C9):** a screenshot at each of 4:3, 16:10, 16:9, 21:9 and 32:9 shows the pillarbox beyond 21:9 and no hunting-visibility advantage.
- **M4 (C10):** screenshots show the authored fade or cutaway on the player and aim target only, with no outline, X-ray or glow.
- **M5 (C11):** a playtest log confirms no shake, kick, blur or vignette during a gallop, a stop and a hit.

### Non-requirements

- **N1:** no player camera control (L03). **N2:** no aim zoom (L15). **N3:** no mounted pull-back (I3).

### Flags: not independently testable

1. **The axis convention, which axis holds on resize, and physics interpolation are NOT SOURCEABLE.** Unit tests prove only our own math; I2 and I4 are the real-engine checks.
2. **"Camera lag reads as input lag" is playtest-only.** L06–L09 prove the numbers, not the perception, and the `tau`, `r_d` and look-ahead defaults are unvalidated.
3. **`E_v` and its roughly 11 m cap are TBD** (Open Question 2), so M1 cannot be signed off until `E_v` is measured.
4. **The 0.25 m head and 2.0 m body are assumptions.** M1, M2 and L09 must be re-run when creature art exists.
5. **The M2 ratio of 1.25 is unsourced.** At the worst case (foal `stage_mult` 0.90, tulpar 1.10) the camera cancels about 18% of the growth, so the models' own scale ratio must exceed the target.
6. **I1 is blocked until #39 exists.** Projection is an open ADR, so L11 and L12 need an orthographic variant once it is decided.

## Open Questions

Owners and resolution points are tied to events (no sprint plan exists yet).

| # | Question | Owner | Resolve by |
|---|---|---|---|
| 1 | **Projection ADR:** perspective with a narrow FOV (working default) or orthographic. It drives sway math, depth reading and the look. The recommendation is to spike both on one hunt scene and compare head legibility; the camera is built so projection is a configuration switch until then. | technical-director, with art-director | Before the #3 GDD is approved and before the art bible |
| 2 | **The visible extent `E_v` has no default, and the head floor constrains it hard.** With a 0.25 m head, a 24 px floor, 1080p and a 30° field of view, `E_v` can be at most about 11 m, and the floor binds at the **look-at depth**: anything further up-screen is deeper (0.574 m of depth per ground metre) and falls *below* it, so at the cap the effective eye-shot range past the screen centre is roughly zero. That threatens the eye-shot fantasy more than Pillar 3 directly. The prototype's real extent is unmeasured (its FOV was never set; *if* it ran Godot's default of 75°, which is **NOT SOURCEABLE** here, it showed about 26 m, where the same head is only about 10 px). Options, in the creative director's order of preference: **stylised, value-separated heads or eye markers** (the Hades precedent), then a lower floor or a wider FOV, then a higher-resolution assumption. **A shorter hunting range may not be accepted on its own:** #12 must state a **minimum engagement range** as a co-constraint, and any resolution that drops below it returns to the creative director. Measure the prototype build first. | game-designer, art-director, #12 designer | Before the first hunting-range test; blocks sign-off of M1, **approval of the #12 GDD and the first hunting vertical slice** (not this document) |
| 3 | **Growth reads larger on screen** only if the models' scale ratio exceeds the 1.25 target plus about 18% cancelled by `stage_mult`. The `stage_mult` values and the M2 ratio are provisional. | #9 and #18 designers, art-director | Before those GDDs are approved |
| 4 | **Godot 4.7 camera facts are NOT SOURCEABLE** from `docs/engine-reference/`: `Camera3D` projection and FOV API, axis convention, which axis holds on resize, physics interpolation and the raycast API. The design is pure math plus a thin adapter, with I2 and I4 as the real-engine checks. | technical-director, lead-programmer | Before implementation; consider extending the engine reference |
| 5 | **First-order or second-order follow.** The formulas are first-order exponential; a critically damped second-order form at the same `tau` would lag about twice as much. | user, game-designer | Playtest of the first mounted build |
| 6 | If Bond gates top speed (#11), steady-state lag differs by Bond. This is acceptable only if the lag check passes at the highest speed. | systems-designer, #11 designer | Before the #11 GDD is approved |
| 7 | Dialogue push-in is **off by default**, up to 10% only if #22 requests it. Confirm. | #22 designer, creative-director | Before the #22 GDD is approved |
| 8 | **Mythic set pieces** (the giant, the fire-river) define their own framing under principle 3, as kokpar does; the override contract is the interface. | narrative-director, level-designer, #26 designer | Before any set-piece GDD |
| 9 | **Systems index:** add an upstream edge to #2 for #11 and #12 (it already appears on #3, #10 and #23), and a soft edge for #9. **RESOLVED 2026-12-16** (rows #9, #11, #12 updated). | systems-designer (via `/map-systems`) | Done |
| 10 | **Narrow aspect (5:4):** the draft raises `E_v` (a taller view) rather than letterboxing to 4:3. Confirm against holding `E_v` constant. | creative-director | Before the #33 GDD is approved |
| 11 | **Pillarbox bar treatment** must look like part of the hand-made frame, not a synthetic edge. | #33 and #35 designers, art-director | Before the controls and HUD UX specs |
| 12 | If a **view-effects accessibility option** is ever added, it belongs to #35 and #37 and is reconsidered against Pillar 3. Not at MVP. | accessibility-specialist | Vertical Slice |

**Resolved during this design:** the draft's follow clamp measured the wrong distance (camera to look-ahead target) and was corrected to camera-to-player (2026-12-16); "critically damped" in C5 contradicted the first-order formula and was corrected; the 17.2 m prototype distance was found to be wrong for a narrow field of view and the camera is now parameterized by visible extent (C2); the multiplier clamp is documented as defensive (it never binds with valid data).
