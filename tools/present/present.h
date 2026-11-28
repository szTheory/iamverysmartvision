/* SPDX-License-Identifier: MIT */
/* ivs-present's cross-translation-unit seam (Phase 23, plan 23-02, TOOL-10, D23-01, D23-02). The frozen
 * oracle is docs/presenting.md: where this header's prose and that page disagree, the page wins.
 *
 * This header is a RECORDED DEPARTURE from the tools/inspect precedent, which deliberately has none: that
 * tool pinned its command surface to two sources and refused a fourth file, so its cross-file prototypes
 * are declared at both ends instead. Plan 23-02's CONTEXT decides on four files for this limb, and a
 * four-file split whose only seam is an implicit one would be a prototype written twice; the header is
 * the decision, and this paragraph is where the decision is recorded rather than left to be noticed.
 *
 * The palette label travels with the picture and with this header, verbatim: the palette is the operator
 * preview palette, `not STIC colour data`. It is `docs/presentation.md` clause 2, cited by number rather
 * than restated so the frozen policy keeps one home. And the clause that governs every reading of either
 * output is `docs/presentation.md` clause 5: a picture or a sound a person judges is never evidence.
 *
 * It is NOT an installed header. There is no install rule in tools/present/CMakeLists.txt, so
 * `prefix-files=11` and the `pkg-header-diff` limb of the pkg-install step keep this file in the build
 * tree, where a build-only limb's seam belongs. */

#ifndef IVS_PRESENT_H
#define IVS_PRESENT_H

#include <stddef.h>
#include <stdint.h>

#include "ivs/ivs_machine.h"

/* The tool's own bounds (D23-08, D23-09). PR_BYTES_MAX and PR_FRAMES_MAX are the two numbers
 * docs/presenting.md freezes in its `## Liveness guards` section, and the surface id compares the page's
 * block with these two defines in both directions: a page number this header does not carry is a bound
 * the tool does not have, and a header value absent from the page is a bound the page does not freeze.
 *
 * Why 4 MiB and not 16 MiB, derived from the profile and never estimated. The registered profile's
 * nominal_frame_ticks is 4 x 57 x 262 = 59736, its crystal is 3579545/1 Hz, so a frame event is 59.92 per
 * second; audio_sample_ticks is 16, so the audio capacity rule's per-frame sample count is
 * ceil(59736/16) + the 31-sample slack = 3765, and ivs_refpcm_out_bound on that count is 1615.58 bytes
 * of PCM per frame. The whole 3600-frame run therefore projects to 5,816,132 bytes (5.55 MiB), so a 16
 * MiB cap could not be reached by ANY legal frame count and would be a claim rather than a check; a 1 MiB
 * cap would bind at 649 frames -- about eleven seconds -- and would make the frame cap unreachable for a
 * legal count. 4 MiB binds at 2596 frames (about 43 seconds), inside the frame cap's range, so both
 * constants are falsifiable by a committed case. */
#define PR_PATH_MAX 4096
#define PR_DETAIL_MAX 320u
#define PR_BYTES_MAX 4194304u
#define PR_FRAMES_MAX 3600u
/* One video slot's ceiling: the 32-byte header plus the largest plane the profile family publishes. */
#define PR_SLOT_MAX (IVS_FRAME_HEADER_BYTES + 65536u)

/* Exit statuses of the frozen page, and only three. */
#define PR_EXIT_OK 0
#define PR_EXIT_REFUSED 1
#define PR_EXIT_ERROR 2

/* Why a capture refused. PR_REASON_NONE is the only value a completed capture reports; the others exist
 * so a caller's detail can say which bound or which file class stopped it, and so the tool never reports
 * a bound failure as a refusal with a token (D23-09: a passing cap is a harness failure, never a
 * truncation). */
#define PR_REASON_NONE 0
#define PR_REASON_FILE 1    /* an image could not be read, or the instance could not be made */
#define PR_REASON_BOUND 2   /* a projected or measured output exceeds a cap of this header */
#define PR_REASON_HARNESS 3 /* the core refused a run, or delivered no frame */

/* One invocation's inputs: the three images and the frame count. There is no scenario argument and no
 * profile argument; the profile is a constant of the limb, because the frozen page says so. */
typedef struct pr_run_request {
  const char *exec_path;
  const char *grom_path;
  const char *cart_path; /* NULL when the invocation names no cartridge */
  uint32_t frames;
} pr_run_request;

/* One invocation's outputs. ppm and pcm are the tool's own allocations, handed to the caller to write and
 * free; detail carries the reason a failed capture gives. The counts are the real ones, so the caller's
 * post-capture cap check is measured and not projected. */
typedef struct pr_capture_result {
  uint8_t *ppm;
  size_t ppm_bytes;
  int16_t *pcm;
  size_t pcm_frames;
  uint64_t frames_delivered;
  int reason;
  char detail[PR_DETAIL_MAX];
} pr_capture_result;

/* The machine drive and the capture (present_run.c): loads the three images into one instance, advances
 * req->frames frame events, converts the last delivered slot with ivs_frameppm_convert and the whole
 * audio stream with ivs_refpcm_feed, and returns PR_EXIT_OK, or PR_EXIT_ERROR with res->reason and
 * res->detail filled. It links no runner code: runner/frame_export.c is compiled in as a source and
 * tools/pcm's ivs_refpcm is a static library, so neither the runner library nor its export callbacks are
 * reachable from here. Every capacity it allocates comes from ivs_info, never from a literal. */
int pr_capture(const pr_run_request *req, pr_capture_result *res);

#endif
