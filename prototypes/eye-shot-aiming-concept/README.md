<!-- PROTOTYPE - NOT FOR PRODUCTION -->
<!-- Question: Can players judge depth/precision well enough under the fixed 2.5D camera to land an eye-shot vs. a graze, and tell them apart by feel alone? -->
<!-- Date: 2026-11-07 -->

# Eye-Shot Aiming Concept Prototype

## Hypothesis

If the player aims a bow at a creature under the fixed 2.5D camera, they can reliably land a
precision eye-shot and distinguish it from a graze by feedback alone — we'll know this is true
if testers land eye-shots well above a random-aim baseline within a short session, and can
self-report when a shot was precise vs. sloppy without being told the mechanical result.

**Riskiest assumption tested:** depth judgment along the fixed camera axis — a non-rotating,
elevated camera makes judging exact aim distance/depth harder than a free camera. Five target
dummies are placed at increasing distances (8 to 40 units) specifically to stress this.

## How to Run

1. Open this repo as a Godot project (`flatpak run org.godotengine.Godot --path .`, or your
   normal Godot install).
2. In the FileSystem dock, open `prototypes/eye-shot-aiming-concept/main.tscn`.
3. Press **F6** (Run Current Scene).
4. Controls:
   - **WASD**: move (same on-foot feel already confirmed in the mounted-movement prototype)
   - **Mouse**: aim — a small white reticle shows exactly where your shot would land
   - **Left Click**: shoot (instant hit, no projectile travel time — that's a separate variable,
     deliberately not tested here)
   - **R**: reveal the results tally — **do not press this until you've given your self-report
     estimate.** It shows real eye-shot / graze / miss counts, which would spoil the test if seen
     early.

## What to Do

1. Walk up to each of the 5 target dummies (they're at increasing distances from spawn) and try
   to land a precise shot on the small sphere near the top (the "eye") rather than the larger
   body beneath it.
2. Pay attention to whether you can tell, from the hit flash alone, whether you hit the eye or
   just grazed the body — there's no on-screen label telling you which happened.
3. **Before pressing R**: estimate out loud or to yourself — out of your total shots, how many
   do you think were clean eye-shots vs. grazes vs. misses?
4. Press **R** to reveal the real tally and compare it to your estimate.
5. Try shooting at the farthest target (40 units away) specifically — does aiming get
   noticeably harder as depth increases?

## Current Status

In progress — awaiting playtest.

## Findings

_To be filled in after playtesting — see Phase 6 of `/prototype`._

## Explicitly Cut From This Build

- Projectile arc / travel time (instant hitscan only — this isolates aim precision from timing)
- Bow draw/charge mechanic
- Damage, health, or any combat resolution beyond the hit classification itself
- AI or fleeing creatures — all 5 targets are stationary
- Gamepad aim (mouse is the primary input per `technical-preferences.md`; this is a deliberate
  scope cut, not an oversight)
- On-screen "EYE SHOT" / "GRAZE" callouts during play — would defeat the "feel alone" test
- Mounted movement (already tested in `prototypes/mounted-movement-concept/`)
- Menus, save system, music
