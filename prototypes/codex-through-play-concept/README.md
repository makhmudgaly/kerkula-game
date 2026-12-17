<!-- PROTOTYPE - NOT FOR PRODUCTION -->
<!-- Question: Do in-fiction codex unlocks read as earned rather than as tooltips, shown by behaviour (listen vs skip, recall, review-vs-lookup)? -->
<!-- Date: 2026-11-08 -->

# Codex-Through-Play Concept Prototype

## Hypothesis

If codex entries unlock only through in-fiction acts (hearing a storyteller, meeting a
creature, picking up an object) and arrive as a moment in the world rather than a pop-up, the
player will treat the knowledge as earned rather than handed over — shown by behaviour, not
just sentiment: they stay for the storyteller instead of skipping, can recall an entry and
where they got it without opening the codex, and open the codex to review rather than to find
out what they just unlocked.

**Riskiest assumption tested:** in-fiction delivery gets skipped like a tooltip. This is the
whole bet of Pillar 4 ("myth you earn, and earn true") — if the in-world version is dismissed
as fast as a pop-up, the pillar's central claim fails.

## How to Run

1. Open this repo as a Godot project (`flatpak run org.godotengine.Godot --path .`).
2. In the FileSystem dock, open `prototypes/codex-through-play-concept/main.tscn`.
3. Press **F6** (Run Current Scene).
4. Controls: **WASD** move, **F** interact, **Tab** open/close the codex, **Esc** skip a
   dialogue. **R** reveals the behaviour log — **do not press it until the recall check is done.**

## Running it with a naive tester (the biggest evidence upgrade)

Every earlier session was tested by the designer alone, who knows the hypothesis. This one
should be handed to someone who does not.

1. Tell them only: "WASD to move, F to interact, Tab opens a menu. Play for about ten minutes,
   do whatever you like." Do not mention the codex, the storyteller, or what is being tested.
2. Don't coach, don't point, don't answer questions about what to do. Watch silently.
3. When they stop, **before they open the codex or anyone presses R**, ask: "What did you
   learn, and where did you learn it?" Write down their answer verbatim.
4. Ask the same of the designer afterward, and record that as a separate (non-naive) result.
5. The behaviour log is written automatically to
   `~/.var/app/org.godotengine.Godot/data/godot/app_userdata/Qarasu/codex_prototype_log.txt`
   after every event, so the numbers never depend on anyone copying them off the screen.

## What's in the Scene

A small camp. Walk around; nothing is signposted.

- A **storyteller** by the fire. Their lines advance on a timer proportional to length; F
  advances early, Esc skips, and walking away abandons the conversation. Skipping or leaving
  forfeits any entry attached to a line you never saw, but you can come back and resume.
- A **golden slipper** on the ground (object route).
- Two **creatures** reached by walking up to them — a matched pair, deliberately:
  the **wolf** (far from camp) reacts to you with a line of in-world narration, and the
  **kulan** delivers its entry as a plain corner pop-up. Same information, different delivery:
  the pop-up is the tooltip baseline. A single pair is anecdotal, not statistical.
- **Six placeholder entries**, with text drawn only from `Codex.md` and the source-text notes.
  Real-world notes are intentionally not written — each shows "pending review", because they
  need a folklorist / native-speaker review and a source line, per the codex review checklist.

## Exploratory: the witness beat

Once the player has met the wolf and finished the first conversation, returning to the
storyteller triggers an acknowledgment ("You met the grey wolf...") and unlocks one deeper
entry. This is **exploratory only** and is *not* evidence for Pillar 2: the tester may know the
hypothesis, the absence is short, and the stake is a stand-in creature rather than something
the player has been given reason to care about. It is logged separately.

## Things worth reporting

- **Font coverage:** the entries use Kazakh Cyrillic (қ, ұ, ү, ө, і...). If any glyph shows as
  a box or blank, report it — the technical-director's review flagged font coverage as a
  blocking decision to make before any UI is built, and this is a free check.
- The small `*` beside "Codex [Tab]" is the only signal that something was added to the codex
  for the in-fiction unlocks. Does it feel like a quiet affordance, or like a notification?
- Whether anything felt like a tooltip, and whether anything felt like being told something
  rather than finding it out.

## Current Status

One naive playtest done; a bug it surfaced is fixed. Designer playtest and recall check still
needed.

## Findings (so far)

- **Two bugs found and fixed, both the same root cause** (state committed on a line
  *appearing*, not on it *finishing*):
  1. An entry unlocked the instant its line started showing, so walking away or skipping
     mid-line still "earned" it.
  2. Walking away mid-line and returning later skipped straight to the *next* line instead of
     replaying the one left unfinished.
  Both now commit only when a line is actually heard out or the player chooses to advance,
  never on skip or walk-away. Both covered by self-test regression checks.
- Naive tester (first pass, pre-fix) found the blind, unexplained grey-box presentation
  genuinely confusing (expected — no onboarding was given on purpose) and could not revisit a
  dialogue line once past it — likely largely explained by the second bug above.
- Second pass (post-fix) surfaced further, distinct findings:
  - No sense of what to do at the start, and nothing signals what to do after a beat
    completes — a real onboarding/guidance gap, but one that applies to the whole game's UX,
    not to codex delivery specifically. **Recommendation for `/ux-design`, not this
    prototype**: some persistent on-screen indication of the current objective.
  - **Fixed live**: the wolf's in-fiction narration text was too small to read at the fixed
    camera's distance — a real bug, not a design question, and a confound worth catching
    because it is literally half of this prototype's core A/B comparison (wolf in-fiction vs.
    kulan toast). Font size and world scale increased.
- Placeholder dialogue/entry wording read as confusing and "too difficult for a novice",
  independent of translation — flagged for the writer role, out of scope for this prototype.
- Designer: interaction-to-codex capture read as working well; Kazakh Cyrillic rendered
  correctly (no missing-glyph boxes).

## Explicitly Cut From This Build

- The mini-game unlock route (national games are a separate, untested pillar)
- The other ~34 codex entries; illustrations; links between entries
- Any Kazakh or Russian text beyond names and the opening formula already in `Codex.md`
- Real-world notes (placeholder only), audio (the "küi" is described, not played), combat,
  mounted movement, save/load
