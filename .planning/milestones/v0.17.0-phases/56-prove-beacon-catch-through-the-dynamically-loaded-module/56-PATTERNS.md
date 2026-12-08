# Phase 56: Prove Beacon Catch Through the Dynamically Loaded Module - Pattern Map

**Mapped:** 2026-12-07
**Files analyzed:** 4 recurring files
**Analogs found:** 4 / 4

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|-------------------|------|-----------|----------------|---------------|
| `tests/ivs_libretro_probe.c` | test harness | event-driven module callbacks; bounded request-response | Its `demo_live_run`, callback observers, and shared `demo_output_refusal` judge | exact extension point |
| `tests/runner-process-tap.sh` | test | request-response process control and output judging | `runner-process.libretro.frame`, `runner-process.judge.libretro-demo-output`, and Phase 55 ordinary-content cases | exact suite pattern |
| `data/expected/tests/runner-process.ids` | test inventory | batch inventory / result mapping | Existing Phase 55 libretro IDs in the same file | exact inventory pattern |
| `tests/CMakeLists.txt` | config | build-time target wiring and request-response test registration | The existing `runner-process` CTest and `ivs_libretro_probe` target | exact integration |

The feasibility-only driver and its temporary mutations/captures have no recurring-file analog by design. Keep them under task scratch or the build tree; do not register or commit them.

## Pattern Assignments

### `tests/ivs_libretro_probe.c` (test harness, callback stream)

**Analog:** `tests/ivs_libretro_probe.c`

This file is already the dynamic fake frontend. Its Phase 55 output observer shows how to count every callback, associate it with a bounded `retro_run` ordinal, validate frame geometry before reading pixels, and retain selected converted XRGB words (`on_video`, lines 109-135 and 156-240). The existing batch audio callback demonstrates an important gap: it currently counts frames but discards the PCM data, so callback count alone cannot satisfy the score-tone predicate.

**Existing audio callback pattern** (lines 242-254):

```c
static void on_audio(int16_t left, int16_t right)
{
  (void)left;
  (void)right;
  counts.audio_frames++;
}

static size_t on_audio_batch(const int16_t *data, size_t frames)
{
  (void)data;
  counts.audio_frames += (unsigned)frames;
  return frames;
}
```

For the recurring objective observer, follow the bounded per-call capture structure but retain the batch samples needed by the frozen PCM signature. Keep offered input, callback delivery, XRGB pixel evidence, and PCM evidence in separate fields and checks. Do not reuse the Lamp Tone coordinates, colors, call ordinals, or schedule as Beacon Catch expectations.

**Shared judge and live callback loop** (lines 1274-1322 and 1399-1432):

```c
static void demo_reset(void)
{
  memset(&demo, 0, sizeof demo);
  demo_current_call = 0u;
  demo_capture = 1;
  drive_active = 1;
  drive_joypad = 1;
  drive_port = 0u;
  drive_id = IVS_RETRO_DEVICE_ID_JOYPAD_B;
  drive_x = 0;
  drive_y = 0;
}

/* One comparator owns the expected callback words for both the test stand-in and the live module probe. */
static const char *demo_output_refusal(void)
{
  unsigned i;
  if (demo.run_calls != DEMO_HELD_CALL || demo.callbacks > DEMO_HELD_CALL || demo.outside_callbacks != 0u) {
    return "libretro-demo-output-bound";
  }
  for (i = 1u; i <= DEMO_HELD_CALL; i++) {
    if (demo.per_call[i] > 1u) {
      return "libretro-demo-output-bound";
    }
  }
  if (demo.bad_geometry != 0u) {
    return "libretro-demo-output-geometry";
  }
  if (demo.per_call[DEMO_IDLE_CALL] != 1u || demo.per_call[DEMO_HELD_CALL] != 1u ||
      demo.idle_witness != 1u || demo.held_witness != 1u) {
    return "libretro-demo-output-missing";
  }
  if (demo.idle_lamp0 == 0u && demo.idle_port1 == 0u && demo.idle_background == 0u && demo.held_lamp0 == 0u &&
      demo.held_port1 == 0u && demo.held_background == 0u) {
    return "libretro-demo-output-blank";
  }
  if (demo.idle_lamp0 != UINT32_C(0x002222AA) || demo.idle_port1 != UINT32_C(0x002222AA) ||
      demo.idle_background != UINT32_C(0x00000000) || demo.held_port1 != UINT32_C(0x002222AA) ||
      demo.held_background != UINT32_C(0x00000000)) {
    return "libretro-demo-output-pixels";
  }
  if (demo.key1_samples == 0u) {
    return "libretro-demo-output-input-sampling";
  }
  if (demo.held_lamp0 != UINT32_C(0x00AA2222)) {
    return "libretro-demo-output-input-transition";
  }
  return NULL;
}

for (call = 1u; call <= DEMO_HELD_CALL; call++) {
  demo.run_calls++;
  demo_current_call = call;
  api->run();
}
demo_capture = 0;
drive_active = 0;
refusal = demo_output_refusal();
```

Keep one comparator shared by the live positive and the live controls. `demo_standin` (lines 1324-1397) is a useful comparator self-control shape, but it fabricates callbacks and cannot prove Phase 56 feasibility. The required feasibility gate must use the actual loaded module in fresh sessions, with the frozen positive and all named controls. Freeze the schedule and converted predicates before the first positive run; if any live control cannot be distinguished, follow `56-NO-GO.md` and stop before recurring edits.

The existing `main` path uses `dlopen`/`dlsym` and registers the fake frontend callbacks (lines 1591-1640); `demo_live_run` drives `api->run()` directly (1399-1432). Extend the ordinary file-backed mode only after feasibility passes. No production memory/debug API is a pattern to copy.

### `tests/runner-process-tap.sh` (test, bounded process request-response)

**Analog:** `runner-process.libretro.frame` and `runner-process.judge.libretro-demo-output` in `tests/runner-process-tap.sh`.

Use the existing `run_one` wrapper (lines 348-368) for every child. It captures stdout/stderr, returns the exit status, and records whether the armed watchdog stopped the process. The CTest-provided module and probe paths are already validated as arguments; the ordinary frame case prepares a task-local system directory with the boot stub and explicitly leaves GROM absent (lines 4185-4204).

**Bounded process convention** (lines 348-368):

```sh
run_one() {
  _cwd=$1; _name=$2; shift 2
  case $1 in *.sh) set -- sh "$@" ;; esac
  _mark="$tmp/runs/$_name.hung"
  (cd "$_cwd" && exec "$@") > "$tmp/runs/$_name.out" 2> "$tmp/runs/$_name.err" < /dev/null &
  _pid=$!
  wdbad=0
  if ! wd_start "$_pid" "$_mark"; then
    wdbad=1
    kill -TERM "$_pid" 2> /dev/null
  fi
  wait "$_pid"
  rc=$?
  wd_stop
  hung=0
  if [ -f "$_mark" ]; then hung=1; fi
}
```

The Phase 55 judge case is the control pattern (lines 4880-4923): run a positive stand-in, require its complete witness line, run each declared negative through the same checker, reject timeout/unarmed/zero-exit controls, and match each negative to its named reason. For Phase 56, preserve that exactness but make the objective-specific controls fresh dynamic-module sessions rather than synthetic stand-in streams; keep callback liveness and the unrelated output lane visible as required by CONTEXT.md.

The recurring ordinary-content case should follow the existing lifecycle checks (lines 5015-5101): require the probe and module paths, prepare scratch inputs, invoke the probe through `run_one`, parse the complete pass record, and report findings for missing or malformed evidence. The script creates a unique `mktemp` directory and removes it from its EXIT trap (258-269); keep all generated cartridge/system/capture data within that scope or the build tree.

The case contract is emitted with `result <id>`, and a successful evidence token is appended as a TAP comment after the result (for example lines 5034-5045). Missing build arguments are findings, not skips. Reuse the current CTest arguments and process watchdog; do not create a second suite or a new CI lane for this phase by default.

### `data/expected/tests/runner-process.ids` (test inventory, batch mapping)

**Analog:** Existing Phase 55 libretro entries in `data/expected/tests/runner-process.ids` (lines 431-456), especially `runner-process.judge.libretro-demo-output` and `runner-process.libretro.lamp-tone-content-reload`.

Add one inventory row for each new recurring TAP result and place a concise comment directly above each row describing its positive or control contract and expected evidence token. Keep the inventory ID equal to the shell script's `result` ID. The current file distinguishes judge IDs (`runner-process.judge.*`) from module cases (`runner-process.libretro.*`); preserve that namespace split for the Beacon Catch positive and its self-control judge. The inventory is not a schedule or a source of callback constants: derive those from the frozen phase contract and source.

### `tests/CMakeLists.txt` (config, existing test registration)

**Analog:** `runner-process` registration and the `ivs_libretro_probe` target in `tests/CMakeLists.txt`.

The suite already receives the build-only module and probe as target paths, then executes the shell suite once. The probe target links the dynamic loader and remains separate from `ivs_core`, so its evidence flows through the loaded module.

**Existing registration and target pattern** (lines 779-799):

```cmake
add_test(NAME runner-process
  COMMAND sh "${CMAKE_SOURCE_DIR}/tests/runner-process-tap.sh" "${CMAKE_SOURCE_DIR}" "$<TARGET_FILE:ivs_run>"
          "$<TARGET_FILE:ivs_pack>" "${IVS_IMAGES_DIR}" "$<CONFIG>" "$<TARGET_FILE:ivs_flatwrap>"
          "$<TARGET_FILE:ivs_retro_shim>" "$<TARGET_FILE:ivs_host_harness>" "$<TARGET_FILE:ivs_inspect>"
          "$<TARGET_FILE:ivs_present>"
          "$<TARGET_FILE:ivs_retro_libretro>"
          "$<TARGET_FILE:ivs_libretro_shape>" "$<TARGET_FILE:ivs_libretro_probe>"
          "$<TARGET_FILE:ivs_libretro_input>" "$<TARGET_FILE:ivs_libretro_refusals>"
          "$<TARGET_FILE:ivs_asm>")
set_tests_properties(runner-process PROPERTIES SKIP_RETURN_CODE 77)

add_executable(ivs_libretro_probe ivs_libretro_probe.c "${PROJECT_SOURCE_DIR}/core/src/common/ivs_sha256.c")
target_include_directories(ivs_libretro_probe PRIVATE
  "${PROJECT_SOURCE_DIR}/host" "${PROJECT_SOURCE_DIR}/host/libretro" "${PROJECT_SOURCE_DIR}/core/src")
target_link_libraries(ivs_libretro_probe PRIVATE ivs_warnings ivs_san ${CMAKE_DL_LIBS})
```

The recurring case needs no new target or CTest registration if it reuses the existing probe. Keep the module and generated `.info` build-only; do not add install or release wiring.

## Shared Patterns

### Feasibility gate

**Source:** `56-CONTEXT.md` decisions; `56-RESEARCH.md` test-first order.
**Apply to:** all four recurring files.

First freeze the frame-call schedule, first-call alignment, deadline, XRGB pixel predicates, converted PCM signature and tolerance, callback-block expectation, and process/frame bounds. Then run a disposable positive plus fresh-session live controls through the actual dynamic module and one common bounded judge. Edit the recurring probe, runner script, inventory, CMake, or production adapter only after the positive and every control pass. On failure, record `56-NO-GO.md` with the missing witness and reopening evidence; do not weaken the predicate or add a RAM/debug API.

### Control and liveness conventions

**Source:** `tests/runner-process-tap.sh:348-368, 3941-3982, 4880-4923`; `tests/ivs_libretro_probe.c:1287-1322`.
**Apply to:** positive and control sessions.

Use the same bounded checker for positive and controls; require each control to fail for its named reason, while the required callbacks and unaffected output remain live. Keep run/callback/input/pixel/audio observations separate. The current Phase 55 judge is only a shape example: it covers Lamp Tone video and sampled input, and its batch audio hook does not inspect PCM samples.

### Build-only consumer boundary

**Source:** `tests/CMakeLists.txt:758-800`; `tests/runner-process-tap.sh:134-155`.
**Apply to:** probe integration and any CMake change.

Pass module/probe target paths explicitly from CMake, keep the probe dynamically loading the build-tree module without linking the core, and retain the one `runner-process` CTest owner. The module, `.info`, generated images, and task captures stay out of installation and release assets.

## No Analog Found

| File / activity | Role | Data Flow | Reason |
|-----------------|------|-----------|--------|
| Disposable Phase 56 feasibility driver, schedule trials, and mutation captures | temporary test tooling | callback stream / process request-response | This stage must remain disposable and outside recurring source, test inventory, and CMake until the frozen positive/control feasibility pass succeeds. |

## Metadata

**Analog search scope:** `tests/`, `tests/CMakeLists.txt`, `data/expected/tests/runner-process.ids`, Phase 56 context and research.
**Tracked analogs verified:** all four named recurring paths are git-tracked.
**Pattern extraction date:** 2026-12-07
