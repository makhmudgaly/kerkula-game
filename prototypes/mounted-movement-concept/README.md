<!-- PROTOTYPE - NOT FOR PRODUCTION -->
<!-- Question: Does mounted movement feel weighty/grounded rather than floaty? -->
<!-- Date: 2026-11-07 -->

# Mounted Movement Concept Prototype

## Hypothesis

If the player rides Kerqula and lines up an eye-shot while hunting on foot or mounted,
movement and aiming will feel grounded and weighty rather than floaty or arcade-light — we'll
know this is true if testers can consistently distinguish a clean eye-shot from a graze by
feel/feedback alone, and describe the horse's turning/stopping as having real momentum, within
a 10–15 minute session.

**This prototype tests only the riskiest slice of that hypothesis: mounted locomotion itself**
(acceleration, turning, stopping). Hunting/aiming is explicitly out of scope — see Cut below.

## How to Run

1. Open this repo as a Godot project (Godot 4.7; this machine has it via Flatpak:
   `flatpak run org.godotengine.Godot --path .`, or open normally from the Godot Project
   Manager if you have it registered elsewhere).
2. In the FileSystem dock, open `prototypes/mounted-movement-concept/main.tscn`.
3. With that scene open and active, press **F6** (Run Current Scene) — or the "Run Current
   Scene" button in the top-right of the editor.
4. Controls:
   - **WASD** or **left stick**: move — the character/horse turns to face whatever direction
	 you press, classic top-down style. The turn itself is still rate-limited by speed, so a
	 full-gallop direction change can't snap instantly — that's the source of the weight now,
	 rather than tank-style steering.
   - **E** or **gamepad A/Cross**: toggle mount / dismount
5. On-screen text in the top-left shows the current mode, speed, and turn rate as you play.

**Camera**: fixed-angle, isometric-ish (Hades/Octopath Traveler style) — it follows the
player's *position* only and never rotates to match facing. This replaced an earlier
rotating 3rd-person chase camera once we confirmed the game is 2.5D, not free-camera 3D.

## What to Do

Try both modes (press E to switch). On foot, movement is near-instant (tight turning, quick
stop) as a baseline contrast. Mounted, try to:
- Accelerate to full gallop, then let go of throttle — does it coast to a stop, or snap to zero?
- Turn sharply at a standstill, then turn at full speed — does the turn radius widen
  noticeably at speed?
- Approach one of the red obstacle boxes at speed and try to steer around it — does avoiding it
  feel like piloting something with mass, or like a free-floating camera?
- Ride up one of the brown ramps — does the slope affect the feel at all?

## Current Status

In progress — awaiting playtest.

## Findings

_To be filled in after playtesting — see Phase 6 of `/prototype`._

## Explicitly Cut From This Build

- Hunting / aiming (a separate mechanic — this prototype isolates locomotion only)
- Mini-games, codex, companion growth stages
- Real animation/rigging (primitive capsule meshes only — blue = on foot, brown = mounted)
- Terrain art, save system, menus, combat
