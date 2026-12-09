# Phase 59 — Measurement, Decision and Placement Records

This file is the Phase 59 records artifact. Plan 59-01 records the matched A/B measurement, the
derived medians, the file-derived hosted window and threshold, the hosted projection, and the
value-mutation evidence. Plan 59-02 appends the rule application, the decision row reference and
the promotion-control evidence. Nothing here changes machine behaviour, a package, a release, a
version, a tag, a dependency or a claim.

## Protocol

- **Host:** `Darwin arm64` (the local macOS arm64 host), one fixed machine per the phase context.
- **Shell:** one shell, `/bin/sh`, for every arm (`$0` = `/bin/sh`).
- **Nonce:** `IVS_TEST_NONCE=none` in both arms.
- **Presets:** both build presets, `dev` and `release`, per `CMakePresets.json`.
- **Warm trees:** both `build/dev` and `build/release` are configured and warm
  (`cmake --build --preset <preset>` reports `ninja: no work to do.`).
- **Timer:** `time -p` (the shell's POSIX timer via `/usr/bin/time -p`), capturing `real`, `user`
  and `sys` seconds per arm.
- **Alternating order:** within each preset, pairs alternate. Odd pairs run the base arm first,
  even pairs run the base+case arm first, so runner drift hits both arms equally.
- **Base arm:** the focused `runner-process` suite alone,
  `ctest --preset <preset> -R '^runner-process$' --output-on-failure`, with a fresh
  `IVS_TEST_OUT_DIR` (a new `mktemp -d`) per arm.
- **Base+case arm:** the same suite command followed in the same shell by the committed wrapper
  `sh tests/libretro-objective.sh positive`, then `controls`, then `corrupted`, each a fresh child
  with the wrapper's own watchdog, each given the wrapper's eight positional arguments
  (`<module> <probe> <images-dir> <ids> <fixture-source-dir> <ivs-asm> <ivs-pack>`) and the two
  provenance variables `IVS_OBJECTIVE_DERIVATION_COMMIT` and `IVS_OBJECTIVE_IDS_SHA256` exported.
  The whole arm is timed as one unit with `time -p`.
- **Registration:** the case is not registered in the suite in either arm; this A/B is a scratch
  measurement, not a suite edit.
- **Pair delta:** `d_real` is the case arm real minus the base arm real; `d_cpu` is the case arm
  (user+sys) minus the base arm (user+sys). Both are computed from the recorded seconds by
  `awk` to two decimal places, never typed.

### Case inputs (derived, not typed)

The wrapper's eight positional arguments are derived from the preset's short name `<preset>`:

| Argument | Path |
|----------|------|
| module | `build/<preset>/host/ivs_retro_libretro.dylib` (macOS) / `.so` (Linux) |
| probe | `build/<preset>/tests/ivs_libretro_probe` |
| images-dir | `build/<preset>/images` |
| ids | `data/expected/libretro-objective.ids` |
| fixture-source-dir | `fixtures/FX-beacon-catch-1` |
| ivs-asm | `build/<preset>/tools/asm/ivs_asm` |
| ivs-pack | `build/<preset>/tools/pack/ivs_pack` |

Provenance, derived by command:

- `cmake -E sha256sum data/expected/libretro-objective.ids` →
  `a55f94a8183f95821560a289b45c3579ac13027c18e062c79d0f35d5e686a242` (this is
  `IVS_OBJECTIVE_IDS_SHA256`).
- `git log --diff-filter=A --format=%H -- data/expected/libretro-objective.ids` →
  `61b2576061762aa5ee3d70bfd398f01109168092` (this is `IVS_OBJECTIVE_DERIVATION_COMMIT`; it is an
  ancestor of `HEAD`).

## Matched A/B raw rows

Columns: `preset pair order base_real base_user base_sys case_real case_user case_sys d_real d_cpu`.
Seconds are as `time -p` printed them; `d_real` and `d_cpu` are computed with `awk`.

<!-- measurement-rows -->
dev 1 base-first 35.76 12.63 19.80 38.87 13.17 22.29 3.11 3.03
dev 2 case-first 36.91 12.84 20.68 36.81 13.01 20.48 -0.10 -0.03
dev 3 base-first 38.84 12.97 22.68 42.08 13.66 25.46 3.24 3.47
dev 4 case-first 39.71 13.27 23.09 41.39 13.45 24.92 1.68 2.01
dev 5 base-first 39.21 13.17 22.80 42.26 13.61 25.61 3.05 3.25
dev 6 case-first 41.42 13.37 25.08 43.16 13.72 26.48 1.74 1.75
dev 7 base-first 41.63 13.37 25.11 41.85 13.55 25.13 0.22 0.20
release 1 base-first 20.04 6.83 7.24 20.15 6.92 7.33 0.11 0.18
release 2 case-first 20.51 7.02 7.52 20.91 7.00 7.87 0.40 0.33
release 3 base-first 20.36 6.94 7.49 21.02 7.12 7.87 0.66 0.56
release 4 case-first 19.96 6.86 7.40 20.15 6.95 7.25 0.19 -0.06
release 5 base-first 19.93 6.92 7.63 20.74 7.43 8.16 0.81 1.04
release 6 case-first 20.06 6.98 7.71 20.91 7.40 8.30 0.85 1.01
release 7 base-first 20.46 7.15 8.01 20.67 7.19 8.27 0.21 0.30
<!-- /measurement-rows -->

## Arm suite summaries and case verdicts

Each arm's own suite summary line is read from `$IVS_TEST_OUT_DIR/runner-process.txt`. Every arm
of every pair printed the same summary:

```
dev 1 base: # suite=runner-process executed=200 skipped=3 failed=0
dev 1 case: # suite=runner-process executed=200 skipped=3 failed=0
dev 2 base: # suite=runner-process executed=200 skipped=3 failed=0
dev 2 case: # suite=runner-process executed=200 skipped=3 failed=0
dev 3 base: # suite=runner-process executed=200 skipped=3 failed=0
dev 3 case: # suite=runner-process executed=200 skipped=3 failed=0
dev 4 base: # suite=runner-process executed=200 skipped=3 failed=0
dev 4 case: # suite=runner-process executed=200 skipped=3 failed=0
dev 5 base: # suite=runner-process executed=200 skipped=3 failed=0
dev 5 case: # suite=runner-process executed=200 skipped=3 failed=0
dev 6 base: # suite=runner-process executed=200 skipped=3 failed=0
dev 6 case: # suite=runner-process executed=200 skipped=3 failed=0
dev 7 base: # suite=runner-process executed=200 skipped=3 failed=0
dev 7 case: # suite=runner-process executed=200 skipped=3 failed=0
release 1 base: # suite=runner-process executed=200 skipped=3 failed=0
release 1 case: # suite=runner-process executed=200 skipped=3 failed=0
release 2 base: # suite=runner-process executed=200 skipped=3 failed=0
release 2 case: # suite=runner-process executed=200 skipped=3 failed=0
release 3 base: # suite=runner-process executed=200 skipped=3 failed=0
release 3 case: # suite=runner-process executed=200 skipped=3 failed=0
release 4 base: # suite=runner-process executed=200 skipped=3 failed=0
release 4 case: # suite=runner-process executed=200 skipped=3 failed=0
release 5 base: # suite=runner-process executed=200 skipped=3 failed=0
release 5 case: # suite=runner-process executed=200 skipped=3 failed=0
release 6 base: # suite=runner-process executed=200 skipped=3 failed=0
release 6 case: # suite=runner-process executed=200 skipped=3 failed=0
release 7 base: # suite=runner-process executed=200 skipped=3 failed=0
release 7 case: # suite=runner-process executed=200 skipped=3 failed=0
```

Every one of the fourteen base+case arms printed the same seven verdict lines (all fourteen logs
carried exactly these seven lines):

```
positive result=pass first=none case=runner-process.libretro.objective
suppressed-action result=reject first=score case=runner-process.libretro.objective
beacon-stall result=reject first=beacon-move case=runner-process.libretro.objective
video-blank result=reject first=initial case=runner-process.libretro.objective
audio-blank result=reject first=pcm-tone case=runner-process.libretro.objective
corrupted video-lane result=reject first=initial case=runner-process.libretro.objective
corrupted pcm-lane result=reject first=pcm-tone case=runner-process.libretro.objective
```

## Derived values

Every value below is printed by a command over the recorded rows, not typed. For each preset the
median is the fourth smallest and the maximum the seventh of the seven sorted `d_real` (column 10)
or `d_cpu` (column 11) values, formatted to two decimals.

```
# per preset:
#   awk -v p=<preset> -v c=<10|11> '$1==p {printf "%.2f\n", $c}' rows | sort -n
```
<!-- measurement-derived -->
median_d_real dev 1.74
max_d_real dev 3.24
median_d_real release 0.40
max_d_real release 0.85
median_d_cpu dev 2.01
median_d_cpu release 0.33
max_d_real_pooled 3.24
<!-- /measurement-derived -->

`max_d_real_pooled` is the larger of the two per-preset maxima:

```
# awk -v a=3.24 -v b=0.85 'BEGIN{m=(a>b?a:b); printf "%.2f", m}'
```

## Hosted window and threshold

The hosted medians are derived from the last five data rows of `.planning/ci-runs.tsv`, not typed:

```
# gate_s: tail -n 5 .planning/ci-runs.tsv | cut -f10 | sort -n | sed -n 3p
# cpu_s:  tail -n 5 .planning/ci-runs.tsv | cut -f13 | sort -n | sed -n 3p
# total_s:tail -n 5 .planning/ci-runs.tsv | cut -f11 | sort -n | sed -n 3p
# threshold: awk -v h=<cpu_s median> 'BEGIN{printf "%.2f", h*0.01}'
```

```
hosted_gate_s_median 191.00
hosted_cpu_s_median 561.00
hosted_total_s_median 199.00
cpu_s_threshold 5.61
```

**Supersession:** the CONTEXT's illustrative figures (`gate_s 179`, `cpu_s 466`, `total_s 169`,
`cpu_s` threshold 4.66) were read from a different window. At execution time the last five data
rows of `.planning/ci-runs.tsv` (ending run `48186405511`) derive `gate_s 191`, `cpu_s 561`,
`total_s 199`, so the authoritative `cpu_s` threshold is `5.61` s. The derived values above
supersede the illustrative ones.

## Projection

The project's documented local-to-hosted factor is 1.675.

```
factor 1.675
projection_basis d_cpu x 1.675 (local gate cpu-s -> hosted gate_s and hosted cpu_s; CI-EFFICIENCY.md checkpoint C-C)
```

The larger per-preset median `d_cpu` is `2.01` (dev); `release` is `0.33`. Both projected deltas
are that value times 1.675; `d_real` is used only for the two local wall thresholds.

```
# larger median d_cpu: max(2.01, 0.33) = 2.01
# projected_gate_s = projected_cpu_s = 2.01 * 1.675 = 3.37
# projected_total_s = hosted_total_s_median (199.00) + projected_gate_s (3.37) = 202.37
projected_gate_s 3.37
projected_cpu_s 3.37
projected_total_s 202.37
```

## Value mutation

The named Phase 56-class mutation: shift the adapter's input-sampling tick in
`host/libretro/ivs_libretro.c` (the `lr_sample_input` event-scheduling line) by one frame
boundary, so a schedule offered at run `k` is consumed by the frame-(k-1) ISR. The original was
copied to a per-task scratch directory, exactly one line was replaced (`occurrences: 1`, asserted
with `grep -c` after the edit), and the dev module was rebuilt from the mutated source. The
mutation was never committed; the source was restored byte-for-byte before this record was
written.

Exactly one replacement, asserted before building:

```
$ grep -c 'at_tick = (libretro.info.time_ticks >= libretro.info.nominal_frame_ticks)' host/libretro/ivs_libretro.c
1
```

`diff -u` of the saved original and the mutated file:

```diff
--- ivs_libretro.c.orig
+++ host/libretro/ivs_libretro.c
@@ -430,7 +430,7 @@
     return;
   }
   memset(&libretro.sched[libretro.sched_n], 0, sizeof libretro.sched[0]);
-  libretro.sched[libretro.sched_n].at_tick = libretro.info.time_ticks;
+  libretro.sched[libretro.sched_n].at_tick = (libretro.info.time_ticks >= libretro.info.nominal_frame_ticks) ? (libretro.info.time_ticks - libretro.info.nominal_frame_ticks) : 0u;
   memcpy(libretro.sched[libretro.sched_n].controller, words, sizeof words);
   libretro.sched_n++;
 }
```

## Value-mutation evidence

The mutated dev module did **not** leave the current `runner-process` suite passing, and the case
did **not** fail at `initial`/`beacon-move`. The actual lines are recorded below. This is a value-
gate finding: the named mutation is already caught by existing `runner-process.libretro.*` cases,
and the case's first failing predicate is `liveness`, not `initial`/`beacon-move`. The mutation was
not altered to find one the suite passes, and no predicate or control was weakened.

Mutated suite (`IVS_TEST_OUT_DIR=$(mktemp -d) IVS_TEST_NONCE=none ctest --preset dev -R '^runner-process$' --output-on-failure`):

```
mutated-suite-result: # suite=runner-process executed=200 skipped=3 failed=5
mutated-suite-exit: 8
```

The five failing current cases (all pre-existing, none from this phase):

```
not ok 160 runner-process.libretro.lamp-tone-no-content
not ok 162 runner-process.libretro.lamp-tone-content-reload
not ok 164 runner-process.libretro.input-drive
not ok 165 runner-process.libretro.state
not ok 168 runner-process.libretro.cases
```

Mutated case (wrapper `positive` against the mutated module; exit 1):

```
mutated-case-result: positive result=wrong case=runner-process.libretro.objective
```

Mutated case, judged line from the committed probe directly (fresh system dir holding
`boot-stub-2.exec` as `exec.bin`); the first failing predicate is `liveness`, **not**
`initial`/`beacon-move`:

```
mutated-case-probe: -- libretro-objective mode=positive result=reject first=liveness liveness=0 delivery=1 initial=1 catcher_move=0 beacon_move=0 score=0 pcm_prescore=0 pcm_tone=0 pcm_stereo=0 title=0 runs=8 polls=8 video_callbacks=2 audio_batches=2 audio_frames=1602 memory_view=0 distinct=4
```

Restore proof (the saved original copied back over `host/libretro/ivs_libretro.c`, the dev module
rebuilt, the scratch directory removed):

```
restore-proof: git diff --exit-code -- host/libretro/ivs_libretro.c exit=0
```

**Value-gate outcome:** the frozen value gate requires a named mutation on a recurring path that
the current `runner-process` suite passes and the new case fails, with both lines committed and
"distinct" meaning no existing case fails it. Here the current suite already fails the mutation
(five pre-existing `runner-process.libretro.*` cases) and the case's first predicate is
`liveness`. The value gate is therefore **not met** by this mutation; it is recorded as
`declared-not-run` evidence for Plan 59-02, not as a passing witness.

## Rule application

The pre-committed placement rule (`v0.18.0-CONTEXT.md`, guardrail 7 of `GUARDRAILS-v0.18.md`) is
applied threshold by threshold to the recorded Plan 01 measurement. Every figure below is read
from the derived block above or from `.planning/ci-runs.tsv`; none is typed.

Value: not-met
  - `mutated-suite-result` is `failed=5`, not the required `failed=0`; `mutated-suite-exit` is `8`,
    not the required `0`.
  - `mutated-case-probe` shows `result=reject first=liveness`, not `first=initial` or
    `first=beacon-move`.
  - The chosen adapter input-sampling mutation is already caught by five existing
    `runner-process.libretro.*` cases, so it is not a mutation the current suite fails to see.

Cost: not-met
  - `median_d_real_dev=1.74` (≤ 2.0) met; `median_d_real_release=0.40` (≤ 2.0) met.
  - `max_d_real_pooled=3.24` (≤ 3.0) NOT met; the excess is the dev max pair Δ and is suite-runner
    jitter, not the case's own ~0.3–0.8 s cost, but the frozen threshold is applied as written.
  - `projected_gate_s=3.37` (≤ 2.0) NOT met; `projected_cpu_s=3.37` (≤ `cpu_s_threshold=5.61) met.
  - `projected_total_s=202.37` (< 300) met.

Durability: met
  - The committed case `tests/libretro-objective.sh`, oracle `data/expected/libretro-objective.ids`,
    receipt `58-RECEIPT.md`, witness ids and inventory rows exist; the case can fail (the Plan 01
    mutation plus the two corrupted stand-ins); expected values are source-derived and frozen; and
    no predicate, liveness bound, frame/sample window, tolerance or control was dropped.

ci-efficiency: not-required (projected_total_s < 300)

### Plan-assumption correction

Plan 01 Task 3 assumed the chosen adapter input-sampling mutation would leave the current
`runner-process` suite green and the new case red at `initial`/`beacon-move`. That assumption was
wrong: the mutation is suite-covered (five existing `runner-process.libretro.*` cases fail it) and
the case's first failing predicate is `liveness`. This is itself the value-gate finding, recorded as
a plan-assumption correction and not as a hidden failure. The mutation was not altered, and no
predicate, control or bound was weakened, to find one the suite passes.

## Decision

Outcome: declared-not-run
Deciding gate: Cost (`max_d_real_pooled=3.24` > 3.0 and `projected_gate_s=3.37` > 2.0); the Value
gate is also not met because the named mutation is suite-covered and the case's first predicate is
`liveness`, not `initial`/`beacon-move`. Durability is met. Because not all three gates are met, the
decision is `declared-not-run`: the case stays local/scheduled and nothing is registered — no
inventory row, no `# -- libretro-objective` token, no suite wiring, no provenance file and no
registry row. The delegated `D59-01` row below records this outcome and its reversal evidence.

## Full gate

The declared-not-run branch was gated under both shell dialects after the exclusion row and the
COV-05 completion landed in one commit. Both ended `gate: PASS`.

```
sh   tools/gate.sh  (real 140.58 s): gate: PASS ... gates=175 lines=517 ... tests-expected=5202 tests-executed=5196 tests-skipped=6 tests-missing=0
dash tools/gate.sh  (real 146.23 s): gate: PASS ... gates=175 lines=517 ... tests-expected=5202 tests-executed=5196 tests-skipped=6 tests-missing=0
```

The expected movement is zero: a declared-not-run registers nothing, so the important-gate counts
stay at `gates=175 lines=517` and `tests-expected=5202`. Absence confirmed for this branch:
`runner-process.libretro.objective` is not in `data/expected/tests/runner-process.ids`, no
`# -- libretro-objective` token exists in `tests/runner-process-tap.sh`, and
`data/expected/libretro-objective.provenance.ids` does not exist. The case stays local/scheduled with
its COV-05 exclusion row in `data/expected/important-gates-excluded.ids`.

## Promotion controls

The decision is `declared-not-run`, so no case is registered and none of the four promotion
controls can apply. Each is recorded honestly rather than claimed:

- `tests-missing`: not-applicable: no case is registered.
- `tests-unlisted`: not-applicable: no case is registered.
- `judge-wrong-reason`: not-applicable: no case is registered.
- `libretro-cases`: not-applicable: no case is registered.

The non-promotion is cited by the `COV-05` exclusion row in
`data/expected/important-gates-excluded.ids`, and the unchanged gate figures confirm nothing moved:
`gates=175 lines=517` and `tests-expected=5202` under both `sh` and `dash`. No new control
directory, gate step or CI lane was added.
