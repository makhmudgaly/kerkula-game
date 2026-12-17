# Review Log: design/gdd/game-concept.md

## Review — 2026-11-28 — Verdict: APPROVED
Review mode: full · Workflow: full
Scope signal: XL (whole-game concept doc, not a single system — 5+ cross-cutting dependencies, multiple new ADRs already named: guardian-verb, root-motion, orthography)
Specialists: game-designer, systems-designer, narrative-director, ai-programmer, technical-director, producer, localization-lead, creative-director (senior synthesis) — run twice (round 1: discovery; round 2: verification of round-1 fixes), plus a final single-reviewer confirmation pass
Blocking items: 0 (resolved across 2 revision rounds) | Recommended: 0 outstanding
Summary: Round 1 found the document hadn't kept pace with 8 concept prototypes run since it was written — a missing Visual Identity Anchor (literal `/gate-check` blocker), an unnamed Bond system despite a 3x-repeated cross-prototype design ruling, the shared verb layer and codex stated as settled when prototyping found otherwise, MVP committing to the least-validated mini-game, and several stale technical claims. All fixed; round 2 verification found 5 further load-bearing contradictions the round-1 fix introduced or left incomplete (Bond's shape asserted inconsistently, world-state fact store ownership misattributed to hubs, mini-games overstated as "isolated," codex entry classification lacking a real consequence, Pillar 1's floor-vs-art-test tension unresolved) plus smaller accuracy issues; all fixed and reconfirmed. No item required a new design decision beyond the 3 already made in round 1 (mini-game architecture, MVP mini-game choice, toi-framing deferral).
Prior verdict resolved: First review (no prior verdict existed before this session)
Findings:
- [RESOLVED] Visual Identity Anchor: added, satisfies `/gate-check`'s requirement
- [RESOLVED] Bond system: named as Core Mechanic #2, shape (scalar/enum/both) correctly left open for `/design-system companion-growth`
- [RESOLVED] Shared verb layer (Core Mechanic #3): rewritten provisional, not settled; guardian verbs flagged as having zero prototype evidence
- [RESOLVED] Codex unlock service (Core Mechanic #4): rewritten as registry + emitters + fact store; storyteller witness behavior and enabling/retrospective classification (with real per-class consequences) both added
- [RESOLVED] Mini-games (Core Mechanic #5): kokpar's real dependencies on the verb layer and Bond now named (not "isolated"); kokpar's description matches its resolved toi-hybrid form
- [RESOLVED] World-state fact store: split into its own Core Mechanic #6, correctly described as a single cross-act persistent service, not owned per-hub
- [RESOLVED] Pillar 1: growth-timing-as-floor vs. growth-form-tracks-care ruling made explicit, including that the floor guarantees story-required capability
- [RESOLVED] Pillar 2: witness+stake requirement added
- [RESOLVED] Pillar 4: sourcing discipline, shared-glossary requirement (with named owners), and source-language decision all added
- [RESOLVED] MVP Definition: asyk atu, the wolf-fight combat verb, and Bond/foal-care all explicitly flagged unvalidated critical-path risk
- [RESOLVED] Technical Risks: Godot version corrected (was stale "NOT DETERMINED"), mounted-controller estimate split (logic vs. animation), AI risk line corrected, font-coverage claim downgraded from "verified" to "sample-checked", kokpar real-scale re-soak + Zhekpe-Zhek requirement added
- [RESOLVED] Scope Risks / Next Steps: new unsized scope reflected, stale generic Next Steps checklist replaced with actual current state
- none further outstanding
[output of review-receipts.sh hash below]
Reviewed-Content-Hash: design/gdd/game-concept.md 1b5683b1188487b7fbeeccb30b6bb0acf0c88724
Reviewed-Content-Hash: design/registry/entities.yaml dfeacb02917f751cb1dfd88cf490c7ec3d8d2d0f
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md a63d8fba9b7142eeb43791f061e2e1533c429b43
Reviewed-Content-Hash: prototypes/index.md 38b019b9aeda302e4c4586c5d154ed77b1d719c5
Reviewed-Content-Hash: prototypes/kokpar-concept/REPORT.md 1a08bc798a158fdeab5b734a9070ec6bcd7757a3
Reviewed-Content-Hash: prototypes/togyzkumalak-concept/REPORT.md e55d2a71905185a2038b3d45b7ec44a7898de5e1
