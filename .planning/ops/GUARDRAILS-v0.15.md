# v0.15.0 Execution Guardrails — Project-Owned Diagnostic Coverage

**Status:** Frozen upstream policy. The selected direction and phase exits are
in [v0.15.0-CONTEXT.md](../milestones/v0.15.0-CONTEXT.md); the choice rationale
is in [v0.15.0-DISCUSSION-LOG.md](../milestones/v0.15.0-DISCUSSION-LOG.md).

## Phase activation and retarget checklist

1. **Phase 54 is the only required phase at opening.** It audits the existing
   coverage and selects a test only if the expectation is independent and a
   live falsifier exists. Phase 55 activates only after Phase 54 verifies a
   qualifying target. On a no-go, drop Phase 55 before planning and preserve
   the exact evidence needed to reopen it.
2. Before each plan, compare its phase number, requirement, objective, exit,
   and artifact names with the frozen context and active requirements. Phase
   53 is the highest used phase; do not reuse archived IDs.
3. The Phase 54 audit must compare compatibility discrepancies and claims
   against the current `fixtures/`, `data/scenarios/`, `data/golden/`, and
   `data/expected/tests/` inventories. Explain why a candidate is uncovered;
   an `open` discrepancy alone does not imply missing test coverage.
4. Before Phase 55 encodes an expectation, cite primary technical evidence or
   record independent arithmetic that does not come from the implementation
   under test. If that basis is absent, stop before creating a PASS predicate.
5. Use only project-authored source and the existing fixture manifest,
   assembler, IVSC and IVSS contracts. Generated images, temporary outputs, and
   traces stay in the build tree or a unique task-owned temporary directory.
6. Keep profile assumptions, reset/setup, logical input schedule, guest
   progress, raw video, raw audio, and host presentation separate. Bound every
   run and distinguish pass, fail, timeout, unsupported, and skipped.

## Diagnostic acceptance invariants

7. A new case must have one narrow behavior, a stable ID, independently
   justified expected observations, a reproducible source/recipe and
   provenance, a liveness guard proving guest progress, and an execution
   bound. Do not mint a broad compatibility claim from one case.
8. Every new judge has a positive case and a same-judge must-fail stand-in that
   removes the target result while unrelated activity remains live. Every new
   equivalence or round-trip also needs a stand-in proving its own guard can
   fail. An on-screen PASS, advancing time, frame count, or nonempty output is
   not by itself a progress oracle.
9. If the audit finds no case meeting these invariants, the bounded no-go is a
   valid Phase 54 exit. Do not add a convenient case merely to increase ROM,
   scenario, golden, or test counts.

## Rights, comparisons, and owner smoke

10. Do not acquire, commit, run, or redistribute third-party homebrew, a
    commercial title, EXEC/GROM, firmware, manual scan, overlay, emulator
    source, or raw capture under this scope. Respect D-83 and the D10/D11
    owner-only boundaries. A source/compiler license does not clear bundled
    examples, assets, output bytes, firmware, or release use.
11. Do not build MAME unless its exact configured executable, source/object,
    dependency, and SDL terms are reviewed before checkout/build. Do not use
    the current jzIntv or FreeIntv route as a substitute for the frozen tick
    schedule. Any later emulator comparison needs a separate scope, permitted
    format and media route, exact input/observation contract, bounds, controls,
    and cleanup. Agreement remains a comparison clue, never ground truth.
12. The owner’s manual smoke offer is optional. Add a handoff row with
    `evidence: none` only for a specific subjective procedure tools cannot
    judge. Record `not-performed` until done. Never make it a machine phase
    exit or evidence for timing, accuracy, D10, or D11.

## CI and cleanup

13. Keep the hosted gate and local fast path unchanged by default. Add a
    recurring gate check only when it catches a distinct failure at measured
    useful cost; otherwise keep the probe local or throwaway. Reproduce locally
    before any hosted run and review the measured CI opportunity afterward.
14. Use task-owned temporary directories for exploratory runs. Close processes
    and connections; remove temporary builds, traces, caches, and disposable
    resources before handoff. Do not leave generated ROMs or raw captures in
    tracked paths.
15. Preserve the P2 release block and existing D10/D11, rights, and package
    boundaries. No software version, tag, release, package member, dependency,
    claim, or compatibility label follows automatically from this milestone.
