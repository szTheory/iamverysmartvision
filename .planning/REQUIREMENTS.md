# Requirements: iamverysmartvision

**Milestone:** v0.15.0 Project-Owned Diagnostic Coverage
**Defined:** 2026-12-05
**Scope:** [Frozen context](milestones/v0.15.0-CONTEXT.md) and
[execution guardrails](ops/GUARDRAILS-v0.15.md)

## Active requirement

- [ ] **DIAG-01 — Establish a defensible diagnostic target or bounded no-go.**
  Audit open compatibility discrepancies and claims against project-owned
  fixtures, scenarios, goldens, and expected test inventories. Select a
  behavior only if it is genuinely uncovered, its expected result can be
  independently derived from permitted technical evidence, and a bounded
  minimal case can be rejected by a live same-judge negative control. Exit
  with a reviewable coverage map and a frozen case contract, or a bounded
  no-go naming the missing source/oracle and exact evidence needed to reopen.
  This requirement does not itself authorize title media, owner images, an
  external emulator, physical testing, or a compatibility claim.
  The pinned census and bounded no-go are recorded in
  [Phase 54 evidence](phases/54-audit-diagnostic-coverage-and-independent-oracles/54-COVERAGE-MAP.json)
  and [the selected outcome](phases/54-audit-diagnostic-coverage-and-independent-oracles/54-NO-GO.md);
  completion remains pending normal Phase 54 verification.

## Dropped before planning

**DIAG-02 — Add one project-authored diagnostic case** was dropped before
planning after the bounded Phase 54 no-go. It is retained here as historical
scope only; it is no longer eligible for conditional activation. Reopen only
under the exact source, profile, observation, liveness and same-judge control
conditions in [the Phase 54 no-go](phases/54-audit-diagnostic-coverage-and-independent-oracles/54-NO-GO.md)
and [.planning/milestones/v0.15.0-ACCEPTED-DEBT.md](milestones/v0.15.0-ACCEPTED-DEBT.md).

## Out of scope

- BurgerTime or any other commercial-title witness, ROM, screenshot, or CI
  fixture; third-party homebrew or diagnostic ROMs.
- MAME, jzIntv, FreeIntv, another external emulator build, or a new portable
  cartridge format. Their rights, schedule, format, observation, or dependency
  gates remain candidate-specific.
- D10 physical measurement; D11 owner-local EXEC/GROM execution; storing or
  uploading owner media, captures, paths, hashes, or output.
- A menu/UI phase unless a concrete owner-smoke need survives the diagnostic
  contract; any such smoke is optional and supplemental.
- A new compatibility claim, dependency, package member, release, tag,
  software-version change, or persistent CI lane by default.

## Traceability

| Requirement | Phase | Activation | Exit evidence | Status |
|---|---|---|---|---|
| DIAG-01 | 54 — Audit diagnostic coverage and independent oracles | Required | [Coverage map](phases/54-audit-diagnostic-coverage-and-independent-oracles/54-COVERAGE-MAP.json) and [bounded no-go](phases/54-audit-diagnostic-coverage-and-independent-oracles/54-NO-GO.md) | Pending normal Phase 54 verification |
| DIAG-02 | 55 — Add one project-owned diagnostic case | Dropped before planning after Phase 54 no-go | No-go and exact reopening condition in [accepted debt](milestones/v0.15.0-ACCEPTED-DEBT.md) | Dropped before planning |
