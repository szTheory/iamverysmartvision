/* SPDX-License-Identifier: MIT */
/* Canonical machine state digest (D-35, plan 03-09). One field table over struct ivs_machine
 * drives the serializer; it is never a memcpy of a struct, so the value depends on the field
 * values only, not on layout, padding or host byte order (machine.h states the framing).
 * Domains: 1 CPU (registers, status and flags of the embedded CPU; its reserved bytes are not
 * serialized), 2 MEM (the profile the decode uses, the gate flags, every backing array and, since
 * plan 05-03, the PSG registers and port pull-downs, D-04, A-13), 3 IMAGES (loaded flags, the
 * committed cartridge segment count and table, the three slot records), 4 INSTANCE (profile id,
 * run phase, machine time and, since plans 05-03 and 06-05, the PSG and the STIC device state, D-16), 16 VIDEO (chain and
 * record count), 17 AUDIO (chain, level-change count, emitted samples, previous levels), 18 INPUT
 * (controller words, applied count, floor tick, chain) (plan 04-05, D-10) and 19 PSGLOG (chain
 * and record count, plan 05-03, D-18). The composite hashes the digests of domains 1..4 under a
 * version with the domain ids ("IVSSTATE"); it is version 3 since plan 06-05 (deliberate: the
 * guest-visible PSG state joined in plan 05-03, D-18, and the STIC register file and the device
 * state in plan 06-05, D-16; IVS_DIGEST_COMPOSITE_VERSION in machine.h) and never includes 16..19,
 * so an observation row changes only its own domain's digest (A-03).
 * Output is SHA-256 (core/src/common/ivs_sha256.c). Serialized bytes pass through a small stage
 * buffer that feeds the hash and, for the test seam ivs_machine_digest_preimage, a caller buffer
 * (no function pointer).
 * Plan 08-10 (D-11): this table is also the single serializer of the snapshot. Each row carries a snapshot
 * class in its last member (snap: IVS_SNAP_STATE, IMAGE, BOUND or PAD, machine.h; the classes of
 * docs/formats/ivsn-v1.md), written in the table as the seventh argument of the row macro and held equal to
 * data/expected/state-checklist.ids by the gate step state. The walker has one filter for it, a state-only
 * flag of the sink placed right after the domain test: with the flag set a row whose class is not STATE is
 * skipped, so the walk yields the "IVSD" frame and the STATE rows only, which are the bytes of the section of
 * that domain (ivs_machine_state_preimage, the only caller that sets the flag). The digest entry points leave
 * the flag 0, so every digest byte is what it was before the column existed. */
#include "common/ivs_prelude.h"

#include "common/ivs_sha256.h"
#include "machine/machine.h"

/* The last argument is the snapshot class of the row (IVS_SNAP_*, machine.h): the row is also its own
 * description for the snapshot code, so there is no second table to keep in step with this one. */
#define IVS_DF(name, member, width, count, domain, kind, snap)                                         \
  {name, (uint32_t)offsetof(struct ivs_machine, member), width, count, domain, kind, snap}

/* The slot records are identity of what is loaded: every row of the macro is BOUND. */
#define IVS_DF_SLOT(i, label)                                                                           \
  IVS_DF("slot." label ".kind", slot[i].kind, 4u, 1u, IVS_DIGEST_IMAGES, IVS_DIGEST_KIND_UINT,            \
         IVS_SNAP_BOUND),                                                                               \
      IVS_DF("slot." label ".loaded", slot[i].loaded, 4u, 1u, IVS_DIGEST_IMAGES, IVS_DIGEST_KIND_UINT,    \
             IVS_SNAP_BOUND),                                                                           \
      IVS_DF("slot." label ".length_bytes", slot[i].length_bytes, 4u, 1u, IVS_DIGEST_IMAGES,               \
             IVS_DIGEST_KIND_UINT, IVS_SNAP_BOUND),                                                     \
      IVS_DF("slot." label ".length_units", slot[i].length_units, 4u, 1u, IVS_DIGEST_IMAGES,               \
             IVS_DIGEST_KIND_UINT, IVS_SNAP_BOUND),                                                     \
      IVS_DF("slot." label ".unit_bits", slot[i].unit_bits, 4u, 1u, IVS_DIGEST_IMAGES,                     \
             IVS_DIGEST_KIND_UINT, IVS_SNAP_BOUND),                                                     \
      IVS_DF("slot." label ".base_addr", slot[i].base_addr, 4u, 1u, IVS_DIGEST_IMAGES,                     \
             IVS_DIGEST_KIND_UINT, IVS_SNAP_BOUND),                                                     \
      IVS_DF("slot." label ".sha256", slot[i].sha256, 1u, 32u, IVS_DIGEST_IMAGES, IVS_DIGEST_KIND_UINT,    \
             IVS_SNAP_BOUND)

/* slot[] is the last member and ends exactly at sizeof: the 114,416-byte layout has no tail
 * padding (plans 04-05, 05-03 and 06-05; the Phase 3 layout had 4 bytes and a tail_padding row). A layout change
 * that brings tail padding back must add a PAD row for it here. */
#define IVS_MACHINE_SLOTS_END (offsetof(struct ivs_machine, slot) + sizeof(ivs_machine_slot) * IVS_SLOT_COUNT)
_Static_assert(IVS_MACHINE_SLOTS_END == sizeof(struct ivs_machine),
               "tail padding after slot[]: add a PAD row for it to the digest field table");

/* Domain of the VIDEO chain and count rows. Named fault DIGEST_DOMAIN_SWAPPED (plan 04-05) tags
 * them AUDIO, so a VIDEO change moves the AUDIO digest and domain 16 keeps only its pad row. */
#ifdef IVS_FAULT_DIGEST_DOMAIN_SWAPPED
#define IVS_DF_VIDEO_DOMAIN IVS_DIGEST_AUDIO
#else
#define IVS_DF_VIDEO_DOMAIN IVS_DIGEST_VIDEO
#endif

/* Named fault DIGEST_PSG_ROWS_OMITTED (plan 05-03): the PSG registers, pull-downs and device state
 * are missing from the table, so those instance bytes are covered by no row and a change in them
 * is invisible to every digest. */
#ifdef IVS_FAULT_DIGEST_PSG_ROWS_OMITTED
#define IVS_DF_PSG_ROWS(...)
#else
#define IVS_DF_PSG_ROWS(...) __VA_ARGS__
#endif

/* Named fault DIGEST_STIC_ROWS_OMITTED (plan 06-05): the STIC register file and the STIC device state
 * are missing from the table, so those instance bytes are covered by no row and a change in them is
 * invisible to every digest. */
#ifdef IVS_FAULT_DIGEST_STIC_ROWS_OMITTED
#define IVS_DF_STIC_ROWS(...)
#else
#define IVS_DF_STIC_ROWS(...) __VA_ARGS__
#endif

/* In instance offset order. */
static const ivs_digest_field ivs_digest_fields[] = {
    IVS_DF("magic", magic, 4u, 1u, IVS_DIGEST_INSTANCE, IVS_DIGEST_KIND_MAGIC, IVS_SNAP_BOUND),
    IVS_DF("profile", profile, 4u, 1u, IVS_DIGEST_INSTANCE, IVS_DIGEST_KIND_PROFILE, IVS_SNAP_BOUND),
    IVS_DF("phase", phase, 4u, 1u, IVS_DIGEST_INSTANCE, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
    IVS_DF("reserved", reserved, 4u, 1u, IVS_DIGEST_INSTANCE, IVS_DIGEST_KIND_PAD, IVS_SNAP_PAD),
    IVS_DF("time_ticks", time_ticks, 8u, 1u, IVS_DIGEST_INSTANCE, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
    IVS_DF("cpu.r", cpu.r, 2u, 8u, IVS_DIGEST_CPU, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
    IVS_DF("cpu.status", cpu.status, 1u, 1u, IVS_DIGEST_CPU, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
    IVS_DF("cpu.intff", cpu.intff, 1u, 1u, IVS_DIGEST_CPU, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
    IVS_DF("cpu.dbd", cpu.dbd, 1u, 1u, IVS_DIGEST_CPU, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
    IVS_DF("cpu.prev_interruptible", cpu.prev_interruptible, 1u, 1u, IVS_DIGEST_CPU, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
    IVS_DF("cpu.run_state", cpu.run_state, 1u, 1u, IVS_DIGEST_CPU, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
    IVS_DF("cpu.halt_pending", cpu.halt_pending, 1u, 1u, IVS_DIGEST_CPU, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
    IVS_DF("cpu.fault_reason", cpu.fault_reason, 1u, 1u, IVS_DIGEST_CPU, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
    IVS_DF("cpu.busak", cpu.busak, 1u, 1u, IVS_DIGEST_CPU, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
    IVS_DF("cpu.reserved", cpu.reserved, 1u, 8u, IVS_DIGEST_CPU, IVS_DIGEST_KIND_PAD, IVS_SNAP_PAD),
    IVS_DF("mem.profile", mem.profile, 4u, 1u, IVS_DIGEST_MEM, IVS_DIGEST_KIND_PROFILE, IVS_SNAP_BOUND),
    IVS_DF("mem.gate_open", mem.gate_open, 1u, 4u, IVS_DIGEST_MEM, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
    IVS_DF("mem.exec_loaded", mem.exec_loaded, 1u, 1u, IVS_DIGEST_IMAGES, IVS_DIGEST_KIND_UINT, IVS_SNAP_BOUND),
    IVS_DF("mem.grom_loaded", mem.grom_loaded, 1u, 1u, IVS_DIGEST_IMAGES, IVS_DIGEST_KIND_UINT, IVS_SNAP_BOUND),
    IVS_DF("mem.cart_count", mem.cart_count, 2u, 1u, IVS_DIGEST_IMAGES, IVS_DIGEST_KIND_UINT, IVS_SNAP_BOUND),
    IVS_DF("mem.cart_seg", mem.cart_seg, 2u, 2u * IVS_MEMSYS_CART_SEGMENTS, IVS_DIGEST_IMAGES, IVS_DIGEST_KIND_UINT, IVS_SNAP_BOUND),
    IVS_DF("mem.sysram", mem.sysram, 2u, IVS_MEMSYS_SYSRAM_WORDS, IVS_DIGEST_MEM, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
    IVS_DF("mem.scratchpad", mem.scratchpad, 2u, IVS_MEMSYS_SCRATCHPAD_WORDS, IVS_DIGEST_MEM, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
    IVS_DF("mem.gram", mem.gram, 2u, IVS_MEMSYS_GRAM_WORDS, IVS_DIGEST_MEM, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
    IVS_DF("mem.exec", mem.exec, 2u, IVS_MEMSYS_EXEC_WORDS, IVS_DIGEST_MEM, IVS_DIGEST_KIND_UINT, IVS_SNAP_IMAGE),
    IVS_DF("mem.grom", mem.grom, 2u, IVS_MEMSYS_GROM_WORDS, IVS_DIGEST_MEM, IVS_DIGEST_KIND_UINT, IVS_SNAP_IMAGE),
    IVS_DF("mem.cart", mem.cart, 2u, IVS_MEMSYS_CART_WORDS, IVS_DIGEST_MEM, IVS_DIGEST_KIND_UINT, IVS_SNAP_IMAGE),
    IVS_DF_PSG_ROWS(
        IVS_DF("mem.psg_reg", mem.psg_reg, 2u, IVS_MEMSYS_PSG_REGS, IVS_DIGEST_MEM, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
        IVS_DF("mem.port_pulldown", mem.port_pulldown, 1u, IVS_MEMSYS_PSG_PORTS, IVS_DIGEST_MEM,
               IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
        IVS_DF("mem.psg_reserved", mem.psg_reserved, 1u, 2u, IVS_DIGEST_MEM, IVS_DIGEST_KIND_PAD, IVS_SNAP_PAD),)
    /* Plan 06-05 (D-04, D-16): the STIC register file joins MEM beside psg_reg (instance offset order: it
     * follows psg_reserved and precedes the PSG state), the STIC device state joins INSTANCE after the
     * PSG state; every row sits before obs and slot[] (a fault that skips rows from slot on must not
     * hide them). The row_latch words are one u16 row group, count 240 (12 x 20). */
    IVS_DF_STIC_ROWS(
        IVS_DF("mem.stic_reg", mem.stic_reg, 2u, IVS_MEMSYS_STIC_REGS, IVS_DIGEST_MEM, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),)
    IVS_DF_PSG_ROWS(
        IVS_DF("psg.next_sample", psg.next_sample, 8u, 1u, IVS_DIGEST_INSTANCE, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
        IVS_DF("psg.tone_counter", psg.tone_counter, 4u, 3u, IVS_DIGEST_INSTANCE, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
        IVS_DF("psg.tone_out", psg.tone_out, 4u, 3u, IVS_DIGEST_INSTANCE, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
        IVS_DF("psg.noise_counter", psg.noise_counter, 4u, 1u, IVS_DIGEST_INSTANCE, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
        IVS_DF("psg.noise_lfsr", psg.noise_lfsr, 4u, 1u, IVS_DIGEST_INSTANCE, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
        IVS_DF("psg.env_counter", psg.env_counter, 4u, 1u, IVS_DIGEST_INSTANCE, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
        IVS_DF("psg.env_level", psg.env_level, 4u, 1u, IVS_DIGEST_INSTANCE, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
        IVS_DF("psg.env_dir", psg.env_dir, 4u, 1u, IVS_DIGEST_INSTANCE, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
        IVS_DF("psg.env_held", psg.env_held, 4u, 1u, IVS_DIGEST_INSTANCE, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
        IVS_DF("psg.env_cycles", psg.env_cycles, 4u, 1u, IVS_DIGEST_INSTANCE, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
        IVS_DF("psg.reserved", psg.reserved, 4u, 3u, IVS_DIGEST_INSTANCE, IVS_DIGEST_KIND_PAD, IVS_SNAP_PAD),)
    IVS_DF_STIC_ROWS(
        IVS_DF("stic.frame_index", stic.frame_index, 8u, 1u, IVS_DIGEST_INSTANCE, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
        IVS_DF("stic.event_index", stic.event_index, 4u, 1u, IVS_DIGEST_INSTANCE, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
        IVS_DF("stic.display_latch", stic.display_latch, 4u, 1u, IVS_DIGEST_INSTANCE, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
        IVS_DF("stic.windows_active", stic.windows_active, 4u, 1u, IVS_DIGEST_INSTANCE, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
        IVS_DF("stic.mode", stic.mode, 4u, 1u, IVS_DIGEST_INSTANCE, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
        IVS_DF("stic.cs_ptr", stic.cs_ptr, 4u, 1u, IVS_DIGEST_INSTANCE, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
        IVS_DF("stic.blocked_reads", stic.blocked_reads, 4u, 1u, IVS_DIGEST_INSTANCE, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
        IVS_DF("stic.blocked_writes", stic.blocked_writes, 4u, 1u, IVS_DIGEST_INSTANCE, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
        IVS_DF("stic.late_grants", stic.late_grants, 4u, 1u, IVS_DIGEST_INSTANCE, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
        IVS_DF("stic.grants_in_frame", stic.grants_in_frame, 4u, 1u, IVS_DIGEST_INSTANCE, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
        IVS_DF("stic.irq_accepted", stic.irq_accepted, 4u, 1u, IVS_DIGEST_INSTANCE, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
        IVS_DF("stic.row_latch", stic.row_latch, 2u, IVS_STIC_LATCH_ROWS * IVS_STIC_ROW_WORDS, IVS_DIGEST_INSTANCE,
               IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),)
    IVS_DF("obs.video.chain", obs.video.chain, 1u, 32u, IVS_DF_VIDEO_DOMAIN, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
    IVS_DF("obs.video.count", obs.video.count, 8u, 1u, IVS_DF_VIDEO_DOMAIN, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
    IVS_DF("obs.audio.chain", obs.audio.chain, 1u, 32u, IVS_DIGEST_AUDIO, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
    IVS_DF("obs.audio.count", obs.audio.count, 8u, 1u, IVS_DIGEST_AUDIO, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
    IVS_DF("obs.audio.emitted", obs.audio.emitted, 8u, 1u, IVS_DIGEST_AUDIO, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
    IVS_DF("obs.audio.prev_levels", obs.audio.prev_levels, 4u, 1u, IVS_DIGEST_AUDIO, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
    IVS_DF("obs.audio.reserved", obs.audio.reserved, 4u, 1u, IVS_DIGEST_AUDIO, IVS_DIGEST_KIND_PAD, IVS_SNAP_PAD),
    IVS_DF("obs.input.words", obs.input.words, 4u, 4u, IVS_DIGEST_INPUT, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
    IVS_DF("obs.input.count", obs.input.count, 8u, 1u, IVS_DIGEST_INPUT, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
    IVS_DF("obs.input.floor_tick", obs.input.floor_tick, 8u, 1u, IVS_DIGEST_INPUT, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
    IVS_DF("obs.input.chain", obs.input.chain, 1u, 32u, IVS_DIGEST_INPUT, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
    IVS_DF("obs.psglog.chain", obs.psglog.chain, 1u, 32u, IVS_DIGEST_PSGLOG, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
    IVS_DF("obs.psglog.count", obs.psglog.count, 8u, 1u, IVS_DIGEST_PSGLOG, IVS_DIGEST_KIND_UINT, IVS_SNAP_STATE),
    IVS_DF_SLOT(0, "exec"),
    IVS_DF_SLOT(1, "grom"),
    IVS_DF_SLOT(2, "cartridge"),
};

#define IVS_DIGEST_FIELD_COUNT (sizeof ivs_digest_fields / sizeof ivs_digest_fields[0])

size_t ivs_machine_digest_field_count(void)
{
  return IVS_DIGEST_FIELD_COUNT;
}

const ivs_digest_field *ivs_machine_digest_field(size_t i)
{
  if (i >= IVS_DIGEST_FIELD_COUNT) {
    return NULL;
  }
  return &ivs_digest_fields[i];
}

/* The sink: a stage buffer flushed to the hash (hash != 0) and to a caller buffer (buf). */
#define IVS_DSINK_STAGE 256u

typedef struct ivs_dsink {
  ivs_sha256 sha;
  uint8_t *buf;
  size_t cap;
  size_t flushed; /* bytes flushed so far */
  uint32_t used;  /* bytes in stage */
  uint8_t hash;
  uint8_t state_only; /* 1: the walk skips every row whose class is not STATE (ivs_machine_state_preimage only) */
  uint8_t stage[IVS_DSINK_STAGE];
} ivs_dsink;

static void ivs_dsink_flush(ivs_dsink *k)
{
  if (k->hash != 0u) {
    ivs_sha256_update(&k->sha, k->stage, k->used);
  }
  if (k->buf != NULL && k->flushed < k->cap) {
    size_t n = k->cap - k->flushed;
    if (n > k->used) {
      n = k->used;
    }
    memcpy(k->buf + k->flushed, k->stage, n);
  }
  k->flushed += k->used;
  k->used = 0u;
}

static void ivs_dsink_byte(ivs_dsink *k, uint8_t b)
{
  if (k->used == IVS_DSINK_STAGE) {
    ivs_dsink_flush(k);
  }
  k->stage[k->used] = b;
  k->used++;
}

/* v as width bytes, most significant first (D-35). */
static void ivs_dsink_uint(ivs_dsink *k, uint64_t v, uint32_t width)
{
  uint32_t i;
  uint32_t sh;
  for (i = 0u; i < width; i++) {
    sh = 8u * (width - 1u - i);
#ifdef IVS_FAULT_DIGEST_LITTLE_ENDIAN
    sh = 8u * i;
#endif
    ivs_dsink_byte(k, (uint8_t)(v >> sh));
  }
}

static void ivs_dsink_bytes(ivs_dsink *k, const uint8_t *p, size_t n)
{
  size_t i;
  for (i = 0; i < n; i++) {
    ivs_dsink_byte(k, p[i]);
  }
}

/* Element e of a UINT row, read natively (memcpy of one scalar, alias-safe). */
static uint64_t ivs_digest_elem(const uint8_t *p, uint32_t width)
{
  uint8_t u8v;
  uint16_t u16v;
  uint32_t u32v;
  uint64_t u64v;
  switch (width) {
  case 1u:
    memcpy(&u8v, p, 1u);
    return u8v;
  case 2u:
    memcpy(&u16v, p, 2u);
    return u16v;
  case 4u:
    memcpy(&u32v, p, 4u);
    return u32v;
  default:
    memcpy(&u64v, p, 8u);
    return u64v;
  }
}

static void ivs_digest_profile(ivs_dsink *k, uint32_t index)
{
  const ivs_profile_desc *d = ivs_profile_get(index);
  uint32_t len = 0u;
  if (d == NULL || ivs_machine_profile_id_length(d->id, &len) != IVS_OK) {
    ivs_dsink_uint(k, 0xFFFFFFFFu, 4u);
    ivs_dsink_uint(k, index, 4u);
    return;
  }
  ivs_dsink_uint(k, len, 4u);
  ivs_dsink_bytes(k, (const uint8_t *)d->id, len);
}

/* 1 for a domain with rows: 1..4 and 16..19. */
static uint32_t ivs_digest_domain_known(uint32_t domain)
{
  if (domain >= IVS_DIGEST_CPU && domain <= IVS_DIGEST_INSTANCE) {
    return 1u;
  }
  return (domain >= IVS_DIGEST_VIDEO && domain <= IVS_DIGEST_PSGLOG) ? 1u : 0u;
}

/* The preimage of one domain (1..4 or 16..19) into k. */
static void ivs_digest_domain(const struct ivs_machine *m, uint32_t domain, ivs_dsink *k)
{
  const uint8_t *base = (const uint8_t *)m;
  size_t r;
  static const uint8_t tag[4] = {0x49u, 0x56u, 0x53u, 0x44u}; /* "IVSD" */
  ivs_dsink_bytes(k, tag, sizeof tag);
  ivs_dsink_uint(k, domain, 1u);
  ivs_dsink_uint(k, IVS_DIGEST_DOMAIN_VERSION, 2u);
  for (r = 0; r < IVS_DIGEST_FIELD_COUNT; r++) {
    const ivs_digest_field *f = &ivs_digest_fields[r];
    uint32_t e;
    uint16_t cls;
    if (f->domain != domain) {
      continue;
    }
#ifdef IVS_FAULT_SNAPSHOT_PAD_SERIALIZED
    /* Named fault SNAPSHOT_PAD_SERIALIZED (plan 08-11): the snapshot walk also writes the bytes of every PAD row, in table position,
     * so a section grows by its reserved words and the sizes derived on paper no longer hold. */
    if (k->state_only != 0u && f->kind == IVS_DIGEST_KIND_PAD) ivs_dsink_bytes(k, base + f->offset, (size_t)f->width * f->count);
#endif
    cls = f->snap;
#ifdef IVS_FAULT_SNAPSHOT_IMAGE_BYTES_EMBEDDED
    /* Named fault SNAPSHOT_IMAGE_BYTES_EMBEDDED (plan 08-11): the state-only filter also admits the IMAGE rows, so the snapshot walk
     * serializes the three image arrays (rights-bearing bytes of whatever was loaded) like any STATE row. */
    if (cls == IVS_SNAP_IMAGE) cls = IVS_SNAP_STATE;
#endif
    if (k->state_only != 0u && cls != IVS_SNAP_STATE) {
      continue; /* the snapshot walk: IMAGE, BOUND and PAD rows are never serialized */
    }
#ifdef IVS_FAULT_SNAPSHOT_STIC_ROWS_OMITTED
    /* Named fault SNAPSHOT_STIC_ROWS_OMITTED (plan 08-14): the state-only walk skips the STIC rows (the register file and the STIC device
     * state), as DIGEST_STIC_ROWS_OMITTED models for the digests, so the sections of a snapshot lack them and nothing is left to restore the
     * display state from. */
    if (k->state_only != 0u && (f->offset == (uint32_t)offsetof(struct ivs_machine, mem.stic_reg) ||
                                (f->offset >= (uint32_t)offsetof(struct ivs_machine, stic) && f->offset < (uint32_t)offsetof(struct ivs_machine, obs)))) continue;
#endif
#ifdef IVS_FAULT_DIGEST_SKIPS_RAM
    if (f->offset == (uint32_t)offsetof(struct ivs_machine, mem.sysram)) continue;
#endif
#ifdef IVS_FAULT_DIGEST_SKIPS_IMAGE_TABLE
    if (f->offset >= (uint32_t)offsetof(struct ivs_machine, slot)) continue;
#endif
#ifdef IVS_FAULT_DIGEST_INCLUDES_PADDING
    if (f->kind == IVS_DIGEST_KIND_PAD) ivs_dsink_bytes(k, base + f->offset, (size_t)f->width * f->count);
#endif
    if (f->kind == IVS_DIGEST_KIND_PROFILE) {
      ivs_digest_profile(k, (uint32_t)ivs_digest_elem(base + f->offset, 4u));
      continue;
    }
    if (f->kind != IVS_DIGEST_KIND_UINT) {
      continue; /* MAGIC and PAD are never serialized */
    }
    if (f->count > 1u) {
      ivs_dsink_uint(k, f->count, 4u);
    }
    for (e = 0u; e < f->count; e++) {
      ivs_dsink_uint(k, ivs_digest_elem(base + f->offset + (size_t)e * f->width, f->width), f->width);
    }
  }
}

static void ivs_dsink_init(ivs_dsink *k, uint8_t hash, uint8_t *buf, size_t cap)
{
  memset(k, 0, sizeof *k);
  k->hash = hash;
  k->buf = buf;
  k->cap = cap;
  ivs_sha256_init(&k->sha);
}

size_t ivs_machine_digest_preimage(const struct ivs_machine *m, uint32_t domain, uint8_t *buf, size_t cap)
{
  ivs_dsink k;
  if (m == NULL || ivs_digest_domain_known(domain) == 0u) {
    return 0u;
  }
  ivs_dsink_init(&k, 0u, buf, buf == NULL ? 0u : cap);
  ivs_digest_domain(m, domain, &k);
  ivs_dsink_flush(&k);
  return k.flushed;
}

size_t ivs_machine_state_preimage(const struct ivs_machine *m, uint32_t domain, uint8_t *buf, size_t cap)
{
  ivs_dsink k;
  if (m == NULL || ivs_digest_domain_known(domain) == 0u) {
    return 0u;
  }
  ivs_dsink_init(&k, 0u, buf, buf == NULL ? 0u : cap);
  k.state_only = 1u;
  ivs_digest_domain(m, domain, &k);
  ivs_dsink_flush(&k);
  return k.flushed;
}

static void ivs_digest_domain_sha(const struct ivs_machine *m, uint32_t domain, uint8_t out[32])
{
  ivs_dsink k;
  ivs_dsink_init(&k, 1u, NULL, 0u);
  ivs_digest_domain(m, domain, &k);
  ivs_dsink_flush(&k);
  ivs_sha256_final(&k.sha, out);
}

ivs_status ivs_machine_state_digest(const ivs_machine *m, uint32_t domain, uint8_t out_sha256[32])
{
  static const uint8_t tag[8] = {0x49u, 0x56u, 0x53u, 0x53u, 0x54u, 0x41u, 0x54u, 0x45u}; /* "IVSSTATE" */
  const struct ivs_machine *im;
  uint8_t d[4][32];
  ivs_dsink k;
  uint32_t i;
  uint8_t with_id = 1u;
  uint32_t comp_version = IVS_DIGEST_COMPOSITE_VERSION;
#ifdef IVS_FAULT_DIGEST_COMPOSITE_VERSION_STALE
  comp_version = 3u; /* the composite keeps the previous version although stic.irq_accepted joined domain 4 */
#endif
  if (out_sha256 == NULL || (domain != IVS_DIGEST_COMPOSITE && ivs_digest_domain_known(domain) == 0u)) {
    return IVS_E_BAD_ARG;
  }
#ifdef IVS_FAULT_OUT_OVERLAP_BEFORE_HANDLE
  /* the overlap is tested against the unvalidated handle: a NULL handle "overlaps" every low address */
  if (ivs_machine_out_overlaps(out_sha256, 32u, m, sizeof(struct ivs_machine)) != 0u) {
    return IVS_E_BAD_ARG;
  }
#endif
  im = ivs_machine_from_handle(m);
  if (im == NULL) {
    return IVS_E_BAD_HANDLE;
  }
  /* Only a valid instance has bytes to overlap (A-08 a): see ivs_machine_info. */
  if (ivs_machine_out_overlaps(out_sha256, 32u, im, sizeof *im) != 0u) {
    return IVS_E_BAD_ARG;
  }
  if (domain != IVS_DIGEST_COMPOSITE) {
    ivs_digest_domain_sha(im, domain, out_sha256);
    return IVS_OK;
  }
#ifdef IVS_FAULT_DOMAIN_ID_DROPPED
  with_id = 0u;
#endif
  /* Composite version 3 (plan 06-05, D-16; framing unchanged since version 2): domains 1..4 only, never the observation domains
   * 16..19 (D-10, A-03). */
  for (i = 0u; i < 4u; i++) {
    ivs_digest_domain_sha(im, i + 1u, d[i]);
  }
  ivs_dsink_init(&k, 1u, NULL, 0u);
  ivs_dsink_bytes(&k, tag, sizeof tag);
  ivs_dsink_uint(&k, comp_version, 2u);
  for (i = 0u; i < 4u; i++) {
    if (with_id != 0u) {
      ivs_dsink_uint(&k, i + 1u, 1u);
    }
    ivs_dsink_bytes(&k, d[i], 32u);
  }
  ivs_dsink_flush(&k);
  ivs_sha256_final(&k.sha, out_sha256);
  return IVS_OK;
}
