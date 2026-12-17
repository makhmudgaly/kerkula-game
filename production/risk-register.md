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
| 13 | Bond's **internal shape** (scalar / stage enum / both) — the row 8 fix deliberately left this open; it did not stay tracked under row 2, which is the unrelated root-motion ADR | game-designer + technical-director, via `/design-system companion-growth` | When the Bond/foal-care prototype reports | OPEN — the single most expensive open question in the concept doc (every Bond-reading system depends on it) | `game-concept.md` → Core Mechanics #2 |
| 14 | Bond/foal-care prototype itself (feeds rows 9 and 13) | game-designer/prototyper | Runs first, in parallel with the Foundation GDDs (per the binding design-order note) | OPEN — not yet scheduled with a date, only an order | `game-concept.md` → Core Mechanics, design-order note; Next Steps |
| 9 | MVP / Vertical Slice timeline re-estimate (current figures flagged as non-commitments) | producer | When `/map-systems` closes AND the Bond/foal-care prototype reports, whichever is later | OPEN | `game-concept.md` → Scope Tiers |
| 10 | Native-speaker / cultural-consultant — identify an actual person (not just the review-chain owners) | producer | Before togyzkumalak's next `/design-system`/playtest session — the earliest hard dependency | OPEN | see external-dependency note below |
| 11 | `team.size: studio` roster width vs. actual solo-developer throughput | producer | At the first `/sprint-plan` | OPEN | n/a — project-config risk, not a doc section |
| 12 | Font-coverage follow-up owner assignment (producer must name an individual, likely ui-programmer + localization-lead) | producer | Before the first UI story | OPEN | `game-concept.md` → Technical Risks |

## External dependency detail (row 10)

- **Native-speaker / cultural-consultant review** — required before ship for: togyzkumalak's
  stand-in rules (gate: before its *next playtest*, stricter than ship), kokpar's team
  size/dispute-resolution/terminology (gate: before ship), and general kk/ru translation
  review. Owners are assigned for sourcing and running the review (narrative-director,
  localization-lead — see `game-concept.md` → Pillar 4 and Market Risks), but **no actual
  human consultant has been identified yet** — row 10 above tracks finding one, owned by the
  producer.
