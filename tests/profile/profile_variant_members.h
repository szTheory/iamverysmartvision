/* SPDX-License-Identifier: MIT */
/* The committed name-to-read mapping of the variant-profile probe (TOOL-11, plan 27-01's mechanism,
 * grown to the full 29 rows by plan 27-02, Pattern 4): one row per measurable field, so an `observed`
 * value is a compiled table read rather than a text search of the generated C. Include this header
 * AFTER `stic/stic_params.h`, `psg/psg_params.h`, `memmap/memsys.h` and AFTER the variant
 * `ivs_profiles.inc` (the four device-fill rows read that include's own `ivs_mm_devices`).
 *
 * Why the mapping is committed here and not derived: 8 of the 29 frozen predictions name a *symbolic
 * positional* member (`registry_row.intff`, `span_row.lo`, `*_record.fill`, `device_row.fill`,
 * `port_dir_row.output`) that appears nowhere literally in the generated C, and one of those
 * (`memmap.undriven_read`) names a member this tree does not have under that name. A grep for the
 * member name would report "absent" for all eight and turn a naming artefact into eight refusals
 * (27-RESEARCH Pitfall 2). Because each row's reader is a COMPILED expression, a member the table does
 * not carry is a compile error and never a runtime surprise.
 *
 * Row fields:
 *   field    the measurable field id, verbatim from the prediction's own `field` key (== its file stem)
 *   member   the prediction's `observable` label VERBATIM, leading dot included (`.video_mob_line_sample`)
 *   include  the generated include that carries the field (the probe compares that include's variant
 *            piece against its base piece -- but for the SEVEN rows naming `ivs_profiles.inc` that
 *            comparison is a CONSTANT 1, because those blocks encode a root-global region index that
 *            differs between any two profiles in one root. `live` for those seven is decided by the
 *            compiled `read` alone; 27-REVIEW H-1 measured it and `data/expected/profile-live.ids`
 *            states it per family. The include column's arithmetic still closes on 29)
 *   read     the compiled read of the member at a registry index; a reader whose accessor returns NULL
 *            sets ivs_pv_member_absent and returns 0, so the probe refuses the row by name
 *   render   the token shape the frozen `observable_expected` uses (see the render rule below)
 *
 * The rows are in sorted field-id order, so a reader can diff this table against
 * `data/profiles/predictions/` by eye. The include column's arithmetic closes on 29 and is written as
 * measured: 18 STIC-family + 6 `memmap.*` + `cpu.interrupt_accept_clears_intff` + 4 `psg.*` = 29, so
 * `ivs_profiles.inc` carries SEVEN rows (the six memmap fields and the interrupt member) and not
 * eight.
 *
 * The eight symbolic rows, each with the slot measured to move (27-RESEARCH Pitfall 2, reproduced):
 *   cpu.interrupt_accept_clears_intff  registry row token 9 -> ivs_profile_get(i)->interrupt_accept_clears_intff
 *   memmap.cart_span                   registry row token 5 -> ivs_profile_get(i)->cart_lo
 *   memmap.undriven_read               O2: `device_row.fill` denotes the registry row's undriven_fill
 *                                      (core/src/memmap/memsys.h:152 carries the field id as the
 *                                      trailing annotation on that slot), and it is NOT a device row
 *   memmap.device.{psg8,ram8,stic14,stub}  O1: the four `*_record.fill` labels denote
 *                                      `ivs_mm_devices[i][IVS_MEMSYS_DEVICE_*].fill`, read from this
 *                                      translation unit's own included table because `ivs_mm_devices`
 *                                      has no public accessor. O1's reversal: if the device table ever
 *                                      gains an accessor, these four rows move to it and nothing else
 *                                      changes; the labels stay as the predictions froze them (W19).
 *   psg.mixer.port_dir_bits            psg params positional slot 4 -> ivs_psg_params_get(i)->port_dir_output
 * The registry field order is frozen by core/src/memmap/memsys.h:148-175; the device row by the
 * typedef plan 27-01 moved into that header. No row resolves to an `ivs_*_body_digest` or an
 * `IVS_*_PROFILE_COUNT` macro: the falsifier already refuses those
 * (`profile-predictions-decorative`).
 *
 * The render rule (27-RESEARCH Pattern 5) is derived from the prediction's own token, because the
 * frozen expectations mix radices and widths: `$00FF` (hex, 4), `$00002` (hex, 5) and `bus_count=12`
 * (decimal). The token is split at `=`; a token body beginning with `$` renders the integer as
 * zero-padded UPPERCASE hex of the token's own digit count, anything else renders decimal. A single
 * global convention would make every hex-valued field a permanent `differ=1` -- a formatting artefact
 * dressed as a finding. The falsifier compares strings byte for byte
 * (tools/check/profile-predictions.cmake:492), so the printed token must be byte-equal, never merely
 * numerically equal. The probe self-checks the three render kinds on every run and prints
 * `render=<passed>/3`, so the rule fails loudly instead of turning eight hex fields into a permanent
 * `differ=1`. */
#ifndef IVS_PROFILE_VARIANT_MEMBERS_H
#define IVS_PROFILE_VARIANT_MEMBERS_H

#include <stdint.h>

#include "memmap/memsys.h"
#include "psg/psg_params.h"
#include "stic/stic_params.h"

/* The token shape of one `observable_expected` value: decimal, or zero-padded uppercase hex of the
 * token's own digit count (4 or 5 -- the two widths the frozen predictions use). */
typedef enum ivs_pv_render {
  IVS_PV_DECIMAL = 0,
  IVS_PV_HEX4 = 1,
  IVS_PV_HEX5 = 2
} ivs_pv_render;

typedef struct ivs_pv_member {
  const char *field;
  const char *member;
  const char *include;
  uint32_t (*read)(uint32_t index);
  ivs_pv_render render;
} ivs_pv_member;

/* Set to 1 by a reader whose accessor returned NULL for the index. The probe clears it before each
 * read and refuses the row as `profile-variant-member-absent: <field>/<member>` when it is set, so a
 * missing table row is a named refusal rather than a crash or a silent zero. */
static int ivs_pv_member_absent = 0;

/* One reader per row, each a compiled access into a designated member: a member the generated table
 * does not carry is a COMPILE error here, which is the whole point of committing the mapping. */
#define IVS_PV_STIC_READER(fn, member) \
  static uint32_t fn(uint32_t index) \
  { \
    const ivs_stic_params *p = ivs_stic_params_get(index); \
    if (p == NULL) { \
      ivs_pv_member_absent = 1; \
      return 0u; \
    } \
    return p->member; \
  }

#define IVS_PV_PSG_READER(fn, member) \
  static uint32_t fn(uint32_t index) \
  { \
    const ivs_psg_params *p = ivs_psg_params_get(index); \
    if (p == NULL) { \
      ivs_pv_member_absent = 1; \
      return 0u; \
    } \
    return p->member; \
  }

#define IVS_PV_REGISTRY_READER(fn, member) \
  static uint32_t fn(uint32_t index) \
  { \
    const ivs_profile_desc *p = ivs_profile_get(index); \
    if (p == NULL) { \
      ivs_pv_member_absent = 1; \
      return 0u; \
    } \
    return (uint32_t)p->member; \
  }

#define IVS_PV_DEVICE_READER(fn, kind) \
  static uint32_t fn(uint32_t index) \
  { \
    if (index >= (uint32_t)(sizeof ivs_mm_devices / sizeof ivs_mm_devices[0])) { \
      ivs_pv_member_absent = 1; \
      return 0u; \
    } \
    return (uint32_t)ivs_mm_devices[index][kind].fill; \
  }

/* 18 STIC-family rows: a literal designated member of the STIC parameter row, read through the
 * accessor the device code itself uses. */
IVS_PV_STIC_READER(ivs_pv_read_bus_line_sample_lag_cpu_cycles, line_sample_lag_cycles)
IVS_PV_STIC_READER(ivs_pv_read_stic_access_strobe_ticks, access_strobe_ticks)
IVS_PV_STIC_READER(ivs_pv_read_stic_bus_count, bus_count)
IVS_PV_STIC_READER(ivs_pv_read_stic_bus_fetch_offset_cpu_cycles, bus_fetch_offset_cycles)
IVS_PV_STIC_READER(ivs_pv_read_stic_bus_first_start_cpu_cycles, bus_first_start_cycles)
IVS_PV_STIC_READER(ivs_pv_read_stic_display_latch_cleared_each_frame, display_latch_cleared_each_frame)
IVS_PV_STIC_READER(ivs_pv_read_stic_frame_phase_ticks, frame_phase_ticks)
IVS_PV_STIC_READER(ivs_pv_read_stic_power_on, power_on_display_latch)
IVS_PV_STIC_READER(ivs_pv_read_video_border_ext_strip, video_border_ext_cols)
IVS_PV_STIC_READER(ivs_pv_read_video_border_follows_delay, video_border_follows_delay)
IVS_PV_STIC_READER(ivs_pv_read_video_collision_border_bit, video_collision_border_bit)
IVS_PV_STIC_READER(ivs_pv_read_video_collision_display_off, video_collision_display_off)
IVS_PV_STIC_READER(ivs_pv_read_video_collision_offscreen, video_collision_offscreen)
IVS_PV_STIC_READER(ivs_pv_read_video_collision_x0_interacts, video_collision_x0_interacts)
IVS_PV_STIC_READER(ivs_pv_read_video_delay_exposed_fill, video_delay_exposed_fill)
IVS_PV_STIC_READER(ivs_pv_read_video_delay_mob_in_exposed, video_delay_mob_in_exposed)
IVS_PV_STIC_READER(ivs_pv_read_video_mob_line_sample, video_mob_line_sample)
IVS_PV_STIC_READER(ivs_pv_read_video_mob_prio_hides, video_mob_prio_hides)

/* The one registry member of the seven `ivs_profiles.inc` rows that has a public accessor. */
IVS_PV_REGISTRY_READER(ivs_pv_read_cpu_interrupt_accept_clears_intff, interrupt_accept_clears_intff)
/* memmap.cart_span: registry row token 5 (core/src/memmap/memsys.h:151). */
IVS_PV_REGISTRY_READER(ivs_pv_read_memmap_cart_span, cart_lo)
/* memmap.undriven_read: O2 -- the registry row's undriven_fill (memsys.h:152), not a device row. */
IVS_PV_REGISTRY_READER(ivs_pv_read_memmap_undriven_read, undriven_fill)
/* The four device fills: O1's committed table read of this translation unit's own ivs_mm_devices. */
IVS_PV_DEVICE_READER(ivs_pv_read_memmap_device_psg8, IVS_MEMSYS_DEVICE_PSG8)
IVS_PV_DEVICE_READER(ivs_pv_read_memmap_device_ram8, IVS_MEMSYS_DEVICE_RAM8)
IVS_PV_DEVICE_READER(ivs_pv_read_memmap_device_stic14, IVS_MEMSYS_DEVICE_STIC14)
IVS_PV_DEVICE_READER(ivs_pv_read_memmap_device_stub, IVS_MEMSYS_DEVICE_STUB)

/* 4 psg rows: a literal designated member of the PSG parameter row. */
IVS_PV_PSG_READER(ivs_pv_read_psg_mixer_port_dir_bits, port_dir_output)
IVS_PV_PSG_READER(ivs_pv_read_psg_noise_lfsr, noise_seed)
IVS_PV_PSG_READER(ivs_pv_read_psg_period_zero_noise, period_zero_noise)
IVS_PV_PSG_READER(ivs_pv_read_psg_write_strobe_ticks, write_strobe_ticks)

static const ivs_pv_member ivs_pv_members[] = {
  {"bus.line_sample_lag_cpu_cycles", ".line_sample_lag_cycles", "ivs_stic_params.inc",
   ivs_pv_read_bus_line_sample_lag_cpu_cycles, IVS_PV_DECIMAL},
  {"cpu.interrupt_accept_clears_intff", "registry_row.intff", "ivs_profiles.inc",
   ivs_pv_read_cpu_interrupt_accept_clears_intff, IVS_PV_DECIMAL},
  {"memmap.cart_span", "span_row.lo", "ivs_profiles.inc",
   ivs_pv_read_memmap_cart_span, IVS_PV_HEX4},
  {"memmap.device.psg8", "psg8_record.fill", "ivs_profiles.inc",
   ivs_pv_read_memmap_device_psg8, IVS_PV_HEX4},
  {"memmap.device.ram8", "ram8_record.fill", "ivs_profiles.inc",
   ivs_pv_read_memmap_device_ram8, IVS_PV_HEX4},
  {"memmap.device.stic14", "stic14_record.fill", "ivs_profiles.inc",
   ivs_pv_read_memmap_device_stic14, IVS_PV_HEX4},
  {"memmap.device.stub", "stub_record.fill", "ivs_profiles.inc",
   ivs_pv_read_memmap_device_stub, IVS_PV_HEX4},
  {"memmap.undriven_read", "device_row.fill", "ivs_profiles.inc",
   ivs_pv_read_memmap_undriven_read, IVS_PV_HEX4},
  {"psg.mixer.port_dir_bits", "port_dir_row.output", "ivs_psg_params.inc",
   ivs_pv_read_psg_mixer_port_dir_bits, IVS_PV_DECIMAL},
  {"psg.noise.lfsr", ".noise_seed", "ivs_psg_params.inc",
   ivs_pv_read_psg_noise_lfsr, IVS_PV_HEX5},
  {"psg.period_zero.noise", ".period_zero_noise", "ivs_psg_params.inc",
   ivs_pv_read_psg_period_zero_noise, IVS_PV_DECIMAL},
  {"psg.write_strobe_ticks", ".write_strobe_ticks", "ivs_psg_params.inc",
   ivs_pv_read_psg_write_strobe_ticks, IVS_PV_DECIMAL},
  {"stic.access_strobe_ticks", ".access_strobe_ticks", "ivs_stic_params.inc",
   ivs_pv_read_stic_access_strobe_ticks, IVS_PV_DECIMAL},
  {"stic.bus.count", ".bus_count", "ivs_stic_params.inc",
   ivs_pv_read_stic_bus_count, IVS_PV_DECIMAL},
  {"stic.bus.fetch_offset_cpu_cycles", ".bus_fetch_offset_cycles", "ivs_stic_params.inc",
   ivs_pv_read_stic_bus_fetch_offset_cpu_cycles, IVS_PV_DECIMAL},
  {"stic.bus.first_start_cpu_cycles", ".bus_first_start_cycles", "ivs_stic_params.inc",
   ivs_pv_read_stic_bus_first_start_cpu_cycles, IVS_PV_DECIMAL},
  {"stic.display_latch_cleared_each_frame", ".display_latch_cleared_each_frame", "ivs_stic_params.inc",
   ivs_pv_read_stic_display_latch_cleared_each_frame, IVS_PV_DECIMAL},
  {"stic.frame_phase_ticks", ".frame_phase_ticks", "ivs_stic_params.inc",
   ivs_pv_read_stic_frame_phase_ticks, IVS_PV_DECIMAL},
  {"stic.power_on", ".power_on_display_latch", "ivs_stic_params.inc",
   ivs_pv_read_stic_power_on, IVS_PV_DECIMAL},
  {"video.border_ext_strip", ".video_border_ext_cols", "ivs_stic_params.inc",
   ivs_pv_read_video_border_ext_strip, IVS_PV_DECIMAL},
  {"video.border_follows_delay", ".video_border_follows_delay", "ivs_stic_params.inc",
   ivs_pv_read_video_border_follows_delay, IVS_PV_DECIMAL},
  {"video.collision_border_bit", ".video_collision_border_bit", "ivs_stic_params.inc",
   ivs_pv_read_video_collision_border_bit, IVS_PV_DECIMAL},
  {"video.collision_display_off", ".video_collision_display_off", "ivs_stic_params.inc",
   ivs_pv_read_video_collision_display_off, IVS_PV_DECIMAL},
  {"video.collision_offscreen", ".video_collision_offscreen", "ivs_stic_params.inc",
   ivs_pv_read_video_collision_offscreen, IVS_PV_DECIMAL},
  {"video.collision_x0_interacts", ".video_collision_x0_interacts", "ivs_stic_params.inc",
   ivs_pv_read_video_collision_x0_interacts, IVS_PV_DECIMAL},
  {"video.delay_exposed_fill", ".video_delay_exposed_fill", "ivs_stic_params.inc",
   ivs_pv_read_video_delay_exposed_fill, IVS_PV_DECIMAL},
  {"video.delay_mob_in_exposed", ".video_delay_mob_in_exposed", "ivs_stic_params.inc",
   ivs_pv_read_video_delay_mob_in_exposed, IVS_PV_DECIMAL},
  {"video.mob_line_sample", ".video_mob_line_sample", "ivs_stic_params.inc",
   ivs_pv_read_video_mob_line_sample, IVS_PV_DECIMAL},
  {"video.mob_prio_hides", ".video_mob_prio_hides", "ivs_stic_params.inc",
   ivs_pv_read_video_mob_prio_hides, IVS_PV_DECIMAL},
};

#define IVS_PV_MEMBER_COUNT (sizeof ivs_pv_members / sizeof ivs_pv_members[0])

#endif
