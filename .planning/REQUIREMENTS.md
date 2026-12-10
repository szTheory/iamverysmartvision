# Requirements: iamverysmartvision

**Defined:** 2026-12-09
**Core Value:** A deterministic, observable machine core whose every compatibility claim is bound to an exactly named profile and independent evidence — never an unqualified "it runs Intellivision games" label.

## v1 Requirements

Requirements for milestone v0.19.0 Visible Playfield. Each maps to one roadmap phase.

### Graphics RAM

- [x] **GRAM-01**: A project-authored guest writes a graphics-RAM card while the display is blank and past the graphics-memory window, then strobes the display and draws a BACKTAB card referencing it; the raw frame and a `mem` observation show the card. The case fails on the old core and passes on the fix.
- [x] **GRAM-02**: The first disagreeing layer is recorded — gate state, blocked-write counter, GRAM word, row latch, then rendered pixel. If the authored guest passes on the old core, the milestone records a bounded no-reproduction and changes no behavior.
- [x] **GRAM-03**: The fix is content-agnostic. It changes the access-gating policy and the store path, never a card number, title, pattern or capture; a second card number and byte pattern pass.
- [x] **GRAM-04**: The two expectations that encode the old policy (`stic.window.gmem-edges` and `stic.blocked.gram-write`) are re-derived with independent rationale, and a control proves writes outside the window with the display on remain blocked.
- [x] **GRAM-05**: The authored witness and its controls (dropped write, stall, wrong card, still gated) are registered in an existing suite with measured runtime; no new CI lane and no new dependency.
- [x] **GRAM-06**: The digest-asserted benchmark and the snapshot/digest checks pass; no determinism or performance regression.

### Flicker

- [x] **FLK-01**: A per-frame `displayed` table for each reported title is produced locally using counts and flags only (no bytes, digests or captures), classifying blank versus content, the pattern, and any transition cluster. Phase 63 commits the probe and its synthetic-report tests; the owner produced the per-title table locally on 2026-12-10 (handoff H63-1, `evidence: none`), so the requirement is Complete and the title verdict stays deferred under VIS-03.
- [x] **FLK-02**: Authored steady, skip, late-strobe and early-strobe guests produce hand-derived displayed vectors, with both limbs of the register-window boundary.
- [x] **FLK-03**: An authored steady guest proves core-to-host 1:1 delivery and pixel equality; a mismatch localizes the defect to the host adapter.
- [x] **FLK-04**: The three named controls — extra blank frame, dropped frame, stalled transition — are committed with stand-ins and judges that reject them.
- [x] **FLK-05**: A decision record classifies the reported flicker as the same defect, authentic guest intent, a policy default, host presentation, or unknown; it names the D10 resolver and claims no title behavior.

## Future Requirements

- **VIS-02**: Title-specific geometry repair and verification, only after a permitted deterministic witness reproduces the failure under live progress and the same judge rejects omission and stall controls.
- **VIS-03**: Title-specific transition flicker, only after a permitted before/during/after sequence with independent expected display state and frame behavior.
- **ORACLE-04**: Independent emulator comparison of the project-authored Beacon Catch objective.
- **CTRL-01**: Game-aware keyboard and controller defaults, after representative gameplay geometry is readable.

## Out of Scope

| Feature | Reason |
|---------|--------|
| Any BurgerTime/commercial ROM, capture, digest, frame, fixture or title-derived expectation in the repository | Rights-bearing; `data/rights/commercial-rom.json` refuses it. The owner-local run is a lead, never evidence. |
| A title-specific fix or "BurgerTime is fixed" claim | Requires exact-title evidence under D11 and content rights; not available. |
| Widening the graphics window without source evidence | A default cannot be retuned to fit a symptom; D10 measurement remains the resolver. |
| Release work or P2 disposition | Separate owner/orchestrator gate; release remains blocked by P2, D10/D11, rights and package readiness. |
| A new CI lane, gate step or dependency | Existing suites carry the regressions; "another copy-paste is better than another dep." |
| Controller presets or host redesign | Deferred behind readable gameplay geometry and a separate milestone. |
| History rewrite or force-push | Owner-only, irreversible; not part of this milestone. |

## Traceability

Which phases cover which requirements. Updated during roadmap creation.

| Requirement | Phase | Status |
|-------------|-------|--------|
| GRAM-01 | Phase 60 | Complete |
| GRAM-02 | Phase 60 | Complete |
| GRAM-03 | Phase 61 | Complete |
| GRAM-04 | Phase 61 | Complete |
| GRAM-05 | Phase 61 | Complete |
| GRAM-06 | Phase 62 | Complete |
| FLK-01 | Phase 63 | Complete |
| FLK-02 | Phase 63 | Complete |
| FLK-03 | Phase 63 | Complete |
| FLK-04 | Phase 63 | Complete |
| FLK-05 | Phase 63 | Complete |

**Coverage:**
- v1 requirements: 11 total
- Mapped to phases: 11 (Phase 60 = 2, Phase 61 = 3, Phase 62 = 1, Phase 63 = 5)
- Unmapped: 0 ✓

---
*Requirements defined: 2026-12-09*
*Last updated: 2026-12-09 after initial definition*
