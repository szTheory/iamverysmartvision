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
 * THE MODES (plan 32-01, extended since; the ones described here, and usage() lists them all). Today's invocation and --refuse-format stay byte-identical; --mode defaults to
 * `frame`, so an old command line runs exactly what it ran before.
 *   --mode frame   the Phase 31 one-frame case, plus exactly one line: `-- libretro-system-info name=<n>
 *                  version=<v>` from the module's OWN answer, so 32-02's .info checker compares the metadata
 *                  file's cells to the built artifact's answer and not to a hand-typed cell.
 *   --mode av      `-- libretro-av base=<w>x<h> max=<w>x<h> aspect=<a> fps=<f> rate=<r>`, printed from what the
 *                  module filled. The case compares `base` to the RUNNER's own video.geometry for the same
 *                  profile - two programs, no new pin. fps and rate have no second reader in this tree, so the
 *                  case requires them finite and strictly positive and docs/libretro.md's unmeasured list says so.
 *   --mode input   all 31 rows driven THROUGH the module, comparing obs.input.words and nothing else.
 *   --mode options the core options (D-122): the declared variables, the controller word of every case of
 *                  data/expected/libretro-options.ids, its refusal log lines, descriptor labels and, per `visible`
 *                  row, every handed-over descriptor. Only the
 *                  options and stimulus columns are read here; tools/check/libretro-options.sh holds the verdict.
 *                  Every other mode answers no option value, so it stays an optionless frontend.
 *   --mode fault   a faulting cartridge: one video callback per run, the reason logged once per fault.
 *   --mode state   the savestate round-trip, its determinism, its liveness clause, the cross-build refusal and
 *                  the restored controller: a held button must reach obs.input.words on the frame after a load.
 *   --mode load-frames (plan 94-04, GRD-03): save S_k, run, load S_k, run, run for k = 0,1,2, then replay from S_0.
 *                  Every delivery is identified only by the SHA-256 of its 159x192 plane, so the loaded delivery
 *                  must equal the forward delivery byte for byte and a load that silently does nothing (the
 *                  `--load-standin skip` judge) is refused as `load-every-frame-ignored`.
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
 *   --mode <mode>                   default frame; usage() lists the modes
 *   --refuse-format                 answer SET_PIXEL_FORMAT with 0
 *   --input-table <path>            data/expected/libretro-input.ids        (--mode input, --mode state)
 *   --state-ids <path>              data/expected/libretro-state.ids        (--mode state)
 *   --options-ids <path>            data/expected/libretro-options.ids      (--mode options)
 *   --options-standin changed-default   answer every `-` case with ivs_start_button=key-1
 *   --ivsn-literals <path>          data/expected/ivsn-literals.ids         (--mode input, state, options, guest-readback)
 *   --mem-ids <path>                data/expected/libretro-mem.ids          (--mode guest-readback)
 *   --mapping-ids <path>            data/expected/mapping-profiles.ids      (--mode guest-readback lane default)
 *   --guest-lane inventory|default  the guest-readback lane: all 31 rows, or the mapping pin's 11
 *   --guest-standin pass|cached|constant|sector-off|wrong-base|stale|swap  the witness's defect injections
 *   --colour-names <path>           data/expected/colour-names.ids          (--mode colours)
 *   --colours-standin <kind>        old-table|swap-2-9|swap-4-5|swap-1-13|order-1-13|blank (--mode colours)
 *   --picture-scene <name>          delay|delay-zero|card-fgbg|card-cs      (--mode picture)
 *   --picture-standin <kind>        magenta|exposed-card|interior|delayed|card74|fgbg|ram-drop|short (--mode picture)
 *   --load-standin skip            skip the load in --mode load-frames: the ignored-load judge
 * Every path is an ARGUMENT, never a sibling-directory guess (T-31-10). An unknown option, a missing mode value
 * or a missing required path is a usage error naming the modes, exit 1 - never a silent `frame`.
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
#include <limits.h>
#include <stdbool.h>
#include <stdarg.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#include "common/ivs_sha256.h"
#include "frame_export.h"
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
  unsigned fault_log_lines;       /* lines naming a guest fault */
  unsigned refused_run_log_lines; /* lines refusing a retro_run */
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
#define DEMO_HEIGHT 192u
#define DEMO_IDLE_CALL 7u
#define DEMO_FIRST_CALL 8u
#define DEMO_HELD_CALL 11u
typedef struct demo_observation {
  unsigned callbacks;
  unsigned run_calls;
  unsigned per_call[DEMO_HELD_CALL + 1u];
  unsigned outside_callbacks;
  unsigned bad_geometry;
  unsigned null_frames;
  unsigned idle_witness;
  unsigned pressed_witness;
  unsigned held_witness;
  unsigned key1_samples;
  uint32_t idle_lamp0;
  uint32_t idle_port1;
  uint32_t idle_background;
  uint32_t pressed_lamp0;
  uint32_t held_lamp0;
  uint32_t held_port1;
  uint32_t held_background;
} demo_observation;
static demo_observation demo;
static unsigned demo_current_call;
static int demo_capture;
/* Set by the `late` stand-in: the state callback answers one call later, so the drawn change lands on call 9. The live
 * path and every other stand-in leave it 0. */
static int demo_late;

/* The last line the module wrote, kept whole so a mode can read the REASON the adapter named. The adapter prints
 * `the core refused the snapshot (IVS_REASON_<n>)`, which is the only channel a frontend has for it, and reading
 * it here is what makes a pinned reason an observation instead of an assertion. */
#define PROBE_LOG_LEN 512u
static char last_log[PROBE_LOG_LEN];

/* 1 when this frontend refuses SET_PIXEL_FORMAT, which is the WR-03 limb: a refusal the module logs before
 * it installs the log writer can never reach the frontend, and this is the only way to see the difference. */
static int refuse_format;

/* SET_INPUT_DESCRIPTORS (plan 65-03, DESC-03): the array the module answered with before init, and how many
 * descriptors it carried before the NULL `description` terminator. Captured in on_environment and read by
 * --mode descriptors, which prints it before init because that is when a frontend reads it. */
static const ivs_retro_input_descriptor *input_descriptors;
static unsigned input_descriptor_n;

/* The state callback's answer for --mode input. Inactive (all zeroes) for every other mode, so the frame, av and
 * state cases answer exactly what they answered before this mode existed. */
static int drive_active;
static int drive_joypad;
static unsigned drive_port;
static unsigned drive_id;
static int drive_x;
static int drive_y;

/* --mode analog (plan 65-02, DESC-02): the analog lane's own state. `analog_mode` makes the state callback
 * answer the left axis pair with the row's drive values whenever the module asks for the ANALOG device, and
 * counts those queries so the zero-under-NONE limb is a measurement rather than an absence. The stand-ins are
 * the probe's own injections: `never` answers 0, `always` reports every NONE-lane row as moved after the earlier
 * lanes proved a query happened, and `joypad-dead` answers 0 during the unset and JOYPAD lanes only (the
 * module that reads the stick under ANALOG alone, D-122). */
enum { ANALOG_STANDIN_PASS = 0, ANALOG_STANDIN_NEVER = 1, ANALOG_STANDIN_ALWAYS = 2, ANALOG_STANDIN_JOYPAD_DEAD = 3 };
static int analog_mode;
static int analog_dead; /* set while a lane's analog queries answer 0 under `joypad-dead` */
static int analog_standin = ANALOG_STANDIN_PASS;
static unsigned analog_queries;

/* --mode ports (D-122): every mapped row driven on controller port 1, then on port 0, then on port 1 again with
 * port 1 set to NONE. The stand-ins are the probe's own injections: `none` sets port 1 to NONE for the port-1
 * lane, and `port0-only` answers 0 to every query for a port other than 0, which is what a module that reads one
 * port would see. */
enum { PORTS_STANDIN_PASS = 0, PORTS_STANDIN_NONE = 1, PORTS_STANDIN_PORT0_ONLY = 2 };
static int ports_standin = PORTS_STANDIN_PASS;

/* --mode options (D-122): what this frontend answers for the core options. `options_answer` is the current
 * case's options column; the update flag is raised once per case. */
#define OPTION_KEYS_MAX 8u
#define OPTION_LONG_BYTES 300u
#define OPTION_DESCRIPTORS_MAX 128u
static int options_mode;
static const ivs_retro_variable *option_variables; /* the SET_VARIABLES array */
static const char *options_answer = "-";
/* --options-answer <k=v>: the answer --mode input/ports gives at LOAD, so a mode that must measure the
 * keypad-first scheme pins ivs_dpad_first=disabled explicitly instead of inheriting the D-pad-first default.
 * The gate widens GET_VARIABLE/GET_VARIABLE_UPDATE only; the state callback's option branch stays as it was,
 * because those modes' stimuli arrive through row_prepare's drive branch. */
static int options_answer_on;
static char option_value[OPTION_LONG_BYTES + 1u];
static int options_updated;
static const char *option_case_id = "-";
static unsigned option_joypad_mask;
static unsigned option_set_calls;
static unsigned option_get_calls;
static unsigned option_update_calls;
/* The last handed-over descriptors, COPIED at the hand-over: the module rewrites its array in place, so reading
 * its pointer later would not show whether it handed the new labels over. */
static ivs_retro_input_descriptor handed[OPTION_DESCRIPTORS_MAX];
static unsigned handed_n;

/* --mode guest-readback (plan 100-01, QGT-02, MAP-01, VAC-01): the guest's own sysram read-back. `guest_lane`
 * selects the inventory lane (the 31 rows of data/expected/libretro-input.ids) or the default lane (the mapping
 * pin's `row default` rows). The state callback's OPTION branch is LANE-AWARE: the default lane's stimuli arrive
 * through `option_stimulus` (option_joypad_mask), while the inventory lane's arrive through `row_prepare`
 * (drive_joypad/drive_id/drive_port), so only the default lane may enter the option branch. Widening the option
 * branch unconditionally would route the inventory lane into it, read option_joypad_mask == 0 and print
 * word=00FF for every joypad row - including KEY_1 - instead of 007E. `guest_standin` is the defect injection
 * the judge drives: pass, cached, constant, sector-off, wrong-base or stale (plan 100-02 adds swap, the
 * committed mutant that maps the lane-default D-pad UP row to DOWN and DOWN to UP). */
enum { GUEST_LANE_INVENTORY = 0, GUEST_LANE_DEFAULT = 1 };
enum {
  GUEST_STANDIN_PASS = 0,
  GUEST_STANDIN_CACHED = 1,
  GUEST_STANDIN_CONSTANT = 2,
  GUEST_STANDIN_SECTOR_OFF = 3,
  GUEST_STANDIN_WRONG_BASE = 4,
  GUEST_STANDIN_STALE = 5,
  GUEST_STANDIN_SWAP = 6
};
static int guest_mode;
static int guest_lane = GUEST_LANE_INVENTORY;
static int guest_standin = GUEST_STANDIN_PASS;

/* Answers one GET_VARIABLE from the current options column: `-` is no option (0), `null` is 1 with a NULL value,
 * otherwise the value of this key in the comma-joined list, `@long` being OPTION_LONG_BYTES `z`. */
static int option_get(ivs_retro_variable *v)
{
  const char *p = options_answer;
  size_t key_len;

  if (strcmp(p, "-") == 0) {
    return 0;
  }
  if (strcmp(p, "null") == 0) {
    v->value = NULL;
    return 1;
  }
  if (strncmp(p, "load:", 5u) == 0) {
    p += 5;
  }
  key_len = strlen(v->key);
  while (p != NULL && *p != '\0') {
    if (strncmp(p, v->key, key_len) == 0 && p[key_len] == '=') {
      const char *value = p + key_len + 1u;
      size_t n = strcspn(value, ",");
      if (n == 5u && strncmp(value, "@long", 5u) == 0) {
        memset(option_value, 'z', OPTION_LONG_BYTES);
        n = OPTION_LONG_BYTES;
      } else {
        if (n > OPTION_LONG_BYTES) {
          n = OPTION_LONG_BYTES;
        }
        memcpy(option_value, value, n);
      }
      option_value[n] = '\0';
      v->value = option_value;
      return 1;
    }
    p = strchr(p, ',');
    if (p != NULL) {
      p++;
    }
  }
  return 0;
}

/* One line per log line that names a declared option key. */
static void option_log(int level, const char *line)
{
  size_t i;
  for (i = 0u; option_variables != NULL && i < OPTION_KEYS_MAX && option_variables[i].key != NULL; i++) {
    if (strstr(line, option_variables[i].key) != NULL) {
      printf("-- libretro-option-log id=%s level=%d bytes=%u line=%s\n", option_case_id, level,
             (unsigned)strlen(line), line);
      return;
    }
  }
}

/* ---- Phase 58 objective observation (separate from the Phase 55 demo state) ----------- */
/* --mode objective sets demo_capture = 0, so the demo callback branches stay inert, and this
 * state records only what the objective judge reads: per-slot pixels at ids-named coordinates,
 * the callback/run/audio counts, and the bounded PCM capture. */
#define OBJ_RUNS 8u
#define OBJ_COORD_MAX 16u
#define OBJ_PCM_MAX 6408u
#define OBJ_KEY_LEN 64u

enum { OBJ_G_NONE = 0, OBJ_G_INITIAL, OBJ_G_CATCHER, OBJ_G_BEACON, OBJ_G_SCORE, OBJ_G_TITLE };

typedef struct obj_coord {
  unsigned slot;
  unsigned x;
  unsigned y;
  uint32_t expected;
  uint32_t got;
  int group;
  char key[OBJ_KEY_LEN];
} obj_coord;

typedef struct objective_observation {
  unsigned run_calls;
  unsigned video_callbacks;
  unsigned per_call[OBJ_RUNS];
  unsigned outside_callbacks;
  unsigned bad_geometry;
  unsigned null_frames;
  unsigned audio_batches;
  unsigned audio_frames;
  unsigned bad_audio;
  unsigned long batch_first[OBJ_RUNS];
  unsigned long batch_last[OBJ_RUNS];
  size_t pcm_frames;
  int16_t pcm[OBJ_PCM_MAX * 2u];
  unsigned memory_view;
} objective_observation;

static objective_observation obj;
static unsigned obj_current_call;
static int obj_capture;
static unsigned obj_width;
static unsigned obj_height;
static size_t obj_pitch_min;
static unsigned obj_batch_frames_max;
static obj_coord obj_coords[OBJ_COORD_MAX];
static unsigned obj_coord_n;

/* The colour judge's copy of the last delivered frame (plan 87-01, PIC-01). Bounded and static: the callback
 * copies only a frame whose geometry it has checked, and reads nothing else. */
#define COLOUR_WIDTH 159u
#define COLOUR_HEIGHT 192u
#define COLOUR_COUNT 16u
#define COLOUR_RUNS 4u
static uint32_t colour_frame[COLOUR_WIDTH * COLOUR_HEIGHT];
static int colour_capture;
static int colour_have;
static int colour_bad_geometry;

/* The load-every-frame limb's per-call plane hash (plan 94-04, GRD-03). The frame identity is the SHA-256 of the
 * delivered 159x192 XRGB plane and nothing else, so a mode that delivered a different frame cannot pass on a
 * callback count. The copy happens only after the geometry check, mirroring the colour capture: a pointer, width,
 * height or pitch this probe did not expect sets `load_bad_geometry` and returns BEFORE any indexing. */
static uint32_t load_frame[DEMO_WIDTH * DEMO_HEIGHT];
static uint8_t load_frame_sha[IVS_SHA256_DIGEST_BYTES];
static int load_frame_capture;
static unsigned load_frame_have;
static unsigned load_bad_geometry;

/* --mode capture-k (plan 96-01, CAP-03, D-96-02): the callback rung of the flicker protocol. It selects one
 * delivered frame by its 0-based delivery index (the same index the runner's slot header carries), maps every
 * delivered XRGB word back to a palette index through the module's ONE palette, hashes the selected frame's index
 * rows exactly as the runner does, and counts how many delivered frames are uniform (fewer than --distinct-min
 * distinct indices). The reverse map is built from ivs_frameppm_palette at mode start; a word that maps to no entry
 * and a duplicate palette triple are named findings, never a guess. The selected frame's copy is bounded static
 * storage, filled only after the geometry check. */
#define CAP_WIDTH 159u
#define CAP_HEIGHT 192u
static int cap_capture;
static unsigned cap_frame_index;
static unsigned cap_distinct_min;
static unsigned cap_delivered;
static unsigned cap_uniform;
static int cap_selected_seen;
static int cap_bad_geometry;
static int cap_bad_palette;
static int cap_blank;
static uint32_t cap_reverse[IVS_FRAMEPPM_PALETTE_ENTRIES];
static uint8_t cap_frame[CAP_WIDTH * CAP_HEIGHT];
/* The PCM limb is a mode-local buffer with its own cap, separate from OBJ_PCM_MAX, so --mode objective's
 * bounded capture does not move. An over-cap delivery is a named finding; the stream is never truncated and
 * then compared. */
static int cap_pcm_flag;
static int16_t *cap_pcm;
static size_t cap_pcm_cap;
static size_t cap_pcm_frames;
static int cap_pcm_overflow;

/* The six callbacks a frontend installs. Each counts what reached it, so "the module delivered nothing"
 * is a number and not an impression. */
static void on_video(const void *data, unsigned width, unsigned height, size_t pitch)
{
  int invalid_demo_geometry = 0;
  int invalid_obj_geometry = 0;
  if (cap_capture != 0) {
    const unsigned ordinal = cap_delivered;
    unsigned seen = 0u;
    cap_delivered++;
    if (data == NULL || width != CAP_WIDTH || height != CAP_HEIGHT ||
        pitch < (size_t)CAP_WIDTH * sizeof(uint32_t)) {
      /* Refuse BEFORE indexing: a wrong width, height or pitch is a delivery finding, never a read. */
      cap_bad_geometry = 1;
      return;
    }
    {
      const uint8_t *base = (const uint8_t *)data;
      const int selected = ordinal == cap_frame_index ? 1 : 0;
      unsigned y;
      if (selected != 0) {
        cap_selected_seen = 1;
      }
      for (y = 0u; y < CAP_HEIGHT; y++) {
        unsigned x;
        for (x = 0u; x < CAP_WIDTH; x++) {
          uint32_t word = 0u;
          unsigned e;
          memcpy(&word, base + (size_t)y * pitch + (size_t)x * sizeof word, sizeof word);
          for (e = 0u; e < IVS_FRAMEPPM_PALETTE_ENTRIES; e++) {
            if (cap_reverse[e] == word) {
              break;
            }
          }
          if (e == IVS_FRAMEPPM_PALETTE_ENTRIES) {
            /* An XRGB word the module's own palette cannot produce: the reverse map is wrong or the module
             * changed its converter. A named finding, never a guess at an index. */
            cap_bad_palette = 1;
            return;
          }
          seen |= 1u << e;
          if (selected != 0) {
            /* Entry 16 is the blank value. The hash below carries only digits 0..15, so a blank in the selected
             * frame is a named finding rather than a silent 16 in a comparison. */
            if (e == IVS_FRAMEPPM_PALETTE_ENTRIES - 1u) {
              cap_blank = 1;
            }
            cap_frame[(size_t)y * CAP_WIDTH + x] = (uint8_t)e;
          }
        }
      }
      {
        unsigned bits = seen;
        unsigned distinct = 0u;
        while (bits != 0u) {
          distinct += bits & 1u;
          bits >>= 1u;
        }
        if (distinct < cap_distinct_min) {
          cap_uniform++;
        }
      }
    }
    return;
  }
  if (load_frame_capture != 0) {
    if (data == NULL || width != DEMO_WIDTH || height != DEMO_HEIGHT ||
        pitch < (size_t)DEMO_WIDTH * sizeof(uint32_t)) {
      load_bad_geometry = 1;
      return;
    }
    {
      unsigned row;
      for (row = 0u; row < DEMO_HEIGHT; row++) {
        memcpy(load_frame + (size_t)row * DEMO_WIDTH, (const uint8_t *)data + (size_t)row * pitch,
               (size_t)DEMO_WIDTH * sizeof(uint32_t));
      }
      ivs_sha256_digest((const uint8_t *)load_frame, sizeof load_frame, load_frame_sha);
      load_frame_have = 1;
    }
    return;
  }
  if (colour_capture != 0) {
    if (data == NULL || width != COLOUR_WIDTH || height != COLOUR_HEIGHT ||
        pitch < (size_t)COLOUR_WIDTH * sizeof(uint32_t)) {
      colour_bad_geometry = 1;
      return;
    }
    {
      unsigned row;
      for (row = 0u; row < COLOUR_HEIGHT; row++) {
        memcpy(colour_frame + (size_t)row * COLOUR_WIDTH, (const uint8_t *)data + (size_t)row * pitch,
               (size_t)COLOUR_WIDTH * sizeof(uint32_t));
      }
      colour_have = 1;
    }
  }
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
        memcpy(&lamp0, base + 70u * pitch + 51u * sizeof(uint32_t), sizeof lamp0);
        memcpy(&port1, base + 118u * pitch + 107u * sizeof(uint32_t), sizeof port1);
        memcpy(&background, base + 90u * pitch + 50u * sizeof(uint32_t), sizeof background);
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
      } else if (ordinal == DEMO_FIRST_CALL) {
        /* The first retro_run after the poll answers (call 7 is idle) must already draw the pressed word: a press
         * that lands one frame late shows the idle word here. */
        memcpy(&lamp0, base + 70u * pitch + 51u * sizeof(uint32_t), sizeof lamp0);
        demo.pressed_witness++;
        demo.pressed_lamp0 = lamp0;
      }
    }
  }
  if (obj_capture != 0) {
    const unsigned ordinal = obj_current_call;
    obj.video_callbacks++;
    if (ordinal >= OBJ_RUNS) {
      obj.outside_callbacks++;
    } else {
      obj.per_call[ordinal]++;
    }
    if (data == NULL) {
      obj.null_frames++;
    } else if (width != obj_width || height != obj_height || pitch < obj_pitch_min) {
      /* Refuse BEFORE indexing: a wrong width, height or pitch is a delivery finding, never a read. */
      obj.bad_geometry++;
      invalid_obj_geometry = 1;
    } else {
      const uint8_t *base = (const uint8_t *)data;
      unsigned ci;
      for (ci = 0u; ci < obj_coord_n; ci++) {
        if (obj_coords[ci].slot == ordinal) {
          memcpy(&obj_coords[ci].got,
                 base + (size_t)obj_coords[ci].y * pitch + (size_t)obj_coords[ci].x * sizeof(uint32_t),
                 sizeof(uint32_t));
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
  if (invalid_demo_geometry != 0 || invalid_obj_geometry != 0) {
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
  if (cap_capture != 0 && cap_pcm_flag != 0) {
    /* Validate the pointer, the frame count and the frames*2 extent BEFORE the copy. A malformed batch and a
     * batch or running total above the mode-local cap are the same named finding; the stream is never
     * truncated into a summary. A zero-frame batch is a legitimate no-op. */
    if (data == NULL) {
      if (frames != 0u) {
        cap_pcm_overflow = 1;
      }
    } else if (frames != 0u) {
      if (frames > SIZE_MAX / 2u || frames > cap_pcm_cap - cap_pcm_frames) {
        cap_pcm_overflow = 1;
      } else {
        memcpy(&cap_pcm[cap_pcm_frames * 2u], data, frames * 2u * sizeof(int16_t));
        cap_pcm_frames += frames;
      }
    }
    counts.audio_frames += (unsigned)frames;
    return frames;
  }
  if (obj_capture != 0) {
    unsigned long first = (unsigned long)obj.audio_frames;
    unsigned long b = (unsigned long)obj.audio_batches;
    obj.audio_batches++;
    /* Validate the data pointer, the frame count and the frames*2 extent BEFORE the stereo loop. A
     * zero, oversized or over-cap batch is a delivery finding, never a read. */
    if (data == NULL || frames == 0u || frames > (size_t)obj_batch_frames_max || frames > SIZE_MAX / 2u ||
        obj.pcm_frames + frames > (size_t)OBJ_PCM_MAX) {
      obj.bad_audio++;
    } else {
      if (b < (unsigned long)OBJ_RUNS) {
        obj.batch_first[b] = first;
        obj.batch_last[b] = first + (unsigned long)frames - 1u;
      }
      memcpy(&obj.pcm[obj.pcm_frames * 2u], data, frames * 2u * sizeof(int16_t));
      obj.pcm_frames += frames;
    }
    obj.audio_frames += (unsigned)frames;
  }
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
    if (demo_current_call > DEMO_IDLE_CALL + (demo_late != 0 ? 1u : 0u)) {
      demo.key1_samples++;
      return (int16_t)1;
    }
    return (int16_t)0;
  }
  if (analog_mode != 0) {
    /* The analog lane answers the left axis pair whenever the module asks for the ANALOG device, and counts the
     * query. The answer is gated on drive_active only so the clearing frame returns the cached word to zero.
     * The device test is what keeps a legitimate joypad read of id 0 (JOYPAD_B) or id 1 (JOYPAD_Y) from being
     * mistaken for an axis read: the two id spaces alias, so an answer that ignored `device` would light a
     * keypad bit on every JOYPAD-lane row and make the zero limb vacuous. */
    if (device == IVS_RETRO_DEVICE_ANALOG && index == IVS_RETRO_DEVICE_INDEX_ANALOG_LEFT &&
        (id == IVS_RETRO_DEVICE_ID_ANALOG_X || id == IVS_RETRO_DEVICE_ID_ANALOG_Y)) {
      analog_queries++;
      if (drive_active == 0 || port != drive_port || analog_standin == ANALOG_STANDIN_NEVER || analog_dead != 0) {
        return (int16_t)0;
      }
      return id == IVS_RETRO_DEVICE_ID_ANALOG_X ? (int16_t)drive_x : (int16_t)drive_y;
    }
    return (int16_t)0;
  }
  if (drive_active == 0) {
    return (int16_t)0;
  }
  if (options_mode != 0 || (guest_mode != 0 && guest_lane == GUEST_LANE_DEFAULT)) {
    /* One case presses any number of port-0 buttons and may push the left stick at the same time. */
    if (port == 0u && device == IVS_RETRO_DEVICE_JOYPAD && index == 0u) {
      return id < 16u && ((option_joypad_mask >> id) & 1u) != 0u ? (int16_t)1 : (int16_t)0;
    }
    if (port == 0u && device == IVS_RETRO_DEVICE_ANALOG && index == IVS_RETRO_DEVICE_INDEX_ANALOG_LEFT) {
      return id == IVS_RETRO_DEVICE_ID_ANALOG_X ? (int16_t)drive_x : (int16_t)drive_y;
    }
    return (int16_t)0;
  }
  if (ports_standin == PORTS_STANDIN_PORT0_ONLY && port != 0u) {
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
  if (strstr(line, "guest fault: IVS_CPU_FAULT_") != NULL) {
    counts.fault_log_lines++;
  }
  if (strstr(line, "retro_run refused") != NULL) {
    counts.refused_run_log_lines++;
  }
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
  if (options_mode != 0 || guest_mode != 0) {
    option_log(level, line);
  }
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
 * including SET_SUPPORT_NO_GAME, and 0 for everything else. SET_VARIABLES is taken in every mode; the option
 * values are answered in --mode options alone, so every other mode is a frontend with no options. */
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
    case IVS_RETRO_ENVIRONMENT_SET_INPUT_DESCRIPTORS: {
      const ivs_retro_input_descriptor *d = (const ivs_retro_input_descriptor *)data;
      unsigned n = 0u;
      if (d == NULL) {
        return 0;
      }
      /* The array is NULL-terminated by `description`; the terminator is not a descriptor. Answer 1: this
       * frontend took the command, which is what a module is entitled to know. */
      while (d[n].description != NULL) {
        n++;
      }
      input_descriptors = d;
      input_descriptor_n = n;
      handed_n = n < OPTION_DESCRIPTORS_MAX ? n : OPTION_DESCRIPTORS_MAX;
      memcpy(handed, d, (size_t)handed_n * sizeof handed[0]);
      return 1;
    }
    case IVS_RETRO_ENVIRONMENT_SET_VARIABLES:
      if (data == NULL) {
        return 0;
      }
      option_variables = (const ivs_retro_variable *)data;
      option_set_calls++;
      return 1;
    case IVS_RETRO_ENVIRONMENT_GET_VARIABLE:
      if ((options_mode == 0 && guest_mode == 0 && options_answer_on == 0) || data == NULL) {
        return 0;
      }
      option_get_calls++;
      return option_get((ivs_retro_variable *)data);
    case IVS_RETRO_ENVIRONMENT_GET_VARIABLE_UPDATE:
      if ((options_mode == 0 && guest_mode == 0 && options_answer_on == 0) || data == NULL) {
        return 0;
      }
      option_update_calls++;
      *(bool *)data = options_updated != 0;
      options_updated = 0;
      return 1;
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

/* --mode descriptors (plan 65-03, DESC-03): print the SET_INPUT_DESCRIPTORS array the module answered with
 * from retro_set_environment, BEFORE init. The `n=` line is the probe's own count (the NULL `description`
 * terminator excluded); the runner reads both it and the pin's mapped-row count and requires them equal. */
static int mode_descriptors(void)
{
  unsigned i;

  printf("-- libretro-descriptors n=%u\n", input_descriptor_n);
  if (input_descriptors != NULL) {
    for (i = 0u; i < input_descriptor_n; i++) {
      const ivs_retro_input_descriptor *d = &input_descriptors[i];
      if (d->description == NULL) {
        break;
      }
      printf("-- libretro-descriptor port=%u device=%u index=%u id=%u label=%s\n", d->port, d->device, d->index,
             d->id, d->description);
    }
  }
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

/* Anchors the MEM section against the committed literals and the companion pin (plan 100-01, T-100-02). The
 * absolute offsets are READ from ivsn-literals.ids; the companion pin holds only the facts that file does not.
 * Every field is checked before any offset is used: a mismatch is named and no row is read. `word_base` is the
 * first byte of sysram[0]; `addr_lo` and `words` are the profile's $0200 and 512. */
static int anchor_mem(const uint8_t *snap, size_t len, const probe_ids *lit, const probe_ids *mem, size_t *sec_off,
                      size_t *word_base, size_t *addr_lo, size_t *words, const char *token)
{
  unsigned long total = 0u;
  unsigned long soff = 0u;
  unsigned long base = 0u;
  unsigned long lo = 0u;
  unsigned long count = 0u;
  unsigned long domain = 0u;
  unsigned long gate = 0u;
  unsigned long addr = 0u;
  unsigned long want_off = 0u;
  size_t derived;
  uint8_t prefix[64];
  size_t prefix_len = 0u;
  const char *hex = ids_get(lit, "header-prefix-hex");

  if (!ids_uint(lit, "total-bytes", &total) || !ids_uint(lit, "section-offset.mem", &soff) ||
      !ids_uint(mem, "sysram-word-base", &base) || !ids_uint(mem, "sysram-address-lo", &lo) ||
      !ids_uint(mem, "sysram-words", &count) || !ids_uint(mem, "mem-domain", &domain) ||
      !ids_uint(mem, "mem-gate-open-count", &gate) || !ids_uint(mem, "witness-word-address", &addr) ||
      !ids_uint(mem, "witness-word-offset", &want_off)) {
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
  if ((size_t)soff + 19u > len) {
    printf("-- FAIL %s: section-offset.mem=%lu is past the buffer\n", token, soff);
    return 0;
  }
  if (memcmp(snap + soff, "IVSD", 4u) != 0) {
    printf("-- FAIL %s: no IVSD frame at section-offset.mem=%lu\n", token, soff);
    return 0;
  }
  if ((unsigned long)snap[soff + 4u] != domain) {
    printf("-- FAIL %s: the MEM frame's domain is %u, not %lu\n", token, (unsigned)snap[soff + 4u], domain);
    return 0;
  }
  if (snap[soff + 5u] != 0u || snap[soff + 6u] != 1u) {
    printf("-- FAIL %s: the MEM frame's version is not 00 01\n", token);
    return 0;
  }
  if ((unsigned long)be32(snap + soff + 7u) != gate) {
    printf("-- FAIL %s: the gate_open row count is %lu, not %lu\n", token, (unsigned long)be32(snap + soff + 7u),
           gate);
    return 0;
  }
  if ((unsigned long)be32(snap + soff + 15u) != count) {
    printf("-- FAIL %s: the sysram row count is %lu, not %lu\n", token, (unsigned long)be32(snap + soff + 15u),
           count);
    return 0;
  }
  if ((size_t)soff + 19u != (size_t)base) {
    printf("-- FAIL %s: section-offset.mem %lu + 19 is not sysram-word-base %lu\n", token, soff, base);
    return 0;
  }
  /* The anchored frame claims `count` two-byte rows starting at `base`; a snapshot shorter than that
   * would make every sysram_word_read below an out-of-bounds read. Refuse it before any read. */
  if (count == 0u || (size_t)base + 2u * (size_t)count > len) {
    printf("-- FAIL %s: sysram rows run past the buffer (base %lu + 2*count %lu > len %u)\n", token, base, count,
           (unsigned)len);
    return 0;
  }
  if (guest_standin == GUEST_STANDIN_WRONG_BASE) {
    /* The old formula the stand-in injects: read at the section base plus twice the address. If it happens
     * to equal the anchored offset the stand-in changed nothing, so the limb refuses itself by name. */
    const size_t mem_off = (size_t)soff;
    derived = mem_off + 19u + 2u * (size_t)addr;
    if (derived == (size_t)want_off) {
      printf("-- FAIL libretro-guest-readback-standin-vacuous: the wrong-base formula equals the anchored offset\n");
      return 0;
    }
  } else {
    derived = (size_t)base + 2u * (((size_t)addr - (size_t)lo) & ((size_t)count - 1u));
  }
  if (derived != (size_t)want_off) {
    printf("-- FAIL %s: derived witness offset %lu != witness-word-offset %lu\n", token, (unsigned long)derived,
           want_off);
    return 0;
  }
  *sec_off = (size_t)soff;
  *word_base = (size_t)base;
  *addr_lo = (size_t)lo;
  *words = (size_t)count;
  return 1;
}

/* The byte offset of the sysram word at `addr`: index = (addr - lo) & (words - 1), then 2 bytes per word. The
 * mask is the profile's own wrap, never the old base-plus-twice-the-address formula (which reads outside the row). */
static size_t sysram_word(size_t word_base, size_t addr_lo, size_t words, unsigned addr)
{
  const size_t index = ((size_t)addr - addr_lo) & (words - 1u);
  return word_base + 2u * index;
}

/* The guest's word at `addr`, big-endian, from an anchored snapshot. */
static unsigned sysram_word_read(const uint8_t *snap, size_t word_base, size_t addr_lo, size_t words, unsigned addr)
{
  const size_t off = sysram_word(word_base, addr_lo, words, addr);
  return ((unsigned)snap[off] << 8) | (unsigned)snap[off + 1u];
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
  /* The drive names ANALOG on port 0: the module reads the joypad bindings and the disc there, so the 15 joypad
   * rows and the 16 analog rows both reach obs.input.words. JOYPAD reads the same set (D-122). */
  api->set_controller_port_device(0u, IVS_RETRO_DEVICE_ANALOG);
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

/* ---- The analog mode (plan 65-02, DESC-02) ------------------------------------------- */

/* 1 when this table row is a mapped analog (disc) row. */
static int analog_row_is(const probe_row *r)
{
  return strncmp(r->fid, "analog:", 7u) == 0 && strcmp(r->state, "mapped") == 0;
}

/* Drives every mapped analog row once and returns the number whose controller word moved. `force` is the
 * `always` stand-in: when set, every row counts as moved without reading the bytes - the probe's own
 * injection, reported only after the ANALOG lane proved the module issued analog queries. */
static unsigned analog_lane(const probe_api *api, const probe_table *table, const uint8_t *s0, uint8_t *sa,
                            uint8_t *si, size_t len, size_t row_off, size_t row_bytes, int force, int *ok)
{
  unsigned moved = 0u;
  size_t i;

  for (i = 0u; i < table->n; i++) {
    const probe_row *r = &table->row[i];
    if (!analog_row_is(r)) {
      continue;
    }
    if (!api->unserialize(s0, len)) {
      printf("-- FAIL libretro-analog: row=%u (the neutral snapshot was refused)\n", (unsigned)(i + 1u));
      *ok = 0;
      continue;
    }
    drive_active = 0;
    analog_mode = 1;
    api->run();
    if (!api->serialize(sa, len)) {
      printf("-- FAIL libretro-analog: row=%u (the before-snapshot was refused)\n", (unsigned)(i + 1u));
      *ok = 0;
      continue;
    }
    if (!row_prepare(r)) {
      drive_active = 0;
      printf("-- FAIL libretro-analog: row=%u (the row names an input the callback cannot answer)\n",
             (unsigned)(i + 1u));
      *ok = 0;
      continue;
    }
    analog_mode = 1;
    api->run();
    drive_active = 0;
    if (!api->serialize(si, len)) {
      printf("-- FAIL libretro-analog: row=%u (the after-snapshot was refused)\n", (unsigned)(i + 1u));
      *ok = 0;
      continue;
    }
    if (force != 0 || memcmp(sa + row_off, si + row_off, row_bytes) != 0) {
      moved++;
    }
  }
  return moved;
}

/* --mode analog: drive every disc direction before any setter call (the "unset" lane, a frontend that never
 * names a device), prove the device accept/refuse contract on the log, then drive the directions under ANALOG and
 * JOYPAD, which must all move, and under NONE, where none may (D-122). */
static int mode_analog(const probe_api *api, const probe_ids *lit, const probe_table *table)
{
  size_t len;
  uint8_t *s0 = NULL;
  uint8_t *sa = NULL;
  uint8_t *si = NULL;
  size_t sec_off = 0u;
  size_t row_off = 0u;
  size_t row_bytes = 0u;
  unsigned analog = 0u;
  unsigned nonzero;
  unsigned unset_moved;
  unsigned joypad_moved;
  unsigned none_moved;
  unsigned none_zero;
  int accept;
  int refuse;
  size_t i;
  int ok = 1;

  for (i = 0u; i < table->n; i++) {
    if (analog_row_is(&table->row[i])) {
      analog++;
    }
  }
  len = api->serialize_size();
  if (len == 0u) {
    printf("-- FAIL libretro-analog: the module reports a snapshot size of 0\n");
    return 1;
  }
  s0 = (uint8_t *)malloc(len);
  sa = (uint8_t *)malloc(len);
  si = (uint8_t *)malloc(len);
  if (s0 == NULL || sa == NULL || si == NULL) {
    printf("-- FAIL libretro-analog: no storage for the three snapshot buffers\n");
    free(s0);
    free(sa);
    free(si);
    return 1;
  }
  if (!api->serialize(s0, len)) {
    printf("-- FAIL libretro-analog: the module refused the neutral snapshot\n");
    goto out;
  }
  if (!anchor_input(s0, len, lit, &sec_off, &row_off, &row_bytes, "libretro-analog-anchor")) {
    goto out;
  }
  /* The UNSET lane, first: no setter has been called, so the module is on its own default device. */
  analog_mode = 1;
  analog_dead = analog_standin == ANALOG_STANDIN_JOYPAD_DEAD ? 1 : 0;
  unset_moved = analog_lane(api, table, s0, sa, si, len, row_off, row_bytes, 0, &ok);
  analog_dead = 0;
  /* Accept/refuse, proved on the frontend's log: an accepted ANALOG logs nothing, while any id outside the
   * accepted set is refused by name with the refused number and the accepted set. */
  last_log[0] = '\0';
  api->set_controller_port_device(0u, IVS_RETRO_DEVICE_ANALOG);
  accept = strstr(last_log, "refused 5") == NULL ? 1 : 0;
  last_log[0] = '\0';
  api->set_controller_port_device(0u, 9999u);
  refuse = (strstr(last_log, "refused 9999") != NULL && strstr(last_log, "NONE(0)") != NULL &&
            strstr(last_log, "JOYPAD(1)") != NULL && strstr(last_log, "ANALOG(5)") != NULL)
               ? 1
               : 0;
  /* The ANALOG lane: every disc direction must move its port's word. */
  api->set_controller_port_device(0u, IVS_RETRO_DEVICE_ANALOG);
  analog_mode = 1;
  nonzero = analog_lane(api, table, s0, sa, si, len, row_off, row_bytes, 0, &ok);
  /* JOYPAD: the stick is read here too, so every direction must move. */
  api->set_controller_port_device(0u, IVS_RETRO_DEVICE_JOYPAD);
  analog_dead = analog_standin == ANALOG_STANDIN_JOYPAD_DEAD ? 1 : 0;
  joypad_moved = analog_lane(api, table, s0, sa, si, len, row_off, row_bytes, 0, &ok);
  analog_dead = 0;
  /* NONE: the port is unplugged, so nothing is read at all. */
  api->set_controller_port_device(0u, IVS_RETRO_DEVICE_NONE);
  none_moved = analog_lane(api, table, s0, sa, si, len, row_off, row_bytes,
                           analog_standin == ANALOG_STANDIN_ALWAYS && analog_queries > 0u, &ok);
  none_zero = analog - none_moved;
  if (accept != 1 || refuse != 1 || nonzero != analog || unset_moved != analog || joypad_moved != analog ||
      none_zero != analog) {
    ok = 0;
  }
  printf("-- libretro-analog accept=%d refuse=%d analog=%u nonzero=%u unset_moved=%u joypad_moved=%u none_zero=%u\n",
         accept, refuse, analog, nonzero, unset_moved, joypad_moved, none_zero);
out:
  analog_mode = 0;
  drive_active = 0;
  free(s0);
  free(sa);
  free(si);
  return ok == 1 ? 0 : 1;
}

/* The counts one --mode ports lane adds to: `target` presses that moved the pressed port's word, `cross` that
 * moved the other of words 0 and 1, `upper` that moved word 2 or 3. */
typedef struct ports_tally {
  unsigned target;
  unsigned cross;
  unsigned upper;
} ports_tally;

/* Presses every mapped row once on `port` and compares the four controller words before and after. */
static void ports_lane(const probe_api *api, const probe_table *table, const uint8_t *s0, uint8_t *sa, uint8_t *si,
                       size_t len, size_t row_off, unsigned port, ports_tally *t, int *ok)
{
  size_t i;

  memset(t, 0, sizeof *t);
  for (i = 0u; i < table->n; i++) {
    const probe_row *r = &table->row[i];
    unsigned changed[4];
    unsigned w;
    if (strcmp(r->state, "mapped") != 0) {
      continue;
    }
    if (!api->unserialize(s0, len)) {
      printf("-- FAIL libretro-ports: row=%u (the neutral snapshot was refused)\n", (unsigned)(i + 1u));
      *ok = 0;
      continue;
    }
    drive_active = 0;
    api->run();
    if (!api->serialize(sa, len)) {
      printf("-- FAIL libretro-ports: row=%u (the before-snapshot was refused)\n", (unsigned)(i + 1u));
      *ok = 0;
      continue;
    }
    if (!row_prepare(r)) {
      drive_active = 0;
      printf("-- FAIL libretro-ports: row=%u (the row names an input the callback cannot answer)\n",
             (unsigned)(i + 1u));
      *ok = 0;
      continue;
    }
    drive_port = port; /* the table is the port-0 template; the lane names the port it presses */
    api->run();
    drive_active = 0;
    if (!api->serialize(si, len)) {
      printf("-- FAIL libretro-ports: row=%u (the after-snapshot was refused)\n", (unsigned)(i + 1u));
      *ok = 0;
      continue;
    }
    /* The row is a u32 count and then four u32 words. */
    for (w = 0u; w < 4u; w++) {
      size_t off = row_off + 4u + 4u * (size_t)w;
      changed[w] = be32(sa + off) != be32(si + off) ? 1u : 0u;
    }
    t->target += changed[port];
    t->cross += changed[port == 0u ? 1u : 0u];
    t->upper += (changed[2] | changed[3]);
  }
}

/* --mode ports: port 1 drives controller word 1 and port 0 word 0, neither moves another word, and a NONE port 1
 * moves nothing (D-122). */
static int mode_ports(const probe_api *api, const probe_ids *lit, const probe_table *table)
{
  size_t len;
  uint8_t *s0 = NULL;
  uint8_t *sa = NULL;
  uint8_t *si = NULL;
  size_t sec_off = 0u;
  size_t row_off = 0u;
  size_t row_bytes = 0u;
  ports_tally one;
  ports_tally zero;
  ports_tally off;
  unsigned rows = 0u;
  unsigned cross;
  unsigned upper;
  size_t i;
  int ok = 1;

  for (i = 0u; i < table->n; i++) {
    if (strcmp(table->row[i].state, "mapped") == 0) {
      rows++;
    }
  }
  len = api->serialize_size();
  if (len == 0u) {
    printf("-- FAIL libretro-ports: the module reports a snapshot size of 0\n");
    return 1;
  }
  s0 = (uint8_t *)malloc(len);
  sa = (uint8_t *)malloc(len);
  si = (uint8_t *)malloc(len);
  if (s0 == NULL || sa == NULL || si == NULL) {
    printf("-- FAIL libretro-ports: no storage for the three snapshot buffers\n");
    free(s0);
    free(sa);
    free(si);
    return 1;
  }
  if (!api->serialize(s0, len)) {
    printf("-- FAIL libretro-ports: the module refused the neutral snapshot\n");
    ok = 0;
    goto out;
  }
  if (!anchor_input(s0, len, lit, &sec_off, &row_off, &row_bytes, "libretro-ports-anchor")) {
    ok = 0;
    goto out;
  }
  if (ports_standin == PORTS_STANDIN_NONE) {
    api->set_controller_port_device(1u, IVS_RETRO_DEVICE_NONE);
  }
  ports_lane(api, table, s0, sa, si, len, row_off, 1u, &one, &ok);
  ports_lane(api, table, s0, sa, si, len, row_off, 0u, &zero, &ok);
  api->set_controller_port_device(1u, IVS_RETRO_DEVICE_NONE);
  ports_lane(api, table, s0, sa, si, len, row_off, 1u, &off, &ok);
  cross = one.cross + zero.cross + off.cross;
  upper = one.upper + zero.upper + off.upper;
  if (rows == 0u || zero.target != rows || one.target != rows || cross != 0u || upper != 0u || off.target != 0u) {
    ok = 0;
  }
  printf("-- libretro-ports rows=%u port0=%u port1=%u cross=%u upper=%u none=%u\n", rows, zero.target, one.target,
         cross, upper, off.target);
out:
  drive_active = 0;
  free(s0);
  free(sa);
  free(si);
  return ok == 1 ? 0 : 1;
}

/* ---- The options mode (plan 75-02, CTL-01, CTL-03) ----------------------------------- */

/* Sets the stimulus column on the state callback: joypad names and `stick:<x>:<y>`, `+`-joined. 1 on success. */
static int option_stimulus(char *s)
{
  char *p = s;

  option_joypad_mask = 0u;
  drive_x = 0;
  drive_y = 0;
  while (p != NULL) {
    char *next = strchr(p, '+');
    if (next != NULL) {
      *next = '\0';
      next++;
    }
    if (strncmp(p, "stick:", 6u) == 0) {
      char *end = NULL;
      drive_x = (int)strtol(p + 6, &end, 10);
      if (end == NULL || *end != ':') {
        return 0;
      }
      drive_y = (int)strtol(end + 1, NULL, 10);
    } else {
      const int id = button_id(p);
      if (id < 0) {
        return 0;
      }
      option_joypad_mask |= 1u << (unsigned)id;
    }
    p = next;
  }
  return 1;
}

/* Prints what the module declared, then drives every `case`, `label` and `visible` row of the options pin. A case answers
 * its options, raises the update flag once (or reloads, for `load:`), restores the neutral snapshot, runs a
 * clearing frame and a driven frame, and prints controller word 0. */
static int mode_options(const probe_api *api, const probe_ids *lit, const char *pin,
                        const ivs_retro_game_info *game, const char *standin)
{
  FILE *f = NULL;
  uint8_t *s0 = NULL;
  uint8_t *si = NULL;
  size_t len;
  size_t sec_off = 0u;
  size_t row_off = 0u;
  size_t row_bytes = 0u;
  char line[512];
  size_t i;
  int rc = 1;

  if (option_variables == NULL) {
    printf("-- FAIL libretro-options: the module declared no variables\n");
    return 1;
  }
  for (i = 0u; i < OPTION_KEYS_MAX && option_variables[i].key != NULL; i++) {
    const char *values = option_variables[i].value == NULL ? NULL : strstr(option_variables[i].value, "; ");
    printf("-- libretro-option-decl key=%s values=%s\n", option_variables[i].key,
           values == NULL ? "" : values + 2);
  }
  len = api->serialize_size();
  s0 = len == 0u ? NULL : (uint8_t *)malloc(len);
  si = len == 0u ? NULL : (uint8_t *)malloc(len);
  if (s0 == NULL || si == NULL || !api->serialize(s0, len)) {
    printf("-- FAIL libretro-options: no neutral snapshot\n");
    goto out;
  }
  if (!anchor_input(s0, len, lit, &sec_off, &row_off, &row_bytes, "libretro-options-anchor")) {
    goto out;
  }
  f = fopen(pin, "r");
  if (f == NULL) {
    printf("-- FAIL libretro-options: cannot read %s\n", pin);
    goto out;
  }
  while (fgets(line, (int)sizeof line, f) != NULL) {
    char *kind = strtok(line, " \t\n");
    char *first;
    char *second;
    char *third;

    if (kind == NULL ||
        (strcmp(kind, "case") != 0 && strcmp(kind, "label") != 0 && strcmp(kind, "visible") != 0)) {
      continue;
    }
    first = strtok(NULL, " \t\n");
    second = strtok(NULL, " \t\n");
    third = strtok(NULL, " \t\n");
    if (kind[0] == 'v' && first != NULL && second != NULL) {
      /* <id> <options>: every descriptor handed over under these options. */
      unsigned n;
      drive_active = 0;
      option_case_id = "visible";
      options_answer = second;
      options_updated = 1;
      api->run();
      for (n = 0u; n < handed_n; n++) {
        printf("-- libretro-option-desc set=%s port=%u label=%s\n", first, handed[n].port, handed[n].description);
      }
      continue;
    }
    if (first == NULL || second == NULL || third == NULL) {
      printf("-- FAIL libretro-options: a %s row with too few columns\n", kind);
      goto out;
    }
    drive_active = 0;
    if (strcmp(kind, "label") == 0) {
      /* <options> <joypad name> <control_name>: the control name is the checker's column. */
      const int id = button_id(second);
      unsigned n;
      option_case_id = "label";
      options_answer = first;
      options_updated = 1;
      api->run();
      for (n = 0u; n < handed_n; n++) {
        if (handed[n].port == 0u && handed[n].device == IVS_RETRO_DEVICE_JOYPAD && (int)handed[n].id == id) {
          printf("-- libretro-option-label options=%s button=%s label=%s\n", first, second, handed[n].description);
          break;
        }
      }
      continue;
    }
    /* <id> <options> <stimulus> <expect>: the expect column is never read. */
    option_case_id = first;
    /* A stand-in answers every `-` case: `changed-default` moves the START role, `disabled-default` answers
     * the D-pad option so the no-option D-pad cases measure the keypad-first scheme and must be refused. */
    if (strcmp(second, "-") == 0 && standin != NULL) {
      options_answer = strcmp(standin, "disabled-default") == 0 ? "ivs_dpad_first=disabled"
                                                                : "ivs_start_button=key-1";
    } else {
      options_answer = second;
    }
    if (strncmp(second, "load:", 5u) == 0) {
      api->unload_game();
      if (api->load_game(game) != 1) {
        printf("-- FAIL libretro-options: id=%s the reload was refused\n", first);
        goto out;
      }
    } else {
      options_updated = 1;
    }
    if (!api->unserialize(s0, len)) {
      printf("-- FAIL libretro-options: id=%s the neutral snapshot was refused\n", first);
      goto out;
    }
    api->run();
    if (!option_stimulus(third)) {
      printf("-- FAIL libretro-options: id=%s the stimulus names an unknown input\n", first);
      goto out;
    }
    drive_active = 1;
    api->run();
    drive_active = 0;
    if (!api->serialize(si, len)) {
      printf("-- FAIL libretro-options: id=%s the after-snapshot was refused\n", first);
      goto out;
    }
    /* The row is a u32 count and then four u32 words. */
    printf("-- libretro-option-case id=%s word=%08" PRIx32 "\n", first, be32(si + row_off + 4u));
  }
  printf("-- libretro-option-calls set=%u get=%u update=%u\n", option_set_calls, option_get_calls,
         option_update_calls);
  rc = 0;
out:
  if (f != NULL) {
    (void)fclose(f);
  }
  drive_active = 0;
  free(s0);
  free(si);
  return rc;
}

/* ---- The guest-readback mode (plan 100-01, QGT-02, MAP-01, VAC-01) ------------------- */

#define GUEST_ENTRIES_MAX 64u

/* One stimulus and the control the row declares it presses. Lane inventory fills it from the input pin; lane
 * default fills it from the mapping pin's `row default <stimulus> <control>` rows (plan 100-02). */
typedef struct guest_entry {
  char stimulus[PROBE_FID_LEN];
  char control[PROBE_NAME_LEN];
} guest_entry;

/* Reads the mapping pin's `row default <stimulus> <control>` lines for lane default. 1 on success. */
static int guest_mapping_load(const char *path, guest_entry *out, size_t max, size_t *n)
{
  FILE *f;
  char line[512];

  *n = 0u;
  f = fopen(path, "r");
  if (f == NULL) {
    printf("-- FAIL libretro-guest-readback-usage: cannot read %s\n", path);
    return 0;
  }
  while (fgets(line, (int)sizeof line, f) != NULL) {
    char stim[PROBE_FID_LEN];
    char ctl[PROBE_NAME_LEN];
    if (sscanf(line, "row default %63s %47s", stim, ctl) == 2) {
      if (*n >= max) {
        (void)fclose(f);
        printf("-- FAIL libretro-guest-readback-usage: %s names more than %u row default lines\n", path,
               (unsigned)max);
        return 0;
      }
      (void)snprintf(out[*n].stimulus, sizeof out[*n].stimulus, "%s", stim);
      (void)snprintf(out[*n].control, sizeof out[*n].control, "%s", ctl);
      (*n)++;
    }
  }
  (void)fclose(f);
  if (*n == 0u) {
    printf("-- FAIL libretro-guest-readback-usage: %s names no row default line\n", path);
    return 0;
  }
  return 1;
}

/* The next analog row after `from`, wrapping to the first: one 22.5-degree step clockwise. -1 when the table
 * names no analog row at all. */
static int guest_next_analog(const probe_table *table, size_t from)
{
  size_t j;
  int first = -1;
  for (j = 0u; j < table->n; j++) {
    if (analog_row_is(&table->row[j])) {
      if (first < 0) {
        first = (int)j;
      }
      if (j > from) {
        return (int)j;
      }
    }
  }
  return first;
}

/* --mode guest-readback: drive each row through the built module, read the guest's own sysram word at $02F2 and
 * print it. The MEM frame is anchored before any offset; liveness is marker 03C5, frames >= 2 and changed == 1. */
static int mode_guest_readback(const probe_api *api, const probe_ids *lit, const probe_ids *mem,
                               const probe_table *table, const char *mapping)
{
  guest_entry entry[GUEST_ENTRIES_MAX];
  unsigned char seen[256];
  size_t n = 0u;
  size_t len;
  uint8_t *s0 = NULL;
  uint8_t *s = NULL;
  size_t sec_off = 0u; /* written by anchor_mem, not read: the shared anchor requires a non-NULL output */
  size_t word_base = 0u;
  size_t addr_lo = 0u;
  size_t words = 0u;
  size_t in_off = 0u; /* written by anchor_input, not read: the shared anchor requires a non-NULL output */
  size_t in_row_off = 0u;
  size_t in_row_bytes = 0u;
  unsigned i;
  unsigned rows = 0u;
  unsigned distinct = 0u;
  unsigned frames_min = UINT_MAX;
  int ok = 1;
  int standin_changed = 0;

  memset(seen, 0, sizeof seen);
  if (guest_lane == GUEST_LANE_DEFAULT) {
    if (mapping == NULL || !guest_mapping_load(mapping, entry, GUEST_ENTRIES_MAX, &n)) {
      return 1;
    }
  } else {
    size_t k;
    for (k = 0u; k < table->n && n < GUEST_ENTRIES_MAX; k++) {
      (void)snprintf(entry[n].stimulus, sizeof entry[n].stimulus, "%s", table->row[k].fid);
      (void)snprintf(entry[n].control, sizeof entry[n].control, "%s", table->row[k].name);
      n++;
    }
  }
  if (n == 0u) {
    printf("-- FAIL libretro-guest-readback-usage: the lane selected no row\n");
    return 1;
  }
  len = api->serialize_size();
  if (len == 0u) {
    printf("-- FAIL libretro-guest-readback-anchor: the module reports a snapshot size of 0\n");
    return 1;
  }
  s0 = (uint8_t *)malloc(len);
  s = (uint8_t *)malloc(len);
  if (s0 == NULL || s == NULL) {
    printf("-- FAIL libretro-guest-readback-anchor: no storage for the two snapshot buffers\n");
    free(s0);
    free(s);
    return 1;
  }
  /* The neutral snapshot is taken immediately after load_game and before any run. */
  if (!api->serialize(s0, len)) {
    printf("-- FAIL libretro-guest-readback-anchor: the module refused the neutral snapshot\n");
    free(s0);
    free(s);
    return 1;
  }
  if (!anchor_mem(s0, len, lit, mem, &sec_off, &word_base, &addr_lo, &words, "libretro-guest-readback-anchor") ||
      !anchor_input(s0, len, lit, &in_off, &in_row_off, &in_row_bytes, "libretro-guest-readback-anchor")) {
    free(s0);
    free(s);
    return 1;
  }
  api->set_controller_port_device(0u, IVS_RETRO_DEVICE_ANALOG);
  for (i = 0u; i < n; i++) {
    unsigned marker;
    unsigned frames;
    unsigned word;
    unsigned changed;
    uint32_t ctrl;
    unsigned byte;
    int live;

    if (!api->unserialize(s0, len)) {
      printf("-- FAIL libretro-guest-readback-anchor: row=%u the neutral snapshot was refused\n", i + 1u);
      ok = 0;
      break;
    }
    drive_active = 0;
    api->run(); /* the clearing frame returns the adapter's cached word to zero */
    if (guest_lane == GUEST_LANE_DEFAULT) {
      char stim[PROBE_FID_LEN];
      (void)snprintf(stim, sizeof stim, "%s", entry[i].stimulus);
      if (guest_standin == GUEST_STANDIN_SWAP) {
        /* The committed mutant: the D-pad UP row presses DOWN and the DOWN row presses UP, so each reports
         * the other direction's byte. A swap that matched no row changes nothing and is refused below. */
        if (strcmp(stim, "UP") == 0) {
          (void)snprintf(stim, sizeof stim, "DOWN");
          standin_changed = 1;
        } else if (strcmp(stim, "DOWN") == 0) {
          (void)snprintf(stim, sizeof stim, "UP");
          standin_changed = 1;
        }
      }
      if (!option_stimulus(stim)) {
        printf("-- FAIL libretro-guest-readback-usage: row=%u names an unknown stimulus %s\n", i + 1u,
               entry[i].stimulus);
        ok = 0;
        break;
      }
      drive_active = 1;
      options_updated = 1;
    } else {
      probe_row r;
      size_t idx = i;
      if (guest_standin == GUEST_STANDIN_SECTOR_OFF && analog_row_is(&table->row[i])) {
        const int next = guest_next_analog(table, i);
        /* A single analog row rotates to itself; that is not a real sector change, so it stays vacuous. */
        if (next >= 0 && (size_t)next != i) {
          idx = (size_t)next;
          standin_changed = 1;
        }
      }
      r = table->row[idx];
      if (!row_prepare(&r)) {
        printf("-- FAIL libretro-guest-readback-usage: row=%u names an input the callback cannot answer\n", i + 1u);
        ok = 0;
        break;
      }
    }
    if (guest_standin == GUEST_STANDIN_STALE) {
      /* serialize BEFORE the driven frames: the change counter is still 0 */
      if (!api->serialize(s, len)) {
        printf("-- FAIL libretro-guest-readback-anchor: row=%u the stale snapshot was refused\n", i + 1u);
        ok = 0;
        break;
      }
    } else {
      api->run();
      api->run();
      if (!api->serialize(s, len)) {
        printf("-- FAIL libretro-guest-readback-anchor: row=%u the driven snapshot was refused\n", i + 1u);
        ok = 0;
        break;
      }
    }
    drive_active = 0;
    marker = sysram_word_read(s, word_base, addr_lo, words, 0x02F0u);
    frames = sysram_word_read(s, word_base, addr_lo, words, 0x02F1u);
    word = sysram_word_read(s, word_base, addr_lo, words, 0x02F2u);
    changed = sysram_word_read(s, word_base, addr_lo, words, 0x02F3u);
    ctrl = be32(s + in_row_off + 4u);
    byte = word & 0xFFu;
    if (guest_standin == GUEST_STANDIN_CACHED) {
      const unsigned cached = (unsigned)(ctrl & 0xFFFFu);
      if (cached != word) {
        standin_changed = 1;
      }
      word = cached;
      byte = word & 0xFFu;
    } else if (guest_standin == GUEST_STANDIN_CONSTANT) {
      if (byte != 0u) {
        standin_changed = 1;
      }
      word = 0u;
      byte = 0u;
    }
    if (guest_standin == GUEST_STANDIN_STALE && changed == 0u) {
      standin_changed = 1;
    }
    live = marker == 0x03C5u && frames >= 2u && changed == 1u;
    printf("-- libretro-guest-readback lane=%s dir=%s word=%04X byte=%02X ctrl=%08" PRIX32
           " marker=%04X frames=%u changed=%u\n",
           guest_lane == GUEST_LANE_DEFAULT ? "default" : "inventory", entry[i].control, word, byte, ctrl, marker,
           frames, changed);
    if (!live) {
      printf("-- FAIL libretro-guest-readback-not-live: dir=%s marker=%04X frames=%u changed=%u\n", entry[i].control,
             marker, frames, changed);
      ok = 0;
    }
    rows++;
    if (frames < frames_min) {
      frames_min = frames;
    }
    seen[byte] = 1u;
  }
  for (i = 0u; i < 256u; i++) {
    distinct += seen[i] != 0u ? 1u : 0u;
  }
  if (guest_standin != GUEST_STANDIN_PASS && !standin_changed && ok != 0) {
    printf("-- FAIL libretro-guest-readback-standin-vacuous: the stand-in changed no observation\n");
    ok = 0;
  }
  if (ok != 0 && rows > 0u) {
    printf("-- libretro-guest-readback result=pass lane=%s rows=%u distinct=%u marker=03C5 frames=%u changed=1\n",
           guest_lane == GUEST_LANE_DEFAULT ? "default" : "inventory", rows, distinct, frames_min);
  }
  drive_active = 0;
  free(s0);
  free(s);
  return ok == 1 ? 0 : 1;
}

/* --mode fault: a cartridge whose CPU faults. Every retro_run still delivers exactly one video frame, the reason
 * is logged once however long the fault lasts and however the input changes, and again after a reset. */
#define PROBE_FAULT_RUNS 24u
static int mode_fault(const probe_api *api, const probe_table *table)
{
  unsigned pass;
  unsigned k;
  size_t pressed = table->n;

  for (k = 0u; k < table->n; k++) {
    if (strncmp(table->row[k].fid, "joypad:", 7u) == 0) {
      pressed = k;
      break;
    }
  }
  if (pressed == table->n) {
    printf("-- FAIL libretro-fault: the input table names no joypad row\n");
    return 1;
  }
  for (pass = 1u; pass <= 2u; pass++) {
    for (k = 0u; k < PROBE_FAULT_RUNS; k++) {
      const unsigned before = counts.frames;
      if ((k & 1u) != 0u) {
        if (!row_prepare(&table->row[pressed])) {
          return 1;
        }
      } else {
        drive_active = 0;
      }
      api->run();
      if (counts.frames != before + 1u || counts.null_frames != 0u) {
        drive_active = 0;
        printf("-- FAIL libretro-fault: pass %u run %u delivered %u video frames\n", pass, k, counts.frames - before);
        return 1;
      }
    }
    drive_active = 0;
    if (counts.fault_log_lines != pass || counts.refused_run_log_lines != 0u) {
      printf("-- FAIL libretro-fault: pass %u logged %u guest faults and %u refused runs\n", pass,
             counts.fault_log_lines, counts.refused_run_log_lines);
      return 1;
    }
    api->reset();
  }
  printf("-- libretro-fault result=pass runs=%u logs=2\n", PROBE_FAULT_RUNS * 2u);
  return 0;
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
    /* 6. NOTHING HELD AT THE LOAD: a state saved with a button down must not keep it down. */
    if (!api->unserialize(s3, len)) {
      printf("-- FAIL libretro-state-input: the module refused the pressed snapshot on load\n");
      ok = 0;
      goto out;
    }
    api->run();
    if (!api->serialize(s4, len) || memcmp(s4 + row_off, s1 + row_off, row_bytes) != 0) {
      printf("-- FAIL libretro-state-input: a button stayed stuck after a state load with nothing held\n");
      ok = 0;
      goto out;
    }
    /* 7. HELD ACROSS A RESET: the same button, held before and after retro_reset. */
    if (!row_prepare(&table->row[pressed])) {
      ok = 0;
      goto out;
    }
    api->run();
    api->reset();
    api->run();
    drive_active = 0;
    if (!api->serialize(s4, len) || memcmp(s4 + row_off, s3 + row_off, row_bytes) != 0) {
      printf("-- FAIL libretro-state-input: retro_reset dropped a button the frontend is still holding\n");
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

/* ---- --mode load-frames (plan 94-04, GRD-03) ------------------------------------------- */

/* Save S_k, run, load S_k, run, run again, for k = 0,1,2; then repeat the whole sequence from S_0. Every delivery
 * is identified by the SHA-256 of its 159x192 plane (on_video's load-frame capture), so "the load reproduced the
 * forward frame" is a byte-exact statement and no numeric tolerance exists. Liveness first: a sampling pre-pass
 * requires the three saves themselves to move (at least one adjacent pair differs) BEFORE any load is compared, so
 * a constant serializer is refused as `load-every-frame-static-saves` rather than as a downstream mismatch; the
 * limb then requires three deliveries observed, a load per iteration when not skipping, and at least one next
 * forward frame that differs from the one before it. `skip` is the `--load-standin skip` judge: it performs no
 * load, so the second delivery is k+2 and the very first comparison must fail as `load-every-frame-ignored`. A
 * refusal here is the first finding only and exits non-zero. */
#define LOAD_FRAMES 3u
static int mode_load_frames(const probe_api *api, int skip)
{
  size_t len;
  uint8_t *s[LOAD_FRAMES];
  uint8_t first_a[LOAD_FRAMES][IVS_SHA256_DIGEST_BYTES];
  uint8_t first_b[LOAD_FRAMES][IVS_SHA256_DIGEST_BYTES];
  uint8_t first_c[LOAD_FRAMES][IVS_SHA256_DIGEST_BYTES];
  unsigned loads = 0u;
  unsigned saves_changed = 0u;
  unsigned equal = 0u;
  unsigned next_changed = 0u;
  unsigned observed = 0u;
  unsigned pass;
  unsigned k;
  int ok = 1;

  memset(s, 0, sizeof s);
  len = api->serialize_size();
  if (len == 0u) {
    printf("-- FAIL libretro-load-frames: the module reports a snapshot size of 0\n");
    return 1;
  }
  for (k = 0u; k < LOAD_FRAMES; k++) {
    s[k] = (uint8_t *)malloc(len);
    if (s[k] == NULL) {
      printf("-- FAIL libretro-load-frames: no storage for the %u snapshot buffers\n", (unsigned)LOAD_FRAMES);
      ok = 0;
      goto out;
    }
  }
  /* The demo, objective and colour observers are inert here; the drive callback answers nothing; only the
   * load-frame capture reads a delivery. */
  memset(&demo, 0, sizeof demo);
  memset(&obj, 0, sizeof obj);
  memset(colour_frame, 0, sizeof colour_frame);
  demo_capture = 0;
  obj_capture = 0;
  colour_capture = 0;
  colour_have = 0;
  colour_bad_geometry = 0;
  analog_mode = 0;
  options_mode = 0;
  ports_standin = PORTS_STANDIN_PASS;
  drive_active = 0;
  cap_capture = 0;
  load_frame_capture = 1;

  /* LIVENESS BEFORE THE LOAD LIMB: the saved states themselves must move across the three sample points. A
   * serializer that returns identical bytes at every k cannot make the load comparison mean anything, so it is
   * refused by name here, before any load could fail for a different reason. The sampling interval is the limb's
   * own: three frame deliveries from each sample to the next. */
  for (k = 0u; k < LOAD_FRAMES; k++) {
    if (!api->serialize(s[k], len)) {
      printf("-- FAIL libretro-load-frames: the module refused S_%u\n", k);
      ok = 0;
      goto out;
    }
    if (k + 1u < LOAD_FRAMES) {
      api->run();
      api->run();
      api->run();
    }
  }
  if (memcmp(s[0], s[1], len) != 0) {
    saves_changed++;
  }
  if (memcmp(s[1], s[2], len) != 0) {
    saves_changed++;
  }
  if (saves_changed == 0u) {
    printf("-- FAIL load-every-frame-static-saves: none of the adjacent saves differ (a constant serializer "
           "would produce this)\n");
    ok = 0;
    goto out;
  }
  if (!api->unserialize(s[0], len)) {
    printf("-- FAIL libretro-load-frames: the module refused S_0 before the limb\n");
    ok = 0;
    goto out;
  }

  for (pass = 0u; pass < 2u; pass++) {
    uint8_t a[IVS_SHA256_DIGEST_BYTES];
    uint8_t b[IVS_SHA256_DIGEST_BYTES];
    uint8_t c[IVS_SHA256_DIGEST_BYTES];
    unsigned pass_loads = 0u;
    if (pass == 1u) {
      /* The idempotency limb: the same sequence replayed from S_0 must deliver the same three (A, B, C) sets. */
      if (!api->unserialize(s[0], len)) {
        printf("-- FAIL load-every-frame-repeat: the module refused S_0 on the second pass\n");
        ok = 0;
        goto out;
      }
    }
    for (k = 0u; k < LOAD_FRAMES; k++) {
      if (!api->serialize(s[k], len)) {
        printf("-- FAIL libretro-load-frames: the module refused S_%u\n", k);
        ok = 0;
        goto out;
      }
      load_frame_have = 0u;
      load_bad_geometry = 0u;
      api->run();
      /* LIVENESS, before any comparison: a run that delivered no frame, or one whose geometry this probe did not
       * expect, makes the comparison vacuous and is refused here. */
      if (load_frame_have == 0u || load_bad_geometry != 0u) {
        printf("-- FAIL load-every-frame-mismatch: k=%u delivery=%u geometry=%u\n", k, load_frame_have,
               load_bad_geometry);
        ok = 0;
        goto out;
      }
      memcpy(a, load_frame_sha, sizeof a);
      if (skip == 0) {
        if (!api->unserialize(s[k], len)) {
          printf("-- FAIL load-every-frame-mismatch: k=%u the module refused S_%u on load\n", k, k);
          ok = 0;
          goto out;
        }
        pass_loads++;
      }
      load_frame_have = 0u;
      load_bad_geometry = 0u;
      api->run();
      if (load_frame_have == 0u || load_bad_geometry != 0u) {
        printf("-- FAIL load-every-frame-mismatch: k=%u delivery=%u geometry=%u\n", k, load_frame_have,
               load_bad_geometry);
        ok = 0;
        goto out;
      }
      memcpy(b, load_frame_sha, sizeof b);
      load_frame_have = 0u;
      load_bad_geometry = 0u;
      api->run();
      if (load_frame_have == 0u || load_bad_geometry != 0u) {
        printf("-- FAIL load-every-frame-mismatch: k=%u delivery=%u geometry=%u\n", k, load_frame_have,
               load_bad_geometry);
        ok = 0;
        goto out;
      }
      memcpy(c, load_frame_sha, sizeof c);
      if (memcmp(a, b, sizeof a) != 0) {
        /* Without the load the second delivery is the next forward frame (k+2), so the difference is the
         * stand-in's own defect and is named as such. */
        printf("-- FAIL %s: k=%u the forward delivery and the loaded delivery differ\n",
               skip != 0 ? "load-every-frame-ignored" : "load-every-frame-mismatch", k);
        ok = 0;
        goto out;
      }
      if (memcmp(c, b, sizeof c) != 0) {
        if (pass == 0u) {
          next_changed++;
        }
      }
      if (pass == 0u) {
        memcpy(first_a[k], a, sizeof a);
        memcpy(first_b[k], b, sizeof b);
        memcpy(first_c[k], c, sizeof c);
        observed++;
        equal++;
        loads = pass_loads;
      } else if (memcmp(first_a[k], a, sizeof a) != 0 || memcmp(first_b[k], b, sizeof b) != 0 ||
                 memcmp(first_c[k], c, sizeof c) != 0) {
        printf("-- FAIL load-every-frame-repeat: k=%u the second pass delivered a different (A, B, C) set\n", k);
        ok = 0;
        goto out;
      }
    }
  }
  if (observed != LOAD_FRAMES) {
    printf("-- FAIL load-every-frame-mismatch: observed=%u frames, expected %u\n", observed, (unsigned)LOAD_FRAMES);
    ok = 0;
  } else if (skip == 0 && loads != LOAD_FRAMES) {
    printf("-- FAIL load-every-frame-mismatch: loads=%u, expected %u\n", loads, (unsigned)LOAD_FRAMES);
    ok = 0;
  } else if (equal != LOAD_FRAMES) {
    printf("-- FAIL load-every-frame-mismatch: equal=%u, expected %u\n", equal, (unsigned)LOAD_FRAMES);
    ok = 0;
  } else if (next_changed == 0u) {
    printf("-- FAIL load-every-frame-static: no next forward frame differed from the one before it\n");
    ok = 0;
  }
  if (ok == 1) {
    printf("-- libretro-load-frames frames=%u loads=%u saves-changed=%u equal=%u next-changed=%u repeat=1\n",
           observed, loads, saves_changed, equal, next_changed);
  }
out:
  load_frame_capture = 0;
  for (k = 0u; k < LOAD_FRAMES; k++) {
    free(s[k]);
  }
  return ok == 1 ? 0 : 1;
}

/* ---- --mode stub-load (plan 95-02, CAP-02, D-95-07) ------------------------------------- */

/* The capture gate's stub module is the exact stand-in for the "count the callbacks instead of reading
 * the bytes" loophole: it loads, answers the 25 entry points and delivers nothing. The generic block
 * above has already resolved every name and required retro_load_game to answer 1; this mode then
 * requires the module's OWN library_name to be the sentinel `ivs-capture-stub`, runs three frames and
 * requires both delivery counters to stay 0. It reads no content and asserts no geometry, so the
 * stub's zeroed A/V info cannot make it fail for an unrelated reason. */
static int mode_stub_load(const probe_api *api)
{
  ivs_retro_system_info si;
  unsigned k;

  memset(&si, 0, sizeof si);
  api->get_system_info(&si);
  if (si.library_name == NULL || strcmp(si.library_name, "ivs-capture-stub") != 0) {
    printf("-- FAIL libretro-stub-name: %s\n", si.library_name == NULL ? "-" : si.library_name);
    return 1;
  }
  for (k = 0u; k < 3u; k++) {
    api->run();
  }
  if (counts.frames != 0u || counts.audio_frames != 0u) {
    printf("-- FAIL libretro-stub-delivery: video=%u audio=%u\n", counts.frames, counts.audio_frames);
    return 1;
  }
  printf("-- libretro-stub-load loaded=1 video=0 audio=0 name=ivs-capture-stub\n");
  return 0;
}

static void demo_reset(void)
{
  memset(&demo, 0, sizeof demo);
  demo_current_call = 0u;
  demo_capture = 1;
  demo_late = 0;
  cap_capture = 0;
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
  if (demo.per_call[DEMO_IDLE_CALL] != 1u || demo.per_call[DEMO_FIRST_CALL] != 1u ||
      demo.per_call[DEMO_HELD_CALL] != 1u || demo.idle_witness != 1u || demo.pressed_witness != 1u ||
      demo.held_witness != 1u) {
    return "libretro-demo-output-missing";
  }
  if (demo.idle_lamp0 == 0u && demo.idle_port1 == 0u && demo.idle_background == 0u && demo.held_lamp0 == 0u &&
      demo.held_port1 == 0u && demo.held_background == 0u) {
    return "libretro-demo-output-blank";
  }
  if (demo.idle_lamp0 != UINT32_C(0x001040E0) || demo.idle_port1 != UINT32_C(0x001040E0) ||
      demo.idle_background != UINT32_C(0x00000000) || demo.held_port1 != UINT32_C(0x001040E0) ||
      demo.held_background != UINT32_C(0x00000000)) {
    return "libretro-demo-output-pixels";
  }
  if (demo.key1_samples == 0u) {
    return "libretro-demo-output-input-sampling";
  }
  if (demo.held_lamp0 != UINT32_C(0x00D02020)) {
    return "libretro-demo-output-input-transition";
  }
  /* The first expected call comes after the held-word check so the stuck-idle stand-in still names its transition,
   * and after the liveness clause so a stream that never samples the press fails as input-sampling. A one-call-late
   * press has the correct held word but the idle word here. */
  if (demo.pressed_lamp0 != UINT32_C(0x00D02020)) {
    return "press-to-frame-late";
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
  int late = strcmp(kind, "late") == 0;
  if (!stuck && !blank && !missing && !bad_geometry && !late && strcmp(kind, "pass") != 0) {
    printf("-- FAIL libretro-demo-output-usage: unknown stand-in '%s'\n", kind);
    return 1;
  }
  if (demo_standin_load(NULL) != 1) {
    printf("-- FAIL libretro-demo-output-null-load: stand-in rejected the exact NULL launch\n");
    return 1;
  }
  demo_reset();
  demo_late = late;
  for (call = 1u; call <= DEMO_HELD_CALL; call++) {
    int pressed = call > DEMO_IDLE_CALL + (late ? 1u : 0u);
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
      demo_write_word(frame, pitch, 51u, 70u,
                      pressed && !stuck && lamp0 != 0u ? UINT32_C(0x00D02020) : UINT32_C(0x001040E0));
      demo_write_word(frame, pitch, 107u, 118u, UINT32_C(0x001040E0));
    }
    on_video(frame, DEMO_WIDTH, DEMO_HEIGHT, pitch);
  }
  demo_capture = 0;
  drive_active = 0;
  {
    const char *refusal = demo_output_refusal();
    if (refusal != NULL) {
      printf("-- FAIL %s: callbacks=%u runs=%u null=%u key1-samples=%u pressed=%08" PRIX32 " idle=%08" PRIX32 ",%08" PRIX32 ",%08" PRIX32
             " held=%08" PRIX32 ",%08" PRIX32 ",%08" PRIX32 "\n",
             refusal, demo.callbacks, demo.run_calls, demo.null_frames, demo.key1_samples, demo.pressed_lamp0,
             demo.idle_lamp0, demo.idle_port1, demo.idle_background, demo.held_lamp0, demo.held_port1,
             demo.held_background);
      return 1;
    }
    printf("-- libretro-demo-output result=pass callbacks=%u runs=%u null=%u key1-samples=%u pressed=%08" PRIX32 " idle=%08" PRIX32 ",%08" PRIX32
           ",%08" PRIX32 " held=%08" PRIX32 ",%08" PRIX32 ",%08" PRIX32 "\n",
           demo.callbacks, demo.run_calls, demo.null_frames, demo.key1_samples, demo.pressed_lamp0, demo.idle_lamp0,
           demo.idle_port1, demo.idle_background, demo.held_lamp0, demo.held_port1, demo.held_background);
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
  printf("-- libretro-demo-output result=pass source=%s callbacks=%u runs=%u null=%u key1-samples=%u pressed=%08" PRIX32 " "
         "directory-queries=%u content-path-logs=%u firmware-logs=%u idle=%08" PRIX32 ",%08" PRIX32 ",%08" PRIX32
         " held=%08" PRIX32 ",%08" PRIX32 ",%08" PRIX32 "\n",
         require_no_path_observations != 0 ? "null" : "ordinary", demo.callbacks, demo.run_calls, demo.null_frames,
         demo.key1_samples, demo.pressed_lamp0, directory_queries, content_path_logs, firmware_logs, demo.idle_lamp0,
         demo.idle_port1, demo.idle_background, demo.held_lamp0, demo.held_port1, demo.held_background);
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

/* ---- Phase 58 objective mode --------------------------------------------------------- */

/* Strict readers for the objective ids rows. Each prints its own named finding for a missing or
 * malformed row; the C embeds no expected value of its own. */
static int obj_uint(const probe_ids *p, const char *key, unsigned long *out)
{
  const char *v = ids_get(p, key);
  char *end = NULL;
  unsigned long n;

  if (v == NULL) {
    printf("-- FAIL libretro-objective-ids: no '%s' row\n", key);
    return 0;
  }
  if (v[0] == '\0' || v[0] == '-' || v[0] == '+') {
    printf("-- FAIL libretro-objective-ids: '%s' is not an unsigned decimal: %s\n", key, v);
    return 0;
  }
  n = strtoul(v, &end, 10);
  if (end == v || end == NULL || *end != '\0') {
    printf("-- FAIL libretro-objective-ids: '%s' is not an unsigned decimal: %s\n", key, v);
    return 0;
  }
  *out = n;
  return 1;
}

static int obj_int(const probe_ids *p, const char *key, long *out)
{
  const char *v = ids_get(p, key);
  char *end = NULL;
  long n;

  if (v == NULL) {
    printf("-- FAIL libretro-objective-ids: no '%s' row\n", key);
    return 0;
  }
  n = strtol(v, &end, 10);
  if (end == v || end == NULL || *end != '\0') {
    printf("-- FAIL libretro-objective-ids: '%s' is not a signed decimal: %s\n", key, v);
    return 0;
  }
  *out = n;
  return 1;
}

/* A strict `0x`-prefixed unsigned 32-bit hex value, as the XRGB rows use. */
static int obj_hex32(const char *key, const char *v, uint32_t *out)
{
  char *end = NULL;
  unsigned long n;

  if (v[0] != '0' || (v[1] != 'x' && v[1] != 'X')) {
    printf("-- FAIL libretro-objective-ids: '%s' is not 0x-prefixed hex: %s\n", key, v);
    return 0;
  }
  n = strtoul(v, &end, 16);
  if (end == v || end == NULL || *end != '\0' || n > UINT32_MAX) {
    printf("-- FAIL libretro-objective-ids: '%s' is not 0x-prefixed hex: %s\n", key, v);
    return 0;
  }
  *out = (uint32_t)n;
  return 1;
}

/* An `x,y,0xWORD` tuple row. */
static int obj_tuple(const probe_ids *p, const char *key, unsigned *x, unsigned *y, uint32_t *word)
{
  const char *v = ids_get(p, key);
  const char *q;
  char *end = NULL;
  unsigned long px;
  unsigned long py;

  if (v == NULL) {
    printf("-- FAIL libretro-objective-ids: no '%s' row\n", key);
    return 0;
  }
  px = strtoul(v, &end, 10);
  if (end == v || end == NULL || *end != ',' || px > UINT_MAX) {
    printf("-- FAIL libretro-objective-ids: '%s' is not an x,y,0xWORD tuple: %s\n", key, v);
    return 0;
  }
  q = end + 1;
  py = strtoul(q, &end, 10);
  if (end == q || end == NULL || *end != ',' || py > UINT_MAX) {
    printf("-- FAIL libretro-objective-ids: '%s' is not an x,y,0xWORD tuple: %s\n", key, v);
    return 0;
  }
  q = end + 1;
  if (!obj_hex32(key, q, word)) {
    return 0;
  }
  *x = (unsigned)px;
  *y = (unsigned)py;
  return 1;
}

/* The predicate each slot row belongs to. Key names are embedded; values are not. */
static int obj_group_of(const char *key)
{
  if (strcmp(key, "slot1-catcher-top") == 0 || strcmp(key, "slot1-beacon-top") == 0) {
    return OBJ_G_INITIAL;
  }
  if (strcmp(key, "slot2-catcher-top") == 0 || strcmp(key, "slot2-catcher-bottom") == 0 ||
      strcmp(key, "slot7-catcher-bottom") == 0) {
    return OBJ_G_CATCHER;
  }
  if (strcmp(key, "slot2-beacon-top") == 0 || strcmp(key, "slot3-beacon-top") == 0 ||
      strcmp(key, "slot3-beacon-bottom") == 0 || strcmp(key, "slot4-beacon-bottom") == 0 ||
      strcmp(key, "slot7-beacon-top") == 0) {
    return OBJ_G_BEACON;
  }
  if (strcmp(key, "slot3-score") == 0 || strcmp(key, "slot4-score") == 0 || strcmp(key, "slot7-score") == 0) {
    return OBJ_G_SCORE;
  }
  if (strcmp(key, "slot7-title") == 0) {
    return OBJ_G_TITLE;
  }
  return OBJ_G_NONE;
}

static int obj_slot_of(const char *key, unsigned *slot)
{
  char *end = NULL;
  unsigned long n;

  if (strncmp(key, "slot", 4u) != 0) {
    return 0;
  }
  n = strtoul(key + 4, &end, 10);
  if (end == key + 4 || end == NULL || *end != '-' || n >= (unsigned long)OBJ_RUNS) {
    return 0;
  }
  *slot = (unsigned)n;
  return 1;
}

/* The frozen coordinate set, in the order the ids file states it. A missing row is a finding. */
static const char *const obj_required_keys[] = {
    "slot1-catcher-top",    "slot1-beacon-top",    "slot2-catcher-top",   "slot2-catcher-bottom",
    "slot2-beacon-top",     "slot3-beacon-top",    "slot3-beacon-bottom", "slot3-score",
    "slot4-score",          "slot4-beacon-bottom", "slot7-score",         "slot7-beacon-top",
    "slot7-catcher-bottom", "slot7-title"};

static int obj_load_coords(const probe_ids *p, unsigned width, unsigned height)
{
  size_t i;

  obj_coord_n = 0u;
  for (i = 0u; i < sizeof obj_required_keys / sizeof obj_required_keys[0]; i++) {
    const char *key = obj_required_keys[i];
    unsigned x = 0u;
    unsigned y = 0u;
    unsigned slot = 0u;
    uint32_t w = 0u;
    if (obj_coord_n >= OBJ_COORD_MAX) {
      printf("-- FAIL libretro-objective-ids: more slot rows than the coordinate cap\n");
      return 0;
    }
    if (!obj_tuple(p, key, &x, &y, &w) || !obj_slot_of(key, &slot)) {
      return 0;
    }
    /* Refuse BEFORE indexing: the coordinate is read from an ids file any caller can edit, so a
     * row outside the frame is a finding, never a read past the callback buffer. */
    if (x >= width || y >= height) {
      printf("-- FAIL libretro-objective-ids: '%s' coordinate %u,%u is outside %ux%u\n", key, x, y,
             width, height);
      return 0;
    }
    obj_coords[obj_coord_n].slot = slot;
    obj_coords[obj_coord_n].x = x;
    obj_coords[obj_coord_n].y = y;
    obj_coords[obj_coord_n].expected = w;
    obj_coords[obj_coord_n].got = 0u;
    obj_coords[obj_coord_n].group = obj_group_of(key);
    (void)snprintf(obj_coords[obj_coord_n].key, sizeof obj_coords[obj_coord_n].key, "%s", key);
    obj_coord_n++;
  }
  return 1;
}

/* 1 only when every row of the group matched AND the group is non-empty, so a missing group fails. */
static int obj_group_pass(int group)
{
  unsigned i;
  int seen = 0;

  for (i = 0u; i < obj_coord_n; i++) {
    if (obj_coords[i].group == group) {
      seen = 1;
      if (obj_coords[i].got != obj_coords[i].expected) {
        return 0;
      }
    }
  }
  return seen;
}

/* Bounds-checked read of one interleaved stereo frame by its global sample index. */
static int obj_pcm_at(size_t idx, int16_t *left, int16_t *right)
{
  if (idx >= obj.pcm_frames) {
    return 0;
  }
  *left = obj.pcm[idx * 2u];
  *right = obj.pcm[idx * 2u + 1u];
  return 1;
}

/* --mode objective: drive the frozen eight-call schedule through the ordinary non-null module
 * route, capture the ids-named pixels and PCM, and report every predicate in the frozen order. */
static int mode_objective(const probe_api *api, const probe_ids *ids, const char *role)
{
  unsigned long frames_v = 0u;
  unsigned long runs_v = 0u;
  unsigned long polls_v = 0u;
  unsigned long vcb_v = 0u;
  unsigned long ab_v = 0u;
  unsigned long af_v = 0u;
  unsigned long abf_v = 0u;
  unsigned long width_v = 0u;
  unsigned long height_v = 0u;
  unsigned long pitch_v = 0u;
  unsigned long mvid_v = 0u;
  unsigned long dwmin_v = 0u;
  unsigned long key3_run = 0u;
  unsigned long key9_run = 0u;
  unsigned long call5_first = 0u;
  unsigned long call5_last = 0u;
  long prescore_index = 0;
  long prescore_value = 0;
  long tone_high_index = 0;
  long tone_high_min = 0;
  long tone_high_max = 0;
  long tone_low_index = 0;
  long tone_low_min = 0;
  long tone_low_max = 0;
  int withhold_key9;
  unsigned k;
  int liveness;
  int delivery;
  int initial;
  int catcher_move;
  int beacon_move;
  int score;
  int pcm_prescore = 0;
  int pcm_tone = 0;
  int pcm_stereo = 0;
  int title;
  const char *first;
  const char *result;
  int16_t l0 = 0;
  int16_t r0 = 0;

  if (!obj_uint(ids, "frames", &frames_v) || !obj_uint(ids, "runs", &runs_v) ||
      !obj_uint(ids, "polls", &polls_v) || !obj_uint(ids, "video-callbacks", &vcb_v) ||
      !obj_uint(ids, "audio-batches", &ab_v) || !obj_uint(ids, "audio-frames", &af_v) ||
      !obj_uint(ids, "audio-batch-frames", &abf_v) || !obj_uint(ids, "width", &width_v) ||
      !obj_uint(ids, "height", &height_v) || !obj_uint(ids, "pitch-min", &pitch_v) ||
      !obj_uint(ids, "memory-view-ids", &mvid_v) || !obj_uint(ids, "distinct-words-min", &dwmin_v) ||
      !obj_uint(ids, "key3-run", &key3_run) || !obj_uint(ids, "key9-run", &key9_run) ||
      !obj_int(ids, "pcm-prescore-index", &prescore_index) ||
      !obj_int(ids, "pcm-prescore-value", &prescore_value) ||
      !obj_int(ids, "pcm-tone-high-index", &tone_high_index) ||
      !obj_int(ids, "pcm-tone-high-min", &tone_high_min) ||
      !obj_int(ids, "pcm-tone-high-max", &tone_high_max) ||
      !obj_int(ids, "pcm-tone-low-index", &tone_low_index) ||
      !obj_int(ids, "pcm-tone-low-min", &tone_low_min) ||
      !obj_int(ids, "pcm-tone-low-max", &tone_low_max) ||
      !obj_uint(ids, "pcm-call5-first", &call5_first) ||
      !obj_uint(ids, "pcm-call5-last", &call5_last) ||
      !obj_load_coords(ids, (unsigned)width_v, (unsigned)height_v)) {
    return 1;
  }
  if (frames_v != runs_v) {
    printf("-- FAIL libretro-objective-ids: frames=%lu runs=%lu disagree\n", frames_v, runs_v);
    return 1;
  }

  memset(&obj, 0, sizeof obj);
  obj_current_call = 0u;
  obj_capture = 1;
  demo_capture = 0;
  cap_capture = 0;
  drive_active = 0;
  obj_width = (unsigned)width_v;
  obj_height = (unsigned)height_v;
  obj_pitch_min = (size_t)pitch_v;
  obj_batch_frames_max = (unsigned)abf_v;

  /* The module exposes no memory view: every recognised id (0-3) must answer NULL/0. */
  {
    unsigned long id;
    for (id = 0u; id < mvid_v; id++) {
      void *d = api->get_memory_data((unsigned)id);
      size_t s = api->get_memory_size((unsigned)id);
      if (d != NULL || s != 0u) {
        obj.memory_view++;
      }
    }
  }

  /* The frozen schedule: KEY_3 (joypad A) at run 2, KEY_9 (joypad L3) at run 4, every other run
   * neutral. suppressed-action withholds KEY_9; the other roles run the positive schedule. */
  withhold_key9 = strcmp(role, "suppressed-action") == 0 ? 1 : 0;
  for (k = 0u; k < OBJ_RUNS; k++) {
    int offer_a = (unsigned long)k == key3_run;
    int offer_l3 = (withhold_key9 == 0 && (unsigned long)k == key9_run);
    obj.run_calls++;
    obj_current_call = k;
    if (offer_a || offer_l3) {
      drive_active = 1;
      drive_joypad = 1;
      drive_port = 0u;
      drive_id = offer_a ? (unsigned)IVS_RETRO_DEVICE_ID_JOYPAD_A : (unsigned)IVS_RETRO_DEVICE_ID_JOYPAD_L3;
    } else {
      drive_active = 0;
    }
    api->run();
  }
  obj_capture = 0;
  drive_active = 0;

  /* Blank only the observer's recorded payload, after all real validation and counting. */
  if (strcmp(role, "video-blank") == 0) {
    unsigned i;
    for (i = 0u; i < obj_coord_n; i++) {
      obj_coords[i].got = 0u;
    }
  } else if (strcmp(role, "audio-blank") == 0) {
    memset(obj.pcm, 0, sizeof obj.pcm);
  }

  liveness = (obj.run_calls == (unsigned)runs_v && counts.polls == (unsigned)polls_v &&
              obj.video_callbacks == (unsigned)vcb_v && obj.audio_batches == (unsigned)ab_v &&
              obj.audio_frames == (unsigned)af_v && obj.outside_callbacks == 0u && obj.null_frames == 0u &&
              obj.memory_view == 0u && counts.distinct >= (unsigned)dwmin_v)
                 ? 1
                 : 0;
  for (k = 0u; k < OBJ_RUNS; k++) {
    if (obj.per_call[k] != 1u) {
      liveness = 0;
    }
  }
  delivery = (obj.bad_geometry == 0u && obj.bad_audio == 0u) ? 1 : 0;
  initial = obj_group_pass(OBJ_G_INITIAL);
  catcher_move = obj_group_pass(OBJ_G_CATCHER);
  beacon_move = obj_group_pass(OBJ_G_BEACON);
  score = obj_group_pass(OBJ_G_SCORE);
  title = obj_group_pass(OBJ_G_TITLE);

  if (prescore_index >= 0 && obj_pcm_at((size_t)prescore_index, &l0, &r0)) {
    pcm_prescore = ((long)l0 == prescore_value) ? 1 : 0;
  }
  if (tone_high_index >= 0 && tone_low_index >= 0 && obj_pcm_at((size_t)tone_high_index, &l0, &r0)) {
    int hi_ok = ((long)l0 >= tone_high_min && (long)l0 <= tone_high_max) ? 1 : 0;
    int hi_stereo = (l0 == r0) ? 1 : 0;
    if (obj_pcm_at((size_t)tone_low_index, &l0, &r0)) {
      int lo_ok = ((long)l0 >= tone_low_min && (long)l0 <= tone_low_max) ? 1 : 0;
      int lo_stereo = (l0 == r0) ? 1 : 0;
      pcm_tone = (hi_ok && lo_ok && obj.batch_first[5] == call5_first && obj.batch_last[5] == call5_last) ? 1 : 0;
      pcm_stereo = (hi_stereo && lo_stereo) ? 1 : 0;
    }
  }

  if (liveness == 0) {
    first = "liveness";
  } else if (delivery == 0) {
    first = "delivery";
  } else if (initial == 0) {
    first = "initial";
  } else if (catcher_move == 0) {
    first = "catcher-move";
  } else if (beacon_move == 0) {
    first = "beacon-move";
  } else if (score == 0) {
    first = "score";
  } else if (pcm_prescore == 0) {
    first = "pcm-prescore";
  } else if (pcm_tone == 0) {
    first = "pcm-tone";
  } else if (pcm_stereo == 0) {
    first = "pcm-stereo";
  } else {
    first = "none";
  }
  result = strcmp(first, "none") == 0 ? "pass" : "reject";

  printf("-- libretro-objective mode=%s result=%s first=%s liveness=%d delivery=%d initial=%d "
         "catcher_move=%d beacon_move=%d score=%d pcm_prescore=%d pcm_tone=%d pcm_stereo=%d title=%d "
         "runs=%u polls=%u video_callbacks=%u audio_batches=%u audio_frames=%u memory_view=%u distinct=%u\n",
         role, result, first, liveness, delivery, initial, catcher_move, beacon_move, score, pcm_prescore,
         pcm_tone, pcm_stereo, title, obj.run_calls, counts.polls, obj.video_callbacks, obj.audio_batches,
         obj.audio_frames, obj.memory_view, counts.distinct);

  {
    unsigned i;
    int16_t dl = 0;
    int16_t dr = 0;
    long pv;
    printf("-- libretro-objective-detail");
    for (i = 0u; i < obj_coord_n; i++) {
      printf(" %s=%08" PRIX32, obj_coords[i].key, obj_coords[i].got);
    }
    pv = (prescore_index >= 0 && obj_pcm_at((size_t)prescore_index, &dl, &dr)) ? (long)dl : 0;
    printf(" pcm-prescore=%ld", pv);
    pv = (tone_high_index >= 0 && obj_pcm_at((size_t)tone_high_index, &dl, &dr)) ? (long)dl : 0;
    printf(" pcm-tone-high=%ld", pv);
    pv = (tone_low_index >= 0 && obj_pcm_at((size_t)tone_low_index, &dl, &dr)) ? (long)dl : 0;
    printf(" pcm-tone-low=%ld", pv);
    printf(" pcm-call5-first=%lu pcm-call5-last=%lu\n", obj.batch_first[5], obj.batch_last[5]);
  }
  return 0;
}

/* ---- --mode colours (plan 87-01, PIC-01) ---------------------------------------------- */

/* The judge knows the colour NAMES, read from a file at run time, and integer class bounds per name. It does not
 * see the converter or its table: what it judges is the frame the module delivered. */

/* colour-predicates-frozen-begin */
typedef struct colour_class {
  int v;    /* max of R, G, B */
  int c;    /* max minus min */
  int min;  /* min of R, G, B */
  int s;    /* 100 * c / v, 0 when v is 0 */
  int h;    /* hue in degrees, -1 when c is 0 */
  int luma; /* (299 R + 587 G + 114 B) / 1000 */
} colour_class;

static colour_class colour_classify(uint32_t word)
{
  const int r = (int)((word >> 16) & 0xFFu);
  const int g = (int)((word >> 8) & 0xFFu);
  const int b = (int)(word & 0xFFu);
  colour_class k;
  k.v = r > g ? (r > b ? r : b) : (g > b ? g : b);
  k.min = r < g ? (r < b ? r : b) : (g < b ? g : b);
  k.c = k.v - k.min;
  k.s = k.v == 0 ? 0 : 100 * k.c / k.v;
  k.h = -1;
  if (k.c != 0) {
    if (k.v == r) {
      k.h = 60 * (g - b) / k.c;
      if (k.h < 0) {
        k.h += 360;
      }
    } else if (k.v == g) {
      k.h = 120 + 60 * (b - r) / k.c;
    } else {
      k.h = 240 + 60 * (r - g) / k.c;
    }
  }
  k.luma = (299 * r + 587 * g + 114 * b) / 1000;
  return k;
}

static int hue_in(const colour_class *k, int low, int high)
{
  return k->h >= 0 && k->h >= low && k->h <= high;
}

static int is_black(const colour_class *k) { return k->v <= 32; }
static int is_blue(const colour_class *k) { return hue_in(k, 210, 250) && k->c >= 128; }
static int is_red(const colour_class *k)
{
  return (hue_in(k, 345, 359) || hue_in(k, 0, 15)) && k->c >= 128;
}
static int is_tan(const colour_class *k) { return hue_in(k, 25, 45) && k->v >= 160 && k->s >= 25 && k->s <= 60; }
static int is_grass_green(const colour_class *k) { return hue_in(k, 90, 150) && k->c >= 80; }
static int is_green(const colour_class *k) { return hue_in(k, 90, 150) && k->c >= 80; }
static int is_yellow(const colour_class *k) { return hue_in(k, 48, 66) && k->c >= 128 && k->v >= 200; }
static int is_white(const colour_class *k) { return k->min >= 224 && k->c <= 16; }
static int is_gray(const colour_class *k) { return k->c <= 12 && k->v >= 64 && k->v <= 192; }
static int is_cyan(const colour_class *k) { return hue_in(k, 170, 195) && k->c >= 128; }
static int is_orange(const colour_class *k) { return hue_in(k, 18, 40) && k->c >= 160 && k->v >= 200; }
static int is_brown(const colour_class *k) { return hue_in(k, 16, 45) && k->v >= 64 && k->v <= 150 && k->c >= 40; }
static int is_magenta(const colour_class *k) { return hue_in(k, 290, 330) && k->c >= 128; }
static int is_light_blue(const colour_class *k)
{
  return hue_in(k, 196, 230) && k->min >= 80 && k->c >= 60 && k->v >= 200;
}
static int is_yellow_green(const colour_class *k) { return hue_in(k, 68, 89) && k->c >= 80; }
static int is_purple(const colour_class *k) { return hue_in(k, 260, 285) && k->c >= 80; }

static const struct {
  const char *name;
  int (*holds)(const colour_class *);
} colour_predicates[COLOUR_COUNT] = {
    {"Black", is_black},           {"Blue", is_blue},     {"Red", is_red},
    {"Tan", is_tan},               {"Grass Green", is_grass_green},
    {"Green", is_green},           {"Yellow", is_yellow}, {"White", is_white},
    {"Gray", is_gray},             {"Cyan", is_cyan},     {"Orange", is_orange},
    {"Brown", is_brown},           {"Magenta", is_magenta},
    {"Light Blue", is_light_blue}, {"Yellow-Green", is_yellow_green},
    {"Purple", is_purple}};

/* The two hue classes that hold two names each are told apart by order: the first name of a pair must be
 * lighter than the second by at least the margin. A broken pair names both indices. */
#define COLOUR_LUMA_MARGIN 32
static const struct {
  const char *lighter;
  const char *darker;
} colour_order[2] = {{"Green", "Grass Green"}, {"Light Blue", "Blue"}};
/* colour-predicates-frozen-end */

/* Parses the name file fail-closed: indices 0 to 15 once each, the one tag, a name with a predicate, and no
 * name twice. `predicate_of[n]` receives the predicate row of index n. */
static int colour_names_load(const char *path, unsigned predicate_of[COLOUR_COUNT])
{
  int seen_index[COLOUR_COUNT] = {0};
  int seen_name[COLOUR_COUNT] = {0};
  unsigned rows = 0u;
  char line[256];
  const char *why = NULL;
  FILE *f = fopen(path, "r");
  if (f == NULL) {
    printf("-- FAIL libretro-colours-names: cannot open %s\n", path);
    return 0;
  }
  while (why == NULL && fgets(line, (int)sizeof line, f) != NULL) {
    static const char tag[] = " tier1-primary-doc ";
    size_t len = strlen(line);
    char *end = NULL;
    const char *name;
    unsigned long index;
    unsigned p;
    if (len == 0u || line[len - 1u] != '\n') {
      why = "a line is too long or has no newline";
      break;
    }
    line[len - 1u] = '\0';
    if (line[0] == '#') {
      continue;
    }
    if (line[0] < '0' || line[0] > '9') {
      why = "a row does not start with an index";
      break;
    }
    index = strtoul(line, &end, 10);
    if (index >= COLOUR_COUNT || strncmp(end, tag, sizeof tag - 1u) != 0) {
      why = "an index is out of range or a tag is not tier1-primary-doc";
      break;
    }
    name = end + sizeof tag - 1u;
    for (p = 0u; p < COLOUR_COUNT; p++) {
      if (strcmp(name, colour_predicates[p].name) == 0) {
        break;
      }
    }
    if (p == COLOUR_COUNT) {
      why = "a name has no predicate";
    } else if (seen_index[index] != 0 || seen_name[p] != 0) {
      why = "an index or a name is repeated";
    } else {
      seen_index[index] = 1;
      seen_name[p] = 1;
      predicate_of[index] = p;
      rows++;
    }
  }
  if (why == NULL && ferror(f) != 0) {
    why = "read error";
  }
  (void)fclose(f);
  if (why == NULL && rows != COLOUR_COUNT) {
    why = "not every index from 0 to 15 has a row";
  }
  if (why != NULL) {
    printf("-- FAIL libretro-colours-names: %s\n", why);
    return 0;
  }
  return 1;
}

/* The one judge, used for the module's frame and for every stand-in. Guards first: a frame, then sixteen
 * uniform cells with sixteen different words and nothing but cell 0's word outside them. Only then the classes. */
static int colour_judge(const char *names_path)
{
  uint32_t cell[COLOUR_COUNT];
  unsigned counted[COLOUR_COUNT] = {0u};
  unsigned predicate_of[COLOUR_COUNT] = {0u};
  unsigned lighter[2] = {0u, 0u};
  unsigned darker[2] = {0u, 0u};
  colour_class k[COLOUR_COUNT];
  int wrong[COLOUR_COUNT] = {0};
  int any = 0;
  unsigned n;
  unsigned m;
  unsigned x;
  unsigned y;

  if (colour_bad_geometry != 0 || colour_have == 0) {
    printf("-- FAIL libretro-colours-geometry: bad-geometry=%d frame=%d\n", colour_bad_geometry, colour_have);
    return 1;
  }
  for (n = 0u; n < COLOUR_COUNT; n++) {
    cell[n] = colour_frame[8u * n];
  }
  for (y = 0u; y < COLOUR_HEIGHT; y++) {
    for (x = 0u; x < COLOUR_WIDTH; x++) {
      const uint32_t word = colour_frame[y * COLOUR_WIDTH + x];
      const int inside = y < 16u && x < 8u * COLOUR_COUNT;
      n = inside ? x / 8u : 0u;
      if (word != cell[n]) {
        printf("-- FAIL libretro-colours-cells: x=%u y=%u is %08" PRIX32 ", expected %08" PRIX32 " of cell %u\n", x, y,
               word, cell[n], n);
        return 1;
      }
    }
  }
  for (n = 0u; n < COLOUR_COUNT; n++) {
    for (m = n + 1u; m < COLOUR_COUNT; m++) {
      if (cell[n] == cell[m]) {
        printf("-- FAIL libretro-colours-cells: cells %u and %u hold the same word %08" PRIX32 "\n", n, m, cell[n]);
        return 1;
      }
    }
  }
  for (x = 0u; x < COLOUR_WIDTH * COLOUR_HEIGHT; x++) {
    for (n = 0u; n < COLOUR_COUNT; n++) {
      if (colour_frame[x] == cell[n]) {
        counted[n]++;
      }
    }
  }
  printf("-- libretro-colours-cells distinct=16 index0=%u others=%u\n", counted[0], counted[1]);

  if (!colour_names_load(names_path, predicate_of)) {
    return 1;
  }
  for (n = 0u; n < COLOUR_COUNT; n++) {
    k[n] = colour_classify(cell[n]);
    if (!colour_predicates[predicate_of[n]].holds(&k[n])) {
      wrong[n] = 1;
    }
  }
  for (m = 0u; m < 2u; m++) {
    for (n = 0u; n < COLOUR_COUNT; n++) {
      if (strcmp(colour_predicates[predicate_of[n]].name, colour_order[m].lighter) == 0) {
        lighter[m] = n;
      }
      if (strcmp(colour_predicates[predicate_of[n]].name, colour_order[m].darker) == 0) {
        darker[m] = n;
      }
    }
    if (k[lighter[m]].luma < k[darker[m]].luma + COLOUR_LUMA_MARGIN) {
      wrong[lighter[m]] = 1;
      wrong[darker[m]] = 1;
    }
  }
  for (n = 0u; n < COLOUR_COUNT; n++) {
    if (wrong[n] != 0) {
      printf("%s%u", any != 0 ? "," : "-- FAIL libretro-colours-class: indices=", n);
      any = 1;
    }
  }
  if (any != 0) {
    printf("\n");
    return 1;
  }
  printf("-- libretro-colours result=pass indices=16 distinct=16\n");
  return 0;
}

static void colour_fill_cell(unsigned n, uint32_t word)
{
  unsigned x;
  unsigned y;
  for (y = 0u; y < 16u; y++) {
    for (x = 0u; x < 8u; x++) {
      colour_frame[y * COLOUR_WIDTH + 8u * n + x] = word;
    }
  }
}

/* The stand-in that needs no module: the sixteen words of the preview table the converter held at the freeze,
 * typed here as test data, in a frame laid out as the scene lays it out. */
static int colour_old_table_standin(const char *names_path)
{
  static const uint32_t old_words[COLOUR_COUNT] = {
      UINT32_C(0x000000), UINT32_C(0x2222AA), UINT32_C(0xAA2222), UINT32_C(0xCC8822),
      UINT32_C(0x228822), UINT32_C(0x22AAAA), UINT32_C(0xAA22AA), UINT32_C(0xDDDD33),
      UINT32_C(0x555555), UINT32_C(0x6666EE), UINT32_C(0xEE6666), UINT32_C(0xFFBB66),
      UINT32_C(0x66CC66), UINT32_C(0x66EEEE), UINT32_C(0xEE66EE), UINT32_C(0xFFFFFF)};
  unsigned n;
  unsigned x;
  for (x = 0u; x < COLOUR_WIDTH * COLOUR_HEIGHT; x++) {
    colour_frame[x] = old_words[0];
  }
  for (n = 0u; n < COLOUR_COUNT; n++) {
    colour_fill_cell(n, old_words[n]);
  }
  colour_have = 1;
  return colour_judge(names_path);
}

static int mode_colours(probe_api *api, const char *names_path, const char *standin)
{
  unsigned call;
  colour_capture = 1;
  cap_capture = 0;
  for (call = 0u; call < COLOUR_RUNS; call++) {
    colour_have = 0; /* the frame judged is the one the last run delivered */
    api->run();
  }
  colour_capture = 0;
  if (standin != NULL && colour_have != 0) {
    static const struct {
      const char *kind;
      unsigned a;
      unsigned b;
    } swaps[3] = {{"swap-2-9", 2u, 9u}, {"swap-4-5", 4u, 5u}, {"swap-1-13", 1u, 13u}};
    unsigned i;
    for (i = 0u; i < 3u; i++) {
      if (strcmp(standin, swaps[i].kind) == 0) {
        const uint32_t a = colour_frame[8u * swaps[i].a];
        const uint32_t b = colour_frame[8u * swaps[i].b];
        colour_fill_cell(swaps[i].a, b);
        colour_fill_cell(swaps[i].b, a);
      }
    }
    /* Both words satisfy Blue and Light Blue, with Blue (index 1) the lighter: only the order rule refuses them. */
    if (strcmp(standin, "order-1-13") == 0) {
      colour_fill_cell(1u, UINT32_C(0x6090F0));
      colour_fill_cell(13u, UINT32_C(0x5080E8));
    }
    if (strcmp(standin, "blank") == 0) {
      memset(colour_frame, 0, sizeof colour_frame);
    }
  }
  return colour_judge(names_path);
}

/* ---- --mode picture (plan 88-01, PIC-02 and PIC-03) ------------------------------------ */

/* The expected words are typed here, not read from the converter. They were frozen with the scenes, before the
 * profile or the renderer changed (docs/video/diag-stic-2-derivation.md, the Phase 88 amendment). */
#define PICTURE_INDEX0 UINT32_C(0x000000)
#define PICTURE_INDEX1 UINT32_C(0x1040E0)
#define PICTURE_INDEX2 UINT32_C(0xD02020)
#define PICTURE_INDEX5 UINT32_C(0x30C040)
#define PICTURE_BLANK UINT32_C(0xFF00FF)

typedef enum picture_scene { PICTURE_DELAY, PICTURE_DELAY_ZERO, PICTURE_CARD_FGBG, PICTURE_CARD_CS } picture_scene;

static const char *const picture_scenes[] = {"delay", "delay-zero", "card-fgbg", "card-cs"};
static const char *const picture_standins[] = {"magenta", "exposed-card", "interior", "delayed",
                                               "card74",  "fgbg",         "ram-drop", "short"};

static int picture_name_index(const char *name, const char *const *names, unsigned count)
{
  unsigned i;
  for (i = 0u; i < count; i++) {
    if (strcmp(name, names[i]) == 0) {
      return (int)i;
    }
  }
  return -1;
}

/* The positions that horizontal delay 3 and vertical delay 2 expose. */
static int picture_exposed(unsigned x, unsigned y) { return x < 3u || y < 4u; }

static uint32_t picture_expected_word(picture_scene scene, unsigned x, unsigned y)
{
  const unsigned sprite0 = scene == PICTURE_CARD_FGBG ? 44u : 40u;
  if (scene == PICTURE_DELAY) {
    return picture_exposed(x, y) ? PICTURE_INDEX2 : PICTURE_INDEX1;
  }
  if (scene == PICTURE_DELAY_ZERO) {
    return PICTURE_INDEX1;
  }
  if (y >= 80u && y < 96u) {
    if (x >= sprite0 && x < sprite0 + 4u) {
      return PICTURE_INDEX2;
    }
    if (x >= 80u && x < 84u) {
      return PICTURE_INDEX5;
    }
  }
  return PICTURE_INDEX0;
}

static void picture_fill_rows(unsigned x0, uint32_t word)
{
  unsigned x;
  unsigned y;
  for (y = 80u; y < 96u; y++) {
    for (x = x0; x < x0 + 4u; x++) {
      colour_frame[y * COLOUR_WIDTH + x] = word;
    }
  }
}

/* A stand-in never depends on the picture the module drew: the whole frame is replaced by the expected frame of
 * the scene, one defect is applied, and the same judge reads it. */
static void picture_paint(picture_scene scene, const char *standin)
{
  unsigned x;
  unsigned y;
  for (y = 0u; y < COLOUR_HEIGHT; y++) {
    for (x = 0u; x < COLOUR_WIDTH; x++) {
      uint32_t word = picture_expected_word(scene, x, y);
      if (picture_exposed(x, y)) {
        if (strcmp(standin, "magenta") == 0) {
          word = PICTURE_BLANK;
        } else if (strcmp(standin, "exposed-card") == 0) {
          word = PICTURE_INDEX1;
        } else if (strcmp(standin, "delayed") == 0) {
          word = PICTURE_INDEX2;
        }
      }
      colour_frame[y * COLOUR_WIDTH + x] = word;
    }
  }
  if (strcmp(standin, "interior") == 0) {
    colour_frame[4u * COLOUR_WIDTH + 3u] = PICTURE_INDEX2;
  } else if (strcmp(standin, "card74") == 0) {
    picture_fill_rows(40u, PICTURE_INDEX2);
    picture_fill_rows(44u, PICTURE_INDEX0);
  } else if (strcmp(standin, "fgbg") == 0) {
    picture_fill_rows(40u, PICTURE_INDEX0);
    picture_fill_rows(44u, PICTURE_INDEX2);
  } else if (strcmp(standin, "ram-drop") == 0) {
    picture_fill_rows(80u, PICTURE_INDEX0);
  }
}

/* The one judge, used for the module's frame and for every stand-in. Every count printed is taken from the
 * judged frame. */
static int picture_judge(picture_scene scene)
{
  const unsigned total = COLOUR_WIDTH * COLOUR_HEIGHT;
  unsigned at;
  unsigned count = 0u;

  if (colour_bad_geometry != 0 || colour_have == 0) {
    printf("-- FAIL libretro-picture-geometry: bad-geometry=%d frame=%d\n", colour_bad_geometry, colour_have);
    return 1;
  }
  if (scene == PICTURE_DELAY) {
    unsigned exposed = 0u;
    for (at = 0u; at < total; at++) {
      count += colour_frame[at] == PICTURE_BLANK ? 1u : 0u;
    }
    if (count != 0u) {
      printf("-- FAIL libretro-picture-delay-magenta: count=%u\n", count);
      return 1;
    }
    for (at = 0u; at < total; at++) {
      if (picture_exposed(at % COLOUR_WIDTH, at / COLOUR_WIDTH) && colour_frame[at] != PICTURE_INDEX2) {
        printf("-- FAIL libretro-picture-delay-exposed: x=%u y=%u is %08" PRIX32 ", expected %08" PRIX32 "\n",
               at % COLOUR_WIDTH, at / COLOUR_WIDTH, colour_frame[at], PICTURE_INDEX2);
        return 1;
      }
    }
    for (at = 0u; at < total; at++) {
      if (!picture_exposed(at % COLOUR_WIDTH, at / COLOUR_WIDTH) && colour_frame[at] != PICTURE_INDEX1) {
        printf("-- FAIL libretro-picture-delay-card: x=%u y=%u is %08" PRIX32 ", expected %08" PRIX32 "\n",
               at % COLOUR_WIDTH, at / COLOUR_WIDTH, colour_frame[at], PICTURE_INDEX1);
        return 1;
      }
    }
    for (at = 0u; at < total; at++) {
      exposed += colour_frame[at] == PICTURE_INDEX2 ? 1u : 0u;
      count += colour_frame[at] == PICTURE_INDEX1 ? 1u : 0u;
    }
    printf("-- libretro-picture result=pass scene=delay exposed=%u card=%u\n", exposed, count);
    return 0;
  }
  for (at = 0u; at < total; at++) {
    const uint32_t want = picture_expected_word(scene, at % COLOUR_WIDTH, at / COLOUR_WIDTH);
    if (colour_frame[at] != want) {
      printf("-- FAIL libretro-picture-%s: x=%u y=%u is %08" PRIX32 ", expected %08" PRIX32 "\n",
             scene == PICTURE_DELAY_ZERO ? "delay-zero" : "card", at % COLOUR_WIDTH, at / COLOUR_WIDTH,
             colour_frame[at], want);
      return 1;
    }
  }
  for (at = 0u; at < total; at++) {
    count += colour_frame[at] != PICTURE_INDEX0 ? 1u : 0u;
  }
  printf("-- libretro-picture result=pass scene=%s %s=%u\n", picture_scenes[scene],
         scene == PICTURE_DELAY_ZERO ? "card" : "sprite", count);
  return 0;
}

static int mode_picture(probe_api *api, picture_scene scene, const char *standin)
{
  unsigned call;
  colour_capture = 1;
  cap_capture = 0;
  for (call = 0u; call < COLOUR_RUNS; call++) {
    colour_have = 0; /* the frame judged is the one the last run delivered */
    api->run();
  }
  colour_capture = 0;
  if (standin != NULL && colour_have != 0) {
    if (strcmp(standin, "short") == 0) {
      colour_have = 0;
    } else {
      picture_paint(scene, standin);
    }
  }
  return picture_judge(scene);
}

/* ---- --mode palette and --mode capture-k (plan 96-01, CAP-03, D-96-02) ------------------ */

/* A non-negative decimal argument; 0 when the whole string is not one. */
static int parse_uint_arg(const char *s, unsigned *out)
{
  char *end = NULL;
  unsigned long n;

  if (s == NULL || s[0] == '\0' || s[0] == '-' || s[0] == '+') {
    return 0;
  }
  n = strtoul(s, &end, 10);
  if (end == s || end == NULL || *end != '\0' || n > UINT_MAX) {
    return 0;
  }
  *out = (unsigned)n;
  return 1;
}

/* The runner's text algorithm exactly: each of the 192 rows is `width` uppercase hex digits plus one newline,
 * streamed through the one SHA-256 this tree has. The selected plane carries only indices 0..15 (a blank is
 * refused before this is called). */
static void cap_hash_text(const uint8_t *plane, uint32_t width, uint32_t height, uint8_t out[32])
{
  static const char digits[] = "0123456789ABCDEF";
  ivs_sha256 h;
  uint8_t line[CAP_WIDTH + 1u];
  uint32_t y;

  ivs_sha256_init(&h);
  for (y = 0u; y < height; y++) {
    uint32_t x;
    for (x = 0u; x < width; x++) {
      line[x] = (uint8_t)digits[plane[(size_t)y * width + x]];
    }
    line[width] = (uint8_t)'\n';
    ivs_sha256_update(&h, line, (size_t)width + 1u);
  }
  ivs_sha256_final(&h, out);
}

static void cap_print_sha(const uint8_t d[32])
{
  unsigned i;
  for (i = 0u; i < 32u; i++) {
    printf("%02x", (unsigned)d[i]);
  }
}

/* --mode palette: print the 17 entries of the module's ONE palette. It takes only the module path and returns
 * before dlopen, like demo-null and descriptors, because the palette is a compile-time property of the object the
 * module and this probe share. */
static int mode_palette(void)
{
  uint32_t i;

  printf("palette entries=%u\n", (unsigned)IVS_FRAMEPPM_PALETTE_ENTRIES);
  for (i = 0u; i < IVS_FRAMEPPM_PALETTE_ENTRIES; i++) {
    uint8_t rgb[3];
    if (ivs_frameppm_palette(i, rgb) != 1) {
      printf("-- FAIL libretro-capture-k-palette: entry=%u\n", (unsigned)i);
      return 1;
    }
    printf("palette %u %u %u %u\n", (unsigned)i, (unsigned)rgb[0], (unsigned)rgb[1], (unsigned)rgb[2]);
  }
  return 0;
}

/* --mode capture-k: select the frame at --frame-index from the module's delivered XRGB plane, map it back through
 * the one palette, hash its index rows as the runner does, count uniform deliveries, and print a bounded PCM
 * summary. Every failure is one named `-- FAIL` line and a non-zero exit; a missing delivery, wrong geometry, an
 * unmapped word, a blank in the selected frame, an over-cap PCM batch and an empty PCM stream are never skips. */
static int mode_capture_k(const probe_api *api, unsigned frame_index, unsigned max_frames, int pcm,
                          unsigned pcm_max_frames, unsigned distinct_min)
{
  unsigned k;
  unsigned a;
  unsigned b;
  size_t i;
  unsigned peak = 0u;
  long first_nonzero = -1;
  int ok = 1;

  memset(&demo, 0, sizeof demo);
  memset(&obj, 0, sizeof obj);
  memset(colour_frame, 0, sizeof colour_frame);
  demo_capture = 0;
  obj_capture = 0;
  colour_capture = 0;
  colour_have = 0;
  colour_bad_geometry = 0;
  analog_mode = 0;
  options_mode = 0;
  ports_standin = PORTS_STANDIN_PASS;
  drive_active = 0;
  load_frame_capture = 0;
  cap_capture = 0;
  cap_frame_index = frame_index;
  cap_distinct_min = distinct_min;
  cap_delivered = 0u;
  cap_uniform = 0u;
  cap_selected_seen = 0;
  cap_bad_geometry = 0;
  cap_bad_palette = 0;
  cap_blank = 0;
  cap_pcm_flag = pcm;
  cap_pcm_cap = (size_t)pcm_max_frames;
  cap_pcm_frames = 0u;
  cap_pcm_overflow = 0;
  cap_pcm = NULL;
  memset(cap_frame, 0, sizeof cap_frame);

  /* Build the reverse map from the module's own palette and refuse a duplicate triple: two entries with the same
   * colour would make every reverse lookup ambiguous. */
  for (a = 0u; a < IVS_FRAMEPPM_PALETTE_ENTRIES; a++) {
    uint8_t rgb[3];
    if (ivs_frameppm_palette(a, rgb) != 1) {
      printf("-- FAIL libretro-capture-k-palette: entry=%u\n", a);
      return 1;
    }
    cap_reverse[a] = ((uint32_t)rgb[0] << 16) | ((uint32_t)rgb[1] << 8) | (uint32_t)rgb[2];
  }
  for (a = 0u; a < IVS_FRAMEPPM_PALETTE_ENTRIES; a++) {
    for (b = a + 1u; b < IVS_FRAMEPPM_PALETTE_ENTRIES; b++) {
      if (cap_reverse[a] == cap_reverse[b]) {
        printf("-- FAIL libretro-capture-k-palette: entries %u and %u share %06" PRIx32 "\n", a, b, cap_reverse[a]);
        return 1;
      }
    }
  }

  if (pcm != 0) {
    if (cap_pcm_cap == 0u || cap_pcm_cap > SIZE_MAX / (2u * sizeof(int16_t))) {
      printf("-- FAIL libretro-capture-k-pcm-overflow: --pcm-max-frames=%u is not a usable buffer size\n",
             pcm_max_frames);
      return 1;
    }
    cap_pcm = (int16_t *)malloc(cap_pcm_cap * 2u * sizeof(int16_t));
    if (cap_pcm == NULL) {
      printf("-- FAIL libretro-capture-k-pcm-overflow: no storage for %u stereo frames\n", pcm_max_frames);
      return 1;
    }
  }

  cap_capture = 1;
  for (k = 0u; k < max_frames; k++) {
    api->run();
  }
  cap_capture = 0;

  if (cap_bad_geometry != 0) {
    printf("-- FAIL libretro-capture-k-geometry: a delivered frame was not %ux%u at pitch >= %u\n",
           (unsigned)CAP_WIDTH, (unsigned)CAP_HEIGHT, (unsigned)(CAP_WIDTH * sizeof(uint32_t)));
    ok = 0;
  } else if (cap_bad_palette != 0) {
    printf("-- FAIL libretro-capture-k-palette: an XRGB word is not an entry of the module's palette\n");
    ok = 0;
  } else if (cap_blank != 0) {
    printf("-- FAIL libretro-capture-k-blank: the selected frame carries a blank position\n");
    ok = 0;
  } else if (cap_selected_seen == 0 || cap_delivered != max_frames) {
    printf("-- FAIL libretro-capture-k-missing: frame=%u delivered=%u runs=%u\n", frame_index, cap_delivered,
           max_frames);
    ok = 0;
  } else if (pcm != 0 && cap_pcm_overflow != 0) {
    printf("-- FAIL libretro-capture-k-pcm-overflow: the delivery or running total exceeded %u stereo frames\n",
           pcm_max_frames);
    ok = 0;
  } else if (pcm != 0 && cap_pcm_frames == 0u) {
    printf("-- FAIL libretro-capture-k-pcm-empty: the run delivered no audio frames\n");
    ok = 0;
  }

  if (ok != 0) {
    uint8_t sha[IVS_SHA256_DIGEST_BYTES];
    cap_hash_text(cap_frame, CAP_WIDTH, CAP_HEIGHT, sha);
    printf("-- libretro-capture-k frame=%u sha256=", frame_index);
    cap_print_sha(sha);
    printf(" uniform=%u frames=%u", cap_uniform, cap_delivered);
    if (pcm != 0) {
      for (i = 0u; i < cap_pcm_frames; i++) {
        const int l = (int)cap_pcm[2u * i];
        const int r = (int)cap_pcm[2u * i + 1u];
        const int al = l < 0 ? -l : l;
        const int ar = r < 0 ? -r : r;
        if ((unsigned)al > peak) {
          peak = (unsigned)al;
        }
        if ((unsigned)ar > peak) {
          peak = (unsigned)ar;
        }
        if (first_nonzero < 0 && (l != 0 || r != 0)) {
          first_nonzero = (long)i;
        }
      }
      printf(" pcm-frames=%u pcm-peak=%u pcm-first-nonzero=%ld", (unsigned)cap_pcm_frames, peak, first_nonzero);
    }
    printf("\n");
  }

  free(cap_pcm);
  cap_pcm = NULL;
  return ok == 1 ? 0 : 1;
}

/* ---- main ---------------------------------------------------------------------------- */

static void usage(void)
{
  printf("usage: ivs_libretro_probe <module> [<system dir> <cart path> | -- <system dir> <cart path>] [--mode frame|av|input|analog|ports|options|guest-readback|state|descriptors|objective|demo-output|demo-ordinary|demo-null|demo-reload|colours|picture|load-frames|fault|stub-load|palette|capture-k]\n"
         "       [--standin pass|blank|missing|stuck-idle|bad-geometry|late] [--refuse-format] [--input-table <path>]\n"
         "       [--analog-standin pass|never|always|joypad-dead] [--state-ids <path>] [--ivsn-literals <path>] [--objective-ids <path>]\n"
         "       [--objective-role positive|suppressed-action|beacon-stall|video-blank|audio-blank]\n"
         "       [--ports-standin pass|none|port0-only] [--options-ids <path>] [--options-standin changed-default|disabled-default] [--options-answer <k=v>]\n"
         "       [--mem-ids <path>] [--mapping-ids <path>] [--guest-lane inventory|default] [--guest-standin pass|cached|constant|sector-off|wrong-base|stale|swap]\n"
         "       [--load-standin skip] (--mode load-frames)\n"
         "       [--frame-index <k>] [--max-frames <n>] [--pcm] [--pcm-max-frames <n>] [--distinct-min <n>] (--mode capture-k)\n"
         "       [--colour-names <path>] [--colours-standin old-table|swap-2-9|swap-4-5|swap-1-13|order-1-13|blank]\n"
         "       [--picture-scene delay|delay-zero|card-fgbg|card-cs] [--picture-standin magenta|exposed-card|interior|delayed|card74|fgbg|ram-drop|short]\n");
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
  const char *objective_ids = NULL;
  const char *objective_role = NULL;
  const char *analog_standin_arg = NULL;
  const char *ports_standin_arg = NULL;
  const char *options_ids = NULL;
  const char *options_standin_arg = NULL;
  const char *options_answer_arg = NULL;
  const char *mem_ids = NULL;
  const char *mapping_ids = NULL;
  const char *guest_lane_arg = NULL;
  const char *guest_standin_arg = NULL;
  const char *demo_standin_kind = NULL;
  const char *load_standin_arg = NULL;
  const char *colour_names = NULL;
  const char *colours_standin = NULL;
  const char *picture_scene_arg = NULL;
  const char *picture_standin = NULL;
  int picture_scene_index = -1;
  unsigned cap_frame_arg = 0u;
  unsigned cap_max_arg = 0u;
  unsigned cap_pcm_max_arg = 262144u;
  unsigned cap_distinct_arg = 2u;
  int cap_frame_set = 0;
  int cap_max_set = 0;
  int cap_pcm_want = 0;
  int cap_pcm_max_set = 0;
  int cap_distinct_set = 0;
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
    } else if (strcmp(argv[i], "--options-ids") == 0) {
      if (i + 1 >= argc) {
        usage();
        return 1;
      }
      i++;
      options_ids = argv[i];
    } else if (strcmp(argv[i], "--options-standin") == 0) {
      if (i + 1 >= argc) {
        usage();
        return 1;
      }
      i++;
      options_standin_arg = argv[i];
    } else if (strcmp(argv[i], "--options-answer") == 0) {
      if (i + 1 >= argc) {
        usage();
        return 1;
      }
      i++;
      options_answer_arg = argv[i];
    } else if (strcmp(argv[i], "--mem-ids") == 0) {
      if (i + 1 >= argc) {
        usage();
        return 1;
      }
      i++;
      mem_ids = argv[i];
    } else if (strcmp(argv[i], "--mapping-ids") == 0) {
      if (i + 1 >= argc) {
        usage();
        return 1;
      }
      i++;
      mapping_ids = argv[i];
    } else if (strcmp(argv[i], "--guest-lane") == 0) {
      if (i + 1 >= argc) {
        usage();
        return 1;
      }
      i++;
      guest_lane_arg = argv[i];
    } else if (strcmp(argv[i], "--guest-standin") == 0) {
      if (i + 1 >= argc) {
        usage();
        return 1;
      }
      i++;
      guest_standin_arg = argv[i];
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
    } else if (strcmp(argv[i], "--objective-ids") == 0) {
      if (i + 1 >= argc) {
        usage();
        return 1;
      }
      i++;
      objective_ids = argv[i];
    } else if (strcmp(argv[i], "--objective-role") == 0) {
      if (i + 1 >= argc) {
        usage();
        return 1;
      }
      i++;
      objective_role = argv[i];
    } else if (strcmp(argv[i], "--analog-standin") == 0) {
      if (i + 1 >= argc) {
        usage();
        return 1;
      }
      i++;
      analog_standin_arg = argv[i];
    } else if (strcmp(argv[i], "--ports-standin") == 0) {
      if (i + 1 >= argc) {
        usage();
        return 1;
      }
      i++;
      ports_standin_arg = argv[i];
    } else if (strcmp(argv[i], "--colour-names") == 0) {
      if (i + 1 >= argc) {
        usage();
        return 1;
      }
      i++;
      colour_names = argv[i];
    } else if (strcmp(argv[i], "--colours-standin") == 0) {
      if (i + 1 >= argc) {
        usage();
        return 1;
      }
      i++;
      colours_standin = argv[i];
    } else if (strcmp(argv[i], "--picture-scene") == 0) {
      if (i + 1 >= argc) {
        usage();
        return 1;
      }
      i++;
      picture_scene_arg = argv[i];
    } else if (strcmp(argv[i], "--picture-standin") == 0) {
      if (i + 1 >= argc) {
        usage();
        return 1;
      }
      i++;
      picture_standin = argv[i];
    } else if (strcmp(argv[i], "--standin") == 0) {
      if (i + 1 >= argc) {
        usage();
        return 1;
      }
      i++;
      demo_standin_kind = argv[i];
    } else if (strcmp(argv[i], "--load-standin") == 0) {
      if (i + 1 >= argc) {
        usage();
        return 1;
      }
      i++;
      load_standin_arg = argv[i];
    } else if (strcmp(argv[i], "--frame-index") == 0) {
      if (i + 1 >= argc || !parse_uint_arg(argv[i + 1], &cap_frame_arg)) {
        usage();
        return 1;
      }
      i++;
      cap_frame_set = 1;
    } else if (strcmp(argv[i], "--max-frames") == 0) {
      if (i + 1 >= argc || !parse_uint_arg(argv[i + 1], &cap_max_arg)) {
        usage();
        return 1;
      }
      i++;
      cap_max_set = 1;
    } else if (strcmp(argv[i], "--pcm") == 0) {
      cap_pcm_want = 1;
    } else if (strcmp(argv[i], "--pcm-max-frames") == 0) {
      if (i + 1 >= argc || !parse_uint_arg(argv[i + 1], &cap_pcm_max_arg)) {
        usage();
        return 1;
      }
      i++;
      cap_pcm_max_set = 1;
    } else if (strcmp(argv[i], "--distinct-min") == 0) {
      if (i + 1 >= argc || !parse_uint_arg(argv[i + 1], &cap_distinct_arg)) {
        usage();
        return 1;
      }
      i++;
      cap_distinct_set = 1;
    } else {
      usage();
      return 1;
    }
  }
  /* A mode that is not one of the known modes is a usage error, never a silent `frame`. */
  if (strcmp(mode, "frame") != 0 && strcmp(mode, "av") != 0 && strcmp(mode, "input") != 0 &&
      strcmp(mode, "analog") != 0 && strcmp(mode, "ports") != 0 && strcmp(mode, "state") != 0 &&
      strcmp(mode, "options") != 0 &&
      strcmp(mode, "guest-readback") != 0 &&
      strcmp(mode, "descriptors") != 0 &&
      strcmp(mode, "objective") != 0 &&
      strcmp(mode, "demo-output") != 0 && strcmp(mode, "demo-ordinary") != 0 && strcmp(mode, "demo-null") != 0 &&
      strcmp(mode, "demo-reload") != 0 && strcmp(mode, "colours") != 0 && strcmp(mode, "picture") != 0 &&
      strcmp(mode, "load-frames") != 0 && strcmp(mode, "fault") != 0 &&
      strcmp(mode, "stub-load") != 0 && strcmp(mode, "palette") != 0 &&
      strcmp(mode, "capture-k") != 0) {
    usage();
    return 1;
  }
  if ((strcmp(mode, "demo-output") == 0) != (demo_standin_kind != NULL)) {
    printf("-- FAIL libretro-probe-usage: --mode demo-output and --standin must be used together\n");
    usage();
    return 1;
  }
  /* The descriptor mode reads the array the module answered before init, and the palette mode reads the object the
   * module compiles, so both take only the module path - exactly the demo-null branch shape: no system directory,
   * no content, no init. */
  if ((strcmp(mode, "demo-null") == 0 || strcmp(mode, "descriptors") == 0 || strcmp(mode, "palette") == 0) &&
      have_paths != 0) {
    printf("-- FAIL libretro-probe-usage: --mode %s takes only the module path\n", mode);
    usage();
    return 1;
  }
  if (strcmp(mode, "demo-null") != 0 && strcmp(mode, "descriptors") != 0 && strcmp(mode, "palette") != 0 &&
      have_paths == 0) {
    printf("-- FAIL libretro-probe-usage: this mode needs a system directory and content path\n");
    usage();
    return 1;
  }
  if (strcmp(mode, "input") == 0 && (input_table == NULL || ivsn_literals == NULL)) {
    printf("-- FAIL libretro-probe-usage: --mode input needs --input-table and --ivsn-literals\n");
    usage();
    return 1;
  }
  if (strcmp(mode, "fault") == 0 && input_table == NULL) {
    printf("-- FAIL libretro-probe-usage: --mode fault needs --input-table\n");
    usage();
    return 1;
  }
  if (strcmp(mode, "analog") == 0) {
    if (input_table == NULL || ivsn_literals == NULL) {
      printf("-- FAIL libretro-probe-usage: --mode analog needs --input-table and --ivsn-literals\n");
      usage();
      return 1;
    }
    if (analog_standin_arg == NULL || strcmp(analog_standin_arg, "pass") == 0) {
      analog_standin = ANALOG_STANDIN_PASS;
    } else if (strcmp(analog_standin_arg, "never") == 0) {
      analog_standin = ANALOG_STANDIN_NEVER;
    } else if (strcmp(analog_standin_arg, "always") == 0) {
      analog_standin = ANALOG_STANDIN_ALWAYS;
    } else if (strcmp(analog_standin_arg, "joypad-dead") == 0) {
      analog_standin = ANALOG_STANDIN_JOYPAD_DEAD;
    } else {
      printf("-- FAIL libretro-probe-usage: unknown --analog-standin %s\n", analog_standin_arg);
      usage();
      return 1;
    }
  } else if (analog_standin_arg != NULL) {
    printf("-- FAIL libretro-probe-usage: --analog-standin is accepted only with --mode analog\n");
    usage();
    return 1;
  }
  if (strcmp(mode, "ports") == 0) {
    if (input_table == NULL || ivsn_literals == NULL) {
      printf("-- FAIL libretro-probe-usage: --mode ports needs --input-table and --ivsn-literals\n");
      usage();
      return 1;
    }
    if (ports_standin_arg == NULL || strcmp(ports_standin_arg, "pass") == 0) {
      ports_standin = PORTS_STANDIN_PASS;
    } else if (strcmp(ports_standin_arg, "none") == 0) {
      ports_standin = PORTS_STANDIN_NONE;
    } else if (strcmp(ports_standin_arg, "port0-only") == 0) {
      ports_standin = PORTS_STANDIN_PORT0_ONLY;
    } else {
      printf("-- FAIL libretro-probe-usage: unknown --ports-standin %s\n", ports_standin_arg);
      usage();
      return 1;
    }
  } else if (ports_standin_arg != NULL) {
    printf("-- FAIL libretro-probe-usage: --ports-standin is accepted only with --mode ports\n");
    usage();
    return 1;
  }
  /* --options-answer pins the scheme a mode that omits the option measures. Only --mode input and --mode
   * ports take it: those are the two modes whose 31-row table is the keypad-first scheme. */
  if (strcmp(mode, "input") == 0 || strcmp(mode, "ports") == 0) {
    if (options_answer_arg != NULL) {
      options_answer = options_answer_arg;
      options_answer_on = 1;
    }
  } else if (options_answer_arg != NULL) {
    printf("-- FAIL libretro-probe-usage: --options-answer is accepted only with --mode input or --mode ports\n");
    usage();
    return 1;
  }
  /* The demo modes press JOYPAD_B and expect the keypad-first KEY 1 word (the committed pressed=00D02020), so
   * they pin the scheme they measure at load, exactly as the input and ports modes do. */
  if (strcmp(mode, "demo-ordinary") == 0 || strcmp(mode, "demo-null") == 0 || strcmp(mode, "demo-reload") == 0) {
    options_answer = "ivs_dpad_first=disabled";
    options_answer_on = 1;
  }
  if (strcmp(mode, "options") == 0) {
    if (options_ids == NULL || ivsn_literals == NULL) {
      printf("-- FAIL libretro-probe-usage: --mode options needs --options-ids and --ivsn-literals\n");
      usage();
      return 1;
    }
    if (options_standin_arg != NULL && strcmp(options_standin_arg, "changed-default") != 0 &&
        strcmp(options_standin_arg, "disabled-default") != 0) {
      printf("-- FAIL libretro-probe-usage: unknown --options-standin %s\n", options_standin_arg);
      usage();
      return 1;
    }
    options_mode = 1;
  } else if (options_standin_arg != NULL) {
    printf("-- FAIL libretro-probe-usage: --options-standin is accepted only with --mode options\n");
    usage();
    return 1;
  }
  if (strcmp(mode, "guest-readback") == 0) {
    if (input_table == NULL || ivsn_literals == NULL || mem_ids == NULL) {
      printf("-- FAIL libretro-guest-readback-usage: --mode guest-readback needs --input-table, --ivsn-literals "
             "and --mem-ids\n");
      usage();
      return 1;
    }
    if (guest_lane_arg == NULL || strcmp(guest_lane_arg, "inventory") == 0) {
      guest_lane = GUEST_LANE_INVENTORY;
    } else if (strcmp(guest_lane_arg, "default") == 0) {
      guest_lane = GUEST_LANE_DEFAULT;
    } else {
      printf("-- FAIL libretro-guest-readback-usage: unknown --guest-lane %s\n", guest_lane_arg);
      usage();
      return 1;
    }
    if (guest_lane == GUEST_LANE_DEFAULT && mapping_ids == NULL) {
      printf("-- FAIL libretro-guest-readback-usage: --guest-lane default needs --mapping-ids\n");
      usage();
      return 1;
    }
    if (guest_standin_arg == NULL || strcmp(guest_standin_arg, "pass") == 0) {
      guest_standin = GUEST_STANDIN_PASS;
    } else if (strcmp(guest_standin_arg, "cached") == 0) {
      guest_standin = GUEST_STANDIN_CACHED;
    } else if (strcmp(guest_standin_arg, "constant") == 0) {
      guest_standin = GUEST_STANDIN_CONSTANT;
    } else if (strcmp(guest_standin_arg, "sector-off") == 0) {
      guest_standin = GUEST_STANDIN_SECTOR_OFF;
    } else if (strcmp(guest_standin_arg, "wrong-base") == 0) {
      guest_standin = GUEST_STANDIN_WRONG_BASE;
    } else if (strcmp(guest_standin_arg, "stale") == 0) {
      guest_standin = GUEST_STANDIN_STALE;
    } else if (strcmp(guest_standin_arg, "swap") == 0) {
      guest_standin = GUEST_STANDIN_SWAP;
    } else {
      printf("-- FAIL libretro-guest-readback-usage: unknown --guest-standin %s\n", guest_standin_arg);
      usage();
      return 1;
    }
    guest_mode = 1;
  } else if (mem_ids != NULL || mapping_ids != NULL || guest_lane_arg != NULL || guest_standin_arg != NULL) {
    printf("-- FAIL libretro-guest-readback-usage: --mem-ids, --mapping-ids, --guest-lane and --guest-standin "
           "are accepted only with --mode guest-readback\n");
    usage();
    return 1;
  }
  if (strcmp(mode, "state") == 0 && (state_ids == NULL || ivsn_literals == NULL || input_table == NULL)) {
    printf("-- FAIL libretro-probe-usage: --mode state needs --state-ids, --ivsn-literals and --input-table\n");
    usage();
    return 1;
  }
  if (strcmp(mode, "objective") == 0) {
    if (objective_ids == NULL || objective_role == NULL) {
      printf("-- FAIL libretro-probe-usage: --mode objective needs --objective-ids and --objective-role\n");
      usage();
      return 1;
    }
    if (strcmp(objective_role, "positive") != 0 && strcmp(objective_role, "suppressed-action") != 0 &&
        strcmp(objective_role, "beacon-stall") != 0 && strcmp(objective_role, "video-blank") != 0 &&
        strcmp(objective_role, "audio-blank") != 0) {
      printf("-- FAIL libretro-probe-usage: unknown --objective-role %s\n", objective_role);
      usage();
      return 1;
    }
  }

  if (strcmp(mode, "colours") == 0) {
    if (colour_names == NULL) {
      printf("-- FAIL libretro-probe-usage: --mode colours needs --colour-names\n");
      usage();
      return 1;
    }
    if (colours_standin != NULL && strcmp(colours_standin, "old-table") != 0 &&
        strcmp(colours_standin, "swap-2-9") != 0 && strcmp(colours_standin, "swap-4-5") != 0 &&
        strcmp(colours_standin, "swap-1-13") != 0 && strcmp(colours_standin, "order-1-13") != 0 &&
        strcmp(colours_standin, "blank") != 0) {
      printf("-- FAIL libretro-probe-usage: unknown --colours-standin %s\n", colours_standin);
      usage();
      return 1;
    }
  } else if (colour_names != NULL || colours_standin != NULL) {
    printf("-- FAIL libretro-probe-usage: --colour-names and --colours-standin are accepted only with --mode colours\n");
    usage();
    return 1;
  }

  if (strcmp(mode, "picture") == 0) {
    if (picture_scene_arg == NULL) {
      printf("-- FAIL libretro-probe-usage: --mode picture needs --picture-scene\n");
      usage();
      return 1;
    }
    picture_scene_index = picture_name_index(picture_scene_arg, picture_scenes, 4u);
    if (picture_scene_index < 0) {
      printf("-- FAIL libretro-probe-usage: unknown --picture-scene %s\n", picture_scene_arg);
      usage();
      return 1;
    }
    if (picture_standin != NULL && picture_name_index(picture_standin, picture_standins, 8u) < 0) {
      printf("-- FAIL libretro-probe-usage: unknown --picture-standin %s\n", picture_standin);
      usage();
      return 1;
    }
  } else if (picture_scene_arg != NULL || picture_standin != NULL) {
    printf("-- FAIL libretro-probe-usage: --picture-scene and --picture-standin are accepted only with --mode picture\n");
    usage();
    return 1;
  }

  if (strcmp(mode, "load-frames") == 0) {
    if (load_standin_arg != NULL && strcmp(load_standin_arg, "skip") != 0) {
      printf("-- FAIL libretro-probe-usage: unknown --load-standin %s\n", load_standin_arg);
      usage();
      return 1;
    }
  } else if (load_standin_arg != NULL) {
    printf("-- FAIL libretro-probe-usage: --load-standin is accepted only with --mode load-frames\n");
    usage();
    return 1;
  }

  if (strcmp(mode, "capture-k") == 0) {
    /* At least one observation is required: a frame to select or the PCM summary. The default frame is 0 and the
     * default run is exactly long enough to deliver it; --max-frames overrides the run length. */
    if (cap_frame_set == 0 && cap_pcm_want == 0) {
      printf("-- FAIL libretro-probe-usage: --mode capture-k needs --frame-index or --pcm\n");
      usage();
      return 1;
    }
    if (cap_max_set == 0) {
      if (cap_frame_arg == UINT_MAX) {
        printf("-- FAIL libretro-probe-usage: --frame-index %u is too large for the default --max-frames\n",
               cap_frame_arg);
        usage();
        return 1;
      }
      cap_max_arg = cap_frame_arg + 1u;
    }
  } else if (cap_frame_set != 0 || cap_max_set != 0 || cap_pcm_want != 0 || cap_pcm_max_set != 0 ||
             cap_distinct_set != 0) {
    printf("-- FAIL libretro-probe-usage: --frame-index, --max-frames, --pcm, --pcm-max-frames and --distinct-min "
           "are accepted only with --mode capture-k\n");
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
  if (strcmp(mode, "palette") == 0) {
    /* The palette is a compile-time property of the object the module and this probe share; no dlopen is needed. */
    return mode_palette();
  }
  if (colours_standin != NULL && strcmp(colours_standin, "old-table") == 0) {
    return colour_old_table_standin(colour_names);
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
  /* The descriptors are answered from retro_set_environment, so they are printed HERE, before init: a
   * frontend reads them at that point and a runtime-built array would be empty. */
  if (strcmp(mode, "descriptors") == 0) {
    int d_rc = mode_descriptors();
    (void)dlclose(handle);
    return d_rc;
  }
  api.init();
  api.set_video_refresh(on_video);
  api.set_audio_sample(on_audio);
  api.set_audio_sample_batch(on_audio_batch);
  api.set_input_poll(on_poll);
  api.set_input_state(on_state);
  /* --mode analog starts with no setter call at all: its first lane is the frontend that never names a device. */
  if (strcmp(mode, "analog") != 0) {
    api.set_controller_port_device(0u, IVS_RETRO_DEVICE_JOYPAD);
  }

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
    if (strcmp(mode, "guest-readback") == 0) {
      /* Both lanes answer at load: the default lane needs ivs_dpad_first=enabled, and the inventory lane
       * needs ivs_dpad_first=disabled because its 31 rows are the keypad-first scheme and the declared
       * default is now D-pad-first. */
      options_answer = guest_lane == GUEST_LANE_DEFAULT ? "ivs_dpad_first=enabled" : "ivs_dpad_first=disabled";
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
    } else if (strcmp(mode, "analog") == 0) {
      probe_table table;
      probe_ids lit;
      if (!table_load(input_table, &table) || !ids_load(ivsn_literals, &lit)) {
        api.unload_game();
        api.deinit();
        (void)dlclose(handle);
        return 1;
      }
      rc = mode_analog(&api, &lit, &table);
    } else if (strcmp(mode, "fault") == 0) {
      probe_table table;
      if (!table_load(input_table, &table)) {
        api.unload_game();
        api.deinit();
        (void)dlclose(handle);
        return 1;
      }
      rc = mode_fault(&api, &table);
    } else if (strcmp(mode, "ports") == 0) {
      probe_table table;
      probe_ids lit;
      if (!table_load(input_table, &table) || !ids_load(ivsn_literals, &lit)) {
        api.unload_game();
        api.deinit();
        (void)dlclose(handle);
        return 1;
      }
      rc = mode_ports(&api, &lit, &table);
    } else if (strcmp(mode, "options") == 0) {
      probe_ids lit;
      if (!ids_load(ivsn_literals, &lit)) {
        api.unload_game();
        api.deinit();
        (void)dlclose(handle);
        return 1;
      }
      rc = mode_options(&api, &lit, options_ids, &game, options_standin_arg);
    } else if (strcmp(mode, "guest-readback") == 0) {
      probe_ids lit;
      probe_ids mem;
      probe_table table;
      if (!ids_load(ivsn_literals, &lit) || !ids_load(mem_ids, &mem) || !table_load(input_table, &table)) {
        api.unload_game();
        api.deinit();
        (void)dlclose(handle);
        return 1;
      }
      rc = mode_guest_readback(&api, &lit, &mem, &table, mapping_ids);
    } else if (strcmp(mode, "colours") == 0) {
      rc = mode_colours(&api, colour_names, colours_standin);
    } else if (strcmp(mode, "picture") == 0) {
      rc = mode_picture(&api, (picture_scene)picture_scene_index, picture_standin);
    } else if (strcmp(mode, "load-frames") == 0) {
      rc = mode_load_frames(&api, load_standin_arg != NULL);
    } else if (strcmp(mode, "capture-k") == 0) {
      rc = mode_capture_k(&api, cap_frame_arg, cap_max_arg, cap_pcm_want, cap_pcm_max_arg, cap_distinct_arg);
    } else if (strcmp(mode, "stub-load") == 0) {
      rc = mode_stub_load(&api);
    } else if (strcmp(mode, "objective") == 0) {
      probe_ids ids;
      if (!ids_load(objective_ids, &ids)) {
        api.unload_game();
        api.deinit();
        (void)dlclose(handle);
        return 1;
      }
      rc = mode_objective(&api, &ids, objective_role);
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
