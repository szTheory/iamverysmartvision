/* SPDX-License-Identifier: MIT */
/* The committed name-to-read mapping of the variant-profile probe (TOOL-11, plan 27-01, Pattern 4):
 * one row per measurable field, so an `observed` value is a compiled table read rather than a text
 * search of the generated C. Include this header AFTER `stic/stic_params.h` (the readers name its
 * types) and AFTER the variant `ivs_profiles.inc` (the device-fill rows read its tables).
 *
 * Why the mapping is committed here and not derived: 8 of the 29 frozen predictions name a *symbolic
 * positional* member (`registry_row.intff`, `span_row.lo`, `*_record.fill`, `port_dir_row.output`) that
 * appears nowhere literally in the generated C, and one of those (`memmap.undriven_read`) names a
 * member this tree does not have. A grep for the member name would report "absent" for all eight and
 * turn a naming artefact into eight refusals (27-RESEARCH Pitfall 2). Plan 27-03 grows this table to
 * the full 29 rows; plan 27-01 ships the canary's one row.
 *
 * Row fields:
 *   field    the measurable field id, verbatim from the prediction's own `field` key
 *   member   the prediction's `observable` label VERBATIM, leading dot included (`.video_mob_line_sample`)
 *   include  the generated include that carries the field (the probe compares that include's variant
 *            piece against its base piece)
 *   read     the compiled read of the member at a registry index; a reader whose accessor returns NULL
 *            sets ivs_pv_member_absent and returns 0, so the probe refuses the row by name
 *   render   the token shape the frozen `observable_expected` uses (see the render rule below)
 *
 * The render rule (27-RESEARCH Pattern 5) is derived from the prediction's own token, because the
 * frozen expectations mix radices and widths: `$00FF` (hex, 4), `$00002` (hex, 5) and `bus_count=12`
 * (decimal). A single global convention would make every hex-valued field a permanent `differ=1` -- a
 * formatting artefact dressed as a finding. The falsifier compares strings byte for byte
 * (tools/check/profile-predictions.cmake:492), so the printed token must be byte-equal, never merely
 * numerically equal. */
#ifndef IVS_PROFILE_VARIANT_MEMBERS_H
#define IVS_PROFILE_VARIANT_MEMBERS_H

#include <stdint.h>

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

/* video.mob_line_sample: a literal designated member of the STIC parameter row, read through the
 * accessor the device code itself uses. The variant's row carries 1u, the base profile's 0u. */
static uint32_t ivs_pv_read_video_mob_line_sample(uint32_t index)
{
  const ivs_stic_params *p = ivs_stic_params_get(index);
  if (p == NULL) {
    ivs_pv_member_absent = 1;
    return 0u;
  }
  return p->video_mob_line_sample;
}

static const ivs_pv_member ivs_pv_members[] = {
  {"video.mob_line_sample", ".video_mob_line_sample", "ivs_stic_params.inc",
   ivs_pv_read_video_mob_line_sample, IVS_PV_DECIMAL},
};

#define IVS_PV_MEMBER_COUNT (sizeof ivs_pv_members / sizeof ivs_pv_members[0])

#endif
