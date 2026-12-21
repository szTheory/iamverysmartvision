/* SPDX-License-Identifier: MIT */
/* The conforming core (plan 31-01, FE-01, W24, I17, R9, R17): the 25 entries of
 * host/libretro/ivs_libretro.h over the UNCHANGED static core. The module is a build target over the
 * same ivs_core / ivs_refpcm objects the runner links; the core gains no callback, no sink and no
 * option bag (R9). The surface is libretro-shaped and never compatible; nothing was vendored.
 *
 * Six rules this file exists to keep:
 *   - the content path is the ONLY file the frontend names that this module opens, plus `exec.bin` and
 *     `grom.bin` inside the system directory the frontend named through the environment channel. There
 *     is no directory walk and no second content route (data/expected/libretro-imports.ids is the whole
 *     filesystem surface: fopen, fread, fclose).
 *   - every path is STATTED BEFORE IT IS OPENED (W21, W25; Phase 31 review WR-02). A frontend hands this
 *     module a path and has no watchdog, and open(2) on a FIFO with no writer blocks forever: so a path
 *     that is not a regular file is refused BY NAME in under a second and is never opened. The earlier
 *     recorded acceptance rested on the test SUITE's watchdog, which says nothing about the artifact.
 *   - the content read is BOUNDED: one byte above the container maximum, so an oversized or streaming
 *     source cannot exhaust memory and an over-cap read is a named refusal rather than a truncation. The
 *     bound and the stat are two different guards and both are kept: the stat refuses a path that is not
 *     a regular file, the bound refuses a regular file that is too long.
 *   - an absent `grom.bin` is substituted by a 2048-byte zero GROM MADE IN MEMORY and logged BY NAME on
 *     the frontend's log channel. It is never silent: a substitution nobody can see is a default.
 *   - no palette of its own: the index -> XRGB conversion goes through ivs_frameppm_palette from
 *     runner/frame_export.c, compiled into this object, so the tree has one palette and one converter.
 *   - no second PCM converter: the delivered level stream is fed to tools/pcm/ivs_refpcm.c.
 *   - one generated input table: the default binding table is GENERATED at build time from
 *     data/expected/libretro-input.ids, so the table the artifact uses and the table the case checks are
 *     the same bytes (I17). The one hand-written table is the D-pad-first button layer, ivs_dpad_buttons
 *     (D-122), held to data/expected/libretro-options.ids.
 * The nine environment commands it issues are the only nine: SET_PIXEL_FORMAT, GET_SYSTEM_DIRECTORY,
 * GET_LOG_INTERFACE, GET_CAN_DUPE, SET_SUPPORT_NO_GAME, SET_INPUT_DESCRIPTORS and, for the four core options
 * (D-122), SET_VARIABLES, GET_VARIABLE and GET_VARIABLE_UPDATE. Everything else on that channel is left alone.
 *
 * Three statements this file owes a reader since plan 32-01 (FE-02, W25):
 *   - the whole-file reader returns a TYPED outcome (lr_read) and every call site is a switch on it, because an
 *     `int` plus two out-parameters let an ABSENT content path and a READ ERROR print the same string, and a
 *     frontend user cannot act on "could not be read" when the file was simply not there.
 *   - the two places this adapter REFUSES after the core has judged something - the load path and
 *     retro_unserialize - print the core's OWN number (`IVS_REASON_<n>`) from its report. A frontend user cannot
 *     act on "refused" either, and a caller that cannot see which reason the core produced cannot tell an
 *     exact-build mismatch from a corrupt snapshot.
 *   - no `#ifdef`, hook, function pointer, linker wrap or test macro was added for the refusal matrix: the shipped
 *     bytes ARE the pin surface (W24), so the matrix in tests/ivs_libretro_refusals.c includes this file instead.
 */
#include "libretro/ivs_libretro.h"

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#if !defined(S_ISREG) /* MSVC */
#define S_ISREG(m) (((m) & _S_IFMT) == _S_IFREG)
#endif

#include "frame_export.h"
#include "ivs/ivs.h"
#include "ivs_refpcm.h"

/* The one registered profile this module drives (data/profiles/intv-2609-ntsc-family-p1.json). */
#define IVS_LIBRETRO_PROFILE "intv-2609-ntsc-family-p1"
/* The rate the reference converter runs at, and the rate av_info declares: this module converts, so this
 * is the converter's output rate and never the core's native level rate (223721.5625 Hz). */
#define IVS_LIBRETRO_SAMPLE_RATE IVS_REFPCM_RATE_48000
/* The largest instance storage this module will allocate; the profile needs far less. */
#define IVS_LIBRETRO_STORAGE_MAX ((size_t)1u << 20)
/* Bytes of one XRGB pixel this module delivers. */
#define IVS_LIBRETRO_PIXEL_BYTES 4u
/* Bytes of one delivered level sample (level_A, level_B, level_C, 0). */
#define IVS_LIBRETRO_LEVEL_BYTES 4u
/* The core's exact system-image sizes (core/include/ivs/ivs_machine.h): EXEC 8192 bytes, GROM 2048
 * bytes, and the largest cartridge container the profile accepts. Each read is capped ONE BYTE above the
 * size so the core's own IMAGE_SHORT / IMAGE_LONG / TOO_LARGE refusal sees the true length. */
#define IVS_LIBRETRO_EXEC_BYTES 8192u
#define IVS_LIBRETRO_GROM_BYTES 2048u
#define IVS_LIBRETRO_CART_MAX_BYTES 131256u
/* The longest system-directory path this module will join a firmware name onto. A longer one is a named
 * refusal, never a truncation. */
#define IVS_LIBRETRO_PATH_MAX 4096u
/* The pending input events held between frames. One event is produced per frame at most, and every run
 * applies the first, so the cap is a guard against a core that stops consuming rather than a schedule. */
#define IVS_LIBRETRO_EVENTS_MAX 8u
/* The slots one frame needs. IVS_RUN_F_STOP_ON_FRAME completes at most one frame, so the video capacity is
 * one slot plus the profile's slack and the audio and log capacities are two (the effective delta may be
 * a whole frame, and floor(D / F) + 1 is the documented formula). */
#define IVS_LIBRETRO_SLOTS 2u
/* The core options, in the order of ivs_variables. */
#define IVS_LIBRETRO_OPT_START 0u
#define IVS_LIBRETRO_OPT_DISC_MODE 1u
#define IVS_LIBRETRO_OPT_DEADZONE 2u
#define IVS_LIBRETRO_OPT_DPAD 3u
#define IVS_LIBRETRO_OPTIONS 4u
/* The ivs_dpad_first values, named so no index test reads a bare number. The declared order is
 * `enabled|disabled`, so 0 is enabled (D-pad-first) and 1 is the keypad-first scheme. */
#define IVS_LIBRETRO_OPT_DPAD_ENABLED 0u
#define IVS_LIBRETRO_OPT_DPAD_DISABLED 1u
/* The longest echo of a refused option value in the log. */
#define IVS_LIBRETRO_ECHO_MAX 32u
/* The four ratio classes of the 16 disc directions. A direction is the sign of the two axes plus the class
 * its angle falls in; the boundaries are the rationals 1/5, 2/3, 3/2 and 5, which are within 0.07 degrees
 * of the exact 22.5-degree sector boundaries (atan 1/5 = 11.31, atan 2/3 = 33.69, atan 3/2 = 56.31,
 * atan 5 = 78.69) and need no floating point. */
#define IVS_LIBRETRO_DISC_AXIS 0
#define IVS_LIBRETRO_DISC_SHALLOW 1
#define IVS_LIBRETRO_DISC_DIAG 2
#define IVS_LIBRETRO_DISC_STEEP 3
/* The frontend ports this module reads: port p fills controller word p (D-122). Words 2 and 3 stay zero. */
#define IVS_LIBRETRO_PORTS 2u
_Static_assert(IVS_LIBRETRO_PORTS <= IVS_INPUT_CONTROLLER_WORDS, "a frontend port has no controller word to fill");
/* The capacity of the descriptor array handed to the frontend. */
#define IVS_LIBRETRO_DESCRIPTORS_MAX 80u
/* The left-stick summaries each port carries beside the generated descriptors: one per axis. */
#define IVS_LIBRETRO_STICK_SUMMARIES 2u
/* The two binding kinds the generated table carries. */
#define IVS_LIBRETRO_BIND_JOYPAD 0
#define IVS_LIBRETRO_BIND_ANALOG 1

/* One generated binding: one Intellivision control bit, and where on the frontend's side it is read from.
 * A joypad binding reads a button; an analog binding reads the direction predicate (sign_x, sign_y,
 * class) against the left axis pair. The generated file names every field, so a row cannot be reordered
 * without changing this struct too. */
typedef struct ivs_libretro_binding {
  uint32_t bit;   /* IVS_CTRL_* of the control this binding carries */
  int kind;       /* IVS_LIBRETRO_BIND_* */
  unsigned port;  /* the frontend controller port the input is read from */
  unsigned index; /* the analog index (IVS_RETRO_DEVICE_INDEX_ANALOG_LEFT), unused by a joypad binding */
  int id;         /* the joypad button id, unused by an analog binding */
  int sign_x;     /* analog: the sign of the horizontal axis, 0 for the vertical axis */
  int sign_y;     /* analog: the sign of the vertical axis, 0 for the horizontal axis */
  int cls;        /* analog: IVS_LIBRETRO_DISC_* */
} ivs_libretro_binding;

/* The binding table, GENERATED from data/expected/libretro-input.ids by host/CMakeLists.txt (plan 31-01,
 * FE-01, I17). The table the artifact uses and the table tools/check/libretro-input.sh checks are then the
 * same bytes, so a hand-edited row is a build change and not a silent divergence. Every row names the core's
 * own IVS_CTRL_* constant and the header's own constant, so no number is copied here a second time. */
static const ivs_libretro_binding ivs_bindings[] = {
#include "ivs_libretro_bindings.inc"
};

/* The input descriptors, GENERATED from the `mapped` rows of data/expected/libretro-input.ids by
 * host/CMakeLists.txt (plan 65-03, DESC-03). A STATIC array, because SET_INPUT_DESCRIPTORS is answered from
 * retro_set_environment BEFORE init, when no machine state exists and a runtime-built table would be empty.
 * The array is NULL-terminated; a descriptor's label is its control name with IVS_CTRL_ stripped and `_`
 * replaced by a space. These are the port-0 template: lr_build_descriptors copies them to both ports. */
static const ivs_retro_input_descriptor ivs_descriptors[] = {
#include "ivs_libretro_descriptors.inc"
};

/* The generated array's rows without its NULL terminator, and the array the frontend is handed: for each port
 * the template rows and then the two stick summaries, then one terminator. Static storage, because a frontend
 * keeps the pointer. */
#define IVS_LIBRETRO_TEMPLATE_ROWS (sizeof ivs_descriptors / sizeof ivs_descriptors[0] - 1u)
_Static_assert(IVS_LIBRETRO_PORTS * (IVS_LIBRETRO_TEMPLATE_ROWS + IVS_LIBRETRO_STICK_SUMMARIES) + 1u <=
                   IVS_LIBRETRO_DESCRIPTORS_MAX,
               "the two-port descriptor array is too small for the generated table");
static ivs_retro_input_descriptor ivs_port_descriptors[IVS_LIBRETRO_DESCRIPTORS_MAX];

#include "ivs_libretro_demo_images.inc"

static const size_t ivs_binding_count = sizeof ivs_bindings / sizeof ivs_bindings[0];

/* Both generated tables come from the mapped rows in the same order, so row i of one names row i of the other. */
_Static_assert(sizeof ivs_bindings / sizeof ivs_bindings[0] == IVS_LIBRETRO_TEMPLATE_ROWS,
               "the binding and descriptor tables differ in length");

/* The D-pad-first button layer (D-122): what each joypad button gives, and what it gives while SELECT is held.
 * Under ivs_dpad_first these rows and the D-pad replace the generated joypad rows. SELECT is only the modifier. */
typedef struct lr_dpad_button {
  unsigned id;
  uint32_t plain;
  uint32_t layer;
} lr_dpad_button;

static const lr_dpad_button ivs_dpad_buttons[] = {
    {IVS_RETRO_DEVICE_ID_JOYPAD_Y, IVS_CTRL_SIDE_TOP, IVS_CTRL_KEY_2},
    {IVS_RETRO_DEVICE_ID_JOYPAD_B, IVS_CTRL_SIDE_LOWER_LEFT, IVS_CTRL_KEY_1},
    {IVS_RETRO_DEVICE_ID_JOYPAD_A, IVS_CTRL_SIDE_LOWER_RIGHT, IVS_CTRL_KEY_3},
    {IVS_RETRO_DEVICE_ID_JOYPAD_X, IVS_CTRL_KEY_CLEAR, IVS_CTRL_KEY_4},
    {IVS_RETRO_DEVICE_ID_JOYPAD_L, IVS_CTRL_KEY_5, IVS_CTRL_KEY_5},
    {IVS_RETRO_DEVICE_ID_JOYPAD_R, IVS_CTRL_KEY_6, IVS_CTRL_KEY_6},
    {IVS_RETRO_DEVICE_ID_JOYPAD_L2, IVS_CTRL_KEY_7, IVS_CTRL_KEY_7},
    {IVS_RETRO_DEVICE_ID_JOYPAD_R2, IVS_CTRL_KEY_8, IVS_CTRL_KEY_8},
    {IVS_RETRO_DEVICE_ID_JOYPAD_L3, IVS_CTRL_KEY_9, IVS_CTRL_KEY_9},
    {IVS_RETRO_DEVICE_ID_JOYPAD_R3, IVS_CTRL_KEY_0, IVS_CTRL_KEY_0},
    {IVS_RETRO_DEVICE_ID_JOYPAD_START, IVS_CTRL_KEY_ENTER, IVS_CTRL_KEY_ENTER},
};
#define IVS_LIBRETRO_DPAD_BUTTONS (sizeof ivs_dpad_buttons / sizeof ivs_dpad_buttons[0])
/* The bytes of one "<plain>, SELECT: <layer>" label. */
#define IVS_LIBRETRO_LABEL_MAX 64u
static char ivs_dpad_labels[IVS_LIBRETRO_DPAD_BUTTONS][IVS_LIBRETRO_LABEL_MAX];

/* The D-pad's four directions, the joypad ids the D-pad-first descriptors name beside the button layer. */
#define IVS_LIBRETRO_DPAD_IDS 4u
/* How many rows one port holds under D-pad-first depends on which template rows are joypad rows, which no
 * constant expression can count, so the array is not asserted for that scheme. Every write below goes through
 * lr_room instead, which keeps the terminator in range and drops a row that does not fit. */

/* The core options (D-122) as SET_VARIABLES takes them: "<description>; <values>", the first value being the
 * default. This array is also the closed vocabulary a frontend's answer is compared with, so a value's position
 * here is its index everywhere below and 0 is always the default. */
static ivs_retro_variable ivs_variables[IVS_LIBRETRO_OPTIONS + 1u] = {
    {"ivs_start_button", "START button; enter|key-1|key-2|key-3"},
    {"ivs_disc_mode", "Disc directions; 16-way|8-way"},
    {"ivs_disc_deadzone", "Disc dead zone; 8192|4096|12288|16384"},
    {"ivs_dpad_first", "D-pad drives the disc; enabled|disabled"},
    {NULL, NULL},
};

typedef struct ivs_libretro_state {
  ivs_machine *machine;
  void *raw_storage; /* the malloc'd block; storage is an aligned address inside it */
  void *storage;     /* the aligned instance bytes handed to ivs_machine_create */
  size_t storage_bytes;
  ivs_retro_environment_t env;
  ivs_retro_video_refresh_t video;
  ivs_retro_audio_sample_t audio;
  ivs_retro_audio_sample_batch_t audio_batch;
  ivs_retro_input_poll_t poll;
  ivs_retro_input_state_t state;
  ivs_retro_log_printf_t log;
  int have_pixel_format;
  int can_dupe;
  int loaded;
  uint32_t words[IVS_INPUT_CONTROLLER_WORDS];
  unsigned device[IVS_INPUT_CONTROLLER_WORDS]; /* the frontend's device per port, JOYPAD until it says otherwise */
  ivs_input_event sched[IVS_LIBRETRO_EVENTS_MAX];
  uint32_t sched_n;
  uint32_t consumed;
  uint8_t *video_buf;
  uint64_t video_cap;
  uint8_t *audio_buf;
  uint64_t audio_cap;
  uint8_t *logbuf;
  uint64_t log_cap;
  uint32_t *xrgb;
  size_t xrgb_cap;
  int16_t *pcm;
  size_t pcm_cap;
  int16_t *stereo;
  size_t stereo_cap;
  ivs_refpcm_state rp;
  int have_frame;   /* xrgb holds a picture of the loaded game */
  int fault_logged; /* the guest fault in force has been named */
  int rp_ready;
  ivs_info info;
  int have_info;
  unsigned opt_start;     /* index in the ivs_start_button values; 0 keeps START on ENTER */
  unsigned opt_disc_mode; /* index in the ivs_disc_mode values; 0 is 16-way */
  unsigned opt_deadzone;  /* index in the ivs_disc_deadzone values; 0 is 8192 */
  unsigned opt_dpad;      /* index in the ivs_dpad_first values; 0 is enabled (D-pad-first) */
  /* The echo of the value last refused for each option, valid only while refused_on is set (cleared when the
   * last read was accepted or absent), so a refusal is logged once per change and not again when an unrelated
   * option updates. */
  char refused[IVS_LIBRETRO_OPTIONS][IVS_LIBRETRO_ECHO_MAX + 1u];
  unsigned char refused_on[IVS_LIBRETRO_OPTIONS];
} ivs_libretro_state;

static ivs_libretro_state libretro;

/* ---- Small helpers ------------------------------------------------------------------ */

/* Writes one line on the frontend's log channel when it installed one, and does nothing when it did not.
 * A refusal is still a refusal: the channel is how it is named, not whether it happened. */
static void lr_log(int level, const char *what, const char *detail)
{
  if (libretro.log == NULL) {
    return;
  }
  libretro.log(level, "ivs: %s: %s", what, detail == NULL ? "" : detail);
}

/* Grows *buf to at least need bytes. 1 on success, 0 when the request cannot be represented or the
 * allocator refused; never a truncation. */
static int lr_reserve(uint8_t **buf, uint64_t *cap, uint64_t need)
{
  size_t n;
  uint8_t *p;
  if (need <= *cap) {
    return 1;
  }
  n = (size_t)need;
  if ((uint64_t)n != need) {
    return 0;
  }
  p = (uint8_t *)realloc(*buf, n);
  if (p == NULL) {
    return 0;
  }
  *buf = p;
  *cap = need;
  return 1;
}

static int lr_reserve_pixels(uint32_t **buf, size_t *cap, size_t need)
{
  uint32_t *p;
  if (need <= *cap) {
    return 1;
  }
  if (need > SIZE_MAX / sizeof *p) {
    return 0;
  }
  p = (uint32_t *)realloc(*buf, need * sizeof *p);
  if (p == NULL) {
    return 0;
  }
  *buf = p;
  *cap = need;
  return 1;
}

static int lr_reserve_pcm(int16_t **buf, size_t *cap, size_t need)
{
  int16_t *p;
  if (need <= *cap) {
    return 1;
  }
  if (need > SIZE_MAX / sizeof *p) {
    return 0;
  }
  p = (int16_t *)realloc(*buf, need * sizeof *p);
  if (p == NULL) {
    return 0;
  }
  *buf = p;
  *cap = need;
  return 1;
}

/* Reads the instance information into libretro.info. 1 on success. */
static int lr_read_info(void)
{
  if (libretro.machine == NULL) {
    return 0;
  }
  memset(&libretro.info, 0, sizeof libretro.info);
  libretro.info.struct_size = (uint32_t)sizeof libretro.info;
  if (ivs_machine_info(libretro.machine, &libretro.info) != IVS_OK) {
    libretro.have_info = 0;
    return 0;
  }
  libretro.have_info = 1;
  return 1;
}

/* Takes the controller words the machine has in force as the last sample, so that sampling queues an event when
 * the frontend's answer differs from them. A run whose target is the present executes nothing and reports them. A
 * state load and a reset replace the words the machine holds: without this a button held in the replaced timeline
 * stays stuck, or one still held is never delivered again. */
static void lr_sync_words(void)
{
  ivs_run_request q;
  ivs_run_report rep;

  libretro.sched_n = 0u;
  libretro.consumed = 0u;
  if (!lr_read_info()) {
    return;
  }
  memset(&q, 0, sizeof q);
  q.struct_size = (uint32_t)sizeof q;
  q.target_ticks = libretro.info.time_ticks;
  memset(&rep, 0, sizeof rep);
  rep.struct_size = (uint32_t)sizeof rep;
  if (ivs_machine_run(libretro.machine, &q, &rep) != IVS_OK) {
    lr_log(IVS_RETRO_LOG_ERROR, "controller resync refused", "the core refused an empty run");
    return;
  }
  memcpy(libretro.words, rep.controller_now, sizeof libretro.words);
}

/* Defaults every controller port to JOYPAD, the device a frontend that never calls the setter has always had.
 * A memset would be NONE (0), which is the unplugged state, so the default is stated rather than left to zero. */
static void lr_default_devices(void)
{
  unsigned i;
  for (i = 0u; i < IVS_INPUT_CONTROLLER_WORDS; i++) {
    libretro.device[i] = IVS_RETRO_DEVICE_JOYPAD;
  }
}

/* Destroys the machine and frees the instance storage; the output buffers stay, because a second
 * retro_init reuses them. */
static void lr_teardown_machine(void)
{
  if (libretro.machine != NULL) {
    (void)ivs_machine_destroy(libretro.machine);
    libretro.machine = NULL;
  }
  free(libretro.raw_storage);
  libretro.raw_storage = NULL;
  libretro.storage = NULL;
  libretro.storage_bytes = 0u;
  libretro.loaded = 0;
  libretro.sched_n = 0u;
  libretro.consumed = 0u;
  libretro.rp_ready = 0;
  libretro.have_info = 0;
  libretro.have_frame = 0;
  libretro.fault_logged = 0;
  memset(libretro.words, 0, sizeof libretro.words);
  lr_default_devices();
}

/* Stats `path` BEFORE anything opens it (W21/W25). Returns 1 when the stat succeeded and sets *is_regular to
 * whether the path names a regular file; returns 0 when the path cannot be statted at all (absent, dangling
 * symlink, unreadable directory component), which the callers name separately from "not a regular file".
 * The order matters: a reader that opens first has already blocked on a FIFO by the time it could ask what
 * it opened, and a frontend has no watchdog. */
static int lr_stat_kind(const char *path, int *is_regular)
{
  struct stat sb;
  *is_regular = 0;
  if (stat(path, &sb) != 0) {
    return 0;
  }
  *is_regular = S_ISREG(sb.st_mode) ? 1 : 0;
  return 1;
}

/* The typed outcome of one whole-file read (plan 32-01, FE-02, W25, T-32-01). Six outcomes, one per way a
 * frontend can name a path this module cannot use, because the previous `int` plus two out-parameters let
 * ABSENT and READ ERROR share one string. Every call site below is a switch on this, so an outcome that is
 * added or dropped is a compiler-visible edit at all three sites rather than a silently shared branch. */
typedef enum lr_read {
  LR_OK,        /* the whole file is in the buffer and *len is its length */
  LR_ABSENT,    /* stat failed: no such path, a dangling symlink or an unreachable component */
  LR_NOT_REGULAR, /* stat succeeded and the path is not a regular file (a FIFO, device, socket or directory) */
  LR_OPEN,      /* stat succeeded, the path is regular, and fopen refused it */
  LR_IO,        /* the stream was opened and the read reported an error */
  LR_TOO_LONG   /* the file is longer than cap; *len is cap + 1, never a truncation */
} lr_read;

/* Reads a whole file into a buffer capped at cap bytes plus one, so the caller can tell "at most cap" from
 * "longer than cap". Returns LR_OK and sets *len on success, and one named outcome per failure. The stat
 * comes before the open and the read is bounded: those are the two guards, and they refuse different things. */
static lr_read lr_read_file(const char *path, uint8_t *buf, size_t cap, size_t *len)
{
  FILE *f;
  size_t n;
  int is_regular = 0;
  *len = 0u;
  if (!lr_stat_kind(path, &is_regular)) {
    return LR_ABSENT;
  }
  if (!is_regular) {
    return LR_NOT_REGULAR;
  }
  f = fopen(path, "rb");
  if (f == NULL) {
    return LR_OPEN;
  }
  n = fread(buf, 1u, cap + 1u, f);
  if (ferror(f) != 0) {
    (void)fclose(f);
    return LR_IO;
  }
  (void)fclose(f);
  if (n > cap) {
    *len = cap + 1u;
    return LR_TOO_LONG;
  }
  *len = n;
  return LR_OK;
}

/* The 16-direction disc predicate: which IVS_CTRL_DISC_* bits the frontend's left axis pair names. The
 * signs pick the quadrant and the ratio class picks the sector; the class boundaries are stated above.
 * The AXIS class is TWO sectors that share a class number, so the dominant axis - the same comparison the
 * class test already made - is what decides which of the two a probe belongs to. Reading both signs there
 * would set two bits for one direction: a stick 0.29 degrees off vertical would report N|E = $06, which the
 * guest decodes as `disc_ene` (Phase 31 review CR-01; tests/ivs_libretro_input.c presses every row). */
static uint32_t lr_disc_word(int x, int y)
{
  /* The dead zone, in the frontend's signed 16-bit axis units, in the order of the ivs_disc_deadzone values:
   * below it on both axes a direction is not pressed. */
  static const int thresholds[] = {8192, 4096, 12288, 16384};
  const int threshold = thresholds[libretro.opt_deadzone];
  int ax = x < 0 ? -x : x;
  int ay = y < 0 ? -y : y;
  int sx = (x > 0) - (x < 0);
  /* libretro's RETRO_DEVICE_ID_ANALOG_Y is positive DOWNWARD (south), so a south push (y > 0) is sy = +1
   * and a north push (y < 0) is sy = -1. The pin's sy column carries this same frontend sign, and the
   * physical inversion between a real stick and this convention is handoff H64-2, never a gate assertion. */
  int sy = (y > 0) - (y < 0);
  int cls;
  uint32_t bit = 0u;
  size_t i;

  if (ax < threshold && ay < threshold) {
    return 0u;
  }
  if (libretro.opt_disc_mode != 0u) {
    /* 8-way: 12*ay < 5*ax and its mirror are the rational boundaries near 22.5 and 67.5 degrees. */
    cls = (12 * ay < 5 * ax || 12 * ax < 5 * ay) ? IVS_LIBRETRO_DISC_AXIS : IVS_LIBRETRO_DISC_DIAG;
  } else if (5 * ay < ax) {
    cls = IVS_LIBRETRO_DISC_AXIS; /* the horizontal axis */
  } else if (3 * ay < 2 * ax) {
    cls = IVS_LIBRETRO_DISC_SHALLOW;
  } else if (2 * ay < 3 * ax) {
    cls = IVS_LIBRETRO_DISC_DIAG;
  } else if (ay < 5 * ax) {
    cls = IVS_LIBRETRO_DISC_STEEP;
  } else {
    cls = IVS_LIBRETRO_DISC_AXIS; /* the vertical axis */
  }
  for (i = 0u; i < ivs_binding_count; i++) {
    const ivs_libretro_binding *b = &ivs_bindings[i];
    if (b->kind != IVS_LIBRETRO_BIND_ANALOG || b->cls != cls) {
      continue;
    }
    if (b->cls == IVS_LIBRETRO_DISC_AXIS) {
      /* An axis direction is named by the DOMINANT axis alone: the vertical axis (ay >= 5*ax, the same
       * comparison the class test made) by sign_y, the horizontal one by sign_x. The other sign is not a
       * second way to match - it is the component that is small enough to be inside this sector. */
      if (ay > ax) {
        if (b->sign_y != 0 && sy == b->sign_y) {
          bit |= b->bit;
        }
      } else if (b->sign_x != 0 && sx == b->sign_x) {
        bit |= b->bit;
      }
      continue;
    }
    if (sx == b->sign_x && sy == b->sign_y) {
      bit |= b->bit;
    }
  }
  return bit;
}

/* The word with the START role applied: under key-1, key-2 or key-3 the ENTER bit and that key's bit change
 * places, so ENTER stays reachable on the button that gave the key. */
static uint32_t lr_start_role(uint32_t word)
{
  static const uint32_t keys[] = {IVS_CTRL_KEY_ENTER, IVS_CTRL_KEY_1, IVS_CTRL_KEY_2, IVS_CTRL_KEY_3};
  const uint32_t key = keys[libretro.opt_start];
  uint32_t out;

  if (key == IVS_CTRL_KEY_ENTER) {
    return word;
  }
  out = word & ~(uint32_t)(IVS_CTRL_KEY_ENTER | key);
  if ((word & IVS_CTRL_KEY_ENTER) != 0u) {
    out |= key;
  }
  if ((word & key) != 0u) {
    out |= IVS_CTRL_KEY_ENTER;
  }
  return out;
}

/* 1 when the frontend reports this joypad button of this port as held. */
static int lr_pressed(unsigned port, unsigned id)
{
  return libretro.state(port, IVS_RETRO_DEVICE_JOYPAD, 0u, id) != 0 ? 1 : 0;
}

/* The disc under D-pad-first: the D-pad names one of 8 directions and replaces the stick's disc, never adding to
 * it. Opposite buttons cancel; a D-pad that nets to neutral leaves the stick's disc. */
static uint32_t lr_dpad_disc(unsigned port, uint32_t stick)
{
  const int dx = lr_pressed(port, IVS_RETRO_DEVICE_ID_JOYPAD_RIGHT) -
                 lr_pressed(port, IVS_RETRO_DEVICE_ID_JOYPAD_LEFT);
  const int dy = lr_pressed(port, IVS_RETRO_DEVICE_ID_JOYPAD_DOWN) -
                 lr_pressed(port, IVS_RETRO_DEVICE_ID_JOYPAD_UP);

  if (dx == 0 && dy == 0) {
    return stick;
  }
  return lr_disc_word(dx * 32767, dy * 32767);
}

/* The D-pad-first button layer of one port: a function of this poll alone. */
static uint32_t lr_dpad_word(unsigned port)
{
  const int select = lr_pressed(port, IVS_RETRO_DEVICE_ID_JOYPAD_SELECT);
  uint32_t word = 0u;
  size_t i;

  for (i = 0u; i < IVS_LIBRETRO_DPAD_BUTTONS; i++) {
    const lr_dpad_button *b = &ivs_dpad_buttons[i];
    if (lr_pressed(port, b->id) != 0) {
      word |= select != 0 ? b->layer : b->plain;
    }
  }
  return word;
}

/* Samples every binding once per read port and appends an event when the words changed. The poll callback is the
 * frontend's "now read your inputs" signal; the state callback answers each button and axis. Port p fills
 * controller word p for the two ports this module reads (D-122); the generated rows name port 0 and are the
 * template for both. Reads are gated per port by the device the frontend named: NONE reads nothing; JOYPAD (the
 * default) and ANALOG both read the joypad bindings plus the disc computed from THAT port's own left axis pair.
 * Under ivs_dpad_first the joypad bindings are replaced by the button layer and the D-pad can set the disc. */
static void lr_sample_input(void)
{
  uint32_t words[IVS_INPUT_CONTROLLER_WORDS];
  size_t i;
  unsigned p;
  int changed = 0;

  memset(words, 0, sizeof words);
  if (libretro.poll != NULL) {
    libretro.poll();
  }
  if (libretro.state != NULL) {
    for (p = 0u; p < IVS_LIBRETRO_PORTS; p++) {
      uint32_t disc;
      if (libretro.device[p] == IVS_RETRO_DEVICE_NONE) {
        continue; /* an unplugged port reads nothing */
      }
      disc = lr_disc_word(
          (int)libretro.state(p, IVS_RETRO_DEVICE_ANALOG, IVS_RETRO_DEVICE_INDEX_ANALOG_LEFT,
                              IVS_RETRO_DEVICE_ID_ANALOG_X),
          (int)libretro.state(p, IVS_RETRO_DEVICE_ANALOG, IVS_RETRO_DEVICE_INDEX_ANALOG_LEFT,
                              IVS_RETRO_DEVICE_ID_ANALOG_Y));
      if (libretro.opt_dpad == IVS_LIBRETRO_OPT_DPAD_ENABLED) {
        disc = lr_dpad_disc(p, disc);
        words[p] = lr_dpad_word(p);
      }
      for (i = 0u; i < ivs_binding_count; i++) {
        const ivs_libretro_binding *b = &ivs_bindings[i];
        if (b->port != 0u) {
          continue;
        }
        if (b->kind == IVS_LIBRETRO_BIND_JOYPAD) {
          if (libretro.opt_dpad == IVS_LIBRETRO_OPT_DPAD_DISABLED && lr_pressed(p, (unsigned)b->id) != 0) {
            words[p] |= b->bit;
          }
        } else if ((disc & b->bit) != 0u) {
          words[p] |= b->bit;
        }
      }
      words[p] = lr_start_role(words[p]);
    }
  }
  for (i = 0u; i < IVS_INPUT_CONTROLLER_WORDS; i++) {
    if (words[i] != libretro.words[i]) {
      changed = 1;
    }
  }
  if (!changed) {
    return;
  }
  memcpy(libretro.words, words, sizeof words);
  if (libretro.sched_n >= IVS_LIBRETRO_EVENTS_MAX) {
    /* A core that stopped consuming is a finding, never a truncated schedule: the event is dropped only
     * because the run that follows refuses when the schedule is full. */
    return;
  }
  memset(&libretro.sched[libretro.sched_n], 0, sizeof libretro.sched[0]);
  libretro.sched[libretro.sched_n].at_tick = libretro.info.time_ticks;
  memcpy(libretro.sched[libretro.sched_n].controller, words, sizeof words);
  libretro.sched_n++;
}

/* Delivers the last completed picture again, black when there is none: a run that completed no frame (a faulted
 * guest executes nothing) still owes the frontend its one video callback. 1 on success. */
static int lr_repeat_video(void)
{
  unsigned w = (unsigned)libretro.info.video_width;
  unsigned h = (unsigned)libretro.info.video_height;
  size_t npix = (size_t)w * (size_t)h;

  if (npix == 0u || !lr_reserve_pixels(&libretro.xrgb, &libretro.xrgb_cap, npix)) {
    return 0;
  }
  if (!libretro.have_frame) {
    memset(libretro.xrgb, 0, npix * sizeof *libretro.xrgb);
  }
  if (libretro.video != NULL) {
    libretro.video(libretro.xrgb, w, h, (size_t)w * IVS_LIBRETRO_PIXEL_BYTES);
  }
  return 1;
}

/* Delivers the completed frame slots at the declared pitch, one video_refresh per frame. 1 on success,
 * 0 on a slot that is not a palette index (a core change, never something to render anyway). */
static int lr_deliver_video(uint64_t bytes)
{
  uint64_t frames;
  uint64_t i;
  unsigned w = (unsigned)libretro.info.video_width;
  unsigned h = (unsigned)libretro.info.video_height;
  size_t npix;
  size_t stride;

  if (libretro.info.video_slot_bytes == 0u || w == 0u || h == 0u) {
    return 0;
  }
  frames = bytes / libretro.info.video_slot_bytes;
  if (frames == 0u) {
    return lr_repeat_video();
  }
  npix = (size_t)w * (size_t)h;
  if (!lr_reserve_pixels(&libretro.xrgb, &libretro.xrgb_cap, npix)) {
    return 0;
  }
  stride = (size_t)w;
  for (i = 0u; i < frames; i++) {
    const uint8_t *slot = libretro.video_buf + (size_t)(i * libretro.info.video_slot_bytes);
    const uint8_t *plane = slot + IVS_FRAME_HEADER_BYTES;
    size_t k;
    for (k = 0u; k < npix; k++) {
      uint8_t rgb[3];
      uint32_t entry = plane[k] == IVS_PIXEL_BLANK ? IVS_FRAMEPPM_PALETTE_ENTRIES - 1u : (uint32_t)plane[k];
      if (ivs_frameppm_palette(entry, rgb) != 1) {
        return 0;
      }
      libretro.xrgb[k] = ((uint32_t)rgb[0] << 16) | ((uint32_t)rgb[1] << 8) | (uint32_t)rgb[2];
    }
    libretro.have_frame = 1;
    if (libretro.video != NULL) {
      libretro.video(libretro.xrgb, w, h, stride * IVS_LIBRETRO_PIXEL_BYTES);
    }
  }
  return 1;
}

/* Delivers the level samples this call wrote through the one reference converter, duplicated to the
 * interface's interleaved stereo frames. 1 on success. */
static int lr_deliver_audio(uint64_t bytes)
{
  size_t nsamples;
  size_t bound;
  size_t produced = 0u;
  size_t i;

  if (bytes == 0u || !libretro.rp_ready) {
    return 1;
  }
  nsamples = (size_t)(bytes / IVS_LIBRETRO_LEVEL_BYTES);
  if (nsamples == 0u) {
    return 1;
  }
  bound = ivs_refpcm_out_bound(&libretro.rp, nsamples);
  if (bound == SIZE_MAX || !lr_reserve_pcm(&libretro.pcm, &libretro.pcm_cap, bound)) {
    return 0;
  }
  if (ivs_refpcm_feed(&libretro.rp, libretro.audio_buf, nsamples, libretro.pcm, bound, &produced) != IVS_REFPCM_OK) {
    return 0;
  }
  if (produced == 0u) {
    return 1;
  }
  if (libretro.audio_batch != NULL) {
    if (produced > SIZE_MAX / 2u || !lr_reserve_pcm(&libretro.stereo, &libretro.stereo_cap, produced * 2u)) {
      return 0;
    }
    for (i = 0u; i < produced; i++) {
      libretro.stereo[2u * i] = libretro.pcm[i];
      libretro.stereo[2u * i + 1u] = libretro.pcm[i];
    }
    if (libretro.audio_batch(libretro.stereo, produced) != produced) {
      return 0;
    }
    return 1;
  }
  if (libretro.audio != NULL) {
    for (i = 0u; i < produced; i++) {
      libretro.audio(libretro.pcm[i], libretro.pcm[i]);
    }
  }
  return 1;
}

/* ---- The entry points --------------------------------------------------------------- */

IVS_API unsigned retro_api_version(void)
{
  return IVS_RETRO_API_VERSION;
}

IVS_API void retro_init(void)
{
  ivs_storage_requirements req;
  ivs_create_options co;
  ivs_status st;
  uintptr_t base;
  uintptr_t aligned;
  size_t total;
  void *raw;

  /* The callbacks are NOT cleared here: the shape lets a frontend install them before it creates the
   * instance, and a creation that silently dropped them would refuse every run. */
  lr_teardown_machine();

  memset(&req, 0, sizeof req);
  req.struct_size = (uint32_t)sizeof req;
  st = ivs_machine_storage_requirements(IVS_LIBRETRO_PROFILE, &req);
  if (st != IVS_OK || req.size_bytes == 0u || req.align_bytes == 0u ||
      req.size_bytes > IVS_LIBRETRO_STORAGE_MAX || (req.align_bytes & (req.align_bytes - 1u)) != 0u) {
    lr_log(IVS_RETRO_LOG_ERROR, "retro_init refused", "the profile's storage requirements are unusable");
    return;
  }
  total = (size_t)req.size_bytes + (size_t)req.align_bytes;
  raw = malloc(total);
  if (raw == NULL) {
    lr_log(IVS_RETRO_LOG_ERROR, "retro_init refused", "no storage for the instance");
    return;
  }
  /* Aligned by hand, exactly as runner/exec.c's ex_create does: the core takes no allocator (D-01). */
  base = (uintptr_t)raw;
  aligned = (base + (uintptr_t)(req.align_bytes - 1u)) & ~(uintptr_t)(req.align_bytes - 1u);
  memset(&co, 0, sizeof co);
  co.struct_size = (uint32_t)sizeof co;
  co.profile_id = IVS_LIBRETRO_PROFILE;
  st = ivs_machine_create(&co, (void *)aligned, (size_t)req.size_bytes, &libretro.machine);
  if (st != IVS_OK) {
    libretro.machine = NULL;
    free(raw);
    lr_log(IVS_RETRO_LOG_ERROR, "retro_init refused", "ivs_machine_create refused the profile");
    return;
  }
  libretro.raw_storage = raw;
  libretro.storage = (void *)aligned;
  libretro.storage_bytes = (size_t)req.size_bytes;
  /* A successful create leaves the ports at JOYPAD; a frontend that never calls the setter keeps the old path. */
  lr_default_devices();
  (void)lr_read_info();
}

IVS_API void retro_deinit(void)
{
  lr_teardown_machine();
  free(libretro.video_buf);
  free(libretro.audio_buf);
  free(libretro.logbuf);
  free(libretro.xrgb);
  free(libretro.pcm);
  free(libretro.stereo);
  memset(&libretro, 0, sizeof libretro);
}

/* The descriptor label of the control carrying this bit: its template row's description. */
static const char *lr_control_name(uint32_t bit)
{
  size_t i;
  for (i = 0u; i < ivs_binding_count; i++) {
    if (ivs_bindings[i].bit == bit) {
      return ivs_descriptors[i].description;
    }
  }
  return "";
}

/* Whether position n may be written and still leave the terminator row in range. */
static int lr_room(size_t n)
{
  return n + 1u < IVS_LIBRETRO_DESCRIPTORS_MAX;
}

/* Appends one joypad descriptor of this port and returns the next free position. A row with no room is
 * dropped. */
static size_t lr_describe(size_t n, unsigned port, unsigned id, const char *label)
{
  const ivs_retro_input_descriptor d = {port, IVS_RETRO_DEVICE_JOYPAD, 0u, id, label};
  if (!lr_room(n)) {
    return n;
  }
  ivs_port_descriptors[n] = d;
  return n + 1u;
}

/* The D-pad-first joypad rows of one port: the D-pad's four directions, the button layer under the START role,
 * and SELECT. */
static size_t lr_describe_dpad(size_t n, unsigned port)
{
  static const struct {
    unsigned id;
    uint32_t bit;
  } dpad[IVS_LIBRETRO_DPAD_IDS] = {
      {IVS_RETRO_DEVICE_ID_JOYPAD_UP, IVS_CTRL_DISC_N},
      {IVS_RETRO_DEVICE_ID_JOYPAD_DOWN, IVS_CTRL_DISC_S},
      {IVS_RETRO_DEVICE_ID_JOYPAD_LEFT, IVS_CTRL_DISC_W},
      {IVS_RETRO_DEVICE_ID_JOYPAD_RIGHT, IVS_CTRL_DISC_E},
  };
  size_t i;

  for (i = 0u; i < sizeof dpad / sizeof dpad[0]; i++) {
    n = lr_describe(n, port, dpad[i].id, lr_control_name(dpad[i].bit));
  }
  for (i = 0u; i < IVS_LIBRETRO_DPAD_BUTTONS; i++) {
    const lr_dpad_button *b = &ivs_dpad_buttons[i];
    const char *label = lr_control_name(lr_start_role(b->plain));
    if (b->layer != b->plain) {
      (void)snprintf(ivs_dpad_labels[i], sizeof ivs_dpad_labels[i], "%s, SELECT: %s", label,
                     lr_control_name(lr_start_role(b->layer)));
      label = ivs_dpad_labels[i];
    }
    n = lr_describe(n, port, b->id, label);
  }
  return lr_describe(n, port, IVS_RETRO_DEVICE_ID_JOYPAD_SELECT, "KEYPAD LAYER (HOLD)");
}

/* Fills ivs_port_descriptors. The summaries follow each port's disc rows, which all name the X axis, so a
 * frontend that keeps one label per axis shows the summary and not one direction. A button takes the label of
 * the control the START role gives it; under D-pad-first the template's joypad rows are replaced. */
static void lr_build_descriptors(void)
{
  static const ivs_retro_input_descriptor summaries[IVS_LIBRETRO_STICK_SUMMARIES] = {
      {0u, IVS_RETRO_DEVICE_ANALOG, IVS_RETRO_DEVICE_INDEX_ANALOG_LEFT, IVS_RETRO_DEVICE_ID_ANALOG_X,
       "DISC (LEFT STICK, X)"},
      {0u, IVS_RETRO_DEVICE_ANALOG, IVS_RETRO_DEVICE_INDEX_ANALOG_LEFT, IVS_RETRO_DEVICE_ID_ANALOG_Y,
       "DISC (LEFT STICK, Y)"},
  };
  size_t n = 0u;
  size_t i;
  unsigned p;

  for (p = 0u; p < IVS_LIBRETRO_PORTS; p++) {
    for (i = 0u; i < IVS_LIBRETRO_TEMPLATE_ROWS; i++) {
      if (libretro.opt_dpad == IVS_LIBRETRO_OPT_DPAD_ENABLED && ivs_descriptors[i].device == IVS_RETRO_DEVICE_JOYPAD) {
        continue;
      }
      if (!lr_room(n)) {
        break;
      }
      ivs_port_descriptors[n] = ivs_descriptors[i];
      ivs_port_descriptors[n].port = p;
      ivs_port_descriptors[n].description = lr_control_name(lr_start_role(ivs_bindings[i].bit));
      n++;
    }
    if (libretro.opt_dpad == IVS_LIBRETRO_OPT_DPAD_ENABLED) {
      n = lr_describe_dpad(n, p);
    }
    for (i = 0u; i < IVS_LIBRETRO_STICK_SUMMARIES && lr_room(n); i++, n++) {
      ivs_port_descriptors[n] = summaries[i];
      ivs_port_descriptors[n].port = p;
    }
  }
  memset(&ivs_port_descriptors[n], 0, sizeof ivs_port_descriptors[n]);
}

/* The position of `value` among the '|' separated values of a SET_VARIABLES declaration, or -1. The compare
 * walks a declared value and stops at the first difference, so it never reads past the frontend string's NUL
 * and never further than the longest declared value. */
static int lr_option_index(const char *declaration, const char *value)
{
  const char *p = declaration;
  int index = 0;

  while (*p != ';') {
    p++;
  }
  p += 2; /* "; " */
  for (;;) {
    size_t n = 0u;
    while (p[n] != '\0' && p[n] != '|' && value[n] == p[n]) {
      n++;
    }
    if ((p[n] == '\0' || p[n] == '|') && value[n] == '\0') {
      return index;
    }
    while (p[n] != '\0' && p[n] != '|') {
      n++;
    }
    if (p[n] == '\0') {
      return -1;
    }
    p += n + 1u;
    index++;
  }
}

/* Whether two NUL-terminated strings are equal. Written here so the module imports no further libc symbol. */
static int lr_same_text(const char *a, const char *b)
{
  size_t k = 0u;
  while (a[k] != '\0' && a[k] == b[k]) {
    k++;
  }
  return a[k] == b[k];
}

/* Names a value outside the vocabulary. The value is a foreign string: at most IVS_LIBRETRO_ECHO_MAX bytes of
 * it are copied, stopping at its NUL, non-printable bytes become '?', and it reaches the log only as a %s
 * argument. */
static void lr_refuse_option(unsigned slot, const ivs_retro_variable *declared, const char *value)
{
  char echo[IVS_LIBRETRO_ECHO_MAX + 1u];
  char detail[96];
  const char *first = declared->value;
  int first_len = 0;
  size_t i;

  for (i = 0u; i < IVS_LIBRETRO_ECHO_MAX && value[i] != '\0'; i++) {
    echo[i] = value[i] >= ' ' && value[i] <= '~' ? value[i] : '?';
  }
  echo[i] = '\0';
  if (libretro.refused_on[slot] != 0u && lr_same_text(libretro.refused[slot], echo)) {
    return; /* the same refused value as the last read: already named */
  }
  (void)memcpy(libretro.refused[slot], echo, i + 1u);
  libretro.refused_on[slot] = 1u;
  while (*first != ';') {
    first++;
  }
  first += 2;
  while (first[first_len] != '\0' && first[first_len] != '|') {
    first_len++;
  }
  (void)snprintf(detail, sizeof detail, "%s=%s; using %.*s", declared->key, echo, first_len, first);
  lr_log(IVS_RETRO_LOG_WARN, "core option value refused", detail);
}

/* Reads all four options from the frontend, starting from the defaults, and hands over the descriptors that
 * match them. A frontend with no options answers 0 and nothing is logged. */
static void lr_read_options(void)
{
  unsigned chosen[IVS_LIBRETRO_OPTIONS] = {0u, 0u, 0u, 0u};
  unsigned i;

  if (libretro.env != NULL) {
    for (i = 0u; i < IVS_LIBRETRO_OPTIONS; i++) {
      ivs_retro_variable variable;
      int index;
      variable.key = ivs_variables[i].key;
      variable.value = NULL;
      if (libretro.env(IVS_RETRO_ENVIRONMENT_GET_VARIABLE, &variable) == 0 || variable.value == NULL) {
        libretro.refused_on[i] = 0u;
        continue;
      }
      index = lr_option_index(ivs_variables[i].value, variable.value);
      if (index < 0) {
        lr_refuse_option(i, &ivs_variables[i], variable.value);
        continue;
      }
      libretro.refused_on[i] = 0u;
      chosen[i] = (unsigned)index;
      /* The core cannot see provenance: GET_VARIABLE returns an effective value, never "saved" versus
       * "declared". So an answered `disabled` is noticed by name here (never on a fresh install, where the
       * default applies and no value is answered). The detail names the literal key because the probe's log
       * filter matches on declared keys. */
      if (i == IVS_LIBRETRO_OPT_DPAD && index == (int)IVS_LIBRETRO_OPT_DPAD_DISABLED) {
        lr_log(IVS_RETRO_LOG_INFO, "saved option", "ivs_dpad_first=disabled; the declared default is enabled");
      }
    }
  }
  libretro.opt_start = chosen[IVS_LIBRETRO_OPT_START];
  libretro.opt_disc_mode = chosen[IVS_LIBRETRO_OPT_DISC_MODE];
  libretro.opt_deadzone = chosen[IVS_LIBRETRO_OPT_DEADZONE];
  libretro.opt_dpad = chosen[IVS_LIBRETRO_OPT_DPAD];
  if (libretro.env != NULL) {
    lr_build_descriptors();
    (void)libretro.env(IVS_RETRO_ENVIRONMENT_SET_INPUT_DESCRIPTORS, ivs_port_descriptors);
  }
}

IVS_API void retro_set_environment(ivs_retro_environment_t cb)
{
  unsigned char can_dupe = 0u;
  ivs_retro_log_callback log_cb;
  bool supports_no_game = true;

  libretro.env = cb;
  libretro.have_pixel_format = 0;
  libretro.log = NULL;
  if (cb == NULL) {
    return;
  }
  /* The log writer FIRST, so a substitution and a refusal can be named on the frontend's own channel -
   * including the pixel-format refusal below. The order is not cosmetic: this function clears
   * libretro.log on entry, so a refusal logged before the writer is installed can never reach the frontend
   * and is dead code (Phase 31 review WR-03). */
  memset(&log_cb, 0, sizeof log_cb);
  log_cb.log = NULL;
  if (cb(IVS_RETRO_ENVIRONMENT_GET_LOG_INTERFACE, &log_cb) != 0 && log_cb.log != NULL) {
    libretro.log = log_cb.log;
  }
  libretro.opt_start = 0u;
  libretro.opt_disc_mode = 0u;
  libretro.opt_deadzone = 0u;
  libretro.opt_dpad = IVS_LIBRETRO_OPT_DPAD_ENABLED;
  memset(libretro.refused, 0, sizeof libretro.refused);
  memset(libretro.refused_on, 0, sizeof libretro.refused_on);
  /* The options are declared here, before init; their values are read at load and on a reported update. */
  (void)cb(IVS_RETRO_ENVIRONMENT_SET_VARIABLES, ivs_variables);
  /* The input descriptors ARE ANSWERED HERE, before init and with no machine state: the array is static and
   * NULL-terminated, built from the table generated from the pin, and a frontend reads it to show the user what
   * each control does on each of the two ports. */
  lr_build_descriptors();
  (void)cb(IVS_RETRO_ENVIRONMENT_SET_INPUT_DESCRIPTORS, ivs_port_descriptors);
  /* This ABI capability is set only from retro_set_environment. The exact-NULL demo is the sole
   * supported content-free launch path; the frontend must see the real bool before init or load. */
  (void)cb(IVS_RETRO_ENVIRONMENT_SET_SUPPORT_NO_GAME, &supports_no_game);
  /* Exactly one pixel format is accepted. A frontend that will not take XRGB8888 gets a named refusal
   * here and a named refusal when it loads, never a frame in a format it did not ask for. */
  {
    unsigned format = IVS_RETRO_PIXEL_FORMAT_XRGB8888;
    if (cb(IVS_RETRO_ENVIRONMENT_SET_PIXEL_FORMAT, &format) != 0) {
      libretro.have_pixel_format = 1;
    } else {
      lr_log(IVS_RETRO_LOG_ERROR, "pixel format refused",
             "XRGB8888 is the only format this core delivers");
    }
  }
  /* A repeated frame may be passed as a NULL pointer only when the frontend says it can dupe. This core
   * always delivers its own pointer, so the answer is recorded and never used to send a NULL frame. */
  libretro.can_dupe = 0;
  if (cb(IVS_RETRO_ENVIRONMENT_GET_CAN_DUPE, &can_dupe) != 0 && can_dupe != 0u) {
    libretro.can_dupe = 1;
  }
}

IVS_API void retro_set_video_refresh(ivs_retro_video_refresh_t cb)
{
  libretro.video = cb;
}

IVS_API void retro_set_audio_sample(ivs_retro_audio_sample_t cb)
{
  libretro.audio = cb;
}

IVS_API void retro_set_audio_sample_batch(ivs_retro_audio_sample_batch_t cb)
{
  libretro.audio_batch = cb;
}

IVS_API void retro_set_input_poll(ivs_retro_input_poll_t cb)
{
  libretro.poll = cb;
}

IVS_API void retro_set_input_state(ivs_retro_input_state_t cb)
{
  libretro.state = cb;
}

IVS_API void retro_get_system_info(ivs_retro_system_info *info)
{
  if (info == NULL) {
    return;
  }
  /* The version is the one the BUILD produced: IVS_RETRO_BUILD_VERSION is a compile definition derived
   * from core/include/ivs/ivs.h's own macros through project(), never a hand-typed string (W10's chain). */
  info->library_name = "ivs";
  info->library_version = IVS_RETRO_BUILD_VERSION;
  info->valid_extensions = "ivsc";
  info->need_fullpath = (unsigned char)1u;
  info->block_extract = (unsigned char)0u;
}

IVS_API void retro_get_system_av_info(ivs_retro_system_av_info *av)
{
  double fps = 0.0;

  if (av == NULL) {
    return;
  }
  memset(av, 0, sizeof *av);
  if (!libretro.have_info) {
    return;
  }
  av->geometry.base_width = (unsigned)libretro.info.video_width;
  av->geometry.base_height = (unsigned)libretro.info.video_height;
  av->geometry.max_width = (unsigned)libretro.info.video_width;
  av->geometry.max_height = (unsigned)libretro.info.video_height;
  /* 4/3 from the NTSC 4:3 raster at one line per published row (159x192): a presentation policy, not width/height. */
  av->geometry.aspect_ratio = 1.333333f;
  if (libretro.info.crystal_hz_den != 0u && libretro.info.nominal_frame_ticks != 0u) {
    fps = (double)libretro.info.crystal_hz_num /
          ((double)libretro.info.crystal_hz_den * (double)libretro.info.nominal_frame_ticks);
  }
  av->timing.fps = fps;
  av->timing.sample_rate = (double)IVS_LIBRETRO_SAMPLE_RATE;
}

IVS_API void retro_set_controller_port_device(unsigned port, unsigned device)
{
  char detail[96];
  if (device != IVS_RETRO_DEVICE_NONE && device != IVS_RETRO_DEVICE_JOYPAD &&
      device != IVS_RETRO_DEVICE_ANALOG) {
    (void)snprintf(detail, sizeof detail, "refused %u; accepted NONE(0), JOYPAD(1), ANALOG(5)", device);
    lr_log(IVS_RETRO_LOG_ERROR, "controller port device refused", detail);
    return;
  }
  if (port >= IVS_INPUT_CONTROLLER_WORDS) {
    lr_log(IVS_RETRO_LOG_ERROR, "controller port refused", "the profile has two connected controllers");
    return;
  }
  libretro.device[port] = device;
}

IVS_API void retro_reset(void)
{
  if (libretro.machine == NULL || !libretro.loaded) {
    lr_log(IVS_RETRO_LOG_ERROR, "retro_reset refused", "no machine is loaded");
    return;
  }
  if (ivs_machine_reset(libretro.machine, IVS_RESET_POWER_ON) != IVS_OK) {
    lr_log(IVS_RETRO_LOG_ERROR, "retro_reset refused", "the core refused the power-on reset");
    return;
  }
  libretro.rp_ready = 0;
  libretro.fault_logged = 0;
  lr_sync_words();
  if (libretro.have_info) {
    libretro.rp_ready = ivs_refpcm_init(&libretro.rp, libretro.info.crystal_hz_num, libretro.info.crystal_hz_den,
                                        libretro.info.audio_sample_ticks, IVS_LIBRETRO_SAMPLE_RATE) == IVS_REFPCM_OK;
  }
}

IVS_API void retro_run(void)
{
  ivs_run_request q;
  ivs_run_report rep;
  ivs_status st;
  uint64_t now;
  uint64_t slots;
  uint64_t video_need;
  uint64_t audio_need;
  uint64_t log_need;

  if (libretro.machine == NULL || !libretro.loaded) {
    return;
  }
  if (!lr_read_info() || libretro.info.nominal_frame_ticks == 0u) {
    return;
  }
  if (libretro.sched_n >= IVS_LIBRETRO_EVENTS_MAX) {
    lr_log(IVS_RETRO_LOG_ERROR, "retro_run refused", "the input schedule is full");
    return;
  }
  now = libretro.info.time_ticks;
  {
    bool updated = false;
    if (libretro.env != NULL && libretro.env(IVS_RETRO_ENVIRONMENT_GET_VARIABLE_UPDATE, &updated) != 0 &&
        updated) {
      lr_read_options();
    }
  }
  lr_sample_input();
  /* The documented capacity formulas (ivs/ivs_run.h), with one frame in flight: IVS_RUN_F_STOP_ON_FRAME
   * completes at most one frame whatever the target, so the video capacity is one slot plus the profile's
   * slack and the audio and log capacities are the floor(D / F) + 1 bound with D = one frame. */
  slots = IVS_LIBRETRO_SLOTS;
  video_need = (uint64_t)libretro.info.video_bytes_per_frame *
               ((uint64_t)1u + (uint64_t)libretro.info.video_slack_frames);
  audio_need = (uint64_t)libretro.info.audio_bytes_per_frame * slots;
  log_need = (uint64_t)libretro.info.psg_log_record_bytes *
             (uint64_t)libretro.info.psg_log_records_per_frame * slots;
  if (!lr_reserve(&libretro.video_buf, &libretro.video_cap, video_need) ||
      !lr_reserve(&libretro.audio_buf, &libretro.audio_cap, audio_need) ||
      !lr_reserve(&libretro.logbuf, &libretro.log_cap, log_need)) {
    lr_log(IVS_RETRO_LOG_ERROR, "retro_run refused", "no storage for one frame");
    return;
  }
  memset(&q, 0, sizeof q);
  q.struct_size = (uint32_t)sizeof q;
  q.flags = IVS_RUN_F_STOP_ON_FRAME;
  q.target_ticks = now + libretro.info.nominal_frame_ticks;
  q.video = video_need != 0u ? libretro.video_buf : NULL;
  q.video_capacity = video_need;
  q.audio = audio_need != 0u ? libretro.audio_buf : NULL;
  q.audio_capacity = audio_need;
  q.psg_log = log_need != 0u ? libretro.logbuf : NULL;
  q.psg_log_capacity = log_need;
  q.events = libretro.consumed < libretro.sched_n ? &libretro.sched[libretro.consumed] : NULL;
  q.event_count = libretro.sched_n - libretro.consumed;
  memset(&rep, 0, sizeof rep);
  rep.struct_size = (uint32_t)sizeof rep;
  st = ivs_machine_run(libretro.machine, &q, &rep);
  if (st != IVS_OK || rep.stop_reason == IVS_STOP_INTERNAL) {
    lr_log(IVS_RETRO_LOG_ERROR, "retro_run refused", ivs_run_stop_name(rep.stop_reason));
    return;
  }
  libretro.consumed += rep.input_consumed;
  if (libretro.consumed >= libretro.sched_n) {
    libretro.sched_n = 0u;
    libretro.consumed = 0u;
  }
  if (rep.stop_reason == IVS_STOP_GUEST_FAULT) {
    /* A faulted CPU is never stepped again, so no queued event will be consumed: they are dropped rather than
     * left to fill the schedule. The reason is named once per fault. */
    libretro.sched_n = 0u;
    libretro.consumed = 0u;
    if (!libretro.fault_logged) {
      char detail[96];
      (void)snprintf(detail, sizeof detail, "IVS_CPU_FAULT_%u; the game has stopped, reset to restart it",
                     (unsigned)rep.cpu_fault_reason);
      lr_log(IVS_RETRO_LOG_ERROR, "guest fault", detail);
      libretro.fault_logged = 1;
    }
  } else {
    libretro.fault_logged = 0;
  }
  if (!lr_deliver_video(rep.video_bytes_written) || !lr_deliver_audio(rep.audio_bytes_written)) {
    lr_log(IVS_RETRO_LOG_ERROR, "retro_run refused", "the frame could not be delivered");
  }
}

IVS_API size_t retro_serialize_size(void)
{
  uint64_t bytes = 0u;
  if (libretro.machine == NULL || !libretro.loaded) {
    return 0u;
  }
  if (ivs_machine_snapshot_size(libretro.machine, &bytes) != IVS_OK || bytes > SIZE_MAX) {
    return 0u;
  }
  return (size_t)bytes;
}

IVS_API int retro_serialize(void *data, size_t size)
{
  uint64_t need = 0u;
  uint64_t written = 0u;

  if (libretro.machine == NULL || !libretro.loaded || data == NULL) {
    return 0;
  }
  if (ivs_machine_snapshot_size(libretro.machine, &need) != IVS_OK) {
    return 0;
  }
  if ((uint64_t)size != need) {
    lr_log(IVS_RETRO_LOG_ERROR, "retro_serialize refused", "the buffer is not the snapshot's exact length");
    return 0;
  }
  if (ivs_machine_snapshot_save(libretro.machine, (uint8_t *)data, (uint64_t)size, &written) != IVS_OK) {
    lr_log(IVS_RETRO_LOG_ERROR, "retro_serialize refused", "the core refused the snapshot");
    return 0;
  }
  return written == need ? 1 : 0;
}

IVS_API int retro_unserialize(const void *data, size_t size)
{
  ivs_snapshot_report srep;

  if (libretro.machine == NULL || !libretro.loaded || data == NULL) {
    return 0;
  }
  /* The core's OWN reason, from a report this call now passes. It printed no reason at all before plan 32-01,
   * so `--mode state` could observe THAT a cross-build snapshot was refused and never WHICH reason it produced
   * - and pinning the reason would have been an assertion instead of an observation (W25 on the snapshot path).
   * The report is zeroed and its struct_size set first, exactly as lr_read_info does, because the core refuses
   * an unusable report struct by writing nothing. */
  memset(&srep, 0, sizeof srep);
  srep.struct_size = (uint32_t)sizeof srep;
  if (ivs_machine_snapshot_restore(libretro.machine, (const uint8_t *)data, (uint64_t)size, &srep) != IVS_OK) {
    char detail[96];
    (void)snprintf(detail, sizeof detail, "the core refused the snapshot (IVS_REASON_%u)",
                   (unsigned)srep.reason);
    lr_log(IVS_RETRO_LOG_ERROR, "retro_unserialize refused", detail);
    return 0;
  }
  /* A restored snapshot brings its own controller words (Phase 32 review WR-04): the queued events belong to the
   * replaced timeline and the next sample is compared with what the machine now holds. */
  lr_sync_words();
  return 1;
}

IVS_API void retro_cheat_reset(void)
{
  lr_log(IVS_RETRO_LOG_ERROR, "retro_cheat_reset refused", "no_cheat_engine: this core has no cheat engine");
}

IVS_API void retro_cheat_set(unsigned index, unsigned char enabled, const char *code)
{
  (void)index;
  (void)enabled;
  (void)code;
  lr_log(IVS_RETRO_LOG_ERROR, "retro_cheat_set refused", "no_cheat_engine: this core has no cheat engine");
}

/* The rollback of a refused load that got as far as the power-on reset: after the reset the machine is
 * POWERED, where ivs_machine_unload refuses BAD_STATE, so the undo is a fresh, image-less instance over
 * the same storage. */
static int lr_rebuild_machine(void)
{
  ivs_create_options co;
  if (libretro.machine != NULL) {
    (void)ivs_machine_destroy(libretro.machine);
    libretro.machine = NULL;
  }
  memset(&co, 0, sizeof co);
  co.struct_size = (uint32_t)sizeof co;
  co.profile_id = IVS_LIBRETRO_PROFILE;
  if (libretro.storage == NULL ||
      ivs_machine_create(&co, libretro.storage, libretro.storage_bytes, &libretro.machine) != IVS_OK) {
    libretro.machine = NULL;
  }
  libretro.loaded = 0;
  libretro.sched_n = 0u;
  libretro.consumed = 0u;
  libretro.rp_ready = 0;
  libretro.have_info = 0;
  memset(libretro.words, 0, sizeof libretro.words);
  if (libretro.machine != NULL) {
    (void)lr_read_info();
  }
  return libretro.machine != NULL;
}

/* Loads all three validated images and commits the powered game state. The byte owners stay with the caller, so
 * ordinary file buffers can be freed while the generated demo constants remain read-only for the process lifetime. */
static int lr_load_images(const uint8_t *exec, size_t exec_len, const uint8_t *grom, size_t grom_len,
                          const uint8_t *cart, size_t cart_len)
{
  ivs_load_report rep;
  ivs_status st;
  unsigned committed = 0u;

  memset(&rep, 0, sizeof rep);
  rep.struct_size = (uint32_t)sizeof rep;
  rep.image.struct_size = (uint32_t)sizeof rep.image;
  st = ivs_machine_load(libretro.machine, IVS_KIND_EXEC, exec, exec_len, NULL, &rep);
  if (st != IVS_OK) {
    goto refuse;
  }
  committed |= 1u;
  st = ivs_machine_load(libretro.machine, IVS_KIND_GROM, grom, grom_len, NULL, &rep);
  if (st != IVS_OK) {
    goto refuse;
  }
  committed |= 2u;
  st = ivs_machine_load(libretro.machine, IVS_KIND_CARTRIDGE, cart, cart_len, NULL, &rep);
  if (st != IVS_OK) {
    goto refuse;
  }
  committed |= 4u;
  st = ivs_machine_reset(libretro.machine, IVS_RESET_POWER_ON);
  if (st != IVS_OK) {
    goto refuse_powered;
  }
  if (!lr_read_info()) {
    goto refuse_powered;
  }
  if (ivs_refpcm_init(&libretro.rp, libretro.info.crystal_hz_num, libretro.info.crystal_hz_den,
                      libretro.info.audio_sample_ticks, IVS_LIBRETRO_SAMPLE_RATE) != IVS_REFPCM_OK) {
    goto refuse_powered;
  }
  libretro.rp_ready = 1;
  libretro.loaded = 1;
  libretro.have_frame = 0;
  libretro.fault_logged = 0;
  libretro.sched_n = 0u;
  libretro.consumed = 0u;
  memset(libretro.words, 0, sizeof libretro.words);
  return 1;

refuse:
  /* Validate-then-commit loads leave the machine OFF here, so committed roles can be unloaded in reverse order. */
  if ((committed & 4u) != 0u) {
    (void)ivs_machine_unload(libretro.machine, IVS_KIND_CARTRIDGE);
  }
  if ((committed & 2u) != 0u) {
    (void)ivs_machine_unload(libretro.machine, IVS_KIND_GROM);
  }
  if ((committed & 1u) != 0u) {
    (void)ivs_machine_unload(libretro.machine, IVS_KIND_EXEC);
  }
  libretro.loaded = 0;
  libretro.sched_n = 0u;
  libretro.consumed = 0u;
  libretro.rp_ready = 0;
  memset(libretro.words, 0, sizeof libretro.words);
  (void)lr_read_info();
  {
    char detail[96];
    (void)snprintf(detail, sizeof detail, "the core refused one of the three images (IVS_REASON_%u)",
                   (unsigned)rep.reason);
    lr_log(IVS_RETRO_LOG_ERROR, "retro_load_game refused", detail);
  }
  return 0;

refuse_powered:
  (void)lr_rebuild_machine();
  libretro.loaded = 0;
  libretro.sched_n = 0u;
  libretro.consumed = 0u;
  libretro.rp_ready = 0;
  memset(libretro.words, 0, sizeof libretro.words);
  lr_log(IVS_RETRO_LOG_ERROR, "retro_load_game refused", "the core refused the power-on reset");
  return 0;
}

IVS_API int retro_load_game(const ivs_retro_game_info *game)
{
  static const uint8_t demo_grom[IVS_LIBRETRO_GROM_BYTES] = {0u};
  uint8_t *cart = NULL;
  uint8_t *exec = NULL;
  uint8_t *grom = NULL;
  size_t cart_len = 0u;
  size_t exec_len = 0u;
  size_t grom_len = 0u;
  const char *sysdir = NULL;
  char exec_path[IVS_LIBRETRO_PATH_MAX];
  char grom_path[IVS_LIBRETRO_PATH_MAX];
  int n;
  int ok = 0;

  if (libretro.machine == NULL) {
    lr_log(IVS_RETRO_LOG_ERROR, "retro_load_game refused", "retro_init has not created an instance");
    return 0;
  }
  /* A second load is refused BEFORE anything is read or touched, so the machine is left exactly as it was
   * (Phase 31 review CR-03). Without this the three ivs_machine_load calls below refuse BAD_STATE on a
   * POWERED machine, control reaches `refuse:`, and `loaded` is cleared while the first game is still loaded
   * and powered - every later entry point then refuses and the frontend has lost a game it was never told it
   * lost. The refusal is a refusal: nothing is torn down, nothing is cleared. */
  if (libretro.loaded) {
    lr_log(IVS_RETRO_LOG_ERROR, "retro_load_game refused", "a game is already loaded; unload it first");
    return 0;
  }
  if (!libretro.have_pixel_format) {
    lr_log(IVS_RETRO_LOG_ERROR, "retro_load_game refused", "the frontend did not accept XRGB8888");
    return 0;
  }
  lr_read_options(); /* before the content-free path returns, so the demo has its options too */
  if (game == NULL) {
    return lr_load_images(ivs_img_boot_stub_2, sizeof ivs_img_boot_stub_2, demo_grom, sizeof demo_grom,
                          ivs_img_lamp_tone, sizeof ivs_img_lamp_tone);
  }
  if (game->path == NULL) {
    lr_log(IVS_RETRO_LOG_ERROR, "retro_load_game refused", "no content path was named");
    return 0;
  }
  if (libretro.env == NULL ||
      libretro.env(IVS_RETRO_ENVIRONMENT_GET_SYSTEM_DIRECTORY, &sysdir) == 0 || sysdir == NULL) {
    lr_log(IVS_RETRO_LOG_ERROR, "retro_load_game refused", "the frontend named no system directory");
    return 0;
  }
  n = snprintf(exec_path, sizeof exec_path, "%s/exec.bin", sysdir);
  if (n < 0 || (size_t)n >= sizeof exec_path) {
    lr_log(IVS_RETRO_LOG_ERROR, "retro_load_game refused", "the system directory path is too long for exec.bin");
    return 0;
  }
  n = snprintf(grom_path, sizeof grom_path, "%s/grom.bin", sysdir);
  if (n < 0 || (size_t)n >= sizeof grom_path) {
    lr_log(IVS_RETRO_LOG_ERROR, "retro_load_game refused", "the system directory path is too long for grom.bin");
    return 0;
  }

  cart = (uint8_t *)malloc((size_t)IVS_LIBRETRO_CART_MAX_BYTES + 1u);
  exec = (uint8_t *)malloc((size_t)IVS_LIBRETRO_EXEC_BYTES + 1u);
  grom = (uint8_t *)malloc((size_t)IVS_LIBRETRO_GROM_BYTES + 1u);
  if (cart == NULL || exec == NULL || grom == NULL) {
    lr_log(IVS_RETRO_LOG_ERROR, "retro_load_game refused", "no storage for the three images");
    goto done;
  }
  /* The content path: statted before it is opened, then ONE bounded read capped one byte above the container
   * maximum, so a path that is not a regular file is refused by name before anything can block and an
   * oversized or streaming source cannot exhaust memory. Every arm names its own refusal: before plan 32-01
   * ABSENT and IO shared `the content path could not be read`, which is the defect the typed outcome removes.
   * `the content path is not a regular file` is kept VERBATIM - the Phase 31 FIFO limb greps that exact text.
   * The ABSENT arm names the CAUSE and not merely the symptom (Phase 32 review WR-01): it used to print the
   * very sentence the typed outcome exists to retire, so the one case a frontend user meets with a typo'd
   * filename said `could not be read` where its two siblings name what is missing. The three sentences are
   * distinct and none is a prefix of another, which is what lets the matrix compare them whole. */
  switch (lr_read_file(game->path, cart, IVS_LIBRETRO_CART_MAX_BYTES, &cart_len)) {
    case LR_OK:
      break;
    case LR_ABSENT:
      lr_log(IVS_RETRO_LOG_ERROR, "retro_load_game refused",
             "the content path is absent: no such file, a dangling symlink, or an unreachable directory component");
      goto done;
    case LR_NOT_REGULAR:
      lr_log(IVS_RETRO_LOG_ERROR, "retro_load_game refused", "the content path is not a regular file");
      goto done;
    case LR_OPEN:
      lr_log(IVS_RETRO_LOG_ERROR, "retro_load_game refused", "the content path could not be opened");
      goto done;
    case LR_IO:
      lr_log(IVS_RETRO_LOG_ERROR, "retro_load_game refused",
             "the content path could not be read after it was opened");
      goto done;
    case LR_TOO_LONG:
      lr_log(IVS_RETRO_LOG_ERROR, "retro_load_game refused", "the content is larger than the container maximum");
      goto done;
  }
  switch (lr_read_file(exec_path, exec, IVS_LIBRETRO_EXEC_BYTES, &exec_len)) {
    case LR_OK:
      break;
    case LR_ABSENT:
      lr_log(IVS_RETRO_LOG_ERROR, "retro_load_game refused", "exec.bin is absent from the system directory");
      goto done;
    case LR_NOT_REGULAR:
      lr_log(IVS_RETRO_LOG_ERROR, "retro_load_game refused", "exec.bin is not a regular file");
      goto done;
    case LR_OPEN:
      lr_log(IVS_RETRO_LOG_ERROR, "retro_load_game refused", "exec.bin could not be opened");
      goto done;
    case LR_IO:
      lr_log(IVS_RETRO_LOG_ERROR, "retro_load_game refused", "exec.bin could not be read after it was opened");
      goto done;
    case LR_TOO_LONG:
      lr_log(IVS_RETRO_LOG_ERROR, "retro_load_game refused", "exec.bin is longer than 8192 bytes");
      goto done;
  }
  /* grom.bin is OPTIONAL: an ABSENT one ALONE is a 2048-byte zero GROM made here, logged by name. Every other
   * outcome is a REFUSAL - a path that exists and is not a regular file is not absent, and an open or read
   * error is not absent either: a substitution nobody can see must never become a default. */
  switch (lr_read_file(grom_path, grom, IVS_LIBRETRO_GROM_BYTES, &grom_len)) {
    case LR_OK:
      break;
    case LR_ABSENT:
      memset(grom, 0, IVS_LIBRETRO_GROM_BYTES);
      grom_len = IVS_LIBRETRO_GROM_BYTES;
      lr_log(IVS_RETRO_LOG_WARN, "grom.bin absent",
             "substituted a 2048-byte zero GROM made in memory, exactly as the zero-grom scenario role does");
      break;
    case LR_NOT_REGULAR:
      lr_log(IVS_RETRO_LOG_ERROR, "retro_load_game refused", "grom.bin is not a regular file");
      goto done;
    case LR_OPEN:
      lr_log(IVS_RETRO_LOG_ERROR, "retro_load_game refused", "grom.bin could not be opened");
      goto done;
    case LR_IO:
      lr_log(IVS_RETRO_LOG_ERROR, "retro_load_game refused", "grom.bin could not be read after it was opened");
      goto done;
    case LR_TOO_LONG:
      lr_log(IVS_RETRO_LOG_ERROR, "retro_load_game refused", "grom.bin is longer than 2048 bytes");
      goto done;
  }

  ok = lr_load_images(exec, exec_len, grom, grom_len, cart, cart_len);
  goto done;

done:
  free(cart);
  free(exec);
  free(grom);
  return ok;
}

IVS_API int retro_load_game_special(unsigned game_type, const ivs_retro_game_info *info, size_t num_info)
{
  (void)info;
  (void)num_info;
  (void)game_type;
  lr_log(IVS_RETRO_LOG_ERROR, "retro_load_game_special refused", "no_special_game_type: one content format only");
  return 0;
}

IVS_API void retro_unload_game(void)
{
  if (libretro.machine != NULL && libretro.loaded) {
    (void)lr_rebuild_machine();
    return;
  }
  libretro.loaded = 0;
  libretro.sched_n = 0u;
  libretro.consumed = 0u;
  libretro.rp_ready = 0;
  memset(libretro.words, 0, sizeof libretro.words);
  if (libretro.machine == NULL) {
    libretro.have_info = 0;
  }
}

IVS_API unsigned retro_get_region(void)
{
  return IVS_RETRO_REGION_NTSC;
}

IVS_API void *retro_get_memory_data(unsigned id)
{
  /* NULL for every id is the FINAL answer, not a stub: the core owns its memory, no battery exists and no
   * region is aliased. Each of the four ids is a recognised region with no data behind it. */
  if (id == IVS_RETRO_MEMORY_SAVE_RAM || id == IVS_RETRO_MEMORY_RTC || id == IVS_RETRO_MEMORY_SYSTEM_RAM ||
      id == IVS_RETRO_MEMORY_VIDEO_RAM) {
    return NULL;
  }
  return NULL;
}

IVS_API size_t retro_get_memory_size(unsigned id)
{
  if (id == IVS_RETRO_MEMORY_SAVE_RAM || id == IVS_RETRO_MEMORY_RTC || id == IVS_RETRO_MEMORY_SYSTEM_RAM ||
      id == IVS_RETRO_MEMORY_VIDEO_RAM) {
    return 0u;
  }
  return 0u;
}
