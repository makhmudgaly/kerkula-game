<!-- PROTOTYPE - NOT FOR PRODUCTION -->
<!-- Question: Do in-fiction codex unlocks read as earned rather than as tooltips, shown by behaviour (listen vs skip, recall, review-vs-lookup)? -->
<!-- Date: 2026-11-08 -->

# Concept Prototype Report: Codex-Through-Play

> **Date**: 2026-11-08
> **Prototype Path**: Engine (Godot 4.7, GDScript)
> **Concept File**: design/gdd/game-concept.md

---

## Hypothesis

If codex entries unlock only through in-fiction acts (hearing a storyteller, meeting a
creature, picking up an object) and arrive as a moment in the world rather than a pop-up, the
player will treat the knowledge as earned rather than handed over — shown by behaviour, not
just sentiment: they stay for the storyteller instead of skipping, can recall an entry and
where they got it without opening the codex, and open the codex to review rather than to find
out what they just unlocked.

---

## Riskiest Assumption Tested

In-fiction delivery gets skipped like a tooltip — the whole bet of Pillar 4 ("myth you earn,
and earn true"). Also carried forward from the previous session's creative-director review:
whether a "witness" mechanism (the world reacting to the player) is what actually produces an
earned feeling, since this is the first prototype to test a delivery route built on exactly
that (a creature noticing and fleeing) against a plain pop-up baseline.

---

## Approach

A small camp area, on-foot-only movement, the same fixed 2.5D camera as every prior session.
Six placeholder entries, text drawn only from `Codex.md` and the source-text notes (real-world
notes deliberately left as "pending review" — they need a folklorist / native-speaker pass).
Three unlock routes: a storyteller conversation (two entries, auto-advancing on a reading-time
timer, F to advance early, Esc to skip), an object pickup (the golden slipper), and a matched
encounter pair — the **wolf** delivers its entry in-fiction (it notices the player, pauses,
flees, with one line of narration) while the **kulan** delivers the same kind of entry as a
plain corner pop-up, the tooltip baseline. An exploratory "witness" beat: returning to the
storyteller after meeting the wolf triggers an acknowledgment and one deeper entry — not
evidence for Pillar 2 on its own (short absence, tester not naive to the build), logged
separately.

A hidden behaviour log (listened/skipped/walked-away counts, dwell time vs. expected reading
time, codex open timing and frequency) writes to disk after every event, read directly from
file rather than relied on from the screen.

**Path chosen:** Engine
**Reason for path:** whether in-world delivery reads as earned depends on real pacing,
presentation and traversal, which paper or a logic-only HTML sim can't test.

**Shortcuts taken (intentional):** no mini-game unlock route, no other entries beyond the six,
no illustrations or entry links, no audio, no combat, no mounted movement, no save.

**Mid-session fixes (two real bugs, both found by playtesting, both the same root cause —
state committed on a line *appearing*, not on it *finishing*):**
1. An entry unlocked the instant its dialogue line started showing, so walking away or
   skipping mid-line still "earned" it.
2. Walking away mid-line and returning later skipped straight to the *next* line instead of
   replaying the one left unfinished.

Both fixed to commit only when a line is actually heard out or the player chooses to advance,
never on skip or walk-away. Both covered by self-test regression assertions (`--selftest`).

**Also fixed live:** the wolf's in-fiction narration text was too small to read at the fixed
camera's distance/angle — a legibility bug, and a real confound, since it is literally half of
the prototype's core A/B comparison.

---

## Result

**Two playtests, same naive tester, before and after the bug fixes.**

**First pass (pre-fix):** found the blind, unexplained grey-box genuinely confusing (expected —
no onboarding was given on purpose) and reported being unable to revisit a dialogue line once
past it — almost certainly the second bug above, not a design finding.

**Second pass (post-fix), new findings, distinct from the bugs:**
- No sense of what to do at the start, and nothing signals the next objective after a beat
  completes.
- The wolf's narration text was too small to read (fixed live, see above).
- Placeholder dialogue/entry wording read as confusing and "too difficult for a novice",
  independent of translation.

**On the hypothesis itself: directionally supported (n=1, self-report)** — corrected from an
earlier CONFIRMED, per the creative-director's review below. "Confirmed, the wolf felt more
earned than the kulan popup." Asked what specifically made it feel earned: **"it was running
away from me"** — the creature's *behavior*, not the narration text. This is the key finding of
the session: the earned feeling tracked the world *reacting* to the player (the "witness"
mechanism), not the act of reading in-world text per se. It directly connects to the previous
session's creative-director finding that "the world has to bear witness" for a change to
register as more than ordinary game state — the same mechanism that was found
necessary-but-missing for Pillar 2 appears to be a shared mechanism behind Pillar 4's "earned"
feeling too, pending the isolation test named below.

**Witness-beat outcome, reported (not just logged):** the exploratory storyteller-acknowledgment
beat completed in the instrumented session — the log records "wolf met yes, witness conversation
heard." This is still not evidence for Pillar 2 on its own (short absence, non-naive tester by
that point), but it is evidence the beat itself is implementable and reachable in one play
session.

**Surprise:** the degree of confusion a true onboarding gap caused the naive tester, more than
anything about the delivery mechanism itself.

**Designer's own pass:** interaction-to-codex capture read as working well; Kazakh Cyrillic
(қ, ұ, ү, ө, і and others) rendered correctly, no missing-glyph boxes — closes the font-coverage
risk check for this text sample.

---

## Metrics

| Metric | Value |
|--------|-------|
| Path used | Engine (Godot 4.7, GDScript) |
| Iterations to playable | 1 build + 2 bug fixes (with regression coverage) + 1 legibility fix, across 2 naive playtests + 1 designer pass |
| Prototype duration | Single session (two testing rounds) |
| Playtesters | 1 naive external (two passes, pre- and post-fix), 1 internal (designer) |
| Feel assessment | In-fiction delivery (wolf) read as more earned than a pop-up (kulan) — attributed specifically to the creature's reactive behavior, not the narration text |
| Hypothesis verdict | DIRECTIONALLY SUPPORTED (n=1, self-report) — corrected from an initial CONFIRMED per CD-PLAYTEST review; onboarding/guidance and writing quality are separate, real gaps, not part of this hypothesis |
| Instrumented data (first, bug-affected session) | 6/6 entries unlocked (5 in-fiction, 1 toast); 16 dialogue lines shown — 10 listened, 5 advanced early, 0 skipped, 1 walked away; codex opened twice, first open 51s after the first unlock with 3/6 already unlocked, second open 193s after the last unlock — consistent with "review", not "lookup," on both opens |

---

## Recommendation: PROCEED

The core hypothesis is directionally supported, and with a sharper hypothesis than originally
framed: the earned feeling tracked the world *reacting* to the player, not merely text being
delivered in-world instead of in a pop-up. Onboarding/guidance and writing quality are real,
separate problems — explicitly not blockers to this recommendation, per the user's verdict
("we need to make sure that UI/UX is good when we work on this fully").

### Creative-director review (CD-PLAYTEST): CONCERNS

The creative-director reviewed this report and returned **CONCERNS**, supportive of PROCEED
but correcting three overclaims and flagging a real drift risk:

1. **The verdict overclaimed.** The hypothesis named specific behaviors (recall without opening
   the codex; opening the codex to review rather than to discover) — only sentiment was
   actually measured against those. Corrected above to "directionally supported (n=1,
   self-report)."
2. **The A/B comparison has real confounds**, not yet isolated: reactivity, delivery route
   (in-fiction vs. pop-up), the specific creature, and (in the first pass) a legibility bug.
   "Reactivity is the variable" is a strong hypothesis, not yet a finding. **Required before
   committing to a shared reactive-world infrastructure across Pillars 2 and 4:** an isolation
   test — a creature that delivers its entry in-fiction but does **not** react — with a fresh
   naive tester and an explicit end-of-session recall probe (name the entry, name where it came
   from, before the codex is opened).
3. **Real drift risk — do not demote the storyteller.** The original "If Proceeding" section
   called static storyteller lines "a weaker version of the same effect." Read literally, that
   pushes design toward animal-reaction unlocks and away from the camp-fire storyteller, who is
   core to the folk-epic identity and to Pillar 5 ("the ordinary never leaves"). **Hard
   constraint for `/design-system`: an oral-tradition source may never be designed as a lesser
   unlock route — it gets its own witness behavior** (remembering what the player did, asking
   about it, changing the telling), not a demotion relative to creature encounters.
4. **Also flagged: don't let every earned moment become "creature flees."** Two prototypes in a
   row landed on fear/flight as the reactive stimulus. If every witness moment is a frightened
   animal, the land reads as hostile rather than remembering, and Pillar 4's emotional range
   narrows. **The next test should include at least one non-flight reaction** (respect,
   recognition, approach) — fitting for a horse-raising fantasy, not only a hunting one.
5. **Text legibility at the fixed camera's distance needs a stated minimum** before any further
   feel test — it already invalidated half of one A/B comparison in this session.

**User's decision: apply all five corrections.** Verdict softened above; witness-beat outcome
reported above; the three constraints (isolation test before shared infrastructure, a
non-flight reaction in the next test, storyteller-gets-its-own-witness-behavior for
`/design-system`) are carried forward in "If Proceeding" below.

---

## If Proceeding

- **Working hypothesis to carry into `/design-system`, not yet a confirmed finding:** codex
  unlocks built on a *reactive* world moment may read as more earned than unlocks built on
  static narration alone, even when the static version is still in-world rather than a pop-up.
  **Required before promoting this to shared infrastructure:** the isolation test named above
  (an in-fiction creature that does not react, fresh naive tester, explicit recall probe).
- **Hard constraint for `/design-system`: the storyteller gets its own witness behavior, never
  a lesser role.** Per the creative-director's review, do not read this session's finding as
  "animal reactions beat the storyteller" — that would be real drift away from Pillar 5 ("the
  ordinary never leaves") and the folk-epic identity. The fix is to give the storyteller a
  witness behavior of its own (remembering what the player did, asking about it, changing the
  telling), not to route more unlocks toward creature encounters.
- **Required for the next prototype in this area: a non-flight reaction.** Two prototypes in a
  row have landed on fear/flight as the reactive stimulus (this wolf, the previous session's
  wary target). A horse-raising, myth-earning game needs witness moments built on respect or
  recognition too, not only fear — test one before locking in "reactive world" as a pattern.
- **Direct link to the Pillar 2 finding from the previous session, as a working hypothesis:**
  "witness" (the world reacting to the player) may be a shared mechanism behind both "the land
  remembers me" (Pillar 2) and "myth you earn" (Pillar 4) landing — pending the isolation test.
- **Required for `/ux-design`, not this prototype:** some persistent, low-key indication of
  the current objective — the complete absence of one was the single biggest source of
  confusion for a naive player, independent of the codex mechanic.
- **Flagged for the writer role, not this prototype:** the placeholder dialogue and entry text
  itself reads as confusing and too difficult for a novice audience, independent of
  translation. This is a real risk for the real game's writing, not a prototype artifact.
- **Process note — two real bugs found by the same root cause:** state (an unlock, a resume
  point) must commit on a line *finishing*, never on it *starting* or merely being displayed.
  Worth stating as an explicit implementation rule for any future dialogue/sequencing system,
  not just a one-off fix.
- **Instrumentation note:** the hidden behaviour log, written to disk after every event, meant
  real numbers were available this time without relying on anyone transcribing results off the
  screen — continuing the lesson from the commitment-cost session.

**Next steps:**
1. `/prototype a non-reactive in-fiction unlock vs. a reactive one, plus a non-flight reaction`
   (isolation test) — with a fresh naive tester and an explicit end-of-session recall probe.
   Required before treating "reactivity drives earned feeling" as a confirmed, shared
   mechanism rather than a working hypothesis.
2. `/design-review design/gdd/game-concept.md`
3. `/gate-check`
4. `/map-systems`
5. `/design-system` — for the codex system, carrying forward the storyteller-gets-its-own-
   witness-behavior constraint and the (pending-isolation) reactive-witness hypothesis; for
   `/ux-design`, carrying forward the persistent-objective-indicator requirement and a minimum
   legible text size for the fixed 2.5D camera
6. The national games (asyk atu, togyzkumalak, kokpar, baige) remain the one pillar area with
   no prototype evidence at all

---

## Lessons Learned

- **What assumptions were broken by actually building this?** The hypothesis was framed around
  "in-fiction vs. pop-up" as the variable that matters. The tester's own explanation for why
  the wolf felt earned ("it was running away from me") suggests the real variable is reactivity,
  and in-fiction delivery without reactivity (the storyteller's static lines) may be a weaker
  version of the same effect, not fully tested here as its own isolated condition.
- **What surprised us that didn't show up in the brainstorm?** How much a bare onboarding gap
  can dominate a naive tester's experience and crowd out signal on the actual mechanic being
  tested — worth building a minimal objective indicator into any future naive-tester prototype,
  even a throwaway one, so playtime isn't spent on "what do I do" instead of the real question.
- **What would we test differently next time?** Isolate reactivity from in-fiction-ness
  directly — e.g., a third encounter where a creature delivers its entry in-fiction but without
  reacting to the player (just idle, narrated) — to confirm whether reactivity alone explains
  the effect, or whether in-world narration still adds something on its own.

---

> *Prototype code location: `prototypes/codex-through-play-concept/`*
> *This code is throwaway. Never refactored into production.*
