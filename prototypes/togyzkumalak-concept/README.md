<!-- PROTOTYPE - NOT FOR PRODUCTION -->
<!-- Question: Can a first-time player learn togyzkumalak from play alone, and what does a plain search AI cost in GDScript? -->
<!-- Date: 2026-11-08 -->

# Togyzkumalak Concept Prototype

> **The rules in this build are STAND-IN rules, written from general knowledge and
> UNVERIFIED.** They must be checked against a native-speaker / federation source before
> anything built from this ships. The in-game rules panel says so too.

## Hypothesis

A first-time player can learn togyzkumalak from play alone — a one-line prompt, an animated
step-by-step sowing, and a plain-language line after every move explaining what happened and
why, with no rules lecture — and finish a game against an AI in around 20 minutes. Shown by
behaviour, not sentiment: invalid-move attempts fall off after the first few turns, rule help
is rarely requested, and they can explain unprompted how a capture works.

Secondary, instrumented: a plain depth-limited search AI is fast enough per move and lands at
beatable-but-not-trivial.

**Riskiest assumption tested:** newcomers stall on the special rules (the capture rule and the
tuzdyq special hole), and the last naive session showed that confusion crowds out everything
else.

## How to Run

1. Open this repo as a Godot project (`flatpak run org.godotengine.Godot --path .`).
2. In the FileSystem dock open `prototypes/togyzkumalak-concept/main.tscn` and press **F6**.
3. Click one of the holes in the **bottom row**. Everything else is on screen.

## Running it with a naive tester

The tester must **never have played togyzkumalak** (many people raised in Kazakhstan already
know it, which would hide the learnability question entirely).

1. Tell them only: "Click a hole on the bottom row to play. Play a full game if you can." Do
   not explain the rules, the goal, the keys, or what is being tested. If they ask what to do,
   say "do whatever makes sense to you."
2. Don't coach, don't point, don't answer rules questions. Watch silently and note, verbatim,
   anything they say or ask.
3. Let them play to the end of a game or stop. **Before anyone presses R**, ask these two
   questions and write down the answers word for word:
   - "Explain how a capture works."
   - "What is the special hole?"
4. Only then press **R** to reveal the behaviour log (R again closes it).
5. The numbers are also written to disk after every event, so nothing depends on copying them
   off the screen:
   `~/.var/app/org.godotengine.Godot/data/godot/app_userdata/Qarasu/togyz_prototype_log.txt`

**Keys:** H rules (counted as a help request) · N new game · R behaviour log · 1 / 2 / 3
opponent strength Easy / Medium / Hard (search depth 1 / 3 / 5; default Medium). The strength
keys are not shown on screen, on purpose: a naive tester should get the default.

## What the build does

- 2D board. The animated sowing shows the moving stone one hole at a time (blue), the picked-up
  hole (amber) and the final hole (orange) with its count *before* anything is captured, so a
  player can see why the outcome follows. A captured hole turns green; emptied holes go dark.
- A persistent one-line prompt says whose turn it is and what to click. This is deliberate:
  the last naive session was dominated by "what am I supposed to do", which is a separate
  problem from the one being tested here.
- After every move, a plain-language explanation of what happened and why, for both players.
- Invalid clicks (an empty hole, the opponent's row, the opponent's tuzdyq) are rejected with a
  one-line reason and logged by kind and turn.
- Hidden behaviour log: invalid attempts split into the first 5 turns vs later, decision time
  first-5 vs later, rules-panel opens and seconds open, outcomes caused, AI ms and nodes per
  move, and results.

## Fixes made after the first live look (before any tester saw the build)

- **Animation sequencing, caught live and real:** the pick phase showed the origin hole drop
  to 0, then jump back to 1 as the first sown stone "landed" — correct per the engine, but it
  read as a bug, not a sequence. Fixed: the pick phase now shows the returned stone (1)
  immediately, and the animation only steps through the *remaining* n-1 stones. Confirmed by
  re-running the self-test (still 0 failures, including a per-move assertion added
  specifically to check this rule after all ~53,000 moves in the random-playout tests, not
  just the one hand-worked opening) and by re-rendering and looking at the frames.
- **Pacing and turn clarity:** slowed the sowing/pick/AI-think timings and made whose turn it
  is color-coded (green "YOUR TURN" / orange "OPPONENT'S TURN"), not just small text, after it
  was hard to track which player was acting.

## What was verified before any tester saw it

- **Engine rules**, by headless self-test (`-- --selftest`): a hand-worked opening (hole 9 sows
  9 stones, ends on 10, captures 10), single-stone sowing, even/odd capture, tuzdyq creation,
  stones falling into a tuzdyq from either player, the three tuzdyq restrictions, and end-of-game
  banking. 300 random games all terminated, conserved all 162 stones every move, and exercised
  captures, tuzdyq creation and tuzdyq drops (~6,600 captures, ~560 tuzdyqs, ~5,000 tuz drops).
  This verifies the code matches the *stand-in* rules as written. It cannot verify that the
  stand-in rules match real togyzkumalak.
- **UI flow**, by the same self-test: full games at two strengths through the real click
  handlers, the displayed board matching the engine after every turn, invalid-click logging.
- **Layout, by eye**, from rendered frames in `screens/` (`--demo` mode). The first render found
  four real problems, all fixed before this README: highlights tinted only the number text
  (the sowing path was nearly invisible); the rules and log panels were see-through, so the
  rules text collided with the board; the kazan and message text ran edge to edge; and the
  board jumped upward when a second message appeared.

## First AI-cost data (GDScript, plain search, no move ordering)

| Opponent | Search depth | Per move (opening / midgame) | Nodes |
|---|---|---|---|
| Easy | 1 | ~0.1 ms | ~9 |
| Medium | 3 | ~3 ms | ~360-460 |
| Hard | 5 | ~76-99 ms | ~10,800-15,500 |

A depth-3 search beat a random mover in 10 of 10 games. **What this does and does not say:** the
*plain* search is cheap in GDScript, which is evidence against the technical-director's "1-3
months" estimate *for the search itself*. It says nothing about the real cost: writing an
evaluation function that plays well, tuning difficulty so it feels fair, matching the real
rules exactly, and testing against strong human play. Treat it as one data point, not a
revised estimate.

## Current Status

Built, self-tested and visually checked. **Awaiting the naive playtest and the designer pass.**

## Findings

_To be filled in after playtesting — see Phase 6 of `/prototype`._

## Explicitly Cut From This Build

- The 3D camp, the "beating the shepherds' elder" framing, and any codex hookup
- Stone art, audio, move-hint highlighting, undo, save, and a tutorial mode
- Verified rules (see the notice at the top)
