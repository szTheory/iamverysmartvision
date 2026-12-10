# Phase 62: State, Snapshot and Determinism - Pattern Map

**Mapped:** 2026-12-09
**Files analyzed:** 11 (4 required source edits, 3 optional derivation edits, 4 ledgers)
**Analogs found:** 11 / 11

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|-------------------|------|-----------|----------------|---------------|
| `tests/state/state_restore.c` | test (snapshot round-trip) | request-response (save/restore) | `rs_roundtrip_fixed_point` + `rs_roundtrip_top_of_clock` in same file | exact (extend in place) |
| `tests/stic/stic_disc.c` | test (liveness judge) | event replay | `sd_judge_gram_store_dead` + `sd_observe_gram_store` in same file | exact (extend in place) |
| `tests/machine/machine_stic_params.c` | test (derivation check) | transform | `msp_unit_conversion` in same file | exact (extend in place) |
| `tests/state/state_util.h` | utility (shared macro/decl) | transform | `SC_FRAME` define + `su_reseal` decl in same file | exact |
| `tests/state/state_util.c` | utility (helper impl) | transform | `su_reseal` impl at `:141-144` in same file | role-match |
| `tests/state/state_progs.c` | utility (cut table) | data | `sc_end`/`sc_ends[]`/`sc_cut_end` at `:130-165` in same file | exact (structural constraint) |
| `tests/video/video_cases.h` (and `.c` users) | config (test constants) | data | `VF_GRAM_BASE` `:157`, `VM_F` `:193` in same file | role-match |
| `tests/host/ivs_host_harness.c` | config (harness constants) | data | `HARNESS_*` block `:57-74` in same file | exact (local dedup only) |
| `data/expected/tests/stic.ids` | config (ledger) | data | existing `stic.judge.disc-*` rows | exact |
| `data/expected/tests/machine.ids` | config (ledger) | data | existing `machine.stic.params.*` rows | exact |
| `data/expected/important-gates.ids` | config (ledger) | data | existing `stic-disc mutant …` rows `:1277,:1283` | exact |
| `data/expected/important-gates-count.ids` | config (ledger) | data | `gates 175` / `lines 524` tail | exact |

All paths above are git-tracked source (`git ls-files` verified this session). No gitignored mirror path is named.

---

## Pattern Assignments

### `tests/state/state_restore.c` (test, request-response)

**Analog:** `rs_roundtrip_fixed_point` (`:1269-1318`) and `rs_roundtrip_top_of_clock` (`:1142-1262`) in the same file.

**Imports pattern** (lines 20-27) — already in scope, no new include needed:
```c
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "common/ivs_sha256.h"
#include "ivs/ivs.h"
#include "machine/machine.h"
#include "state_cases.h"
#include "state_util.h"
```
`ivs_stic_params_get`, `IVS_STIC_OPEN_WHILE_BLANK`, `IVS_MEMSYS_GATE_GMEM`, `ivs_machine_snapshot_restore`, `IVS_E_MALFORMED`, `IVS_REASON_SNAP_INVARIANT`, `su_reseal`, `su_boot_new` all resolve through these headers (`state_util.h` includes `machine_cases.h` → `memmap/memsys.h`; `st_profile_index()` is already used at `:1144`).

**Diagnostic / assertion convention** — `state_cases.h:18-34`: `ST_CHECK(cond)` returns fail immediately; `ST_REQ(ok, cond)` records into the `ok` flag so the case frees its instances first. This case must use `ST_REQ(ok, …)` (it holds live instances), matching the surrounding `:1289-1311` block:
```c
#define ST_REQ(okv, cond)                                                                              \
  do {                                                                                                 \
    if (!(cond)) {                                                                                     \
      ivs_test_diag("check failed at line %d: %s", __LINE__, #cond);                                   \
      (okv) = 0;                                                                                       \
    }                                                                                                  \
  } while (0)
```

**The cut branch to extend** (lines 1293-1296) — insert the gate-open guard and the inline must-fail inside this same `if`, keeping the existing literal check:
```c
    if (cuts[c] == SU_BOOT_UNITS) {
      ivs_sha256_digest(s1, n1, got);
      ST_REQ(ok, memcmp(got, want, 32u) == 0);
    }
```
Add, before/around the digest check (the loop already declares `su_rep rep; su_rep want_rep;` at `:1284-1285`), a local `const struct ivs_machine *im = (const struct ivs_machine *)src.m;` and `const ivs_stic_params *sp = ivs_stic_params_get(st_profile_index());` then the three pre-save assertions:
```c
    ST_REQ(ok, sp != NULL && sp->access_gating_when_off == IVS_STIC_OPEN_WHILE_BLANK);
    ST_REQ(ok, im->stic.display_latch == 0u);
    ST_REQ(ok, im->mem.gate_open[IVS_MEMSYS_GATE_GMEM] == 1u);
```
`struct ivs_machine` is read as `((const struct ivs_machine *)src.m)` exactly as the top-of-clock case does at `:1168` (`latch = ((const struct ivs_machine *)src.m)->stic.display_latch;`).

**The event_index predicate analog** — derive from `sp`, do not hardcode. The top-of-clock case scans `sp->event_tick`/`event_kind` (`:1175-1204`):
```c
  for (ei = 0u; ei < sp->event_count; ei++) {
    if ((uint64_t)sp->event_tick[ei] > rem) {
      break;
    }
  }
  ...
    case IVS_STIC_EV_GMEM_CLOSE:
      if (latch != 0u ||
          (sp->access_gating_when_off != IVS_STIC_OPEN_WHILE_BLANK && sp->access_gating_when_off != 0u)) {
        gmem = 0u;
      }
      break;
```
The new predicate: find the index `i` of `IVS_STIC_EV_GMEM_CLOSE` in `sp->event_kind[]`, and assert `im->stic.event_index > i` for the frame the cut falls in (compare `sp->event_tick[i]` against `im->time_ticks % sp->frame_ticks`). A mismatch prints a diagnostic; it is not a re-blessed literal.

**Snapshot-mutation + reseal pattern** (`rs_snap_put` at `:1120-1133`; `su_reseal` at `state_util.c:141-144`):
```c
static int rs_snap_put(uint8_t *snap, const char *row, uint32_t elem, uint32_t width, uint64_t v)
{
  uint32_t sec = 0u, off = 0u, cnt = 0u;
  if (!su_row_pos(row, &sec, &off, &cnt)) {
    ivs_test_diag("no STATE row '%s' in the field table", row);
    return 0;
  }
  su_put(snap + off + elem * width, v, width);
  return 1;
}
```
```c
void su_reseal(uint8_t *snap, size_t n)   /* state_util.c:141 */
{
  ivs_sha256_digest(snap, n - IVS_SNAP_TRAILER_BYTES, snap + n - IVS_SNAP_TRAILER_BYTES);
}
```

**Inline same-judge must-fail pattern** — mirrors the top-of-clock synthetic-snapshot + reseal + restore shape (`:1211-1226`) and the poisoned-target restore (`:1412`):
```c
    memcpy(bad, s1, n1);
    ST_REQ(ok, rs_snap_put(bad, "mem.gate_open", IVS_MEMSYS_GATE_GMEM, 1u, 0u));
    su_reseal(bad, n1);
    ST_CHECK(su_boot_new(&tgt, SU_IMG_ALL, 1, 0x33u));
    memset(rep.b, 0xA5, sizeof rep.b);
    rep.r.struct_size = SU_CALLER;
    ST_REQ(ok, ivs_machine_snapshot_restore(tgt.m, bad, n1, &rep.r) == IVS_E_MALFORMED);
    ST_REQ(ok, rep.r.reason == IVS_REASON_SNAP_INVARIANT);
    ivs_ms_free(&tgt);
```
Caller-struct poison convention: `memset(rep.b, 0xA5, sizeof rep.b); rep.r.struct_size = SU_CALLER;` (used at `:1297-1300`; `su_rep` is `{ ivs_snapshot_report r; uint64_t align; uint8_t b[400]; }`, `state_util.h:162-167`). `bad`/`tgt` are local to the `if` block; declare `uint8_t bad[IVS_SNAPSHOT_MAX_BYTES]; ivs_ms_inst tgt;` there. `IVS_REASON_SNAP_INVARIANT` is 79 and MALFORMED (`ivs_state.h:72`).

**Case table** (`:1774-1791`) — do **not** add an id; the existing row already points at this function:
```c
const ivs_test_case ivs_state_restore_cases[] = {
    {"state.restore.roundtrip-fixed-point", rs_roundtrip_fixed_point, NULL},
    ...
};
```
(`ivs_test_case` is `{ const char *id; int (*fn)(void); const char *skip; }`, `tests/harness/ivs_test.h:41-45`.)

---

### `tests/stic/stic_disc.c` (test, event replay)

**Analog:** the GRAM-stored-word family (`sd_prog_gram_store_to` `:1319`, `sd_observe_gram_store` `:1375`, `sd_guard_gram_store` `:1408`, `sd_judge_gram_store_dead` `:1505`) in the same file.

**Diagnostic macro** — `stic_cases.h:17-23` `SC_CHECK(cond)` returns fail; `SC_PROFILE 0u` (`:26`) is the registry index. Use `SC_CHECK` for setup and `ivs_test_diag` + explicit `return IVS_TEST_FAIL` for the limb verdicts, exactly as the existing judge does.

**Witness generator** (`:1319-1326`) — reuse unchanged with the same `value`/`addr`:
```c
static size_t sd_prog_gram_store_to(uint16_t *w, uint16_t value, uint16_t addr)
{
  size_t n = 0u;
  n = sc_w_mvii(w, n, 0u, value);             /* $1000 MVII #value, R0     8 cycles */
  n = sc_w_delay(w, n, SD_GRAM_STORE_DELAY);  /* 15 x 300 + 6 = 4506 cycles, past the gmem close */
  n = sc_w_mvo(w, n, 0u, addr);               /* MVO@ R0, R3 into the GRAM word, out of window */
  return sc_w_loop(w, n);
}
```
Constants: `SD_GRAM_STORE_ADDR 0x38D0u`, `SD_GRAM_STORE_INDEX (26u * 8u)`, `SD_GRAM_STORE_VALUE 0x0080u`, `SD_GRAM_STORE_DELAY 300u` (`:1298-1314`).

**Hits / measurement** (`:135-141`, `:196-199`) — `sd_measure` returns the stamps; the new judge asserts the stamp relation, not a tick literal:
```c
typedef struct sd_hits {
  size_t n;
  uint64_t stamp[SD_HIT_MAX];
  uint32_t cycle[SD_HIT_MAX];
  uint16_t addr[SD_HIT_MAX];
  uint8_t write[SD_HIT_MAX];
} sd_hits;

static int sd_measure(const uint16_t *w, size_t n, uint32_t kind_filter, uint16_t addr, uint64_t until, sd_hits *h);
```

**Observation struct and replayer signature** (`:1343-1346`, `:1375-1398`) — pass a stack-copied row as `q`:
```c
typedef struct sd_gram_obs {
  uint16_t word;    /* im->mem.gram[SD_GRAM_STORE_INDEX] */
  uint32_t blocked; /* im->stic.blocked_writes */
} sd_gram_obs;

static int sd_observe_gram_store(const ivs_stic_params *q, const sd_hits *h, uint16_t store_addr, uint16_t store_value,
                                 uint32_t store_index, uint32_t inject_arm, sd_gram_obs *o);
```

**Stack-copy row pattern** — the exact precedent for selector 2 (`sd_row_gating_open`, `:643-647`) versus the worked example in RESEARCH Code Example 2:
```c
/* A stack copy with the gating member at 0: the windows are open while the display is off. */
static void sd_row_gating_open(const ivs_stic_params *p, ivs_stic_params *q)
{
  *q = *p;
  q->access_gating_when_off = 0u;
}
```
The new judge copies the shipped row and sets `old.access_gating_when_off = IVS_STIC_BLANK_GROM_READ; /* selector 2 */`. **Never edit the shipped row/global** — always `old = *p; old.field = …;`.

**Existing judge shape to imitate** (`sd_judge_gram_store_dead`, `:1505-1527`) — `judge-vacuous` when the unwanted outcome lands, `judge-wrong-reason` for any other unexpected limb, `IVS_TEST_PASS` only on the intended drop:
```c
  if (bad == 0u) {
    ivs_test_diag("judge-vacuous: the guard accepted a guest that armed the display itself (blank word %04X blocked %u, "
                  "display-on word %04X blocked %u)", ...);
    return IVS_TEST_FAIL;
  }
  if ((bad & SD_GRAM_STORE_LANDS) == 0u || (bad & (SD_GRAM_STORE_DROPS | SD_GRAM_STORE_BROKEN)) != 0u) {
    ivs_test_diag("judge-wrong-reason: limbs 0x%02X (...)", ...);
    return IVS_TEST_FAIL;
  }
  return IVS_TEST_PASS;
```
New judge body (from RESEARCH Code Example 2): `h.n == 1u`; `h.stamp[0] > p->gmem_window_ticks && h.stamp[0] < p->frame_ticks`; `o.word == SD_GRAM_STORE_VALUE && o.blocked == 0u` ⇒ `judge-vacuous`; `!(o.word == 0u && o.blocked == 1u)` ⇒ `judge-wrong-reason`.

**Case table** (`:1531-1549`) — append the new entry; the count is `sizeof`-derived so no count edit:
```c
const ivs_test_case ivs_stic_disc_cases[] = {
    ...
    {"stic.disc.gram-store", sd_gram_store_case, NULL},
    {"stic.disc.gram-store-second-card", sd_gram_store_second_card_case, NULL},
    {"stic.judge.disc-gram-store-dead", sd_judge_gram_store_dead, NULL},
    {"stic.judge.disc-gram-store-old-close", sd_judge_gram_store_old_close, NULL}, /* new */
};
```

---

### `tests/machine/machine_stic_params.c` (test, transform)

**Analog:** `msp_unit_conversion` (`:40-69`) in the same file.

**Includes already in scope** (`:14-19`) — `ivs_profile_get`, `ivs_memsys_describe`, `IVS_MEMSYS_PHYS_GRAM`, `IVS_MEMSYS_VIEW_R`, `IVS_STIC_OPEN_WHILE_BLANK` all resolve; **no new include**:
```c
#include "ivs/ivs.h"
#include "ivs/ivs_machine.h"
#include "ivs_test.h"
#include "machine_cases.h"
#include "memmap/memsys.h"
#include "stic/stic_params.h"
```

**Assertion convention** — `IVS_CHECK(cond)` (`:21-27`) returns fail with a line diagnostic; this file's cases return immediately (no live instances to free):
```c
#define IVS_CHECK(cond)                                                                                \
  do {                                                                                                 \
    if (!(cond)) {                                                                                     \
      ivs_test_diag("check failed at line %d: %s", __LINE__, #cond);                                   \
      return IVS_TEST_FAIL;                                                                            \
    }                                                                                                  \
  } while (0)
```

**Row accessor** (`:31-36`):
```c
static int msp_row(uint32_t i, const ivs_profile_desc **d, const ivs_stic_params **p)
{
  *d = ivs_profile_get(i);
  *p = ivs_stic_params_get(i);
  return *d != NULL && *p != NULL;
}
```

**Frame-length derivation** — already computed exactly this way (`:55-57`); the new check hardens it with the literal `59736` and adds the GRAM scan:
```c
    frame = tpc * (uint64_t)d->cpu_cycles_per_scanline * (uint64_t)d->scanlines_per_frame;
    IVS_CHECK(frame > 0u && frame <= 0xFFFFFFFFu);
    IVS_CHECK(p->frame_ticks == frame);
```

**New case body** (from RESEARCH Code Example 3) — `ivs_profile_get(0u)`/`ivs_stic_params_get(0u)`, then:
```c
  f = (uint64_t)d->ticks_per_cpu_cycle * (uint64_t)d->cpu_cycles_per_scanline * (uint64_t)d->scanlines_per_frame;
  IVS_CHECK(f == 59736u);
  IVS_CHECK(p->frame_ticks == f);
  for (addr = 0u; addr <= 0xFFFFu && !found; addr++) {
    ivs_memsys_desc desc;
    IVS_CHECK(ivs_memsys_describe(0u, IVS_MEMSYS_VIEW_R, (uint16_t)addr, &desc) == IVS_OK);
    if (desc.phys == IVS_MEMSYS_PHYS_GRAM) {
      IVS_CHECK(addr == 0x3800u);
      found = 1;
    }
  }
  IVS_CHECK(found); /* the negative control: a decode with no GRAM fails, not silently passes */
```
`ivs_memsys_desc` fields: `phys` is the discriminator (`memsys.h:201-209`). `ivs_memsys_describe` returns `IVS_OK` for every valid address; an unmapped address decodes to `phys == 0` (`IVS_MEMSYS_PHYS_UNDRIVEN`), so the scan is safe and `found` is the falsifiable control.

**Case table** (`:252-261`) — append; count is `sizeof`-derived:
```c
const ivs_test_case ivs_machine_stic_params_cases[] = {
    ...
    {"machine.stic.params.unit-conversion", msp_unit_conversion, NULL},
    {"machine.stic.params.shared-constants", msp_shared_constants, NULL}, /* new */
    {"machine.stic.params.window-order", msp_window_order, NULL},
};
```

---

### `tests/state/state_util.h` / `.c` (utility, optional derivation)

**Analog:** `SC_FRAME` define (`state_util.h:208`) and `su_reseal` (`:82` decl, `.c:141-144` impl).

`SC_FRAME` is currently the literal:
```c
#define SC_FRAME 59736u /* one frame of the profile in master ticks (14,934 CPU cycles of 4 ticks) */
```
Optional `sc_frame_ticks()` helper: declare in `state_util.h`, implement in `.c` deriving from `ivs_profile_get` primitives (same product as `msp_unit_conversion`). Keep the `SC_FRAME` macro or alias it to the helper for the call sites at `state_fuzz.c:2078,2080,2086-2088` and `state_cut.c:181` (both runtime expressions). **Do not** use the function in a static initializer (see `state_progs.c` constraint below).

---

### `tests/state/state_progs.c` (utility/data, optional derivation)

**Analog:** `sc_end` / `sc_ends[]` / `sc_cut_end` (`:130-165`) in the same file.

**Structural constraint (Pitfall 1):** `sc_ends[]` is `static const`, so a function call cannot appear in its initializer:
```c
typedef struct sc_end {
  const char *cut;
  uint64_t end;
} sc_end;

static const sc_end sc_ends[] = {
    {"HP-SDBD", 1000u},
    {"HP-STEAL-A", 4u * SC_FRAME},
    ...
    {"HP-HLT", 70000u},          /* = 1 * SC_FRAME + 10264 */
    {"HP-HALTED", 70000u},
    {"HP-FAULTED", 1540u},
};

uint64_t sc_cut_end(const sc_cut *c)
{
  size_t i;
  for (i = 0u; i < SC_N(sc_ends); i++) {
    if (strcmp(sc_ends[i].cut, c->id) == 0) {
      return sc_ends[i].end;
    }
  }
  return 0u;
}
```
If refactoring to `frames` + `tail`, change `sc_end` to `{ const char *cut; uint32_t frames; uint64_t tail; }`, initialize with integer multipliers only (e.g. `{"HP-STEAL-A", 4u, 0u}`, `{"HP-HLT", 1u, 10264u}`, `{"HP-SDBD", 0u, 1000u}`, `{"HP-FAULTED", 0u, 1540u}`), and compute `frames * sc_frame_ticks() + tail` **inside** `sc_cut_end` at runtime. If the diff grows, keep the literals and confine derivation to `state_fuzz.c`/`state_cut.c` (CONTEXT permits).

---

### `tests/video/video_cases.h` and the `59736`/`0x3800` users (config, optional)

**Analog:** `VF_GRAM_BASE` (`:157`) and `VM_F` (`:193-194`) in the same file.
```c
#define VF_PLANE_W 160u
#define VF_PLANE_H 96u
#define VF_PLANE_BYTES (VF_PLANE_W * VF_PLANE_H)
#define VF_GRAM_BASE 0x3800u /* the graphics RAM word of (card, row y) is VF_GRAM_BASE + 8 card + y */
...
#define VM_SLOT_BYTES 15296u
#define VM_F 59736u
#define VM_TOTAL (3u * VM_F + 4000u)
#define VM_CAP ((uint64_t)VM_SLOT_BYTES * 5u)
```
`VM_F` is used only in runtime expressions (`video_delay.c:331,423,432,434`; `video_mob.c:885,895,897,965,968`), never a static initializer. Optional `vf_gram_base()` helper: cache the derive in a function-local `static uint32_t` (Pitfall 6) since the tests are not under `c-purity`. Raw `0x3800` guest addresses at `video_mob.c:923` and `video_collision.c:169,774` are the replacement targets. Per-file literals (`VT_E`, `VK_F`, `VCS_E0`, `VS_F`, `VB_F`, `VF_E0`, `RS2_FRAME_TICKS`, `DS_E0`, `RI_NOMINAL_FRAME_TICKS`) consolidate onto `VM_F` only if the diff stays bounded.

---

### `tests/host/ivs_host_harness.c` (config, optional one-line dedup)

**Analog:** the `HARNESS_*` block (`:57-74`) in the same file. This file **dlopens the shim and is not linked against the core** (`:57-60`), so it cannot call `ivs_profile_get`:
```c
#define HARNESS_BASE_WIDTH 159u
#define HARNESS_BASE_HEIGHT 96u
#define HARNESS_NOMINAL_FRAME_TICKS 59736u
#define HARNESS_FRAME_PHASE_TICKS 0u
#define HARNESS_SAMPLE_RATE 48000u
#define HARNESS_FPS_NUM 3579545u
#define HARNESS_FPS_DEN 59736u
```
The only correct move: `#define HARNESS_FPS_DEN HARNESS_NOMINAL_FRAME_TICKS`. The `59736` stays a deliberate literal whose derivation is stated field-for-field at `:63` (`262 × 57 × 4`).

---

### Ledgers (`data/expected/…`)

**`data/expected/tests/stic.ids`** — one id per line; explanatory comment blocks start with `#`; existing GRAM family shows the convention:
```
# Plan 60-03 task 2 (GRAM-02), updated by plan 61-02: the stand-in that proves the stored-word guard is not vacuous.
# ...
stic.judge.disc-gram-store-dead
```
Append the new commentary block + `stic.judge.disc-gram-store-old-close`.

**`data/expected/tests/machine.ids`** — same one-id-per-line format; existing tail:
```
machine.stic.params.unit-conversion
...
machine.stic.params.power-on
```
Append `machine.stic.params.shared-constants`.

**`data/expected/important-gates.ids`** — four columns `<gate> <fault|control|mutant> <id> <REQ>` (header `:4-10`). Add:
```
stic-disc mutant stic.judge.disc-gram-store-old-close GRAM-06
```
Precedent rows: `stic-disc mutant stic.judge.disc-gram-store-dead GRAM-02` (`:1277`), `… GRAM-03` (`:1283`), `… GRAM-04` (`:1284`). `stic-disc` is an existing gate name, so `gates` stays 175.

**`data/expected/important-gates-count.ids`** — the last data lines are `gates 175` and `lines 524`. Change `lines` to `525`. **Recompute, never hand-increment**, with the header's command:
```
awk '!/^#/ && NF { n++; x[$1]=1 } END { for (y in x) ng++; print ng, n }' data/expected/important-gates.ids
```
The row, the count move, and `REQUIREMENTS.md` `GRAM-06` → `Complete` (`:17` `[ ]`→`[x]`, `:57` `Pending`→`Complete`) must land in **one commit** (Pitfall 4).

---

## Shared Patterns

### Test registration and inventory (same-commit rule)
**Source:** `data/expected/tests/<suite>.ids` + `tools/check/steps/faults-verdict.sh:14-15,53-54`
**Apply to:** both new ids.
Adding a case to a suite binary without its `<suite>.ids` row (or vice versa) is a gate finding (`fault-list-mismatch`, `tests-missing`, `tests-executed != tests-expected`). Both ids go in the same commit as their case code.

### "Expectation is a relation, never a re-blessed value"
**Source:** `tests/machine/machine_stic_params.c:2-10` file header; `tests/stic/stic_disc.c:1310-1314`
**Apply to:** all three checks.
Assert relations to the profile/registry/generated decode; never a policy number copied from the generator's own output (that would be circular). The `mem.gate_open` inline must-fail is an independent-oracle negative control, not a re-bless.

### Stack-copy alternates, never mutated shipped rows
**Source:** `tests/stic/stic_disc.c:643-647` (`sd_row_gating_open`), `sd_row_wide` `:67-85`
**Apply to:** the old-close judge.
`*q = *p; q->field = …;` — editing the profile/global makes the matrix unreproducible.

### Deliberate-literal record
**Source:** `tests/host/ivs_host_harness.c:57-67`; `tests/machine/machine_stic_params.c` header
**Apply to:** the derivation decision.
Record each remaining literal with a one-line reason: state boundary-probe ticks (`59735`/`59736`/`119472`), `video_delay`/`video_slot` assertion literals (tripwires), the hand-written memmap expected table (judges the generated decode), the STIC opcode words (independent oracle), and the runner/installed-consumer/psg/run literals that already carry derivations.

### Do not regenerate goldens/literals
**Source:** RESEARCH Anti-Patterns; CONTEXT locked decision
**Apply to:** all files.
Do not touch `data/expected/ivsn-literals.ids`, `data/golden/*.digests`, `data/stic/rules.json`, `data/profile-dependents.json`. Phase 61-04 is the last regeneration; this phase is verification-and-record.

---

## No Analog Found

None. Every file has a direct in-file or sibling analog. The only structural novelty — a function call is forbidden in the `static const sc_ends[]` initializer (`state_progs.c:135`) — is a known constraint handled by the frames-plus-tail refactor within the existing `sc_cut_end` (`:156-165`); see Pitfall 1.

---

## Metadata

**Analog search scope:** `tests/state/`, `tests/stic/`, `tests/machine/`, `tests/video/`, `tests/host/`, `data/expected/`, `tests/harness/`
**Files scanned:** 12 (all git-tracked, verified)
**Pattern extraction date:** 2026-12-09
**Key verified constants/refs:** `SU_BOOT_UNITS 5000u` (`state_util.h:20`); `SC_FRAME 59736u` (`:208`); `IVS_STIC_BLANK_GROM_READ 2u` / `IVS_STIC_OPEN_WHILE_BLANK 3u` (`stic_params.h:24-25`); `IVS_MEMSYS_PHYS_GRAM 7u` / `IVS_MEMSYS_VIEW_R 1u` / `IVS_MEMSYS_GATE_GMEM 2u` (`memsys.h:94,97,79`); `IVS_REASON_SNAP_INVARIANT 79u` (`ivs_state.h:72`); `ivs_memsys_describe` (`memsys.h:297`), `ivs_profile_get` (`memsys.h:213`).
