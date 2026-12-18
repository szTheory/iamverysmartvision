/* SPDX-License-Identifier: MIT */
/* Suite video, family judge (plan 06-10, VID-04, D-02, D-19): the comparison functions of the frame and probe tests must be able to fail.
 * A corrupted copy of one expected row makes the plane comparison of a correct render fail (and the uncorrupted copy passes); a literal
 * whose roles of two bits were swapped makes the bit-role sweep fail (and the true roles pass). */
#include <stdint.h>
#include <string.h>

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
/* The canonical hash of 96 plane rows taken at `step` lines from a literal (step 1 for a 96-row sample, step 2 for the even lines
 * of a 192-row literal): 159 uppercase symbols per row, each terminated by LF, built through the same writer the fixture check
 * uses. The unchanged sha256-text rule of a 192-row literal is the step-2 form. */
static void vj_rows_sha(const char *const *rows, uint32_t step, char *hex)
{
  uint32_t y;
  uint32_t x;
  for (y = 0u; y < VF_PLANE_H; y++) {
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
  vf_text_sha(vj_sampled_plane, VF_PLANE_W, VF_PLANE_W - 1u, hex);
}

/* The count of `-` in the 159 published columns of the even lines of a 192-row literal. */
/* The retired 96-row sampling judge: NULL only when nrows is exactly 96, every row is 160 grammar symbols, and the sampled
 * canonical hash of the rows equals key; otherwise a static named diagnostic. A 192-row plane is refused by its exact name. */
static const char *vj_old_sampling_judge(const char *const *rows, uint32_t nrows, const char *key)
{
  static const char diag_192[] = "frame-plane: 192 rows, not 96";
  static const char diag_rows[] = "frame-plane: the row count is not 96";
  static const char diag_symbols[] = "frame-plane: a row is not 160 symbols";
  static const char diag_hash[] = "frame-plane: the sampled hash is not the key";
  char hex[65];
  uint32_t y;
  uint32_t x;
  if (nrows == VF_LITERAL_H) {
    return diag_192;
  }
  if (nrows != VF_PLANE_H) {
    return diag_rows;
  }
  for (y = 0u; y < VF_PLANE_H; y++) {
    if (strlen(rows[y]) != VF_PLANE_W) {
      return diag_symbols;
    }
    for (x = 0u; x < VF_PLANE_W; x++) {
      if (!vj_symbol_ok(rows[y][x])) {
        return diag_symbols;
      }
    }
  }
  vj_rows_sha(rows, 1u, hex);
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

static int vj_frame_plane_192(void)
{
  const vf_frame *f = vj_vf_by_name("F-A1");
  const char *even[VF_PLANE_H];
  char corrupt[VF_PLANE_W + 1u];
  uint32_t y;
  VC_CHECK(f != NULL);
  for (y = 0u; y < VF_PLANE_H; y++) {
    even[y] = f->plane[2u * y];
  }
  VC_CHECK(vj_old_sampling_judge(even, VF_PLANE_H, f->sha_text) == NULL); /* the true 96-row sample passes */
  VC_CHECK(vj_old_sampling_judge(f->plane, VF_LITERAL_H, f->sha_text) != NULL);
  VC_CHECK(strcmp(vj_old_sampling_judge(f->plane, VF_LITERAL_H, f->sha_text), "frame-plane: 192 rows, not 96") == 0);
  memcpy(corrupt, even[0], VF_PLANE_W);
  corrupt[VF_PLANE_W] = '\0';
  corrupt[0] = corrupt[0] == '0' ? '1' : '0'; /* one valid-symbol pixel: the key is now stale */
  even[0] = corrupt;
  VC_CHECK(vj_old_sampling_judge(even, VF_PLANE_H, f->sha_text) != NULL); /* a corrupt valid-symbol row is detectable only because the key is compared */
  return IVS_TEST_PASS;
}


static int vj_frame_row_changed(void)
{
  const vf_frame *f = vf_frame_get(2u); /* F-A3 */
  uint32_t y;
  VC_CHECK(f != NULL);
  vf_render_frame(f, vj_got);
  vf_expected(f, vj_exp);
  VC_CHECK(vf_first_diff(vj_got, VF_PLANE_W, vj_exp, VF_PLANE_W, VF_PLANE_W, VF_PLANE_H) == -1); /* the control passes */
  for (y = 0u; y < VF_PLANE_H; y += 37u) { /* rows 0, 37 and 74: a changed pixel in the first, a middle and a late row */
    uint8_t saved = vj_exp[y * VF_PLANE_W + 5u];
    vj_exp[y * VF_PLANE_W + 5u] = (uint8_t)(saved ^ 1u);
    VC_CHECK(vf_first_diff(vj_got, VF_PLANE_W, vj_exp, VF_PLANE_W, VF_PLANE_W, VF_PLANE_H) == (long)(y * VF_PLANE_W + 5u));
    vj_exp[y * VF_PLANE_W + 5u] = saved;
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

const ivs_test_case ivs_video_judge_cases[] = {
    {"video.judge.frame-row-changed", vj_frame_row_changed, NULL},
    {"video.judge.card-bit-flipped", vj_card_bit_flipped, NULL},
    {"video.judge.cs-roles-swapped", vj_cs_roles_swapped, NULL},
    {"video.judge.frame-plane-192", vj_frame_plane_192, NULL},
};
const size_t ivs_video_judge_count = sizeof ivs_video_judge_cases / sizeof ivs_video_judge_cases[0];
