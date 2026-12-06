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

## Conditional requirement

- [ ] **DIAG-02 — Add one project-authored diagnostic case.** Activate only if
  DIAG-01 yields a qualifying target. Add the smallest source-built fixture
  and IVSS scenario that exposes the selected behavior under the exact profile
  assumptions. Record the independently derived expectation, source/recipe,
  manifest and allowed uses, deterministic setup/input, guest-progress
  liveness, execution bound, and same-judge live must-fail control. Add the
  case to the existing recurring gate only if its distinct failure coverage
  and measured cost justify it; otherwise keep it in the local fast path.
  A Phase 54 no-go drops this requirement before planning.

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
| DIAG-01 | 54 — Audit diagnostic coverage and independent oracles | Required | Coverage map and frozen case contract, or bounded no-go with exact reversal evidence | Pending |
| DIAG-02 | 55 — Add one project-owned diagnostic case | Only after DIAG-01 go | Source-built fixture/scenario, independent oracle, liveness, same-judge live negative, and measured gate disposition | Conditional |
