/* SPDX-License-Identifier: MIT */
/* Machine lifecycle (D-01..D-04, D-08, A-06, plan 03-09): storage requirements, create, destroy
 * and info through the public header ivs/ivs_machine.h. The core never allocates: the host owns
 * the storage and the handle is its address (D-01).
 *
 * create validates everything before its first write to the storage (D-08, D-10), in this order:
 *   BAD_ARG          out inside the instance bytes of the storage (refused before *out is
 *                    written, so the storage stays untouched; plan 03-11); NULL opts, storage or
 *                    out; opts struct_size below the v1 size or above IVS_STRUCT_SIZE_MAX (so the
 *                    unknown-tail scan reads at most 4096 bytes); profile id NULL or without a NUL in
 *                    its first 64 bytes; storage not 16-byte aligned;
 *   UNSUPPORTED      nonzero flags; a nonzero byte in a larger caller struct's unknown tail;
 *   UNKNOWN_PROFILE  the id is not in the registry (exact, case-sensitive match), or its profile is
 *                    not covered by every generated table (never true of a consistent build);
 *   BUFFER_TOO_SMALL storage_bytes below the instance size.
 * Only then does it zero the instance bytes (sizeof the instance; bytes past them belong to the
 * host and are never touched) and set the fields of a new instance. A refusal writes *out = NULL
 * and nothing else, also when out lies in the storage after the instance bytes (host bytes,
 * review WR-06). destroy zero-scrubs the same bytes, so the magic check refuses a stale
 * handle with BAD_HANDLE. ivs_status_name and ivs_api_version live here too (D-04, D-09).
 * Profile-id matching is a hand-written loop bounded by 64 bytes (A-06):
 * no strlen or strcmp, which the core may not import. */
#include "common/ivs_prelude.h"

#include "ivs/ivs.h"
#include "machine/machine.h"
#include "stic/stic_params.h"

_Static_assert(IVS_PROFILE_ID_MAX_BYTES == IVS_MEMSYS_PROFILE_ID_CAP, "profile id bound");
_Static_assert(IVS_SLOT_COUNT == 3u, "three image slots");
_Static_assert(sizeof(ivs_image_report) == 64u, "ivs_image_report is 64 bytes");
_Static_assert(IVS_INFO_V1_SIZE == offsetof(ivs_info, ticks_per_cpu_cycle), "ivs_info v1 ends at the timebase");
_Static_assert(offsetof(ivs_info, nominal_frame_ticks) % 8u == 0u, "64-bit info members are 8-aligned");
_Static_assert(offsetof(ivs_info, reserved2) == 252u, "ivs_info v2 ends at reserved2 (256 bytes)");
_Static_assert(offsetof(ivs_info, audio_sample_ticks) == 256u, "info v3 tail starts at 256");
_Static_assert(offsetof(ivs_info, audio_sample_bytes) == 260u, "audio_sample_bytes at 260");
_Static_assert(offsetof(ivs_info, psg_log_record_bytes) == 264u, "psg_log_record_bytes at 264");
_Static_assert(offsetof(ivs_info, psg_log_records_per_frame) == 268u, "psg_log_records_per_frame at 268");
_Static_assert(offsetof(ivs_info, crystal_hz_num) == 272u, "crystal_hz_num at 272");
_Static_assert(offsetof(ivs_info, crystal_hz_den) == 280u, "crystal_hz_den at 280");
/* Info v4 (plan 06-03, A-10), derived on paper: v3 ends at 288 (crystal_hz_den, a u64, at 280); v4
 * appends frame_phase_ticks, a u64, at 288 (8-aligned), then six u32 members: video_width at 296,
 * video_height 300, video_slot_bytes 304, video_header_bytes 308, video_slack_frames 312 and
 * video_row_lines 316, so sizeof is 320, a multiple of 8. */
_Static_assert(offsetof(ivs_info, frame_phase_ticks) == 288u, "info v4 tail starts at 288");
_Static_assert(offsetof(ivs_info, video_width) == 296u, "video_width at 296");
_Static_assert(offsetof(ivs_info, video_height) == 300u, "video_height at 300");
_Static_assert(offsetof(ivs_info, video_slot_bytes) == 304u, "video_slot_bytes at 304");
_Static_assert(offsetof(ivs_info, video_header_bytes) == 308u, "video_header_bytes at 308");
_Static_assert(offsetof(ivs_info, video_slack_frames) == 312u, "video_slack_frames at 312");
_Static_assert(offsetof(ivs_info, video_row_lines) == 316u, "video_row_lines at 316");
_Static_assert(sizeof(ivs_info) == 320u, "ivs_info is 320 bytes (v4)");

/* 1 when registry index index is usable by the machine (review WR-04). The registry, the PSG parameter
 * table, the control-line table and the STIC parameter table (plan 06-04) are four generated includes, each
 * in its own translation unit, that rely on one sorted list of profile files; nothing at compile time ties
 * their counts. An index is therefore usable only below the smallest of the four counts: the lookup refuses
 * a profile outside them (UNKNOWN_PROFILE) and the handle check refuses a stored index outside them, so no
 * table is read past its end and neither the PSG nor the STIC code ever meets a missing row, which would
 * silence the device. Test machine.create.tables-cover-registry fails the gate when the counts differ (named
 * faults PSG_TABLE_SHORT, CTRL_TABLE_SHORT and STIC_TABLE_SHORT). */
static uint32_t ivs_machine_profile_covered(uint32_t index)
{
  return (uint32_t)(index < ivs_profile_count() && index < ivs_psg_params_count() &&
                    index < ivs_input_profile_count() && index < ivs_stic_params_count());
}

/* 1 when m is a live instance: the magic, and a stored profile index that is covered by every
 * generated table and the same in the memory system (review WR-03, WR-04). The instance lives in host
 * storage, so the profile words cross the trust boundary just as the magic does; every call, and every
 * table index behind it, then sees a registered profile with a row in each table. */
static uint32_t ivs_machine_handle_ok(const struct ivs_machine *m)
{
  uint32_t profile_ok;
  if (m == NULL || m->magic != IVS_MACHINE_MAGIC) {
    return 0u;
  }
  profile_ok = (uint32_t)(ivs_machine_profile_covered(m->profile) != 0u && m->mem.profile == m->profile);
#ifdef IVS_FAULT_HANDLE_TRUSTS_PROFILE
  profile_ok = 1u; /* the stored profile words are trusted: a corrupted index reaches the calls */
#endif
  return profile_ok;
}

const struct ivs_machine *ivs_machine_from_handle(const ivs_machine *m)
{
  return ivs_machine_handle_ok(m) != 0u ? m : NULL;
}

struct ivs_machine *ivs_machine_from_handle_mut(ivs_machine *m)
{
  return ivs_machine_handle_ok(m) != 0u ? m : NULL;
}

uint32_t ivs_machine_span_overlaps(const void *p, size_t n, const void *inst, size_t inst_bytes)
{
  uintptr_t a = (uintptr_t)p;
  uintptr_t s = (uintptr_t)inst;
  if (n == 0u || inst_bytes == 0u) {
    return 0u;
  }
  /* A span that runs past the top of the address space names no real object: it counts as
   * overlapping (review IN-02), so the caller refuses it BAD_ARG with nothing written. */
  if ((uintptr_t)(n - 1u) > UINTPTR_MAX - a || (uintptr_t)(inst_bytes - 1u) > UINTPTR_MAX - s) {
    return 1u;
  }
  if (a >= s) {
    return (uint32_t)(a - s < (uintptr_t)inst_bytes);
  }
  return (uint32_t)(s - a < (uintptr_t)n);
}

uint32_t ivs_machine_out_overlaps(const void *out, size_t n, const void *inst, size_t inst_bytes)
{
  uint32_t hit = ivs_machine_span_overlaps(out, n, inst, inst_bytes);
#ifdef IVS_FAULT_OUT_OVERLAP_UNCHECKED
  hit = 0u; /* an out parameter inside the instance is accepted and written over it */
#endif
  return hit;
}

ivs_status ivs_machine_profile_id_length(const char *id, uint32_t *len)
{
  uint32_t i;
  if (id == NULL) {
    return IVS_E_BAD_ARG;
  }
  for (i = 0u; i < IVS_PROFILE_ID_MAX_BYTES; i++) {
    if (id[i] == '\0') {
      *len = i;
      return IVS_OK;
    }
  }
  return IVS_E_BAD_ARG;
}

ivs_status ivs_machine_profile_lookup(const char *id, uint32_t *index)
{
  uint32_t len = 0u;
  uint32_t p;
  uint32_t n = ivs_profile_count();
  ivs_status st = ivs_machine_profile_id_length(id, &len);
  if (st != IVS_OK) {
    return st;
  }
  for (p = 0u; p < n; p++) {
    const ivs_profile_desc *d = ivs_profile_get(p);
    uint32_t i;
    uint8_t same = 1u;
    /* Compare len bytes and the NUL; len < 64, so i stays inside both arrays. */
    for (i = 0u; i <= len; i++) {
      if (d->id[i] != id[i]) {
        same = 0u;
        break;
      }
    }
    if (same != 0u) {
      if (ivs_machine_profile_covered(p) == 0u) {
        return IVS_E_UNKNOWN_PROFILE; /* a registered profile that a generated table does not cover */
      }
      *index = p;
      return IVS_OK;
    }
  }
  return IVS_E_UNKNOWN_PROFILE;
}

/* 1 when every byte of p[from, to) is zero. */
static uint8_t ivs_machine_tail_zero(const uint8_t *p, size_t from, size_t to)
{
  size_t i;
  for (i = from; i < to; i++) {
    if (p[i] != 0u) {
      return 0u;
    }
  }
  return 1u;
}

ivs_status ivs_machine_storage_requirements(const char *profile_id, ivs_storage_requirements *req)
{
  ivs_storage_requirements r;
  uint32_t index = 0u;
  ivs_status st;
  if (req == NULL || req->struct_size < (uint32_t)sizeof(ivs_storage_requirements)) {
    return IVS_E_BAD_ARG;
  }
  /* BAD_ARG for a NULL or unterminated id, then UNKNOWN_PROFILE, both from the lookup. */
  st = ivs_machine_profile_lookup(profile_id, &index);
  if (st != IVS_OK) {
    return st;
  }
  memset(&r, 0, sizeof r);
  r.struct_size = (uint32_t)sizeof r;
  r.size_bytes = (uint64_t)sizeof(struct ivs_machine);
  r.align_bytes = (uint64_t)IVS_MACHINE_ALIGN;
  *req = r;
  return IVS_OK;
}

ivs_status ivs_machine_create(const ivs_create_options *opts, void *storage, size_t storage_bytes,
                              ivs_machine **out)
{
  struct ivs_machine *im;
  uint32_t index = 0u;
  uint32_t len = 0u;
  uint32_t i;
  size_t clear;
  size_t span = storage_bytes < sizeof(struct ivs_machine) ? storage_bytes : sizeof(struct ivs_machine);
  ivs_status st;
  /* BAD_ARG: an out pointer inside the bytes create may write is refused before *out is set. */
  if (out != NULL && storage != NULL && ivs_machine_out_overlaps(out, sizeof *out, storage, span) != 0u) {
    return IVS_E_BAD_ARG;
  }
  if (out != NULL) {
    *out = NULL;
  }
  /* BAD_ARG */
  if (opts == NULL || storage == NULL || out == NULL) {
    return IVS_E_BAD_ARG;
  }
  if (opts->struct_size < (uint32_t)sizeof(ivs_create_options) ||
      opts->struct_size > IVS_STRUCT_SIZE_MAX) {
    return IVS_E_BAD_ARG; /* the cap bounds the tail scan below (review WR-02) */
  }
  if (ivs_machine_profile_id_length(opts->profile_id, &len) != IVS_OK) {
    return IVS_E_BAD_ARG;
  }
  if (((uintptr_t)storage % (uintptr_t)IVS_MACHINE_ALIGN) != 0u) {
    return IVS_E_BAD_ARG;
  }
  /* UNSUPPORTED */
  if (opts->flags != 0u) {
    return IVS_E_UNSUPPORTED;
  }
  if (ivs_machine_tail_zero((const uint8_t *)opts, sizeof(ivs_create_options), (size_t)opts->struct_size) == 0u) {
    return IVS_E_UNSUPPORTED;
  }
  /* UNKNOWN_PROFILE */
#ifdef IVS_FAULT_CREATE_MAGIC_BEFORE_PROFILE_CHECK
  ((struct ivs_machine *)storage)->magic = IVS_MACHINE_MAGIC;
#endif
  st = ivs_machine_profile_lookup(opts->profile_id, &index);
  if (st != IVS_OK) {
    return st;
  }
  /* BUFFER_TOO_SMALL */
  if (storage_bytes < sizeof(struct ivs_machine)) {
    return IVS_E_BUFFER_TOO_SMALL;
  }
  /* Commit: every instance byte is written. */
  im = (struct ivs_machine *)storage;
  clear = sizeof *im;
#ifdef IVS_FAULT_INIT_SKIPS_MEMSET
  clear = 0u;
#endif
  memset(im, 0, clear);
  im->magic = IVS_MACHINE_MAGIC;
  im->profile = index;
  im->phase = IVS_PHASE_OFF;
  im->time_ticks = 0u;
  (void)ivs_memsys_init(&im->mem, index);
  ivs_stic_state_reset(&im->stic, ivs_stic_params_get(index)); /* plan 06-05: a row exists, the profile is covered */
  ivs_input_init(&im->obs.input); /* the input log starts at h0 (plan 04-11, D-15) */
  ivs_video_chain_init(&im->obs.video); /* the video chain starts at h0 (plan 06-09, D-16) */
  for (i = 0u; i < IVS_SLOT_COUNT; i++) {
    im->slot[i].kind = i + 1u;
  }
  *out = im;
  return IVS_OK;
}

ivs_status ivs_machine_destroy(ivs_machine *m)
{
  struct ivs_machine *im = ivs_machine_from_handle_mut(m);
  size_t scrub;
  if (im == NULL) {
    return IVS_E_BAD_HANDLE;
  }
  scrub = sizeof *im;
#ifdef IVS_FAULT_DESTROY_NO_SCRUB
  scrub = 0u;
#endif
  memset(im, 0, scrub);
  return IVS_OK;
}

ivs_status ivs_machine_info(const ivs_machine *m, ivs_info *out)
{
  const struct ivs_machine *im;
  const ivs_profile_desc *p;
  ivs_info r;
  ivs_run_env env;
  size_t n;
  uint32_t i;
  if (out == NULL || out->struct_size < IVS_INFO_V1_SIZE || out->struct_size > IVS_STRUCT_SIZE_MAX) {
    return IVS_E_BAD_ARG; /* the cap as for every out struct (ivs_run.h; review IN-03) */
  }
  im = ivs_machine_from_handle(m);
  if (im == NULL) {
    return IVS_E_BAD_HANDLE;
  }
  /* A-02 (plan 04-09): exactly the bytes the caller's size covers, never past them. */
  n = out->struct_size < (uint32_t)sizeof r ? (size_t)out->struct_size : sizeof r;
#ifdef IVS_FAULT_INFO_TAIL_UNGUARDED
  /* Named fault INFO_TAIL_UNGUARDED (plan 04-09, A-02): the grown struct is written whole, past a
   * shorter (v1-sized) caller's struct. */
  n = sizeof r;
#endif
  /* Only a valid instance has bytes to overlap: a NULL or invalid handle is BAD_HANDLE above
   * wherever out lies (A-08 a: a refusal status never depends on the buffer's address). */
  if (ivs_machine_out_overlaps(out, n, im, sizeof *im) != 0u) {
    return IVS_E_BAD_ARG;
  }
  p = ivs_profile_get(im->profile);
  if (p == NULL) {
    return IVS_E_BAD_HANDLE; /* unreachable: the handle check validated the profile index */
  }
  memset(&r, 0, sizeof r);
  r.struct_size = (uint32_t)n;
  r.phase = im->phase;
  r.time_ticks = im->time_ticks;
  r.profile_index = im->profile;
  for (i = 0u; i < IVS_SLOT_COUNT; i++) {
    ivs_machine_slot_report(&im->slot[i], &r.slots[i]);
  }
  /* Timebase (D-06): profile figures; the frame length is their product, nominal (D-09). */
  r.ticks_per_cpu_cycle = p->ticks_per_cpu_cycle;
  r.cpu_cycles_per_scanline = p->cpu_cycles_per_scanline;
  r.scanlines_per_frame = p->scanlines_per_frame;
  /* Output layout (D-06) and the nominal frame: the same env the public run call checks
   * capacities against (ivs_machine_profile_env). */
  ivs_machine_profile_env(p, &env);
  r.nominal_frame_ticks = env.nominal_frame_ticks;
  r.video_format = env.video_format;
  r.video_bytes_per_frame = env.video_bytes_per_frame;
  r.audio_format = env.audio_format;
  r.audio_bytes_per_frame = env.audio_bytes_per_frame;
  /* v3 (plan 05-06, D-15, D-19): the audio sample grid and the crystal passthrough, republished
   * from the profile; the core never reads the crystal. */
  r.audio_sample_ticks = p->psg_sample_period_ticks;
  r.audio_sample_bytes = env.audio_format != IVS_OUTPUT_FORMAT_NONE ? IVS_PSG_SAMPLE_BYTES : 0u;
  r.crystal_hz_num = p->crystal_hz_num;
  r.crystal_hz_den = p->crystal_hz_den;
  /* v3 (plan 05-08, D-13, D-14): the write-log record size and the records one frame slot is sized for (the
   * same figure the capacity of the public run call uses, so a caller sizes its log buffer from info). */
  r.psg_log_record_bytes = IVS_PSG_LOG_RECORD_BYTES;
  r.psg_log_records_per_frame = env.psg_log_bytes_per_frame / IVS_PSG_LOG_RECORD_BYTES;
  /* v4 (plan 06-09, D-12, D-14, D-15): the video tail, republished from the generated STIC parameters through the same derivation the
   * frame writer uses (ivs_stic_geom_derive): the frame phase, the published width and height, the slot and header bytes, the slack
   * frames of the capacity rule (the env seam) and the TV lines of one display row. A profile with no STIC row publishes 0. */
  {
    const ivs_stic_params *sp = ivs_machine_profile_covered(im->profile) != 0u ? ivs_stic_params_get(im->profile) : NULL;
    if (sp != NULL && env.video_format != IVS_OUTPUT_FORMAT_NONE) {
      ivs_stic_geom g = ivs_stic_geom_derive(sp);
      r.frame_phase_ticks = sp->frame_phase_ticks;
      r.video_width = g.width;
      r.video_height = g.height;
      r.video_slot_bytes = g.slot_bytes;
      r.video_header_bytes = g.header_bytes;
      r.video_row_lines = 1u; /* the published plane has one row per television line (the profile video.row_lines stays the display-row fact) */
    }
  }
  r.video_slack_frames = env.video_slack_frames;
  memcpy(out, &r, n);
  return IVS_OK;
}

void ivs_machine_profile_env(const ivs_profile_desc *p, ivs_run_env *env)
{
  uint64_t frame;
  uint64_t period = p->psg_sample_period_ticks;
  memset(env, 0, sizeof *env);
  frame = (uint64_t)p->ticks_per_cpu_cycle * (uint64_t)p->cpu_cycles_per_scanline * (uint64_t)p->scanlines_per_frame;
  /* Plan 06-09 (D-13, D-15, A-03): the video layout is real for a profile with a STIC parameter row. One slot per frame of
   * header + width x height bytes, derived at run time from the primary geometry inputs (ivs_stic_geom_derive), and the slack frames
   * of the capacity rule (a call can complete floor(D / F) + 2 frame events, so the requirement is slot x (floor(D / F) + 1 + slack)
   * with slack 1). A registry profile without a parameter row publishes no video (nothing is fabricated, D-06). */
  env->video_format = IVS_OUTPUT_FORMAT_NONE;
  env->video_bytes_per_frame = 0u;
  {
    uint32_t i;
    for (i = 0u; i < ivs_profile_count(); i++) {
      if (ivs_profile_get(i) == p) {
        const ivs_stic_params *sp = ivs_machine_profile_covered(i) != 0u ? ivs_stic_params_get(i) : NULL;
        if (sp != NULL) {
          env->video_format = IVS_OUTPUT_FORMAT_INDEX8_FRAMES_V1;
          env->video_bytes_per_frame = ivs_stic_geom_derive(sp).slot_bytes;
          env->video_slack_frames = sp->video_slack_frames;
        }
        break;
      }
    }
  }
  env->audio_format = IVS_OUTPUT_FORMAT_NONE;
  env->audio_bytes_per_frame = 0u;
  env->nominal_frame_ticks = frame;
  if (period != 0u) {
    /* Plan 05-06 (D-15, D-17): the audio layout is real. One sample per chip step, so a frame holds
     * ceil(F / P) samples, plus the slack s = ceil(U / P) + 1 that covers the overshoot of the last
     * unit of a call (U = psg.max_unit_ticks, derived and probed); the bytes per frame follow. */
    uint64_t per_frame = (frame + period - 1u) / period;
    uint64_t slack = ((uint64_t)p->psg_max_unit_ticks + period - 1u) / period + 1u;
#ifdef IVS_FAULT_AUDIO_SLACK_ZERO
    slack = 0u; /* named fault: no slack, so a call whose last unit overshoots can emit more than the capacity */
#endif
    env->audio_format = IVS_OUTPUT_FORMAT_PSG_LEVELS_V1;
    env->audio_bytes_per_frame = (uint32_t)((per_frame + slack) * IVS_PSG_SAMPLE_BYTES);
  }
  /* Plan 05-08 (D-13, D-14): the write-log layout is real. A frame slot holds psg.log_records_per_frame records
   * (W_log = ceil(F / g) + ceil(U / g) + 1, generator-checked and probed) of 16 bytes. */
  if (p->psg_log_records_per_frame != 0u) {
    uint32_t records = p->psg_log_records_per_frame;
#ifdef IVS_FAULT_PSG_LOG_RECORDS_PER_FRAME_CUT
    records /= 2u; /* named fault: the env publishes half of W_log, below the instruction-only write density */
#endif
    env->psg_log_bytes_per_frame = records * IVS_PSG_LOG_RECORD_BYTES;
  }
}

void ivs_machine_slot_report(const ivs_machine_slot *s, ivs_image_report *o)
{
  memset(o, 0, sizeof *o);
  o->struct_size = (uint32_t)sizeof *o;
  o->kind = s->kind;
  o->loaded = s->loaded;
  o->length_bytes = s->length_bytes;
  o->length_units = s->length_units;
  o->unit_bits = s->unit_bits;
  o->base_addr = s->base_addr;
  memcpy(o->sha256, s->sha256, sizeof o->sha256);
}

uint32_t ivs_api_version(void)
{
  return IVS_API_VERSION;
}

const char *ivs_status_name(ivs_status s)
{
  switch (s) {
  case IVS_OK:
    return "IVS_OK";
  case IVS_E_BAD_ARG:
    return "IVS_E_BAD_ARG";
  case IVS_E_BAD_STATE:
    return "IVS_E_BAD_STATE";
  case IVS_E_BAD_HANDLE:
    return "IVS_E_BAD_HANDLE";
  case IVS_E_UNSUPPORTED:
    return "IVS_E_UNSUPPORTED";
  case IVS_E_BUFFER_TOO_SMALL:
    return "IVS_E_BUFFER_TOO_SMALL";
  case IVS_E_UNKNOWN_PROFILE:
    return "IVS_E_UNKNOWN_PROFILE";
  case IVS_E_MALFORMED:
    return "IVS_E_MALFORMED";
  case IVS_E_OVERSIZED:
    return "IVS_E_OVERSIZED";
  case IVS_E_OVERLAP:
    return "IVS_E_OVERLAP";
  case IVS_E_OUT_OF_RANGE:
    return "IVS_E_OUT_OF_RANGE";
  case IVS_E_MISSING_SYSTEM_IMAGE:
    return "IVS_E_MISSING_SYSTEM_IMAGE";
  case IVS_E_DUPLICATE_LOAD:
    return "IVS_E_DUPLICATE_LOAD";
  case IVS_E_DIGEST_MISMATCH:
    return "IVS_E_DIGEST_MISMATCH";
  case IVS_E_STATE_MISMATCH:
    return "IVS_E_STATE_MISMATCH";
  default:
    return "IVS_E_UNKNOWN";
  }
}
