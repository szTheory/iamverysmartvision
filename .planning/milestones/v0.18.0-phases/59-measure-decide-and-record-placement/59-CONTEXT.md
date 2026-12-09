# Phase 59: Measure, Decide and Record Placement - Context

**Gathered:** 2026-12-09
**Status:** Ready for planning

<domain>
## Phase Boundary

Measure the Phase 58 committed objective case and the full `runner-process` suite in matched alternated conditions — both `dev` and `release` presets, warm trees, same shell and nonce, at least seven alternating pairs, including controls — apply the pre-committed placement rule in `v0.18.0-CONTEXT.md`, and commit a new `PROJECT.md` decision row that supersedes D57-06's local-only choice. The row names the recurring home (fast gate, local or scheduled) with the measured cost, the retained predicate and controls, and the reversal evidence, or records `declared-not-run` with its reason. A local-only outcome is a named, valid exit. This phase changes no machine behaviour, package, release, version, tag, dependency or claim. Droppable only if Phase 58 had failed; it did not.
</domain>

<decisions>
## Implementation Decisions

### Measurement protocol
- **Host and shell:** the local macOS arm64 host, one shell (`/bin/sh`), one fixed nonce (`IVS_TEST_NONCE=none`), warm build trees, back-to-back alternating pairs so runner drift hits both arms equally.
- **Conditions:** both `dev` and `release` presets, `IVS_TEST_OUT_DIR` set as the project's own gate step sets it, at least seven alternating (base, base+case) pairs per preset, interleaved.
- **base vs base+case:** base is the focused `runner-process` suite alone (`ctest --preset <preset> -R '^runner-process$'`); base+case is the same suite followed in the same shell by the committed objective case (`tests/libretro-objective.sh positive`, `controls`, `corrupted`, each a fresh child with its watchdog). The pair delta is the case's incremental cost. The case is not registered in the suite in either arm; the A/B is a scratch measurement, not a suite edit.
- **Metrics:** focused-runner wall time per arm (the primary metric), plus `gate_s` and `cpu_s`; also the projected last-five hosted `total_s` median. Timings are captured with the shell's `time` on each arm; raw per-pair seconds are recorded, and medians are derived from the recorded rows, never typed.
- **Rule thresholds (frozen in `v0.18.0-CONTEXT.md`):** admit only if median Δfocused-runner ≤ 2.0 s, max pair Δ ≤ 3.0 s, median Δ`gate_s` ≤ 2.0 s, Δ`cpu_s` ≤ 1% of the last-five hosted median, and the projected last-five `total_s` median stays below 300 s. The last-five hosted medians at phase start are read from `.planning/ci-runs.tsv` (the six most recent rows ending `48186405511`): `gate_s` 179, `cpu_s` 466, `total_s` 169, so the `cpu_s` threshold is ≤ 4.66 s. The hosted row confirms; it never decides.

### Value gate (the named mutation)
- One named mutation on a recurring path the current `runner-process` suite passes and the new case fails, with both lines committed. The chosen mutation is the Phase 56 defect class: shift the adapter's input-sampling tick in `host/libretro/ivs_libretro.c` by one frame boundary, so a schedule offered at run `k` is consumed by the frame-(k−1) ISR. The current suite passes because its scenario cases drive the IVSS mid-frame path, not the module `retro_run` sampling seam; the objective case fails at `initial`/`beacon-move`. The mutation is applied to a scratch build, both outputs are captured, the source is reverted, and the committed record cites both lines. No existing case fails the mutation, so it is distinct.

### Decision and registration
- The phase records a new delegated decision row in `PROJECT.md` (`D59-01`) that supersedes D57-06. If all three gates pass, the row names the recurring home (fast gate) with the measured cost, the retained predicate and controls, and the reversal evidence, and the case is registered: a `data/expected/tests/runner-process.ids` row, the `# -- libretro-objective` suite token, `tests/libretro-objective.sh` wired into `tests/runner-process-tap.sh`, and the `tests-missing` / `tests-unlisted` / `judge-wrong-reason` / `libretro-cases` promotion controls; then the full gate is re-run green. If any gate fails, the row records `declared-not-run` (the case stays local/scheduled) with the measured reason, and nothing is registered.
- Either outcome is a named, valid exit. No predicate, liveness bound or control is dropped to meet a budget.

### Records
- `59-MEASUREMENT.md` carries the matched A/B table (raw pairs and derived medians per preset), the value-mutation evidence (both lines), the rule application with each threshold recorded met or not, and the decision.
- A `CI-EFFICIENCY.md` entry is added only if the projected last-five `total_s` exceeds 300 s; it is not expected to.
- No claim, package, release, version, tag, dependency or machine-behaviour change.

### Decided autonomously
- [Protocol] Q: "How to build base vs base+case without registering the case?" → Selected: "base = focused runner-process suite; base+case = suite then the standalone case in the same shell" — a scratch A/B, no suite edit; undo is deleting the scratch invocation.
- [Tooling] Q: "Commit a measurement script or record the commands?" → Selected: "Record the exact commands and raw timing rows in 59-MEASUREMENT.md; no new script" — a records file, no new executable surface.
- [Presets] Q: "Which presets and how many pairs?" → Selected: "dev and release, ≥7 alternating pairs each" — fixed by the frozen rule.
- [Value mutation] Q: "Which mutation proves the suite misses the failure?" → Selected: "the Phase 56 one-frame adapter input-sampling shift, reverted after capture" — a named recurring-path mutation the suite cannot see.
- [Gates] Q: "What happens on a failed gate?" → Selected: "record declared-not-run with the measured reason; register nothing" — the frozen rule's named valid exit.
- [Home] Q: "Which home on success?" → Selected: "the fast gate, subject to the community/thresholds" — the rule admits to recurring `runner-process` coverage.
- [Records] Q: "Where does the measurement table live?" → Selected: "59-MEASUREMENT.md" — a committed records file.
- [CI-EFFICIENCY] Q: "Add an efficiency entry?" → Selected: "only if projected total_s > 300 s" — the guardrail's own condition.

### Claude's Discretion
None — no question was delegated with "you decide".
</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `tests/libretro-objective.sh` provides `positive`, `controls`, `corrupted`, `self-control` with the watchdog and the `IVS_OBJECTIVE_DERIVATION_COMMIT` / `IVS_OBJECTIVE_IDS_SHA256` precheck.
- `tests/runner-process-tap.sh` is the suite the case joins on admission; `data/expected/tests/runner-process.ids` is the inventory; `tools/check/steps/important-gates.sh` and the `runner-process` case view enforce registration.
- `.planning/ci-runs.tsv` holds the hosted rows; `.planning/CI-EFFICIENCY.md` holds the efficiency reviews.

### Established Patterns
- Matched A/B is measured on one host with alternating pairs and derived medians (the project's cost-checkpoint idiom).
- Registration is a case id + token + inventory row + the four promotion controls; the `libretro-cases` view enforces the token.

### Integration Points
- The case joins `runner-process-tap.sh` and the inventory on admission; the decision row joins the `PROJECT.md` Decision Register.
</code_context>

<specifics>
## Specific Ideas

- The value mutation is the exact Phase 56 failure mode (input offered one frame early), which is unobservable to the current suite and caught by the objective case's `initial`/`beacon-move` predicates.
- If the case is admitted, its incremental cost must stay under the rule's thresholds so the projected hosted `total_s` median stays well below 300 s.
</specifics>

<deferred>
## Deferred Ideas

- Any schedule/scheduled-lane or local-only home — only reached if a gate fails.
- Any claim, release, package or machine-behaviour change — out of scope; the case is a regression guard.
</deferred>
