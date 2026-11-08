<!-- PROTOTYPE - NOT FOR PRODUCTION -->
<!-- Question: Does real bow weight (draw/travel/reaction) still feel good without breaking move-and-shoot, on foot and mounted? Does charge-buys-consequence (never accuracy) feel like a real trade-off? -->
<!-- Date: 2026-11-07 -->

# Bow Weight-Pass Concept Prototype

## Hypothesis

Giving the bow real weight (draw time, arrow travel, and a target that reacts to hits) will
still feel weighty and consequential without breaking the confirmed move-and-shoot feel, and a
charge-buys-consequence mechanic will feel like a deliberate trade-off rather than removing
agency.

**Riskiest assumption tested:** draw time breaking the move-and-shoot feel, including while
mounted — per the creative-director's explicit warning that a charge mechanic which roots or
slows the player would destroy the one confirmed-good finding from the earlier prototypes.
Movement is deliberately left unrestricted during draw to test this directly.

## How to Run

1. Open this repo as a Godot project (`flatpak run org.godotengine.Godot --path .`).
2. In the FileSystem dock, open `prototypes/bow-weight-pass-concept/main.tscn`.
3. Press **F6** (Run Current Scene).
4. Controls:
   - **WASD**: move (same controller as `mounted-movement-concept/`)
   - **E** or gamepad A: toggle mount / dismount — try shooting both on foot and mounted
   - **Mouse**: aim — reticle shows where the shot would land if released now
   - **Hold Left Click**: draw the bow (a "Draw: N%" readout appears); **release** to fire.
     A quick tap still fires, just weak and slow. Holding past ~1.2s caps out — no further
     benefit from holding longer.
   - **R**: reveal the hidden results tally — give your own estimate first, same as last time.

## What to Do

1. Try drawing and firing **while moving** — walking, strafing, galloping if mounted. Does
   drawing feel like it costs you control, or can you still move freely?
2. Compare a quick tap-shot to a full-charge shot at the same target. The eye/body/miss
   classification should be identical either way (charge never changes where the arrow is
   "allowed" to land) — what you should notice instead is the arrow's speed and the target's
   reaction (a quick tilt) scaling with how long you drew.
3. Try the far targets again (24–40 units) now that hits produce a visible reaction, not just
   a flash. Does the added reaction make it easier to tell what you hit at range, compared to
   last session's build?
4. Shoot from horseback at a gallop. Does drawing a bow at speed feel like a horse archer, or
   does it feel broken?

## Current Status

In progress — awaiting playtest.

## Findings

_To be filled in after playtesting — see Phase 6 of `/prototype`._

## Explicitly Cut From This Build

- Full damage/health/death system — hit classification only (eye/body/miss)
- AI or multiple creature types — same 5 stationary dummies as last session
- True physical arrow penetration — the "consequence" of a full charge is a bigger visual
  reaction and a faster/flatter shot, not a simulated penetration depth
- Menus, save system, music, mini-games, codex
