/* SPDX-License-Identifier: MIT */
/* The variant-profile probe (TOOL-11, plan 27-01's mechanism, grown to the full 29-row mapping by plan
 * 27-02): a dev-only executable that compiles its OWN copies of the four consumer TUs against a variant
 * scratch root's generated directory, drives the machine through the real create call on the variant
 * id, and prints ONE LINE PER MAPPING ROW -- the observed token beside the base profile's token with a
 * `live` verdict -- then one summary line `covered=<n>/4 render=<n>/3 rows=<n>`.
 *
 * `live` is an AND of the named member's compiled value against the base profile's AND a generated-piece
 * comparison, but the SECOND HALF IS A CONSTANT FOR SEVEN OF THE 29 ROWS (27-REVIEW H-1): the four
 * `ivs_profiles.inc` region blocks encode a root-global region index, so any two profiles in one root
 * differ there whether or not the mutation touches the memory map. Those seven rows are single-substrate
 * and `live` reduces to the member's value; the other 22 keep both halves. The verdict is sound either
 * way (a dropped mutation makes the member's value equal the base's), but W20's independent witness
 * exists for 22 rows, not 29. `data/expected/profile-live.ids`'s `live` column carries the full
 * statement; this file states it too because the mechanism lives here.
 *
 * `render=<n>/3` is the renderer's own self-check, run before any row is printed: one triple per render
 * kind (decimal, hex width 4, hex width 5), so a formatting rule that broke would refuse here by name
 * instead of turning eight hex-valued fields into a permanent `differ=1`. The three triples are
 * `render(12, DEC) == "12"`, `render(0x00FF, HEX4) == "$00FF"` with `render(0, HEX4) == "$0000"`, and
 * `render(2, HEX5) == "$00002"`. A triple that fails prints `profile-variant-render: <passed>/3` and
 * exits 1, so the rule can fail loudly.
 *
 * What it makes reachable: a wrong include order (the base table winning) is a refusal by name, not a
 * silent base read. The variant id is resolved against THIS translation unit's own compiled registry
 * copy, and `ivs_machine_create` is the coverage refusal -- never re-implemented here. An id the
 * compiled tables do not carry prints `profile-variant-missing: <id>` and exits 1.
 *
 * The included `ivs_profiles.inc` is the VARIANT root's (that directory is first on the include path,
 * the base generated directory last). It defines EIGHT file-scope `static const` tables:
 * `ivs_mm_regions`, `ivs_mm_devices`, `ivs_mm_rd_region`, `ivs_mm_wr_region`, `ivs_mm_hook_rd`,
 * `ivs_mm_hook_wr`, `ivs_mm_profiles`, `ivs_mm_body_digest`. `ivs_mm_devices` is the one a mapping row
 * reads (the four device `fill` rows of the 29-row mapping, which have no public accessor -- O1); the
 * other seven are consumed through `memsys.c`'s own compiled copy via `ivs_profile_get` and
 * `ivs_machine_create`, so THIS translation unit's copies are deliberately unreferenced. All eight
 * are named in `(void)` references on one line, because `ivs_warnings` carries `-Wall` (and so
 * `-Wunused-const-variable`) and both presets set `IVS_WERROR=ON`: silencing one of the eight would be
 * a build failure, not a warning.
 *
 * Usage: ivs_pv_probe_canary <variant-id> <base-id> <scratch-root> <base-gen-dir>
 *
 * No wall clock, no network, no device, no environment read. Every path it opens is stat-ed first
 * (W21): a non-regular entry is refused by name, never opened. */
#include <dirent.h>
#include <inttypes.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>

#include "ivs/ivs.h"
#include "ivs/ivs_machine.h"
#include "memmap/memsys.h"
#include "stic/stic_params.h"

/* The variant tables. This directory is FIRST on the include path (the base generated directory is
 * last), which is the whole mechanism: get it wrong and the base archive wins silently. */
#include "ivs_profiles.inc"

#include "profile_variant_members.h"

/* One refusal, one line, exit 1. The token names the refusal; the detail names the subject. */
static _Noreturn void pv_refuse(const char *token, const char *detail)
{
  (void)printf("%s: %s\n", token, detail);
  (void)fflush(stdout);
  exit(1);
}

static int pv_is_dir(const char *path)
{
  struct stat st;
  if (path == NULL || path[0] == '\0') {
    return 0;
  }
  if (stat(path, &st) != 0) {
    return 0;
  }
  return S_ISDIR(st.st_mode) ? 1 : 0;
}

/* Read a regular file whole. stat-before-open (W21): a missing path, a directory, a FIFO or any other
 * non-regular entry is refused by name and never opened. */
static void pv_read_file(const char *path, char **out, size_t *out_len)
{
  struct stat st;
  if (stat(path, &st) != 0) {
    pv_refuse("profile-variant-path-missing", path);
  }
  if (!S_ISREG(st.st_mode)) {
    pv_refuse("profile-variant-path", path);
  }
  if (st.st_size <= 0) {
    pv_refuse("profile-variant-path-empty", path);
  }
  size_t n = (size_t)st.st_size;
  char *buf = malloc(n + 1u);
  if (buf == NULL) {
    pv_refuse("profile-variant-memory", path);
  }
  FILE *f = fopen(path, "rb");
  if (f == NULL) {
    free(buf);
    pv_refuse("profile-variant-path-open", path);
  }
  size_t got = fread(buf, 1u, n, f);
  (void)fclose(f);
  if (got != n) {
    free(buf);
    pv_refuse("profile-variant-path-read", path);
  }
  buf[n] = '\0';
  *out = buf;
  *out_len = n;
}

static int pv_contains(const char *hay, size_t hlen, const char *needle)
{
  size_t nlen = strlen(needle);
  if (nlen == 0u || hlen < nlen) {
    return 0;
  }
  for (size_t i = 0u; i + nlen <= hlen; i++) {
    if (memcmp(hay + i, needle, nlen) == 0) {
      return 1;
    }
  }
  return 0;
}

/* Append every brace-balanced piece of `buf` whose start line carries the profile-id marker comment
 * to `dst`. The four generated includes mark each profile's own piece with that comment and nothing else; a
 * marked line whose braces balance is the whole piece (the memmap device row), otherwise lines are
 * accumulated until they balance (the STIC/PSG/ctrl table rows and the memmap region blocks). Both
 * pieces of one comparison come from the SAME include, never one from the variant root and one from the
 * base generated directory: the memmap registry element lines carry a root-global region counter, so a
 * cross-file comparison of the base block differs for a reason that has nothing to do with the
 * mutation.
 *
 * The same-include rule removes the CROSS-FILE artefact only, and 27-REVIEW H-1 measured that it does
 * not make this comparison discriminating for the seven `ivs_profiles.inc` rows: those two profiles sit
 * at DIFFERENT indices in the one include, so their region blocks differ by exactly one profile's worth
 * of regions (+14 per block) whatever the mutation is. For those rows this substrate is a constant 1 and
 * `live` is decided by the member's compiled value alone. It is kept rather than removed because it is
 * still a real comparison for the 22 parameter-table rows, where the pieces hold only the two profiles'
 * own rows. */
/* 27-REVIEW L-3: this `snprintf` truncated SILENTLY, so an id longer than the buffer matched no piece,
 * both piece buffers stayed empty, `strcmp` reported them equal and `live` became 0 for a row that was
 * never compared. The id cannot be that long today -- it is resolved against THIS translation unit's
 * compiled registry first (`profile-variant-missing`), and that registry stores every id in
 * `char id[IVS_MEMSYS_PROFILE_ID_CAP]` -- so the guard belongs at COMPILE time, on the format's own
 * cap: widening the cap past this buffer's room is a build error here, never a silent `live=0`. */
#define IVS_PV_MARKER_CAP 160u
_Static_assert(IVS_PV_MARKER_CAP > IVS_MEMSYS_PROFILE_ID_CAP + 6u,
               "the piece marker cannot hold a maximal profile id");

static void pv_collect_pieces(const char *buf, const char *id, char *dst, size_t dst_cap)
{
  char marker[IVS_PV_MARKER_CAP];
  (void)snprintf(marker, sizeof marker, "/* %s */", id);
  size_t mlen = strlen(marker);
  size_t dlen = strlen(dst);
  size_t pos = 0u;

  while (buf[pos] != '\0') {
    size_t line_start = pos;
    size_t line_end = pos;
    while (buf[line_end] != '\0' && buf[line_end] != '\n') {
      line_end++;
    }
    int marked = 0;
    if (line_end - line_start >= mlen) {
      for (size_t k = line_start; k + mlen <= line_end; k++) {
        if (memcmp(buf + k, marker, mlen) == 0) {
          marked = 1;
          break;
        }
      }
    }
    if (marked == 0) {
      pos = (buf[line_end] == '\0') ? line_end : line_end + 1u;
      continue;
    }
    int balance = 0;
    size_t piece_end = line_end;
    size_t cur = line_start;
    for (;;) {
      size_t cur_end = cur;
      while (buf[cur_end] != '\0' && buf[cur_end] != '\n') {
        cur_end++;
      }
      for (size_t k = cur; k < cur_end; k++) {
        if (buf[k] == '{') {
          balance++;
        } else if (buf[k] == '}') {
          balance--;
        }
      }
      piece_end = cur_end;
      if (balance <= 0 || buf[cur_end] == '\0') {
        break;
      }
      cur = cur_end + 1u;
    }
    size_t n = piece_end - line_start;
    if (dlen + n + 2u < dst_cap) {
      (void)memcpy(dst + dlen, buf + line_start, n);
      dlen += n;
      dst[dlen] = '\n';
      dlen++;
      dst[dlen] = '\0';
    }
    pos = (buf[piece_end] == '\0') ? piece_end : piece_end + 1u;
  }
}

/* The single `#define IVS_*_PROFILE_COUNT <n>u` a generated include carries. Two occurrences that
 * disagree, or none at all, is a refusal by name: a table whose count cannot be read cannot be
 * compared to the root's glob count. */
static uint32_t pv_include_profile_count(const char *path)
{
  char *buf = NULL;
  size_t len = 0u;
  pv_read_file(path, &buf, &len);
  uint32_t value = 0u;
  int found = 0;
  size_t pos = 0u;

  while (buf[pos] != '\0') {
    size_t end = pos;
    while (buf[end] != '\0' && buf[end] != '\n') {
      end++;
    }
    size_t linelen = end - pos;
    if (linelen > 8u && memcmp(buf + pos, "#define ", 8u) == 0 &&
        pv_contains(buf + pos, linelen, "_PROFILE_COUNT ") != 0) {
      const char *numstr = NULL;
      for (size_t i = pos; i + 15u <= end; i++) {
        if (memcmp(buf + i, "_PROFILE_COUNT ", 15u) == 0) {
          numstr = buf + i + 15u;
          break;
        }
      }
      if (numstr != NULL) {
        char *endp = NULL;
        unsigned long v = strtoul(numstr, &endp, 10);
        if (endp != NULL && *endp == 'u' && v <= 0xFFFFFFFFul) {
          if (found != 0 && value != (uint32_t)v) {
            free(buf);
            pv_refuse("profile-variant-count-disagree", path);
          }
          value = (uint32_t)v;
          found = 1;
        }
      }
    }
    pos = (buf[end] == '\0') ? end : end + 1u;
  }
  free(buf);
  if (found == 0) {
    pv_refuse("profile-variant-count-missing", path);
  }
  return value;
}

/* The scratch root's own profile-directory glob count (the JSON files under its data/profiles). A
 * non-regular `.json` entry is refused by name
 * (W21); the count is the second substrate `covered` compares the four macros against, so a short
 * table reads `covered=3/4` rather than a green 4/4. */
static uint32_t pv_count_json(const char *dir)
{
  DIR *d = opendir(dir);
  if (d == NULL) {
    pv_refuse("profile-variant-profiles", dir);
  }
  uint32_t n = 0u;
  struct dirent *entry = NULL;
  while ((entry = readdir(d)) != NULL) {
    const char *name = entry->d_name;
    size_t nl = strlen(name);
    if (nl <= 5u || strcmp(name + nl - 5u, ".json") != 0) {
      continue;
    }
    char path[4096];
    (void)snprintf(path, sizeof path, "%s/%s", dir, name);
    struct stat st;
    if (stat(path, &st) != 0) {
      (void)closedir(d);
      pv_refuse("profile-variant-path-missing", path);
    }
    if (!S_ISREG(st.st_mode)) {
      (void)closedir(d);
      pv_refuse("profile-variant-path", path);
    }
    n++;
  }
  (void)closedir(d);
  return n;
}

/* Render the observed integer to the frozen token's own shape (decimal, or `$` followed by
 * zero-padded UPPERCASE hex of the token's digit count). The number comes from the table; only the
 * radix, the padding and the `$` come from the prediction. The falsifier compares strings byte for
 * byte, so the `$` is part of the token and not decoration. */
static void pv_render(ivs_pv_render kind, uint32_t value, char *out, size_t cap)
{
  switch (kind) {
  case IVS_PV_HEX4:
    (void)snprintf(out, cap, "$%04" PRIX32, value);
    break;
  case IVS_PV_HEX5:
    (void)snprintf(out, cap, "$%05" PRIX32, value);
    break;
  case IVS_PV_DECIMAL:
  default:
    (void)snprintf(out, cap, "%" PRIu32, value);
    break;
  }
}

/* The renderer's three self-check triples, one per render kind, evaluated on every run. A triple is
 * the token the frozen predictions actually use: `bus_count=12` (decimal), `$00FF` and `$0000` (hex
 * width 4), `$00002` (hex width 5). A rule that broke turns eight hex-valued fields into a permanent
 * `differ=1`; this makes that a named refusal instead. */
static int pv_render_selftest(void)
{
  char buf[64];
  int passed = 0;

  pv_render(IVS_PV_DECIMAL, 12u, buf, sizeof buf);
  if (strcmp(buf, "12") == 0) {
    passed++;
  }
  pv_render(IVS_PV_HEX4, 0x00FFu, buf, sizeof buf);
  if (strcmp(buf, "$00FF") == 0) {
    pv_render(IVS_PV_HEX4, 0u, buf, sizeof buf);
    if (strcmp(buf, "$0000") == 0) {
      passed++;
    }
  }
  pv_render(IVS_PV_HEX5, 2u, buf, sizeof buf);
  if (strcmp(buf, "$00002") == 0) {
    passed++;
  }
  return passed;
}

int main(int argc, char **argv)
{
  /* The included file's eight file-scope static const tables. One of them (ivs_mm_devices) is read by
   * a mapping row (the four device fill rows, plan 27-03); the other seven are consumed through
   * memsys.c's own compiled copy via ivs_profile_get and ivs_machine_create, so this translation
   * unit's copies are deliberately unreferenced. All eight are named so no -Wunused-const-variable
   * fires under the presets' -Werror. */
  (void)ivs_mm_regions; (void)ivs_mm_devices; (void)ivs_mm_rd_region; (void)ivs_mm_wr_region; (void)ivs_mm_hook_rd; (void)ivs_mm_hook_wr; (void)ivs_mm_profiles; (void)ivs_mm_body_digest;

  if (argc != 5) {
    (void)fprintf(stderr, "usage: %s <variant-id> <base-id> <scratch-root> <base-gen-dir>\n", argv[0]);
    return 2;
  }
  const char *variant_id = argv[1];
  const char *base_id = argv[2];
  const char *root = argv[3];
  const char *base_gen = argv[4];

  /* The render rule's own liveness, before any row is printed: a rule that broke must refuse here by
   * name rather than turn eight hex-valued fields into a permanent `differ=1`. */
  int render_ok = pv_render_selftest();
  if (render_ok != 3) {
    char detail[32];
    (void)snprintf(detail, sizeof detail, "%d/3", render_ok);
    pv_refuse("profile-variant-render", detail);
  }

  if (pv_is_dir(root) == 0) {
    pv_refuse("profile-variant-root", root);
  }
  if (pv_is_dir(base_gen) == 0) {
    pv_refuse("profile-variant-gen", base_gen);
  }

  /* Resolve both indices against THIS translation unit's compiled registry copy. */
  uint32_t nprofiles = ivs_profile_count();
  uint32_t vindex = 0u;
  uint32_t bindex = 0u;
  int vfound = 0;
  int bfound = 0;
  for (uint32_t i = 0u; i < nprofiles; i++) {
    const ivs_profile_desc *d = ivs_profile_get(i);
    if (d == NULL) {
      continue;
    }
    if (strcmp(d->id, variant_id) == 0) {
      vindex = i;
      vfound = 1;
    }
    if (strcmp(d->id, base_id) == 0) {
      bindex = i;
      bfound = 1;
    }
  }
  if (vfound == 0) {
    pv_refuse("profile-variant-missing", variant_id);
  }
  if (bfound == 0) {
    pv_refuse("profile-variant-base-missing", base_id);
  }

  /* The instance size and alignment come from the public requirements call, never from a guessed byte
   * count: IVS_MACHINE_BYTES is internal to machine/machine.h and is not read here. */
  ivs_storage_requirements req;
  (void)memset(&req, 0, sizeof req);
  req.struct_size = (uint32_t)sizeof req;
  ivs_status st = ivs_machine_storage_requirements(variant_id, &req);
  if (st != IVS_OK) {
    char detail[160];
    (void)snprintf(detail, sizeof detail, "%s (storage)", variant_id);
    pv_refuse("profile-variant-missing", detail);
  }
  if (req.align_bytes == 0u || req.size_bytes == 0u) {
    pv_refuse("profile-variant-storage", variant_id);
  }
  /* The two 64-bit figures must survive the trip to size_t unchanged. */
  size_t align_bytes = (size_t)req.align_bytes;
  size_t size_bytes = (size_t)req.size_bytes;
  if ((uint64_t)align_bytes != req.align_bytes || (uint64_t)size_bytes != req.size_bytes) {
    pv_refuse("profile-variant-storage", variant_id);
  }
  /* C11 aligned_alloc has undefined behaviour unless the size is a multiple of the alignment. */
  uint64_t rounded = req.size_bytes;
  uint64_t rem = req.size_bytes % req.align_bytes;
  if (rem != 0u) {
    if (req.size_bytes > UINT64_MAX - (req.align_bytes - rem)) {
      pv_refuse("profile-variant-storage", variant_id);
    }
    rounded = req.size_bytes + (req.align_bytes - rem);
  }
  size_t rounded_bytes = (size_t)rounded;
  if ((uint64_t)rounded_bytes != rounded) {
    pv_refuse("profile-variant-storage", variant_id);
  }
  void *storage = aligned_alloc(align_bytes, rounded_bytes);
  if (storage == NULL) {
    pv_refuse("profile-variant-storage", variant_id);
  }

  ivs_create_options opts;
  (void)memset(&opts, 0, sizeof opts);
  opts.struct_size = (uint32_t)sizeof opts;
  opts.flags = 0u;
  opts.profile_id = variant_id;

  ivs_machine *m = NULL;
  st = ivs_machine_create(&opts, storage, size_bytes, &m);
  if (st == IVS_E_UNKNOWN_PROFILE) {
    free(storage);
    char detail[160];
    (void)snprintf(detail, sizeof detail, "%s (machine)", variant_id);
    pv_refuse("profile-variant-missing", detail);
  }
  if (st != IVS_OK) {
    free(storage);
    char detail[160];
    (void)snprintf(detail, sizeof detail, "%s status=%d", variant_id, (int)st);
    pv_refuse("profile-variant-create", detail);
  }

  ivs_info info;
  (void)memset(&info, 0, sizeof info);
  info.struct_size = (uint32_t)sizeof info;
  st = ivs_machine_info(m, &info);
  if (st != IVS_OK) {
    (void)ivs_machine_destroy(m);
    free(storage);
    pv_refuse("profile-variant-info", variant_id);
  }
  (void)printf("machine=ok profile-index=%" PRIu32 "\n", info.profile_index);

  /* covered: the four generated includes' own PROFILE_COUNT macros against the root's own glob count.
   * Two substrates, so a short table is reachable and `covered=3/4` is a real outcome. */
  char profiles_dir[4096];
  (void)snprintf(profiles_dir, sizeof profiles_dir, "%s/data/profiles", root);
  uint32_t json_count = pv_count_json(profiles_dir);
  static const char *const pv_includes[4] = {
    "ivs_profiles.inc", "ivs_psg_params.inc", "ivs_ctrl_lines.inc", "ivs_stic_params.inc"
  };
  uint32_t matched = 0u;
  for (size_t i = 0u; i < 4u; i++) {
    char inc_path[4096];
    (void)snprintf(inc_path, sizeof inc_path, "%s/gen/%s", root, pv_includes[i]);
    uint32_t count = pv_include_profile_count(inc_path);
    if (count == json_count) {
      matched++;
    }
  }
  /* One line per mapping row: the observed token beside the base profile's token, and `live` from the
   * named member's compiled value against the base profile's AND the variant's generated profile piece
   * against the base profile's piece read from the SAME include -- with the second half a CONSTANT 1 for
   * the seven `ivs_profiles.inc` rows, whose region blocks differ between any two profiles in one root
   * (27-REVIEW H-1; see data/expected/profile-live.ids). */
  for (size_t r = 0u; r < IVS_PV_MEMBER_COUNT; r++) {
    const ivs_pv_member *row = &ivs_pv_members[r];
    ivs_pv_member_absent = 0;
    uint32_t vval = row->read(vindex);
    uint32_t bval = row->read(bindex);
    if (ivs_pv_member_absent != 0) {
      char detail[256];
      (void)snprintf(detail, sizeof detail, "%s/%s", row->field, row->member);
      pv_refuse("profile-variant-member-absent", detail);
    }
    char vt[64];
    char bt[64];
    pv_render(row->render, vval, vt, sizeof vt);
    pv_render(row->render, bval, bt, sizeof bt);

    char inc_path[4096];
    (void)snprintf(inc_path, sizeof inc_path, "%s/gen/%s", root, row->include);
    char *text = NULL;
    size_t tlen = 0u;
    pv_read_file(inc_path, &text, &tlen);
    size_t cap = 2u * tlen + 2u;
    char *vpieces = malloc(cap);
    char *bpieces = malloc(cap);
    if (vpieces == NULL || bpieces == NULL) {
      free(vpieces);
      free(bpieces);
      free(text);
      pv_refuse("profile-variant-memory", inc_path);
    }
    vpieces[0] = '\0';
    bpieces[0] = '\0';
    pv_collect_pieces(text, variant_id, vpieces, cap);
    pv_collect_pieces(text, base_id, bpieces, cap);
    int pieces_differ = (strcmp(vpieces, bpieces) != 0) ? 1 : 0;
    free(vpieces);
    free(bpieces);
    free(text);

    int tokens_differ = (strcmp(vt, bt) != 0) ? 1 : 0;
    int live = (pieces_differ != 0 && tokens_differ != 0) ? 1 : 0;
    const char *label = row->member;
    const char *token_label = (label[0] == '.') ? label + 1 : label;
    (void)printf("field=%s variant=%s member=%s observed=%s=%s base=%s=%s live=%d table=%s\n",
                 row->field, variant_id, label, token_label, vt, token_label, bt, live, row->include);
  }

  /* The summary line LAST, so a reader (and the gate step) takes one line carrying all three figures:
   * `covered` from the four includes against the root's glob, `render` from the self-check triples, and
   * `rows` from the mapping's own count. */
  (void)printf("covered=%" PRIu32 "/4 render=%d/3 rows=%zu\n", matched, render_ok,
               (size_t)IVS_PV_MEMBER_COUNT);

  (void)ivs_machine_destroy(m);
  free(storage);
  return 0;
}
