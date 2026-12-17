/* SPDX-License-Identifier: MIT */
/* ivs_blank_probe (FLK-06): runs one machine frame by frame through the public API and prints, per requested frame,
 * the frame number, whether the display was on, how many STIC writes a closed gate refused and why the run call
 * stopped:
 *
 *   frame <k> displayed <yes|no|-> blocked-writes <n|-> stop <IVS_STOP_*>
 *
 * Nothing else: no address, value, pixel, title or path, in the rows or in an error. `-` marks a frame that was never
 * delivered. The count covers every refused STIC write, so a nonzero count is a lead, not proof of a dropped strobe
 * (docs/video/flicker-classification.md). Build-only; tools/flicker-probe.sh --counts drives it on owner images and
 * applies the containment rules. Exit: 0 the rows were printed, 2 usage, 3 the run was not performed. */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "ivs/ivs.h"
#include "ivsl.h"

#define BP_FRAMES_MAX 4096u
#define BP_FILE_MAX 131256u /* the largest image the core accepts (a cartridge) */

static uint8_t bp_image[3][BP_FILE_MAX + 1u];
static uint8_t bp_log[IVS_IVSL_MAX_BYTES + 1u];

static int bp_fail(const char *why)
{
  (void)fprintf(stderr, "blank-probe: %s\n", why);
  return 3;
}

/* Reads at most cap bytes; a longer file is a failure, never a truncation. */
static int bp_read(const char *path, uint8_t *buf, size_t cap, size_t *len)
{
  FILE *f = fopen(path, "rb");
  if (f == NULL) {
    return 0;
  }
  *len = fread(buf, 1u, cap + 1u, f);
  if (ferror(f) != 0 || *len > cap) {
    (void)fclose(f);
    return 0;
  }
  return fclose(f) == 0;
}

static uint32_t bp_be32(const uint8_t *p)
{
  return ((uint32_t)p[0] << 24) | ((uint32_t)p[1] << 16) | ((uint32_t)p[2] << 8) | (uint32_t)p[3];
}

int main(int argc, char **argv)
{
  static const char *const opt[5] = {"--exec", "--grom", "--cart", "--replay-input", "--frames"};
  const char *val[5] = {NULL, NULL, NULL, NULL, NULL};
  const uint32_t kind[3] = {IVS_KIND_EXEC, IVS_KIND_GROM, IVS_KIND_CARTRIDGE};
  ivs_storage_requirements need;
  ivs_create_options create;
  ivs_info info;
  ivs_machine *m = NULL;
  ivs_ivsl_log log;
  ivs_input_event events[IVS_IVSL_MAX_EVENTS];
  uint8_t *video;
  void *storage;
  char *end;
  unsigned long frames;
  unsigned long k;
  uint32_t used = 0u;
  uint32_t before = 0u;
  uint32_t ended = 0u;
  uint32_t i;
  int a;

  for (a = 1; a + 1 < argc; a += 2) {
    for (i = 0u; i < 5u && strcmp(argv[a], opt[i]) != 0; i++) {
    }
    if (i == 5u || val[i] != NULL) {
      break;
    }
    val[i] = argv[a + 1];
  }
  frames = val[4] != NULL ? strtoul(val[4], &end, 10) : 0u;
  if (a != argc || val[0] == NULL || val[1] == NULL || frames == 0u || frames > BP_FRAMES_MAX || *end != '\0') {
    (void)fprintf(stderr, "usage: ivs_blank_probe --frames <1..4096> --exec <f> --grom <f> [--cart <f>] [--replay-input <f>]\n");
    return 2;
  }

  memset(&log, 0, sizeof log);
  if (val[3] != NULL) {
    ivs_ivsl_error err;
    size_t len = 0u;
    if (!bp_read(val[3], bp_log, IVS_IVSL_MAX_BYTES, &len) || ivs_ivsl_parse(bp_log, len, &log, &err) != 0) {
      return bp_fail("cannot read the input log");
    }
  }
  memset(events, 0, sizeof events);
  for (i = 0u; i < log.n_events; i++) {
    events[i].at_tick = log.events[i].at_tick;
    events[i].controller[0] = log.events[i].controller[0];
    events[i].controller[1] = log.events[i].controller[1];
  }

  memset(&need, 0, sizeof need);
  memset(&create, 0, sizeof create);
  need.struct_size = (uint32_t)sizeof need;
  create.struct_size = (uint32_t)sizeof create;
  create.profile_id = "intv-2609-ntsc-family-p1";
  if (ivs_machine_storage_requirements(create.profile_id, &need) != IVS_OK) {
    return bp_fail("no profile");
  }
  storage = aligned_alloc((size_t)need.align_bytes,
                          (size_t)((need.size_bytes + need.align_bytes - 1u) / need.align_bytes * need.align_bytes));
  if (storage == NULL || ivs_machine_create(&create, storage, (size_t)need.size_bytes, &m) != IVS_OK) {
    return bp_fail("cannot create the machine");
  }
  for (i = 0u; i < 3u; i++) {
    ivs_load_report loaded;
    size_t len = 0u;
    if (val[i] == NULL) {
      continue;
    }
    memset(&loaded, 0, sizeof loaded);
    loaded.struct_size = (uint32_t)sizeof loaded;
    if (!bp_read(val[i], bp_image[i], BP_FILE_MAX, &len) ||
        ivs_machine_load(m, kind[i], bp_image[i], len, NULL, &loaded) != IVS_OK) {
      return bp_fail("an image was not loaded");
    }
  }
  memset(&info, 0, sizeof info);
  info.struct_size = (uint32_t)sizeof info;
  if (ivs_machine_reset(m, IVS_RESET_POWER_ON) != IVS_OK || ivs_machine_info(m, &info) != IVS_OK) {
    return bp_fail("cannot reset the machine");
  }
  video = malloc(info.video_slot_bytes);
  if (video == NULL) {
    return bp_fail("out of memory");
  }

  for (k = 0u; k < frames; k++) {
    ivs_run_request run;
    ivs_run_report rep;
    ivs_stic_report stic;
    const char *shown = "-";
    if (ended != 0u) {
      (void)printf("frame %lu displayed - blocked-writes - stop %s\n", k, ivs_run_stop_name(ended));
      continue;
    }
    memset(&run, 0, sizeof run);
    memset(&rep, 0, sizeof rep);
    memset(&stic, 0, sizeof stic);
    run.struct_size = (uint32_t)sizeof run;
    rep.struct_size = (uint32_t)sizeof rep;
    stic.struct_size = (uint32_t)sizeof stic;
    run.flags = IVS_RUN_F_STOP_ON_HALT | IVS_RUN_F_STOP_ON_FRAME;
    run.target_ticks = IVS_RUN_TARGET_MAX;
    run.video = video;
    run.video_capacity = info.video_slot_bytes;
    run.events = used < log.n_events ? events + used : NULL;
    run.event_count = log.n_events - used;
    if (ivs_machine_run(m, &run, &rep) != IVS_OK || ivs_machine_stic_state(m, &stic) != IVS_OK) {
      return bp_fail("a run was refused");
    }
    used += rep.input_consumed;
    if (rep.video_bytes_written != 0u) {
      shown = (bp_be32(video + 24) & IVS_FRAME_F_DISPLAYED) != 0u ? "yes" : "no";
    }
    if (rep.stop_reason != IVS_STOP_FRAME) {
      ended = rep.stop_reason;
    }
    (void)printf("frame %lu displayed %s blocked-writes %lu stop %s\n", k, shown,
                 (unsigned long)(stic.blocked_writes - before), ivs_run_stop_name(rep.stop_reason));
    before = stic.blocked_writes;
  }
  free(video);
  (void)ivs_machine_destroy(m);
  free(storage);
  return fflush(stdout) == 0 ? 0 : 3;
}
