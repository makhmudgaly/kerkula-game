<!-- PROTOTYPE - NOT FOR PRODUCTION -->
<!-- Question: Does an authored (not simulated) before/after world change, discovered unprompted on return, feel like "the land remembers me"? -->
<!-- Date: 2026-11-08 -->

# World-State Persistence Concept Prototype

## Hypothesis

If the player makes a specific, discrete change in a hub (clearing an obstacle) and later
returns to that same hub, an authored before/after state change (not a continuous simulation)
will feel like "the land remembers me" — we'll know this is true if the tester notices the
change unprompted on return and connects it to their own action, not just "different scenery."

**Riskiest assumption tested:** whether this cheap, authored approach is actually enough, or
reads as too thin to feel like real memory. Pillar 2 ("the land remembers your passage,
authored not simulated") was deliberately resolved this way to control scope — this prototype
tests whether that bet pays off.

## How to Run

1. Open this repo as a Godot project (`flatpak run org.godotengine.Godot --path .`).
2. In the FileSystem dock, open `prototypes/world-state-persistence-concept/main.tscn`.
3. Press **F6** (Run Current Scene).
4. Controls: **WASD** to move, **F** to interact when a prompt appears on screen.

## What to Do

1. Walk forward from spawn. You'll hit a fallen log blocking a narrow corridor — press **F**
   when prompted to clear it.
2. Walk through the now-open corridor, past the glowing marker beyond it, and keep going.
3. Continue down the path until you find a bush — press **F** to pick berries. This is just an
   unrelated task to create a genuine break before you go back.
4. **Now walk all the way back** to where the log was.
5. Notice what's there (or isn't). Did you expect it to still be cleared? Does seeing it feel
   like anything, or does it just look like normal scenery?

There is no on-screen flag or counter telling you the log is "still cleared" — the only
evidence is what you actually see when you get there.

## Current Status

In progress — awaiting playtest.

## Findings

_To be filled in after playtesting — see Phase 6 of `/prototype`._

## Explicitly Cut From This Build

- Multiple persistent flags or a general world-state system — one change, tested in isolation
- Real act/day-night transitions or any sense of elapsed narrative time
- Save/load across sessions — persistence here only needs to survive within one play session
- Dialogue, NPCs, a codex UI, combat, mounted movement, mini-games
