# Phase 54: Audit diagnostic coverage and independent oracles - Pattern Map

**Mapped:** 2026-12-05
**Files analyzed:** 5 planned outputs/records (one outcome branch is selected)
**Analogs found:** 5 / 5 by role; no exact prior full-census crosswalk

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|-------------------|------|-----------|----------------|---------------|
| `54-COVERAGE-MAP.json` | utility (structured evidence artifact) | transform: ledgers and diagnostic inventories → row-level crosswalk | `data/discrepancies.json`; `data/claims.json` | role-match; no exact census map |
| `54-CASE-CONTRACT.md` (go branch only) | utility (decision/evidence record) | transform: supported gap and source lineage → frozen case contract | `47-ORACLE.md`; `data/scenarios/diag-stic2-collision-pass.ivss`; its `.expect` | role-match |
| `54-NO-GO.md` (no-go branch only) | utility (decision/evidence record) | transform: screened candidates and missing evidence → bounded disposition | `53-RESULT.md`; `.planning/research/v0.15.0-coverage-to-oracle-audit.md` | role-match |
| `.planning/REQUIREMENTS.md` | utility (traceability record) | transform: Phase 54 outcome → DIAG-01/DIAG-02 status | current requirement traceability table | exact |
| `.planning/ROADMAP.md` | utility (roadmap record) | transform: Phase 54 outcome → active phase queue and gate | current Phase 54/55 roadmap entries | exact |

The project's role vocabulary has no documentation role; `utility` means a planning or evidence artifact here, not executable code. CONTEXT.md and RESEARCH.md make the map mandatory and the case-contract/no-go outputs mutually exclusive. Requirement and roadmap edits are conditional on the audit outcome. The phase validation contract names `54-COVERAGE-MAP.json` and an exact-set comparison; keep the map machine-readable and its citations repository-relative.

## Pattern Assignments

### `54-COVERAGE-MAP.json` (utility evidence artifact, transform)

**Analogs:** `data/discrepancies.json` and `data/claims.json`.

The input ledgers provide stable row IDs plus status, evidence, profile, artifact, dependency, and standing fields (`data/discrepancies.json`, lines 1-13; `data/claims.json`, lines 1-13). For example:

```json
{
  "id": "CL-0001",
  "profile": "intv-2609-ntsc-family-p1",
  "tier": "source-expectation",
  "artifact": "docs/cp1610/reference-notes.md",
  "depends_on": ["cpu.part"],
  "standing": "provisional"
}
```

Keep source row identity and evidence lineage visible in the crosswalk. Add distinct fields for coverage depth (`direct` / `partial` / `none`), exact assertion-bearing test IDs, joined fixture/scenario/golden paths, and oracle lineage; do not turn a ledger status or a path/topic match into a coverage verdict. Preserve resolved discrepancy rows as context as CONTEXT.md requires. The research and validation contracts require exact set equality and unique IDs; no existing file is a complete crosswalk to copy wholesale.

**Coverage/oracle distinction:** `docs/evidence-tiers.md`, lines 39-50, distinguishes source expectation, original diagnostic, independent implementation comparison, and deterministic repeatability. In particular, repeated outputs establish repeatability, not accuracy. Carry the evidence tier/source and coverage depth as separate columns.

### `54-CASE-CONTRACT.md` (utility evidence record, go branch only)

**Analogs:** `.planning/milestones/v0.12.0-phases/47-localize-missing-playfield-geometry/47-ORACLE.md` and the collision scenario/golden.

The Phase 47 oracle shows how to freeze expected values before execution and separate them from observations (`47-ORACLE.md`, lines 1-3). Its shared-judge section gives an actionable pattern (`47-ORACLE.md`, lines 51-59):

```markdown
## Identical judge, controls and execution bounds
One IVSS file is used unchanged by all three runs. ...
1. **Positive:** ...
2. **Geometry omission:** ... only the named ... assertions fail ...
3. **Progress liveness:** ... while ... remains present and correct.
```

Use only the fields needed by this phase: target failure mode and why coverage misses it; permitted independent source/derivation and lineage; exact profile and schedule; expected observation; minimal reproduction and bound; guest-progress liveness; same-judge live negative that removes the target result while unrelated progress stays live. The existing STIC scenario spells out profile, setup, bound, and assertions (`data/scenarios/diag-stic2-collision-pass.ivss`, lines 10-41); its golden labels the derivation and candidly records shared-author/source limits (`data/golden/diag-stic2-collision-pass.expect`, lines 1-23). These are format examples, not candidate evidence for Phase 54.

### `54-NO-GO.md` (utility evidence record, no-go branch only)

**Analogs:** `.planning/milestones/v0.14.0-phases/53-prove-a-permitted-mame-0-289-route/53-RESULT.md` and `.planning/research/v0.15.0-coverage-to-oracle-audit.md`.

The Phase 53 result separates the first blocker, not-run controls, cleanup, inference, reopening evidence, and unknown (`53-RESULT.md`, lines 43-55):

```markdown
## Cleanup and conclusion
Candidate scratch tree: never created
Candidate process: never started
...
[INF] The candidate-specific route is a bounded early refusal ...
[REC] Reopen only after the ... evidence is complete ...
[UNK] Whether this exact candidate can run ... remains unknown.
```

Adapt this to the audit: name the screened candidate(s), missing independent source/oracle, exact evidence required to reopen, and the fact that no tests/emulator were run. Do not imply a behavior failed, or that the full inventory was runtime-validated. The prior v0.15 audit explicitly labels itself targeted, not exhaustive (`.planning/research/v0.15.0-coverage-to-oracle-audit.md`, lines 1-6, 22, 32-36); use it only as candidate-screening context.

### `.planning/REQUIREMENTS.md` and `.planning/ROADMAP.md` (utility traceability records)

**Analogs:** the current DIAG rows in `.planning/REQUIREMENTS.md`, lines 47-52, and Phase 54/55 entries in `.planning/ROADMAP.md`, lines 47-75.

```markdown
| DIAG-01 | 54 — Audit diagnostic coverage and independent oracles | Required | Coverage map and frozen case contract, or bounded no-go with exact reversal evidence | Pending |
| DIAG-02 | 55 — Add one project-owned diagnostic case | Only after DIAG-01 go | ... | Conditional |
```

Update these together only after the map establishes the outcome: complete DIAG-01 with a verification link; activate DIAG-02 and retain Phase 55 only for a qualifying go; on no-go, mark DIAG-01 complete as a bounded no-go and drop DIAG-02/Phase 55 before any Phase 55 plan is written. Preserve the stated reopening condition and unrelated roadmap gates.

## Shared Patterns

### Separate observation, inference, recommendation, and unknown

**Sources:** `docs/evidence-tiers.md`, lines 39-50; `53-RESULT.md`, lines 43-55.
**Apply to:** the crosswalk and either outcome record.

Report what current tests assert separately from the source basis for expected behavior and from unknowns. A registered ID, golden digest, repeated run, or shared-core comparison does not establish independent accuracy by itself.

### Read-only phase boundary

**Sources:** Phase 54 CONTEXT.md, lines 9-11 and 18-22; `53-RESULT.md`, lines 45-51.
**Apply to:** all phase outputs and traceability edits.

This phase produces evidence records and conditional planning updates only. Do not add fixtures, tests, runner code, claims, dependencies, CI, package contents, or runtime/test results. Record execution as not run rather than treating source inspection as a fresh result.

## No Analog Found

No tracked artifact is a prior exhaustive discrepancy-and-claim crosswalk joined to all diagnostic inventories. Build `54-COVERAGE-MAP.json` from exact ledger IDs and current inventory paths, using the source-ledger shapes above; the targeted v0.15 memo is explicitly not a substitute.

## Metadata

**Analog search scope:** Phase 54 context/research/validation; existing claim and discrepancy ledgers; project evidence-tier and fixture-manifest references; prior v0.15 audit; Phase 47 oracle and Phase 53 no-go records; active requirement and roadmap records. Named analogs were confirmed with `git ls-files`.
**Analogs read:** 10.
**Pattern extraction date:** 2026-12-05.
