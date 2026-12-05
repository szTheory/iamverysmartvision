# Phase 47: Localize Missing Playfield Geometry - Pattern Map

**Mapped:** 2026-12-04
**Files analyzed:** 14 tentative paths or path families
**Analogs found:** 14 / 14

All analog paths below were verified as tracked source with `git ls-files`. The plan should narrow this list: Phase 47 localizes a defect and should not patch the core merely because a seam is suspected; a repair belongs to conditional Phase 48.

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|-------------------|------|-----------|----------------|---------------|
| `tests/asm/twins/<witness>.asm` (only if a new guest program is needed) | test fixture source | transform | `tests/asm/twins/diag-stic-1.asm` | strong |
| `fixtures/FX-<witness>/manifest.json` and `<witness>.listing.txt` (if a packable guest image is needed) | fixture metadata and test source | file I/O / transform | `fixtures/FX-diag-stic-1/manifest.json` and `diag-stic-1.listing.txt` | strong |
| `data/scenarios/<witness>.ivss` (if the current scenario is insufficient) | test scenario | batch guest run | `data/scenarios/diag-stic-fgbg-pass.ivss` | exact |
| `data/golden/<witness>.expect` | test oracle | batch predicates | `data/golden/diag-stic-fgbg-pass.expect` | exact |
| `data/video/frames/F-<witness>.frame` (only if a complete frame literal is useful) | expected test data | transform | `data/video/frames/F-D1.frame` | strong |
| `docs/video/<witness>-derivation.md` (if new pixels or timing need an audit trail) | technical documentation | transform | `docs/video/diag-stic-1-derivation.md` | strong |
| `tests/runner-process-tap.sh` (only if the runner's existing scenario/mutant path cannot express the live controls) | process test harness | process / streaming | the same file's `beacon_run_variant` and scenario-edit helpers | strong |
| `data/expected/runner-scenarios.ids` and `data/expected/tests/runner-process.ids` (if adding a recurring runner case) | test inventories | batch | rows for `diag-stic-fgbg-pass` | exact |
| `data/expected/important-gates.ids` (only if the check catches a distinct recurring failure worth keeping in the gate) | gate registry | batch | VID-04 card/frame and STIC mutant rows | strong |
| `tests/ivs_libretro_probe.c` (only if native pixels pass and callback geometry remains suspect) | frontend probe | callback stream | the existing `on_video` callback | exact |
| `tests/stic/stic_fetch.c` (only if the witness points to row-fetch timing) | unit test | event-driven | existing fetch schedule cases | exact |
| `tests/video/video_card.c` (only if the witness points to card decode/composition) | unit test | transform | existing card pixel cases | exact |

## Pattern Assignments

### `tests/asm/twins/<witness>.asm` and fixture listing/manifest

**Analogs:** `tests/asm/twins/diag-stic-1.asm`, `fixtures/FX-diag-stic-1/diag-stic-1.listing.txt`, and its manifest.

The current guest source explicitly distinguishes its twin from the hand listing and from the built image:

```text
tests/asm/twins/diag-stic-1.asm:8-13
; Test data, not a fixture: this source reproduces the hand-assembled listing
; fixtures/FX-diag-stic-1/diag-stic-1.listing.txt word for word ...
; It has no manifest and nothing builds an image from it.
```

The packable diagnostic listing says `tools/pack` builds the one-segment image only in the build tree (`fixtures/FX-diag-stic-1/diag-stic-1.listing.txt:9-19`). Its manifest records project origin, MIT license, allowed local/CI/repository/release use and the generated-image policy (`fixtures/FX-diag-stic-1/manifest.json:3-6,16-38,46`). If planning a new guest image, preserve this source/listing/manifest distinction and use only project-authored geometry. The existing assembly's card-write and marker pattern is at lines 36-50 and 76-87; its marker is written after the static frame setup, so it is not by itself proof of ongoing progress.

### `data/scenarios/<witness>.ivss`

**Analog:** `data/scenarios/diag-stic-fgbg-pass.ivss`.

```text
data/scenarios/diag-stic-fgbg-pass.ivss:17-21
capture video 0 1
run-to 150000 ticks stop halted
assert halted == yes
assert mem 02F0 == 03C5
assert mem 02F1 == 00FF
```

This is the runner-facing pattern for a bounded frame window plus guest-state assertions. It later checks exact pixels, display state, and frame count (`:29-38` and the remaining assertions). It is static and uses `content grom zero-grom` at line 15, so extend it only if the planned hypothesis needs sustained progress or a nonzero authored GROM/card pattern. Preserve bounded `capture video` and `run-to` values.

### `data/golden/<witness>.expect`

**Analog:** `data/golden/diag-stic-fgbg-pass.expect`.

```text
data/golden/diag-stic-fgbg-pass.expect:1-7
# tier: original-diagnostic
# oracle: independent-derivation
# scenario: diag-stic-fgbg-pass
# profile: intv-2609-ntsc-family-p1
# frame: 0 F-D1
```

The expected file documents derivation provenance and limits before asserting values. Its body mirrors the scenario's assert clauses in order (`:34-46`); target predicates name the meaning of each sample (`:47-70`), and frame hash plus `video count` are supplementary checks (`:71-73`). Keep exact target-pixel expectations tied to the authored derivation; a hash alone does not identify missing geometry.

### `data/video/frames/F-<witness>.frame` and derivation documentation

**Analogs:** `data/video/frames/F-D1.frame` and `docs/video/diag-stic-1-derivation.md`.

```text
data/video/frames/F-D1.frame:5-8
frame F-D1
tier original-diagnostic
oracle independent-derivation
rules CR-01 CR-02 CR-03 CR-04 CR-06 CR-08 CR-14 STIC-R13
```

The frame literal pins authored card words and patterns before the expected plane (`F-D1.frame:14-25`). The derivation document states it predates the program, scenarios and STIC code (`docs/video/diag-stic-1-derivation.md:3-6`) and explains coordinates/pixel colors from rules. Use this paired pattern only if a whole expected plane adds useful coverage beyond exact target pixels; create expected values before measuring the new witness and label shared-model limits honestly.

### Runner integration and negative controls

**Analogs:** `tests/runner-process-tap.sh`, `data/expected/runner-scenarios.ids`, `data/expected/tests/runner-process.ids`, and `data/expected/important-gates.ids`.

```sh
tests/runner-process-tap.sh:915-921
beacon_scenario_edit() {
  _be_name=$1; _be_old=$2; _be_new=$3; _be_dir="$tmp/beacon-$_be_name"
  [ "$(grep -Fxc "$_be_old" "$_be_dir/beacon-catch-objective.ivss" || true)" -eq 1 ] || return 1
  ...
}
```

The existing `strobe-suppressed` variant is a useful same-judge model: it must reject frame display and a marker while frame count still passes (`tests/runner-process-tap.sh:1046-1048`). A new witness should also have a deliberately stalled/non-producing stand-in if its liveness guard is new; the exact paired controls have no complete visual analog today.

If adding a recurring runner scenario, register the scenario row (`data/expected/runner-scenarios.ids:36-38`) and matching `runner-process.scenario.<id>` row (`data/expected/tests/runner-process.ids:138-141`). If a distinct persistent gate is justified, follow VID-04 registry rows for card, frame, judge and mutant evidence (`data/expected/important-gates.ids:283-311`). A one-off exploratory probe does not need CI inventory expansion.

### Conditional libretro callback observation

**Analog:** `tests/ivs_libretro_probe.c:on_video`.

```c
tests/ivs_libretro_probe.c:122-133
static void on_video(const void *data, unsigned width, unsigned height, size_t pitch)
{
  if (width != 0u && height != 0u) {
    counts.frames++;
  }
  if (data == NULL) {
    counts.null_frames++;
    return;
  }
```

The existing probe scans delivered pixels and reports global distinct-word count (`:134-161`), then requires multiple frames and non-null pixel pointers (`:1384-1401`). That is a liveness/palette-path baseline, not a target-geometry judge. Only extend it with the already frozen exact target predicate if native pixels pass and callback delivery is the next plausible boundary. Callback data is not a RetroArch presentation observation.

### Internal drill-down tests

**Analogs:** `tests/stic/stic_fetch.c` and `tests/video/video_card.c`.

`stic_fetch.c` checks rows already latched retain old words while later rows see new words (`:99-113`), with an explicit post-latch write case (`:149-175`). Use this seam only when guest writes and observed native output leave row timing ambiguous. `video_card.c` constructs expected 8×8 card patterns directly from rules and documents that the GROM is the zero image (`:2-6`); use it only after the end-to-end witness points at decode/composition. These unit tests do not replace guest-to-frame evidence.

## Shared Patterns

- Keep the derivation, guest program/listing, scenario predicates and measured run separate. Exact expected values must precede the witness run.
- A negative control must suppress the target geometry while guest progress and frames remain live; a second stand-in must stop progress or production and fail the same liveness judge.
- Start with native runner output. Probe STIC fetch/card internals only at the first suspect seam; inspect callback pixels only if native output passes.
- Keep authored output and owner-title output separate. No commercial ROM, captured frame or owner media hash belongs in this phase's tracked files.
- Existing indexes show how recurring cases join the runner inventories and gate registry; use a persistent gate only if it catches a distinct repeatable failure at useful cost.

## No Analog Found

No existing single witness combines a nonzero authored background card source, a moving guest progress marker, exact expected geometry, a live omission control, and a stalled-run control. The planner should compose these from the analogs above only if the source inspection shows the current static FGBG scenario cannot exercise the live hypothesis. There is no permitted repository analog for reproducing the owner's commercial BurgerTime scene; that remains outside scope.

## Metadata

**Analog search scope:** `tests/asm`, `fixtures/FX-diag-stic-1`, `data/scenarios`, `data/golden`, `data/video/frames`, `docs/video`, `tests/runner-process-tap.sh`, `tests/ivs_libretro_probe.c`, `tests/stic`, `tests/video`, and `data/expected`.
**Pattern extraction date:** 2026-12-04
