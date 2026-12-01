/* SPDX-License-Identifier: MIT */
/* The named refusal matrix (plan 32-01, FE-02, W25, W19, W21, I7, T-32-01, T-32-02): the SOURCE-LEVEL half of
 * "each fault case prints the number of calls it actually interposed", beside the dlopen probe's ARTIFACT-LEVEL
 * FIFO limb. One case per class of the content envelope, each refused BY NAME, each printing the calls its own
 * planted path actually drew.
 *
 * WHY THIS IS A SEPARATE BINARY AND NOT A MODE OF THE PROBE. A dlopened shared object binds `fopen`/`stat` to
 * libc or libSystem - Darwin's two-level namespace, glibc's resolution order - so counting from inside the probe
 * would print `intercepted=0` for every case and every refusal would pass on a real read. That is the exact rot
 * W25 exists to catch, and it is why lever L2 is unavailable FOR CORRECTNESS and not merely expensive. The probe
 * keeps the artifact-level statement (a FIFO is refused before anything opens); this file is the source-level
 * statement of each class. Both are kept, and the record says which is which.
 *
 * HOW IT INTERPOSES WITHOUT TOUCHING THE ARTIFACT. host/libretro/ivs_libretro.c is INCLUDED, not re-implemented
 * and not hooked: the bytes under test are the module's own, and the shipped MODULE gains no `#ifdef`, no hook,
 * no function pointer, no linker wrap and no test macro (W24 - the shipped bytes are the pin surface). The
 * include shape is the tree's existing one (tests/ivs_libretro_input.c does the same), and the ORDER below is
 * load-bearing, not style:
 *   1. the system headers FIRST, so the macros can never rewrite a declaration;
 *   2. the counters, the planted path and the two failure flags;
 *   3. the wrappers, defined BEFORE the macros, so their own `fopen`/`fread`/`fclose`/`stat` calls are the real
 *      functions and the wrappers cannot recurse into themselves;
 *   4. FUNCTION-LIKE macros only. `#define stat wrap_stat` would rewrite `struct stat sb;` into
 *      `struct wrap_stat sb;`; `#define stat(p, sb) wrap_stat((p), (sb))` leaves the type alone because a
 *      function-like macro expands only when a `(` follows the name;
 *   5. the adapter, so every `fopen`/`fread`/`fclose`/`stat` in it is counted;
 *   6. the `#undef`s, so the rest of this file - the fixtures and `main` - uses the real functions.
 *
 * WHAT THE COUNT IS, and why it is per PATH and never a total: `calls_planted` counts only wrapper calls whose
 * path IS this case's planted path (compared as strings, never as pointers, because the adapter builds
 * `exec_path` and `grom_path` by concatenation). `calls_total` is printed beside it. A whole-run total would
 * move the day the firmware read changed; a per-path count is a property of one case's own control flow.
 *
 * THE COMPARISON IS NOT HERE. This program prints one line per case; tools/check/libretro-refusals.sh reads
 * that output against data/expected/libretro-refusals.ids and prints the phase token. The accept limb, the
 * stand-ins and the plan's own verify therefore run ONE comparator, and a case that intercepted nothing is
 * refused by this program (`libretro-refusals-nothing`) rather than passing on a real read.
 *
 * Usage: ivs_libretro_refusals <system dir> <scratch dir> [--misplant]
 *   <system dir> holds `exec.bin` (the project's own boot stub) and NO `grom.bin`, so the module's zero-GROM
 *   substitution is the branch taken and the absent-firmware path is not the one under test.
 *   <scratch dir> is where this program plants each case's fixture. Both are ARGUMENTS, never a sibling-directory
 *   guess (T-31-10).
 *   --misplant hands the adapter a SIBLING path (`<scratch>/content-other.ivsc`) while still counting the
 *   planted one, which is W25's stand-in verbatim: a case that intercepted nothing must FAIL, not pass.
 * Output: one line per case,
 *   `-- libretro-refusals case=<class>/<limb> named=<0|1> intercepted=<n> total=<m> reason=<IVS_REASON_n|->`
 *   followed by that case's own `LOG:` echo lines.
 * Exit: 0 every case named its refusal and intercepted at least one call; 1 a case intercepted nothing or a
 *   fixture could not be prepared; 2 a usage error.
 */
#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>

/* The counters. `calls_planted` is the figure the pin compares; `calls_total` is printed beside it so a reader
 * can see the difference between "this case drew one call on its own path" and "this case drew one call". */
static unsigned calls_planted;
static unsigned calls_total;

/* The path this case planted, and the stream state the wrappers share. The adapter reads one file at a time, so
 * a single `f_is_planted` flag is enough to attribute a `fread`/`fclose` to the planted path: `wrap_fopen` is
 * the only place a stream enters the adapter. */
static const char *planted_path;
static int f_is_planted;

/* The two failure switches the open-error limb needs. `fail_open` makes `wrap_fopen` refuse a regular file the
 * stat accepted, which is the `open` limb; `io_stream` is the write-only memory stream the `io` limb hands back,
 * so the REAL `fread` fails and the REAL `ferror` reports it (a `fread` wrapper cannot set a stream's error
 * indicator from outside). */
static int fail_open;
static FILE *io_stream;

/* One case's log lines, buffered so the case line can be printed BEFORE its own echo: the comparator associates
 * a `LOG:` line with the `case=` line above it, and printing during the load would put the echo first. */
#define RF_LOG_MAX 8u
#define RF_LOG_LEN 256u
static char case_log[RF_LOG_MAX][RF_LOG_LEN];
static unsigned case_log_n;

/* 1 when `path` IS the planted path. Compared as strings: the adapter concatenates `exec_path` and `grom_path`,
 * so a pointer comparison would attribute every firmware read to nothing. */
static int on_planted(const char *path)
{
  return path != NULL && planted_path != NULL && strcmp(path, planted_path) == 0;
}

static FILE *wrap_fopen(const char *path, const char *mode)
{
  FILE *f;
  int planted = on_planted(path);

  calls_total++;
  f_is_planted = 0;
  if (planted) {
    calls_planted++;
    if (fail_open) {
      return NULL;
    }
    if (io_stream != NULL) {
      f_is_planted = 1;
      return io_stream;
    }
  }
  f = fopen(path, mode);
  if (planted && f != NULL) {
    f_is_planted = 1;
  }
  return f;
}

static size_t wrap_fread(void *ptr, size_t size, size_t n, FILE *f)
{
  calls_total++;
  if (f_is_planted) {
    calls_planted++;
  }
  return fread(ptr, size, n, f);
}

static int wrap_fclose(FILE *f)
{
  calls_total++;
  if (f_is_planted) {
    calls_planted++;
  }
  f_is_planted = 0;
  if (io_stream != NULL && f == io_stream) {
    /* A stream this program opened, not the adapter: closing it here would free a buffer this file still owns. */
    return 0;
  }
  return fclose(f);
}

static int wrap_stat(const char *path, struct stat *sb)
{
  calls_total++;
  if (on_planted(path)) {
    calls_planted++;
  }
  return stat(path, sb);
}

/* Function-like only: `struct stat sb;` survives because no `(` follows the name there. */
#define fopen(p, m) wrap_fopen((p), (m))
#define fread(p, s, n, f) wrap_fread((p), (s), (n), (f))
#define fclose(f) wrap_fclose((f))
#define stat(p, sb) wrap_stat((p), (sb))

#include "libretro/ivs_libretro.c"

#undef fopen
#undef fread
#undef fclose
#undef stat

/* ---- The frontend side --------------------------------------------------------------- */

static const char *system_dir_arg;

/* The log channel: buffered per case, printed after the case line. The text is FORMATTED here, exactly as a
 * frontend's log writer would, so "the refusal was named" is a fact about the text and not about the format
 * string. */
static void on_log(int level, const char *fmt, ...)
{
  char line[RF_LOG_LEN];
  va_list ap;

  (void)level;
  if (fmt == NULL) {
    return;
  }
  va_start(ap, fmt);
  (void)vsnprintf(line, sizeof line, fmt, ap);
  va_end(ap);
  if (case_log_n < RF_LOG_MAX) {
    (void)snprintf(case_log[case_log_n], (size_t)RF_LOG_LEN, "%s", line);
    case_log_n++;
  }
}

/* The environment channel, answered the way a frontend answers it: the four commands the module issues and 0 for
 * everything else. XRGB8888 is accepted, because a refused pixel format is the probe's limb and not this one. */
static int on_environment(unsigned cmd, void *data)
{
  switch (cmd) {
    case IVS_RETRO_ENVIRONMENT_SET_PIXEL_FORMAT:
      if (data == NULL) {
        return 0;
      }
      return *(const int *)data == (int)IVS_RETRO_PIXEL_FORMAT_XRGB8888 ? 1 : 0;
    case IVS_RETRO_ENVIRONMENT_GET_SYSTEM_DIRECTORY:
      if (data == NULL) {
        return 0;
      }
      *(const char **)data = system_dir_arg;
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
      *can_dupe = 0u;
      return 1;
    }
    default:
      return 0;
  }
}

static void on_video(const void *data, unsigned width, unsigned height, size_t pitch)
{
  (void)data;
  (void)width;
  (void)height;
  (void)pitch;
}

static void on_audio(int16_t left, int16_t right)
{
  (void)left;
  (void)right;
}

static size_t on_audio_batch(const int16_t *data, size_t frames)
{
  (void)data;
  return frames;
}

static void on_poll(void)
{
}

static int16_t on_state(unsigned port, unsigned device, unsigned index, unsigned id)
{
  (void)port;
  (void)device;
  (void)index;
  (void)id;
  return (int16_t)0;
}

/* 1 when at least one of this case's log lines is a refusal line. A coarse liveness indicator only: whether the
 * right STRING was named is the pin's `expected-text` comparison, done by the comparator. */
static int case_named(void)
{
  unsigned i;

  for (i = 0u; i < case_log_n; i++) {
    if (strstr(case_log[i], "refused") != NULL) {
      return 1;
    }
  }
  return 0;
}

/* The first `IVS_REASON_<n>` any of this case's log lines carried, or -1. The number comes from the core's own
 * report through the adapter's line: this program never invents one and never restates the reason table, and the
 * case that reads this figure resolves it to a name through data/expected/api-reasons.ids. */
static int case_reason(void)
{
  unsigned i;

  for (i = 0u; i < case_log_n; i++) {
    const char *p = strstr(case_log[i], "IVS_REASON_");
    if (p != NULL) {
      return (int)strtol(p + 11, NULL, 10);
    }
  }
  return -1;
}

/* ---- The cases ----------------------------------------------------------------------- */

/* One case: the class of FE-02 it belongs to, the limb (a class may have more than one), and the fixture the
 * scratch directory must hold for it. */
typedef struct rf_case {
  const char *cls;
  const char *limb;
  const char *fixture;
} rf_case;

static const rf_case rf_cases[] = {
    {"absent", "absent", "absent"},
};

static const size_t rf_case_count = sizeof rf_cases / sizeof rf_cases[0];

/* A named finding, and the reason the run cannot be judged. */
static int refuse_fixture(const char *what, const char *detail)
{
  printf("-- FAIL libretro-refusals-fixture: %s %s\n", what, detail == NULL ? "" : detail);
  return 0;
}

/* Prepares the scratch directory for one case. 1 on success. Every failure is a named finding, never a skip. */
static int prepare_fixture(const rf_case *c, const char *content)
{
  if (strcmp(c->fixture, "absent") == 0) {
    /* Nothing at the content path: the adapter's stat must fail, which is the whole of this limb. */
    if (remove(content) != 0) {
      struct stat sb;
      if (stat(content, &sb) == 0) {
        return refuse_fixture("the absent fixture could not be planted", content);
      }
    }
    return 1;
  }
  return refuse_fixture("the case names an unknown fixture", c->fixture);
}

/* Runs one case through the module's own entry points and prints its line and its log echo. Returns 1 when the
 * case named its refusal AND intercepted at least one call on its own path. */
static int run_case(const rf_case *c, const char *content, const char *adapter_path)
{
  ivs_retro_game_info game;
  int load_rc;
  int named;
  int reason;
  unsigned i;

  calls_planted = 0u;
  calls_total = 0u;
  case_log_n = 0u;
  planted_path = content;
  f_is_planted = 0;

  memset(&game, 0, sizeof game);
  game.path = adapter_path;
  retro_init();
  retro_set_environment(on_environment);
  retro_set_video_refresh(on_video);
  retro_set_audio_sample(on_audio);
  retro_set_audio_sample_batch(on_audio_batch);
  retro_set_input_poll(on_poll);
  retro_set_input_state(on_state);
  load_rc = retro_load_game(&game);
  retro_unload_game();
  retro_deinit();
  (void)load_rc;

  named = case_named();
  reason = case_reason();
  if (reason >= 0) {
    printf("-- libretro-refusals case=%s/%s named=%d intercepted=%u total=%u reason=IVS_REASON_%d\n", c->cls,
           c->limb, named, calls_planted, calls_total, reason);
  } else {
    printf("-- libretro-refusals case=%s/%s named=%d intercepted=%u total=%u reason=-\n", c->cls, c->limb, named,
           calls_planted, calls_total);
  }
  for (i = 0u; i < case_log_n; i++) {
    printf("LOG: %s\n", case_log[i]);
  }
  /* W25's rule in the program that can see the number: a case that intercepted nothing on its own path did not
   * exercise the refusal it claims, so it fails here instead of passing on a real read. */
  if (calls_planted == 0u) {
    printf("-- FAIL libretro-refusals-nothing: case=%s/%s intercepted=0\n", c->cls, c->limb);
    return 0;
  }
  return named;
}

int main(int argc, char **argv)
{
  const char *sysdir;
  const char *scratch;
  char content[4096];
  char other[4096];
  char exec_path[4096];
  struct stat sb;
  int misplant = 0;
  int failures = 0;
  size_t i;

  if (argc < 3 || argc > 4) {
    printf("usage: ivs_libretro_refusals <system dir> <scratch dir> [--misplant]\n");
    return 2;
  }
  if (argc == 4) {
    if (strcmp(argv[3], "--misplant") != 0) {
      printf("usage: ivs_libretro_refusals <system dir> <scratch dir> [--misplant]\n");
      return 2;
    }
    misplant = 1;
  }
  sysdir = argv[1];
  scratch = argv[2];
  system_dir_arg = sysdir;

  if ((size_t)snprintf(exec_path, sizeof exec_path, "%s/exec.bin", sysdir) >= sizeof exec_path) {
    printf("-- FAIL libretro-refusals-fixture: the system directory path is too long\n");
    return 1;
  }
  if (stat(exec_path, &sb) != 0 || !S_ISREG(sb.st_mode)) {
    printf("-- FAIL libretro-refusals-fixture: no regular exec.bin in the system directory: %s\n", exec_path);
    return 1;
  }
  if (stat(scratch, &sb) != 0 || !S_ISDIR(sb.st_mode)) {
    printf("-- FAIL libretro-refusals-fixture: the scratch directory is not a directory: %s\n", scratch);
    return 1;
  }
  if ((size_t)snprintf(content, sizeof content, "%s/content.ivsc", scratch) >= sizeof content ||
      (size_t)snprintf(other, sizeof other, "%s/content-other.ivsc", scratch) >= sizeof other) {
    printf("-- FAIL libretro-refusals-fixture: the scratch directory path is too long\n");
    return 1;
  }

  for (i = 0u; i < rf_case_count; i++) {
    const rf_case *c = &rf_cases[i];
    if (!prepare_fixture(c, content)) {
      failures++;
      continue;
    }
    /* --misplant: the adapter is handed a SIBLING the matrix never counts, so its per-path count is 0. */
    if (!run_case(c, content, misplant ? other : content)) {
      failures++;
    }
  }
  return failures == 0 ? 0 : 1;
}
