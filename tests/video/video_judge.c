/* SPDX-License-Identifier: MIT */
/* Suite video, family judge (plan 06-10, VID-04, D-02, D-19): the comparison functions of the frame and probe tests must be able to fail.
 * A corrupted copy of one expected row makes the plane comparison of a correct render fail (and the uncorrupted copy passes); a literal
 * whose roles of two bits were swapped makes the bit-role sweep fail (and the true roles pass). */
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

#include "common/ivs_sha256.h"
#include "video_cases.h"

static uint8_t vj_got[VF_PLANE_BYTES];
static uint8_t vj_exp[VF_PLANE_BYTES];
static uint8_t vj_sampled_plane[VF_PLANE_BYTES];

/* ---- plan 90-05 (ORC-01, ORC-02): the retired 96-row sampling judge, kept as a must-fail control ----
 * The judge of plan 06-10 and every later reader sampled the first 96 rows of a frame literal. The literals are now 192 TV lines
 * (display row d owns lines 2d and 2d+1), so the old judge must refuse the new plane by name; the true 96-row even-line sample
 * still passes, and a corrupted 96-row copy still fails. The key is an explicit parameter: a judge that recomputes its own
 * expectation from the same rows cannot detect a corrupted valid-symbol row. */
static int vj_symbol_ok(char ch)
{
  return (ch >= '0' && ch <= '9') || (ch >= 'A' && ch <= 'F') || ch == '-';
}

/* The first position (row x 160 + column) at which two literal planes differ over nrows rows, or -1. */
static long vj_literal_first_diff(const char *const *a, const char *const *b, uint32_t nrows)
{
  uint32_t y;
  uint32_t x;
  for (y = 0u; y < nrows; y++) {
    for (x = 0u; x < VF_PLANE_W; x++) {
      if (a[y][x] != b[y][x]) {
        return (long)(y * VF_PLANE_W + x);
      }
    }
  }
  return -1;
}

/* The canonical hash of exactly `rows` plane rows of a byte plane: 159 uppercase symbols per row, each terminated by LF, built through the
 * same text form the fixture check uses (0xFF is the `-` wildcard). The whole-literal caller passes stride VF_PLANE_W and 192 rows; the
 * retired judge passes 96 rows at the plane stride. */
static void vj_sha_rows(const uint8_t *plane, uint32_t stride, uint32_t rows, uint32_t w, char *hex)
{
  static uint8_t text[VF_PLANE_H * (VF_PLANE_W + 1u)];
  uint8_t d[32];
  uint32_t y;
  uint32_t x;
  size_t n = 0u;
  for (y = 0u; y < rows; y++) {
    for (x = 0u; x < w; x++) {
      uint8_t v = plane[y * stride + x];
      text[n++] = (uint8_t)(v < 16u ? "0123456789ABCDEF"[v] : '-');
    }
    text[n++] = (uint8_t)'\n';
  }
  ivs_sha256_digest(text, n, d);
  for (x = 0u; x < 32u; x++) {
    hex[2u * x] = "0123456789abcdef"[d[x] >> 4];
    hex[2u * x + 1u] = "0123456789abcdef"[d[x] & 15u];
  }
  hex[64] = '\0';
}

/* The canonical hash of `nrows` rows taken at `step` lines from a literal (step 1 for a 96-row sample, step 1 with nrows 192 for the whole
 * literal): converts the grammar symbols to bytes, then hashes exactly nrows rows of 159 published columns. */
static void vj_rows_sha(const char *const *rows, uint32_t step, uint32_t nrows, char *hex)
{
  uint32_t y;
  uint32_t x;
  for (y = 0u; y < nrows; y++) {
    for (x = 0u; x < VF_PLANE_W; x++) {
      char ch = rows[step * y][x];
      if (ch == '-') {
        vj_sampled_plane[y * VF_PLANE_W + x] = 0xFFu;
      } else if (ch >= '0' && ch <= '9') {
        vj_sampled_plane[y * VF_PLANE_W + x] = (uint8_t)(ch - '0');
      } else {
        vj_sampled_plane[y * VF_PLANE_W + x] = (uint8_t)(10 + (ch - 'A'));
      }
    }
  }
  vj_sha_rows(vj_sampled_plane, VF_PLANE_W, nrows, VF_PLANE_W - 1u, hex);
}

/* The count of `-` in the 159 published columns of every row of a 192-row literal (the whole wildcard count; the even-line count was half). */
static uint32_t vj_sampled_wildcards(const char *const *rows)
{
  uint32_t y;
  uint32_t x;
  uint32_t n = 0u;
  for (y = 0u; y < VF_PLANE_H; y++) {
    for (x = 0u; x < VF_PLANE_W - 1u; x++) {
      n += rows[VF_LITERAL_STRIDE * y][x] == '-' ? 1u : 0u;
    }
  }
  return n;
}

/* The retired 96-row sampling judge: NULL only when nrows is exactly 96, every row is 160 grammar symbols, and the sampled canonical hash of
 * the rows equals key; otherwise a static named diagnostic. A 192-row plane is refused by its exact name. The row counts are hard-coded (the
 * judge must stay the pre-publication control and never follow the VF_* macros): 192 is refused, 96 is the sampled height. */
static const char *vj_old_sampling_judge(const char *const *rows, uint32_t nrows, const char *key)
{
  static const char diag_192[] = "frame-plane: 192 rows, not 96";
  static const char diag_rows[] = "frame-plane: the row count is not 96";
  static const char diag_symbols[] = "frame-plane: a row is not 160 symbols";
  static const char diag_hash[] = "frame-plane: the sampled hash is not the key";
  char hex[65];
  uint32_t y;
  uint32_t x;
  if (nrows == 192u) {
    return diag_192;
  }
  if (nrows != 96u) {
    return diag_rows;
  }
  for (y = 0u; y < 96u; y++) {
    if (strlen(rows[y]) != 160u) {
      return diag_symbols;
    }
    for (x = 0u; x < 160u; x++) {
      if (!vj_symbol_ok(rows[y][x])) {
        return diag_symbols;
      }
    }
  }
  vj_rows_sha(rows, 1u, 96u, hex);
  if (strcmp(hex, key) != 0) {
    return diag_hash;
  }
  return NULL;
}

static const vf_frame *vj_vf_by_name(const char *name)
{
  uint32_t i;
  for (i = 0u; i < vf_frame_count(); i++) {
    const vf_frame *f = vf_frame_get(i);
    if (f != NULL && strcmp(f->name, name) == 0) {
      return f;
    }
  }
  return NULL;
}

static const vm_frame *vj_vm_by_name(const char *name)
{
  uint32_t i;
  for (i = 0u; i < VM_FRAMES; i++) {
    const vm_frame *f = vm_frame_get(i);
    if (f != NULL && strcmp(f->name, name) == 0) {
      return f;
    }
  }
  return NULL;
}

static uint32_t vj_row_count(const char *row, char sym)
{
  uint32_t x;
  uint32_t n = 0u;
  for (x = 0u; x < VF_PLANE_W; x++) {
    n += row[x] == sym ? 1u : 0u;
  }
  return n;
}

/* F-A1's retired sampled digest: the sha256-text of the 96 even-line sample (rows 2y), computed before the literals became 192 rows. */
#define VJ_RETIRED_KEY "0952ce5934ef81f26a1ba26c1cd9888f616c00b840527a55878d868492c4d6cf"

static int vj_frame_plane_192(void)
{
  const vf_frame *f = vj_vf_by_name("F-A1");
  const char *even[96];
  char corrupt[VF_PLANE_W + 1u];
  uint32_t y;
  VC_CHECK(f != NULL);
  for (y = 0u; y < 96u; y++) {
    even[y] = f->plane[2u * y]; /* hard-coded 2: the 96 display rows of the 192-row literal */
  }
  VC_CHECK(vj_old_sampling_judge(even, 96u, VJ_RETIRED_KEY) == NULL); /* the true 96-row sample passes the retired key */
  VC_CHECK(strcmp(vj_old_sampling_judge(f->plane, 192u, VJ_RETIRED_KEY), "frame-plane: 192 rows, not 96") == 0);
  memcpy(corrupt, even[0], VF_PLANE_W);
  corrupt[VF_PLANE_W] = '\0';
  corrupt[0] = corrupt[0] == '0' ? '1' : '0'; /* one valid-symbol pixel: the key is now stale */
  even[0] = corrupt;
  VC_CHECK(vj_old_sampling_judge(even, 96u, VJ_RETIRED_KEY) != NULL); /* a corrupt valid-symbol row is detectable only because the key is compared */
  return IVS_TEST_PASS;
}


static int vj_frame_row_changed(void)
{
  const vf_frame *f = vf_frame_get(2u); /* F-A3 */
  uint32_t d;
  VC_CHECK(f != NULL);
  vf_render_frame(f, vj_got); /* 96 display rows */
  vf_expected(f, vj_exp);     /* 192 television lines */
  VC_CHECK(vf_first_diff_dup(vj_got, VF_PLANE_W, vj_exp, VF_PLANE_W, VF_PLANE_W, VF_PLANE_H / 2u) == -1); /* the control passes */
  for (d = 0u; d < VF_PLANE_H / 2u; d += 37u) { /* display rows 0, 37 and 74: a changed pixel in the first, a middle and a late row */
    uint8_t saved = vj_exp[2u * d * VF_PLANE_W + 5u];
    vj_exp[2u * d * VF_PLANE_W + 5u] = (uint8_t)(saved ^ 1u);
    VC_CHECK(vf_first_diff_dup(vj_got, VF_PLANE_W, vj_exp, VF_PLANE_W, VF_PLANE_W, VF_PLANE_H / 2u) == (long)(d * VF_PLANE_W + 5u));
    vj_exp[2u * d * VF_PLANE_W + 5u] = saved;
  }
  return IVS_TEST_PASS;
}

static int vj_card_bit_flipped(void)
{
  const char *role[16];
  const char *swapped[16];
  const char *tmp;
  uint32_t i;
  vpr_roles(role);
  VC_CHECK(vpr_sweep(role, 1) == 0u); /* the control passes */
  for (i = 0u; i < 16u; i++) {
    swapped[i] = role[i];
  }
  tmp = swapped[0];
  swapped[0] = swapped[1]; /* the roles of bit 0 and bit 1 (foreground 0 and 1) exchanged in a copy of the literal */
  swapped[1] = tmp;
  VC_CHECK(vpr_sweep(swapped, 1) != 0u);
  return IVS_TEST_PASS;
}

static int vj_cs_roles_swapped(void)
{
  return vpr_cs_judge();
}

/* ---- plan 90-05 (ORC-02): even/odd liveness ----
 * F-M8 and F-M9 are the two literals whose odd TV lines carry a different pattern row from the even line of the same display row.
 * Copying the even lines over the odd lines (the duplicated-row stub a lazy re-issue would produce) must fail at a named position. */
static int vj_frame_plane_even_odd(void)
{
  const vm_frame *m8 = vj_vm_by_name("F-M8");
  const vm_frame *m9 = vj_vm_by_name("F-M9");
  const char *stub[VF_LITERAL_H];
  uint32_t d;
  long diff;
  VC_CHECK(m8 != NULL && m9 != NULL);
  /* F-M8: lines 48 and 49 carry 2 and 4 color-4 pixels from x 24. */
  VC_CHECK(vj_row_count(m8->plane[48], '4') == 2u);
  VC_CHECK(m8->plane[48][24] == '4' && m8->plane[48][25] == '4' && m8->plane[48][26] != '4');
  VC_CHECK(vj_row_count(m8->plane[49], '4') == 4u);
  /* F-M9: lines 48 and 49 carry 1 and 2 color-4 pixels from x 40. */
  VC_CHECK(vj_row_count(m9->plane[48], '4') == 1u);
  VC_CHECK(m9->plane[48][40] == '4' && m9->plane[48][41] != '4');
  VC_CHECK(vj_row_count(m9->plane[49], '4') == 2u);
  VC_CHECK(m9->plane[49][40] == '4' && m9->plane[49][41] == '4');
  for (d = 0u; d < VF_PLANE_H / 2u; d++) {
    stub[2u * d] = m8->plane[2u * d];
    stub[2u * d + 1u] = m8->plane[2u * d];
  }
  diff = vj_literal_first_diff(m8->plane, stub, VF_LITERAL_H);
  VC_CHECK(diff == (long)(49u * VF_PLANE_W + 26u)); /* the stub differs where the staircase widens on line 49 */
  for (d = 0u; d < VF_PLANE_H / 2u; d++) {
    stub[2u * d] = m9->plane[2u * d];
    stub[2u * d + 1u] = m9->plane[2u * d];
  }
  diff = vj_literal_first_diff(m9->plane, stub, VF_LITERAL_H);
  VC_CHECK(diff == (long)(49u * VF_PLANE_W + 41u)); /* the tall MOB's line 49 has two pixels at x 40, 41 */
  return IVS_TEST_PASS;
}

/* ---- plan 90-05 (ORC-01): the 16 duplication frames reachable in this executable ----
 * F-A1..A5 and F-B1..B3 (vf_frames[]) and F-M0..F-M7 (vm_frames[]) are the mechanical duplication cases: line 2d equals line
 * 2d+1 for every d and the whole-192 sha256-text is the literal's key. F-D1/F-D2 live only in the run suite's
 * ds_frames[] and the six F-S scenario frames are parsed only by the host, so this case must not name them; the plan 90-04 gate
 * checker reads all 26 committed literals. F-M7 has no hash; its whole-literal wildcard coverage is pinned at 1326 (the 192-row
 * literal's whole count; the retired even-line count was 663). */
static int vj_oracle_duplication(void)
{
  char hex[65];
  uint32_t i;
  uint32_t d;
  uint32_t frames = 0u;
  for (i = 0u; i < vf_frame_count(); i++) {
    const vf_frame *f = vf_frame_get(i);
    VC_CHECK(f != NULL);
    for (d = 0u; d < VF_PLANE_H / 2u; d++) {
      VC_CHECK(strcmp(f->plane[2u * d], f->plane[2u * d + 1u]) == 0);
    }
    if (f->sha_text[0] != '\0') {
      vj_rows_sha(f->plane, 1u, VF_LITERAL_H, hex);
      VC_CHECK(strcmp(hex, f->sha_text) == 0);
    }
    frames++;
  }
  for (i = 0u; i < 8u; i++) {
    const vm_frame *f = vm_frame_get(i);
    VC_CHECK(f != NULL);
    for (d = 0u; d < VF_PLANE_H / 2u; d++) {
      VC_CHECK(strcmp(f->plane[2u * d], f->plane[2u * d + 1u]) == 0);
    }
    if (strcmp(f->name, "F-M7") == 0) {
      VC_CHECK(f->sha_text[0] == '\0'); /* unknown rectangles: no hash */
      VC_CHECK(vj_sampled_wildcards(f->plane) == 1326u);
    } else if (f->sha_text[0] != '\0') {
      vj_rows_sha(f->plane, 1u, VF_LITERAL_H, hex);
      VC_CHECK(strcmp(hex, f->sha_text) == 0);
    }
    frames++;
  }
  VC_CHECK(frames == 16u);
  return IVS_TEST_PASS;
}

/* ---- plan 90-05 (ORC-01): the hand-derived odd lines of F-M8 and F-M9 ----
 * F-M8 lines 48..55 carry 2,4,...,16 color-4 pixels at x 24 (total 72); F-M9 lines 48..63 carry 1..8 twice (total 72). */
static int vj_oracle_mob_odd_lines(void)
{
  static const uint32_t m8_count[8] = {2u, 4u, 6u, 8u, 10u, 12u, 14u, 16u};
  const vm_frame *m8 = vj_vm_by_name("F-M8");
  const vm_frame *m9 = vj_vm_by_name("F-M9");
  uint32_t k;
  uint32_t total;
  VC_CHECK(m8 != NULL && m9 != NULL);
  total = 0u;
  for (k = 0u; k < 8u; k++) {
    uint32_t n = vj_row_count(m8->plane[48u + k], '4');
    VC_CHECK(n == m8_count[k]);
    total += n;
  }
  VC_CHECK(total == 72u);
  total = 0u;
  for (k = 0u; k < 16u; k++) {
    uint32_t n = vj_row_count(m9->plane[48u + k], '4');
    VC_CHECK(n == (k % 8u) + 1u);
    total += n;
  }
  VC_CHECK(total == 72u);
  return IVS_TEST_PASS;
}

/* ---- plan 91-06 (LINE-01, LINE-05): the published geometry and the old caller buffer, refused by name ---- */

/* NULL when ivs_info and the derived parameters agree on the published 159x192 plane (one row per television line, slot 30,560, row-lines
 * 1), else a static named diagnostic. A one-field mutation of either input is refused. */
static const char *vj_published_geometry(const ivs_info *a, const ivs_stic_params *p)
{
  static const char d_width[] = "geometry: the published width is not 159";
  static const char d_height[] = "geometry: the published height is not 192";
  static const char d_stride[] = "geometry: the stride is not the published width";
  static const char d_slot[] = "geometry: the slot is not 30,560 bytes";
  static const char d_rows[] = "geometry: video_row_lines is not 1";
  static const char d_params[] = "geometry: the derived parameters are not 159x192 with a 30,560 slot";
  ivs_stic_geom g;
  if (a->video_width != 159u) {
    return d_width;
  }
  if (a->video_height != 192u) {
    return d_height;
  }
  if (a->video_slot_bytes != 30560u) {
    return d_slot;
  }
  if (a->video_row_lines != 1u) {
    return d_rows;
  }
  if (p == NULL) {
    return d_params;
  }
  g = ivs_stic_geom_derive(p);
  if (g.width != a->video_width || g.height != a->video_height || g.stride != a->video_width || g.slot_bytes != a->video_slot_bytes) {
    return d_stride;
  }
  if (g.width != 159u || g.height != 192u || g.slot_bytes != 30560u) {
    return d_params;
  }
  return NULL;
}

static int vj_published_geometry_case(void)
{
  ivs_ms_inst x;
  uint16_t w[SC_PROG_MAX];
  size_t n = vp_prog_off(w);
  const ivs_stic_params *p = ivs_stic_params_get(SC_PROFILE);
  ivs_info a;
  ivs_info b;
  ivs_stic_params q;
  VC_CHECK(sc_guest(&x, w, n, 0u));
  memset(&a, 0, sizeof a);
  a.struct_size = (uint32_t)sizeof a;
  VC_CHECK(ivs_machine_info(x.m, &a) == IVS_OK);
  VC_CHECK(vj_published_geometry(&a, p) == NULL); /* the control passes */
  b = a;
  b.video_height = 191u;
  VC_CHECK(vj_published_geometry(&b, p) != NULL); /* one field of the info changed */
  b = a;
  b.video_row_lines = 2u;
  VC_CHECK(vj_published_geometry(&b, p) != NULL);
  q = *p;
  q.video_height = 191u;
  VC_CHECK(vj_published_geometry(&a, &q) != NULL); /* one field of the params changed */
  ivs_ms_free(&x);
  return IVS_TEST_PASS;
}

/* A caller sized from the old 15,296-byte slot is refused by name before any write, and a caller sized from ivs_info adapts. */
static int vj_old_buffer_name(void)
{
  ivs_ms_inst x;
  uint16_t w[SC_PROG_MAX];
  size_t n = vp_prog_off(w);
  ivs_info a;
  ivs_run_request q;
  ivs_run_report r;
  uint8_t *buf;
  uint8_t snap[IVS_MACHINE_BYTES];
  uint32_t i;
  VC_CHECK(sc_guest(&x, w, n, 0u));
  memset(&a, 0, sizeof a);
  a.struct_size = (uint32_t)sizeof a;
  VC_CHECK(ivs_machine_info(x.m, &a) == IVS_OK && a.video_slot_bytes == 30560u);
  buf = (uint8_t *)malloc((size_t)a.video_slot_bytes * 3u);
  VC_CHECK(buf != NULL);
  memset(buf, (int)VP_POISON, (size_t)a.video_slot_bytes * 3u);
  memcpy(snap, x.storage, IVS_MACHINE_BYTES);
  memset(&q, 0, sizeof q);
  q.struct_size = (uint32_t)sizeof q;
  q.target_ticks = 70000u; /* one frame ends inside */
  q.video = buf;
  q.video_capacity = 15296u; /* the retired slot: below the required 30,560-byte slot */
  memset(&r, 0, sizeof r);
  r.struct_size = (uint32_t)sizeof r;
  VC_CHECK(ivs_machine_run(x.m, &q, &r) == IVS_E_BUFFER_TOO_SMALL && r.refusal_reason == IVS_REASON_RUN_BUFFER_SMALL);
  for (i = 0u; i < (uint32_t)a.video_slot_bytes * 3u; i++) {
    VC_CHECK(buf[i] == VP_POISON); /* nothing was written */
  }
  VC_CHECK(memcmp(snap, x.storage, IVS_MACHINE_BYTES) == 0); /* the instance is untouched */
  q.video_capacity = (uint64_t)a.video_slot_bytes * 3u; /* the caller adapts to ivs_info */
  VC_CHECK(ivs_machine_run(x.m, &q, &r) == IVS_OK && r.video_frames_completed == 1u && r.video_bytes_written == a.video_slot_bytes);
  free(buf);
  ivs_ms_free(&x);
  return IVS_TEST_PASS;
}

const ivs_test_case ivs_video_judge_cases[] = {
    {"video.judge.frame-row-changed", vj_frame_row_changed, NULL},
    {"video.judge.card-bit-flipped", vj_card_bit_flipped, NULL},
    {"video.judge.cs-roles-swapped", vj_cs_roles_swapped, NULL},
    {"video.judge.frame-plane-192", vj_frame_plane_192, NULL},
    {"video.judge.frame-plane-even-odd", vj_frame_plane_even_odd, NULL},
    {"video.judge.oracle-duplication", vj_oracle_duplication, NULL},
    {"video.judge.oracle-mob-odd-lines", vj_oracle_mob_odd_lines, NULL},
    {"video.judge.published-geometry", vj_published_geometry_case, NULL},
    {"video.judge.old-buffer-name", vj_old_buffer_name, NULL},
};
const size_t ivs_video_judge_count = sizeof ivs_video_judge_cases / sizeof ivs_video_judge_cases[0];
