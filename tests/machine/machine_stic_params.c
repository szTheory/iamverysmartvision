/* SPDX-License-Identifier: MIT */
/* Suite machine, family stic.params (plan 06-04, D-02, D-05, D-07, D-09, D-12, D-13, D-15, A-11): module-level
 * relation tests of the generated STIC parameter table ivs_stic_params, over every registry profile.
 *
 * The tests assert RELATIONS between the generated struct and the registry (the profile's ticks per CPU
 * cycle, cycles per scanline and scanlines per frame, read through ivs_profile_get, a path independent of the
 * STIC generator) and between the members of the struct. They never compare a policy number (a window length,
 * a hold, a pitch) with a literal copy of itself: whether 2,000 or 3,780 is the right figure is the business of
 * the discrepancy log and the D10 measurements, and a test of the number would only prove the profile equals
 * itself (D-02). The table is data only in plan 06-04; the device (06-06) and the later plans consume it. */
#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

#include "ivs/ivs.h"
#include "ivs/ivs_machine.h"
#include "ivs_test.h"
#include "machine_cases.h"
#include "machine/machine.h"
#include "common/ivs_sha256.h"
#include "memmap/memsys.h"
#include "stic/stic_params.h"

/* Deliberate literals (EMULATOR-LESSONS 10.2 item 4; plan 62-02). The frame length and the GRAM base are now derived relations
 * (sc_frame_ticks, vf_frame_ticks, vf_gram_base, and machine.stic.params.shared-constants). The literals that remain are deliberate,
 * each with its one-line reason:
 *   - the state boundary-probe ticks 59735 / 59736 / 119472: unit-boundary tripwires at fixed points, not a copy of the frame length.
 *   - the video_delay / video_slot assertion literals: tripwires that pin an exact boundary in those families.
 *   - the hand-written memmap expected table: it judges the generated decode, so it must be independent of it.
 *   - the STIC opcode words: the test's independent oracle for the instruction encodings.
 *   - the runner / installed-consumer / psg / run literals: each carries its own stated derivation at its site.
 *   - the seven per-file frame literals VT_E (video_stop.c:14), VS_F (video_slice.c:14), VK_F (video_collision.c:18),
 *     VCS_E0 (video_cstack.c:23), VB_F (video_buffers.c:14), VF_E0 (video_fgbg.c:23) and the inline 59736u at
 *     video_buffers.c:424: each is the family's local restatement of the 59,736-tick frame, kept adjacent to that family's own
 *     frame-count arithmetic rather than threaded through a shared macro; the inline one is the frame length handed to the
 *     delivered-frame call. */

#define IVS_CHECK(cond)                                                                                \
  do {                                                                                                 \
    if (!(cond)) {                                                                                     \
      ivs_test_diag("check failed at line %d: %s", __LINE__, #cond);                                   \
      return IVS_TEST_FAIL;                                                                            \
    }                                                                                                  \
  } while (0)

/* Row i of the registry and of the STIC table; both exist for every registered profile (the registry tie of
 * ivs_machine_profile_covered and machine.create.tables-cover-registry). */
static int msp_row(uint32_t i, const ivs_profile_desc **d, const ivs_stic_params **p)
{
  *d = ivs_profile_get(i);
  *p = ivs_stic_params_get(i);
  return *d != NULL && *p != NULL;
}

/* Every tick field is its cycle field times the registry's ticks per CPU cycle, and the frame length is the
 * product of the three registry time-base fields (D-07). The table is covered for every registry profile. */
static int msp_unit_conversion(void)
{
  uint32_t n = ivs_profile_count();
  uint32_t i;
  IVS_CHECK(n > 0u);
  IVS_CHECK(ivs_stic_params_count() == n);
  for (i = 0u; i < n; i++) {
    const ivs_profile_desc *d;
    const ivs_stic_params *p;
    uint64_t tpc;
    uint64_t frame;
    IVS_CHECK(msp_row(i, &d, &p));
    tpc = d->ticks_per_cpu_cycle;
    IVS_CHECK(tpc > 0u);
    IVS_CHECK(p->ticks_per_cpu_cycle == tpc);
    frame = tpc * (uint64_t)d->cpu_cycles_per_scanline * (uint64_t)d->scanlines_per_frame;
    IVS_CHECK(frame > 0u && frame <= 0xFFFFFFFFu);
    IVS_CHECK(p->frame_ticks == frame);
    IVS_CHECK(p->reg_window_ticks == (uint64_t)p->reg_window_cycles * tpc);
    IVS_CHECK(p->gmem_window_ticks == (uint64_t)p->gmem_window_cycles * tpc);
    IVS_CHECK(p->irq_low_ticks == (uint64_t)p->irq_low_cycles * tpc);
    IVS_CHECK(p->line_sample_lag_ticks == (uint64_t)p->line_sample_lag_cycles * tpc);
    IVS_CHECK(p->bus_first_start_ticks == (uint64_t)p->bus_first_start_cycles * tpc);
    IVS_CHECK(p->bus_pitch_ticks == (uint64_t)p->bus_pitch_cycles * tpc);
    IVS_CHECK(p->bus_hold_ticks == (uint64_t)p->bus_hold_cycles * tpc);
    IVS_CHECK(p->bus_fetch_offset_ticks == (uint64_t)p->bus_fetch_offset_cycles * tpc);
    IVS_CHECK(p->frame_phase_ticks < p->frame_ticks);
  }
  return IVS_TEST_PASS;
}

/* The per-frame event table (D-09): a frame start at 0, the register window close, the graphics-memory window
 * close, one row fetch per bus row at first_start + i x pitch + fetch_offset, and the frame end at F; ticks
 * ascend and the kinds come in the documented order. */
static int msp_event_table(void)
{
  uint32_t n = ivs_profile_count();
  uint32_t i;
  for (i = 0u; i < n; i++) {
    const ivs_profile_desc *d;
    const ivs_stic_params *p;
    uint32_t k;
    IVS_CHECK(msp_row(i, &d, &p));
    IVS_CHECK(p->bus_rows >= 1u && p->bus_rows <= p->bus_count);
    IVS_CHECK(p->bus_rows == p->video_card_rows);
    IVS_CHECK(p->event_count == 4u + p->bus_rows);
    IVS_CHECK(p->event_count <= IVS_STIC_EVENT_MAX);
    IVS_CHECK(p->event_kind[0] == IVS_STIC_EV_FRAME_START && p->event_tick[0] == 0u);
    IVS_CHECK(p->event_kind[1] == IVS_STIC_EV_REG_CLOSE && p->event_tick[1] == p->reg_window_ticks);
    IVS_CHECK(p->event_kind[2] == IVS_STIC_EV_GMEM_CLOSE && p->event_tick[2] == p->gmem_window_ticks);
    for (k = 0u; k < p->bus_rows; k++) {
      uint64_t want = (uint64_t)p->bus_first_start_ticks + (uint64_t)k * p->bus_pitch_ticks + p->bus_fetch_offset_ticks;
      IVS_CHECK(p->event_kind[3u + k] == IVS_STIC_EV_ROW_FETCH);
      IVS_CHECK(p->event_arg[3u + k] == k);
      IVS_CHECK(p->event_tick[3u + k] == want);
    }
    IVS_CHECK(p->event_kind[p->event_count - 1u] == IVS_STIC_EV_FRAME_END);
    IVS_CHECK(p->event_tick[p->event_count - 1u] == p->frame_ticks);
    for (k = 1u; k < p->event_count; k++) {
      IVS_CHECK(p->event_tick[k - 1u] <= p->event_tick[k]);
    }
    IVS_CHECK(d->scanlines_per_frame > 0u);
  }
  return IVS_TEST_PASS;
}

/* The access windows close in order and before the first bus window (D-05): reg <= gmem <= first_start, and the
 * interrupt level ends inside the frame. */
static int msp_window_order(void)
{
  uint32_t n = ivs_profile_count();
  uint32_t i;
  for (i = 0u; i < n; i++) {
    const ivs_profile_desc *d;
    const ivs_stic_params *p;
    IVS_CHECK(msp_row(i, &d, &p));
    IVS_CHECK(p->reg_window_ticks <= p->gmem_window_ticks);
    IVS_CHECK(p->gmem_window_ticks <= p->bus_first_start_ticks);
    IVS_CHECK(p->irq_low_ticks <= p->frame_ticks);
    IVS_CHECK(p->access_strobe_ticks < p->frame_ticks);
    IVS_CHECK(d->ticks_per_cpu_cycle > 0u);
  }
  return IVS_TEST_PASS;
}

/* The bus-window train tiles inside the frame (D-09): the last window ends no later than F, windows do not
 * overlap (pitch >= hold) and each row latch falls inside its own window (offset <= hold). */
static int msp_tiling_within_frame(void)
{
  uint32_t n = ivs_profile_count();
  uint32_t i;
  for (i = 0u; i < n; i++) {
    const ivs_profile_desc *d;
    const ivs_stic_params *p;
    uint64_t last_end;
    uint32_t k;
    IVS_CHECK(msp_row(i, &d, &p));
    IVS_CHECK(p->bus_count >= 1u);
    IVS_CHECK(p->bus_pitch_ticks >= p->bus_hold_ticks);
    IVS_CHECK(p->bus_fetch_offset_ticks <= p->bus_hold_ticks);
    last_end = (uint64_t)p->bus_first_start_ticks + (uint64_t)(p->bus_count - 1u) * p->bus_pitch_ticks + p->bus_hold_ticks;
    IVS_CHECK(last_end <= p->frame_ticks);
    for (k = 0u; k < p->bus_rows; k++) {
      uint64_t start = (uint64_t)p->bus_first_start_ticks + (uint64_t)k * p->bus_pitch_ticks;
      IVS_CHECK((uint64_t)p->event_tick[3u + k] >= start);
      IVS_CHECK((uint64_t)p->event_tick[3u + k] <= start + p->bus_hold_ticks);
    }
    IVS_CHECK(d->cpu_cycles_per_scanline > 0u);
  }
  return IVS_TEST_PASS;
}

/* The derived published surface (D-12, D-13, D-15): width = (card_columns - 1) x card_w + last_card_column_px,
 * height = card_rows x card_h, rows tightly packed, slot = header + plane with the header size the public
 * header names, the surface inside the object grid, and the slack the capacity rule needs for the registry's
 * maximum unit (U < F gives one extra frame). */
static int msp_geometry_derived(void)
{
  uint32_t n = ivs_profile_count();
  uint32_t i;
  for (i = 0u; i < n; i++) {
    const ivs_profile_desc *d;
    const ivs_stic_params *p;
    uint64_t u;
    uint64_t f;
    IVS_CHECK(msp_row(i, &d, &p));
    IVS_CHECK(p->video_last_column_px >= 1u && p->video_last_column_px <= p->video_card_w);
    IVS_CHECK(p->video_width == (p->video_card_columns - 1u) * p->video_card_w + p->video_last_column_px);
    IVS_CHECK(p->video_height == p->video_card_rows * p->video_card_h * p->video_row_lines); /* the published television-line count, 192 */
    IVS_CHECK(p->video_stride == p->video_width);
    IVS_CHECK(p->video_plane_bytes == p->video_width * p->video_height);
    IVS_CHECK(p->video_header_bytes == IVS_FRAME_HEADER_BYTES);
    IVS_CHECK(p->video_slot_bytes == p->video_header_bytes + p->video_plane_bytes);
    IVS_CHECK(p->video_width <= p->video_grid_w && p->video_height <= p->video_grid_h * p->video_row_lines);
    IVS_CHECK(p->video_blank_value >= p->video_colors && p->video_blank_value == IVS_PIXEL_BLANK);
    IVS_CHECK(p->video_colors == IVS_PIXEL_COLOR_MAX + 1u);
    IVS_CHECK(p->video_row_lines >= 1u);
    IVS_CHECK(p->video_display_off_fill == IVS_STIC_FILL_BORDER);
    u = d->psg_max_unit_ticks;
    f = p->frame_ticks;
    IVS_CHECK(u > 0u && 2u * u < f);
    IVS_CHECK(p->video_slack_frames == (u + f - 1u) / f);
  }
  return IVS_TEST_PASS;
}

/* The register file shape (D-04): 64 rows; the classes split as the register literal splits them (32 stored,
 * 8 collision, 2 strobe, 22 reserved); the STIC has 14 data pins so no mask has bit 15 or 14; a reserved or
 * strobe register stores nothing; every mode-select address decodes to a strobe-class register (its low six
 * bits); every side-effect row names a register of the file. */
static int msp_regmap_shape(void)
{
  uint32_t n = ivs_profile_count();
  uint32_t i;
  for (i = 0u; i < n; i++) {
    const ivs_profile_desc *d;
    const ivs_stic_params *p;
    uint32_t count[4] = {0u, 0u, 0u, 0u};
    uint32_t r;
    IVS_CHECK(msp_row(i, &d, &p));
    IVS_CHECK(IVS_STIC_REG_COUNT == 64u);
    for (r = 0u; r < IVS_STIC_REG_COUNT; r++) {
      IVS_CHECK(p->reg_class[r] <= IVS_STIC_CLASS_RESERVED);
      count[p->reg_class[r]]++;
      IVS_CHECK((p->reg_wmask[r] & 0xC000u) == 0u && (p->reg_rmask[r] & 0xC000u) == 0u);
      if (p->reg_class[r] == IVS_STIC_CLASS_RESERVED || p->reg_class[r] == IVS_STIC_CLASS_STROBE) {
        IVS_CHECK(p->reg_wmask[r] == 0u);
      }
    }
    IVS_CHECK(count[IVS_STIC_CLASS_STORED] == 32u);
    IVS_CHECK(count[IVS_STIC_CLASS_COLLISION] == 8u);
    IVS_CHECK(count[IVS_STIC_CLASS_STROBE] == 2u);
    IVS_CHECK(count[IVS_STIC_CLASS_RESERVED] == 22u);
    IVS_CHECK(p->mode_addr_count >= 1u && p->mode_addr_count <= IVS_STIC_MODE_ADDR_MAX);
    for (r = 0u; r < p->mode_addr_count; r++) {
      IVS_CHECK(p->reg_class[p->mode_addr[r] & 0x3Fu] == IVS_STIC_CLASS_STROBE);
    }
    IVS_CHECK(p->effect_count >= 1u && p->effect_count <= IVS_STIC_EFFECT_MAX);
    for (r = 0u; r < p->effect_count; r++) {
      IVS_CHECK(p->effect_addr[r] < IVS_STIC_REG_COUNT);
      IVS_CHECK(p->effect_access[r] <= IVS_STIC_ACCESS_WRITE);
      IVS_CHECK(p->effect_code[r] <= IVS_STIC_EFFECT_MODE_CS);
    }
    IVS_CHECK(p->alias_read_sensitive <= 1u);
    /* D61-02 selects open-while-blank (3), the shipped policy; the strict grom-read-while-blank policy (2) and the
     * test-only broad alternate (0) are retained only as stack-copy alternates in the tests. */
    IVS_CHECK(p->access_gating_when_off == IVS_STIC_OPEN_WHILE_BLANK);
    IVS_CHECK(p->display_latch_cleared_each_frame <= 1u);
  }
  return IVS_TEST_PASS;
}

/* The power-on record and the background span: the mode is one of the two modes, the latch a flag, the span
 * holds one word per card and lies wholly inside the 16-bit address space. */
static int msp_power_on(void)
{
  uint32_t n = ivs_profile_count();
  uint32_t i;
  for (i = 0u; i < n; i++) {
    const ivs_profile_desc *d;
    const ivs_stic_params *p;
    IVS_CHECK(msp_row(i, &d, &p));
    IVS_CHECK(p->power_on_mode == IVS_STIC_MODE_FGBG || p->power_on_mode == IVS_STIC_MODE_COLOR_STACK);
    IVS_CHECK(p->power_on_display_latch <= 1u);
    IVS_CHECK(p->backtab_words == p->video_card_columns * p->video_card_rows);
    IVS_CHECK(p->backtab_lo + p->backtab_words <= 0x10000u);
    IVS_CHECK(p->frame_phase_ticks < p->frame_ticks);
    IVS_CHECK(d->id[0] != '\0');
  }
  return IVS_TEST_PASS;
}

/* machine.stic.params.shared-constants (GRAM-06): the frame length the tests hardcode is the registry product, and the GRAM
 * base they hardcode is the first read-view address the generated decode maps to physical GRAM. The literals 59736 and
 * 0x3800 are the independent expected values; the derivations come from ivs_profile_get (independent of the STIC generator)
 * and ivs_memsys_describe (the generated decode). A decode that maps no address to GRAM fails the check rather than passing
 * silently - the not-found fallback is the negative control. */
static int msp_shared_constants(void)
{
  const ivs_profile_desc *d = ivs_profile_get(0u);
  const ivs_stic_params *p = ivs_stic_params_get(0u);
  uint64_t f;
  uint32_t addr;
  int found = 0;
  IVS_CHECK(d != NULL && p != NULL);
  f = (uint64_t)d->ticks_per_cpu_cycle * (uint64_t)d->cpu_cycles_per_scanline * (uint64_t)d->scanlines_per_frame;
  IVS_CHECK(f == 59736u);
  IVS_CHECK(p->frame_ticks == f);
  for (addr = 0u; addr <= 0xFFFFu && found == 0; addr++) {
    ivs_memsys_desc desc;
    IVS_CHECK(ivs_memsys_describe(0u, IVS_MEMSYS_VIEW_R, (uint16_t)addr, &desc) == IVS_OK);
    if (desc.phys == IVS_MEMSYS_PHYS_GRAM) {
      IVS_CHECK(addr == 0x3800u);
      found = 1;
    }
  }
  IVS_CHECK(found); /* the negative control: a decode with no GRAM fails the check, not silently passes */
  return IVS_TEST_PASS;
}

/* FX-frame-edge. The GI-derived schedule uses reset 5, MVII 8, 2482 NOPs at 6,
 * two SLLs at 8, then NOP/MOVR/SLL at 6/7/8. The direct write is at +6 of
 * the 11-cycle MVO. The profile processes the frame event first at equality. */
typedef struct edge_case {
  uint16_t tail;
  uint32_t cycles;
  uint64_t stamp;
  uint64_t finish;
  uint32_t blocked;
  uint32_t latch;
} edge_case;

static const edge_case edge_cases[] = {
    {0x034u, 6u, 59732u, 59752u, 1u, 0u},
    {0x086u, 7u, 59736u, 59756u, 0u, 1u},
    {0x04Cu, 8u, 59740u, 59760u, 0u, 1u},
};

static int edge_load(ivs_ms_inst *x, const edge_case *c)
{
  uint16_t words[IVS_MS_EXEC_BYTES / 2u] = {0x2B9u, 1u};
  for (size_t i = 2u; i < 0x9B4u; ++i) {
    words[i] = 0x034u;
  }
  words[0x9B4u] = words[0x9B5u] = 0x04Cu;
  words[0x9B6u] = c->tail;
  words[0x9B7u] = 0x241u;
  words[0x9B8u] = 0x020u;
  if (!ivs_ms_new(x, 0u)) {
    return 0;
  }
  if (!ivs_ms_load(x->m, IVS_KIND_EXEC, ivs_ms_exec_words(words, sizeof words / sizeof words[0]), IVS_MS_EXEC_BYTES) ||
      !ivs_ms_load(x->m, IVS_KIND_GROM, calloc(IVS_MS_GROM_BYTES, 1u), IVS_MS_GROM_BYTES) ||
      ivs_machine_reset(x->m, IVS_RESET_POWER_ON) != IVS_OK) {
    ivs_ms_free(x);
    return 0;
  }
  return 1;
}

typedef struct edge_observation {
  ivs_cp1610_result unit;
  ivs_cp1610_access access[IVS_CP1610_MAX_ACCESSES];
  uint64_t start;
  uint64_t end;
  uint64_t frame;
  uint32_t blocked;
  uint32_t latch;
} edge_observation;

static const char *edge_judge(const edge_case *c, const edge_observation *o)
{
  const ivs_cp1610_access *write = &o->access[2];
  if (o->unit.elapsed_cpu_cycles == 0u || o->end <= o->start) {
    return "stalled";
  }
  if (o->unit.n_accesses != 3u || write->kind != IVS_ACC_WRITE || write->addr != 0x20u || write->data != 1u) {
    return "missing display write";
  }
  if (o->start + 4u * write->offset_cpu_cycles != c->stamp) {
    return "write stamp";
  }
  if (o->unit.elapsed_cpu_cycles != 11u || o->end != c->finish) {
    return "elapsed time";
  }
  if (o->frame != 1u || o->blocked != c->blocked || o->latch != c->latch) {
    return "frame ownership";
  }
  return NULL;
}

static int edge_rejects(const edge_case *c, const edge_observation *changed, const char *reason)
{
  const char *error = edge_judge(c, changed);
  return error != NULL && strcmp(error, reason) == 0;
}

static int edge_controls(const edge_case *c, const edge_observation *live)
{
  edge_observation changed = *live;
  changed.unit.n_accesses--;
  if (!edge_rejects(c, &changed, "missing display write")) {
    return 0;
  }
  changed = *live;
  changed.unit.elapsed_cpu_cycles = 0u;
  if (!edge_rejects(c, &changed, "stalled")) {
    return 0;
  }
  changed = *live;
  changed.access[2].offset_cpu_cycles++;
  if (!edge_rejects(c, &changed, "write stamp")) {
    return 0;
  }
  changed = *live;
  changed.blocked = 1u - live->blocked;
  changed.latch = 1u - live->latch;
  return edge_rejects(c, &changed, "frame ownership");
}

static int edge_trace(ivs_machine *m, const edge_case *c)
{
  const struct ivs_machine *im = ivs_machine_from_handle(m);
  ivs_psg_sink sink;
  edge_observation o = {0};
  uint32_t count = 0u;
  ivs_psg_sink_init(&sink, NULL, 0u);
  for (uint32_t i = 0u; i < 2488u; ++i) {
    const uint32_t pc = i == 0u ? 0u : i == 1u ? 0x1000u : 0x1000u + i;
    const uint32_t opcode = i == 1u ? 0x2B9u : i < 2484u ? 0x034u : i < 2486u ? 0x04Cu :
                            i == 2486u ? c->tail : 0x241u;
    const uint32_t cycles = i == 0u ? 5u : i == 1u ? 8u : i < 2484u ? 6u : i < 2486u ? 8u :
                            i == 2486u ? c->cycles : 11u;
    const uint32_t accesses = i == 1u ? 2u : i == 2487u ? 3u : 1u;
    o.start = im->time_ticks;
    if (ivs_machine_step_unit_trace_internal(m, &o.unit, &sink, o.access, IVS_CP1610_MAX_ACCESSES) != IVS_OK) {
      return 0;
    }
    o.end = im->time_ticks;
    if (o.unit.pc_before != pc || o.unit.elapsed_cpu_cycles != cycles || o.end != o.start + 4u * cycles ||
        o.unit.n_accesses != accesses || o.unit.events != 0u ||
        o.unit.unit_kind != (i == 0u ? IVS_CP1610_UNIT_RESET_ENTRY : IVS_CP1610_UNIT_INSTR) ||
        (i != 0u && o.unit.opcode != opcode) || (i < 2487u && im->stic.frame_index != 0u)) {
      ivs_test_diag("edge unit %u PC %04x tick %llu", i, (unsigned)o.unit.pc_before, (unsigned long long)o.start);
      return 0;
    }
    count += accesses;
    for (uint32_t j = 0u; j < accesses; ++j) {
      const ivs_cp1610_access *a = &o.access[j];
      if (a->wait_cpu_cycles != 0u ||
          (j == 0u && (a->kind != (i == 0u ? IVS_ACC_IAB : IVS_ACC_FETCH) ||
                       a->offset_cpu_cycles != (i == 0u ? 1u : 0u) || a->addr != pc ||
                       a->data != (i == 0u ? 0x1000u : opcode))) ||
          (j == 1u && (a->kind != IVS_ACC_READ || a->offset_cpu_cycles != 4u || a->addr != pc + 1u ||
                       a->data != (i == 1u ? 1u : 0x20u)))) {
        ivs_test_diag("edge unit %u access %u", i, j);
        return 0;
      }
    }
  }
  o.frame = im->stic.frame_index;
  o.blocked = im->stic.blocked_writes;
  o.latch = im->stic.display_latch;
  const char *error = edge_judge(c, &o);
  if (error != NULL) {
    ivs_test_diag("edge %s at %llu, blocked %u latch %u", error, (unsigned long long)c->stamp, o.blocked, o.latch);
    return 0;
  }
  return count == 2491u && im->cpu.r[7] == 0x19B9u && edge_controls(c, &o);
}

static int edge_public(ivs_machine *m, const edge_case *c)
{
  ivs_info info = {.struct_size = sizeof info};
  ivs_run_report report = {.struct_size = sizeof report};
  ivs_stic_report stic = {.struct_size = sizeof stic};
  if (ivs_machine_info(m, &info) != IVS_OK || info.nominal_frame_ticks != 59736u ||
      info.video_slot_bytes < IVS_FRAME_HEADER_BYTES) {
    return 0;
  }
  uint8_t *video = malloc(info.video_slot_bytes);
  if (video == NULL) {
    return 0;
  }
  memset(video, 0xFF, info.video_slot_bytes);
  ivs_run_request request = {.struct_size = sizeof request, .flags = IVS_RUN_F_STOP_ON_FRAME,
                             .target_ticks = 59736u, .video = video, .video_capacity = info.video_slot_bytes};
  /* Frame 0 is blank in every case. Its display decision predates the strobe. */
  const uint8_t header[IVS_FRAME_HEADER_BYTES] = {0u, 0u, 0u, 0u, 0u, 0u, 0xE9u, 0x58u,
                                                  0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u,
                                                  0u, 0u, 0u, 159u, 0u, 0u, 0u, 192u};
  int ok = ivs_machine_run(m, &request, &report) == IVS_OK && report.stop_reason == IVS_STOP_FRAME &&
           report.units_executed == 2488u && report.elapsed_ticks == c->finish && report.now_ticks == c->finish &&
           report.overshoot_ticks == c->finish - 59736u && report.video_frames_completed == 1u &&
           report.video_first_index == 0u && report.last_frame_end_ticks == 59736u &&
           report.video_bytes_written == info.video_slot_bytes && memcmp(video, header, sizeof header) == 0 &&
           ivs_machine_stic_state(m, &stic) == IVS_OK && stic.frame_index == 1u && stic.frame_start_tick == 59736u &&
           stic.blocked_writes == c->blocked && stic.display_latch == c->latch;
  free(video);
  return ok;
}

static int edge_run(size_t index)
{
  const edge_case *c = &edge_cases[index];
  ivs_ms_inst x;
  if (!edge_load(&x, c)) {
    return IVS_TEST_FAIL;
  }
  int ok = edge_trace(x.m, c);
  ivs_ms_free(&x);
  if (!ok || !edge_load(&x, c)) {
    return IVS_TEST_FAIL;
  }
  ok = edge_public(x.m, c);
  ivs_ms_free(&x);
  if (!ok) {
    ivs_test_diag("public frame delivery at write tick %llu", (unsigned long long)c->stamp);
  }
  return ok ? IVS_TEST_PASS : IVS_TEST_FAIL;
}

static int edge_before(void) { return edge_run(0u); }
static int edge_equal(void) { return edge_run(1u); }
static int edge_after(void) { return edge_run(2u); }

/* FX-handoff. Phase 108 froze the listing and schedule before execution. */
enum path { EARLY, LATE, MASKED };

static int digest_matches(const uint8_t *bytes, size_t size, const char *hex)
{
  uint8_t digest[32];
  const char digits[] = "0123456789abcdef";
  ivs_sha256_digest(bytes, size, digest);
  for (size_t i = 0; i < sizeof digest; ++i) {
    if (hex[2 * i] != digits[digest[i] >> 4] || hex[2 * i + 1] != digits[digest[i] & 15u]) {
      return 0;
    }
  }
  return 1;
}

static int handoff_load(ivs_ms_inst *x, enum path path)
{
  static const char *const hashes[] = {
      "0f0b369cd2e6e790c4d6580ea4fe468a218b5c21065c57e085d06c071f12c3a1",
      "f395ed5a384244eb91ccf8f10789bcd3ac1c3f6110b66d3567327af9d332f183",
      "01681fd1384ce778ed4ba4ea3fb87ddb612b37a16d7295003f67be210570ef14",
  };
  uint16_t words[IVS_MS_EXEC_BYTES / 2u] = {
      0x2B8, 0x300, 0x200, 6, 0xB, 0x243, 0x20, 2, 0x200, 0x275, 0x86, 0x240, 0x20, 0x4E,
  };
  for (size_t i = 0xE; i < 0x27C; ++i) {
    words[i] = 0x34;
  }
  words[0x27C] = path == MASKED ? 3 : 2;
  words[0x27D] = path == LATE ? 0x2B9 : 0x86;
  words[0x27E] = path == LATE ? 1 : 0x34;
  words[0x27F] = 0x220;
  words[0x280] = 1;
  uint8_t *exec = ivs_ms_exec_words(words, sizeof words / sizeof words[0]);
  uint8_t *graphics = calloc(IVS_MS_GROM_BYTES, 1u);
  if (!exec || !graphics || !digest_matches(exec, IVS_MS_EXEC_BYTES, hashes[path]) ||
      !digest_matches(graphics, IVS_MS_GROM_BYTES,
                      "e5a00aa9991ac8a5ee3109844d84a55583bd20572ad3ffcd42792f3c36b183ad") ||
      !ivs_ms_new(x, 0u)) {
    free(exec);
    free(graphics);
    return 0;
  }
  if (!ivs_ms_load(x->m, IVS_KIND_EXEC, exec, IVS_MS_EXEC_BYTES)) {
    free(graphics);
    ivs_ms_free(x);
    return 0;
  }
  if (!ivs_ms_load(x->m, IVS_KIND_GROM, graphics, IVS_MS_GROM_BYTES) ||
      ivs_machine_reset(x->m, IVS_RESET_POWER_ON) != IVS_OK) {
    ivs_ms_free(x);
    return 0;
  }
  return 1;
}

typedef struct handoff_unit {
  ivs_cp1610_result result;
  ivs_cp1610_access access[IVS_CP1610_MAX_ACCESSES];
  uint64_t start, end;
  uint16_t pc, sp, counter, saved, next;
  uint32_t grants, accepted, latch, blocked;
  uint8_t busak, intff;
} handoff_unit;

static int observe(ivs_machine *m, handoff_unit *u)
{
  const struct ivs_machine *im = ivs_machine_from_handle(m);
  ivs_psg_sink sink;
  ivs_psg_sink_init(&sink, NULL, 0u);
  u->start = im->time_ticks;
  if (ivs_machine_step_unit_trace_internal(m, &u->result, &sink, u->access, IVS_CP1610_MAX_ACCESSES) != IVS_OK) {
    return 0;
  }
  u->end = im->time_ticks;
  u->pc = im->cpu.r[7];
  u->sp = im->cpu.r[6];
  u->counter = im->cpu.r[3];
  u->saved = im->mem.sysram[0x100];
  u->next = im->mem.sysram[0x101];
  u->grants = im->stic.grants_in_frame;
  u->accepted = im->stic.irq_accepted;
  u->latch = im->stic.display_latch;
  u->blocked = im->stic.blocked_writes;
  u->busak = im->cpu.busak;
  u->intff = im->cpu.intff;
  return 1;
}

static int access_is(const handoff_unit *u, size_t i, uint8_t kind, uint32_t offset, uint16_t addr, uint16_t data)
{
  const ivs_cp1610_access *a = &u->access[i];
  return i < u->result.n_accesses && a->kind == kind && a->offset_cpu_cycles == offset &&
         a->addr == addr && a->data == data && a->wait_cpu_cycles == 0;
}

static const char *judge(const handoff_unit *u, uint32_t cycle, uint16_t pc, uint32_t kind, uint32_t length)
{
  if (u->end <= u->start || !u->result.elapsed_cpu_cycles) {
    return "stall";
  }
  if (u->start != 4u * cycle || u->result.pc_before != pc) {
    return "start";
  }
  if (u->result.unit_kind != kind) {
    return "ownership";
  }
  if (u->result.elapsed_cpu_cycles != length || u->end != 4u * (cycle + length)) {
    return "duration";
  }
  if (kind == IVS_CP1610_UNIT_BUS_GRANT) {
    const int release = length == 2;
    if (u->pc != pc || u->result.n_accesses || u->busak == release ||
        u->result.events != (release ? IVS_CP1610_EV_BUS_RELEASED : 0u)) {
      return "grant";
    }
  } else if (kind == IVS_CP1610_UNIT_INT_ENTRY) {
    const uint16_t sp = cycle == 14942 && u->saved == 0x127E ? 0x301 : 0x300;
    if (u->result.n_accesses != 3 || !access_is(u, 0, IVS_ACC_INTAK, 0, sp, 0) ||
        !access_is(u, 1, IVS_ACC_DW, 2, sp, pc) || !access_is(u, 2, IVS_ACC_IAB, 5, 0, 0x1004) ||
        u->pc != 0x1004 || u->sp != sp + 1 || (sp == 0x301 ? u->next : u->saved) != pc || u->intff || !u->accepted) {
      return "entry";
    }
  } else if (kind == IVS_CP1610_UNIT_INSTR && !access_is(u, 0, IVS_ACC_FETCH, 0, pc, u->result.opcode)) {
    return "fetch";
  }
  return NULL;
}

static int check_unit(ivs_machine *m, handoff_unit *u, uint32_t cycle, uint16_t pc, uint32_t kind, uint32_t length)
{
  if (!observe(m, u)) {
    return 0;
  }
  const char *error = judge(u, cycle, pc, kind, length);
  if (error) {
    ivs_test_diag("cycle %u %s: observed PC %04x kind %u length %u", cycle, error,
                  (unsigned)u->result.pc_before, (unsigned)u->result.unit_kind, u->result.elapsed_cpu_cycles);
    return 0;
  }
  return 1;
}

static int instruction(ivs_machine *m, handoff_unit *u, uint32_t cycle, uint16_t pc, uint32_t length,
                       uint16_t opcode, uint16_t operand)
{
  if (!check_unit(m, u, cycle, pc, IVS_CP1610_UNIT_INSTR, length) || u->result.opcode != opcode) {
    return 0;
  }
  if (u->result.events || u->busak) {
    return 0;
  }
  const int write = opcode == 0x240 || opcode == 0x243;
  const int reads = write || opcode == 0x2B8 || opcode == 0x2B9 || opcode == 0x200 || opcode == 0x220;
  return u->result.n_accesses == 1 + reads + write &&
         (!reads || access_is(u, 1, IVS_ACC_READ, 4, (uint16_t)(pc + 1), operand)) &&
         (!write || access_is(u, 2, IVS_ACC_WRITE, 6, operand, opcode == 0x240 ? 0x300 : u->counter));
}

static int startup(ivs_machine *m, handoff_unit *u, enum path path)
{
  if (!check_unit(m, u, 0, 0, IVS_CP1610_UNIT_RESET_ENTRY, 5) || u->result.n_accesses != 1 ||
      !access_is(u, 0, IVS_ACC_IAB, 1, 0, 0x1000) ||
      !instruction(m, u, 5, 0x1000, 8, 0x2B8, 0x300) ||
      !instruction(m, u, 13, 0x1002, 9, 0x200, 6) ||
      !instruction(m, u, 22, 0x100A, 7, 0x86, 0) || u->sp != 0x300 ||
      !instruction(m, u, 29, 0x100B, 11, 0x240, 0x20) || !u->latch ||
      !instruction(m, u, 40, 0x100D, 8, 0x4E, 0)) {
    return 0;
  }
  for (uint16_t i = 0; i < 622; ++i) {
    if (!instruction(m, u, 48u + 6u * i, (uint16_t)(0x100E + i), 6, 0x34, 0)) {
      return 0;
    }
  }
  return instruction(m, u, 3780, 0x127C, 4, path == MASKED ? 3 : 2, 0) &&
         u->intff == (path != MASKED) &&
         instruction(m, u, 3784, 0x127D, path == LATE ? 8u : 7u, path == LATE ? 0x2B9 : 0x86, 1) &&
         u->sp == 0x300 && !u->counter && !u->accepted;
}

static int rejects(handoff_unit u, uint32_t cycle, uint16_t pc, uint32_t kind, uint32_t length, const char *reason)
{
  const char *error = judge(&u, cycle, pc, kind, length);
  return error && strcmp(error, reason) == 0;
}

static int grants(ivs_machine *m, handoff_unit *u, uint32_t first, uint32_t release, uint16_t pc, uint32_t count)
{
  for (uint32_t cycle = first; cycle <= release; ++cycle) {
    const uint32_t length = cycle == release ? 2u : 1u;
    if (!check_unit(m, u, cycle, pc, IVS_CP1610_UNIT_BUS_GRANT, length) ||
        u->grants != count + (cycle == release)) {
      return 0;
    }
    if (cycle == first) {
      handoff_unit stalled = *u;
      stalled.end = stalled.start;
      if (!rejects(stalled, cycle, pc, IVS_CP1610_UNIT_BUS_GRANT, 1, "stall")) {
        return 0;
      }
    }
  }
  handoff_unit drift = *u;
  drift.end += 4;
  drift.result.elapsed_cpu_cycles++;
  return rejects(drift, release, pc, IVS_CP1610_UNIT_BUS_GRANT, 2, "duration");
}

static int first_handoff(ivs_machine *m, handoff_unit *u, enum path path)
{
  if (!startup(m, u, path)) {
    return 0;
  }
  if (path == EARLY) {
    if (!check_unit(m, u, 3791, 0x127E, IVS_CP1610_UNIT_INT_ENTRY, 9)) {
      return 0;
    }
    handoff_unit changed = *u;
    changed.result.unit_kind = IVS_CP1610_UNIT_BUS_GRANT;
    if (!rejects(changed, 3791, 0x127E, IVS_CP1610_UNIT_INT_ENTRY, 9, "ownership")) {
      return 0;
    }
    changed = *u;
    changed.access[1].data++;
    if (!rejects(changed, 3791, 0x127E, IVS_CP1610_UNIT_INT_ENTRY, 9, "entry") ||
        !instruction(m, u, 3800, 0x1004, 6, 0xB, 0) || u->counter != 1) {
      return 0;
    }
    changed = *u;
    changed.result.n_accesses = 0;
    return rejects(changed, 3800, 0x1004, IVS_CP1610_UNIT_INSTR, 6, "fetch") &&
           grants(m, u, 3806, 3906, 0x1005, 0) && u->saved == 0x127E && u->sp == 0x301 &&
           instruction(m, u, 3908, 0x1005, 11, 0x243, 0x20) && u->blocked == 1;
  }
  if (path == MASKED && !instruction(m, u, 3791, 0x127E, 6, 0x34, 0)) {
    return 0;
  }
  return grants(m, u, path == LATE ? 3792u : 3797u, 3906, 0x127F, 0) &&
         !u->saved && !u->accepted && !u->counter && u->sp == 0x300 &&
         instruction(m, u, 3908, 0x127F, 9, 0x220, 1);
}

static int branches(ivs_machine *m, handoff_unit *u, uint32_t start, uint32_t stop)
{
  for (uint32_t cycle = start; cycle < stop; cycle += 9) {
    if (!instruction(m, u, cycle, 0x127F, 9, 0x220, 1) || u->pc != 0x127F) {
      return 0;
    }
  }
  return u->end == 4u * stop;
}

static int train(ivs_machine *m, handoff_unit *u, uint32_t start, uint32_t frame, uint32_t first)
{
  for (uint32_t i = first; i < 13; ++i) {
    const uint32_t window = frame + 3791u + 912u * i;
    /* Round the first sampled request up to the next loop boundary. */
    const uint32_t grant = start + (window + 9u - start) / 9u * 9u;
    if (!branches(m, u, start, grant) || !grants(m, u, grant, window + 115u, 0x127F, i)) {
      return 0;
    }
    start = window + 117u;
  }
  return branches(m, u, start, frame + 14942u);
}

static int rearmed(const handoff_unit *u, uint16_t counter)
{
  return u->latch == 1 && u->counter == counter && u->accepted && !u->intff &&
         u->blocked == (uint32_t)(counter - 1) && u->end == 14968u * 4u;
}

static int two_frames(ivs_machine *m, handoff_unit *u, enum path path)
{
  const int early = path == EARLY;
  if (early && (!instruction(m, u, 3919, 0x1007, 4, 2, 0) ||
                !instruction(m, u, 3923, 0x1008, 9, 0x200, 0x275))) {
    return 0;
  }
  if (!train(m, u, early ? 3932u : 3917u, 0, 1) || u->accepted || u->grants || u->latch ||
      u->intff != (path != MASKED)) {
    return 0;
  }
  if (path == MASKED) {
    return branches(m, u, 14942, 29873) && !u->accepted && !u->saved && !u->counter && !u->latch &&
           !u->intff && u->sp == 0x300;
  }
  const uint16_t sp = early ? 0x301 : 0x300;
  const uint16_t counter = early ? 2 : 1;
  if (!check_unit(m, u, 14942, 0x127F, IVS_CP1610_UNIT_INT_ENTRY, 9) ||
      u->sp != sp + 1 || u->saved != (early ? 0x127E : 0x127F) || u->next != (early ? 0x127F : 0) ||
      !instruction(m, u, 14951, 0x1004, 6, 0xB, 0) || u->counter != counter ||
      !instruction(m, u, 14957, 0x1005, 11, 0x243, 0x20)) {
    return 0;
  }
  if (!rearmed(u, counter)) {
    ivs_test_diag("rearm at 14963: latch %u blocked %u", u->latch, u->blocked);
    return 0;
  }
  handoff_unit missing = *u;
  missing.latch = 0;
  return !rearmed(&missing, counter) && instruction(m, u, 14968, 0x1007, 4, 2, 0) && u->intff &&
         instruction(m, u, 14972, 0x1008, 9, 0x200, 0x275) && train(m, u, 14981, 14934, 0) &&
         u->counter == counter && u->saved == (early ? 0x127E : 0x127F);
}

static int frame_header(const uint8_t *video, unsigned frame, int displayed)
{
  const uint8_t expected[IVS_FRAME_HEADER_BYTES] = {
      0, 0, 0, 0, 0, (uint8_t)frame, frame ? 0xD2 : 0xE9, frame ? 0xB0 : 0x58,
      0, 0, 0, 0, 0, 0, 0, (uint8_t)frame,
      0, 0, 0, 159, 0, 0, 0, 192, 0, 0, 0, (uint8_t)displayed,
  };
  return memcmp(video, expected, sizeof expected) == 0;
}

static int public_frames(ivs_machine *m, enum path path)
{
  ivs_info info = {.struct_size = sizeof info};
  if (ivs_machine_info(m, &info) != IVS_OK || info.video_slot_bytes < IVS_FRAME_HEADER_BYTES) {
    return 0;
  }
  uint8_t *video = malloc(info.video_slot_bytes);
  if (!video) {
    return 0;
  }
  ivs_run_request request = {.struct_size = sizeof request, .flags = IVS_RUN_F_STOP_ON_FRAME,
                             .target_ticks = 120000, .video = video, .video_capacity = info.video_slot_bytes};
  int ok = 1;
  for (unsigned frame = 0; frame < 2 && ok; ++frame) {
    const int displayed = !frame || path != MASKED;
    const unsigned end = frame ? 119472u : 59736u;
    const unsigned now = frame ? (displayed ? 119504u : 119492u) : 59768u;
    ivs_run_report report = {.struct_size = sizeof report};
    memset(video, 0xFF, info.video_slot_bytes);
    ok = ivs_machine_run(m, &request, &report) == IVS_OK && report.stop_reason == IVS_STOP_FRAME &&
         report.units_executed > 0 && report.elapsed_ticks == now - (frame ? 59768u : 0u) &&
         report.now_ticks == now && report.video_frames_completed == 1 && report.video_first_index == frame &&
         report.last_frame_end_ticks == end && report.video_bytes_written == info.video_slot_bytes &&
         frame_header(video, frame, displayed);
    if (!ok) {
      ivs_test_diag("frame %u: now %llu flags %u", frame, (unsigned long long)report.now_ticks, video[27]);
      break;
    }
    const struct ivs_machine *im = ivs_machine_from_handle(m);
    const uint16_t entries = (uint16_t)((path == EARLY) + (frame && path != MASKED));
    ok = im->cpu.r[3] == entries && im->cpu.r[6] == 0x300 + entries && im->cpu.r[7] == 0x127F &&
         im->stic.frame_index == frame + 1 && !im->stic.late_grants;
    if (!ok) {
      break;
    }
    video[27] ^= 1;
    ok = !frame_header(video, frame, displayed);
  }
  free(video);
  return ok;
}

static int handoff(void)
{
  for (enum path path = EARLY; path <= MASKED; ++path) {
    ivs_ms_inst x;
    handoff_unit u = {0};
    if (!handoff_load(&x, path)) {
      return IVS_TEST_FAIL;
    }
    int ok = first_handoff(x.m, &u, path) && two_frames(x.m, &u, path);
    ivs_ms_inst twin;
    if (handoff_load(&twin, path)) {
      const int public_ok = public_frames(twin.m, path);
      ivs_ms_free(&twin);
      ok = ok && public_ok;
    } else {
      ok = 0;
    }
#ifdef IVS_FAULT_STIC_LINE_LAG_IGNORED
    if (!ok && path == EARLY && rejects(u, 3791, 0x127E, IVS_CP1610_UNIT_INT_ENTRY, 9, "ownership") &&
        !judge(&u, 3791, 0x127E, IVS_CP1610_UNIT_BUS_GRANT, 1) && !u.saved && !u.accepted &&
        grants(x.m, &u, 3792, 3905, 0x127E, 0) && instruction(x.m, &u, 3907, 0x127E, 6, 0x34, 0)) {
      ivs_test_diag("zero lag confirmed: grant 3791 release 3905 resume 3907");
    }
#endif
    ivs_ms_free(&x);
    if (!ok) {
      ivs_test_diag("path %u failed at tick %llu", (unsigned)path, (unsigned long long)u.start);
      return IVS_TEST_FAIL;
    }
  }
  return IVS_TEST_PASS;
}

const ivs_test_case ivs_machine_stic_params_cases[] = {
    {"machine.stic.edge.before", edge_before, NULL},
    {"machine.stic.edge.equal", edge_equal, NULL},
    {"machine.stic.edge.after", edge_after, NULL},
    {"machine.stic.handoff", handoff, NULL},
    {"machine.stic.params.event-table", msp_event_table, NULL},
    {"machine.stic.params.geometry-derived", msp_geometry_derived, NULL},
    {"machine.stic.params.power-on", msp_power_on, NULL},
    {"machine.stic.params.regmap-shape", msp_regmap_shape, NULL},
    {"machine.stic.params.shared-constants", msp_shared_constants, NULL},
    {"machine.stic.params.tiling-within-frame", msp_tiling_within_frame, NULL},
    {"machine.stic.params.unit-conversion", msp_unit_conversion, NULL},
    {"machine.stic.params.window-order", msp_window_order, NULL},
};
const size_t ivs_machine_stic_params_count = sizeof ivs_machine_stic_params_cases / sizeof ivs_machine_stic_params_cases[0];
