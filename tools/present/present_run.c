/* SPDX-License-Identifier: MIT */
/* ivs-present's machine drive and capture (Phase 23, plan 23-02, TOOL-10). The frozen oracle is
 * docs/presenting.md; where this file's prose and that page disagree, the page wins.
 *
 * Two things this file deliberately does NOT do, because both are what make the limb safe rather than
 * merely working:
 *
 *   - It does not link the runner. runner/frame_export.c is COMPILED IN as a source (the
 *     tests/CMakeLists.txt:744 ivs_host_harness precedent) and tools/pcm's ivs_refpcm is a static
 *     library, so the artifact holds no ivs_runner_* symbol at all and cannot reach the runner's own
 *     export callbacks -- which runner/ivs_runner.h documents as never for a scenario that names owner
 *     content. runner-process.present.link-closure reads the built artifact and requires exactly that.
 *   - It does not re-derive the frame geometry. Every capacity comes from ivs_info: video_width,
 *     video_height, video_slot_bytes, video_header_bytes, video_slack_frames, audio_bytes_per_frame,
 *     audio_sample_bytes, nominal_frame_ticks, the crystal and audio_sample_ticks. Not one frame width,
 *     frame height, slot size or block size is written as a literal here or in present.c, so a profile
 *     change moves the limb with it.
 *
 * The two capacity rules are the core's own, written out with their cite. ivs_run.h:177-201:
 *   required = bytes_per_frame * (floor(D / F) + 1)                     (audio, and the Phase 4 video rule)
 *   required = video_bytes_per_frame * (floor(D / F) + 1 + video_slack_frames)   (video, plan 06-03)
 * with D = max(target_ticks - now, 0) and F = nominal_frame_ticks. This limb's target is always
 * `now + nominal_frame_ticks`, so D = F and floor(D / F) = 1: the video channel needs
 * `2 + video_slack_frames` slots and the audio channel needs two blocks. The audio per-frame sample count
 * carries the core's own slack of ceil(U / P) + 1 samples, so the per-call block already covers the last
 * unit's overshoot.
 *
 * The palette is the operator preview palette, and its label is the literal string `not STIC colour
 * data` (present.h carries it too; docs/presentation.md clause 2 is its one home). A picture or a sound a
 * person judges is never evidence (clause 5): nothing here reads a pixel, a sample or a digest of either
 * output, and nothing it produces is a golden, a fixture or a claim artifact. */

#define _POSIX_C_SOURCE 200809L

#include <errno.h>
#include <fcntl.h>
#include <inttypes.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

#include "ivs/ivs.h"
#include "ivs_refpcm.h"
#include "frame_export.h"

#include "present.h"

/* The one registered profile, and a constant of the limb: the frozen page says there is no scenario
 * argument to carry a profile, so an operator does not choose one at the command line. The same literal
 * the host shim carries at host/ivs_retro_shim.c:24. */
static const char pr_profile[] = "intv-2609-ntsc-family-p1";

/* The three images' own bounds, from the core's typed-load contract (ivs_machine.h: "EXEC exactly 8192
 * bytes ... GROM exactly 2048 ... cartridge 131,256"). A file one byte longer is refused here rather
 * than truncated into something the loader would accept. */
#define PR_EXEC_MAX 8192u
#define PR_GROM_MAX 2048u
#define PR_CART_MAX 131256u

#define PR_READ_OK 0
#define PR_READ_ERROR 1

/* Reads at most cap + 1 bytes of a regular file, without blocking on a FIFO (the technique
 * tools/inspect/inspect.c, runner/hostio.c and tools/flatwrap use for the same reason: a refusal that
 * never returns is worse than a wrong token). The extra byte is what makes "larger than the bound" a
 * fact instead of an assumption, so a 8193-byte EXEC is refused rather than read as a valid 8192-byte
 * one. */
static int pr_read_regular(const char *path, size_t cap, uint8_t *buf, size_t *len, char *detail, size_t dcap)
{
  struct stat sb;
  size_t got = 0u;
  int fd;

  *len = 0u;
  fd = open(path, O_RDONLY | O_NOCTTY | O_NONBLOCK);
  if (fd < 0) {
    (void)snprintf(detail, dcap, "cannot open %s", path);
    return PR_READ_ERROR;
  }
  if (fstat(fd, &sb) != 0) {
    (void)close(fd);
    (void)snprintf(detail, dcap, "cannot stat %s", path);
    return PR_READ_ERROR;
  }
  if (!S_ISREG(sb.st_mode)) {
    (void)close(fd);
    (void)snprintf(detail, dcap, "%s is not a regular file", path);
    return PR_READ_ERROR;
  }
  while (got <= cap) {
    ssize_t n = read(fd, buf + got, cap + 1u - got);
    if (n < 0) {
      if (errno == EINTR) {
        continue;
      }
      (void)close(fd);
      (void)snprintf(detail, dcap, "cannot read %s", path);
      return PR_READ_ERROR;
    }
    if (n == 0) {
      break;
    }
    got += (size_t)n;
  }
  (void)close(fd);
  if (got > cap) {
    (void)snprintf(detail, dcap, "%s is larger than %zu bytes", path, cap);
    return PR_READ_ERROR;
  }
  *len = got;
  return PR_READ_OK;
}

/* The slot header's two integer shapes, read byte by byte and big-endian, exactly as
 * core/src/stic/stic_frame.c:ivs_frame_be writes them (core/include/ivs/ivs_machine.h:114-126): offset 0
 * be64 tick, 8 be64 index, 16 be32 width, 20 be32 height, 24 be32 flags, 28 be32 reserved. */
static uint64_t pr_be64(const uint8_t *p)
{
  uint64_t v = 0u;
  uint32_t k;
  for (k = 0u; k < 8u; k++) {
    v = (v << 8) | (uint64_t)p[k];
  }
  return v;
}

static uint32_t pr_be32(const uint8_t *p)
{
  uint32_t v = 0u;
  uint32_t k;
  for (k = 0u; k < 4u; k++) {
    v = (v << 8) | (uint32_t)p[k];
  }
  return v;
}

int pr_capture(const pr_run_request *req, pr_capture_result *res)
{
  ivs_storage_requirements sreq;
  ivs_create_options co;
  ivs_load_options lo;
  ivs_load_report lrep;
  ivs_info info;
  ivs_machine *m = NULL;
  ivs_refpcm_state rp;
  void *storage = NULL;
  void *aligned = NULL;
  uint8_t *img[3] = {NULL, NULL, NULL};
  size_t img_len[3] = {0u, 0u, 0u};
  const char *img_path[3];
  const size_t img_cap[3] = {PR_EXEC_MAX, PR_GROM_MAX, PR_CART_MAX};
  const uint32_t img_kind[3] = {IVS_KIND_EXEC, IVS_KIND_GROM, IVS_KIND_CARTRIDGE};
  const char *img_name[3] = {"exec", "grom", "cart"};
  uint8_t *vid_buf = NULL;
  uint8_t *aud_buf = NULL;
  uint8_t *last_slot = NULL;
  int16_t *pcm = NULL;
  uint8_t *ppm = NULL;
  uint64_t vid_cap;
  uint64_t aud_cap;
  uint64_t pcm_cap;
  uint64_t now = 0u;
  uint64_t total_in;
  size_t bound;
  size_t ppm_bound;
  size_t slot_bytes;
  size_t ppm_written = 0u;
  uint32_t i;
  int have_last_slot = 0;
  int rc = PR_EXIT_OK;

  memset(res, 0, sizeof *res);
  if (req->frames == 0u || req->frames > PR_FRAMES_MAX) {
    (void)snprintf(res->detail, sizeof res->detail, "the frame count is outside 1..%u", PR_FRAMES_MAX);
    return PR_EXIT_ERROR;
  }

  /* ---- the three images, read before the instance exists ---- */
  img_path[0] = req->exec_path;
  img_path[1] = req->grom_path;
  img_path[2] = req->cart_path;
  for (i = 0u; i < 3u; i++) {
    if (img_path[i] == NULL) {
      continue;
    }
    img[i] = malloc(img_cap[i] + 1u);
    if (img[i] == NULL) {
      (void)snprintf(res->detail, sizeof res->detail, "cannot allocate the %s image buffer", img_name[i]);
      rc = PR_EXIT_ERROR;
      goto done;
    }
    if (pr_read_regular(img_path[i], img_cap[i], img[i], &img_len[i], res->detail, sizeof res->detail) !=
        PR_READ_OK) {
      rc = PR_EXIT_ERROR;
      goto done;
    }
  }

  /* ---- the instance ---- */
  memset(&sreq, 0, sizeof sreq);
  sreq.struct_size = (uint32_t)sizeof sreq;
  {
    ivs_status st = ivs_machine_storage_requirements(pr_profile, &sreq);
    if (st != IVS_OK) {
      (void)snprintf(res->detail, sizeof res->detail, "the profile %s is not registered (status %s)", pr_profile,
                     ivs_status_name(st));
      rc = PR_EXIT_ERROR;
      goto done;
    }
  }
  if (sreq.align_bytes == 0u || (sreq.align_bytes & (sreq.align_bytes - 1u)) != 0u) {
    (void)snprintf(res->detail, sizeof res->detail, "the profile publishes no usable instance alignment");
    rc = PR_EXIT_ERROR;
    goto done;
  }
  storage = malloc((size_t)sreq.size_bytes + (size_t)sreq.align_bytes);
  if (storage == NULL) {
    (void)snprintf(res->detail, sizeof res->detail, "cannot allocate the instance's storage");
    rc = PR_EXIT_ERROR;
    goto done;
  }
  {
    uintptr_t base = (uintptr_t)storage;
    uintptr_t mask = (uintptr_t)sreq.align_bytes - 1u;
    aligned = (void *)((base + mask) & ~mask);
  }
  memset(&co, 0, sizeof co);
  co.struct_size = (uint32_t)sizeof co;
  co.flags = 0u;
  co.profile_id = pr_profile;
  {
    ivs_status st = ivs_machine_create(&co, aligned, (size_t)sreq.size_bytes, &m);
    if (st != IVS_OK) {
      (void)snprintf(res->detail, sizeof res->detail, "the instance could not be created (status %s)",
                     ivs_status_name(st));
      rc = PR_EXIT_ERROR;
      goto done;
    }
  }

  memset(&lo, 0, sizeof lo);
  lo.struct_size = (uint32_t)sizeof lo;
  lo.flags = 0u;
  for (i = 0u; i < 3u; i++) {
    ivs_status st;
    if (img_path[i] == NULL) {
      continue;
    }
    memset(&lrep, 0, sizeof lrep);
    lrep.struct_size = (uint32_t)sizeof lrep;
    st = ivs_machine_load(m, img_kind[i], img[i], img_len[i], &lo, &lrep);
    if (st != IVS_OK) {
      (void)snprintf(res->detail, sizeof res->detail, "the %s image was refused (status %s, reason %" PRIu32 ")",
                     img_name[i], ivs_status_name(st), lrep.reason);
      rc = PR_EXIT_ERROR;
      goto done;
    }
  }
  {
    ivs_status st = ivs_machine_reset(m, IVS_RESET_POWER_ON);
    if (st != IVS_OK) {
      (void)snprintf(res->detail, sizeof res->detail, "the power-on reset was refused (status %s)", ivs_status_name(st));
      rc = PR_EXIT_ERROR;
      goto done;
    }
  }

  /* struct_size is set BEFORE the call, so the v4 tail -- video_width, video_height, video_slot_bytes,
   * video_header_bytes, video_slack_frames -- is written and not left as whatever the stack held. */
  memset(&info, 0, sizeof info);
  info.struct_size = (uint32_t)sizeof info;
  {
    ivs_status st = ivs_machine_info(m, &info);
    if (st != IVS_OK) {
      (void)snprintf(res->detail, sizeof res->detail, "the instance information was refused (status %s)",
                     ivs_status_name(st));
      rc = PR_EXIT_ERROR;
      goto done;
    }
  }
  if (info.video_slot_bytes == 0u || info.video_slot_bytes > PR_SLOT_MAX || info.video_bytes_per_frame == 0u) {
    (void)snprintf(res->detail, sizeof res->detail, "the profile publishes no usable video layout");
    rc = PR_EXIT_ERROR;
    goto done;
  }
  /* The slot must be at least its own header plus its own plane, or the converter's read of
   * width x height bytes past the header is past the heap allocation rather than a refusal (IN-06).
   * ivs_info publishes the two fields independently, so this is the seam's own proof and not a
   * re-derivation of either; the multiplication is widened first, so a published geometry cannot wrap. */
  if ((uint64_t)info.video_slot_bytes < (uint64_t)IVS_FRAME_HEADER_BYTES +
                                          (uint64_t)info.video_width * (uint64_t)info.video_height) {
    (void)snprintf(res->detail, sizeof res->detail,
                   "the profile's %" PRIu32 "-byte slot cannot hold its %" PRIu32 "x%" PRIu32 " plane",
                   info.video_slot_bytes, info.video_width, info.video_height);
    rc = PR_EXIT_ERROR;
    goto done;
  }
  if (info.audio_bytes_per_frame == 0u || info.audio_sample_bytes == 0u) {
    (void)snprintf(res->detail, sizeof res->detail, "the profile publishes no usable audio layout");
    rc = PR_EXIT_ERROR;
    goto done;
  }
  slot_bytes = (size_t)info.video_slot_bytes;

  /* The two capacity rules of ivs_run.h:177-201 with D = F = nominal_frame_ticks, so floor(D / F) = 1. */
  vid_cap = (uint64_t)info.video_bytes_per_frame * (2u + (uint64_t)info.video_slack_frames);
  aud_cap = (uint64_t)info.audio_bytes_per_frame * 2u;

  vid_buf = malloc((size_t)vid_cap);
  aud_buf = malloc((size_t)aud_cap);
  last_slot = malloc(slot_bytes);
  if (vid_buf == NULL || aud_buf == NULL || last_slot == NULL) {
    (void)snprintf(res->detail, sizeof res->detail, "cannot allocate the output buffers");
    rc = PR_EXIT_ERROR;
    goto done;
  }

  /* ---- the pre-flight bound, before the machine runs and before any allocation that could fail ----
   * ivs_refpcm_out_bound's unit is FRAMES, not bytes: the header's contract is "an upper bound of the
   * frames that feeding nsamples input samples can produce" (tools/pcm/ivs_refpcm.h:88-91),
   * ivs_refpcm_feed's out_capacity is in frames, runner/exec.c:540 compares the bound against the frame
   * constant EX_WAV_FRAMES, and tests/runner/runner_refpcm.c:200 pins out_bound(&st, 4u) == 8u. The
   * comparison against a BYTE cap is therefore converted first -- the 44-byte RIFF header plus two bytes
   * per output frame -- so it is in the same unit as the cap it enforces and as the post-capture check in
   * present.c. A projected over-cap run is refused here, before the machine runs. */
  if (ivs_refpcm_init(&rp, info.crystal_hz_num, info.crystal_hz_den, info.audio_sample_ticks, IVS_REFPCM_RATE_48000) !=
      IVS_REFPCM_OK) {
    (void)snprintf(res->detail, sizeof res->detail, "the reference converter refused the profile's timebase");
    rc = PR_EXIT_ERROR;
    goto done;
  }
  total_in = (uint64_t)req->frames * (uint64_t)(info.audio_bytes_per_frame / info.audio_sample_bytes);
  bound = ivs_refpcm_out_bound(&rp, (size_t)total_in);
  if (bound == SIZE_MAX) {
    (void)snprintf(res->detail, sizeof res->detail, "the projected sound of %" PRIu32 " frames does not fit a bound",
                   req->frames);
    rc = PR_EXIT_ERROR;
    goto done;
  }
  if (IVS_REFPCM_WAV_HEADER_BYTES + 2u * (uint64_t)bound > (uint64_t)PR_BYTES_MAX) {
    (void)snprintf(res->detail, sizeof res->detail,
                   "the projected sound of %" PRIu32 " frames is %" PRIu64 " bytes, above the %u-byte cap", req->frames,
                   (uint64_t)IVS_REFPCM_WAV_HEADER_BYTES + 2u * (uint64_t)bound, PR_BYTES_MAX);
    rc = PR_EXIT_ERROR;
    goto done;
  }
  /* The allocation carries one spare frame per call plus two: each call's own bound counts the implicit
   * leading cell only until it has been consumed, so the sum of per-call bounds can exceed the single
   * fresh-state bound by at most one frame per call. The cap the operator is held to is the measured one
   * (res->pcm_frames), and the pre-flight test above is the projected one. */
  pcm_cap = (uint64_t)bound + (uint64_t)req->frames + 2u;
  pcm = malloc((size_t)pcm_cap * sizeof *pcm);
  if (pcm == NULL) {
    (void)snprintf(res->detail, sizeof res->detail, "cannot allocate the sound buffer");
    rc = PR_EXIT_ERROR;
    goto done;
  }

  /* ---- the run ---- */
  for (i = 0u; i < req->frames; i++) {
    ivs_run_request rq;
    ivs_run_report rep;
    ivs_status st;
    uint64_t vgot;
    size_t nsamples;
    size_t produced = 0u;

    memset(&rq, 0, sizeof rq);
    rq.struct_size = (uint32_t)sizeof rq;
    rq.flags = 0u; /* a halted CPU is a stop, never a refusal, so a zero-filled EXEC still delivers frames */
    rq.target_ticks = now + info.nominal_frame_ticks;
    rq.video = vid_buf;
    rq.video_capacity = vid_cap;
    rq.audio = aud_buf;
    rq.audio_capacity = aud_cap;
    rq.events = NULL;
    rq.event_count = 0u;
    rq.reserved_in = 0u;
    rq.psg_log = NULL;
    rq.psg_log_capacity = 0u;
    memset(&rep, 0, sizeof rep);
    rep.struct_size = (uint32_t)sizeof rep;
    st = ivs_machine_run(m, &rq, &rep);
    if (st != IVS_OK) {
      (void)snprintf(res->detail, sizeof res->detail, "the run was refused at frame %" PRIu32 " (status %s, reason %" PRIu32 ")",
                     i, ivs_status_name(st), rep.refusal_reason);
      rc = PR_EXIT_ERROR;
      goto done;
    }
    now = rep.now_ticks;
    vgot = rep.video_bytes_written > vid_cap ? vid_cap : rep.video_bytes_written;
    if (vgot >= (uint64_t)slot_bytes) {
      uint64_t slots = vgot / (uint64_t)slot_bytes;
      uint64_t k;
      /* THE CROSS-CHECK the frozen page names (docs/presenting.md:32) and this file used to only describe
       * (CR-02): the header's be64 index field is read and compared with the count of slots this capture
       * has already accepted, and its be32 width and height with the geometry ivs_info published. So the
       * slot is checked to BE a frame of this instance and never a re-derivation of one, and the plane's
       * meaning is still not parsed here: only the four header fields above are read. The index is
       * `row->count`, counted from the power-on reset this capture performed, so the k-th accepted slot
       * carries index k - 1; a skip is a harness failure rather than a picture of the wrong frame. */
      for (k = 0u; k < slots; k++) {
        const uint8_t *hdr = vid_buf + (size_t)k * slot_bytes;
        uint64_t index = pr_be64(hdr + 8u);
        uint32_t hdr_w = pr_be32(hdr + 16u);
        uint32_t hdr_h = pr_be32(hdr + 20u);
        if (index != res->frames_delivered || hdr_w != info.video_width || hdr_h != info.video_height) {
          (void)snprintf(res->detail, sizeof res->detail,
                         "the slot header of frame %" PRIu32 " says index %" PRIu64 " at %" PRIu32 "x%" PRIu32
                         ", not index %" PRIu64 " at %" PRIu32 "x%" PRIu32,
                         i, index, hdr_w, hdr_h, res->frames_delivered, info.video_width, info.video_height);
          rc = PR_EXIT_ERROR;
          goto done;
        }
        res->frames_delivered += 1u;
      }
      memcpy(last_slot, vid_buf + (size_t)(slots - 1u) * slot_bytes, slot_bytes);
      have_last_slot = 1;
    }
    nsamples = (size_t)((rep.audio_bytes_written > aud_cap ? aud_cap : rep.audio_bytes_written) /
                        (uint64_t)info.audio_sample_bytes);
    if (ivs_refpcm_feed(&rp, aud_buf, nsamples, pcm + res->pcm_frames, (size_t)(pcm_cap - (uint64_t)res->pcm_frames),
                        &produced) != IVS_REFPCM_OK) {
      (void)snprintf(res->detail, sizeof res->detail, "the reference converter refused the stream at frame %" PRIu32, i);
      rc = PR_EXIT_ERROR;
      goto done;
    }
    if ((uint64_t)produced > pcm_cap - (uint64_t)res->pcm_frames) {
      (void)snprintf(res->detail, sizeof res->detail, "the sound buffer overflowed at frame %" PRIu32, i);
      rc = PR_EXIT_ERROR;
      goto done;
    }
    res->pcm_frames += produced;
  }

  if (have_last_slot == 0) {
    (void)snprintf(res->detail, sizeof res->detail, "no frame was delivered in %" PRIu32 " frames", req->frames);
    rc = PR_EXIT_ERROR;
    goto done;
  }

  /* ---- the picture: the LAST delivered whole slot, converted once ---- */
  ppm_bound = ivs_frameppm_bound(info.video_width, info.video_height);
  if (ppm_bound == 0u || ppm_bound == SIZE_MAX) {
    (void)snprintf(res->detail, sizeof res->detail, "the profile publishes no usable picture size");
    rc = PR_EXIT_ERROR;
    goto done;
  }
  ppm = malloc(ppm_bound);
  if (ppm == NULL) {
    (void)snprintf(res->detail, sizeof res->detail, "cannot allocate the picture buffer");
    rc = PR_EXIT_ERROR;
    goto done;
  }
  /* The index plane starts past the 32-byte header, whose fields were cross-checked against this capture's
   * own slot count and ivs_info's geometry as each slot was accepted (see the delivery loop above), so
   * nothing here parses the plane's meaning. */
  if (ivs_frameppm_convert(last_slot + IVS_FRAME_HEADER_BYTES, info.video_width, info.video_height, ppm, ppm_bound,
                           &ppm_written) != IVS_FRAMEPPM_OK ||
      ppm_written != ppm_bound) {
    (void)snprintf(res->detail, sizeof res->detail, "the picture conversion refused the last slot");
    rc = PR_EXIT_ERROR;
    goto done;
  }
  res->ppm = ppm;
  res->ppm_bytes = ppm_written;
  res->pcm = pcm;
  ppm = NULL; /* owned by the caller from here */
  pcm = NULL;

done:
  if (m != NULL) {
    (void)ivs_machine_destroy(m);
  }
  free(storage);
  free(img[0]);
  free(img[1]);
  free(img[2]);
  free(vid_buf);
  free(aud_buf);
  free(last_slot);
  free(pcm);
  free(ppm);
  return rc;
}
