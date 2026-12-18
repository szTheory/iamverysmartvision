/* SPDX-License-Identifier: MIT */
/* Suite video (VID-03, plan 06-09): the raw framebuffer slot, its per-frame chain, the video buffer rules, the frame stop and the
 * geometry. One executable; each family file defines its case table declared here and video_main.c concatenates them into one suite.
 * Expected values come from the two independent literals through cmake/IvsVideoLiterals.cmake (never the profile or the core) or are
 * relations to the generated ivs_stic_params; no value is copied from a core table (D-02). Stand-in guests are the sc_* builders of
 * tests/stic/stic_progs.c (decles derived in the comments of stic_cases.h). */
#ifndef IVS_VIDEO_CASES_H
#define IVS_VIDEO_CASES_H

#include <stddef.h>
#include <stdint.h>

#include "ivs_test.h"
#include "machine/machine.h"
#include "stic_cases.h"

#define VC_CHECK(cond)                                                                                 \
  do {                                                                                                 \
    if (!(cond)) {                                                                                     \
      ivs_test_diag("check failed at line %d: %s", __LINE__, #cond);                                   \
      return IVS_TEST_FAIL;                                                                            \
    }                                                                                                  \
  } while (0)

extern const ivs_test_case ivs_video_geom_cases[];
extern const size_t ivs_video_geom_count;
extern const ivs_test_case ivs_video_slot_cases[];
extern const size_t ivs_video_slot_count;
extern const ivs_test_case ivs_video_buffers_cases[];
extern const size_t ivs_video_buffers_count;
extern const ivs_test_case ivs_video_stop_cases[];
extern const size_t ivs_video_stop_count;
extern const ivs_test_case ivs_video_slice_cases[];
extern const size_t ivs_video_slice_count;
extern const ivs_test_case ivs_video_fgbg_cases[];
extern const size_t ivs_video_fgbg_count;
extern const ivs_test_case ivs_video_card_cases[];
extern const size_t ivs_video_card_count;
extern const ivs_test_case ivs_video_probe_cases[];
extern const size_t ivs_video_probe_count;
extern const ivs_test_case ivs_video_meta_cases[];
extern const size_t ivs_video_meta_count;
extern const ivs_test_case ivs_video_cstack_cases[];
extern const size_t ivs_video_cstack_count;
extern const ivs_test_case ivs_video_judge_cases[];
extern const size_t ivs_video_judge_count;
extern const ivs_test_case ivs_video_mob_cases[];
extern const size_t ivs_video_mob_count;
extern const ivs_test_case ivs_video_collision_cases[];
extern const size_t ivs_video_collision_count;
extern const ivs_test_case ivs_video_border_cases[];
extern const size_t ivs_video_border_count;
extern const ivs_test_case ivs_video_delay_cases[];
extern const size_t ivs_video_delay_count;
extern const ivs_test_case ivs_video_flicker_cases[];
extern const size_t ivs_video_flicker_count;

/* ---- the independent literals (video_geom.c includes the generated ivs_video_lit.inc) ---- */
const uint8_t *vl_h(uint32_t k);           /* the chain value h0, h1 or h2 (32 bytes) */
const uint8_t *vl_header(uint32_t k);      /* the framed 32-byte header of display-off slot 0 or 1 */
const uint8_t *vl_slot_sha(uint32_t k);    /* the SHA-256 of the whole display-off slot 0 or 1 */
const ivs_test_source *vl_source_table(size_t *n);

/* ---- a run harness over the internal step seam (video_progs.c) ----
 * A POWERED instance of the guest w[0..n) with a per-call sink that carries a video buffer of cap bytes (a poisoned heap buffer) or,
 * for cap 0, the counting video sink. The sink lives across vp_until calls, so its counters accumulate. */
typedef struct vp_run {
  ivs_ms_inst x;
  uint8_t *buf;
  uint64_t cap;
  ivs_psg_sink sink;
} vp_run;
#define VP_POISON 0xA5u
int vp_new(vp_run *r, const uint16_t *w, size_t n, uint64_t cap);
/* Steps units through the seam while machine time is below ticks (at most 400,000 units); 1 on success. */
int vp_until(vp_run *r, uint64_t ticks);
const struct ivs_machine *vp_im(const vp_run *r);
void vp_free(vp_run *r);

/* Guests: [DIS] B self, never strobing the display (3 words); MVII #v, R0 and MVO R0, $002C (the border color), then [DIS] B self. */
size_t vp_prog_off(uint16_t *w);
size_t vp_prog_border(uint16_t *w, uint32_t value);
/* MVO R0, $0020 once (the display-enable strobe in the register window of frame 0), then [DIS] B self. */
size_t vp_prog_strobe_once(uint16_t *w);
/* MVI $0021, R1 (a read inside the register window: the mode becomes Color Stack), then the strobe once and [DIS] B self (9 words); and
 * the same read then a strobe in an endless loop (MVO R0, $0020 and a branch back: every frame is displayed). */
size_t vp_prog_cs_strobe_once(uint16_t *w);
size_t vp_prog_cs_strobe_loop(uint16_t *w);


/* ---- the hand-derived frames and the card bit roles (plan 06-10; cmake/IvsVideoFrames.cmake -> ivs_video_frames.inc, video_fgbg.c) ----
 * The expected planes are the committed literals of plan 06-01 (never a run). A vf_frame is one frame literal: the mode (0 Foreground/
 * Background, 1 Color Stack), display, border, the four stack values, the fill word of every unlisted cell, the listed cells (row,
 * column, word, source line, annotation string), the graphics RAM patterns, the 96 plane lines of 160 symbols (- is the cut-off pixel,
 * 0xFF) and the SHA-256 of the 159-column text form. A vf_role is one row of data/video/cards.literal.txt. */
typedef struct vf_cell {
  uint32_t r;
  uint32_t c;
  uint32_t word;
  uint32_t line;
  const char *ann;
} vf_cell;
typedef struct vf_gram {
  uint32_t card;
  uint8_t b[8];
} vf_gram;
typedef struct vf_frame {
  const char *name;
  uint32_t mode;
  uint32_t display;
  uint32_t border;
  uint32_t stack[4];
  uint32_t fill;
  uint32_t n_cells;
  const vf_cell *cells;
  uint32_t n_gram;
  const vf_gram *gram;
  const char *const *plane;
  const char *sha_text;
  uint32_t plane_line;
} vf_frame;
typedef struct vf_role {
  const char *variant;
  uint32_t bit;
  const char *role;
} vf_role;

/* A vm_frame is one hand-derived frame literal of the moving-object oracle (plan 08-04; cmake/IvsVideoFrames.cmake with FRAMESET=mob ->
 * ivs_mob_frames.inc, tests/video/video_mob.c): the fields of a vf_frame plus the number of `unknown` rectangles. The plane lines hold
 * 160 symbols with `-` kept as the wildcard (a position inside an unknown rectangle, and the cut-off pixel of column 19), and sha_text is empty
 * for a frame whose literal says `sha256-text none`. The table vm_frames is separate from vf_frames, so no loop of the card families sees it. */
typedef struct vm_frame {
  const char *name;
  uint32_t mode;
  uint32_t display;
  uint32_t border;
  uint32_t stack[4];
  uint32_t fill;
  uint32_t n_cells;
  const vf_cell *cells;
  uint32_t n_gram;
  const vf_gram *gram;
  const char *const *plane;
  const char *sha_text;
  uint32_t n_unknown;
  uint32_t plane_line;
} vm_frame;

/* One row of data/video/mob.literal.txt: the register (mobx, moby or moba), the bit 0..15 and its role (video_mob.c; the register-bit sweep). */
typedef struct vm_role {
  const char *reg;
  uint32_t bit;
  const char *role;
} vm_role;

#define VF_PLANE_W 160u
#define VF_PLANE_H 192u
#define VF_PLANE_BYTES (VF_PLANE_W * VF_PLANE_H)
/* The committed frame literals are 192 television lines and the published working plane is 160 x 192 (one row per television line), so the
 * readers compare the whole plane against the whole literal (stride 1, no sampling). The height relation is pinned at compile time: a literal of
 * any other height fails the build instead of indexing past the generated array. */
#define VF_LITERAL_H 192u
#define VF_LITERAL_STRIDE (VF_LITERAL_H / VF_PLANE_H)
_Static_assert(VF_LITERAL_H == VF_PLANE_H, "a frame literal holds one television line per published plane row");
/* The frame length and the guest GRAM base are relations, not copies. vf_frame_ticks is the profile's own frame_ticks through the generated
 * STIC table; vf_gram_base is the first read-view address the generated memsys decode maps to physical GRAM. The GRAM scan caches its
 * answer in a function-local static, so it runs once per translation unit (the video tests are not under c-purity, which is what lets the
 * static live in a header). Both are called only from runtime expressions, never a static initializer. */
static inline uint32_t vf_frame_ticks(void)
{
  const ivs_stic_params *p = ivs_stic_params_get(0u);
  return p != NULL ? p->frame_ticks : 0u;
}
static inline uint32_t vf_gram_base(void)
{
  static uint32_t base = 0u;
  static int scanned = 0;
  if (scanned == 0) {
    uint32_t addr;
    for (addr = 0u; addr <= 0xFFFFu; addr++) {
      ivs_memsys_desc d;
      if (ivs_memsys_describe(0u, IVS_MEMSYS_VIEW_R, (uint16_t)addr, &d) == IVS_OK && d.phys == IVS_MEMSYS_PHYS_GRAM) {
        base = addr;
        break;
      }
    }
    scanned = 1;
  }
  return base;
}
#define VF_GRAM_BASE vf_gram_base() /* the graphics RAM word of (card, row y) is VF_GRAM_BASE + 8 card + y (the raw poke seam) */
#define VF_BACKTAB_BASE 0x0200u

uint32_t vf_frame_count(void);
const vf_frame *vf_frame_get(uint32_t i);
const vf_role *vf_role_table(size_t *n);
const ivs_test_source *vf_source_table(size_t *n);
/* The sources of the moving-object include (video_mob.c): the ten F-M literals and the profile. */
const ivs_test_source *vm_source_table(size_t *n);
/* The moving-object scene shared by the families video.mob., video.border., video.hdelay., video.vdelay. and video.delay. (video_mob.c, plan 08-06):
 * frame literal i of F-M0..F-M9 (NULL beyond), the static memory system and STIC state a scene is built in, the rendered and the expected plane
 * (160 x 96 bytes each, the `-` wildcard is 0xFF). vm_scene builds the cards, the BACKTAB, the color stack and the border of literal f on a fresh
 * memory system with every MOB register at its reset value and returns the profile parameters; vm_put programs MOB i; vm_render renders the whole
 * plane through ivs_stic_render_plane in the state of the scene; vm_expected expands a literal into an expected plane; vm_fixture_ok checks a
 * literal before it judges anything (hash and wildcard rules); vm_matches compares the rendered plane with the literal (positions, a wildcard
 * skipped, then the hash when the literal has one); vm_first_diff is the position comparison alone. */
#define VM_FRAMES 10u
const vm_frame *vm_frame_get(uint32_t i);
ivs_memsys *vm_mem_get(void);
ivs_stic_state *vm_state_get(void);
uint8_t *vm_plane_buf(void);
uint8_t *vm_exp_buf(void);
const ivs_stic_params *vm_scene(const vm_frame *f);
void vm_put(uint32_t i, uint32_t xw, uint32_t yw, uint32_t aw);
uint32_t vm_render(const ivs_stic_params *p, uint32_t displayed, uint8_t *plane);
void vm_expected(const vm_frame *f, uint8_t *exp);
int vm_fixture_ok(const vm_frame *f);
int vm_matches(const vm_frame *f);
long vm_first_diff(const uint8_t *got, const uint8_t *exp, uint32_t *skipped);
/* The count of published positions of color col in the rendered plane, and 1 when two planes differ in a published position. */
uint32_t vm_count(uint32_t col);
int vm_planes_differ(const uint8_t *a, const uint8_t *b);
/* The sliced-run harness of video.mob.slice-invariant over any guest: VM_TOTAL ticks in calls of `slice` ticks (0: one call) of the guest w[0..n),
 * the delivered slots appended to out (room for VM_CAP bytes); the byte count, or (uint64_t)-1 on a failure. vm_slice_one runs a second
 * instance in calls of `slice` ticks and compares the slots, the whole instance storage and the video chain with the reference (ref, a). */
#define VM_SLOT_BYTES 30560u
#define VM_F vf_frame_ticks()
#define VM_TOTAL (3u * VM_F + 4000u)
#define VM_CAP ((uint64_t)VM_SLOT_BYTES * 5u)
uint64_t vm_run_sliced(ivs_ms_inst *x, const uint16_t *w, size_t n, uint64_t slice, uint8_t *out);
int vm_slice_one(uint64_t slice, uint8_t *ref, uint64_t ref_bytes, const ivs_ms_inst *a, const uint16_t *w, size_t n);

/* The expected 160 x 96 plane of a frame literal (the symbol - is IVS_PIXEL_BLANK) and its 240 BACKTAB words (the fill word, then the cells). */
void vf_expected(const vf_frame *f, uint8_t *exp);
void vf_words(const vf_frame *f, uint16_t *words);
/* The unit-path memory system (a static instance, cleared): graphics RAM poked through the raw seam, then a frame rendered. */
ivs_memsys *vf_mem(void);
void vf_mem_clear(void);
void vf_poke_gram_card(ivs_memsys *m, uint32_t card, const uint8_t b[8]);
void vf_poke_gram(ivs_memsys *m, const vf_frame *f);
void vf_render_words(const uint16_t *words, uint32_t mode, uint8_t *plane);
/* The same with the four color-stack values (NULL is four zeros) and the final pointer of the render (NULL when not wanted). */
void vf_render_cs(const uint16_t *words, uint32_t mode, const uint32_t stack[4], uint8_t *plane, uint32_t *final_pos);
/* The frame tests of video_fgbg.c shared with video_cstack.c: frame index i of the generated table of the given mode, unit path and machine path. */
int vf_unit(uint32_t i, uint32_t mode);
int vf_machine(uint32_t i, uint32_t mode);
void vf_render_frame(const vf_frame *f, uint8_t *plane);
/* The index of the first byte at which got (stride gs) differs from exp (stride es) over w columns and h rows, or -1; and the printout of
 * the card that holds it (two 8 x 8 blocks with the word, the annotation, the vector name and the literal line number). */
long vf_first_diff(const uint8_t *got, uint32_t gs, const uint8_t *exp, uint32_t es, uint32_t w, uint32_t h);
/* The card renderer emits 96 display rows while the literal plane holds 192 television lines: compare display row d of got (stride gs) with
 * BOTH literal rows 2d and 2d+1 of exp (stride es) over w columns. Returns the first differing display-row index w + column, or -1. */
long vf_first_diff_dup(const uint8_t *got, uint32_t gs, const uint8_t *exp, uint32_t es, uint32_t w, uint32_t display_rows);
/* Copy a 96 display-row plane (stride) onto both television lines of a 192-row plane: dst[2d] = dst[2d+1] = src[d] over w columns. */
void vf_dup_plane(const uint8_t *src, uint32_t gs, uint8_t *dst, uint32_t es, uint32_t w, uint32_t display_rows);
void vf_report(const vf_frame *f, const uint8_t *got, uint32_t gs, const uint8_t *exp, uint32_t es, long idx);
/* The SHA-256 (64 lower-case hex digits and a NUL into hex, 65 bytes) of the canonical text of a plane of w columns: uppercase hex
 * digits, w characters and an LF per line, built here (independent of the core's frame writer). The plane is VF_PLANE_H television lines. */
void vf_text_sha(const uint8_t *plane, uint32_t stride, uint32_t w, char *hex);
/* The test-side word-versus-fields encoder (vid_fields.c, encode direction only; no include from core/src). */
uint32_t vid_encode_fgbg(uint32_t fg, uint32_t bg, uint32_t sel, uint32_t card);
/* The Color Stack word of a graphics ROM card (sel 0, fg 0..7) or graphics RAM card (sel 1, fg 0..15, bit 12 is foreground bit 3), from the roles of
 * the cs-grom and cs-gram rows of data/video/cards.literal.txt; adv sets bit 13. */
uint32_t vid_encode_cs(uint32_t adv, uint32_t fg, uint32_t sel, uint32_t card);
/* Checks every listed cell word of f against its annotation; a mismatch is reported as FIXTURE (not a renderer failure); 1 when all match. */
int vid_check_cells(const vf_frame *f);

/* The fgbg bit roles by bit (video_probe.c) and the single-bit sweep over a role table: the number of probes whose rendered block differs
 * from the block the roles predict (0 is a pass; quiet 1 suppresses the diagnostics, for the judge). */
void vpr_roles(const char *role[16]);
uint32_t vpr_sweep(const char *const role[16], int quiet);
/* The Color Stack single-bit sweep of one variant (cs-grom, cs-gram or cs-sq) of the literal: the number of failed probes (0 is a pass). With swap
 * nonzero the roles of bit 0 and bit 1 of that variant are exchanged in a copy of the literal first (the judge). */
uint32_t vpr_sweep_cs(const char *variant, int swap, int quiet);
/* 1 when every bit 15..0 of the variant has a role row, and the number of rows whose role is ign into *ign. */
int vpr_cs_roles_complete(const char *variant, uint32_t *ign);
/* The judge of the Color Stack sweeps: 1 pass (IVS_TEST_PASS) when each variant passes true and fails with two roles swapped. */
int vpr_cs_judge(void);

#endif
