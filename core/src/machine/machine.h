/* SPDX-License-Identifier: MIT */
/* Machine instance (D-01, D-02, D-08, D-35, plan 03-09): internal layout and seams. Not
 * installed and not an ABI: it lives in core/src, which only the core and the tests
 * (ivs_core_internal) see. The public handle type ivs_machine (ivs/ivs_machine.h) is this struct.
 *
 * One flat struct with no pointers: magic, profile index, run phase, a reserved word, machine
 * time, the embedded 32-byte CPU state, the memory system (gates, loaded flags, the committed
 * cartridge segment table, every backing array at the profile's worst-case capacity, the PSG
 * registers and port pull-down masks and the STIC register file), the PSG device state (plan 05-03,
 * D-16), the STIC device state (plan 06-05, D-04, D-16, A-05), the observation rows (plan 04-05,
 * D-10: the video, audio and input digest domains 16..18; plan 05-03, D-18: the PSG write log,
 * domain 19) and one record per image slot. Every field is fixed width; the only bytes that are
 * not fields are the reserved words and pads (the instance's, the CPU's, the memory system's, the
 * PSG state's, the STIC state's and the audio row's), and all of them stay zero. The instance
 * holds no last-error or timestamp (D-08); the observation counts are machine state of their
 * domains.
 *
 * Layout derivation (bytes; offsets from the start of the instance; derived on paper before the
 * code, plan 06-05, A-05):
 *   header   24   magic, profile, phase, reserved (4 each) and time_ticks (8)         0 ..    24
 *   cpu      32                                                                      24 ..    56
 *   mem  113,392  Phase 5: 113,264; plus stic_reg[64] u16 (128), words $0000..$003F  56 .. 113,448
 *   psg       72  ivs_psg_state: next_sample u64 (8), 13 u32 state words (52) and
 *                 reserved[3] u32 (12)                                          113,448 .. 113,520
 *   stic     528  ivs_stic_state (stic/stic.h): frame_index u64 at 0, u32 members at 8, 12, 16, 20,
 *                 24, 28, 32, 36, 40 and reserved0 at 44, row_latch[12][20] u16 (480) at 48;
 *                 12 rows, not 13: window 12 fetches nothing (A-05)              113,520 .. 114,048
 *   obs      200  video 40 (chain 32, count 8), audio 56 (chain 32, count 8,
 *                 emitted 8, prev_levels 4, reserved 4), input 64, psglog 40
 *                 (chain 32, count 8)                                             114,048 .. 114,248
 *   slots    168  3 x 56                                                         114,248 .. 114,416
 * Total 114,416, a multiple of 16 (7,151 x 16), so there is no tail padding. mem ends at
 * 56 + 113,392 = 113,448 (0 mod 8), the PSG state ends at 113,520 (0 mod 8, the u64 of the STIC
 * state starts there), the STIC state ends at 114,048 (0 mod 8) and obs (8-aligned) follows with no
 * hole. The previous layout (Phase 5) was 113,760; Phase 4 was 113,600; Phase 3 (no obs) was 113,456
 * with 4 bytes of tail padding. */
#ifndef IVS_MACHINE_INTERNAL_H
#define IVS_MACHINE_INTERNAL_H

#include <stddef.h>
#include <stdint.h>

#include "content/ivsc.h"
#include "cpu/cp1610.h"
#include "ivs/ivs_machine.h"
#include "ivs/ivs_run.h"
#include "ivs/ivs_state.h"
#include "memmap/memsys.h"
#include "psg/psg.h"
#include "stic/stic.h"

#define IVS_MACHINE_MAGIC 0x4956534Du /* "IVSM" */
#define IVS_MACHINE_ALIGN 16u
#define IVS_MACHINE_BYTES 114416u

/* IVS_INFO_V1_SIZE, the smallest struct_size info accepts, is public (ivs/ivs_machine.h, plan
 * 05-02): the installed consumer pins it from the installed headers. */

/* One image slot (kind fixed at create: slot i holds kind i + 1). */
typedef struct ivs_machine_slot {
  uint32_t kind;
  uint32_t loaded; /* 0 or 1 */
  uint32_t length_bytes;
  uint32_t length_units;
  uint32_t unit_bits;
  uint32_t base_addr;
  uint8_t sha256[32];
} ivs_machine_slot;

/* Observation rows (plan 04-05, D-10, A-03; plan 05-03, D-18): a chain[32] and a u64 record count
 * for VIDEO (digest domain 16) and PSGLOG (19); AUDIO (17) adds the emitted-sample count and the
 * levels of the last emitted sample (the chain is over level-change records, plan 05-06); INPUT
 * (18) holds the controller words in force, the applied event count, the input floor tick and
 * the input chain (plan 04-11, D-15). Every row is zero at create and after a reset except the
 * INPUT chain, which then holds its start value h0 (ivs_input_init). Domain version 1; not part
 * of the composite, which is version 3 over domains 1..4. */
typedef struct ivs_machine_obs_av {
  uint8_t chain[32];
  uint64_t count;
} ivs_machine_obs_av;

/* Plan 06-09 (D-16): the VIDEO row is the STIC module's row type (stic/stic.h, the same 40 bytes): the per-frame chain, h0 = SHA-256
 * of the 16 ASCII bytes IVS-VIDEO-LOG-V1 after create and after every power-on reset (ivs_video_chain_init). */
_Static_assert(sizeof(ivs_stic_video_row) == sizeof(ivs_machine_obs_av), "the VIDEO row and the machine row are the same 40 bytes");

/* The AUDIO row is the PSG module's observation struct (psg/psg.h, plan 05-06): the chain over the
 * level-change records, the emitted count and the previous sample's levels. */
typedef ivs_psg_obs ivs_machine_obs_audio;

/* The PSGLOG row is the PSG module's log row (psg/psg.h, plan 05-08): chain[32] and the record count, the
 * same 40 bytes as the VIDEO row. */
typedef ivs_psg_logrow ivs_machine_obs_psglog;

typedef struct ivs_machine_obs_input {
  uint32_t words[4];
  uint64_t count;
  uint64_t floor_tick;
  uint8_t chain[32];
} ivs_machine_obs_input;

typedef struct ivs_machine_obs {
  ivs_stic_video_row video;
  ivs_machine_obs_audio audio;
  ivs_machine_obs_input input;
  ivs_machine_obs_psglog psglog;
} ivs_machine_obs;

struct ivs_machine {
  _Alignas(16) uint32_t magic; /* IVS_MACHINE_MAGIC while valid; 0 after destroy */
  uint32_t profile;            /* registry index */
  uint32_t phase;              /* IVS_PHASE_* */
  uint32_t reserved;           /* 0 */
  uint64_t time_ticks;         /* machine time in master ticks */
  ivs_cp1610 cpu;
  ivs_memsys mem;
  ivs_psg_state psg;   /* before obs and slot[] (plan 05-03, D-16): O(1) PSG device state */
  ivs_stic_state stic; /* before obs and slot[] (plan 06-05, D-04, D-16): O(1) STIC device state, 528 bytes */
  ivs_machine_obs obs; /* before slot[]: IVS_FAULT_DIGEST_SKIPS_IMAGE_TABLE skips rows from slot on */
  ivs_machine_slot slot[IVS_SLOT_COUNT];
};

_Static_assert(sizeof(ivs_machine_slot) == 56u, "ivs_machine_slot must be 56 bytes");
_Static_assert(sizeof(ivs_machine_obs_audio) == 56u, "ivs_machine_obs_audio must be 56 bytes");
_Static_assert(sizeof(ivs_stic_state) == 528u, "ivs_stic_state must be 528 bytes");
_Static_assert(sizeof(ivs_machine_obs) == 200u, "ivs_machine_obs must be 200 bytes");
_Static_assert(offsetof(struct ivs_machine, mem) == 56u, "mem starts at 56");
_Static_assert(IVS_MEMSYS_STIC_REGS == IVS_STIC_REG_COUNT, "the STIC register file of the memory system covers the 64 registers");
_Static_assert(offsetof(struct ivs_machine, psg) == 113448u, "psg state starts at 113,448 (mem ends there)");
_Static_assert(offsetof(struct ivs_machine, stic) == 113520u, "stic state follows the 72-byte PSG state, 0 mod 8");
_Static_assert(offsetof(struct ivs_machine, obs) == 114048u, "obs follows the 528-byte STIC state with no hole");
_Static_assert(offsetof(struct ivs_machine, slot) == 114248u, "slot[] follows the 200-byte obs rows with no hole");
_Static_assert(_Alignof(struct ivs_machine) == IVS_MACHINE_ALIGN, "instance alignment is 16");
_Static_assert(sizeof(struct ivs_machine) == IVS_MACHINE_BYTES,
               "instance size changed: review the digest field table (machine_digest.c)");

/* ---- canonical state digest (D-35, machine_digest.c) ----
 * One field table covers every instance byte exactly once. A UINT row is count elements of width
 * bytes (1, 2, 4 or 8), each read natively and written big-endian by shifts; a row with count > 1
 * is preceded by its u32 count. A PROFILE row is a u32 registry index written as the profile id:
 * u32 length then the ASCII bytes (an index outside the registry writes u32 0xFFFFFFFF then the
 * index). MAGIC and PAD rows (the magic, the reserved word, the CPU's reserved bytes and the
 * observation pad word) are declared but never serialized; their domain names the neighbour they
 * sit with. Domain preimage: "IVSD" || u8 domain || u16 IVS_DIGEST_DOMAIN_VERSION || the domain's
 * rows in table order. Composite: "IVSSTATE" || u16 IVS_DIGEST_COMPOSITE_VERSION || for domains
 * 1..4: u8 domain || its 32-byte SHA-256. Domains 16..19 (VIDEO, AUDIO, INPUT, PSGLOG) have their
 * own digests and are not in the composite (D-10, D-18). Composite version 4 (discrepancy C91): the STIC word
 * stic.irq_accepted joined domain 4 as a STATE row. Version 3 (plan 06-05,
 * deliberate, D-16): the STIC register file (MEM) and the STIC device state (INSTANCE) joined
 * domains 2 and 4, so guest-visible STIC state can never differ with equal composites; the framing
 * is unchanged, the row content changed and the version is in the preimage. Version 2 (plan 05-03,
 * D-18) added the PSG registers and pull-downs (MEM) and the PSG device state (INSTANCE); version 1
 * was the Phase 4 framing over the same four domains. */
#define IVS_DIGEST_KIND_UINT 1u
#define IVS_DIGEST_KIND_PROFILE 2u
#define IVS_DIGEST_KIND_MAGIC 3u
#define IVS_DIGEST_KIND_PAD 4u
#define IVS_DIGEST_DOMAIN_VERSION 1u
#define IVS_DIGEST_COMPOSITE_VERSION 4u

/* Snapshot class of a row (plan 08-10, D-11, docs/formats/ivsn-v1.md "Classes"): the table is the single
 * serializer, so each row also says what a snapshot does with it. STATE: written into the section of its
 * domain by the snapshot and restored byte for byte. IMAGE: the read-only image arrays of a loaded system or
 * cartridge image, never serialized (rights), never written by a restore. BOUND: the identity of the instance
 * or of what is loaded into it (the magic, the registry index, the structure of the loaded images and the
 * three slot records), never serialized, checked against the live target and never written by a restore.
 * PAD: a reserved word, never serialized, zeroed by a restore. The digest ignores the class: every digest
 * byte is what it was before the column existed. The values are the member snap of ivs_digest_field. */
#define IVS_SNAP_STATE 1u
#define IVS_SNAP_IMAGE 2u
#define IVS_SNAP_BOUND 3u
#define IVS_SNAP_PAD 4u

typedef struct ivs_digest_field {
  const char *name;
  uint32_t offset; /* offsetof(struct ivs_machine, ...) */
  uint32_t width;  /* bytes per element */
  uint32_t count;  /* elements */
  uint8_t domain;  /* IVS_DIGEST_CPU..IVS_DIGEST_INSTANCE or IVS_DIGEST_VIDEO..IVS_DIGEST_PSGLOG */
  uint8_t kind;    /* IVS_DIGEST_KIND_* */
  uint16_t snap;   /* IVS_SNAP_*: the snapshot class (the former reserved member, plan 08-10; same size) */
} ivs_digest_field;
_Static_assert(sizeof(ivs_digest_field) == sizeof(const char *) + 16u, "snap took the place of the reserved member: the row struct did not grow");

/* The field table (coverage seam for the tests). */
size_t ivs_machine_digest_field_count(void);
const ivs_digest_field *ivs_machine_digest_field(size_t i);

/* Writes the preimage of domain 1..4 or 16..19 of m into buf (at most cap bytes; buf may be NULL when cap
 * is 0) and returns its full length; 0 for NULL m or another domain. No handle check: the tests
 * pass modified copies. */
size_t ivs_machine_digest_preimage(const struct ivs_machine *m, uint32_t domain, uint8_t *buf, size_t cap);

/* The same walk with the state-only filter set (plan 08-10, D-11): the "IVSD" frame of the domain and the rows
 * of class IVS_SNAP_STATE only, in table order, encoded exactly as the digest encodes them. These are the bytes
 * the section of that domain holds in a snapshot (plan 08-11). Same contract as ivs_machine_digest_preimage:
 * the full length, 0 for NULL m or an unknown domain, no handle check. Domain 3 (IMAGES) has no STATE row, so
 * its preimage is the frame alone. Never public: declared here and nowhere under core/include. */
size_t ivs_machine_state_preimage(const struct ivs_machine *m, uint32_t domain, uint8_t *buf, size_t cap);

/* Writes the public report of one slot record (shared by ivs_machine_info and the load report,
 * A-08 f). */
void ivs_machine_slot_report(const ivs_machine_slot *s, ivs_image_report *o);

/* Layer 2 span rule of a cartridge load (D-33, A-01, machine_load.c): the index of the first
 * segment of v (table order) that does not lie wholly inside the words [lo, hi], or
 * IVS_SEGMENT_NONE. A test seam as well: the registered profile's span ends at $FFFF, where the
 * parser's address-wrap check already refuses a segment that runs past it, so the span's upper
 * edge is tested here with a synthetic span. */
uint32_t ivs_machine_cart_span_check(uint32_t lo, uint32_t hi, const ivs_ivsc_view *v);

/* 1 when the n bytes at p overlap the inst_bytes bytes at inst (A-06, A-08 a). Differences of
 * uintptr_t values only, so nothing wraps whatever the pointers are; n or inst_bytes 0 is 0; a
 * span that runs past the top of the address space is 1 (review IN-02: it names no object).
 * Used for input spans (only within the kind's bound) and for every out parameter that points
 * into caller memory: an out struct or buffer that overlaps the instance storage is refused
 * BAD_ARG with nothing written, so a host cannot aim a report into its own instance. */
uint32_t ivs_machine_span_overlaps(const void *p, size_t n, const void *inst, size_t inst_bytes);

/* The out-parameter rule of create, info and state_digest (plan 03-11): 1 when the n bytes at out
 * overlap the inst_bytes bytes at inst (ivs_machine_span_overlaps), so the call refuses BAD_ARG
 * with nothing written. info, state_digest and the load report test it only against a validated
 * instance, after BAD_HANDLE (review WR-01): a NULL handle has no bytes to overlap. One function so the named fault OUT_OVERLAP_UNCHECKED (plan 03-12)
 * removes the rule from all three calls at once; the load report keeps its own check and fault
 * (REPORT_INSIDE_UNCHECKED). */
uint32_t ivs_machine_out_overlaps(const void *out, size_t n, const void *inst, size_t inst_bytes);

/* ---- machine-level bus wrapper (plan 05-04, A-01, machine_bus.c) ----
 * The CPU port of every unit the machine steps: ctx is an ivs_machine_bus_ctx built per unit in the
 * step seam (the run call steps through the seam). The wrapper delegates EVERY access to
 * ivs_memsys_bus on the instance's own memory system, which keeps the masked store of the PSG
 * region (ivs_psg_reg_store); for a write that reaches the PSG region it first catches the PSG up to
 * the write's tick and, after the store, appends the write-log record (plans 05-06 and 05-08, below).
 * The context carries the unit start tick (machine time before the step) and the master ticks per CPU
 * cycle of the profile, from which the wrapper stamps a write. ivs_memsys_bus itself answers wait 0
 * for every kind (U and g depend on it, A-03). The wrapper never touches the memory system without
 * going through ivs_memsys_bus. */
typedef struct ivs_machine_bus_ctx {
  struct ivs_machine *m;
  uint64_t unit_start_tick;
  const ivs_psg_params *psg;  /* the profile's PSG parameters (plan 05-06) */
  const ivs_stic_params *stic; /* the profile's STIC parameters (plan 06-06) */
  ivs_psg_sink *sink;         /* where the samples a write's catch-up makes go (plan 05-06) */
  uint32_t ticks_per_cpu_cycle;
  uint32_t reserved; /* 0 */
} ivs_machine_bus_ctx;
/* Plan 05-08 (D-13, A-01): the same stamp is the tick of the write's log record (ivs_psg_log_append into
 * m->obs.psglog and the log channel of sink), with source IVS_PSGLOG_SRC_CPU_WRITE for a WRITE access and
 * IVS_PSGLOG_SRC_CPU_DW for the interrupt-entry write. */

ivs_bus_reply ivs_machine_bus(void *ctx, const ivs_cp1610_access *a);

/* Plan 05-06 (A-01, A-02, D-16): the wrapper stamps a write that reaches the PSG region with
 * unit_start_tick + offset_cpu_cycles * ticks_per_cpu_cycle + psg.write_strobe_ticks and catches the
 * PSG up to the stamp (the samples go to sink) BEFORE the memory system stores the masked register;
 * the step seam catches it up to the unit's end (machine time after the unit) at every unit end. */

/* ---- internal step seam (D-05, D-20, plan 03-12, machine_run.c) ----
 * Steps one CPU unit of a POWERED instance through its memory system: the CPU configuration
 * comes from the profile registry (cpu.interrupt_accept_clears_intff,
 * bus.release_latency_cpu_cycles, bus.wait_limit_cpu_cycles), every line is inactive (no device
 * drives INTR, INTRM, BUSRQ or STPST in Phase 3), and the port's bus is ivs_machine_bus (plan
 * 05-04), which forwards to ivs_memsys_bus on the instance's own memory system, so the IAB of the reset entry answers the profile's reset.r7.
 * No access log is kept. Machine time advances by the unit's elapsed CPU cycles times the
 * profile's ticks_per_cpu_cycle. BAD_ARG: out NULL; BAD_HANDLE; BAD_STATE: the instance is OFF;
 * else the CPU step's status (a CPU refusal leaves time unchanged). *out is written only on
 * IVS_OK. Never public: it is declared here and nowhere under core/include; Phase 4's bounded
 * run API is built on it. */
ivs_status ivs_machine_step_unit_internal(ivs_machine *m, ivs_cp1610_result *out);

/* The same step with a caller sink (plan 05-06, A-02): every sample the unit's PSG catch-ups produce
 * (to each write's stamp, then to the unit's end) goes to sink; the run call passes the sink over the
 * caller's audio buffer or a counting sink, the public-seam form above uses a counting sink of its
 * own. The machine state after the unit does not depend on the sink. sink must not be NULL. */
ivs_status ivs_machine_step_unit_sink_internal(ivs_machine *m, ivs_cp1610_result *out, ivs_psg_sink *sink);

/* The same step that also records the unit's bus accesses (plan 05-08, D-13): trace is NULL (none) or an array
 * of at least IVS_CP1610_MAX_ACCESSES accesses that ivs_cp1610_step fills (result.n_accesses of them). The
 * machine state, the log and the samples do not depend on it; the public and default seams pass NULL. Lets a
 * test compare the write log with the CPU's own access trace. */
ivs_status ivs_machine_step_unit_trace_internal(ivs_machine *m, ivs_cp1610_result *out, ivs_psg_sink *sink,
                                                ivs_cp1610_access *trace, size_t trace_cap);

/* ---- internal run env seam (D-06, plan 04-10, machine_bound.c) ----
 * The output layout a run is checked against: per channel a format (IVS_OUTPUT_FORMAT_*) and the
 * bytes one frame needs, and the nominal frame length in master ticks. The capacity a run needs
 * per channel is bytes_per_frame * (max(target - now, 0) / nominal_frame_ticks + 1); a channel
 * with 0 bytes per frame needs nothing, and nominal_frame_ticks 0 with bytes above 0 can never be
 * met (BUFFER_TOO_SMALL). */
typedef struct ivs_run_env {
  uint32_t video_format;
  uint32_t video_bytes_per_frame;
  uint32_t audio_format;
  uint32_t audio_bytes_per_frame;
  uint64_t nominal_frame_ticks;
  /* Plan 05-02 (D-14, D-19): the write-log channel, appended. The log needs
   * psg_log_bytes_per_frame * (max(target - now, 0) / nominal_frame_ticks + 1) bytes like the
   * other two channels; 0 needs nothing (the NTSC profile publishes 16 x 2,152 = 34,432 from plan 05-08). The seam is an internal
   * plain struct without a struct_size: callers build it with memset, so the appended field is
   * 0 for a caller that does not know it. */
  uint32_t psg_log_bytes_per_frame;
  /* Plan 06-03 (D-15, A-10): the frame slots added to floor(D / F) + 1 in the video capacity rule
   * (it takes the former reserved_env word, so the struct stays 32 bytes); callers build the env
   * with memset, so a caller that does not know the field leaves it 0. */
  uint32_t video_slack_frames;
} ivs_run_env;
_Static_assert(sizeof(ivs_run_env) == 32u, "ivs_run_env is 32 bytes");

/* The real output layout of profile p (shared by ivs_machine_info and the public run call):
 * Phase 4 profiles produce nothing (formats NONE, 0 bytes per frame), and the nominal frame is
 * ticks_per_cpu_cycle * cpu_cycles_per_scanline * scanlines_per_frame (D-09). */
void ivs_machine_profile_env(const ivs_profile_desc *p, ivs_run_env *env);

/* ivs_machine_run against the layout env instead of the profile's (the public call passes the
 * profile's own, ivs_machine_profile_env). Same ladder, loop and report as ivs_machine_run
 * (ivs/ivs_run.h); env NULL is BAD_ARG (RUN_NULL_ARG) in the first stage. It lets the tests prove
 * the capacity contract with a synthetic layout while the real layout is zero-length. Never
 * public: it is declared here and nowhere under core/include. */
ivs_status ivs_machine_run_env_internal(ivs_machine *m, const ivs_run_request *req, ivs_run_report *rep,
                                        const ivs_run_env *env);

/* ---- input (D-12..D-15, plan 04-11, machine_input.c) ----
 * The INPUT row (obs.input): the controller words in force, the applied event count, the input
 * floor (start of the last begun unit + 1, set by the step seam when a unit begins) and the chain
 * h0 = SHA-256("IVS-INPUT-LOG-V1"), h(n+1) = SHA-256(h(n) || be64(at_tick) || be32(words[0..3])). */

/* Sets in to its create and reset state: words, count and floor 0, chain h0. */
void ivs_input_init(ivs_machine_obs_input *in);

/* The number of profiles the generated control-line table ivs_ctrl_lines covers (review WR-04): the
 * pull-down derivation indexes it by the instance's registry index, so the machine uses an index only
 * below this count (ivs_machine_profile_covered, machine.c). */
uint32_t ivs_input_profile_count(void);

/* Plan 08-11 (D-13): the 32-byte body digest of the controller line row of registry profile index (the SHA-256 of the table text
 * cmake/IvsCtrlTable.cmake writes for that profile, comments removed: no cite, tag or provenance text is in it), or NULL for an
 * index at or above the number of profiles the generated table holds. The pointer names constant data. */
const uint8_t *ivs_ctrl_table_digest(uint32_t profile_index);

/* The profile parameter digest of a snapshot (plan 08-11, D-13, docs/formats/ivsn-v1.md "Profile identity"): the SHA-256 over the
 * four ASCII bytes IVSP, a big-endian u16 version 1 and the four body digests in the order memory map, PSG, STIC, controller
 * (ivs_memmap_table_digest, ivs_psg_table_digest, ivs_stic_table_digest, ivs_ctrl_table_digest). IVS_OK, or IVS_E_BAD_ARG for a
 * NULL out or an index for which one of the four tables has no row (nothing is written then). No table is hashed at run time:
 * the four constants are generated, only the 134 bytes of the preimage are hashed here. It binds the numbers of the profile tables, never
 * the text of a cite. machine_snapshot.c. */
ivs_status ivs_snapshot_params_digest(uint32_t profile_index, uint8_t out[32]);

/* The schema text of the snapshot (plan 08-11, D-13, docs/formats/ivsn-v1.md "Schema digest"; machine_snapshot.c): the canonical
 * descriptor of the digest field table, built from the rows themselves. Line 0 is IVSSCHEMA followed by the schema version; line i
 * for 1 <= i <= the row count is row i - 1 as `<name> <width> <count> <domain> <kind> <class>` with decimal numbers, the kind as UINT,
 * PROFILE, MAGIC or PAD and the class as STATE, IMAGE_BEARING, BOUND or PAD, without a newline. ivs_snapshot_schema_line_count is the
 * row count plus one. ivs_snapshot_schema_line writes line i into buf (NUL terminated, at most cap - 1 characters) and returns its
 * length, 0 for a line past the last, a NULL buf or a cap of 0. ivs_snapshot_schema_digest is the SHA-256 of every line followed by a
 * newline, which is the exact byte text of data/state/schema.literal.txt; the writer puts it into the header of every snapshot and
 * the test of the suite state holds it to the hand-pinned digest of plan 08-09. */
size_t ivs_snapshot_schema_line_count(void);
size_t ivs_snapshot_schema_line(size_t i, char *buf, size_t cap);
void ivs_snapshot_schema_digest(uint8_t out[32]);

/* ---- the IVSN v1 layout (plan 08-12, D-13, docs/formats/ivsn-v1.md "Layout") ----
 * Moved here from machine_snapshot.c without changing a byte: the writer (machine_snapshot.c) and the reader
 * (machine_snapshot_read.c) are held to one set of numbers. The offsets are counted from the first byte of the container;
 * IVS_SNAP_SECTIONS is the section count, IVS_SNAP_ENTRY_BYTES the size of one section table entry, IVS_SNAP_SLOT_BYTES the size of
 * one image slot record. The header is IVS_SNAP_HEADER_BYTES long and the SHA-256 trailer IVS_SNAP_TRAILER_BYTES. The first bytes
 * (the magic, 0 to 7) are written and compared by the two files themselves. */
#define IVS_SNAP_SECTIONS 7u
#define IVS_SNAP_ENTRY_BYTES 44u
#define IVS_SNAP_SLOT_BYTES 40u
#define IVS_SNAP_OFF_FORMAT 8u
#define IVS_SNAP_OFF_FLAGS 10u
#define IVS_SNAP_OFF_TOTAL 12u
#define IVS_SNAP_OFF_SCHEMA 16u
#define IVS_SNAP_OFF_COUNT 20u
#define IVS_SNAP_OFF_SCHEMA_DIGEST 24u
#define IVS_SNAP_OFF_PROFILE_ID 56u
#define IVS_SNAP_OFF_PARAMS 120u
#define IVS_SNAP_OFF_SLOTS 152u
#define IVS_SNAP_OFF_COMPOSITE 272u
#define IVS_SNAP_OFF_TABLE 304u
#define IVS_SNAP_HEADER_BYTES 612u
#define IVS_SNAP_TRAILER_BYTES 32u
#define IVS_SNAP_FRAME_BYTES 7u /* the frame of a section: IVSD, the domain (1 byte) and the domain version (2 bytes); moved here by plan 08-13 */
_Static_assert(IVS_SNAP_OFF_SCHEMA_DIGEST + 32u == IVS_SNAP_OFF_PROFILE_ID, "the schema digest is 32 bytes");
_Static_assert(IVS_SNAP_OFF_PROFILE_ID + IVS_PROFILE_ID_MAX_BYTES == IVS_SNAP_OFF_PARAMS, "the profile id field is 64 bytes");
_Static_assert(IVS_SNAP_OFF_PARAMS + 32u == IVS_SNAP_OFF_SLOTS, "the parameter digest is 32 bytes");
_Static_assert(IVS_SNAP_OFF_SLOTS + IVS_SLOT_COUNT * IVS_SNAP_SLOT_BYTES == IVS_SNAP_OFF_COMPOSITE, "three slot records of 40 bytes");
_Static_assert(IVS_SNAP_OFF_COMPOSITE + 32u == IVS_SNAP_OFF_TABLE, "the composite digest is 32 bytes");
_Static_assert(IVS_SNAP_OFF_TABLE + IVS_SNAP_SECTIONS * IVS_SNAP_ENTRY_BYTES == IVS_SNAP_HEADER_BYTES, "seven section entries of 44 bytes");

/* The seven sections, in table order: the domains that hold STATE rows (1 CPU, 2 MEM, 4 INSTANCE, 16 VIDEO, 17 AUDIO, 18 INPUT, 19
 * PSGLOG). Domain 3 (IMAGES) holds none, so it has no section. Defined in machine_snapshot.c. */
extern const uint8_t ivs_snap_domain[IVS_SNAP_SECTIONS];

/* The length in bytes of section index (0 to IVS_SNAP_SECTIONS - 1) and the total of a container of this build, derived from the
 * digest field table alone, so no instance is needed: a section is the 7-byte frame plus, for each STATE row of its domain, the row's
 * width times its count plus 4 bytes of count when the count is above 1 (docs/formats/ivsn-v1.md "Size derivation"). 0 for an index
 * at or above IVS_SNAP_SECTIONS. The total is the header, the seven sections and the trailer. The counting pass of the writer
 * (ivs_machine_state_preimage with no buffer) gives the same numbers for any instance, and a test holds both to the literals. */
uint32_t ivs_snapshot_section_derived_length(uint32_t index);
uint64_t ivs_snapshot_derived_total(void);

/* ---- the IVSN v1 reader (plan 08-12, D-13, D-14, D-16; machine_snapshot_read.c) ----
 * What the reader knows about a container after one pass over it, with no pointer into the buffer: status and reason of the first
 * failing class of the check order (docs/formats/ivsn-v1.md "Check order", steps 2 to 5 and the id form of step 6), the byte offset
 * and section index of the defect, which header facts could be read before the refusal (known), and, after a success, every field
 * of the header and the section table. The reader never touches an instance. */
#define IVS_SNAP_KNOWN_FORMAT 1u /* format_version and flags were read (the supplied length is at least 12) */
#define IVS_SNAP_KNOWN_TOTAL 2u  /* total_bytes was read (at least 16) */
#define IVS_SNAP_KNOWN_SCHEMA 4u /* schema_version and section_count were read (at least 24) */

typedef struct ivs_snap_slot_view {
  uint32_t loaded;
  uint32_t length_bytes;
  uint8_t sha256[32];
} ivs_snap_slot_view;

typedef struct ivs_snap_section_view {
  uint32_t domain;
  uint32_t offset;
  uint32_t length;
  uint8_t digest[32];
} ivs_snap_section_view;

typedef struct ivs_snap_view {
  ivs_status status;      /* IVS_OK, or the status the refusal travels with */
  uint32_t reason;        /* 0, or an IVS_REASON_SNAP_ number */
  uint64_t byte_offset;   /* where the defect was seen (0 after a success) */
  uint32_t section_index; /* the table entry a defect concerns, else IVS_SEGMENT_NONE */
  uint32_t known;         /* IVS_SNAP_KNOWN_* */
  uint32_t format_version;
  uint32_t flags;
  uint32_t schema_version;
  uint32_t section_count;
  uint64_t total_bytes;
  uint32_t profile_id_length;                      /* after a success: the bytes before the first NUL */
  uint8_t profile_id[IVS_PROFILE_ID_MAX_BYTES];    /* after a success: the 64 bytes of the field */
  uint8_t params_sha256[32];
  uint8_t composite_sha256[32];
  ivs_snap_slot_view slot[IVS_SLOT_COUNT];
  ivs_snap_section_view section[IVS_SNAP_SECTIONS];
} ivs_snap_view;

/* Validates the len bytes at buf in the order of the specification up to and including the trailer and the form of the profile id:
 * the length bound (OVERSIZED before any byte is read), the smallest length, the magic, the format version, the flags, the schema
 * version and digest (UNSUPPORTED), the claimed total against the length and the derived size, the section count, the section table
 * (known domains, strictly ascending, zero bytes zero, adjacent, the last end 32 bytes before the total) and the SHA-256 trailer, then
 * the form of the profile id. The first failing class wins; every offset and length is compared with the supplied length before the
 * byte it names is read, and a length is a 64-bit value. v is always written (v->status is the result); buf may be NULL only for len 0
 * and the caller has decided the argument classes (ivs_snapshot_arg_reason) before. No instance, no allocation. */
ivs_status ivs_snapshot_read(const uint8_t *buf, uint64_t len, ivs_snap_view *v);

/* The argument classes of the calls that read a snapshot and fill a report: 0, or the reason of the first failing class, in the
 * order of the specification: IVS_REASON_SNAP_BUF_NULL for a NULL buf with a len above 0, IVS_REASON_SNAP_REPORT_OVERLAP for the
 * rep_bytes bytes at rep overlapping the buffer. A length above IVS_SNAPSHOT_MAX_BYTES names no bytes the reader will read, so the
 * overlap is judged over the first IVS_SNAPSHOT_MAX_BYTES bytes only. */
uint32_t ivs_snapshot_arg_reason(const uint8_t *buf, uint64_t len, const void *rep, size_t rep_bytes);

/* The two report writers shared by describe and restore (plan 08-13; machine_snapshot_read.c). A refusal writes only the members the
 * contract of ivs/ivs_state.h lists: the reason, the byte offset and the section index of the view and, for each header fact the
 * supplied length let the reader see, that fact (the view's known flags); every other member, struct_size included, keeps the caller's
 * value. A success writes the 360 bytes of the v1 report in full from an accepted view and keeps the tail of a larger caller struct. */
void ivs_snap_report_refusal(ivs_snapshot_report *rep, const ivs_snap_view *v);
void ivs_snap_report_success(ivs_snapshot_report *rep, const ivs_snap_view *v);

/* ---- the IVSN v1 restore (plan 08-13, D-14, D-15, D-41; machine_snapshot_restore.c) ----
 * The probe: the small part of the state a restore decodes into BEFORE it writes the first byte of the instance, so that the validators
 * and the derived invariants judge a snapshot with no write. It holds the device structs (CPU 32 bytes, PSG 72, STIC 528), the input
 * observation row and the few scalars, arrays and counters the invariants read (the clock, the phase, the gate flags, the PSG register
 * words, the port pull-downs, the video count, the emitted audio sample count and the previous audio levels): well under a kilobyte. A
 * member the invariants never read is not here. The padding rows of every struct are zero in a probe, as in any instance. */
typedef struct ivs_snap_probe {
  uint64_t time_ticks;
  uint32_t phase;
  ivs_cp1610 cpu;
  ivs_psg_state psg;
  ivs_stic_state stic;
  ivs_machine_obs_input input;
  uint16_t psg_reg[IVS_MEMSYS_PSG_REGS];
  uint8_t gate_open[4];
  uint8_t port_pulldown[IVS_MEMSYS_PSG_PORTS];
  uint64_t video_count;
  uint64_t audio_emitted;
  uint32_t audio_prev_levels;
} ivs_snap_probe;
_Static_assert(sizeof(ivs_snap_probe) <= 1024u, "the restore probe stays well under a kilobyte");

/* Fills p (every member, padding rows zero) from the live instance m, so that the one invariant function judges an instance and a decoded
 * snapshot alike. */
void ivs_snapshot_probe_from_instance(const struct ivs_machine *m, ivs_snap_probe *p);

/* The derived invariants INV-1 to INV-6 of docs/formats/ivsn-v1.md as one function of the probe and of the registry profile (the profile
 * parameters of the PSG, the STIC and the controllers): 0 when every invariant holds, else the number 1 to 6 of the first one that does
 * not, checked in the order INV-1 (the three device validators and the event cursor), INV-2 (the STIC timeline against machine time
 * and the gate flags), INV-3 (the PSG sample index, the audio row, the previous levels and the register masks), INV-4 (the controller
 * words, the pull-downs and the input floor), INV-5 (the phase and the clock range) and INV-6 (the video count against the frame
 * index). Restore judges INV-1 and INV-5 as range rules (reason 78) and INV-2, INV-3, INV-4 and INV-6 as derived rules (reason 79); the
 * same function judges a live instance in the test that proves each invariant true on every unit boundary of real programs. A
 * profile index that is not registered is invariant 1. */
uint32_t ivs_snapshot_invariants(const ivs_snap_probe *p, uint32_t profile_index);

/* 1 when the profile id of a view (profile_id_length bytes before the NUL, NUL padded to 64) is exactly the id of the descriptor d, 0 for
 * a different id, an id that is a prefix of the other and an id that is longer: the comparison of restore step 73, a pure function so
 * that a test can give it a synthetic descriptor (the registry holds one profile, so no second registered id exists to build). */
uint32_t ivs_snapshot_profile_id_matches(const ivs_snap_view *v, const ivs_profile_desc *d);

/* Derives the pull-down masks of the PSG ports (mem.port_pulldown) from the words in force and the
 * generated control table (plan 05-05, D-03, D-04): the OR of the line masks of every set bit, for
 * each port below the profile's input.controllers, 0 for the others. The one function that sets the
 * masks: an applied event calls it, and the refused-step take-back calls it after restoring the
 * words, so the invariant port_pulldown == derive(words) holds after every call. */
void ivs_input_rederive(struct ivs_machine *im);

/* The pure form of the derivation (plan 08-10, D-15): the two pull-down masks that the words words[0..3] give for the
 * registry profile profile_index, written to out[0] and out[1], with no read or write of any instance. ivs_input_rederive is
 * this function applied to the words in force and stored into the memory system, so a restore can derive the masks of a
 * decoded snapshot, compare them with the stored ones and refuse a snapshot whose masks differ before it writes anything.
 * A profile_index at or above ivs_input_profile_count() gives two zero masks (a live machine never holds one). */
void ivs_input_derive(uint32_t profile_index, const uint32_t words[4], uint8_t out[2]);

/* The per-event stages of the run ladder (D-05, D-14), after BUFFER_TOO_SMALL: IVS_REASON_NONE
 * with *st IVS_OK and *index IVS_INPUT_INDEX_NONE, or the reason with *st and the failing index.
 * BAD_ARG pass over the whole array first (at_tick at or above 2^63, below its predecessor, below
 * in->floor_tick, in that order per event), then the UNSUPPORTED pass (nonzero flags, nonzero
 * reserved word, a controller word with IVS_CTRL_RESERVED_MASK set, a nonzero word at an index at
 * or above controllers, the profile's input.controllers). Reads ev[0..count) only. */
uint32_t ivs_input_check(const ivs_machine_obs_input *in, const ivs_input_event *ev, uint32_t count,
                         uint32_t controllers, ivs_status *st, uint32_t *index);

/* Applies, in array order, every event ev[next..count) whose at_tick is at or below start (the
 * start tick of the unit about to begin): words in force, count + 1, chain. Returns the index of
 * the first event not applied. entry is machine time at the call's entry (used only by a named
 * fault). Cannot refuse: the run validated the whole array first. */
uint32_t ivs_input_apply_due(struct ivs_machine *im, const ivs_input_event *ev, uint32_t count, uint32_t next,
                             uint64_t start, uint64_t entry);

/* The instance behind a handle, or NULL for NULL, a wrong magic, or a stored profile index that
 * is outside the registry or differs from the memory system's (review WR-03): every call that
 * takes a handle refuses such an instance BAD_HANDLE, and nothing behind it indexes a profile
 * table with an unchecked index. */
const struct ivs_machine *ivs_machine_from_handle(const ivs_machine *m);
struct ivs_machine *ivs_machine_from_handle_mut(ivs_machine *m);

/* Length of a profile id (bytes before its NUL), bounded by IVS_PROFILE_ID_MAX_BYTES; BAD_ARG for
 * NULL or no NUL in the first 64 bytes. Hand-written bounded loop, no string functions (A-06). */
ivs_status ivs_machine_profile_id_length(const char *id, uint32_t *len);

/* Registry index of a profile id: BAD_ARG as above, UNKNOWN_PROFILE for a registry miss. */
ivs_status ivs_machine_profile_lookup(const char *id, uint32_t *index);

#endif
