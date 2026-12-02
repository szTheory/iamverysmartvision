# Phase 39: Isolate the Black Frames - Pattern Map

**Mapped:** 2026-12-02
**Files analyzed:** 5 task-local artifact roles, including one conditional CPU-vector case
**Analogs found:** 5 / 5; the same-judge mutation harness has only a partial analog

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|-------------------|------|-----------|----------------|---------------|
| /tmp/g39-isolate-black-frames/probe.ivss (disposable scenario variant) | test | batch | data/scenarios/demo-lamp-tone-idle.ivss | exact |
| /tmp/g39-isolate-black-frames/capture.c (task-local Libretro callback recorder) | test | streaming | tests/ivs_libretro_probe.c | role-match |
| /tmp/g39-isolate-black-frames/raw-slots.bin (runner output) | test | file-I/O | runner/ivs_runner.h, runner/main.c | exact format |
| /tmp/g39-isolate-black-frames/judge.c (positive stream and mutated stand-ins) | test | transform | tests/cpu/cpu_vectors.c | partial |
| data/cp1610/vectors/<derived-case>.json (only if a CP-1610 instruction fault reproduces) | test | transform | data/cp1610/vectors/branch.json; tests/cpu/cpu_vectors.c | exact format |

No tracked capture, judge, scenario, test, gate, fixture, or dependency is prescribed by CONTEXT.md or RESEARCH.md. Keep the probe and its generated records under the task-owned temporary directory. The only conditional tracked addition named by the phase is an independently derived CPU vector, committed by itself before a supported core fix.

## Pattern Assignments

### /tmp/g39-isolate-black-frames/probe.ivss (test, batch)

**Analog:** data/scenarios/demo-lamp-tone-idle.ivss

The existing scenario already supplies the authored guest, bounded 13-frame stream, idle input, and assertion grammar. Make a temporary copy/variant to add one in-frame progress checkpoint per frame; do not edit the tracked scenario. Keep frame 0 as the undisplayed baseline and check active frames 1-12 individually.

**Scenario and checkpoint pattern** (data/scenarios/demo-lamp-tone-idle.ivss, lines 11-23):

~~~text
ivss 1
id demo-lamp-tone-idle
profile intv-2609-ntsc-family-p1
content exec boot-stub-2
content grom zero-grom
content cart lamp-tone.ivsc
capture video 0 13
capture psglog
capture audio
run-to 806568 ticks
assert halted == no
assert mem 02F0 == 03C5
assert mem 02F1 == 000D
~~~

**Per-frame observation syntax** (data/scenarios/demo-lamp-tone-idle.ivss, lines 30-39):

~~~text
assert frame 0 displayed == no
assert frame 1 displayed == yes
assert frame 12 displayed == yes
assert frame 1 hash == 269b8753dd3b8e011b3fc674e071664433ae997b5f05a8227f8569eb3a1e8e70
assert frame 6 hash == 269b8753dd3b8e011b3fc674e071664433ae997b5f05a8227f8569eb3a1e8e70
assert frame 12 hash == 269b8753dd3b8e011b3fc674e071664433ae997b5f05a8227f8569eb3a1e8e70
assert frame 6 pixel 51 35 == 1
assert frame 6 pixel 107 59 == 1
assert frame 6 pixel 50 45 == 0
assert video count == 13
~~~

The phase needs per-active-frame marker checks, not just these selected frame 6 markers or repeated hashes. docs/video/demo-lamp-tone-1-derivation.md lines 308-310 derives inside-lamp coordinates and the outside probe at (50,45); idle frames 1, 6, and 12 share the idle literal. Use each named marker plus the displayed flag at each active frame. Sample guest progress from a checkpoint sufficiently into each frame as described in the derivation (lines 22-30); do not infer progress from a frame hash.

**Raw-slot output contract** (runner/ivs_runner.h, lines 423-434):

~~~c
  /* Operator-only raw video output (plan 06-12, D-17; NULL: not requested). write_video_raw gets the frame
   * slots each slice delivered (header and rows exactly as the core wrote them, so the stream is
   * self-describing), in order, before the video chain check reads them. Returns 0, or nonzero on a write
   * error (harness-fail video-out); the byte bound is options.video_out_max_bytes (harness-fail
   * video-out-max-bytes). The library names no file: a scenario cannot ask for one. */
  int (*write_video_raw)(void *ctx, const uint8_t *bytes, size_t len);
~~~

runner/main.c lines 111-117 exposes the existing bounded --video-raw operator output. The slot header is written in core/src/stic/stic_frame.c lines 411-418: end tick, frame index, dimensions, displayed flag, then the indexed plane. Reuse that output and keep raw index values distinct from adapter colors.

---

### /tmp/g39-isolate-black-frames/capture.c (test, streaming)

**Analog:** tests/ivs_libretro_probe.c; use tests/host/ivs_host_harness.c for the immediate geometry/pitch guard shape.

The Libretro-shaped API callback has no frame id or tick. Count callbacks, validate layout before reading, and copy the needed pixel values inside the callback because the adapter reuses its XRGB buffer. Pair callback ordinal to raw-slot ordinal only after exact count equality is established.

The existing runner and adapter normally produce separate captures. Unless a throwaway, non-invasive single-run seam is established, drive the same authored scenario through equivalent runs and describe the join as ordinal alignment, not timestamp synchronization.

**Imports and boundary** (tests/ivs_libretro_probe.c, lines 67-76):

~~~c
#include <dlfcn.h>
#include <stdarg.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "common/ivs_sha256.h"
#include "libretro/ivs_libretro.h"
~~~

For a task-local harness, retain the dynamic-load shape: open the project module, resolve its own entry points, install callbacks, load the project-authored cart, drive the bounded run, then unload/deinitialize. tests/ivs_libretro_probe.c lines 1265-1304 shows this sequence. Auth and authorization do not apply to this local module harness.

**Module-open error pattern** (tests/ivs_libretro_probe.c, lines 1265-1269):

~~~c
  handle = dlopen(module, RTLD_NOW | RTLD_LOCAL);
  if (handle == NULL) {
    printf("-- FAIL libretro-probe-dlopen: %s\n", dlerror() == NULL ? module : dlerror());
    return 1;
  }
~~~

**Callback contract** (host/libretro/ivs_libretro.h, lines 151-153):

~~~c
/* One completed frame: XRGB8888 words at data, width by height, pitch bytes per row. data is
 * NULL for a frame the frontend already has (dupe), which this module only does when asked. */
typedef void (*ivs_retro_video_refresh_t)(const void *data, unsigned width, unsigned height, size_t pitch);
~~~

**Conversion and callback lifetime** (host/libretro/ivs_libretro.c, lines 461-475):

~~~c
  for (i = 0u; i < frames; i++) {
    const uint8_t *slot = libretro.video_buf + (size_t)(i * libretro.info.video_slot_bytes);
    const uint8_t *plane = slot + IVS_FRAME_HEADER_BYTES;
    size_t k;
    for (k = 0u; k < npix; k++) {
      uint8_t rgb[3];
      uint32_t entry = plane[k] == IVS_PIXEL_BLANK ? IVS_FRAMEPPM_PALETTE_ENTRIES - 1u : (uint32_t)plane[k];
      if (ivs_frameppm_palette(entry, rgb) != 1) {
        return 0;
      }
      libretro.xrgb[k] = ((uint32_t)rgb[0] << 16) | ((uint32_t)rgb[1] << 8) | (uint32_t)rgb[2];
    }
    if (libretro.video != NULL) {
      libretro.video(libretro.xrgb, w, h, stride * IVS_LIBRETRO_PIXEL_BYTES);
    }
  }
~~~

**Geometry/pitch guard shape** (tests/host/ivs_host_harness.c, lines 141-165):

~~~c
  c->frames++;
  c->plane_bytes += (uint64_t)w * (uint64_t)h;
  if (w != c->expect_width || h != c->expect_height) {
    c->geometry_bad = 1;
  }
  if (pitch_bytes % HARNESS_PIXEL_BYTES != 0u) {
    c->pitch_bad = 1;
    return;
  }
  stride = pitch_bytes / HARNESS_PIXEL_BYTES;
  if (stride < (size_t)w) {
    c->pitch_bad = 1;
    return;
  }
  c->geometry_ok++;
~~~

The host harness callback includes a context pointer; the Libretro callback does not. Adapt its validation to the actual API signature, copy each row using byte pitch, and keep callback pixels labeled as converted adapter output. runner/frame_export.c lines 1-15 explicitly defines the palette as arbitrary operator-preview colors, not STIC color data.

**Existing probe behavior to avoid copying** (tests/ivs_libretro_probe.c, lines 134-160): it accumulates distinct pixel words across all callbacks. That catches a wholly empty palette path, but a single blank active callback can be hidden by other frames. Capture each frame separately and check its expected markers.

---

### /tmp/g39-isolate-black-frames/raw-slots.bin (test, file-I/O)

**Analog:** runner/ivs_runner.h raw output callback and runner/main.c option contract.

Use the runner's own self-describing raw slots instead of inventing a binary format. Its slot checker in runner/runner_vchain.h lines 2-14 validates index continuity, geometry, flags, pixels, and tick spacing. Add phase-specific marker and progress assertions in the disposable judge; structural chain validity alone cannot reject one blank active frame.

---

### /tmp/g39-isolate-black-frames/judge.c (test, transform)

**Closest analog:** tests/cpu/cpu_vectors.c, lines 210-270. **No exact analog found** for one judge that accepts the positive stream and rejects all four required video stand-ins.

Use one assertion function for the real observation rows and for each mutation: missing slot, blank active marker, frozen progress, missing callback, and altered callback data/layout. Report the first failed predicate with frame/callback ordinal and expected/observed value. The CPU vector harness is a useful project test pattern for comparing complete observations and producing named diffs:

~~~c
  ivs_cmp_state(&v->expect, &s, &fail);
  ivs_cmp_memory(v, &fail);
  if (ivs_bus_actual.uninit_reads > 0u) {
    ivs_note("uninit-read: %u read(s) of never-initialised words, first at $%04X",
             (unsigned)ivs_bus_actual.uninit_reads, ivs_bus_actual.first_uninit_addr);
    fail = 1;
  }
~~~

Do not copy the existing Libretro probe's aggregate distinct-color predicate as the judge. Its positive case and mutations must flow through the same per-row checks, and a liveness/count guard must reject an empty stream.

---

### data/cp1610/vectors/<derived-case>.json (conditional test, transform)

**Analog:** data/cp1610/vectors/branch.json; runner: tests/cpu/cpu_vectors.c.

Only add this if the phase reproduces a CP-1610 instruction-sequence defect. Derive the red case independently from the project-owned source/derivation, put it alone in the pre-fix commit, and then prove that commit is an ancestor of the fix under W29. The vector format expects a documented source, instruction/program bytes, initial state, expected fields, and derivation. Existing branch vectors show that shape:

~~~json
{
  "schema_version": 1,
  "source": "SRC-gi-cp1600-um-1975",
  "group": "branch",
  "vectors": [
    {
      "id": "cpu.B.forward-zero",
      "row": "B",
      "kind": "source",
      "tier": "source-expectation",
      "cite": "Branch table, B row, pdf 54",
      "asm": "B $1002",
      "program": ["0200 1000 00 0000"]
    }
  ]
}
~~~

The faulted implementation file cannot be selected before the failing sequence is isolated. Do not pre-plan a core edit or copy a sibling emulator's behavior.

## Shared Patterns

### Keep observation layers separate

**Sources:** core/src/stic/stic_frame.c lines 411-418; host/libretro/ivs_libretro.c lines 461-475; host/libretro/ivs_libretro.h lines 151-153.

Store raw-slot tick/index/display/raw markers separately from callback ordinal/geometry/byte-pitch/converted markers. A callback has no tick or frame index, and callback receipt says nothing about later frontend presentation. Keep the report bounded to the adapter callback.

### Guard before comparing and keep the stream live

**Sources:** tests/host/ivs_host_harness.c lines 141-165; tests/ivs_libretro_probe.c lines 1382-1401.

Check non-null data, expected dimensions, pitch divisibility and minimum stride before reads. Require exactly 13 raw slots and one callback per slot. Each active frame needs its displayed flag and marker expectations; frame 0 is the expected undisplayed startup baseline.

### Reuse authored inputs and keep probe artifacts disposable

**Sources:** data/scenarios/demo-lamp-tone-idle.ivss lines 11-39; .planning/phases/39-isolate-the-black-frames/39-CONTEXT.md decisions.

Use the existing project-authored Lamp Tone content and scenario. Keep scenario edits, the recorder, snapshots, report, and mutations in the task temp directory. Do not register a test, gate, CI case, golden, control, fault, or dependency for this one-off diagnosis.

### Outcome and claim boundary

If the symptom does not reproduce, report the exact authored path, observations, and next discriminating observation without changing the core. The next observation is at a supplied callback-to-display boundary; no callback result proves what another frontend or a physical display showed.

## No Analog Found

| File | Role | Data Flow | Reason |
|------|------|-----------|--------|
| /tmp/g39-isolate-black-frames/judge.c same-judge mutation mechanism | test | transform | Existing tests have callback checks and independent alternate modes, but no per-frame raw/callback comparison with these four mutations through one judge. |
| Core source file for a possible instruction fix | controller | transform | The exact instruction and affected source file are unknown until a defect reproduces. |

## Metadata

**Analog search scope:** core/src/stic, core/src/cpu, runner, host/libretro, tests, data/scenarios, data/cp1610/vectors, and docs/video.
**Tracked-source gate:** all named source analogs were checked with git ls-files; each is tracked.
**Files scanned:** 13 candidate analog paths checked for tracking; 14 reference files read.
**Pattern extraction date:** 2026-12-02
