<!-- PROTOTYPE - NOT FOR PRODUCTION -->
<!-- Question: Can a hand-rolled steering AI on the weighty mounted-movement model produce a believable kokpar team contest? -->
<!-- Date: 2026-11-10 -->

# Kokpar Concept Prototype

> **2026-11-10: corrected against the official source.** The user supplied the **World
> Kokpar Association "Rules of the Sport of Kokpar"** (`RULES-OF-THE-SPORT-OF-KOKPAR-1.pdf`,
> repo root). The build is corrected where it was cheap to (team size), and documents the
> real numbers below where it is still simplified (pitch/goal scale, scoring action). It is
> **still not to spec** — see "Known gaps against the real rules" below — because closing
> them changes AI tuning and is outside this prototype's one mechanic (steering AI under
> weighty movement). Findings here are about *AI behaviour on a heavy horse*, not about
> whether the match now plays exactly like real kokpar.

## Hypothesis

A hand-rolled steering AI (chase the loose carcass, pursue the carrier, escort a teammate,
keep apart from the crowd) driving the same validated mounted-movement model produces a
believable team contest. By behaviour: in a headless AI-vs-AI soak both teams score,
possession changes hands regularly, and there are no long stalemates, permanent pile-ups or
stuck riders; and a human can read who has the carcass and what to do, and contribute (grab
or pull it) within a couple of minutes.

**Riskiest assumption:** the weighty horse (slow to turn at speed) breaks simple steering
AI. Tested by running the same team AI in two steering modes: **naive** (seek at full speed)
and **turn-aware** (speed limited to what the turn radius allows, brake, match-speed
arrival).

## How to run

- Playable: open the project, open `prototypes/kokpar-concept/main.tscn`, press **F6**.
  Or: `flatpak run org.godotengine.Godot --path . res://prototypes/kokpar-concept/main.tscn`
- Self-test (rules + horse-model parity + invariants over full AI matches):
  `flatpak run org.godotengine.Godot --headless --path . -s res://prototypes/kokpar-concept/soak.gd -- --selftest`
- Soak (AI vs AI, both steering modes): same command with `-- --soak 30`
  (`--sweep` tries rule tunings, `--trace` prints one match's positions per half second)
- Add `--naive` after `--` to start the playable build with the naive AI.

**Controls:** WASD move (same direction control and braking as the validated horse) · MASH
SPACE (repeated taps, not a hold) near an opponent's carrier to pull · MASH E near your own
team's carrier to brace · N new match · T switch AI naive/turn-aware · V overview camera ·
R behaviour log (press only AFTER the recall questions below).

## Rules in the build (now corrected against the WKA rulebook, still simplified)

2 teams x **4 riders** (matches Article 6.c: "4 riders, 4 horses" on the field). Blue (you)
attacks the right-hand circle, red the left. The carcass (**serke**) starts loose at
midfield; ride over it to pick it up. A carrier is limited to 80% of top speed. To take it,
an opponent rides alongside and holds pull: a lone puller wins in about 1.4 s, each escort
(teammate within 4.5 m of the carrier) adds resistance, and a carrier cannot be re-pulled
for 1 s after changing hands. Carry it into the opposing circle to score; everyone resets.
180 s, most goals wins.

**Pull/brace mash contest (v2 - revised after live feedback twice):**
- **v1** (a marker oscillating across a bar you had to hold SPACE/E to keep inside a zone)
  was rejected live: "not very good... not intuitive, do I need to hold when I see the
  scale, or do I need to press something... right now it just shows white line in between
  zones."
- **v2**, this build: holding does nothing by itself. **Tap SPACE/E repeatedly** - each tap
  adds "mash power" to a visible fill bar, and the power decays if you stop tapping, so you
  have to keep mashing to stay engaged. A second, thinner bar under it shows the real
  tug-of-war progress (`sim.pull_progress`, the same number that decides the outcome).
  Screenshot: `screens/mash-meter.png`.
- Like v1, this only ever changes the HUMAN rider's own contribution (`pull_weight` /
  `brace_bonus` in `kokpar_sim.gd`) - AI riders always use the flat baseline, so the AI-vs-AI
  soak numbers below are unaffected by either version. Verified by two self-test assertions
  (a `pull_weight` of 3.0 transfers faster than the default; a `brace_bonus` of 2.0 can hold
  off a puller that would otherwise win) that didn't need to change between v1 and v2, since
  they test the `kokpar_sim.gd` wiring, not the input scheme built on top of it.

### Known gaps against the real rules (not fixed in this build, flagged on purpose)

- **Pitch and circles are scaled down**, not the real **220 m x 70 m** field with **3 m**
  Mare (goal) circles 90 m from centre (Article 1). This build's 120 m x 60 m pitch and 10 m
  goal circles were tuned for the AI steering comparison; rescaling to spec would require
  re-tuning every AI distance constant (`ESCORT_RADIUS`, chase ranges, etc.), which is a
  real follow-up cost, not a copy-paste fix.
- **Scoring is "carry into the circle," not "place the serke fully inside it."** Article
  10.4: a **salym** is only awarded once the serke is placed *completely inside* the 3 m
  circle; resting on the edge does not count, and the circle is small enough that placing it
  is itself a skill action, not just arrival. This build scores on proximity alone.
- **No Zhekpe-Zhek restart.** Real play has a specific procedure for when nobody can lift
  the serke off the ground within 1 minute (Article 10.1): a 1-on-1 contest in a side circle,
  escalating to a "Doda" format if that also stalls. This build's loose carcass is always
  immediately pickable, so the condition this procedure exists for never arises here.
- **No fouls, cards, or penalty area** (Article 13) - deliberately cut, not a target for this
  prototype.
- **12 riders per roster, 8-12 horses, substitutions** - out of scope; this build has no
  bench.
- **Real match is 2 x 20-minute halves (Article 8)**, not the 180 s used here for fast
  iteration.
- **Passing is not codified as a distinct rule in this document.** The rulebook only
  restricts *how* the serke may be carried (e.g. wrapping it around the saddle pommel is a
  foul) and penalizes certain contact; it never names a "pass to a teammate" action
  separately from a general handoff. From general knowledge of the sport (NOT sourced from
  this PDF), teammates handing the carcass off under pressure is a real, common tactic. When
  asked, the user chose to extend the existing pull/brace mash contest rather than add an
  explicit pass action - a pass is still a plausible follow-up mechanic if a future prototype
  wants to test it specifically.

## Running it with a tester

Designer-only so far. If you can get a second person: ask them, before pressing R, **"who
has the carcass right now, and how would you take it?"**, then reveal the log. The log is
also written to
`~/.var/app/org.godotengine.Godot/data/godot/app_userdata/Qarasu/kokpar_prototype_log.txt`.

## Verified before play

- Self-test: horse acceleration/top speed/brake parity with the mounted-movement controller,
  pickup, lone-puller success, two-escort defence, teammate cannot pull, scoring for both
  teams, own-kazan does not score, determinism, and bounds/speed/carcass invariants over full
  AI matches in both modes. 0 failures.
- Rendered frames (`screens/`) checked by eye.

## Soak data (4v4, 20 matches x 180 s each mode; see `soak-results.txt`)

AI-only, so unaffected by the pull/brace meter added afterward (that only ever changes the
human rider's own contribution). Numbers moved somewhat from the earlier 3v3 run
(more riders -> more contesting) but the pattern is the same.

| | Naive seek | Turn-aware |
|---|---|---|
| Goals per match (both teams) | 8.75 / 9.05 | 3.40 / 3.80 |
| Matches where both teams scored | 20/20 | 18/20 |
| Pulls (contests won) per match | 14.2 | 36.8 |
| Pullers inside pull range while chasing a carrier | **27%** | **57%** |
| Longest loose stretch / pile-up / stuck | 1.8 s / 1.2 s / 0 | 1.8 s / 2.2 s / 0 |
| AI cost, both teams per tick | ~60 us | ~66 us |

**Reading it honestly:** nothing stalled in either mode (no stuck riders, no long pile-ups,
carcass never loose long) even with twice as many riders on the pitch - but see the
CD-PLAYTEST correction below: that result only holds at this prototype's shrunk pitch/goal
scale, not the real 220m x 70m / 3m-circle dimensions, and the real rulebook's Zhekpe-Zhek
restart procedure exists specifically because stalemates DO happen in real kokpar. The weight
does hurt naive steering, but in a different way than predicted: the naive pullers overshoot
and spend only about a quarter of their chase time in contact, so the carrier is rarely
actually contested and scoring runs away - **total goals per match (both teams combined):
~17.8 naive (a goal roughly every 10 s) vs ~7.2 turn-aware (roughly every 25 s)**. (Corrected
2026-11-10 after the CD review - the first version of this README misread the per-team
numbers as a combined range and understated the naive runaway by about 2x.) The turn-aware
team genuinely contests more (2.6x the pulls, 45 possession changes/match - worth checking
against "believable" too: that's one change every 4s, which could read as ping-pong rather
than a grinding scrum). Whether either mode reads clearly to a human, and whether this is
"believable kokpar" rather than "no engine errors," is NOT established by these numbers alone
- that is what the designer playtest is for, and the CD review found that playtest's own
human-half evidence under-read its own log data. AI cost: ~66us average, but **up to 936us
peak** (turn-aware) - the average alone understates the worst case.

## Bugs found (all fixed, worth remembering)

From the soak:
- **Collision drag was per tick, not per second** (0.95 each of 60 ticks): touching riders
  could not accelerate, carriers sat at ~2 m/s for the whole match. Looked like "AI can't
  handle the weight"; was a sim bug. Now 1.0/s of contact.
- **Uncapped avoidance push** from adjacent pullers cancelled the carrier's goal direction,
  so it braked to a stop. Found by tracing a match. Push is now capped at about 44 degrees.

From live play:
- **Marker-in-zone pull/brace meter (v1) was unreadable** - rejected directly: "not very
  good... not intuitive, do I need to hold... or press something... just shows a white
  line." Replaced with a mash-to-fill contest (v2, see above) - confirmed on the next play:
  "mashing feels much clearer now... fight for carcase feel real."
- **The behaviour log panel (R) only covered its own autosized text box**, not the screen -
  the match result screen and the 3D riders behind it stayed visible and readable at the
  same time. Found as the session's one "surprise": "that there [were] multiple views."
  Fixed: the panel is now a full-screen, near-opaque overlay (`screens/log-panel-fixed.png`),
  and the match now **pauses** while it's open, so the log can't go stale relative to a game
  that's still running invisibly behind it.

## Current status

Built, self-tested, soaked, visually checked, and played and debriefed by the designer
(three play passes, two of them driving a live redesign of the pull/brace mechanic). See
`REPORT.md` for the full write-up.

## Findings

**Hypothesis: CONFIRMED** (designer, n=1). The AI-vs-AI soak showed no stalemates, pile-ups
or stuck riders in either steering mode, and the human half - "can a human read who has the
carcass and contribute within a couple of minutes" - held once the pull/brace contest was
redesigned from a marker-in-zone meter (rejected as unreadable) to a mash-to-fill contest
("mashing feels much clearer now... fight for carcase feel real, now I know what I should do
to win the fight").

**Best moment:** the pull/brace contest once mashing was legible.
**Worst moment:** still the controls - specifically, feeling slower than every bot. Checked
against the code: no hard cap difference (human and AI share identical speed/accel/turn
constants); the likely cause is the AI steering with zero hesitation every tick while the
human is reacting, correcting heading, and now also mashing a button, all of which cost real
speed under the (deliberately) weighty turn model. Logged (`human_speed_sum`/`ai_speed_sum`
etc. in `main.gd`) so this is checkable with real numbers next time instead of staying an
inference.
**Surprise:** a UI bug, not a mechanic - the behaviour log panel didn't cover the screen, so
the match-result overlay and the 3D world stayed visible underneath it at the same time.
Fixed (see "Bugs found" above).
**Verdict: PROCEED** - with an explicit, named requirement: a proper scenario-based tutorial
("not only text but something that will explain game mechanics"), not a prototype-level fix
but a production requirement for `/ux-design`.

## Explicitly cut

Art/audio/menus, the real pitch/goal-circle dimensions (team size is now 4v4, matching the
rulebook), fouls and rule variants, roster/substitutions, difficulty levels, physics
carcass, codex hookup, any tutorial. See "Known gaps against the real rules" above for the
full, sourced list.
