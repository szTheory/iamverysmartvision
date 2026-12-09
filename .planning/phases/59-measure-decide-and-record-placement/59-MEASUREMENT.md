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
<!-- /measurement-rows -->

## Arm suite summaries and case verdicts

Each arm's own suite summary line is read from `$IVS_TEST_OUT_DIR/runner-process.txt`; the case
arm's verdict lines are read from its log. `dev` pair 1, base arm:

```
# suite=runner-process executed=200 skipped=3 failed=0
```

`dev` pair 1, base+case arm:

```
# suite=runner-process executed=200 skipped=3 failed=0
positive result=pass first=none case=runner-process.libretro.objective
suppressed-action result=reject first=score case=runner-process.libretro.objective
beacon-stall result=reject first=beacon-move case=runner-process.libretro.objective
video-blank result=reject first=initial case=runner-process.libretro.objective
audio-blank result=reject first=pcm-tone case=runner-process.libretro.objective
corrupted video-lane result=reject first=initial case=runner-process.libretro.objective
corrupted pcm-lane result=reject first=pcm-tone case=runner-process.libretro.objective
```
