/* SPDX-License-Identifier: MIT */
/* Suite video, family flicker (plan 63-04, FLK-04, D-103, D-111): a pure classifier over a bounded per-frame `displayed`
 * vector (0 blank, 1 content, 2 missing) and, in authored mode, the hand-derived expected vector. It reports counts, runs,
 * transitions, the first/last blank, the terminal-blank predicate, a compact per-frame B/C/M pattern, a match verdict and the
 * named flags of the decision rule; it performs no file I/O and allocates nothing. The named controls are extra-blank,
 * dropped-frame and stalled-transition (added by plan 63-04 task 2). */
#include <stdint.h>
#include <string.h>

#include "video_cases.h"

#define VFR_MAX 64u

/* The observed vector values: 0 blank, 1 content, 2 missing. One frame per entry of a bounded array; the count is at most
 * VFR_MAX, so no loop ever reads past the declared entries (T-63-10). */
typedef struct vfr_vector {
  uint32_t n;
  uint8_t observed[VFR_MAX];
  uint8_t expected[VFR_MAX];
  uint8_t has_expected;
} vfr_vector;

#define VFR_BLANK 0u
#define VFR_CONTENT 1u
#define VFR_MISSING 2u

/* The named flags of the per-index decision rule (one bit each; 0 is none). */
#define VFR_FLAG_DROPPED_FRAME 0x01u
#define VFR_FLAG_STALLED_TRANSITION 0x02u
#define VFR_FLAG_EXTRA_BLANK 0x04u
#define VFR_FLAG_UNEXPECTED_CONTENT 0x08u

typedef struct vfr_verdict {
  uint32_t frames;
  uint32_t blank;
  uint32_t content;
  uint32_t missing;
  uint32_t blank_runs;
  uint32_t content_runs;
  uint32_t transitions;
  int32_t first_blank;  /* the index of the first blank frame, -1 when none */
  int32_t last_blank;   /* the index of the last blank frame, -1 when none */
  uint32_t terminal_blank;
  char pattern[VFR_MAX + 1u];
  uint32_t match;
  uint32_t flags;
} vfr_verdict;

/* Classifies v into out. Returns 1 on success or 0 when the count exceeds VFR_MAX (rejected before any array read). The
 * decision rule is applied per index in the fixed order: missing expected content -> dropped-frame; blank expected content
 * with no later expected content -> stalled-transition; blank expected content with later expected content -> extra-blank;
 * content expected blank -> unexpected-content; otherwise none. */
static int vfr_classify(const vfr_vector *v, vfr_verdict *out)
{
  uint32_t i;
  uint32_t prev = 0u;
  int prev_valid = 0;
  if (v->n > VFR_MAX) {
    return 0;
  }
  out->frames = v->n;
  out->blank = 0u;
  out->content = 0u;
  out->missing = 0u;
  out->blank_runs = 0u;
  out->content_runs = 0u;
  out->transitions = 0u;
  out->first_blank = -1;
  out->last_blank = -1;
  out->terminal_blank = 0u;
  out->match = 0u;
  out->flags = 0u;

  for (i = 0u; i < v->n; i++) {
    uint32_t o = v->observed[i];
    out->pattern[i] = (o == VFR_BLANK) ? 'B' : (o == VFR_CONTENT) ? 'C' : 'M';
    if (o == VFR_BLANK) {
      out->blank++;
      if (out->first_blank < 0) {
        out->first_blank = (int32_t)i;
      }
      out->last_blank = (int32_t)i;
    } else if (o == VFR_CONTENT) {
      out->content++;
    } else {
      out->missing++;
    }
    if (prev_valid && o != prev) {
      out->transitions++;
    }
    if (o == VFR_BLANK && (!prev_valid || prev != VFR_BLANK)) {
      out->blank_runs++;
    }
    if (o == VFR_CONTENT && (!prev_valid || prev != VFR_CONTENT)) {
      out->content_runs++;
    }
    prev = o;
    prev_valid = 1;
  }
  out->pattern[v->n] = '\0';
  if (v->n > 0u) {
    out->terminal_blank = (v->observed[v->n - 1u] == VFR_BLANK) ? 1u : 0u;
  }

  if (v->has_expected) {
    uint32_t agree = 1u;
    for (i = 0u; i < v->n; i++) {
      uint32_t o = v->observed[i];
      uint32_t e = v->expected[i];
      if (o != e) {
        agree = 0u;
      }
      if (e == VFR_CONTENT && o == VFR_MISSING) {
        out->flags |= VFR_FLAG_DROPPED_FRAME;
      } else if (e == VFR_CONTENT && o == VFR_BLANK) {
        uint32_t later = 0u;
        uint32_t j;
        for (j = i + 1u; j < v->n; j++) {
          if (v->expected[j] == VFR_CONTENT) {
            later = 1u;
            break;
          }
        }
        out->flags |= later ? VFR_FLAG_EXTRA_BLANK : VFR_FLAG_STALLED_TRANSITION;
      } else if (e == VFR_BLANK && o == VFR_CONTENT) {
        out->flags |= VFR_FLAG_UNEXPECTED_CONTENT;
      }
    }
    out->match = agree ? 1u : 0u;
  }
  return 1;
}

/* The positive: the steady vector blank,content,content,content in both observed and expected is classified as frames 4, blank 1,
 * content 3, transitions 1, terminal-blank 0, pattern BCCC, match 1 and flags none. A count above the bound is rejected. */
static int vfr_steady(void)
{
  vfr_vector v;
  vfr_verdict r;
  uint32_t i;
  memset(&v, 0, sizeof v);
  v.n = 4u;
  v.has_expected = 1u;
  for (i = 0u; i < 4u; i++) {
    v.observed[i] = (uint8_t)((i == 0u) ? VFR_BLANK : VFR_CONTENT);
    v.expected[i] = (uint8_t)((i == 0u) ? VFR_BLANK : VFR_CONTENT);
  }
  VC_CHECK(vfr_classify(&v, &r) == 1);
  VC_CHECK(r.frames == 4u);
  VC_CHECK(r.blank == 1u);
  VC_CHECK(r.content == 3u);
  VC_CHECK(r.missing == 0u);
  VC_CHECK(r.blank_runs == 1u);
  VC_CHECK(r.content_runs == 1u);
  VC_CHECK(r.transitions == 1u);
  VC_CHECK(r.first_blank == 0);
  VC_CHECK(r.last_blank == 0);
  VC_CHECK(r.terminal_blank == 0u);
  VC_CHECK(strcmp(r.pattern, "BCCC") == 0);
  VC_CHECK(r.match == 1u);
  VC_CHECK(r.flags == 0u);
  v.n = VFR_MAX + 1u; /* the bound is a refusal, not an over-read */
  VC_CHECK(vfr_classify(&v, &r) == 0);
  return IVS_TEST_PASS;
}

/* The uncorrupted control the judges run first: the steady vector blank,content,content,content must report flags none, so a
 * judge is known to compare against a classifier that passes before its corruption is judged (T-63-11). */
static int vfr_control_steady(void)
{
  static const uint8_t o[4] = {VFR_BLANK, VFR_CONTENT, VFR_CONTENT, VFR_CONTENT};
  static const uint8_t e[4] = {VFR_BLANK, VFR_CONTENT, VFR_CONTENT, VFR_CONTENT};
  vfr_vector v;
  vfr_verdict r;
  uint32_t i;
  memset(&v, 0, sizeof v);
  v.n = 4u;
  v.has_expected = 1u;
  for (i = 0u; i < 4u; i++) {
    v.observed[i] = o[i];
    v.expected[i] = e[i];
  }
  VC_CHECK(vfr_classify(&v, &r) == 1);
  VC_CHECK(r.flags == 0u);
  return IVS_TEST_PASS;
}

/* Classifies a corrupted observed vector against its expected vector and requires exactly the named flag. A corrupted vector
 * that reports nothing is judge-vacuous; one that reports a different flag is judge-wrong-reason with the flags seen. */
static int vfr_expect_flag(const uint8_t *obs, const uint8_t *exp, uint32_t n, uint32_t want)
{
  vfr_vector v;
  vfr_verdict r;
  uint32_t i;
  memset(&v, 0, sizeof v);
  v.n = n;
  v.has_expected = 1u;
  for (i = 0u; i < n; i++) {
    v.observed[i] = obs[i];
    v.expected[i] = exp[i];
  }
  if (vfr_classify(&v, &r) != 1) {
    ivs_test_diag("judge-wrong-reason: classify rejected n %u", (unsigned)n);
    return IVS_TEST_FAIL;
  }
  if (r.flags == 0u) {
    ivs_test_diag("judge-vacuous: the corrupted vector reported no flag (pattern %s)", r.pattern);
    return IVS_TEST_FAIL;
  }
  if (r.flags != want) {
    ivs_test_diag("judge-wrong-reason: flags 0x%02X (pattern %s)", (unsigned)r.flags, r.pattern);
    return IVS_TEST_FAIL;
  }
  return IVS_TEST_PASS;
}

/* extra-blank: an observed blank where content was expected and content comes later. */
static int vfr_judge_extra_blank(void)
{
  static const uint8_t e[3] = {VFR_CONTENT, VFR_CONTENT, VFR_CONTENT};
  static const uint8_t o[3] = {VFR_CONTENT, VFR_BLANK, VFR_CONTENT};
  VC_CHECK(vfr_control_steady() == IVS_TEST_PASS);
  return vfr_expect_flag(o, e, 3u, VFR_FLAG_EXTRA_BLANK);
}

/* dropped-frame: an observed missing frame where content was expected. */
static int vfr_judge_dropped_frame(void)
{
  static const uint8_t e[3] = {VFR_CONTENT, VFR_CONTENT, VFR_CONTENT};
  static const uint8_t o[3] = {VFR_CONTENT, VFR_MISSING, VFR_CONTENT};
  VC_CHECK(vfr_control_steady() == IVS_TEST_PASS);
  return vfr_expect_flag(o, e, 3u, VFR_FLAG_DROPPED_FRAME);
}

/* stalled-transition: an observed blank where content was expected and no content comes later. */
static int vfr_judge_stalled_transition(void)
{
  static const uint8_t e[3] = {VFR_CONTENT, VFR_CONTENT, VFR_BLANK};
  static const uint8_t o[3] = {VFR_CONTENT, VFR_BLANK, VFR_BLANK};
  VC_CHECK(vfr_control_steady() == IVS_TEST_PASS);
  return vfr_expect_flag(o, e, 3u, VFR_FLAG_STALLED_TRANSITION);
}

const ivs_test_case ivs_video_flicker_cases[] = {
    {"video.flicker.steady", vfr_steady, NULL},
    {"video.judge.flicker-extra-blank", vfr_judge_extra_blank, NULL},
    {"video.judge.flicker-dropped-frame", vfr_judge_dropped_frame, NULL},
    {"video.judge.flicker-stalled-transition", vfr_judge_stalled_transition, NULL},
};
const size_t ivs_video_flicker_count = sizeof ivs_video_flicker_cases / sizeof ivs_video_flicker_cases[0];
