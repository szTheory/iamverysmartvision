# Phase 63: Classify the Reported Flicker - Pattern Map

**Mapped:** 2026-12-10
**Files analyzed:** 34 (14 new, 20 modified)
**Analogs found:** 34 / 34 (30 exact or role-match, 4 partial-match)

All analog paths below were checked with `git ls-files`; every one is tracked source.
No `.gsd/capabilities/` mirror path is named. Counts quoted from files are the counts
read today, and several have moved since `63-RESEARCH.md` was written (`tests/stic/stic.ids`
is 147 lines, not 116; `video.ids` 172, not 155; `runner-process.ids` 538, not 209).
Recompute counts from the files in the commit that moves them.

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|---|---|---|---|---|
| `fixtures/FX-diag-flicker-1/manifest.json` | config (fixture manifest) | transform | `fixtures/FX-diag-gram-1/manifest.json` | exact |
| `fixtures/FX-diag-flicker-1/flicker-vbl.asm` | fixture source (CP1610 program) | file-I/O (assembled) | `fixtures/FX-diag-gram-1/diag-gram-1.asm` + `fixtures/FX-diag-stic-2/diag-stic-2.asm` | exact (selector sub-pattern from diag-stic-2) |
| `fixtures/FX-diag-flicker-1/flicker-edge.asm` | fixture source (CP1610 program) | file-I/O (assembled) | `fixtures/FX-diag-gram-1/diag-gram-1-twin.asm` | exact |
| `fixtures/FX-diag-flicker-1/*.listing.txt` | generated artifact | transform | `fixtures/FX-diag-gram-1/diag-gram-1.listing.txt` | exact |
| `data/scenarios/diag-flicker-1-{steady,skip,late,early}.ivss` | test scenario | request-response | `data/scenarios/diag-gram-1-pass.ivss` | exact |
| `tests/stic/stic_access.c` (`stic.window.reg-edges`, `stic.judge.reg-window-edges`) | test (in-process) | request-response | `sa_window_gmem_edges` (same file); judge shape from `tests/stic/stic_disc.c` | exact |
| `tests/host/ivs_host_harness.c` (`--expect-frame`, `--flip-pixel`) | test binary | streaming / callback | `on_video` + mode parsing (same file) | exact |
| `tests/video/video_flicker.c` | test module (pure classifier) | transform | `tests/video/video_judge.c`, `tests/video/video_slot.c` | role-match |
| `tests/video/video_cases.h`, `tests/video/video_main.c` | build/suite registry | n/a | same files (existing section lists) | exact |
| `tools/flicker-probe.sh` | CLI tool (owner-local probe) | batch / file-I/O | `tools/disc-sweep.sh` | exact |
| `tests/flicker/reports/*.report` | test data (synthetic report) | file-I/O | `data/golden/*.expect` grammar + `judge()` in `tests/runner-process-tap.sh` | partial-match |
| `tests/runner-process-tap.sh` | test harness | process / batch | `check_host_empty` + host cases + disc-sweep block (same file) | exact |
| `tools/pack/CMakeLists.txt` | build config | batch | diag-gram-1 block (same file) | exact |
| `tests/CMakeLists.txt` | build config | n/a | `IVS_VIDEO_TEST_SOURCES` / `add_test(NAME runner-process ...)` | exact |
| `docs/video/diag-flicker-1-derivation.md` | docs (derivation) | n/a | `docs/video/diag-gram-1-derivation.md` | exact |
| `docs/video/flicker-classification.md` | docs (decision record) | n/a | `docs/handoffs.md` packet + `docs/video/diag-gram-1-derivation.md` | partial-match |
| `.planning/phases/63-.../63-DECISION.md` | docs (phase record) | n/a | `.planning/milestones/v0.4.0-phases/19-discriminating-the-display-path/19-DECISION.md` | role-match |
| `data/rights/displayed-table.json` | config (rights ledger row) | n/a | `data/rights/inspection-output.json` | exact |
| `docs/RIGHTS.md`, `data/expected/rights.ids` | docs + registry | n/a | existing table and rows | exact |
| `docs/owner-images.md` ("The flicker probe") | docs (operator page) | n/a | "The sweep probe" section, same file | exact |
| `docs/handoffs.md` (`## H63-1`) | docs (handoff packet) | n/a | `## D10-VID-08` packet, same file | exact |
| `data/expected/handoffs.ids`, `tools/check/steps/claims.sh` | registry | n/a | existing rows + `HANDOFF_IDS`/`HANDOFF_DISP` | exact |
| `data/expected/important-gates.ids`, `-count.ids`, `-excluded.ids` | registry | n/a | Phase 60/61/62 tail rows | exact |
| `data/expected/tests/{stic,video,runner-process,asm}.ids`, `fixtures.ids`, `listings.ids`, `runner-scenarios.ids` | registry | n/a | existing rows in each file | exact |
| `.planning/PROJECT.md` (D-111), `REQUIREMENTS.md`, `ROADMAP.md` | project record | n/a | D-110 row and existing FLK rows | exact |

## Pattern Assignments

### 1. `fixtures/FX-diag-flicker-1/manifest.json` (fixture manifest, transform)

**Analog:** `fixtures/FX-diag-gram-1/manifest.json` (lines 1-79)

The manifest is a flat JSON object with a fixed key set: `schema_version`, `id`, `kind`,
`committed`, `path`, `local_path`, `source`, `recipe`, `inputs`, `outputs`, `licence`,
`licence_evidence`, `copyright`, `notices`, `redistributable`, `allowed_use`,
`rights_review`, `derived_from`, `note`. The `manifests` step fails closed on a missing or
misspelled key, a digest mismatch, or committed bytes without effective `yes`.

**Header / provenance block** (lines 1-13):

```json
{
  "schema_version": 1,
  "id": "FX-diag-gram-1",
  "kind": "original-source",
  "committed": true,
  "path": "fixtures/FX-diag-gram-1/diag-gram-1.listing.txt",
  "local_path": null,
  "source": {
    "origin": "project-authored programs ... (plan 60-01, D60-01 to D60-05)",
    "pin": null,
    "accessed": null,
    "holder": "project contributors"
  },
```

**Recipe block** (lines 14-38) — the exact commands and every digest-bearing input:

```json
  "recipe": {
    "tool": "ivs_asm",
    "tool_version": "ivs_asm 1",
    "tool_sha256": "0db882e42a44d43ca84e4cd65ebdc529da5eb5f0c1af67a76b17151f46bbe793",
    "tool_licence": "MIT",
    "command": "ivs_asm fixtures/FX-diag-flicker-1/flicker-vbl.asm fixtures/FX-diag-flicker-1/flicker-vbl.listing.txt; ivs_pack --ivsc ...",
    "sources": [
      {"path": "fixtures/FX-diag-flicker-1/flicker-vbl.asm", "sha256": "..."},
      {"path": "tools/asm/asm.c", "sha256": "0db8..."},
      {"path": "tools/pack/pack.c", "sha256": "f760..."}
    ]
  },
```

**Outputs block** (lines 40-61): one entry per committed output (the two `.asm` and the two
`.listing.txt`), each with `path`, `sha256`, `size_bytes`.

**Licence / use block** (lines 62-77): `licence: "MIT"`, `licence_evidence.url: "LICENSE"`,
`redistributable: "yes"`, `allowed_use: ["local-test", "ci", "repo", "release"]`,
`rights_review: {"status": "author-attested", ...}`.

**Note block** (line 78): one long sentence that states the third-party attestation
(no glyph, font, tune, jingle, picture, EXEC call or graphics-ROM read; no controller read
unless the design needs it) and the D60-04 order of evidence ("the expected values were
derived by hand ... and committed ... before the first run"). Copy this sentence shape and
adapt the claims to the flicker guests: both *do* read `$01FE`, so say so and say why.

---

### 2. `fixtures/FX-diag-flicker-1/flicker-vbl.asm` and `flicker-edge.asm` (fixture source)

**Analogs:** `fixtures/FX-diag-gram-1/diag-gram-1.asm` (106 lines), `fixtures/FX-diag-stic-2/diag-stic-2.asm`
(selector), `fixtures/FX-diag-gram-1/diag-gram-1-twin.asm` (second image from one design)

**Header block** (diag-gram-1.asm lines 1-7) — `ivs_asm` reads the `# id:` line and `asm-tap.sh`
regenerates one case per `fixtures/*/*.asm`:

```asm
# id: diag-gram-1
# kind: cart
# profile: intv-2609-ntsc-family-p1
# window: 5000-50FF
# label: diag-gram-1, the display-off graphics-RAM witness
# entry: 5000
# stack: 0340
```

New ids must be unique (`flicker-vbl`, `flicker-edge`), each listing row must be added to
`data/expected/listings.ids`, and the `# window:` must match the assembled extent.

**Provenance and derivation comment** (lines 8-27) — state the plan/decision ids, that the
listing is generated and committed unedited, that the program is written from the derivation
only, and give the cycle arithmetic in the comment. This is the local version of D60-04.

**Constants block and reset entry** (lines 29-41):

```asm
ENTRY     EQU   $5000          ; cartridge reset entry (boot stub contract 1)
STROBE    EQU   $0020          ; display strobe, a write of any value
MODESEL   EQU   $0021          ; a write selects Foreground/Background mode
BACKTAB   EQU   $0200          ; first BACKTAB word (card cell row 0, column 0)
...
        ORG   ENTRY
        B     init
```

**Selector pattern** (`diag-stic-2.asm` lines 15-19, 34, 63-90) — the pattern CONTEXT mandates
("selected by the controller word read at `$01FE` as `diag-stic-2` does"):

```asm
; One program, one feature per run: the scenario word c0, read once at $01FE in the initialization, selects
; the scene sequence (A1). Selector low byte: FF idle, 7E mob, BE border, ...; any other value behaves as FF.
PORT0     EQU   $01FE          ; A1: the port of the scenario word c0
...
        MVI   V_SEL, R1
        CMPI  #$007E, R1
        BZE   s_mob
        ...
        CLRR  R2               ; any other value behaves as FF: scene 0
```

For the flicker images the selector word chooses steady / skip / late / early. `flicker-vbl` is
contract 2 (interrupt-driven: `# entry: 5000`, `ISR` at `$5004` as `diag-stic-2.asm` lines 31-32);
`flicker-edge` is contract 1 (non-interrupt, like `diag-gram-1.asm`). The `$0020` write offset is
what the five limbs separate, so each program's header comment must state the stamp in cycles and
ticks.

**Delay idiom** (diag-gram-1.asm lines 47-56; derivation `15N + 6`):

```asm
        MVII  #300, R1         ; 4,506 cycles: past the 3,780-cycle graphics-memory window
dly0:   DECR  R1
        BNZE  dly0
```

**Direct vs indirect writes** (diag-gram-1.asm lines 50-53): `$0020` is inside the 10-bit direct
field (`MVO R0, STROBE`, access offset 6 cycles); anything above `$03FF` needs
`SDBD; MVII #addr, R2; MVO@ R0, R2` (offset 4 cycles). The register window is `$0020`, so the
flicker guests can use the 6-cycle direct form.

**Halt / liveness** (lines 64-67): `HLT` then `TSTR R0`, so the halt is stable and the scenario's
`assert halted == yes` is deterministic.

---

### 3. `fixtures/FX-diag-flicker-1/*.listing.txt` (generated listing)

**Analog:** `fixtures/FX-diag-gram-1/diag-gram-1.listing.txt` (lines 1-30)

Committed verbatim from `ivs_asm`; `asm-tap.sh` (`tests/asm-tap.sh:420-459`) reassembles every
source and requires byte equality, and `ivs_pack --dump-words` must agree on both.

```
# id: diag-gram-1
# kind: cart
...
# generated by ivs_asm from fixtures/FX-diag-gram-1/diag-gram-1.asm; edit the source, not this file
# sym: init 5002
5000 0200 1000 00 0000 B B $5002 -> 5002
```

Never hand-edit. A wrong source/listing pair fails `asm.regen-<id>` with a diff.

---

### 4. `data/scenarios/diag-flicker-1-{steady,skip,late,early}.ivss` (test scenario, request-response)

**Analog:** `data/scenarios/diag-gram-1-pass.ivss` (30 lines)

Header comment naming plan/requirement/decision ids, then the directive block:

```
ivss 1
id diag-gram-1-pass
profile intv-2609-ntsc-family-p1
content exec boot-stub
content grom zero-grom
content cart diag-gram-1.ivsc
capture video 0 3
run-to 60736 ticks
assert mem 38D0 == 0080
...
assert frame 0 displayed == no
assert frame 1 displayed == yes
assert frame 1 pixel 0 0 == 1
assert frame 1 pixel 1 0 == 0
```

**Content/assert conventions the flicker scenarios must follow:**

- `content exec boot-stub` (contract 1) for `flicker-edge`; `content exec boot-stub-2` for
  `flicker-vbl`, as `data/scenarios/demo-lamp-tone-idle.ivss:14` does.
- `capture video <first> <count>`; count at most 16 (`IVS_SCN_CAPTURE_VIDEO_MAX`, `runner/ivs_runner.h:114`),
  asserts at most 64 (`IVS_SCN_MAX_ASSERTS`, `:111`). Four frames × two asserts is well inside.
- The pixel form is `assert frame <k> pixel <x> <y> == <index>` (diag-gram-1-pass lines 28-29;
  demo-lamp-tone-idle lines 36-38). Use one content-vs-border pixel per frame as CONTEXT mandates.
- `assert frame <k> displayed == yes|no` reads the slot header flag (`IVS_FRAME_F_DISPLAYED`).
- No frame hash may be an expectation (CONTEXT: "No frame hashes as expectations"). Hashes
  appear only in the idle scenario as repeatability (`demo-lamp-tone-idle.ivss:33-35`).
- A scenario with a `content <role> user` line is refused every derived output
  (`runner/main.c:768-791`) and the `golden` step refuses its golden; none of the four flicker
  scenarios names a user role.

---

### 5. `tests/stic/stic_access.c` — `stic.window.reg-edges` and `stic.judge.reg-window-edges`

**Analog:** `sa_window_gmem_edges` (`tests/stic/stic_access.c:226-285`) and the `sa_bus` seam
(`:46-65`)

**The seam** (lines 46-65) — an access stamped at a chosen tick, no guest:

```c
/* An access through the machine's bus wrapper at a chosen stamp, without a guest: the unit starts at unit_start and the
 * access is offset 0 of it, so the stamp is unit_start + the profile's access strobe ticks. */
static ivs_bus_reply sa_bus(ivs_ms_inst *x, uint64_t unit_start, uint8_t kind, uint16_t addr, uint16_t data)
{
  struct ivs_machine *im = sa_im(x);
  ivs_machine_bus_ctx c;
  ivs_cp1610_access a;
  memset(&c, 0, sizeof c);
  c.m = im;
  c.unit_start_tick = unit_start;
  c.ticks_per_cpu_cycle = ivs_profile_get(im->profile)->ticks_per_cpu_cycle;
  c.psg = ivs_psg_params_get(im->profile);
  c.stic = ivs_stic_params_get(im->profile);
  c.sink = NULL;
  ...
  return ivs_machine_bus(&c, &a);
}
```

**The case shape** (lines 232-285) — reset per limb, every tick a relation to the params:

```c
static int sa_window_gmem_edges(void)
{
  ...
  p = ivs_stic_params_get(im->profile);
  for (k = 0u; k < 3u; k++) {
    uint64_t at = (uint64_t)p->gmem_window_ticks + (uint64_t)k - 1u;
    uint64_t start = at - p->access_strobe_ticks;
    SC_CHECK(ivs_machine_reset(x.m, IVS_RESET_POWER_ON) == IVS_OK);
    SC_CHECK(im->stic.display_latch == 0u);
    (void)sa_bus(&x, start, IVS_ACC_WRITE, 0x3801u, 0x00ABu);
    SC_CHECK(im->mem.gram[1] == 0x00ABu);
    SC_CHECK(im->stic.blocked_writes == 0u);
  }
  ...
  /* Display-on limb: arm the display inside the register window, then the edge is exactly the table tick. */
  ...
  (void)sa_bus(&x, 0u, IVS_ACC_WRITE, 0x0020u, 0u);
  SC_CHECK(im->stic.display_latch == 1u);
  (void)sa_bus(&x, start, IVS_ACC_WRITE, 0x3801u, 0x00ABu);
}
```

**What the new case does** (per CONTEXT): the register window is `[S_k, S_k + reg_window_ticks)`,
write stamps are multiples of 4, and the five limbs are `S_1 - 4`, `S_1`, `S_1 + 7996`,
`S_1 + 8000`, `S_1 + 8004` where `S_1 = p->frame_ticks` (frame 1). Every tick must be written as a
relation (`(uint64_t)p->frame_ticks - 4u`, `(uint64_t)p->frame_ticks + (uint64_t)p->reg_window_ticks - 4u`, …),
never as `59736`/`8000` literals. Assert `im->stic.blocked_writes` and `im->stic.display_latch`
at each limb, and assert the stored `$0020` value stays 0 (`mem.stic_reg[0x20] == 0u`, see
`sa_strobe` line 533).

**Judge shape** — `stic_disc.c` is the closest judge idiom (`sd_judge_gram_store_old_close`,
lines 1529-1559). It copies the generated params and flips exactly one field so the blocked pole
must move:

```c
  old = *p;
  old.access_gating_when_off = IVS_STIC_BLANK_GROM_READ; /* selector 2: the exact pre-Phase-61 shipped policy */
  ...
  if (o.word == SD_GRAM_STORE_VALUE && o.blocked == 0u) {
    ivs_test_diag("judge-vacuous: ...");
    return IVS_TEST_FAIL;
  }
  if (!(o.word == 0u && o.blocked == 1u)) {
    ivs_test_diag("judge-wrong-reason: word %04X blocked %u", (unsigned)o.word, (unsigned)o.blocked);
    return IVS_TEST_FAIL;
  }
```

`stic.judge.reg-window-edges` must do the same for the register window: run the same helper under a
stack copy of the params with `access_gating_when_off = 0` (the test-only broad alternate), require
the before-open limb to become accepted, and emit `judge-vacuous` if it stays blocked and
`judge-wrong-reason` for any other limb. This is what makes FLK-02 registerable — a `mutant` row
resolves only through `<suite>.judge.<slug>`/`<suite>.mutant.<slug>`
(`tools/check/steps/important-gates.sh:234-237`).

**Registration** — append to `ivs_stic_access_cases[]` (lines 657-685; the table is
`{id, function, NULL}`) and add both ids to `data/expected/tests/stic.ids` in the same commit.

---

### 6. `tests/host/ivs_host_harness.c` — `--expect-frame <path>` and `--flip-pixel <frame> <x> <y>`

**Analog:** the same file. Do not invent a second harness.

**Constants and host state** (lines 33-44, 100-118) — add the expected plane to the host struct:

```c
#define HARNESS_FRAME_CALLS 13u
...
typedef struct harness_host {
  unsigned frames;
  ...
  unsigned mode;
  int geometry_bad;
  int pitch_bad;
  int palette_bad;
  int poll_backwards;
} harness_host;
```

**Mode parsing** (lines 338-350) — the existing pattern is `argc == 4 && strcmp(argv[3], "...")`;
new modes with arguments widen the arity, and the usage line is in the refusal:

```c
  if (argc == 4 && strcmp(argv[3], "--empty-poll") == 0) {
    mode = HARNESS_MODE_EMPTY;
  } else if (argc == 4 && strcmp(argv[3], "--schedule-full") == 0) {
    mode = HARNESS_MODE_SCHEDULE_FULL;
  } ...
  } else if (argc != 3) {
    printf("usage: ivs_host_harness <shim-path> <content-dir> [--empty-poll | --schedule-full | "
           "--schedule-long | --refused-load]\n");
    return 1;
  }
```

Add `HARNESS_MODE_EXPECT 5u` (argc 5: `--expect-frame <path>`) and `HARNESS_MODE_FLIP 6u`
(argc 8: `--flip-pixel <path> <frame> <x> <y>`), and extend the usage string. Both share the
`--empty-poll` input behavior: `on_poll` (lines 200-257) must return 0 for both modes, exactly as
for `HARNESS_MODE_EMPTY`, and both `HARNESS_MODE_EMPTY` conditionals - the drive (line 534-535:
one `api.run(HARNESS_LAST_TARGET)`) and the post-drive poll check (line 574: require
`host.poll_events == 0`) - must include the two modes, or the six-event `harness_script` perturbs
the idle stream and the input-words limb reports a missing script. The flip mode takes the
plane path for the same reason the expect mode does: the host cases run with a scratch cwd, so a
repo-relative literal cannot resolve and the index at the flipped coordinate must come from the file.

**Palette lookup the equality must use** (`runner/frame_export.h:21,28`):

```c
#define IVS_FRAMEPPM_PALETTE_ENTRIES 17u
int ivs_frameppm_palette(uint32_t i, uint8_t rgb[3]);
```

**`on_video`** (lines 141-191) — it already walks every delivered pixel and checks palette
membership. Keep that loop and add the expected-plane comparison inside it:

```c
  for (row = 0u; row < h; row++) {
    for (col = 0u; col < w; col++) {
      uint32_t px = xrgb[(size_t)row * stride + (size_t)col];
      ...
      if ((((uint32_t)rgb[0] << 16) | ((uint32_t)rgb[1] << 8) | (uint32_t)rgb[2]) == px) {
        matches++;
      }
    }
  }
```

The new equality compares `px` against `ivs_frameppm_palette(expected_index)` at each
`(col,row)`; the expected index is 0 for frame 0 and the F-S1 symbol otherwise. Fail with the
first mismatch and the detail CONTEXT requires: frame/x/y/index/expected/got (the `fail(key, detail)`
helper at lines 133-139 and the `printf("fail %s %s\n", ...)` convention).

**F-S1 parsing** (see `data/video/frames/F-S1.frame:1-6,34+`): strip spaces, require exactly
160 symbols of `0-9A-F-` per row, take the first 159 hex digits, drop the cut-off `-`, exactly 96
rows, fail closed on anything else. `-` is the cut-off pixel and is not published; the grammar
comment says so. Do not include a width of 160 in the comparison.

**`--flip-pixel <path> <frame> <x> <y>`** loads the F-S1 plane from `<path>` (the same path
`--expect-frame` takes) and replaces one delivered word with `(plane_index_at(x,y) + 1u) % 16u`,
so palette membership still passes while equality fails. Recommended coordinate from RESEARCH
Open Question 4: frame 6, x=51, y=35, where the plane index is 1, compared against index 2 (the
idle scenario asserts index 1 there, `demo-lamp-tone-idle.ivss:36`). The control proves the
equality judge can fail; it is not a second expected plane.

**Require 13 callbacks** before comparing (`host.frames == 13u`, printed as `frames %u` at line
564) so a run that delivered nothing cannot pass on a comparison of nothing — the same
non-vacuity rule `check_host` enforces at the shell layer.

---

### 7. `tests/video/video_flicker.c` (pure classifier, transform)

**Analogs:** `tests/video/video_judge.c` (58 lines; the case-table + corrupted-input idiom) and
`tests/video/video_slot.c:118-130` (the `displayed` flag reading).

**File header and check macro** — every video family file opens with an SPDX line and a long
comment naming plan/requirement/decision ids, then includes `video_cases.h`; the family check
macro is `VC_CHECK` (`video_cases.h:17-23`), defined once in the header, not per file.

**Input shape.** Define a bounded vector struct (counts only; no strings, no allocation,
no file I/O), for example:

```c
typedef struct vfr_vector {
  uint32_t n;
  uint8_t observed[64];  /* 0 blank, 1 content; IVS_SCN_MAX_ASSERTS is 64 */
  uint8_t expected[64];
  uint8_t has_expected;
} vfr_vector;
```

**Verdict schema** (CONTEXT, exact key names): `frames`, `blank`, `content`, `missing`,
`blank_runs`, `content_runs`, `transitions`, `first_blank`, `last_blank`, `terminal_blank`,
`pattern`, `match`, `flags`. `pattern` is a compact per-frame code string over the observed vector
in a fixed 65-byte buffer: one character per index, `B` blank, `C` content, `M` missing,
NUL-terminated at the count, so `blank,content,content,content` is `BCCC`. Emit them as one
diag/print line per classification in authored mode.

**Decision rule per index** (CONTEXT, implement in this order):

```text
missing expected content                  -> dropped-frame
blank expected content, all later blank   -> stalled-transition
blank expected content, content later     -> extra-blank
content expected blank                    -> unexpected-content
otherwise                                 -> none
```

**Judge idiom** (`video_judge.c:13-28`) — the positive passes first, then one corruption per
named flag:

```c
  VC_CHECK(f != NULL);
  vf_render_frame(f, vj_got);
  vf_expected(f, vj_exp);
  VC_CHECK(vf_first_diff(...) == -1); /* the control passes */
  ...
    VC_CHECK(vf_first_diff(...) == (long)(y * VF_PLANE_W + 5u));
```

For the three flicker judges, each constructs a corrupt vector and requires the classifier to
report exactly its flag; a pass is `judge-vacuous` and another flag is `judge-wrong-reason`
(the `ivs_test_diag` strings are the vocabulary, see `stic_disc.c:429-434`).

**Case table** (`video_judge.c:53-58`):

```c
const ivs_test_case ivs_video_flicker_cases[] = {
    {"video.flicker.steady", vfr_steady, NULL},
    {"video.judge.flicker-extra-blank", vfr_judge_extra_blank, NULL},
    {"video.judge.flicker-dropped-frame", vfr_judge_dropped_frame, NULL},
    {"video.judge.flicker-stalled-transition", vfr_judge_stalled_transition, NULL},
};
const size_t ivs_video_flicker_count = sizeof ivs_video_flicker_cases / sizeof ivs_video_flicker_cases[0];
```

**Section cap warning** — `video_main.c:12-13` declares `VIDEO_MAX_SECTIONS 16u` and has 15
sections today, with no runtime check in `video_add` (`:24-30`). Adding one family fits exactly.
Do not add a second new family in this phase; add the ids to the existing family instead.

---

### 8. `tools/flicker-probe.sh` (owner-local probe, batch/file-I/O)

**Analog:** `tools/disc-sweep.sh` (145 lines) — copy its shape, not a new containment rule.

**Header block** (lines 1-42) — state, in order: what the probe is, that it is NOT a gate step,
what its output is and is not (never evidence, never a claim, never committed), the usage line,
the environment rule, the refusal order, the skip, the exit codes and the bounds. The first
sentences are the rights statement:

```sh
#!/bin/sh
# SPDX-License-Identifier: MIT
# Owner-local display-path sweep probe (plan 19-02, VID-07, criterion 5; docs/owner-images.md). NOT a gate step: the gate never passes it an
# image and CI never runs it. ...
# Usage: sh tools/disc-sweep.sh [--preset dev|release] [--max-runs <n>] --out <output> <exec> <grom>
```

**Prologue** (lines 43-49):

```sh
LC_ALL=C; export LC_ALL
unset CDPATH
die() { printf 'disc-sweep: %s\n' "$1" >&2; exit 2; }
[ -z "${CI:-}" ] && [ -z "${GITHUB_ACTIONS:-}" ] || die 'refusing to run in CI (CI or GITHUB_ACTIONS is set): owner images are never used there'
usage='usage: disc-sweep.sh [--preset dev|release] [--max-runs <n>] --out <output> <exec> <grom>'
case $0 in */*) here=${0%/*} ;; *) here=. ;; esac
root=$(cd -P -- "$here/.." 2> /dev/null && pwd -P) || die 'cannot find the repository root'
```

**Argument parsing** (lines 56-66) — `while`/`case`, `--opt` requiring a value, a final arity
check, then `preset` validated by `case`.

**Image location rule** (lines 68-74) — physical directory, `refs/` only, no blind write:

```sh
for p in "$ex" "$gr"; do
  case $p in */*) d=${p%/*} ;; *) d=. ;; esac
  d=$(cd -P -- "${d:-/}" 2> /dev/null && pwd -P) || continue
  case $d/ in "$root/refs/"*) ;; "$root/"*) die "an image is inside the work tree outside refs/: $p" ;; esac
done
```

**Output location rule** (lines 75-83) — the same `cd -P` comparison for the output's parent; an
unresolvable parent is a refusal.

**Bounds** (lines 84-96) — a fixed list, a count asserted once next to the list, a user cap that
truncates (not resamples), an above-bound value refused before any run or output.

**Skip** (lines 97-101):

```sh
if [ ! -e "$ex" ] && [ ! -e "$gr" ]; then
  printf 'SKIPPED disc-sweep: no operator images (D11)\n'
  exit 77
fi
```

**Runner/scenario resolution and temp dir** (lines 102-112) — build-tree binary and scenario must
exist; `mktemp -d` honours `TMPDIR`; a TMPDIR inside the tree is refused; traps remove it.

**Table header and rows** (lines 113-144) — the header states the cap, the list length and the
bounds; rows hold only counts/flags. This probe must hold `frame <k> displayed <yes|no|->` and
nothing else (no digest, no size, no path, no name — CONTEXT requires exactly this).

**Batching rule (new, from RESEARCH Pattern 1)** — a run captures at most 16 frames and holds at
most 64 asserts. So cover `[16b, 16b+16)` per batch: write a temporary copy with
`capture video <16b> 16`, `run-to <16(b+1)> frames`, and `assert frame k displayed == yes` for
the window; repeat from power-on. The awk rewrite of the template (lines 133-137) is the idiom
for producing the temporary scenario, and `--classify` reads a named synthetic report without an
image (mode-scoped CI refusal: `run` mode refuses CI, `classify` mode does not). The temp report is
trap-removed, so the durable artifact the owner keeps is the table under `refs/`; classify mode is
for the committed synthetic reports only, never for an owner run.

---

### 9. `tests/flicker/reports/*.report` (synthetic report fixtures, file-I/O)

**Analog:** `data/golden/demo-lamp-tone-idle.expect` (assert-line grammar) plus the report grammar
the suite judges (`tests/runner-process-tap.sh:383-405`, `tests/runner/runner_exec.c:419-425`).

There is no committed `.report` fixture today; these are new. Keep them small, synthetic, and
image-free. Shape, from the suite's own judge:

```text
ivsr 3
step.1.assert.1 pass frame 0 displayed == yes got yes
step.1.assert.2 pass frame 1 displayed == yes got yes
report.end 3
```

Rules the probe's `--classify` parser must enforce (fail closed, V5): first line `ivsr 3`, last
line `report.end <n>` with `n` = lines before it, one `step.<k>.assert.<j> <pass|fail> ... got
<word>` per line, and `got -` means the assert never ran (`not-run`). A malformed report is a
`fail` line, never a guess. This is the synthetic test grammar only: a real runner report carries
`scenario.id`, `outcome`, `exit.code` and `digest.*` lines, so the owner never feeds one to classify
mode; the owner applies the zero-blank drop rule to the durable table instead.

Register these fixtures where test data normally lives (the `fixtures.ids` set is for
manifest-bearing fixtures only; these are test inputs under `tests/`, so they need no manifest).
Wire their cases into `runner-process.ids` and the suite block below.

---

### 10. `tests/runner-process-tap.sh` (test harness, process/batch)

**Analog:** the same file — three blocks to copy.

**File header** (lines 1-157) — every new case block starts with a comment naming plan/requirement
ids, then states exactly what the case asserts and which limb can fail. Append the phase's
paragraph rather than rewriting the header.

**Image copy list** (line 288) — add the two new images, or the suite fails at start:

```sh
for f in boot-stub.exec boot-stub-2.exec diag-cpu-1.ivsc diag-ctrl-psg-1.ivsc diag-stic-1.ivsc lamp-tone.ivsc diag-stic-2.ivsc beacon-catch.ivsc mob-collision-objective.ivsc diag-gram-1.ivsc diag-gram-1-twin.ivsc; do
  cp "$images/$f" "$content/$f" || { ...; exit 1; }
done
```

New entries: `flicker-vbl.ivsc`, `flicker-edge.ivsc`. The four scenarios are found through
`data/expected/runner-scenarios.ids`, so no separate list.

**Case skeleton** (host.empty-poll, lines 3673-3696) — reset `ok`, clear `$tmp/why`, fail with
`why <token> <text>`, end with `result <id>`:

```sh
: > "$tmp/why"
ok=1
if [ -z "$harness" ]; then
  ok=0; why host-empty-poll 'the eighth argument (ivs_host_harness) is missing: the empty-poll case cannot be run'
else
  run_one "$tmp" host-empty "$harness" "$shim" "$content" --empty-poll
  if [ "$hung" -eq 1 ] || [ "$rc" -ne 0 ]; then
    ok=0
    why host-empty-run "exit $rc, hung $hung: $(sed -n 's/^fail //p' "$tmp/runs/host-empty.out" | head -n 1)"
  elif ! check_host_empty "$tmp/runs/host-empty.out"; then
    ok=0
  fi
  if [ -n "${IVS_TEST_OUT_DIR:-}" ]; then
    cp "$tmp/runs/host-empty.out" "$IVS_TEST_OUT_DIR/host-empty.out" || exit 1
  fi
fi
result runner-process.host.empty-poll
```

For `runner-process.host.delivery-1to1` and `runner-process.judge.host-delivery-1to1`, run the
harness with `--expect-frame "$root/data/video/frames/F-S1.frame"` and
`--flip-pixel "$root/data/video/frames/F-S1.frame" 6 51 35`, require exit 0 / nonzero
respectively, and judge the printed lines with
`host_field` (`:3534-3542`):

```sh
host_field "$_f" 'frames 13' host-delivery-1to1 || ok=0
```

The judge case must fail for the named coordinate: grep the `fail` line for
`frame 6 ... x 51 ... y 35` (or whatever exact detail the harness prints) and record
`judge-vacuous` if the flip run exits 0, `judge-wrong-reason` if it fails at another frame or
coordinate.

**Probe containment block** (disc-sweep, lines 3306-3415) — copy this shape wholesale for
`flicker-probe`:

```sh
ds_scratch() {
  sr=$(mktemp -d "$tmp/disc-sweep-root.XXXXXX") || exit 1
  mkdir -p "$sr/tools" "$sr/data/scenarios" "$sr/build/release/runner" "$sr/refs" || exit 1
  cp "$root/tools/disc-sweep.sh" "$sr/tools/disc-sweep.sh" || exit 1
  cp "$scen/disc-sweep-probe.ivss" "$sr/data/scenarios/disc-sweep-probe.ivss" || exit 1
  ln -s "$ivs_run" "$sr/build/release/runner/ivs-run" || exit 1
}
ds_img() { dd if=/dev/zero of="$1" bs="$2" count=1 2> /dev/null || exit 1; }
ds_run() { ... run_one "$tmp" "ds-$_dn" env "CI=$_dc" "GITHUB_ACTIONS=$_dg" "TMPDIR=$ds_tmpd" sh "$sr/tools/disc-sweep.sh" "$@" ; }
```

Three cases to mirror: `ci-refusal` (both env vars, then `GITHUB_ACTIONS` alone, exit 2 and one
line), `output-tree` (literal, `..` and symlink spellings refused, the `refs/` write accepted and
non-empty, and no digest-shaped token: `! grep -q -E '[0-9a-f]{64}'`), `bound` (above-bound
refused before any run and before output; a cap honoured in list order; skip 77). For the flicker
probe add a fourth: `classify` mode over every synthetic report (steady flags none; extra-blank,
dropped-frame and stalled-transition each exactly their named flag; malformed refuses with `fail
report` and exit 1), with a stand-in report whose flags are wrong so the classifier must fail for
its named reason.

**Helpers to reuse, do not duplicate:** `run_one` (`:351-368`), `why` (`:376`), `judge`
(`:383-...`), `result` (`:716-730`), `check_host` (`:3498-3505`), `check_digest_lines`
(`:3421-3437`), `host_field` (`:3534-3542`).

---

### 11. `tools/pack/CMakeLists.txt` (build config, batch)

**Analog:** the diag-gram-1 block (lines 122-146) and `add_custom_target(ivs_images ...)` (lines 163-166)

Two custom commands, one per image, each with an upper-case variable triplet and a
`PARENT_SCOPE` export so `tests/CMakeLists.txt` can depend on it:

```cmake
# Plan 60-01 (D60-01): the display-off graphics-RAM witness and its display-on twin; both listings are
# generated by ivs_asm from fixtures/FX-diag-gram-1 and committed, recipes in their manifests. The images
# stay in the preset build tree.
set(IVS_DIAG_GRAM_1_LISTING "${PROJECT_SOURCE_DIR}/fixtures/FX-diag-gram-1/diag-gram-1.listing.txt")
set(IVS_DIAG_GRAM_1_IVSC "${IVS_IMAGES_DIR}/diag-gram-1.ivsc")
set(IVS_DIAG_GRAM_1_IVSC "${IVS_DIAG_GRAM_1_IVSC}" PARENT_SCOPE)

add_custom_command(
  OUTPUT "${IVS_DIAG_GRAM_1_IVSC}"
  COMMAND "${CMAKE_COMMAND}" -E make_directory "${IVS_IMAGES_DIR}"
  COMMAND ivs_pack --ivsc "${IVS_DIAG_GRAM_1_LISTING}" "${IVS_DIAG_GRAM_1_IVSC}"
  DEPENDS ivs_pack "${IVS_DIAG_GRAM_1_LISTING}"
  COMMENT "Packing the diag-gram-1 listing into the build tree"
  VERBATIM)
```

Then extend the target dependency list:

```cmake
add_custom_target(ivs_images ALL DEPENDS "${IVS_BOOT_STUB_EXEC}" ... "${IVS_DIAG_GRAM_1_IVSC}" "${IVS_DIAG_GRAM_1_TWIN_IVSC}"
  "${IVS_MOB_COLLISION_IVSC}")
```

The listings are committed, so the commands depend on `ivs_pack` + the listing only; they do
not run `ivs_asm` (contrast the MOB objective block at lines 147-162, whose listing is generated
into the build tree because its fixture is not committed).

---

### 12. `tests/CMakeLists.txt`, `tests/video/video_cases.h`, `tests/video/video_main.c`

**Analog:** the video suite block (`tests/CMakeLists.txt:325-363`)

Add one source to the list (line 358) and nothing else:

```cmake
set(IVS_VIDEO_TEST_SOURCES video/video_main.c ... video/video_delay.c stic/stic_progs.c machine/machine_standin.c)
```

No new `add_test`; `add_test(NAME video ...)` at line 362 already exists, as do `stic` (322),
`asm` (724) and `runner-process` (779).

**`video_cases.h`** — add one extern pair next to the others (lines 25-55):

```c
extern const ivs_test_case ivs_video_flicker_cases[];
extern const size_t ivs_video_flicker_count;
```

**`video_main.c`** — add the section to `main` (lines 88-102) and check the cap:

```c
  video_add(ivs_video_flicker_cases, ivs_video_flicker_count);
```

`VIDEO_MAX_SECTIONS` is 16 and 15 are used; this is the 16th and last. `VIDEO_MAX_CASES` is 256
and is checked after all adds (lines 103-106) — note it *is* checked, unlike the section array.

---

### 13. `docs/video/diag-flicker-1-derivation.md` (derivation, committed before the first run)

**Analog:** `docs/video/diag-gram-1-derivation.md` (286 lines)

Structure to copy exactly (section letters and order):

- Title: `# Hand derivation of the program \`flicker-vbl\` and \`flicker-edge\``
- `## (a) The guest and the card rules` — the program, the selector, the pixel values.
- `## (b) Timing (project cycle model, from the GI CP-1600 manual tables)` — frame length, the
  gate ticks, and the base-cycle table.
- `## (c) Frozen expectations (hand-derived before the first run)` — the per-frame `displayed`
  vectors and pixel values, as bullet lists.
- `## (d) Layer order of the first disagreement` — gate state → counter → frame word → pixels.
- `## (e) Evidence boundary` — what this derivation can and cannot show.
- `## (f) Scratch observation` — appended only after a run, never tuned.
- `## (g)` — a re-derivation section if the policy moves (Phase 61 precedent).

**Timing prose** (lines 57-64):

```text
Frame length is 59,736 master ticks (14,934 CPU cycles of 4 ticks). Frame 0 spans ticks `[0, 59,736)`
and frame 1 spans `[59,736, 119,472)`. Per frame the timeline opens the register gate and the
graphics-memory gate at the frame start, closes the register gate at tick 8,000 (cycle 2,000), closes
the graphics-memory gate at tick 15,120 (cycle 3,780) and takes the row-0 latch at tick 15,392
(cycle 3,848). A store's stamp is its unit start plus its access offset in cycles times 4 ticks; an
access at or after a close tick is blocked (step first, then act).
```

**Base-cycle table** (lines 69-80) — markdown table, one row per instruction form, with the
values `MVO` direct = 6 cycles (11 total incl. fetch), `MVO@` indirect = 4 (9 total), delay =
`15N + 6`.

**Stamp table** (lines 95-109) — one row per step: unit start, stamp in cycles, stamp in ticks.
The boundary table CONTEXT asks for is this table plus the five-limb table of
`before open / at open / last inside / at close / after close`.

**Frozen expectations** (lines 123-145) — bullet lists, `displayed` first, then pixels, then
memory/liveness. Never a frame hash. For the flicker guests the four vectors are:
steady `no, yes, yes, yes`; skip `no, yes, no, yes`; late `no, no, yes`; early `no, no, yes`
(with the masked displayed vector and the blocked counter discriminating).

---

### 14. `docs/video/flicker-classification.md` and `.planning/phases/63-.../63-DECISION.md`

**Analogs:** `docs/handoffs.md:78-121` (the D10-VID-08 packet, for the "what this does not carry"
and "no claim cites this row" sections) and
`.planning/milestones/v0.4.0-phases/19-discriminating-the-display-path/19-DECISION.md` (the
prediction-before-measurement shape).

**Decision record shape** (19-DECISION.md:1-11):

```markdown
# Phase 19 Decision Record: the sixteen-cell sweep and the exit it lands

Plan 19-03, VID-07 criterion 3. This record was written and committed **before** the sweep was ever run.
Both exits' file enumerations are below, measured at this plan's start commit
`15db4e6a...`, and the measured matrix and the exit statement are
**appended** after the run as sections below them. No line above an appended section is edited by the
measurement: an enumeration written after the result is known cannot be told from a fit, which is the
whole reason the order is fixed here.
```

Copy the append-only rule. `63-DECISION.md` must state the classification vocabulary (same defect,
authentic guest intent, policy default, host presentation, unknown), the drop rule, the D10
resolver `D10-VID-08`, and `H63-1 not-performed`. It may only write counts labelled `authored`,
never title counts.

**Record sections `docs/video/flicker-classification.md`** (CONTEXT, exact set): method/schema,
authored mechanism, drop-rule disposition, D10 resolver, handoff, current classification, and an
explicit "no title counts, no title name" statement. Cite the reported title as
`SEED-261204-q8m` only.

Copy the D10-VID-08 closing style (lines 115-121):

```markdown
### What this packet does not carry

It names trace lines and profile keys only. It carries no digest, no size, no path and no name of any file: a hash establishes identity and not rights, and this row is not about anyone's file.

### No claim cites this row
```

---

### 15. `data/rights/displayed-table.json`, `docs/RIGHTS.md`, `data/expected/rights.ids`

**Analog:** `data/rights/inspection-output.json` (9 lines) — copy field for field:

```json
{
  "id": "inspection-output",
  "item": "an inspection trace or disassembly dump",
  "disposition": "owner-local-only",
  "source": null,
  "taken": "nothing",
  "tokens": ["trace-file", "disassembly-dump", "inspection-dump"],
  "note": "Owner-local only: ... It is never committed - not as a golden, not as a fixture, not as a CI artifact and not as a claim artifact - whatever its content. ... Nothing is taken by this phase: ..."
}
```

New row: `"id": "displayed-table"`, `"item": "a per-frame displayed table of an owner run"`,
`"disposition": "owner-local-only"`, `"source": null`, `"taken": "nothing"`, and `tokens` chosen
so they are *not* spellings used in the docs (`displayed-capture`, `displayed-dump` — Pitfall 8;
the ledger slug is the file name and must equal the `data/expected/rights.ids` line).

**`docs/RIGHTS.md`** — append one row to the table at lines 37-51 in the same
`| Item | Disposition | What that means |` shape; the disposition cell is backticked
`` `owner-local-only` `` and the third cell states where the file goes and that it is never
committed as a golden, fixture, CI artifact or claim artifact.

**`data/expected/rights.ids`** — append the slug, sorted with the others (`displayed-table`).
The step reads membership in both directions, so a row with no line and a line with no row are
both findings.

---

### 16. `docs/owner-images.md` ("The flicker probe"), `docs/handoffs.md` (`## H63-1`), `handoffs.ids`, `claims.sh`

**Analog — operator page:** the "The sweep probe" section (`docs/owner-images.md:135-146`).
Required elements, in this order: the command line, "it is a probe, not a capability", the CI
refusal (one stderr line, exit 2), what each output row holds and does not hold, the `refs/`
output rule in three spellings, the three bounds, the `SKIPPED ... exit 77` line and why it
differs from the scenario's exit 13, that the result is an observation and not evidence, and the
gate cases that test containment only:

```markdown
## The sweep probe

`sh tools/disc-sweep.sh --out refs/disc-sweep.tsv <exec-image> <grom-image>` is the second owner-local route of this page, and it is a probe, not a capability: ...
```

**Analog — handoff packet:** `docs/handoffs.md:78-121` (`## D10-VID-08`). Append `## H63-1` at the
end with: the ledger row it is the packet for, the procedure page and section, the commands the
owner runs, the record fields they keep, the status (`not-performed`), what it does not carry,
and "no claim cites this row". Never a title name; cite `SEED-261204-q8m`.

**`data/expected/handoffs.ids`** — append exactly four tokens (`:1-15` grammar):

```text
H63-1 not-performed evidence: none
```

**`tools/check/steps/claims.sh`** — the id set and dispositions are pinned, so the ledger row
alone fails (`claim-handoff-row: unknown id H63-1`). Add `H63-1` to `HANDOFF_IDS` (line 46) and
`H63-1=not-performed` to `HANDOFF_DISP` (line 50), and update the "twelve ids" comment.

---

### 17. ID and ledger registrations (all in the same commit as their code)

| File | Row shape | Analog row to copy |
|---|---|---|
| `data/expected/tests/stic.ids` | one id per line, `#` comments between families | `stic.window.gmem-edges` (line 22); judge ids at 143-147 |
| `data/expected/tests/video.ids` | one id per line | `video.judge.frame-row-changed` (line 82) |
| `data/expected/tests/runner-process.ids` | one id per line; comments explain each block | `runner-process.host.empty-poll` (line 298), `runner-process.disc-sweep.*` (276-278) |
| `data/expected/tests/asm.ids` | one id per line | `asm.regen-diag-gram-1` (line 44) |
| `data/expected/fixtures.ids` | exact manifest id set | `FX-diag-gram-1` (line 15) |
| `data/expected/listings.ids` | `<id> <kind> <path>` | `diag-gram-1 cart fixtures/...` (lines 12-13) |
| `data/expected/runner-scenarios.ids` | `<id> <exit> <outcome> <class> <skip> <operator-args>` | `diag-gram-1-pass 0 pass deterministic run -` (line 65) |
| `data/expected/important-gates.ids` | `<gate> <mechanism> <id> <REQ>`; mechanism ∈ `fault|control|mutant` | Phase 61 rows, lines 1283-1285 |
| `data/expected/important-gates-count.ids` | `gates <n>` / `lines <n>` | lines 166-167 (`gates 175`, `lines 525`) |
| `data/expected/important-gates-excluded.ids` | `<REQ> <reason_words>` | close-record rows, lines 26-27 |

**Important-gates mechanics** (do not hand-increment):

- A `mutant` id resolves only if it matches `^[a-z0-9-]+[.](judge|mutant)[.][^ ]+$` in
  `data/expected/tests/*.ids` (`tools/check/steps/important-gates.sh:234-237`). So the rows are
  `runner-process.judge.host-delivery-1to1`, the three `video.judge.flicker-*`, and
  `stic.judge.reg-window-edges` — never the positive case ids.
- Recompute both figures with the recorded command, never by hand:

```sh
awk '!/^#/ && NF { n++; x[$1]=1 } END { for (y in x) ng++; print "gates=" ng, "lines=" n }' data/expected/important-gates.ids
```

  Expected move for this phase: four rows under existing gate names (`host`, `video-judge`,
  `stic-windows`) → `lines 525 -> 529` (or 530 with the FLK-02 judge row), `gates` stays 175.
  If `stic-windows` already exists (it does, `important-gates.ids:1260`), no new gate name.
- A Complete requirement with no row and no exclusion is `important-gates-complete-uncovered`;
  a row naming a Pending requirement is `important-gates-unknown-id`. FLK-05 is excluded:

```text
FLK-05 close_record_only_flicker_classification_decision_record_and_project_decision_register_row
```

  The reason is underscore-joined words (at least three), `none` is illegal, and the row may only
  land when FLK-05 is Complete in `.planning/REQUIREMENTS.md`.

- `FLK-01` stays `[ ]` Pending; its row must not be added to either registry (the title table is
  not produced).

**`.planning/PROJECT.md`** — append the `D-111` row to the decision table (ends at D-110) with
the same column shape as D-110; `docs/RIGHTS.md:32` requires a `cleared` row's `basis` to be a
decision id in this table, so a malformed D-111 also breaks the rights step if cited.

---

## Shared Patterns

### Derive before the first run
**Source:** `docs/video/diag-gram-1-derivation.md:1-8` and `fixtures/FX-diag-gram-1/manifest.json:78`
**Apply to:** `docs/video/diag-flicker-1-derivation.md`, all four scenarios, both fixture manifests.
Every expected value is written and committed before the first run; a later run is appended as a
scratch section and never tunes a frozen value. No frame hash becomes an expectation.

### Liveness guard plus a committed stand-in
**Source:** `tests/stic/stic_disc.c:1505-1527` (`judge-vacuous` / `judge-wrong-reason`), `tests/video/video_judge.c:13-28`
**Apply to:** `stic.judge.reg-window-edges`, `video.judge.flicker-*`, `runner-process.judge.host-delivery-1to1`.
Every check that can pass must have a committed input that makes it fail for its named reason.
The token vocabulary is literal: `judge-vacuous` and `judge-wrong-reason` in `ivs_test_diag`.

### Bounded parsing that fails closed (ASVS V5)
**Source:** `tests/host/ivs_host_harness.c:259-303` (`read_span`), `data/video/frames/F-S1.frame:1-5`
**Apply to:** the harness F-S1 parser, the probe's `--classify` parser, the synthetic reports.
Fixed row/symbol counts, an exact size cap, no allocation beyond the file, and a named `fail`
line on any deviation.

### Owner-local containment (ASVS V8)
**Source:** `tools/disc-sweep.sh:46,68-83,97-101,113-117`
**Apply to:** `tools/flicker-probe.sh`, the new runner-process cases.
CI refusal (run mode), physical-parent `refs/` rule, skip 77, counts/flags only, no bytes,
digests, paths or pixels in the output. Tests use synthetic files only and a scratch root
outside the work tree.

### Rights-bearing material stays in `refs/`; a hash is identity, not rights
**Source:** `docs/RIGHTS.md:8-17,92-99`, `data/rights/inspection-output.json`
**Apply to:** the displayed table, the probe output, the decision record, the handoff packet.
No owner image, slice, capture or derived table is committed. The ledger row lands before the
tool that writes the material.

### Registration in the same commit
**Source:** `data/expected/handoffs.ids:1-15`, `tools/check/steps/claims.sh:46,50`, `important-gates.sh:234-237`
**Apply to:** every id this phase mints. The tests inventory, manifests, listings, asm,
claims and important-gates steps all refuse a missing or extra row, and they run in the same
gate as the code.

### Two toolchains for one rule
**Source:** RESEARCH Open Question 3 and `tests/runner-process-tap.sh:3466-3488` (the shell check
compares against committed golden values).
**Apply to:** the flicker classifier. The C classifier is authoritative; the probe's classify
mode may print the same flags, and a synthetic-report case asserts they agree. If duplication is
rejected, the probe prints counts/runs only and the record applies the rule.

## No Analog Found

None outright — every file has a tracked analog. Four are partial matches the planner should
treat as "extend, do not copy":

| File | Role | Data Flow | Why partial |
|---|---|---|---|
| `tests/video/video_flicker.c` | test module | transform | No vector-in/verdict-out classifier exists; the closest are scene comparators (`vm_matches`, `vpr_sweep`) that own a state, not a vector. Follow `video_judge.c` for the table and judge idiom. |
| `tests/flicker/reports/*.report` | test data | file-I/O | No committed runner-report fixture exists; goldens are `.digests`/`.expect`. Take the line grammar from `tests/runner/runner_exec.c:419-425` and the judge from `runner-process-tap.sh:383-405`. |
| `--expect-frame` full-plane equality | test binary mode | streaming | The harness only does palette membership today; add the equality inside the existing pixel loop (`:169-190`). |
| `docs/video/flicker-classification.md` | docs | n/a | No prior classification record; compose the D10-VID-08 packet's closing sections with the 19-DECISION append-only rule. |

## Metadata

**Analog search scope:** `tests/stic`, `tests/video`, `tests/host`, `tests/runner`, `tests/runner-process-tap.sh`, `tools/disc-sweep.sh`, `tools/pack`, `fixtures/FX-diag-gram-1`, `fixtures/FX-diag-stic-2`, `data/scenarios`, `data/expected`, `data/rights`, `data/golden`, `docs/`, `.planning/milestones`.
**Files scanned:** 42 read in full or in targeted ranges; every named analog verified tracked with `git ls-files`.
**Pattern extraction date:** 2026-12-10.

**Registration-file note:** the seven id inventories and the three ledger files must be edited
in the same commit as the code they register; their current line counts differ from those quoted
in `63-RESEARCH.md`, so count them again at plan time.
