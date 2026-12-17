# Risk & Open-Question Register — Qarasu

Created 2026-11-29, per the PR-PHASE-GATE finding at the Concept → Systems Design `/gate-check`:
~7 open questions were living only as prose in `design/gdd/game-concept.md`, with no owner or
due-by point tracked anywhere. This file is that tracking. Source of truth for each item's
detail is still the concept doc (linked below) — this file tracks status, owner, and deadline
only; update both when an item resolves.

| # | Question | Owner | Due by | Status | Detail |
|---|---|---|---|---|---|
| 1 | Guardian verbs built as tests of the shared verb layer vs. bespoke encounters | technical-director (ADR) | Before any guardian is implemented; should land during Systems Design, alongside the Foundation GDDs | OPEN | `game-concept.md` → Open Questions |
| 2 | Code-driven movement + animation matching vs. root motion | technical-director (ADR) | **Corrected 2026-11-29:** before the shared verb layer GDD's movement section is approved (was "before `/design-system companion-growth` is finalized" — too late now that the verb layer is a Foundation system designed first) | OPEN | `game-concept.md` → Technical Risks (mounted controller) |
| 3 | Kazakh orthography: Cyrillic-only, or Cyrillic + Latin | narrative-director + localization-lead | Before any UI text is authored | OPEN | `game-concept.md` → Open Questions |
| 4 | Language launch staging: simultaneous vs. staged (kk/en first, ru post-launch) | producer | Before the localization system's GDD locks scope | OPEN | `game-concept.md` → Open Questions |
| 5 | Source-language (which language a term is canonically authored in first) | — | — | **RESOLVED 2026-11-29: Kazakh** | `game-concept.md` → Pillar 4 |
| 6 | Which form of each national game (modern-codified vs. traditional/festival) | narrative-director (sourcing) | Before each game's `/design-system` session | kokpar: **RESOLVED** (toi-framed hybrid, 2026-11-28). asyk atu, baige, togyzkumalak: **OPEN** | `game-concept.md` → Core Mechanics #5, Open Questions; `prototypes/kokpar-concept/REPORT.md` |
| 7 | Toi/festival framing for all four national games (one in-fiction set-piece vs. four separate mini-game screens) | narrative-director + game-designer | At `/map-systems`, when sizing the toi content unit | OPEN | `game-concept.md` → Core Mechanics #5, Open Questions |
| 8 | Bond's external read interface | technical-director | Before the verb-layer and hunting-marksmanship GDDs | **RESOLVED 2026-11-29** — fixed directly in `game-concept.md` → Core Mechanics #2 (read interface: normalized whole-game 0–1, monotonic non-decreasing, read-only to callers) | `game-concept.md` → Core Mechanics #2 |
| 9 | MVP / Vertical Slice timeline re-estimate (current figures flagged as non-commitments) | producer | When `/map-systems` closes AND the Bond/foal-care prototype reports, whichever is later | OPEN | `game-concept.md` → Scope Tiers |
| 10 | Native-speaker / cultural-consultant — identify an actual person (not just the review-chain owners) | producer | Before togyzkumalak's next `/design-system`/playtest session — the earliest hard dependency | OPEN | see external-dependency note below |
| 11 | `team.size: studio` roster width vs. actual solo-developer throughput | producer | At the first `/sprint-plan` | OPEN | n/a — project-config risk, not a doc section |
| 12 | Font-coverage follow-up owner assignment (producer must name an individual, likely ui-programmer + localization-lead) | producer | Before the first UI story | OPEN | `game-concept.md` → Technical Risks |
| 13 | Bond's **internal shape** (scalar / stage enum / both) — the row 8 fix deliberately left this open; it did not stay tracked under row 2, which is the unrelated root-motion ADR | game-designer + technical-director, via `/design-system companion-growth` | When the Bond/foal-care prototype reports | OPEN — the single most expensive open question in the concept doc (every Bond-reading system depends on it) | `game-concept.md` → Core Mechanics #2 |
| 14 | Bond/foal-care prototype itself (feeds rows 9 and 13) | game-designer/prototyper | Runs first, in parallel with the Foundation GDDs (per the binding design-order note) | OPEN — **proposed time-box: 1–2 weeks once started; start date to be set by the user** (updated 2026-12-17; it had an order but no date) | `game-concept.md` → Core Mechanics, design-order note; Next Steps |
| 15 | **Wolf-fight verb prototype.** Does the Act I wolf fight work as the first combat verb in ordinary play (the 4th untested verb), and as the host a guardian verb can later build on? It should also test the retry point (a failed attempt returns to the threshold with nothing earned lost) and "protecting the foal" as a care action that stages a Bond rise | game-designer + prototyper | Before the combat section of the verb-layer GDD (#3) and before `/design-system wolf-fight` (#14); and before the guardian-verb ADR (row 1) is accepted | OPEN — no prototype exists. **Proposed time-box: one prototype session**, run next to the Bond/foal-care prototype (row 14). Date to be set (added 2026-12-17) | `game-concept.md` → Core Mechanics #3 and MVP Definition item 1; `save-load.md` SL13 |
| 16 | **Asyk atu prototype.** The MVP's only mini-game has zero evidence, and its relation to the aim/steadying verb is unspecified. Prototype a short version of the sourced form. **Blocked on row 6:** source which form of asyk atu to build first (as was done for kokpar), or the prototype tests an unsourced form | narrative-director (sourcing, row 6) then game-designer + prototyper | Before `/design-system asyk-atu` (#30) | OPEN, **blocked on row 6**. **Proposed time-box: one short session** after the form is sourced. Date to be set. Kept in MVP by the user's 2026-11-28 decision; the producer's suggestion to move it to Vertical Slice was declined (added 2026-12-17) | `game-concept.md` → MVP Definition item 3, Core Mechanics #5; `systems-index.md` (PR-SCOPE notes) |
| 17 | **Camera visible extent.** The camera is defined by how much world is visible, but the default is unmeasured, and a 0.25 m head at a 24 px floor caps it near 11 m, so the effective eye-shot range past the screen centre is roughly zero. Measure the prototype build's real extent (its FOV was never set) and decide the head, floor, FOV or range lever. A shorter hunting range alone is not acceptable: #12 must state a minimum engagement range | game-designer + art-director + #12 designer | Before the first hunting-range test; blocks M1 sign-off and approval of the #12 GDD and the first hunting vertical slice | OPEN — fits in the same session as row 14 (the Bond prototype), since both concern what the player sees (added 2026-12-17) | `fixed-camera.md` → Open Question 2, Formulas |

## External dependency detail (row 10)

- **Native-speaker / cultural-consultant review** — required before ship for: togyzkumalak's
  stand-in rules (gate: before its *next playtest*, stricter than ship), kokpar's team
  size/dispute-resolution/terminology (gate: before ship), and general kk/ru translation
  review. Owners are assigned for sourcing and running the review (narrative-director,
  localization-lead — see `game-concept.md` → Pillar 4 and Market Risks), but **no actual
  human consultant has been identified yet** — row 10 above tracks finding one, owned by the
  producer.
