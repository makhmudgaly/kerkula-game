<!-- PROTOTYPE - NOT FOR PRODUCTION -->
<!-- Question: With a real draw cost (sway) and a target that can flee, does charging feel like a genuine risk/reward trade-off? Does it recover the flattened peak moment from the last session? -->
<!-- Date: 2026-11-07 -->

# Commitment-Cost Concept Prototype

## Hypothesis

A real draw cost (aim sway, growing with hold time) plus a target that flees if you linger too
long aiming at it will make charging feel like a genuine risk/reward trade-off, and should
recover last session's flattened peak moment ("feels nice" → "feels decent").

**Riskiest assumption tested:** the cost feels punishing rather than risky-rewarding — the
opposite failure mode from last session's "too easy, no stakes." Watch for this directly.

## How to Run

1. Open this repo as a Godot project (`flatpak run org.godotengine.Godot --path .`).
2. In the FileSystem dock, open `prototypes/commitment-cost-concept/main.tscn`.
3. Press **F6** (Run Current Scene).
4. Controls: same as last session — **WASD** move, **E** mount/dismount, **mouse** aim,
   **hold left click** to draw and release to fire, **R** reveals the hidden results tally.
   New: **[** and **]** tune the max sway strength live, in real time, no restart needed —
   the current value shows on screen while drawing.

## What's New This Session

- **Real draw cost — sway.** The longer you hold the draw, the more the reticle wobbles. This
  is not just visual: the shot fires from wherever the reticle actually is at the moment you
  release, wobble included. A full charge is now a real gamble against your own aim.
- **A target that can flee.** One of the 5 targets (off to the right, ~20 units out) will
  notice you if you keep a drawn bow aimed at it for about half a second — it flashes
  orange/red — and starts running a short moment later. If you over-draw while aiming at it,
  you can lose the shot entirely.

## What to Do

1. Try the wary target specifically. Draw on it, and notice when it alerts. Does it feel fair
   that lingering too long costs you the shot, or does it feel like it ran before you had a
   real chance?
2. Try a full charge vs. a quick tap on one of the 4 stationary targets. With sway now in play,
   does holding longer actually risk missing, or is the wobble easy to ignore/compensate for?
3. **This is the key question from last session:** does this version have a "best moment" —
   something that felt genuinely satisfying — the way "moving and hitting at the same time"
   did two sessions ago? Or does it still feel flat?
4. Try mounted. Does drawing on the wary target while galloping feel different from on foot?
5. Before pressing **R**, make a rough guess at your own eye/body/miss split — we'll actually
   compare it this time.

## Current Status

In progress — awaiting playtest.

## Findings

_To be filled in after playtesting — see Phase 6 of `/prototype`._

## Explicitly Cut From This Build

- A separate stamina/resource bar — sway is the one new cost mechanic, not two
- Full AI pathing for the flee target — it just moves away in a straight line
- Noise/reveal mechanics, damage/health systems
- Menus, save system, music
