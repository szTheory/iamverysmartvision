# Phase 59: Measure, Decide and Record Placement - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-12-09
**Phase:** 59-measure-decide-and-record-placement
**Areas discussed:** Measurement protocol, Value gate, Decision and registration, Records

---

## Measurement protocol

| Option | Description | Selected |
|--------|-------------|----------|
| base = focused suite; base+case = suite then standalone case | Scratch A/B, no suite edit | ✓ |
| Register the case first, then measure | Admits before the cost check | |
| Measure only the case's own runtime | No baseline delta | |

**User's choice:** None asked — reversible technical; decided autonomously.

## Value gate

| Option | Description | Selected |
|--------|-------------|----------|
| One-frame adapter input-sampling shift (Phase 56 class) | Suite passes, case fails; reverted after capture | ✓ |
| A module-ABI mutation | Broader surface, less directly the case's boundary | |
| A slot-schedule mutation | Also possible, but the adapter seam is the case's own delta | |

**User's choice:** None asked — the rule requires a named recurring-path mutation; decided autonomously.

## Decision and registration

| Option | Description | Selected |
|--------|-------------|----------|
| Apply the rule; admit to the fast gate on pass, else `declared-not-run` | Both are named valid exits | ✓ |
| Always admit | Ignores the cost rule | |
| Always local-only | Ignores the measured evidence | |

**User's choice:** None asked — the rule is frozen in `v0.18.0-CONTEXT.md`; decided autonomously.

## Records

| Option | Description | Selected |
|--------|-------------|----------|
| `59-MEASUREMENT.md` + a `PROJECT.md` decision row | Committed measurement and decision | ✓ |
| Decision row only | No raw measurement | |

**User's choice:** None asked — decided autonomously.

---

## Claude's Discretion

None.

## Deferred Ideas

- Scheduled/local home only if a gate fails.
- Any claim/release/package change — out of scope.

## Decided autonomously

[auto] [Protocol] — Q: "How to build base vs base+case without registering the case?" → Selected: "base = focused suite; base+case = suite then standalone case in the same shell" (reversible technical — decided autonomously: a scratch invocation, no suite edit)
[auto] [Tooling] — Q: "Commit a measurement script or record the commands?" → Selected: "record exact commands and raw timing rows in 59-MEASUREMENT.md" (reversible technical — decided autonomously: a records file, no new executable surface)
[auto] [Presets] — Q: "Which presets and how many pairs?" → Selected: "dev and release, ≥7 alternating pairs each" (reversible technical — decided autonomously: fixed by the frozen rule)
[auto] [Value mutation] — Q: "Which mutation proves the suite misses the failure?" → Selected: "the Phase 56 one-frame adapter input-sampling shift, reverted after capture" (reversible technical — decided autonomously: a named recurring-path mutation the suite cannot see)
[auto] [Gates] — Q: "What happens on a failed gate?" → Selected: "record declared-not-run with the measured reason; register nothing" (reversible technical — decided autonomously: the frozen rule's named valid exit)
[auto] [Home] — Q: "Which home on success?" → Selected: "the fast gate, subject to the thresholds" (reversible technical — decided autonomously: the rule admits to recurring runner-process coverage)
[auto] [Records] — Q: "Where does the measurement table live?" → Selected: "59-MEASUREMENT.md" (reversible technical — decided autonomously: a committed records file)
[auto] [CI-EFFICIENCY] — Q: "Add an efficiency entry?" → Selected: "only if projected total_s > 300 s" (reversible technical — decided autonomously: the guardrail's own condition)
