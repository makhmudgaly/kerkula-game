<!-- PROTOTYPE - NOT FOR PRODUCTION -->
<!-- Question: Can a first-time player learn togyzkumalak from play alone, and what does a plain search AI cost in GDScript? -->
<!-- Date: 2026-11-09 -->

# Concept Prototype Report: Togyzkumalak

> **The rules in this build are STAND-IN rules, written from general knowledge and
> UNVERIFIED.** They must be checked against a native-speaker / federation source before
> anything built from this ships. This applies to every finding below — the game logic was
> validated against the stand-in rules as written, not against real togyzkumalak.

> **Date note:** the session crossed midnight; implementation and the first fixes happened on
> 2026-11-08, the real playtest and debrief on 2026-11-09.

---

## Hypothesis

A first-time player can learn togyzkumalak from play alone — a one-line prompt, an animated
step-by-step sowing, and a plain-language line after every move explaining what happened and
why, with no rules lecture — and finish a game against an AI in around 20 minutes. Shown by
behaviour, not sentiment: invalid-move attempts fall off after the first few turns, rule help
is rarely requested, and they can explain unprompted how a capture works.

Secondary, instrumented: a plain depth-limited search AI is fast enough per move and lands at
beatable-but-not-trivial.

---

## Riskiest Assumption Tested

Newcomers stall on the special rules (the capture rule and the tuzdyq special hole), and the
last naive session (codex-through-play) showed confusion crowds out everything else.

---

## Approach

A 2D board (Godot Controls), separate from the game's 3D camp — the pure game logic lives in
its own script (`togyz_state.gd`) with no node dependencies, so it could be tested standalone.
Sowing animates one hole at a time; a persistent colour-coded prompt says whose turn it is;
a plain-language line follows every move explaining the outcome and why; a `?`-style rules
panel (H) is available but not pushed; a hidden behaviour log writes to disk after every event.
A separate AI script runs plain depth-limited negamax with alpha-beta (no move ordering, no
opening book, no transposition table) at three difficulty levels.

**Path chosen:** Engine
**Reason for path:** two of the things being measured — the AI's real per-move cost in the
shipping language, and whether in-game visual teaching actually works — needed the real thing,
not a browser mockup or a paper rules document.

**Pre-tester verification:**
- Engine correctness: a headless self-test (`-- --selftest`) ran a hand-worked opening, every
  special-case rule (single-stone sowing, even/odd capture, tuzdyq creation, tuzdyq drops from
  either player, all three tuzdyq restrictions, end-of-game banking), and 300 random games —
  all terminated, all conserved exactly 162 stones on every move, and collectively exercised
  ~6,600 captures, ~560 tuzdyqs and ~5,000 tuz drops.
- UI correctness: the same self-test played full games through the actual click handlers at
  two difficulty levels and checked the displayed board matched the engine after every turn.
- Layout, by eye: rendered the UI to PNG frames (`--demo` mode, `--write-movie`) and looked at
  them before any tester did. Found and fixed 4 real problems (highlight contrast, see-through
  panels, text running edge-to-edge, the board shifting when a message grew).

**Shortcuts taken (intentional):** no 3D camp or "beating the shepherds' elder" framing, no
codex hookup, no stone art (numbers only), no audio, no move-hint highlighting, no undo, no
save, no tutorial mode.

---

## Result

**Two real bugs found live by the user, both fixed, both re-verified before the actual
playtest:**
1. The pick-phase animation showed the origin hole drop to 0, then jump to 1, before
   distributing the rest — correct per the engine (confirmed by adding a per-move assertion
   checked after all ~53,000 moves across the random-playout tests, not just the hand-worked
   opening), but it read as a bug, not a sequence. Fixed: the pick phase now shows the
   returned stone (1) immediately, and only animates the remaining n-1 stones.
2. Turn ownership and pacing were hard to track. Fixed: slowed the timings and added explicit,
   colour-coded "YOUR TURN" (green) / "OPPONENT'S TURN" (orange) text.

**The naive playtest (someone who has never played togyzkumalak), instrumented:** 13 human
turns before the session ended, **zero invalid-move attempts the entire time**, **zero
rules-panel opens**, and decision time fell from a 10.5s average in the first 5 turns to a 4.0s
average afterward. The player personally caused 5 captures and 1 tuzdyq — not just stumbling
into the basics.

**Recall check (asked before the log was revealed), both correct in the player's own words:**
- Capture: "stone needs to land on opponent side and number needs to be even."
- Tuzdyq: "Tuzdyk is when last stone land on spot with 2 stone" — equivalent to and consistent
  with the actual rule (a hole already holding 2 becomes 3 when the last stone lands there),
  and clearly distinct from their capture answer, with no cross-contamination between the two
  special rules.

**Best moment:** capturing — consistent with the 5 self-caused captures in the log.

**A real, separate finding — session length:** the player explicitly attributed this to
calculation load ("since you need to calculate to find good moves"), not to raw turn count or
individual-move pacing, which they confirmed felt fine once slowed down ("animations are a bit
fast, but it can be fixed in the final game" — deferred to production, not re-tuned further
here). The session ran 176 seconds / 13 human turns and was not finished; full random-playout
games averaged 178 total moves, so a real, carefully-played game against this AI would likely
run well past the ~20-minute target in the original hypothesis for a less decisive player.

---

## Metrics

| Metric | Value |
|--------|-------|
| Path used | Engine (Godot 4.7, GDScript) |
| Iterations to playable | 1 build + 2 live bug fixes (both with regression/assertion coverage) |
| Prototype duration | Single session (crossed midnight: build + fixes 2026-11-08, playtest + debrief 2026-11-09) |
| Playtesters | 1 naive external (first-time player, confirmed never played before), self-report from the designer |
| Instrumented behaviour | 0/13 turns invalid, 0 rules-panel opens, decision time 10.5s → 4.0s, 5 captures + 1 tuzdyq self-caused |
| AI cost (GDScript, plain search) | Depth 1: ~0.1 ms/~9 nodes. Depth 3: ~3 ms/~360-460 nodes. Depth 5: ~76-100 ms/~10,800-15,500 nodes. Depth-3 beat a random mover 10/10 games. |
| Hypothesis verdict | CONFIRMED (directionally, n=1) on learnability — both named behavioural signals (declining invalid attempts, no rule-help pressure) held, plus unprompted correct recall of both special rules. The ~20-minute completion-time assumption is NOT confirmed — session length is a separate, real concern. |

---

## Recommendation: PROCEED

The core hypothesis holds on the evidence that matters most: a first-time player, given no
rules explanation, played validly from the first click, never needed the rules panel, got
faster as they went, and could correctly explain both special rules afterward in their own
words. The AI's raw search cost in GDScript is cheap even unoptimized.

### Creative-director review (CD-PLAYTEST): CONCERNS

The creative-director reviewed this report and returned **CONCERNS**, opening with: this is
"the best evidence any of the six prototypes has produced for the cultural-transmission side of
the game." Four gaps, two of them pillar-level:

1. **The "earn true" half of Pillar 4 isn't tested, and the learnability result depends on it.**
   The rules are labelled UNVERIFIED stand-ins. If they're missing real constraints the
   standard game has, the player learned a simplified version, not real togyzkumalak's
   learnability. *(Note: this build's stand-in rules do already implement all three tuzdyq
   restrictions — not the opponent's 9th hole, one per player, can't mirror the opponent's
   tuzdyq hole number — verified by self-test. They are still unverified against a real
   source, which is the director's actual requirement regardless.)* **Required: verify the
   rules against a native-speaker or federation source before the next playtest, not before
   ship, then rerun the learnability test on the verified rules.**
2. **Shortening the game via fewer stones is an identity decision, not a tuning knob —
   rejected.** "Togyzkumalak" means "nine stones"; a fewer-stones version stops being the game
   the Codex entry describes and generalizes a named Kazakh element. **Ruling: the 9×9
   structure is protected.** Solve length around the game instead — an early-finish/mercy rule
   (81+ already triggers a win; end the moment it's decided) or a "play the elder to a lead"
   framing, not a changed stone count.
3. **Nobody has finished a game, so "game won" — the actual unlock condition and half the core
   fantasy — hasn't been experienced.** The session ended unfinished at 176s/13 turns.
   **Required: play at least one complete game against the AI in the next session.**
4. **Pillar-drift risk in this report's own plan.** The original "If Proceeding" section
   proposed replacing the detailed per-move explanation with sparse chess.com-style NPC
   remarks. That detailed explanation is literally half of what this session proved produces
   learnability. **Ruling: the plain "here's what happened and why" explanation must stay
   available by default** (at least for a player's first games) — NPC remarks may add flavor
   on top, not replace it. This is now a requirement for `/ux-design`, not a preference.

**User's decision: apply all four corrections.** Carried forward into "If Proceeding" below.

---

## If Proceeding

- **Core finding for `/design-system`:** visual, step-by-step in-world teaching (animated
  sowing + plain-language per-move explanation + a non-intrusive rules panel) is sufficient for
  a first-time player to learn togyzkumalak's core and special rules without a tutorial lecture.
- **Open question, not answered by this session:** whether the AI's actual *difficulty* lands
  right — the user explicitly flagged this needs more testing. Depth-3 beating a random mover
  10/10 only shows it beats a random mover, not that it's calibrated as a fair camp-game
  opponent.
- **Real scope question for production — corrected per the creative-director's ruling.**
  Game length (~178 moves average in random play) is real, but **the fix is NOT a shorter
  stone count** — "togyzkumalak" (nine stones) is a protected, named cultural element, not a
  tuning knob. Solve it around the game instead: an early-finish/mercy rule (81+ already wins —
  end the moment the outcome is decided) or a "play the elder to a lead" framing.
- **Required for `/ux-design` and `/art-bible`, not built here:**
  - A step-by-step tutorial mode for first contact in the real game, **offered as opt-in
    alongside** the no-lecture play-to-learn approach this prototype validated — not a
    replacement for it.
  - Show both kumalak (stone) art and the numeric count — this prototype used numbers only, by
    design, but the user specifically wants both in the final version, consistent with modern
    digital togyzkumalak games.
  - **Corrected per the creative-director's review:** sparse, chess.com-style NPC remarks on
    notable events (a big capture, a tuzdyq, a clear lead or deficit) may be ADDED as flavor,
    but the detailed plain-language per-move explanation must **stay available by default**,
    at least for a player's first games — it is literally half of what this session proved
    produces learnability, and removing it would quietly turn "learn from play" back into
    "learn from a lecture."
- **Process recommendation:** the self-test approach (engine correctness + full-game UI flow +
  a visual check from rendered frames, all headless) worked well and should become a real
  automated test suite wired into CI once this system is built for production — a
  `/test-setup` candidate, not just a prototype habit.
- **Required before the NEXT playtest, not just before ship** (per the creative-director's
  review — this is a correction from the original report, which treated it as a shipping
  task): the stand-in rules need a native-speaker / federation source check. This build's
  tuzdyq restrictions already match what's likely correct (not the opponent's 9th hole, one
  per player, can't mirror the opponent's tuzdyq hole number), but nothing here has actually
  verified that against a real source — only that the game as specified is internally
  consistent and learnable.

**Next steps:**
1. Verify the stand-in rules against a native-speaker / federation source
2. `/prototype a completed togyzkumalak game with an early-finish/mercy rule` — play at least
   one full game to completion (required per the creative-director's review; "game won" is
   untested), and rerun the learnability test on the verified rules from step 1
3. `/design-review design/gdd/game-concept.md`
4. `/gate-check`
5. `/map-systems`
6. `/design-system` — for togyzkumalak specifically, carrying forward: visual teaching over a
   lecture as the validated approach (per-move explanation stays available by default), the
   protected 9×9 stone count with length solved via an early-finish/mercy rule, the
   AI-difficulty open question, and the tutorial/art requirements above
7. The remaining national games (asyk atu, kokpar, baige) are still untested, lower priority
   now that one has real evidence

---

## Lessons Learned

- **What assumptions were broken by actually building this?** The ~20-minute completion
  estimate in the original hypothesis was not examined closely enough before building — full
  games run long (~178 moves on average), and that was knowable from the random-playout data
  before any human ever played, not just from the live session.
- **What surprised us that didn't show up in the brainstorm?** That the user attributed game
  length specifically to calculation load, not pacing — a cognitive-effort finding, not a
  presentation one. That distinction changes the fix (scope/rules, not animation speed).
- **What would we test differently next time?** Instrument an explicit "time to first correct
  unprompted capture/tuzdyq" moment in the log, not just aggregate decision time — it would
  pin down exactly when understanding clicked, rather than inferring it from a declining
  average.

---

> *Prototype code location: `prototypes/togyzkumalak-concept/`*
> *This code is throwaway. Never refactored into production.*
