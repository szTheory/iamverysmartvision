/* SPDX-License-Identifier: MIT */
/* The fake frontend (plan 31-01, FE-01, W24; extended by plan 32-01, FE-02, T-32-04): dlopen the build-only
 * MODULE ivs_retro_libretro, resolve the 25 names data/expected/libretro-symbols.ids pins, answer the
 * frontend's callbacks, load the project's own content through the module's OWN entry points, and drive it.
 *
 * It is NOT linked against ivs_core, and that is the point: everything it knows about the machine arrives
 * through the module's entries, which is what makes each case a statement about the ARTIFACT rather than about
 * the runner.
 *
 * ONE RECORDED DEVIATION from that link shape, stated rather than hidden (32-CONTEXT.md's appended boundary
 * resolution). To reach IVS_REASON_SNAP_PROFILE_PARAMS the state mode must reseal a snapshot trailer, and the
 * tree has exactly one SHA-256: core/src/common/ivs_sha256.c. So this target COMPILES that one utility TU and
 * includes common/ivs_sha256.h. It is an integer-only utility with no machine, no state and no runner symbol,
 * `target_link_libraries` is unmoved (still no ivs_core), the module is still dlopened, and only
 * host/libretro/ivs_libretro.h is included for the module's ABI. The alternative - a second, hand-written
 * SHA-256 in a test - would be a copied constant table and a second implementation of a security-relevant
 * digest, so it is refused (R17).
 *
 * THE FOUR MODES (plan 32-01). Today's invocation and --refuse-format stay byte-identical; --mode defaults to
 * `frame`, so an old command line runs exactly what it ran before.
 *   --mode frame   the Phase 31 one-frame case, plus exactly one line: `-- libretro-system-info name=<n>
 *                  version=<v>` from the module's OWN answer, so 32-02's .info checker compares the metadata
 *                  file's cells to the built artifact's answer and not to a hand-typed cell.
 *   --mode av      `-- libretro-av base=<w>x<h> max=<w>x<h> aspect=<a> fps=<f> rate=<r>`, printed from what the
 *                  module filled. The case compares `base` to the RUNNER's own video.geometry for the same
 *                  profile - two programs, no new pin. fps and rate have no second reader in this tree, so the
 *                  case requires them finite and strictly positive and docs/libretro.md's unmeasured list says so.
 *   --mode input   all 31 rows driven THROUGH the module, comparing obs.input.words and nothing else.
 *   --mode state   the savestate round-trip, its determinism, its liveness clause, the cross-build refusal and
 *                  the restored controller: a held button must reach obs.input.words on the frame after a load.
 *
 * WHY --mode input COMPARES ONLY obs.input.words (the review round got this wrong once). The compared range is
 * 20 bytes at section-offset.input + 7: the array row is a u32 count of 4 followed by 4 x u32. The rest of the
 * 79-byte INPUT section is deliberately OUTSIDE the comparison - obs.input.count, obs.input.floor_tick and
 * obs.input.chain move on EVERY frame (they record the applied-event count, the floor and the chain digest), and
 * so does every other section of the container. A whole-snapshot or whole-section comparison could therefore
 * never print moved=0 and the control row below could never fire, so it would prove nothing. A CONTROL ROW runs
 * two clearing frames and requires the compared bytes to be UNCHANGED; if they move, the comparison is not a
 * measurement and the mode refuses by name.
 *
 * WHY THE INPUT ROWS NEED A CLEARING FRAME. The adapter schedules an input event only when the sampled words
 * differ from its cached words, so two consecutive rows producing the same word would schedule nothing and the
 * second would read moved=0 for a reason that is not a defect. The clearing frame (state answering nothing)
 * returns the cached word to zero before each row is pressed.
 *
 * THE CLAIM IS ONLY "the pressed bit reached obs.input.words" - an IVSN state row, observable in retro_serialize
 * bytes - and never a guest semantic. A claim about what the guest does with the bit would be a compatibility
 * claim this milestone refuses.
 *
 * Usage: ivs_libretro_probe <module> <system dir> <cart path> [options]
 *   --mode <frame|av|input|state>   default frame
 *   --refuse-format                 answer SET_PIXEL_FORMAT with 0
 *   --input-table <path>            data/expected/libretro-input.ids        (--mode input, --mode state)
 *   --state-ids <path>              data/expected/libretro-state.ids        (--mode state)
 *   --ivsn-literals <path>          data/expected/ivsn-literals.ids         (--mode input, --mode state)
 * Every path is an ARGUMENT, never a sibling-directory guess (T-31-10). An unknown option, a missing mode value
 * or a missing required path is a usage error naming the four modes, exit 1 - never a silent `frame`.
 * Output: `-- libretro-load rc=<n> ms=<n>`, `-- libretro-levels ...`, and one line per mode; plus one `LOG:` line
 * per log line the module wrote. Exit 0 only when the mode's own verdict holds; a missing argument or a module
 * that will not load is a finding (exit 1 with a `-- FAIL` line), never a skip.
 */
/* The load timer reads CLOCK_MONOTONIC, which is POSIX and not ISO C: under the project's -std=c17 the
 * declaration is hidden on glibc unless the feature-test macro is stated before the first include. Apple's
 * libc exposes it either way, which is why the host gate could not see this and the Ubuntu leg could. */
#define _POSIX_C_SOURCE 200809L

#include <dlfcn.h>
#include <inttypes.h>
#include <stdbool.h>
#include <stdarg.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#include "common/ivs_sha256.h"
#include "libretro/ivs_libretro.h"

/* What the probe observed, filled by the counting stubs below. */
typedef struct probe_counts {
  unsigned frames;      /* video_refresh calls */
  unsigned audio_frames; /* frames handed to audio_sample_batch, plus single samples */
  unsigned polls;       /* input_poll calls */
  unsigned system_directory_queries;
  const char *system_dir;
  int pixel_format;     /* the format the module asked for, 0 when it asked for none */
  unsigned support_no_game_announcements;
  int support_no_game_valid;
  bool supports_no_game;
  int log_lines;        /* lines the module wrote on the log channel */
  int named_grom;       /* 1 when a log line named grom.bin */
  int grom_level;       /* the level the grom.bin substitution arrived at, -1 when no such line */
  int refuse_level;     /* the level of the first line that is not the grom line, -1 when none */
  unsigned content_path_log_lines;
  unsigned firmware_log_lines;
  unsigned distinct;    /* distinct 32-bit pixel words over every delivered frame (capped) */
  unsigned null_frames; /* video_refresh calls that handed a NULL pixel pointer */
} probe_counts;

/* How many distinct pixel words the probe will remember. Two is the number the verdict needs (one word is a
 * frame of nothing); the cap keeps the comparison bounded and the count is a lower bound beyond it. */
#define PROBE_DISTINCT_MAX 64u
static uint32_t seen_words[PROBE_DISTINCT_MAX];
static unsigned seen_n;

static probe_counts counts;

/* Phase 55's output judge is shared by its in-process callback stand-in and the live module probe. The
 * callback ordinal is tied to the retro_run call that produced it, so NULL frames and callbacks outside a
 * run still count toward the finite bound instead of disappearing from the observation. */
#define DEMO_WIDTH 159u
#define DEMO_HEIGHT 96u
#define DEMO_IDLE_CALL 7u
#define DEMO_HELD_CALL 11u
typedef struct demo_observation {
  unsigned callbacks;
  unsigned run_calls;
  unsigned per_call[DEMO_HELD_CALL + 1u];
  unsigned outside_callbacks;
  unsigned bad_geometry;
  unsigned null_frames;
  unsigned idle_witness;
  unsigned held_witness;
  unsigned key1_samples;
  uint32_t idle_lamp0;
  uint32_t idle_port1;
  uint32_t idle_background;
  uint32_t held_lamp0;
  uint32_t held_port1;
  uint32_t held_background;
} demo_observation;
static demo_observation demo;
static unsigned demo_current_call;
static int demo_capture;

/* The last line the module wrote, kept whole so a mode can read the REASON the adapter named. The adapter prints
 * `the core refused the snapshot (IVS_REASON_<n>)`, which is the only channel a frontend has for it, and reading
 * it here is what makes a pinned reason an observation instead of an assertion. */
#define PROBE_LOG_LEN 512u
static char last_log[PROBE_LOG_LEN];

/* 1 when this frontend refuses SET_PIXEL_FORMAT, which is the WR-03 limb: a refusal the module logs before
 * it installs the log writer can never reach the frontend, and this is the only way to see the difference. */
static int refuse_format;

/* The state callback's answer for --mode input. Inactive (all zeroes) for every other mode, so the frame, av and
 * state cases answer exactly what they answered before this mode existed. */
static int drive_active;
static int drive_joypad;
static unsigned drive_port;
static unsigned drive_id;
static int drive_x;
static int drive_y;

/* The six callbacks a frontend installs. Each counts what reached it, so "the module delivered nothing"
 * is a number and not an impression. */
static void on_video(const void *data, unsigned width, unsigned height, size_t pitch)
{
  int invalid_demo_geometry = 0;
  if (demo_capture != 0) {
    const unsigned ordinal = demo_current_call;
    demo.callbacks++;
    if (ordinal == 0u || ordinal > DEMO_HELD_CALL) {
      demo.outside_callbacks++;
    } else {
      demo.per_call[ordinal]++;
    }
    if (data == NULL) {
      demo.null_frames++;
    } else {
      const uint8_t *base = (const uint8_t *)data;
      uint32_t lamp0 = 0u;
      uint32_t port1 = 0u;
      uint32_t background = 0u;
      if (width != DEMO_WIDTH || height != DEMO_HEIGHT || pitch < (size_t)width * sizeof(uint32_t)) {
        demo.bad_geometry++;
        invalid_demo_geometry = 1;
      } else if (ordinal == DEMO_IDLE_CALL || ordinal == DEMO_HELD_CALL) {
        memcpy(&lamp0, base + 35u * pitch + 51u * sizeof(uint32_t), sizeof lamp0);
        memcpy(&port1, base + 59u * pitch + 107u * sizeof(uint32_t), sizeof port1);
        memcpy(&background, base + 45u * pitch + 50u * sizeof(uint32_t), sizeof background);
        if (ordinal == DEMO_IDLE_CALL) {
          demo.idle_witness++;
          demo.idle_lamp0 = lamp0;
          demo.idle_port1 = port1;
          demo.idle_background = background;
        } else {
          demo.held_witness++;
          demo.held_lamp0 = lamp0;
          demo.held_port1 = port1;
          demo.held_background = background;
        }
      }
    }
  }
  if (width != 0u && height != 0u) {
    counts.frames++;
  }
  /* WR-07: the pointer is the frame. A call that hands NULL, or a frame whose every word is the same, is a
   * frame of NOTHING and the count below must not be able to pass on it. The words are read through memcpy
   * so an unaligned row base is not undefined behaviour under the sanitizers. */
  if (data == NULL) {
    counts.null_frames++;
    return;
  }
  /* The demo observer has already counted this callback and recorded the geometry refusal. Keep the
   * generic frame count above, but do not let its wider pixel scan trust an invalid callback buffer. */
  if (invalid_demo_geometry != 0) {
    return;
  }
  /* Distinct words over EVERY frame the run delivered, capped. Counting across the run rather than inside
   * one frame is what makes the figure a statement about the PALETTE PATH: the fixture this case drives draws
   * a black screen and then a coloured one, so a converter that never reached the palette, or a module that
   * handed an untouched buffer, cannot reach two. */
  {
    const uint8_t *base = (const uint8_t *)data;
    unsigned y;
    for (y = 0u; y < height; y++) {
      unsigned x;
      for (x = 0u; x < width; x++) {
        uint32_t word = 0u;
        unsigned k;
        int found = 0;
        memcpy(&word, base + (size_t)y * pitch + (size_t)x * sizeof word, sizeof word);
        for (k = 0u; k < seen_n; k++) {
          if (seen_words[k] == word) {
            found = 1;
            break;
          }
        }
        if (found == 0 && seen_n < PROBE_DISTINCT_MAX) {
          seen_words[seen_n] = word;
          seen_n++;
        }
      }
    }
    counts.distinct = seen_n;
  }
}

static void on_audio(int16_t left, int16_t right)
{
  (void)left;
  (void)right;
  counts.audio_frames++;
}

static size_t on_audio_batch(const int16_t *data, size_t frames)
{
  (void)data;
  counts.audio_frames += (unsigned)frames;
  return frames;
}

static void on_poll(void)
{
  counts.polls++;
}

/* The state callback. Silent (every answer 0) unless --mode input has installed one row's answer, so the other
 * modes see exactly what they saw before. */
static int16_t on_state(unsigned port, unsigned device, unsigned index, unsigned id)
{
  if (demo_capture != 0 && port == 0u && device == IVS_RETRO_DEVICE_JOYPAD && index == 0u &&
      id == IVS_RETRO_DEVICE_ID_JOYPAD_B) {
    if (demo_current_call > DEMO_IDLE_CALL) {
      demo.key1_samples++;
      return (int16_t)1;
    }
    return (int16_t)0;
  }
  if (drive_active == 0) {
    return (int16_t)0;
  }
  if (drive_joypad != 0) {
    if (device == IVS_RETRO_DEVICE_JOYPAD && index == 0u && port == drive_port && id == drive_id) {
      return (int16_t)1;
    }
    return (int16_t)0;
  }
  if (device == IVS_RETRO_DEVICE_ANALOG && index == IVS_RETRO_DEVICE_INDEX_ANALOG_LEFT && port == drive_port) {
    if (id == IVS_RETRO_DEVICE_ID_ANALOG_X) {
      return (int16_t)drive_x;
    }
    if (id == IVS_RETRO_DEVICE_ID_ANALOG_Y) {
      return (int16_t)drive_y;
    }
  }
  return (int16_t)0;
}

static void on_log(int level, const char *fmt, ...)
{
  char line[PROBE_LOG_LEN];
  va_list ap;

  counts.log_lines++;
  if (fmt == NULL) {
    return;
  }
  /* The message is FORMATTED here, exactly as a frontend's log writer would, so "the substitution was
   * logged BY NAME" is a fact about the text and not about the format string, and the LEVEL is recorded
   * because that is the one thing CR-02 got wrong: the number this callback receives is the number a
   * level-filtering frontend acts on. */
  va_start(ap, fmt);
  (void)vsnprintf(line, sizeof line, fmt, ap);
  va_end(ap);
  (void)snprintf(last_log, sizeof last_log, "%s", line);
  if (strstr(line, "content path") != NULL) {
    counts.content_path_log_lines++;
  }
  if (strstr(line, "exec.bin") != NULL || strstr(line, "grom.bin") != NULL) {
    counts.firmware_log_lines++;
  }
  if (strstr(line, "grom.bin") != NULL) {
    counts.named_grom = 1;
    counts.grom_level = level;
  } else if (counts.refuse_level < 0) {
    counts.refuse_level = level;
  }
  /* Printed, never swallowed: a case that must see the NAMED refusal reads it from here, so the module's
   * own text is the evidence and not the callback's return value. */
  printf("LOG: %s\n", line);
}

/* Milliseconds on a monotonic clock, -1 when the clock cannot be read. The one place this probe measures
 * time: the load call, so a refusal that is supposed to happen BEFORE anything opens (W25's non-regular
 * file) can be shown to have taken under a second rather than being asserted from a comment. */
static long long now_ms(void)
{
  struct timespec ts;
  if (clock_gettime(CLOCK_MONOTONIC, &ts) != 0) {
    return -1;
  }
  return (long long)ts.tv_sec * 1000LL + (long long)(ts.tv_nsec / 1000000L);
}

/* The levels the module handed the frontend, printed as a line of their own because the two numbers are the
 * whole of CR-02: `grom` is the level the substitution arrived at and `refuse` the level of the first line
 * that is not the substitution, and `-` means no such line was written. The committed numbering they are
 * compared against is data/expected/libretro-log-levels.ids, never a literal in this file. */
static void print_levels(void)
{
  if (counts.grom_level < 0) {
    printf("-- libretro-levels grom=- refuse=%d\n", counts.refuse_level);
  } else if (counts.refuse_level < 0) {
    printf("-- libretro-levels grom=%d refuse=-\n", counts.grom_level);
  } else {
    printf("-- libretro-levels grom=%d refuse=%d\n", counts.grom_level, counts.refuse_level);
  }
}

/* The environment channel, answered the way a frontend answers it: all five commands the module issues,
 * including SET_SUPPORT_NO_GAME, and 0 for everything else. */
static int on_environment(unsigned cmd, void *data)
{
  switch (cmd) {
    case IVS_RETRO_ENVIRONMENT_SET_SUPPORT_NO_GAME:
      counts.support_no_game_announcements++;
      if (data == NULL) {
        counts.support_no_game_valid = 0;
        return 0;
      }
      counts.support_no_game_valid = 1;
      counts.supports_no_game = *(const bool *)data;
      return 1;
    case IVS_RETRO_ENVIRONMENT_SET_PIXEL_FORMAT:
      if (data == NULL) {
        return 0;
      }
      counts.pixel_format = *(const int *)data;
      if (refuse_format != 0) {
        /* A frontend that will not take XRGB8888: the module must REFUSE it and must NAME the refusal on
         * the log channel it installed. This is the frontend half of Phase 31 review WR-03. */
        return 0;
      }
      return counts.pixel_format == (int)IVS_RETRO_PIXEL_FORMAT_XRGB8888 ? 1 : 0;
    case IVS_RETRO_ENVIRONMENT_GET_SYSTEM_DIRECTORY:
      counts.system_directory_queries++;
      if (data == NULL) {
        return 0;
      }
      *(const char **)data = counts.system_dir;
      return 1;
    case IVS_RETRO_ENVIRONMENT_GET_LOG_INTERFACE:
      if (data == NULL) {
        return 0;
      }
      ((ivs_retro_log_callback *)data)->log = on_log;
      return 1;
    case IVS_RETRO_ENVIRONMENT_GET_CAN_DUPE: {
      unsigned char *can_dupe = (unsigned char *)data;
      if (can_dupe == NULL) {
        return 0;
      }
      *can_dupe = 1u;
      return 1;
    }
    default:
      return 0;
  }
}

/* The 25 entries, resolved by the names the ids file pins. */
typedef struct probe_api {
  unsigned (*api_version)(void);
  void (*init)(void);
  void (*deinit)(void);
  void (*set_environment)(ivs_retro_environment_t);
  void (*set_video_refresh)(ivs_retro_video_refresh_t);
  void (*set_audio_sample)(ivs_retro_audio_sample_t);
  void (*set_audio_sample_batch)(ivs_retro_audio_sample_batch_t);
  void (*set_input_poll)(ivs_retro_input_poll_t);
  void (*set_input_state)(ivs_retro_input_state_t);
  void (*get_system_info)(ivs_retro_system_info *);
  void (*get_system_av_info)(ivs_retro_system_av_info *);
  void (*set_controller_port_device)(unsigned, unsigned);
  void (*reset)(void);
  void (*run)(void);
  size_t (*serialize_size)(void);
  int (*serialize)(void *, size_t);
  int (*unserialize)(const void *, size_t);
  void (*cheat_reset)(void);
  void (*cheat_set)(unsigned, unsigned char, const char *);
  int (*load_game)(const ivs_retro_game_info *);
  int (*load_game_special)(unsigned, const ivs_retro_game_info *, size_t);
  void (*unload_game)(void);
  unsigned (*get_region)(void);
  void *(*get_memory_data)(unsigned);
  size_t (*get_memory_size)(unsigned);
} probe_api;

/* Resolves one name; a NULL resolve is a named finding, never a silent skip. */
static void *resolve(void *handle, const char *name)
{
  void *p;
  (void)dlerror();
  p = dlsym(handle, name);
  if (p == NULL) {
    printf("-- FAIL libretro-probe-dlsym: %s\n", name);
    exit(1);
  }
  return p;
}

/* ---- Reading the committed data ------------------------------------------------------ */

/* One `<key> <value>` row of an ids file. The value runs to the end of the line, because a digest or a hex
 * prefix is one token but a sentence would not be. */
#define PROBE_IDS_MAX 64u
#define PROBE_KEY_LEN 64u
#define PROBE_VAL_LEN 256u
typedef struct probe_ids_row {
  char key[PROBE_KEY_LEN];
  char val[PROBE_VAL_LEN];
} probe_ids_row;
typedef struct probe_ids {
  probe_ids_row row[PROBE_IDS_MAX];
  size_t n;
} probe_ids;

/* One data row of data/expected/libretro-input.ids: `<ivs_ctrl_name> <frontend_input_id|-> <state>`. */
#define PROBE_ROWS_MAX 64u
#define PROBE_NAME_LEN 48u
#define PROBE_FID_LEN 64u
#define PROBE_STATE_LEN 32u
typedef struct probe_row {
  char name[PROBE_NAME_LEN];
  char fid[PROBE_FID_LEN];
  char state[PROBE_STATE_LEN];
} probe_row;
typedef struct probe_table {
  probe_row row[PROBE_ROWS_MAX];
  size_t n;
} probe_table;

/* 1 on success. A missing or unreadable file is a named finding, never a skip. */
static int ids_load(const char *path, probe_ids *out)
{
  FILE *f;
  char line[512];

  out->n = 0u;
  f = fopen(path, "r");
  if (f == NULL) {
    printf("-- FAIL libretro-probe-ids: cannot read %s\n", path);
    return 0;
  }
  while (fgets(line, (int)sizeof line, f) != NULL) {
    char *p = line;
    char *key;
    char *val;
    size_t len;
    size_t klen;
    size_t vlen;

    while (*p == ' ' || *p == '\t') {
      p++;
    }
    if (*p == '#' || *p == '\n' || *p == '\0') {
      continue;
    }
    key = p;
    while (*p != '\0' && *p != ' ' && *p != '\t' && *p != '\n') {
      p++;
    }
    if (*p == '\0') {
      (void)fclose(f);
      printf("-- FAIL libretro-probe-ids: %s carries a row with no value\n", path);
      return 0;
    }
    *p = '\0';
    p++;
    while (*p == ' ' || *p == '\t') {
      p++;
    }
    val = p;
    len = strlen(val);
    while (len > 0u && (val[len - 1u] == '\n' || val[len - 1u] == '\r' || val[len - 1u] == ' ')) {
      val[len - 1u] = '\0';
      len--;
    }
    if (out->n >= PROBE_IDS_MAX) {
      (void)fclose(f);
      printf("-- FAIL libretro-probe-ids: %s carries more than %u rows\n", path, (unsigned)PROBE_IDS_MAX);
      return 0;
    }
    /* A key or value that does not fit is a REFUSAL BY NAME, never a truncation (W23's rule applied to a
     * reader): a silently shortened key would make `ids_get` miss a row that is present, and a shortened
     * digest would compare unequal for a reason nothing printed. The copy is `memcpy` of the measured
     * length rather than `snprintf("%s")`, because gcc's -Wformat-truncation cannot see the bound above
     * and refuses the build on the Ubuntu leg while Apple clang accepts it - the container gate found
     * exactly that at the phase's close, which is what W16 is for. */
    klen = strlen(key);
    vlen = strlen(val);
    if (klen >= (size_t)PROBE_KEY_LEN || vlen >= (size_t)PROBE_VAL_LEN) {
      (void)fclose(f);
      printf("-- FAIL libretro-probe-ids: %s carries a key or value longer than the row bounds (%u/%u)\n",
             path, (unsigned)PROBE_KEY_LEN, (unsigned)PROBE_VAL_LEN);
      return 0;
    }
    memcpy(out->row[out->n].key, key, klen + 1u);
    memcpy(out->row[out->n].val, val, vlen + 1u);
    out->n++;
  }
  (void)fclose(f);
  if (out->n == 0u) {
    printf("-- FAIL libretro-probe-ids: %s carries no data row\n", path);
    return 0;
  }
  return 1;
}

static const char *ids_get(const probe_ids *p, const char *key)
{
  size_t i;
  for (i = 0u; i < p->n; i++) {
    if (strcmp(p->row[i].key, key) == 0) {
      return p->row[i].val;
    }
  }
  return NULL;
}

/* The unsigned value of one ids row, and a named finding when it is absent or not a number. */
static int ids_uint(const probe_ids *p, const char *key, unsigned long *out)
{
  const char *v = ids_get(p, key);
  char *end = NULL;
  unsigned long n;

  if (v == NULL) {
    printf("-- FAIL libretro-probe-ids: no '%s' row\n", key);
    return 0;
  }
  n = strtoul(v, &end, 10);
  if (end == v || (end != NULL && *end != '\0')) {
    printf("-- FAIL libretro-probe-ids: '%s' is not a decimal number: %s\n", key, v);
    return 0;
  }
  *out = n;
  return 1;
}

/* 1 on success. The three columns are copied, so a row cannot be reordered without this file being read again. */
static int table_load(const char *path, probe_table *out)
{
  FILE *f;
  char line[512];

  out->n = 0u;
  f = fopen(path, "r");
  if (f == NULL) {
    printf("-- FAIL libretro-probe-ids: cannot read %s\n", path);
    return 0;
  }
  while (fgets(line, (int)sizeof line, f) != NULL) {
    char *p = line;
    size_t col = 0u;
    char *field[4];
    size_t i;

    while (*p == ' ' || *p == '\t') {
      p++;
    }
    if (*p == '#' || *p == '\n' || *p == '\0') {
      continue;
    }
    for (i = 0u; i < 4u; i++) {
      field[i] = NULL;
    }
    while (col < 4u) {
      field[col] = p;
      col++;
      while (*p != '\0' && *p != ' ' && *p != '\t' && *p != '\n') {
        p++;
      }
      if (*p == '\0' || *p == '\n') {
        *p = '\0';
        break;
      }
      *p = '\0';
      p++;
      while (*p == ' ' || *p == '\t') {
        p++;
      }
      if (*p == '\0' || *p == '\n') {
        break;
      }
    }
    if (field[0] == NULL || field[1] == NULL || field[2] == NULL) {
      (void)fclose(f);
      printf("-- FAIL libretro-probe-ids: %s carries a row with fewer than three columns\n", path);
      return 0;
    }
    if (out->n >= PROBE_ROWS_MAX) {
      (void)fclose(f);
      printf("-- FAIL libretro-probe-ids: %s carries more than %u rows\n", path, (unsigned)PROBE_ROWS_MAX);
      return 0;
    }
    (void)snprintf(out->row[out->n].name, (size_t)PROBE_NAME_LEN, "%s", field[0]);
    (void)snprintf(out->row[out->n].fid, (size_t)PROBE_FID_LEN, "%s", field[1]);
    (void)snprintf(out->row[out->n].state, (size_t)PROBE_STATE_LEN, "%s", field[2]);
    out->n++;
  }
  (void)fclose(f);
  if (out->n == 0u) {
    printf("-- FAIL libretro-probe-ids: %s carries no data row\n", path);
    return 0;
  }
  return 1;
}

/* Decodes a hex string into out; 1 on success and *len set. A non-hex character or an odd length is a finding. */
static int hex_decode(const char *hex, uint8_t *out, size_t max, size_t *len)
{
  size_t n = strlen(hex);
  size_t i;

  if ((n % 2u) != 0u || n / 2u > max) {
    return 0;
  }
  for (i = 0u; i < n / 2u; i++) {
    unsigned v = 0u;
    unsigned k;
    for (k = 0u; k < 2u; k++) {
      char c = hex[2u * i + k];
      unsigned d;
      if (c >= '0' && c <= '9') {
        d = (unsigned)(c - '0');
      } else if (c >= 'a' && c <= 'f') {
        d = (unsigned)(c - 'a') + 10u;
      } else if (c >= 'A' && c <= 'F') {
        d = (unsigned)(c - 'A') + 10u;
      } else {
        return 0;
      }
      v = (v << 4) | d;
    }
    out[i] = (uint8_t)v;
  }
  *len = n / 2u;
  return 1;
}

/* A big-endian u32 from four bytes. */
static uint32_t be32(const uint8_t *p)
{
  return ((uint32_t)p[0] << 24) | ((uint32_t)p[1] << 16) | ((uint32_t)p[2] << 8) | (uint32_t)p[3];
}

/* The first `IVS_REASON_<n>` in the last log line, or -1. The number is the core's own, named by the adapter;
 * this probe never invents one and never restates the reason table. */
static int reason_from_last_log(void)
{
  const char *p = strstr(last_log, "IVS_REASON_");
  if (p == NULL) {
    return -1;
  }
  return (int)strtol(p + 11, NULL, 10);
}

/* ---- The input table's two binding kinds --------------------------------------------- */

/* The probe magnitudes for an analog row. These are test INPUTS and never a pinned copy of the artifact: 20000
 * and 10000 put the shallow class at ratio 1/2, 20000/20000 the diagonal at 1, 10000/30000 the steep class at 3,
 * and 0 puts an axis direction on the axis itself. A changed class boundary moves the module's answer and this
 * case fails by name, which is the point. */
#define PROBE_ANALOG_BIG 20000
#define PROBE_ANALOG_HALF 10000
#define PROBE_ANALOG_STEEP 30000

/* The sixteen joypad ids, by the suffix data/expected/libretro-input.ids spells. The NUMBERS come from the
 * header's own constants; only the spelling of each name is repeated here, and that spelling is the ids file's
 * grammar (tools/check/libretro-input.sh refuses a token that is not a header constant suffix). */
typedef struct probe_button {
  const char *name;
  int id;
} probe_button;

static const probe_button probe_buttons[] = {
    {"B", IVS_RETRO_DEVICE_ID_JOYPAD_B},           {"Y", IVS_RETRO_DEVICE_ID_JOYPAD_Y},
    {"SELECT", IVS_RETRO_DEVICE_ID_JOYPAD_SELECT}, {"START", IVS_RETRO_DEVICE_ID_JOYPAD_START},
    {"UP", IVS_RETRO_DEVICE_ID_JOYPAD_UP},         {"DOWN", IVS_RETRO_DEVICE_ID_JOYPAD_DOWN},
    {"LEFT", IVS_RETRO_DEVICE_ID_JOYPAD_LEFT},     {"RIGHT", IVS_RETRO_DEVICE_ID_JOYPAD_RIGHT},
    {"A", IVS_RETRO_DEVICE_ID_JOYPAD_A},           {"X", IVS_RETRO_DEVICE_ID_JOYPAD_X},
    {"L", IVS_RETRO_DEVICE_ID_JOYPAD_L},           {"R", IVS_RETRO_DEVICE_ID_JOYPAD_R},
    {"L2", IVS_RETRO_DEVICE_ID_JOYPAD_L2},         {"R2", IVS_RETRO_DEVICE_ID_JOYPAD_R2},
    {"L3", IVS_RETRO_DEVICE_ID_JOYPAD_L3},         {"R3", IVS_RETRO_DEVICE_ID_JOYPAD_R3},
};

static int button_id(const char *name)
{
  size_t i;
  for (i = 0u; i < sizeof probe_buttons / sizeof probe_buttons[0]; i++) {
    if (strcmp(probe_buttons[i].name, name) == 0) {
      return probe_buttons[i].id;
    }
  }
  return -1;
}

/* Splits s on ':' in place; returns the number of fields found (capped at max). */
static size_t split_colon(char *s, char **out, size_t max)
{
  size_t n = 0u;
  char *p = s;

  while (n < max) {
    out[n] = p;
    n++;
    p = strchr(p, ':');
    if (p == NULL) {
      break;
    }
    *p = '\0';
    p++;
  }
  return n;
}

/* Installs one table row's answer on the state callback. 1 on success; 0 when the row names something the
 * callback cannot answer, which the caller reports as `row=<n> moved=0`. */
static int row_prepare(const probe_row *r)
{
  char buf[PROBE_FID_LEN];
  char *f[8];
  size_t n;

  if (strlen(r->fid) >= sizeof buf) {
    return 0;
  }
  (void)snprintf(buf, sizeof buf, "%s", r->fid);
  n = split_colon(buf, f, 8u);
  drive_active = 1;
  drive_joypad = 0;
  drive_x = 0;
  drive_y = 0;
  if (strcmp(f[0], "joypad") == 0) {
    int id;
    if (n != 3u) {
      return 0;
    }
    id = button_id(f[2]);
    if (id < 0) {
      return 0;
    }
    drive_joypad = 1;
    drive_port = (unsigned)strtoul(f[1], NULL, 10);
    drive_id = (unsigned)id;
    return 1;
  }
  if (strcmp(f[0], "analog") == 0) {
    int sx;
    int sy;
    int x;
    int y;
    if (n != 6u) {
      return 0;
    }
    sx = strcmp(f[3], "-") == 0 ? -1 : (strcmp(f[3], "+") == 0 ? 1 : 0);
    sy = strcmp(f[4], "-") == 0 ? -1 : (strcmp(f[4], "+") == 0 ? 1 : 0);
    if (strcmp(f[5], "axis") == 0) {
      if (sy != 0) {
        x = 0;
        y = sy * PROBE_ANALOG_BIG;
      } else {
        x = sx * PROBE_ANALOG_BIG;
        y = 0;
      }
    } else if (strcmp(f[5], "shallow") == 0) {
      x = sx * PROBE_ANALOG_BIG;
      y = sy * PROBE_ANALOG_HALF;
    } else if (strcmp(f[5], "diag") == 0) {
      x = sx * PROBE_ANALOG_BIG;
      y = sy * PROBE_ANALOG_BIG;
    } else if (strcmp(f[5], "steep") == 0) {
      x = sx * PROBE_ANALOG_HALF;
      y = sy * PROBE_ANALOG_STEEP;
    } else {
      return 0;
    }
    drive_joypad = 0;
    drive_port = (unsigned)strtoul(f[1], NULL, 10);
    drive_x = x;
    drive_y = y;
    return 1;
  }
  return 0;
}

/* ---- The modes ----------------------------------------------------------------------- */

/* --mode av: print exactly what the module filled. Nothing is computed here, because the case compares `base`
 * to the runner's own observation of the same profile and a computed figure would be a third opinion. */
static int mode_av(const probe_api *api)
{
  ivs_retro_system_av_info av;

  memset(&av, 0, sizeof av);
  api->get_system_av_info(&av);
  printf("-- libretro-av base=%ux%u max=%ux%u aspect=%.6f fps=%.6f rate=%.6f\n", av.geometry.base_width,
         av.geometry.base_height, av.geometry.max_width, av.geometry.max_height,
         (double)av.geometry.aspect_ratio, av.timing.fps, av.timing.sample_rate);
  return 0;
}

/* Anchors the INPUT section against the committed literals. 1 when every field agrees; a disagreement is named
 * and no offset is used on an unanchored buffer. `row_off` and `row_bytes` are returned only on success. */
static int anchor_input(const uint8_t *snap, size_t len, const probe_ids *lit, size_t *sec_off, size_t *row_off,
                        size_t *row_bytes, const char *token)
{
  unsigned long total = 0u;
  unsigned long soff = 0u;
  uint8_t prefix[64];
  size_t prefix_len = 0u;
  const char *hex = ids_get(lit, "header-prefix-hex");
  uint32_t count;

  if (!ids_uint(lit, "total-bytes", &total) || !ids_uint(lit, "section-offset.input", &soff)) {
    return 0;
  }
  if ((size_t)total != len) {
    printf("-- FAIL %s: length=%u total-bytes=%lu\n", token, (unsigned)len, total);
    return 0;
  }
  if (hex == NULL || !hex_decode(hex, prefix, sizeof prefix, &prefix_len)) {
    printf("-- FAIL %s: header-prefix-hex is absent or not hex\n", token);
    return 0;
  }
  if (memcmp(snap, prefix, prefix_len) != 0) {
    printf("-- FAIL %s: the first %u bytes are not header-prefix-hex\n", token, (unsigned)prefix_len);
    return 0;
  }
  if (soff + 7u > len) {
    printf("-- FAIL %s: section-offset.input=%lu is past the buffer\n", token, soff);
    return 0;
  }
  if (memcmp(snap + soff, "IVSD", 4u) != 0) {
    printf("-- FAIL %s: no IVSD frame at section-offset.input=%lu\n", token, soff);
    return 0;
  }
  if (snap[soff + 4u] != 18u) {
    printf("-- FAIL %s: the INPUT frame's domain is %u, not 18\n", token, (unsigned)snap[soff + 4u]);
    return 0;
  }
  if (snap[soff + 5u] != 0u || snap[soff + 6u] != 1u) {
    printf("-- FAIL %s: the INPUT frame's version is not 00 01\n", token);
    return 0;
  }
  count = be32(snap + soff + 7u);
  if (count != 4u) {
    printf("-- FAIL %s: the obs.input.words row count is %lu, not 4\n", token, (unsigned long)count);
    return 0;
  }
  *sec_off = (size_t)soff;
  *row_off = (size_t)soff + 7u;
  *row_bytes = 4u + 4u * (size_t)count;
  return 1;
}

/* --mode input: drive all 31 rows through the module and compare obs.input.words and nothing else. */
static int mode_input(const probe_api *api, const probe_ids *lit, const probe_table *table)
{
  size_t len;
  uint8_t *s0 = NULL;
  uint8_t *sa = NULL;
  uint8_t *si = NULL;
  uint8_t *sc = NULL;
  size_t sec_off = 0u;
  size_t row_off = 0u;
  size_t row_bytes = 0u;
  unsigned moved = 0u;
  unsigned control_moved = 0u;
  size_t i;
  int ok = 1;

  len = api->serialize_size();
  if (len == 0u) {
    printf("-- FAIL libretro-input-drive: the module reports a snapshot size of 0\n");
    return 1;
  }
  s0 = (uint8_t *)malloc(len);
  sa = (uint8_t *)malloc(len);
  si = (uint8_t *)malloc(len);
  sc = (uint8_t *)malloc(len);
  if (s0 == NULL || sa == NULL || si == NULL || sc == NULL) {
    printf("-- FAIL libretro-input-drive: no storage for the four snapshot buffers\n");
    free(s0);
    free(sa);
    free(si);
    free(sc);
    return 1;
  }
  if (!api->serialize(s0, len)) {
    printf("-- FAIL libretro-input-drive: the module refused the neutral snapshot\n");
    goto out;
  }
  if (!anchor_input(s0, len, lit, &sec_off, &row_off, &row_bytes, "libretro-input-anchor")) {
    goto out;
  }
  /* The CONTROL ROW. Two clearing frames and no input: the compared bytes must not move, or the comparison is
   * not a measurement of the pressed bit and no row's `moved` could mean anything. */
  if (!api->unserialize(s0, len)) {
    printf("-- FAIL libretro-input-drive: the module refused the neutral snapshot on restore\n");
    goto out;
  }
  drive_active = 0;
  api->run();
  api->run();
  if (!api->serialize(sc, len)) {
    printf("-- FAIL libretro-input-drive: the module refused the control snapshot\n");
    goto out;
  }
  if (memcmp(sc + row_off, s0 + row_off, row_bytes) != 0) {
    control_moved = 1u;
    printf("-- FAIL libretro-input-drive-control: the frame alone moved obs.input.words\n");
    ok = 0;
  }
  for (i = 0u; i < table->n; i++) {
    /* 1. the neutral snapshot; 2. one CLEARING frame, which returns the adapter's cached word to zero so the
     * next frame's change-detection schedules an event; 3. the snapshot before; 4. one pressed frame answering
     * exactly this row; 5. the snapshot after. */
    if (!api->unserialize(s0, len)) {
      printf("-- FAIL libretro-input-drive: row=%u moved=0 (the neutral snapshot was refused)\n", (unsigned)(i + 1u));
      ok = 0;
      continue;
    }
    drive_active = 0;
    api->run();
    if (!api->serialize(sa, len)) {
      printf("-- FAIL libretro-input-drive: row=%u moved=0 (the before-snapshot was refused)\n", (unsigned)(i + 1u));
      ok = 0;
      continue;
    }
    if (!row_prepare(&table->row[i])) {
      drive_active = 0;
      printf("-- FAIL libretro-input-drive: row=%u moved=0 (the row names an input the callback cannot answer)\n",
             (unsigned)(i + 1u));
      ok = 0;
      continue;
    }
    api->run();
    drive_active = 0;
    if (!api->serialize(si, len)) {
      printf("-- FAIL libretro-input-drive: row=%u moved=0 (the after-snapshot was refused)\n", (unsigned)(i + 1u));
      ok = 0;
      continue;
    }
    if (memcmp(sa + row_off, si + row_off, row_bytes) != 0) {
      moved++;
    } else {
      printf("-- FAIL libretro-input-drive: row=%u moved=0\n", (unsigned)(i + 1u));
      ok = 0;
    }
  }
  printf("-- libretro-input-drive rows=%u moved=%u bytes=%u control=%u\n", (unsigned)table->n, moved,
         (unsigned)len, control_moved);
  if (moved != (unsigned)table->n) {
    ok = 0;
  }
  if (control_moved != 0u) {
    ok = 0;
  }
out:
  free(s0);
  free(sa);
  free(si);
  free(sc);
  return ok == 1 ? 0 : 1;
}

/* --mode state: the round-trip, its determinism, its liveness clause, the cross-build refusal and the restored
 * controller (Phase 32 review WR-04). */
static int mode_state(const probe_api *api, const probe_ids *lit, const probe_ids *st, const probe_table *table)
{
  unsigned long frames = 0u;
  unsigned long pdo = 0u;
  unsigned long pdb = 0u;
  unsigned long roff = 0u;
  unsigned long rbytes = 0u;
  unsigned long expected = 0u;
  unsigned long total = 0u;
  unsigned long trailer = 0u;
  size_t len;
  uint8_t *s1 = NULL;
  uint8_t *s2 = NULL;
  uint8_t *s3 = NULL;
  uint8_t *s4 = NULL;
  uint8_t *d = NULL;
  uint8_t prefix[64];
  size_t prefix_len = 0u;
  size_t sec_off = 0u;
  size_t row_off = 0u;
  size_t row_bytes = 0u;
  unsigned long k;
  int unsealed = -1;
  int sealed = -1;
  int liveness = 0;
  int input = 0;
  int ok = 1;

  if (!ids_uint(st, "frames", &frames) || !ids_uint(st, "params-digest-offset", &pdo) ||
      !ids_uint(st, "params-digest-bytes", &pdb) || !ids_uint(st, "input-words-row-offset-in-section", &roff) ||
      !ids_uint(st, "input-words-bytes", &rbytes) || !ids_uint(st, "expected-reason", &expected)) {
    return 1;
  }
  if (!ids_uint(lit, "total-bytes", &total) || !ids_uint(lit, "trailer-offset", &trailer)) {
    return 1;
  }
  if (frames == 0u) {
    printf("-- FAIL libretro-state-anchor: frames=0, so the two runs could not differ and the liveness clause would be vacuous\n");
    return 1;
  }
  len = api->serialize_size();
  if (len == 0u) {
    printf("-- FAIL libretro-state-anchor: the module reports a snapshot size of 0\n");
    return 1;
  }
  s1 = (uint8_t *)malloc(len);
  s2 = (uint8_t *)malloc(len);
  s3 = (uint8_t *)malloc(len);
  s4 = (uint8_t *)malloc(len);
  d = (uint8_t *)malloc(len);
  if (s1 == NULL || s2 == NULL || s3 == NULL || s4 == NULL || d == NULL) {
    printf("-- FAIL libretro-state-anchor: no storage for the five snapshot buffers\n");
    goto out;
  }
  for (k = 0u; k < frames; k++) {
    api->run();
  }
  if (!api->serialize(s1, len)) {
    printf("-- FAIL libretro-state-anchor: the module refused the first snapshot\n");
    goto out;
  }
  /* ANCHOR BEFORE ANY OFFSET IS USED. Each field is a separate finding, so a wrong offset is named rather than
   * silently observing a different reason. */
  if ((size_t)total != len) {
    printf("-- FAIL libretro-state-anchor: length=%u total-bytes=%lu\n", (unsigned)len, total);
    goto out;
  }
  {
    const char *hex = ids_get(lit, "header-prefix-hex");
    if (hex == NULL || !hex_decode(hex, prefix, sizeof prefix, &prefix_len)) {
      printf("-- FAIL libretro-state-anchor: header-prefix-hex is absent or not hex\n");
      goto out;
    }
    if (memcmp(s1, prefix, prefix_len) != 0) {
      printf("-- FAIL libretro-state-anchor: the first %u bytes are not header-prefix-hex\n", (unsigned)prefix_len);
      goto out;
    }
  }
  {
    /* The anchor that proves offset `params-digest-offset` really is the parameter digest and not merely a byte
     * inside the header: the committed digest must be the bytes that offset names. */
    const char *hex = ids_get(lit, "params-digest-sha256");
    uint8_t want[IVS_SHA256_DIGEST_BYTES];
    size_t want_len = 0u;
    if (hex == NULL || !hex_decode(hex, want, sizeof want, &want_len) || want_len != (size_t)pdb) {
      printf("-- FAIL libretro-state-anchor: params-digest-sha256 is absent, not hex, or not %lu bytes\n", pdb);
      goto out;
    }
    if ((size_t)pdo + want_len > len) {
      printf("-- FAIL libretro-state-anchor: params-digest-offset=%lu is past the buffer\n", pdo);
      goto out;
    }
    if (memcmp(s1 + pdo, want, want_len) != 0) {
      printf("-- FAIL libretro-state-anchor: bytes [%lu, %lu) are not params-digest-sha256\n", pdo, pdo + pdb);
      goto out;
    }
  }
  if (!anchor_input(s1, len, lit, &sec_off, &row_off, &row_bytes, "libretro-state-anchor")) {
    goto out;
  }
  if (row_off != (size_t)sec_off + (size_t)roff || row_bytes != (size_t)rbytes) {
    printf("-- FAIL libretro-state-anchor: the committed words row is [%lu, %lu) and the frame says [%u, %u)\n",
           (size_t)sec_off + roff, (size_t)sec_off + roff + rbytes, (unsigned)row_off,
           (unsigned)(row_off + row_bytes));
    goto out;
  }
  if ((size_t)trailer + IVS_SHA256_DIGEST_BYTES != len) {
    printf("-- FAIL libretro-state-anchor: trailer-offset=%lu plus 32 is not the snapshot's %u bytes\n", trailer,
           (unsigned)len);
    goto out;
  }

  for (k = 0u; k < frames; k++) {
    api->run();
  }
  if (!api->serialize(s2, len)) {
    printf("-- FAIL libretro-state-anchor: the module refused the second snapshot\n");
    goto out;
  }
  /* 1. LIVENESS, and it comes BEFORE any round-trip comparison so a constant serializer cannot pass: the
   * comparator is exercised in BOTH directions. */
  if (memcmp(s1, s2, len) != 0 && memcmp(s1, s1, len) == 0) {
    liveness = 1;
  } else {
    printf("-- FAIL libretro-state-liveness: S1 == S2\n");
    ok = 0;
    goto out;
  }
  /* 2. DETERMINISM: restore S1, run the same length, and the snapshot must be S2 again. */
  if (!api->unserialize(s1, len)) {
    printf("-- FAIL libretro-state-determinism: the module refused S1\n");
    ok = 0;
    goto out;
  }
  for (k = 0u; k < frames; k++) {
    api->run();
  }
  if (!api->serialize(s3, len) || memcmp(s3, s2, len) != 0) {
    printf("-- FAIL libretro-state-determinism: restore(S1) + %lu frames is not S2\n", frames);
    ok = 0;
    goto out;
  }
  /* 3. ROUND-TRIP: restore S1 and serialize again; the bytes must be S1. */
  if (!api->unserialize(s1, len)) {
    printf("-- FAIL libretro-state-roundtrip: the module refused S1\n");
    ok = 0;
    goto out;
  }
  if (!api->serialize(s4, len) || memcmp(s4, s1, len) != 0) {
    printf("-- FAIL libretro-state-roundtrip: restore(S1) then serialize is not S1\n");
    ok = 0;
    goto out;
  }
  /* 4. THE CROSS-BUILD REFUSAL, in both directions. A raw flip trips the TRAILER check before the identity
   * checks, so the unresealed flip can never reach the params reason; the resealed one recomputes the trailer
   * over [0, trailer-offset) and reaches it. Requiring BOTH numbers proves the mechanism instead of assuming it. */
  memcpy(d, s1, len);
  d[pdo] = (uint8_t)(d[pdo] ^ 0xFFu);
  last_log[0] = '\0';
  if (api->unserialize(d, len)) {
    printf("-- FAIL libretro-state-reason: unsealed=- sealed=- (the unresealed flip was ACCEPTED)\n");
    ok = 0;
    goto out;
  }
  unsealed = reason_from_last_log();
  ivs_sha256_digest(d, (size_t)trailer, d + trailer);
  last_log[0] = '\0';
  if (api->unserialize(d, len)) {
    printf("-- FAIL libretro-state-reason: unsealed=%d sealed=- (the resealed flip was ACCEPTED)\n", unsealed);
    ok = 0;
    goto out;
  }
  sealed = reason_from_last_log();
  if (sealed != (int)expected || unsealed == sealed || unsealed <= 0) {
    printf("-- FAIL libretro-state-reason: unsealed=%d sealed=%d\n", unsealed, sealed);
    ok = 0;
    goto out;
  }
  /* 5. A RESTORED SNAPSHOT RE-READS THE CONTROLLER (Phase 32 review WR-04). The adapter caches the words it last
   * sampled and queues events for future ticks; a restore that leaves either stale makes the next frame see no
   * change where the frontend is still holding a button, and the button is dropped. The limb is two IDENTICAL
   * sequences - restore S1, press one table row, run one frame - and they must produce the same obs.input.words
   * row. The first proves the button reaches the row at all (a vacuity guard: a press that moved nothing would
   * compare nothing), the second is the same press with the SAME button still held across the state load. A
   * restore that left the cache stale delivers nothing the second time and the two rows differ. The row is the
   * first `joypad:` row of the table, never typed, and the compared range is the same INPUT words row the input
   * mode uses. */
  {
    size_t pressed = 0u;
    int have_row = 0;
    for (k = 0u; k < table->n; k++) {
      if (strncmp(table->row[k].fid, "joypad:", 7u) == 0) {
        pressed = k;
        have_row = 1;
        break;
      }
    }
    if (!have_row) {
      printf("-- FAIL libretro-state-input: the input table names no joypad row, so no held button could be pressed\n");
      ok = 0;
      goto out;
    }
    if (!api->unserialize(s1, len)) {
      printf("-- FAIL libretro-state-input: the module refused S1 before the held-button limb\n");
      ok = 0;
      goto out;
    }
    if (!row_prepare(&table->row[pressed])) {
      printf("-- FAIL libretro-state-input: the row '%s' names an input the callback cannot answer\n",
             table->row[pressed].fid);
      ok = 0;
      goto out;
    }
    api->run();
    if (!api->serialize(s3, len)) {
      printf("-- FAIL libretro-state-input: the module refused the pressed snapshot\n");
      drive_active = 0;
      ok = 0;
      goto out;
    }
    if (memcmp(s3 + row_off, s1 + row_off, row_bytes) == 0) {
      printf("-- FAIL libretro-state-input: the held button never reached obs.input.words, so the limb would compare nothing\n");
      drive_active = 0;
      ok = 0;
      goto out;
    }
    /* The frontend keeps holding the same button and loads the state. */
    if (!api->unserialize(s1, len)) {
      printf("-- FAIL libretro-state-input: the module refused S1 with a button held\n");
      drive_active = 0;
      ok = 0;
      goto out;
    }
    api->run();
    drive_active = 0;
    if (!api->serialize(s4, len)) {
      printf("-- FAIL libretro-state-input: the module refused the post-restore snapshot\n");
      ok = 0;
      goto out;
    }
    if (memcmp(s4 + row_off, s3 + row_off, row_bytes) != 0) {
      printf("-- FAIL libretro-state-input: the state load dropped a button the frontend is still holding\n");
      ok = 0;
      goto out;
    }
    input = 1;
  }
  printf("-- libretro-state-detail frames=%lu bytes=%u reason=IVS_REASON_%d unsealed=IVS_REASON_%d liveness=%d input=%d\n",
         frames, (unsigned)len, sealed, unsealed, liveness, input);
out:
  free(s1);
  free(s2);
  free(s3);
  free(s4);
  free(d);
  return ok == 1 ? 0 : 1;
}

static void demo_reset(void)
{
  memset(&demo, 0, sizeof demo);
  demo_current_call = 0u;
  demo_capture = 1;
  drive_active = 1;
  drive_joypad = 1;
  drive_port = 0u;
  drive_id = IVS_RETRO_DEVICE_ID_JOYPAD_B;
  drive_x = 0;
  drive_y = 0;
}

/* One comparator owns the expected callback words for both the test stand-in and the live module probe. */
static const char *demo_output_refusal(void)
{
  unsigned i;
  if (demo.run_calls != DEMO_HELD_CALL || demo.callbacks > DEMO_HELD_CALL || demo.outside_callbacks != 0u) {
    return "libretro-demo-output-bound";
  }
  for (i = 1u; i <= DEMO_HELD_CALL; i++) {
    if (demo.per_call[i] > 1u) {
      return "libretro-demo-output-bound";
    }
  }
  if (demo.bad_geometry != 0u) {
    return "libretro-demo-output-geometry";
  }
  if (demo.per_call[DEMO_IDLE_CALL] != 1u || demo.per_call[DEMO_HELD_CALL] != 1u ||
      demo.idle_witness != 1u || demo.held_witness != 1u) {
    return "libretro-demo-output-missing";
  }
  if (demo.idle_lamp0 == 0u && demo.idle_port1 == 0u && demo.idle_background == 0u && demo.held_lamp0 == 0u &&
      demo.held_port1 == 0u && demo.held_background == 0u) {
    return "libretro-demo-output-blank";
  }
  if (demo.idle_lamp0 != UINT32_C(0x002222AA) || demo.idle_port1 != UINT32_C(0x002222AA) ||
      demo.idle_background != UINT32_C(0x00000000) || demo.held_port1 != UINT32_C(0x002222AA) ||
      demo.held_background != UINT32_C(0x00000000)) {
    return "libretro-demo-output-pixels";
  }
  if (demo.key1_samples == 0u) {
    return "libretro-demo-output-input-sampling";
  }
  if (demo.held_lamp0 != UINT32_C(0x00AA2222)) {
    return "libretro-demo-output-input-transition";
  }
  return NULL;
}

static void demo_write_word(unsigned char *frame, size_t pitch, unsigned x, unsigned y, uint32_t word)
{
  memcpy(frame + (size_t)y * pitch + (size_t)x * sizeof word, &word, sizeof word);
}

static int demo_standin_load(const ivs_retro_game_info *game)
{
  /* The stand-in has the same launch shape as retro_load_game, and accepts only the exact no-content request. */
  return game == NULL ? 1 : 0;
}

static int demo_standin(const char *kind)
{
  const size_t pitch = (size_t)DEMO_WIDTH * sizeof(uint32_t) + sizeof(uint32_t);
  unsigned char frame[(size_t)DEMO_HEIGHT * ((size_t)DEMO_WIDTH * sizeof(uint32_t) + sizeof(uint32_t))];
  unsigned char undersized[sizeof(uint32_t)] = {0u};
  unsigned call;
  int stuck = strcmp(kind, "stuck-idle") == 0;
  int blank = strcmp(kind, "blank") == 0;
  int missing = strcmp(kind, "missing") == 0;
  int bad_geometry = strcmp(kind, "bad-geometry") == 0;
  if (!stuck && !blank && !missing && !bad_geometry && strcmp(kind, "pass") != 0) {
    printf("-- FAIL libretro-demo-output-usage: unknown stand-in '%s'\n", kind);
    return 1;
  }
  if (demo_standin_load(NULL) != 1) {
    printf("-- FAIL libretro-demo-output-null-load: stand-in rejected the exact NULL launch\n");
    return 1;
  }
  demo_reset();
  for (call = 1u; call <= DEMO_HELD_CALL; call++) {
    int pressed = call > DEMO_IDLE_CALL;
    uint32_t lamp0 = 0u;
    demo.run_calls++;
    demo_current_call = call;
    on_poll();
    if (pressed) {
      lamp0 = (uint32_t)on_state(0u, IVS_RETRO_DEVICE_JOYPAD, 0u, IVS_RETRO_DEVICE_ID_JOYPAD_B);
    }
    if (missing) {
      continue;
    }
    if (bad_geometry && call == 1u) {
      /* A bug that reaches the generic scan reads beyond this one-word buffer. In the sanitized build
       * that must terminate the child before the shared judge can print its expected refusal. */
      on_video(undersized, DEMO_WIDTH + 1u, DEMO_HEIGHT, sizeof(uint32_t));
      continue;
    }
    memset(frame, 0, sizeof frame);
    if (!blank) {
      demo_write_word(frame, pitch, 51u, 35u,
                      pressed && !stuck && lamp0 != 0u ? UINT32_C(0x00AA2222) : UINT32_C(0x002222AA));
      demo_write_word(frame, pitch, 107u, 59u, UINT32_C(0x002222AA));
    }
    on_video(frame, DEMO_WIDTH, DEMO_HEIGHT, pitch);
  }
  demo_capture = 0;
  drive_active = 0;
  {
    const char *refusal = demo_output_refusal();
    if (refusal != NULL) {
      printf("-- FAIL %s: callbacks=%u runs=%u null=%u key1-samples=%u idle=%08" PRIX32 ",%08" PRIX32 ",%08" PRIX32
             " held=%08" PRIX32 ",%08" PRIX32 ",%08" PRIX32 "\n",
             refusal, demo.callbacks, demo.run_calls, demo.null_frames, demo.key1_samples, demo.idle_lamp0,
             demo.idle_port1, demo.idle_background, demo.held_lamp0, demo.held_port1, demo.held_background);
      return 1;
    }
    printf("-- libretro-demo-output result=pass callbacks=%u runs=%u null=%u key1-samples=%u idle=%08" PRIX32 ",%08" PRIX32
           ",%08" PRIX32 " held=%08" PRIX32 ",%08" PRIX32 ",%08" PRIX32 "\n",
           demo.callbacks, demo.run_calls, demo.null_frames, demo.key1_samples, demo.idle_lamp0, demo.idle_port1,
           demo.idle_background, demo.held_lamp0, demo.held_port1, demo.held_background);
  }
  return 0;
}

static const char *demo_live_run(probe_api *api, int require_no_path_observations, unsigned query_base,
                                 unsigned content_log_base, unsigned firmware_log_base)
{
  unsigned call;
  unsigned directory_queries;
  unsigned content_path_logs;
  unsigned firmware_logs;
  const char *refusal;
  for (call = 1u; call <= DEMO_HELD_CALL; call++) {
    demo.run_calls++;
    demo_current_call = call;
    api->run();
  }
  demo_capture = 0;
  drive_active = 0;
  directory_queries = counts.system_directory_queries - query_base;
  content_path_logs = counts.content_path_log_lines - content_log_base;
  firmware_logs = counts.firmware_log_lines - firmware_log_base;
  if (require_no_path_observations != 0 &&
      (directory_queries != 0u || content_path_logs != 0u || firmware_logs != 0u)) {
    return "libretro-demo-null-access";
  }
  refusal = demo_output_refusal();
  if (refusal != NULL) {
    return refusal;
  }
  printf("-- libretro-demo-output result=pass source=%s callbacks=%u runs=%u null=%u key1-samples=%u "
         "directory-queries=%u content-path-logs=%u firmware-logs=%u idle=%08" PRIX32 ",%08" PRIX32 ",%08" PRIX32
         " held=%08" PRIX32 ",%08" PRIX32 ",%08" PRIX32 "\n",
         require_no_path_observations != 0 ? "null" : "ordinary", demo.callbacks, demo.run_calls, demo.null_frames,
         demo.key1_samples, directory_queries, content_path_logs, firmware_logs, demo.idle_lamp0, demo.idle_port1,
         demo.idle_background, demo.held_lamp0,
         demo.held_port1, demo.held_background);
  return NULL;
}

/* A run after unload must stay silent. Keep capture enabled for this one call so a stale guest frame cannot hide. */
static int demo_run_unloaded(probe_api *api)
{
  demo_reset();
  drive_active = 0;
  api->run();
  demo_capture = 0;
  if (demo.callbacks != 0u || demo.run_calls != 0u) {
    printf("-- FAIL libretro-demo-unloaded: video-callbacks=%u\n", demo.callbacks);
    return 0;
  }
  printf("-- libretro-demo-unloaded result=pass video-callbacks=0\n");
  return 1;
}

/* ---- main ---------------------------------------------------------------------------- */

static void usage(void)
{
  printf("usage: ivs_libretro_probe <module> [<system dir> <cart path> | -- <system dir> <cart path>] [--mode frame|av|input|state|demo-output|demo-ordinary|demo-null|demo-reload]\n"
         "       [--standin pass|blank|missing|stuck-idle|bad-geometry] [--refuse-format] [--input-table <path>]\n"
         "       [--state-ids <path>] [--ivsn-literals <path>]\n");
}

int main(int argc, char **argv)
{
  const char *module;
  const char *system_dir = "";
  const char *cart = NULL;
  const char *mode = "frame";
  const char *input_table = NULL;
  const char *state_ids = NULL;
  const char *ivsn_literals = NULL;
  const char *demo_standin_kind = NULL;
  void *handle;
  probe_api api;
  ivs_retro_game_info game;
  unsigned version;
  int reload;
  int load_rc;
  long long load_t0;
  int option_start = 2;
  int have_paths = 0;
  int i;

  if (argc < 2) {
    usage();
    return 1;
  }
  module = argv[1];
  if (argc >= 3 && strcmp(argv[2], "--") == 0) {
    if (argc < 5) {
      usage();
      return 1;
    }
    system_dir = argv[3];
    cart = argv[4];
    option_start = 5;
    have_paths = 1;
  } else if (argc >= 3 && argv[2][0] != '-') {
    if (argc < 4 || argv[3][0] == '-') {
      usage();
      return 1;
    }
    system_dir = argv[2];
    cart = argv[3];
    option_start = 4;
    have_paths = 1;
  }
  for (i = option_start; i < argc; i++) {
    if (strcmp(argv[i], "--refuse-format") == 0) {
      refuse_format = 1;
    } else if (strcmp(argv[i], "--mode") == 0) {
      if (i + 1 >= argc) {
        usage();
        return 1;
      }
      i++;
      mode = argv[i];
    } else if (strcmp(argv[i], "--input-table") == 0) {
      if (i + 1 >= argc) {
        usage();
        return 1;
      }
      i++;
      input_table = argv[i];
    } else if (strcmp(argv[i], "--state-ids") == 0) {
      if (i + 1 >= argc) {
        usage();
        return 1;
      }
      i++;
      state_ids = argv[i];
    } else if (strcmp(argv[i], "--ivsn-literals") == 0) {
      if (i + 1 >= argc) {
        usage();
        return 1;
      }
      i++;
      ivsn_literals = argv[i];
    } else if (strcmp(argv[i], "--standin") == 0) {
      if (i + 1 >= argc) {
        usage();
        return 1;
      }
      i++;
      demo_standin_kind = argv[i];
    } else {
      usage();
      return 1;
    }
  }
  /* A mode that is not one of the known modes is a usage error, never a silent `frame`. */
  if (strcmp(mode, "frame") != 0 && strcmp(mode, "av") != 0 && strcmp(mode, "input") != 0 &&
      strcmp(mode, "state") != 0 && strcmp(mode, "demo-output") != 0 && strcmp(mode, "demo-ordinary") != 0 &&
      strcmp(mode, "demo-null") != 0 && strcmp(mode, "demo-reload") != 0) {
    usage();
    return 1;
  }
  if ((strcmp(mode, "demo-output") == 0) != (demo_standin_kind != NULL)) {
    printf("-- FAIL libretro-probe-usage: --mode demo-output and --standin must be used together\n");
    usage();
    return 1;
  }
  if (strcmp(mode, "demo-null") == 0 && have_paths != 0) {
    printf("-- FAIL libretro-probe-usage: --mode demo-null takes only the module path\n");
    usage();
    return 1;
  }
  if (strcmp(mode, "demo-null") != 0 && have_paths == 0) {
    printf("-- FAIL libretro-probe-usage: this mode needs a system directory and content path\n");
    usage();
    return 1;
  }
  if (strcmp(mode, "input") == 0 && (input_table == NULL || ivsn_literals == NULL)) {
    printf("-- FAIL libretro-probe-usage: --mode input needs --input-table and --ivsn-literals\n");
    usage();
    return 1;
  }
  if (strcmp(mode, "state") == 0 && (state_ids == NULL || ivsn_literals == NULL || input_table == NULL)) {
    printf("-- FAIL libretro-probe-usage: --mode state needs --state-ids, --ivsn-literals and --input-table\n");
    usage();
    return 1;
  }

  memset(&counts, 0, sizeof counts);
  counts.grom_level = -1;
  counts.refuse_level = -1;
  memset(&api, 0, sizeof api);
  memset(&game, 0, sizeof game);
  counts.system_dir = system_dir;

  if (strcmp(mode, "demo-output") == 0) {
    return demo_standin(demo_standin_kind);
  }

  handle = dlopen(module, RTLD_NOW | RTLD_LOCAL);
  if (handle == NULL) {
    printf("-- FAIL libretro-probe-dlopen: %s\n", dlerror() == NULL ? module : dlerror());
    return 1;
  }
  *(void **)(&api.api_version) = resolve(handle, "retro_api_version");
  *(void **)(&api.init) = resolve(handle, "retro_init");
  *(void **)(&api.deinit) = resolve(handle, "retro_deinit");
  *(void **)(&api.set_environment) = resolve(handle, "retro_set_environment");
  *(void **)(&api.set_video_refresh) = resolve(handle, "retro_set_video_refresh");
  *(void **)(&api.set_audio_sample) = resolve(handle, "retro_set_audio_sample");
  *(void **)(&api.set_audio_sample_batch) = resolve(handle, "retro_set_audio_sample_batch");
  *(void **)(&api.set_input_poll) = resolve(handle, "retro_set_input_poll");
  *(void **)(&api.set_input_state) = resolve(handle, "retro_set_input_state");
  *(void **)(&api.get_system_info) = resolve(handle, "retro_get_system_info");
  *(void **)(&api.get_system_av_info) = resolve(handle, "retro_get_system_av_info");
  *(void **)(&api.set_controller_port_device) = resolve(handle, "retro_set_controller_port_device");
  *(void **)(&api.reset) = resolve(handle, "retro_reset");
  *(void **)(&api.run) = resolve(handle, "retro_run");
  *(void **)(&api.serialize_size) = resolve(handle, "retro_serialize_size");
  *(void **)(&api.serialize) = resolve(handle, "retro_serialize");
  *(void **)(&api.unserialize) = resolve(handle, "retro_unserialize");
  *(void **)(&api.cheat_reset) = resolve(handle, "retro_cheat_reset");
  *(void **)(&api.cheat_set) = resolve(handle, "retro_cheat_set");
  *(void **)(&api.load_game) = resolve(handle, "retro_load_game");
  *(void **)(&api.load_game_special) = resolve(handle, "retro_load_game_special");
  *(void **)(&api.unload_game) = resolve(handle, "retro_unload_game");
  *(void **)(&api.get_region) = resolve(handle, "retro_get_region");
  *(void **)(&api.get_memory_data) = resolve(handle, "retro_get_memory_data");
  *(void **)(&api.get_memory_size) = resolve(handle, "retro_get_memory_size");

  version = api.api_version();
  api.set_environment(on_environment);
  if (strcmp(mode, "demo-null") == 0 || strcmp(mode, "demo-reload") == 0) {
    if (counts.support_no_game_announcements != 1u || counts.support_no_game_valid == 0 ||
        counts.supports_no_game == false) {
      printf("-- FAIL libretro-support-no-game: announcements=%u valid=%d value=%d before-init=1\n",
             counts.support_no_game_announcements, counts.support_no_game_valid,
             counts.supports_no_game ? 1 : 0);
      (void)dlclose(handle);
      return 1;
    }
    printf("-- libretro-support-no-game result=pass value=true before-init=1\n");
  }
  api.init();
  api.set_video_refresh(on_video);
  api.set_audio_sample(on_audio);
  api.set_audio_sample_batch(on_audio_batch);
  api.set_input_poll(on_poll);
  api.set_input_state(on_state);
  api.set_controller_port_device(0u, IVS_RETRO_DEVICE_JOYPAD);

  /* The metadata the module itself answers, on ONE line. 32-02's .info checker compares the metadata file's
   * cells to this, so a hand-typed cell in that file is red until it equals what the build produced. Printed for
   * every mode: it is one line, it costs no spawn, and a mode that did not print it would make the checker's
   * input depend on which case ran first. */
  {
    ivs_retro_system_info si;
    memset(&si, 0, sizeof si);
    api.get_system_info(&si);
    printf("-- libretro-system-info name=%s version=%s\n", si.library_name == NULL ? "-" : si.library_name,
           si.library_version == NULL ? "-" : si.library_version);
  }

  if (strcmp(mode, "demo-reload") == 0) {
    const char *reason;
    unsigned query_base = counts.system_directory_queries;
    unsigned content_log_base = counts.content_path_log_lines;
    unsigned firmware_log_base = counts.firmware_log_lines;
    game.path = cart;
    demo_reset();
    load_t0 = now_ms();
    load_rc = api.load_game(&game);
    printf("-- libretro-demo-reload ordinary-load=%d ms=%lld\n", load_rc, now_ms() - load_t0);
    if (load_rc != 1) {
      printf("-- FAIL libretro-demo-reload-ordinary: load=%d directory-queries=%u content-path-logs=%u "
             "firmware-logs=%u reason=%s\n",
             load_rc, counts.system_directory_queries - query_base, counts.content_path_log_lines - content_log_base,
             counts.firmware_log_lines - firmware_log_base, last_log[0] == '\0' ? "unexpected" : last_log);
      api.deinit();
      (void)dlclose(handle);
      return 1;
    }
    reason = demo_live_run(&api, 0, query_base, content_log_base, firmware_log_base);
    if (reason != NULL) {
      printf("-- FAIL %s: directory-queries=%u content-path-logs=%u firmware-logs=%u callbacks=%u runs=%u\n", reason,
             counts.system_directory_queries - query_base, counts.content_path_log_lines - content_log_base,
             counts.firmware_log_lines - firmware_log_base, demo.callbacks, demo.run_calls);
      api.unload_game();
      api.deinit();
      (void)dlclose(handle);
      return 1;
    }
    api.unload_game();
    if (demo_run_unloaded(&api) == 0) {
      api.deinit();
      (void)dlclose(handle);
      return 1;
    }

    query_base = counts.system_directory_queries;
    content_log_base = counts.content_path_log_lines;
    firmware_log_base = counts.firmware_log_lines;
    last_log[0] = '\0';
    demo_reset();
    load_t0 = now_ms();
    load_rc = api.load_game(NULL);
    printf("-- libretro-demo-reload null-load=%d ms=%lld\n", load_rc, now_ms() - load_t0);
    if (load_rc == 0) {
      const char *null_reason;
      demo_capture = 0;
      drive_active = 0;
      if (strstr(last_log, "retro_init has not created an instance") != NULL) {
        null_reason = "retro_init has not created an instance";
        printf("-- FAIL libretro-demo-reload-lifecycle: load=0 directory-queries=%u content-path-logs=%u "
               "firmware-logs=%u video-callbacks=%u reason=%s\n",
               counts.system_directory_queries - query_base, counts.content_path_log_lines - content_log_base,
               counts.firmware_log_lines - firmware_log_base, demo.callbacks, null_reason);
      } else {
        null_reason = strstr(last_log, "no content path was named") != NULL ? "no content path was named" : "unexpected";
        printf("-- FAIL libretro-demo-null-refusal: load=0 directory-queries=%u content-path-logs=%u "
               "firmware-logs=%u video-callbacks=%u reason=%s\n",
               counts.system_directory_queries - query_base, counts.content_path_log_lines - content_log_base,
               counts.firmware_log_lines - firmware_log_base, demo.callbacks, null_reason);
      }
      api.unload_game();
      api.deinit();
      (void)dlclose(handle);
      return 1;
    }
    if (load_rc != 1) {
      demo_capture = 0;
      drive_active = 0;
      printf("-- FAIL libretro-demo-reload-null-load: load=%d directory-queries=%u content-path-logs=%u "
             "firmware-logs=%u\n",
             load_rc, counts.system_directory_queries - query_base, counts.content_path_log_lines - content_log_base,
             counts.firmware_log_lines - firmware_log_base);
      api.unload_game();
      api.deinit();
      (void)dlclose(handle);
      return 1;
    }
    reason = demo_live_run(&api, 1, query_base, content_log_base, firmware_log_base);
    if (reason != NULL) {
      printf("-- FAIL %s: directory-queries=%u content-path-logs=%u firmware-logs=%u callbacks=%u runs=%u\n", reason,
             counts.system_directory_queries - query_base, counts.content_path_log_lines - content_log_base,
             counts.firmware_log_lines - firmware_log_base, demo.callbacks, demo.run_calls);
      api.unload_game();
      api.deinit();
      (void)dlclose(handle);
      return 1;
    }
    api.unload_game();
    if (demo_run_unloaded(&api) == 0) {
      api.deinit();
      (void)dlclose(handle);
      return 1;
    }

    query_base = counts.system_directory_queries;
    content_log_base = counts.content_path_log_lines;
    firmware_log_base = counts.firmware_log_lines;
    last_log[0] = '\0';
    demo_reset();
    load_t0 = now_ms();
    load_rc = api.load_game(NULL);
    printf("-- libretro-demo-reload null-reload=%d ms=%lld\n", load_rc, now_ms() - load_t0);
    if (load_rc != 1) {
      printf("-- FAIL libretro-demo-reload-null-reload: load=%d directory-queries=%u content-path-logs=%u "
             "firmware-logs=%u reason=%s\n",
             load_rc, counts.system_directory_queries - query_base, counts.content_path_log_lines - content_log_base,
             counts.firmware_log_lines - firmware_log_base, last_log[0] == '\0' ? "unexpected" : last_log);
      api.unload_game();
      api.deinit();
      (void)dlclose(handle);
      return 1;
    }
    reason = demo_live_run(&api, 1, query_base, content_log_base, firmware_log_base);
    if (reason != NULL) {
      printf("-- FAIL %s: directory-queries=%u content-path-logs=%u firmware-logs=%u callbacks=%u runs=%u\n", reason,
             counts.system_directory_queries - query_base, counts.content_path_log_lines - content_log_base,
             counts.firmware_log_lines - firmware_log_base, demo.callbacks, demo.run_calls);
      api.unload_game();
      api.deinit();
      (void)dlclose(handle);
      return 1;
    }
    printf("-- libretro-demo-null-lifecycle result=pass launches=2 one-init=1 unloaded-video=0\n");
    api.unload_game();
    api.deinit();
    (void)dlclose(handle);
    return 0;
  }

  if (strcmp(mode, "demo-null") == 0) {
    const char *reason;
    demo_reset();
    load_t0 = now_ms();
    load_rc = api.load_game(NULL);
    printf("-- libretro-load rc=%d ms=%lld\n", load_rc, now_ms() - load_t0);
    if (load_rc == 0) {
      demo_capture = 0;
      drive_active = 0;
      reason = strstr(last_log, "no content path was named") != NULL ? "no content path was named" : "unexpected";
      printf("-- FAIL libretro-demo-null-refusal: load=0 directory-queries=%u content-path-logs=%u "
             "firmware-logs=%u video-callbacks=%u reason=%s\n",
             counts.system_directory_queries, counts.content_path_log_lines, counts.firmware_log_lines,
             demo.callbacks, reason);
      api.unload_game();
      api.deinit();
      (void)dlclose(handle);
      return 1;
    }
    if (load_rc != 1) {
      demo_capture = 0;
      drive_active = 0;
      printf("-- FAIL libretro-demo-null-load: load=%d directory-queries=%u content-path-logs=%u firmware-logs=%u\n",
             load_rc, counts.system_directory_queries, counts.content_path_log_lines, counts.firmware_log_lines);
      api.unload_game();
      api.deinit();
      (void)dlclose(handle);
      return 1;
    }
    reason = demo_live_run(&api, 1, 0u, 0u, 0u);
    if (reason != NULL) {
      printf("-- FAIL %s: directory-queries=%u content-path-logs=%u firmware-logs=%u callbacks=%u runs=%u\n",
             reason, counts.system_directory_queries, counts.content_path_log_lines, counts.firmware_log_lines,
             demo.callbacks, demo.run_calls);
      api.unload_game();
      api.deinit();
      (void)dlclose(handle);
      return 1;
    }
    api.unload_game();
    api.deinit();
    (void)dlclose(handle);
    return 0;
  }

  if (strcmp(mode, "demo-ordinary") == 0) {
    const char *reason;
    game.path = cart;
    demo_reset();
    load_t0 = now_ms();
    load_rc = api.load_game(&game);
    printf("-- libretro-load rc=%d ms=%lld\n", load_rc, now_ms() - load_t0);
    if (load_rc != 1) {
      printf("-- FAIL libretro-demo-ordinary-load: load=%d directory-queries=%u content-path-logs=%u "
             "firmware-logs=%u reason=%s\n",
             load_rc, counts.system_directory_queries, counts.content_path_log_lines, counts.firmware_log_lines,
             last_log[0] == '\0' ? "unexpected" : last_log);
      api.deinit();
      (void)dlclose(handle);
      return 1;
    }
    reason = demo_live_run(&api, 0, 0u, 0u, 0u);
    if (reason != NULL) {
      printf("-- FAIL %s: directory-queries=%u content-path-logs=%u firmware-logs=%u callbacks=%u runs=%u\n", reason,
             counts.system_directory_queries, counts.content_path_log_lines, counts.firmware_log_lines,
             demo.callbacks, demo.run_calls);
      api.unload_game();
      api.deinit();
      (void)dlclose(handle);
      return 1;
    }
    api.unload_game();
    if (demo_run_unloaded(&api) == 0) {
      api.deinit();
      (void)dlclose(handle);
      return 1;
    }
    demo_reset();
    game.path = cart;
    load_t0 = now_ms();
    load_rc = api.load_game(&game);
    printf("-- libretro-demo-content-reload ordinary-reload=%d ms=%lld\n", load_rc, now_ms() - load_t0);
    if (load_rc != 1) {
      printf("-- FAIL libretro-demo-content-reload-load: load=%d directory-queries=%u content-path-logs=%u "
             "firmware-logs=%u reason=%s\n",
             load_rc, counts.system_directory_queries, counts.content_path_log_lines, counts.firmware_log_lines,
             last_log[0] == '\0' ? "unexpected" : last_log);
      api.deinit();
      (void)dlclose(handle);
      return 1;
    }
    reason = demo_live_run(&api, 0, 0u, 0u, 0u);
    if (reason != NULL) {
      printf("-- FAIL %s: directory-queries=%u content-path-logs=%u firmware-logs=%u callbacks=%u runs=%u\n", reason,
             counts.system_directory_queries, counts.content_path_log_lines, counts.firmware_log_lines,
             demo.callbacks, demo.run_calls);
      api.unload_game();
      api.deinit();
      (void)dlclose(handle);
      return 1;
    }
    printf("-- libretro-demo-content-reload result=pass sessions=2 one-init=1\n");
    api.unload_game();
    api.deinit();
    (void)dlclose(handle);
    return 0;
  }

  game.path = cart;
  if (strcmp(mode, "frame") != 0) {
    int rc;
    load_t0 = now_ms();
    load_rc = api.load_game(&game);
    printf("-- libretro-load rc=%d ms=%lld\n", load_rc, now_ms() - load_t0);
    if (load_rc != 1) {
      print_levels();
      printf("-- FAIL libretro-probe-load: the module refused the content (log lines=%d)\n", counts.log_lines);
      api.deinit();
      (void)dlclose(handle);
      return 1;
    }
    if (strcmp(mode, "av") == 0) {
      rc = mode_av(&api);
    } else if (strcmp(mode, "input") == 0) {
      probe_table table;
      probe_ids lit;
      if (!table_load(input_table, &table) || !ids_load(ivsn_literals, &lit)) {
        api.unload_game();
        api.deinit();
        (void)dlclose(handle);
        return 1;
      }
      rc = mode_input(&api, &lit, &table);
    } else {
      probe_ids lit;
      probe_ids st;
      probe_table table;
      if (!ids_load(ivsn_literals, &lit) || !ids_load(state_ids, &st) || !table_load(input_table, &table)) {
        api.unload_game();
        api.deinit();
        (void)dlclose(handle);
        return 1;
      }
      rc = mode_state(&api, &lit, &st, &table);
    }
    api.unload_game();
    api.deinit();
    (void)dlclose(handle);
    return rc;
  }

  load_t0 = now_ms();
  load_rc = api.load_game(&game);
  printf("-- libretro-load rc=%d ms=%lld\n", load_rc, now_ms() - load_t0);
  if (load_rc != 1) {
    print_levels();
    printf("-- FAIL libretro-probe-load: the module refused the content (log lines=%d)\n", counts.log_lines);
    api.deinit();
    (void)dlclose(handle);
    return 1;
  }
  api.run();
  /* Phase 31 review CR-03: a SECOND load while a game is loaded must refuse and must leave the first game
   * alive. The second run below is the liveness half: a module that cleared `loaded` on the refused load
   * delivers no second frame, so `reload=0` alone would pass on the broken artifact and `frames >= 2` is
   * what refuses it. */
  reload = api.load_game(&game);
  api.run();
  api.unload_game();
  api.deinit();
  (void)dlclose(handle);

  /* ONE line, printed from the counters, and the verdict is computed from the same numbers a reader sees. */
  print_levels();
  printf("-- libretro-frame frames=%u audio=%u api=%u reload=%d distinct=%u\n", counts.frames,
         counts.audio_frames, version, reload, counts.distinct);
  if (version != IVS_RETRO_API_VERSION || counts.frames < 2u) {
    printf("-- FAIL libretro-frame-empty: frames=%u api=%u (two runs must deliver two frames: a run that\n"
           "delivered nothing, or a refused second load that killed the first game, cannot pass)\n",
           counts.frames, version);
    return 1;
  }
  if (counts.null_frames != 0u) {
    printf("-- FAIL libretro-frame-null: %u video_refresh call(s) handed a NULL pixel pointer while this frontend\n"
           "never asked for a dupe\n",
           counts.null_frames);
    return 1;
  }
  if (counts.distinct < 2u) {
    printf("-- FAIL libretro-frame-blank: distinct=%u, so the delivered frame carried %s\n", counts.distinct,
           counts.distinct == 0u ? "no pixel at all" : "one repeated word and nothing else");
    return 1;
  }
  if (reload != 0) {
    printf("-- FAIL libretro-frame-reload: a second retro_load_game returned %d, so a loaded game was accepted\n"
           "again instead of being refused by name\n",
           reload);
    return 1;
  }
  if (!counts.named_grom) {
    printf("-- FAIL libretro-frame-grom-unnamed: the absent grom.bin was substituted without a named log line\n");
    return 1;
  }
  return 0;
}
