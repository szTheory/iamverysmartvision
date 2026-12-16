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
 *   --decline-system-directory <cartridge> measures regular content with accepted and declined system directory.
 * Output: one line per case,
 *   `-- libretro-refusals case=<class>/<limb> named=<0|1> intercepted=<n> total=<m> reason=<IVS_REASON_n|->`
 *   followed by that case's own `LOG:` echo lines.
 * Exit: 0 every case named its refusal and intercepted at least one call; 1 a case intercepted nothing or a
 *   fixture could not be prepared; 2 a usage error.
 *
 * THE SEVEN LIMBS AND THE SIX CLASSES (32-CONTEXT.md): `open error` is a SECOND LIMB of the read-error case and not a
 * seventh class, so `named=6/6` counts FE-02's own enumeration and no named string is left untested. The fixtures are
 * all things a frontend can hand a module:
 *   absent/absent            nothing at the content path                 stat fails                       1 call
 *   non-regular/dir          a DIRECTORY at the content path             stat says not-regular            1 call
 *   read-error/open          a regular file the open refuses             stat, then fopen returns NULL    2 calls
 *   read-error/io            a regular file whose READ fails             stat, fopen, fread, fclose       4 calls
 *   truncated/short          a zero-byte file                            the read succeeds, the core refuses 4
 *   oversized/over           one byte over the container maximum         the adapter's own cap fires     4 calls
 *   wrong-signature/magic    a file whose first eight bytes are not IVSC  the read succeeds, the core refuses 4
 * The `non-regular` limb is a DIRECTORY and never a FIFO: a FIFO read with no writer blocks the whole binary, and the
 * artifact-level FIFO limb belongs to the dlopen probe, where the suite's watchdog bounds it. `mode-000` is refused as
 * a fixture too - that is EACCES at `fopen`, i.e. the `open` limb, and the container gate may run as root, where the
 * mode would not deny anything.
 *
 * THE `io` ROUTE IS MEASURED, NOT ASSUMED. `lr_read_file` decides "read error" by `ferror(f) != 0`, and a wrapper for
 * `fread` CANNOT set a stream's error indicator from outside. So the `io` limb hands the adapter a WRITE-ONLY memory
 * stream (`fmemopen(buf, n, "w")`) as the opened file: the real `fread` fails and the real `ferror` reports it. That
 * was measured on this host (Apple clang, Darwin) and in the Ubuntu 24.04 container (gcc 13) before the limb was
 * written - both printed `fmemopen=ok fread=0 ferror=1` - which is why no fifth macro over `ferror` and no dropped
 * limb is recorded as a deviation: the route deviates from nothing.
 */
/* `fmemopen` is POSIX-2008 and not ISO C, so under the project's -std=c17 the declaration is hidden on glibc unless
 * the feature-test macro is stated before the first include. Apple's libc exposes it either way, which is why the host
 * build alone could not have caught its absence. */
#define _POSIX_C_SOURCE 200809L

#include <errno.h>
#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

/* The counters. `calls_planted` is the figure the pin compares; `calls_total` is printed beside it so a reader
 * can see the difference between "this case drew one call on its own path" and "this case drew one call". */
static unsigned calls_planted;
static unsigned calls_total;
static unsigned system_directory_queries;
static unsigned video_callbacks;
static unsigned video_frames;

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
/* The buffer the `io` limb's write-only memory stream writes into. Nothing is ever written to it: the stream exists so
 * that a READ from it fails with the real error indicator set. */
static unsigned char io_buf[64];

/* One case's log lines, buffered so the case line can be printed BEFORE its own echo: the comparator associates
 * a `LOG:` line with the `case=` line above it, and printing during the load would put the echo first. */
#define RF_LOG_MAX 8u
#define RF_LOG_LEN 256u
static char case_log[RF_LOG_MAX][RF_LOG_LEN];
static unsigned case_log_n;
static unsigned error_logs;
static char first_error[RF_LOG_LEN];

/* 1 when `path` IS the planted path. Compared as strings: the adapter concatenates `exec_path` and `grom_path`,
 * so a pointer comparison would attribute every firmware read to nothing. */
static int on_planted(const char *path)
{
  return path != NULL && planted_path != NULL && strcmp(path, planted_path) == 0;
}

/* Optional watches for the ordinary firmware pair. Only callbacks through the adapter
 * contribute to these observations. */
typedef struct file_watch {
  const char *path;
  unsigned stats;
  unsigned missing_stats;
  unsigned opens;
  size_t bytes;
} file_watch;

static file_watch *watched_files[3];
static file_watch *watched_stream;
static const char *expected_directory;
static unsigned matching_directory_replies;

static file_watch *watch_for(const char *path)
{
  for (size_t i = 0u; i < sizeof watched_files / sizeof watched_files[0]; i++) {
    if (watched_files[i] != NULL && strcmp(watched_files[i]->path, path) == 0) {
      return watched_files[i];
    }
  }
  return NULL;
}

static FILE *wrap_fopen(const char *path, const char *mode)
{
  FILE *f;
  int planted = on_planted(path);

  calls_total++;
  f_is_planted = 0;
  watched_stream = watch_for(path);
  if (watched_stream != NULL) {
    watched_stream->opens++;
  }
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
  const size_t items = fread(ptr, size, n, f);
  if (watched_stream != NULL && ferror(f) == 0) {
    watched_stream->bytes += items * size;
  }
  return items;
}

static int wrap_fclose(FILE *f)
{
  calls_total++;
  if (f_is_planted) {
    calls_planted++;
  }
  f_is_planted = 0;
  watched_stream = NULL;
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
  file_watch *watch = watch_for(path);
  const int status = stat(path, sb);
  if (watch != NULL) {
    watch->stats++;
    if (status != 0 && errno == ENOENT) {
      watch->missing_stats++;
    }
  }
  return status;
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
static int decline_system_directory;

/* The log channel: buffered per case, printed after the case line. The text is FORMATTED here, exactly as a
 * frontend's log writer would, so "the refusal was named" is a fact about the text and not about the format
 * string. */
static void on_log(int level, const char *fmt, ...)
{
  char line[RF_LOG_LEN];
  va_list ap;

  if (fmt == NULL) {
    return;
  }
  va_start(ap, fmt);
  (void)vsnprintf(line, sizeof line, fmt, ap);
  va_end(ap);
  if (level == IVS_RETRO_LOG_ERROR) {
    if (error_logs == 0u) {
      (void)snprintf(first_error, sizeof first_error, "%s", line);
    }
    error_logs++;
  }
  if (case_log_n < RF_LOG_MAX) {
    (void)snprintf(case_log[case_log_n], (size_t)RF_LOG_LEN, "%s", line);
    case_log_n++;
  }
}

/* This refusal frontend answers the four commands its cases need and returns 0 for the module's
 * SET_SUPPORT_NO_GAME capability announcement and everything else. XRGB8888 is accepted, because a refused pixel
 * format is the probe's limb and not this one. */
static int on_environment(unsigned cmd, void *data)
{
  switch (cmd) {
    case IVS_RETRO_ENVIRONMENT_SET_PIXEL_FORMAT:
      if (data == NULL) {
        return 0;
      }
      return *(const int *)data == (int)IVS_RETRO_PIXEL_FORMAT_XRGB8888 ? 1 : 0;
    case IVS_RETRO_ENVIRONMENT_GET_SYSTEM_DIRECTORY:
      /* Count the request before validating its response pointer: the query itself crosses this seam. */
      system_directory_queries++;
      if (data == NULL || decline_system_directory) {
        return 0;
      }
      *(const char **)data = system_dir_arg;
      if (expected_directory != NULL && system_dir_arg != NULL &&
          strcmp(expected_directory, system_dir_arg) == 0) {
        matching_directory_replies++;
      }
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
  video_callbacks++;
  if (data != NULL && width != 0u && height != 0u && pitch != 0u) {
    video_frames++;
  }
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
    {"non-regular", "dir", "dir"},
    {"read-error", "open", "open-fail"},
    {"read-error", "io", "io"},
    {"truncated", "short", "short"},
    {"oversized", "over", "over"},
    {"wrong-signature", "magic", "magic"},
};

static const size_t rf_case_count = sizeof rf_cases / sizeof rf_cases[0];

/* A named finding, and the reason the run cannot be judged. */
static int refuse_fixture(const char *what, const char *detail)
{
  printf("-- FAIL libretro-refusals-fixture: %s %s\n", what, detail == NULL ? "" : detail);
  return 0;
}

/* Removes whatever is at the content path, file or directory. 1 when nothing is left there. */
static int clean_content(const char *path)
{
  struct stat sb;

  if (lstat(path, &sb) != 0) {
    return 1;
  }
  if (S_ISDIR(sb.st_mode)) {
    return rmdir(path) == 0;
  }
  return unlink(path) == 0;
}

/* Plants a regular file of `len` bytes of `fill`. 1 on success. */
static int plant_file(const char *path, size_t len, unsigned char fill)
{
  unsigned char block[256];
  size_t done = 0u;
  size_t i;
  FILE *f;

  for (i = 0u; i < sizeof block; i++) {
    block[i] = fill;
  }
  f = fopen(path, "wb");
  if (f == NULL) {
    return 0;
  }
  while (done < len) {
    size_t chunk = len - done;
    if (chunk > sizeof block) {
      chunk = sizeof block;
    }
    if (fwrite(block, 1u, chunk, f) != chunk) {
      (void)fclose(f);
      return 0;
    }
    done += chunk;
  }
  return fclose(f) == 0;
}

/* Prepares the scratch directory for one case. 1 on success. Every failure is a named finding, never a skip, and the
 * two switches are reset here so one case's failure mode can never leak into the next. */
static int prepare_fixture(const rf_case *c, const char *content)
{
  struct stat sb;

  fail_open = 0;
  io_stream = NULL;
  if (!clean_content(content)) {
    return refuse_fixture("the content path could not be cleared", content);
  }
  if (strcmp(c->fixture, "absent") == 0) {
    /* Nothing at the content path: the adapter's stat must fail, which is the whole of this limb. */
    if (stat(content, &sb) == 0) {
      return refuse_fixture("the absent fixture is still present", content);
    }
    return 1;
  }
  if (strcmp(c->fixture, "dir") == 0) {
    /* A DIRECTORY: stat succeeds and says not-regular, and nothing blocks - the FIFO limb is the probe's. */
    if (mkdir(content, (mode_t)0700) != 0) {
      return refuse_fixture("a directory could not be planted at the content path", content);
    }
    return 1;
  }
  if (strcmp(c->fixture, "open-fail") == 0) {
    if (!plant_file(content, 66u, 0u)) {
      return refuse_fixture("the open-error fixture could not be planted", content);
    }
    fail_open = 1;
    return 1;
  }
  if (strcmp(c->fixture, "io") == 0) {
    if (!plant_file(content, 66u, 0u)) {
      return refuse_fixture("the read-error fixture could not be planted", content);
    }
    /* The MEASURED route: a write-only memory stream, so the real fread fails and the real ferror reports it. */
    io_stream = fmemopen(io_buf, sizeof io_buf, "w");
    if (io_stream == NULL) {
      return refuse_fixture("the write-only memory stream could not be opened", NULL);
    }
    return 1;
  }
  if (strcmp(c->fixture, "short") == 0) {
    /* Zero bytes: the read SUCCEEDS and the CORE refuses, so this limb is the core's reason and not the reader's. */
    if (!plant_file(content, 0u, 0u)) {
      return refuse_fixture("the truncated fixture could not be planted", content);
    }
    return 1;
  }
  if (strcmp(c->fixture, "over") == 0) {
    /* One byte over the container maximum, so the ADAPTER's cap fires before the core ever sees the image. */
    if (!plant_file(content, (size_t)IVS_LIBRETRO_CART_MAX_BYTES + 1u, 0u)) {
      return refuse_fixture("the oversized fixture could not be planted", content);
    }
    return 1;
  }
  if (strcmp(c->fixture, "magic") == 0) {
    /* Long enough to clear the core's minimum length (66) and wrong in its first byte, so the reason is MAGIC and
     * never TRUNCATED: the fixture must reach the validator it is written to exercise. */
    if (!plant_file(content, 66u, 0u)) {
      return refuse_fixture("the wrong-signature fixture could not be planted", content);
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
  system_directory_queries = 0u;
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

/* The one comparator is exercised by a no-call stand-in and by independent file and frontend-query controls. */
static int demo_access_judge(unsigned file_calls, unsigned directory_queries)
{
  if (file_calls != 0u) {
    printf("-- FAIL libretro-demo-access-file: file-calls=%u system-directory-queries=%u\n", file_calls,
           directory_queries);
    return 0;
  }
  if (directory_queries != 0u) {
    printf("-- FAIL libretro-demo-access-query: file-calls=%u system-directory-queries=%u\n", file_calls,
           directory_queries);
    return 0;
  }
  printf("-- libretro-demo-access result=pass file-calls=%u system-directory-queries=%u\n", file_calls,
         directory_queries);
  return 1;
}

static int run_demo_access(const char *mode, const char *scratch)
{
  unsigned before_files = calls_total;
  unsigned before_queries = system_directory_queries;
  if (strcmp(mode, "stat") == 0) {
    char missing[4096];
    int is_regular = 0;
    if ((size_t)snprintf(missing, sizeof missing, "%s/ivs-phase55-no-such-file", scratch) >= sizeof missing ||
        access(missing, F_OK) == 0) {
      printf("-- FAIL libretro-demo-access-setup: could not reserve a missing scratch path\n");
      return 1;
    }
    (void)lr_stat_kind(missing, &is_regular);
  } else if (strcmp(mode, "query") == 0) {
    const char *response = NULL;
    (void)on_environment(IVS_RETRO_ENVIRONMENT_GET_SYSTEM_DIRECTORY, &response);
  } else if (strcmp(mode, "standin") != 0) {
    printf("-- FAIL libretro-demo-access-usage: unknown stand-in '%s'\n", mode);
    return 1;
  }
  return demo_access_judge(calls_total - before_files, system_directory_queries - before_queries) ? 0 : 1;
}

static int run_null_path_refusal(void)
{
  ivs_retro_game_info game;
  unsigned content_path_logs = 0u;
  unsigned firmware_logs = 0u;
  unsigned i;
  int named = 0;
  int load_rc;

  calls_planted = 0u;
  calls_total = 0u;
  system_directory_queries = 0u;
  video_callbacks = 0u;
  case_log_n = 0u;
  planted_path = NULL;
  f_is_planted = 0;
  memset(&game, 0, sizeof game);
  game.path = NULL;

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

  for (i = 0u; i < case_log_n; i++) {
    if (strstr(case_log[i], "no content path was named") != NULL) {
      named++;
    }
    if (strstr(case_log[i], "content path") != NULL) {
      content_path_logs++;
    }
    if (strstr(case_log[i], "exec.bin") != NULL || strstr(case_log[i], "grom.bin") != NULL) {
      firmware_logs++;
    }
  }
  if (load_rc != 0 || named != 1 || calls_total != 0u || system_directory_queries != 0u ||
      video_callbacks != 0u || firmware_logs != 0u) {
    printf("-- FAIL libretro-null-path: load=%d file-calls=%u directory-queries=%u video=%u "
           "content-path-logs=%u firmware-logs=%u exact-refusal=%d\n",
           load_rc, calls_total, system_directory_queries, video_callbacks, content_path_logs, firmware_logs,
           named == 1);
    return 1;
  }
  printf("-- libretro-null-path result=pass load=%d file-calls=%u directory-queries=%u video=%u "
         "content-path-logs=%u firmware-logs=%u reason=no content path was named\n",
         load_rc, calls_total, system_directory_queries, video_callbacks, content_path_logs, firmware_logs);
  return 0;
}

/* Exercises two exact-NULL demo sessions through the source-included adapter so every file call is interposed. */
static int run_demo_null_lifecycle(void)
{
  unsigned content_path_logs = 0u;
  unsigned firmware_logs = 0u;
  unsigned before_video;
  unsigned callbacks[2] = {0u, 0u};
  unsigned i;
  unsigned session;
  int load_rc = 0;

  calls_planted = 0u;
  calls_total = 0u;
  system_directory_queries = 0u;
  video_callbacks = 0u;
  case_log_n = 0u;
  planted_path = NULL;
  f_is_planted = 0;

  retro_unload_game();
  retro_init();
  retro_set_environment(on_environment);
  retro_set_video_refresh(on_video);
  retro_set_audio_sample(on_audio);
  retro_set_audio_sample_batch(on_audio_batch);
  retro_set_input_poll(on_poll);
  retro_set_input_state(on_state);

  for (session = 0u; session < 2u; session++) {
    load_rc = retro_load_game(NULL);
    if (load_rc != 1) {
      const char *reason = "unexpected";
      for (i = 0u; i < case_log_n; i++) {
        if (strstr(case_log[i], "no content path was named") != NULL) {
          reason = "no content path was named";
        }
      }
      printf("-- FAIL libretro-demo-null-live: session=%u exact-NULL-load=%d file-calls=%u "
             "system-directory-queries=%u reason=%s\n",
             session + 1u, load_rc, calls_total, system_directory_queries, reason);
      retro_unload_game();
      retro_deinit();
      return 1;
    }

    before_video = video_callbacks;
    for (i = 0u; i < 11u; i++) {
      retro_run();
    }
    callbacks[session] = video_callbacks - before_video;
    if (callbacks[session] == 0u || callbacks[session] > 22u) {
      printf("-- FAIL libretro-demo-null-live: session=%u callbacks=%u runs=11\n", session + 1u,
             callbacks[session]);
      retro_unload_game();
      retro_deinit();
      return 1;
    }
    retro_unload_game();
    if (session == 0u) {
      before_video = video_callbacks;
      retro_run();
      if (video_callbacks != before_video) {
        printf("-- FAIL libretro-demo-null-live: unloaded-run-video=%u\n", video_callbacks - before_video);
        retro_unload_game();
        retro_deinit();
        return 1;
      }
      retro_unload_game();
    }
  }
  retro_deinit();

  for (i = 0u; i < case_log_n; i++) {
    if (strstr(case_log[i], "content path") != NULL) {
      content_path_logs++;
    }
    if (strstr(case_log[i], "exec.bin") != NULL || strstr(case_log[i], "grom.bin") != NULL) {
      firmware_logs++;
    }
  }
  if (content_path_logs != 0u || firmware_logs != 0u) {
    printf("-- FAIL libretro-demo-null-live: content-path-logs=%u firmware-logs=%u\n", content_path_logs,
           firmware_logs);
    return 1;
  }
  if (!demo_access_judge(calls_total, system_directory_queries)) {
    return 1;
  }
  printf("-- libretro-demo-no-files result=pass launches=2 runs-per-launch=11 file-calls=%u "
         "system-directory-queries=%u content-path-logs=%u firmware-logs=%u callbacks=%u,%u\n",
         calls_total, system_directory_queries, content_path_logs, firmware_logs, callbacks[0], callbacks[1]);
  return 0;
}

typedef struct directory_observation {
  unsigned load_attempts;
  int load_result;
  unsigned queries;
  unsigned files;
  unsigned cartridge_files;
  unsigned load_video;
  unsigned video;
  unsigned frames;
  unsigned errors;
  char first_error[RF_LOG_LEN];
} directory_observation;

static int observe_directory_load(const char *cartridge, int decline, directory_observation *seen)
{
  const ivs_retro_game_info game = {.path = cartridge};
  unsigned frames_before_run;
  unsigned files_before_run;
  int run_quiet;

  decline_system_directory = decline;
  planted_path = cartridge;
  calls_planted = 0u;
  calls_total = 0u;
  system_directory_queries = 0u;
  video_callbacks = 0u;
  video_frames = 0u;
  error_logs = 0u;
  first_error[0] = '\0';
  case_log_n = 0u;
  retro_init();
  retro_set_environment(on_environment);
  retro_set_video_refresh(on_video);
  retro_set_audio_sample(on_audio);
  retro_set_audio_sample_batch(on_audio_batch);
  retro_set_input_poll(on_poll);
  retro_set_input_state(on_state);

  /* Keep setup effects separate from the load and the runs that follow it. */
  if (calls_total != 0u || system_directory_queries != 0u || video_callbacks != 0u || error_logs != 0u) {
    retro_deinit();
    printf("-- FAIL libretro-system-directory: unexpected setup effects\n");
    return 0;
  }

  seen->load_result = retro_load_game(&game);
  seen->load_attempts++;
  seen->queries = system_directory_queries;
  seen->errors = error_logs;
  seen->load_video = video_callbacks;
  /* File watches describe the load. Follow-up callbacks are recorded separately. */
  memset(watched_files, 0, sizeof watched_files);
  files_before_run = calls_total;
  frames_before_run = video_frames;
  for (unsigned i = 0u; i < 11u; i++) {
    retro_run();
  }
  run_quiet = seen->queries == system_directory_queries && seen->errors == error_logs &&
              (expected_directory == NULL || calls_total == files_before_run);
  seen->files = calls_total;
  seen->cartridge_files = calls_planted;
  seen->video = video_callbacks;
  seen->frames = video_frames - frames_before_run;
  (void)snprintf(seen->first_error, sizeof seen->first_error, "%s", first_error);
  retro_unload_game();
  retro_deinit();
  if (!run_quiet) {
    printf("-- FAIL libretro-system-directory: directory query, error or unexpected file access during follow-up run\n");
    return 0;
  }
  return 1;
}

static const char *directory_refusal_failure(const directory_observation *seen)
{
  if (seen->load_attempts != 1u) {
    return "load-attempt";
  }
  if (seen->queries != 1u) {
    return "directory-query";
  }
  if (seen->load_result != 0) {
    return "load-result";
  }
  if (seen->errors != 1u ||
      strcmp(seen->first_error, "ivs: retro_load_game refused: the frontend named no system directory") != 0) {
    return "error-log";
  }
  if (seen->files != 0u) {
    return "file-effect";
  }
  if (seen->video != 0u) {
    return "video-effect";
  }
  return NULL;
}

static int check_directory_control(const directory_observation *control, const char *expected)
{
  const char *failure = directory_refusal_failure(control);
  if (failure == NULL || strcmp(failure, expected) != 0) {
    printf("-- FAIL libretro-system-directory: control expected %s, got %s\n",
           expected, failure == NULL ? "pass" : failure);
    return 0;
  }
  return 1;
}

static int run_system_directory_refusal(const char *cartridge)
{
  directory_observation accepted = {0};
  directory_observation refused = {0};
  const char *failure;

  if (!observe_directory_load(cartridge, 0, &accepted) ||
      !observe_directory_load(cartridge, 1, &refused)) {
    return 1;
  }
  if (accepted.load_attempts != 1u || accepted.load_result != 1 || accepted.queries != 1u ||
      accepted.errors != 0u || accepted.cartridge_files == 0u || accepted.files <= accepted.cartridge_files ||
      accepted.frames == 0u) {
    printf("-- FAIL libretro-system-directory: accepted path load=%d queries=%u files=%u cartridge-files=%u "
           "frames=%u errors=%u\n", accepted.load_result, accepted.queries, accepted.files,
           accepted.cartridge_files, accepted.frames, accepted.errors);
    return 1;
  }
  failure = directory_refusal_failure(&refused);
  if (failure != NULL) {
    printf("-- FAIL libretro-system-directory: refusal %s (load=%d queries=%u files=%u video=%u "
           "errors=%u first-error=%s)\n", failure, refused.load_result, refused.queries,
           refused.files, refused.video, refused.errors, refused.first_error);
    return 1;
  }

  /* Change one field per stand-in so every predicate must reject on its own. */
  directory_observation skipped_load = refused;
  directory_observation skipped_query = refused;
  directory_observation false_success = refused;
  directory_observation file_call = refused;
  directory_observation frame = refused;
  skipped_load.load_attempts = 0u;
  skipped_query.queries = 0u;
  false_success.load_result = 1;
  directory_observation wrong_message = refused;
  (void)snprintf(wrong_message.first_error, sizeof wrong_message.first_error,
                 "ivs: retro_load_game refused: the frontend named no system directory or firmware");
  file_call.files = accepted.files;
  frame.video = accepted.video;
  if (!check_directory_control(&skipped_load, "load-attempt") ||
      !check_directory_control(&skipped_query, "directory-query") ||
      !check_directory_control(&false_success, "load-result") ||
      !check_directory_control(&wrong_message, "error-log") ||
      !check_directory_control(&file_call, "file-effect") ||
      !check_directory_control(&frame, "video-effect")) {
    return 1;
  }

  printf("-- libretro-system-directory result=pass load=%d queries=%u errors=%u files=%u video=%u "
         "accepted-files=%u accepted-frames=%u controls=6\n",
         refused.load_result, refused.queries, refused.errors, refused.files, refused.video,
         accepted.files, accepted.frames);
  return 0;
}

/* Judge the ordinary path with the authored EXEC present and then absent. */
static const char missing_exec_error[] =
  "ivs: retro_load_game refused: exec.bin is absent from the system directory";

typedef struct exec_observation {
  directory_observation load;
  file_watch cartridge;
  file_watch exec;
  file_watch grom;
  unsigned directory_replies;
} exec_observation;

static int observe_exec(const char *cartridge, const char *directory, const char *exec_path,
                        const char *grom_path, exec_observation *seen)
{
  int observed;
  seen->cartridge.path = cartridge;
  seen->exec.path = exec_path;
  seen->grom.path = grom_path;
  watched_files[0] = &seen->cartridge;
  watched_files[1] = &seen->exec;
  watched_files[2] = &seen->grom;
  expected_directory = directory;
  matching_directory_replies = 0u;
  observed = observe_directory_load(cartridge, 0, &seen->load);
  seen->directory_replies = matching_directory_replies;
  expected_directory = NULL;
  memset(watched_files, 0, sizeof watched_files);
  return observed;
}

static const char *missing_exec_failure(const exec_observation *seen)
{
  if (seen->load.load_attempts != 1u) {
    return "load-attempt";
  }
  if (seen->load.queries != 1u || seen->directory_replies != 1u) {
    return "directory-query";
  }
  if (seen->load.load_result != 0) {
    return "load-result";
  }
  if (seen->load.errors != 1u || strcmp(seen->load.first_error, missing_exec_error) != 0) {
    return "error-log";
  }
  if (seen->cartridge.bytes == 0u) {
    return "cartridge-read";
  }
  if (seen->exec.missing_stats == 0u || seen->exec.opens != 0u || seen->exec.bytes != 0u) {
    return "exec-lookup";
  }
  if (seen->grom.stats != 0u || seen->grom.opens != 0u || seen->grom.bytes != 0u) {
    return "grom-access";
  }
  if (seen->load.video != 0u || seen->load.frames != 0u) {
    return "video-effect";
  }
  return NULL;
}

static int expect_exec_failure(const exec_observation *seen, const char *expected)
{
  const char *failure = missing_exec_failure(seen);
  if (failure == NULL || strcmp(failure, expected) != 0) {
    printf("-- FAIL libretro-missing-exec: control expected %s, got %s\n",
           expected, failure == NULL ? "pass" : failure);
    return 0;
  }
  return 1;
}

static int run_missing_exec(const char *directory, const char *sibling, const char *cartridge)
{
  char exec_path[4096], grom_path[4096], sibling_exec[4096];
  exec_observation accepted = {0}, refused = {0}, misrouted = {0}, misplanted = {0};
  const char *failure;

  if (snprintf(exec_path, sizeof exec_path, "%s/exec.bin", directory) >= (int)sizeof exec_path ||
      snprintf(grom_path, sizeof grom_path, "%s/grom.bin", directory) >= (int)sizeof grom_path ||
      snprintf(sibling_exec, sizeof sibling_exec, "%s/exec.bin", sibling) >= (int)sizeof sibling_exec) {
    printf("-- FAIL libretro-missing-exec: fixture path too long\n");
    return 1;
  }
  system_dir_arg = directory;
  if (!observe_exec(cartridge, directory, exec_path, grom_path, &accepted) ||
      accepted.load.load_attempts != 1u || accepted.load.load_result != 1 ||
      accepted.load.queries != 1u || accepted.directory_replies != 1u || accepted.load.errors != 0u ||
      accepted.cartridge.bytes == 0u || accepted.exec.bytes != IVS_LIBRETRO_EXEC_BYTES ||
      accepted.load.frames == 0u) {
    printf("-- FAIL libretro-missing-exec: supported load or frame liveness\n");
    return 1;
  }

  /* Keep both frontend paths fixed. Moving the stub makes it available only at a sibling path. */
  if (rename(exec_path, sibling_exec) != 0 ||
      !observe_exec(cartridge, directory, exec_path, grom_path, &refused)) {
    printf("-- FAIL libretro-missing-exec: could not observe the absent variant\n");
    return 1;
  }
  failure = missing_exec_failure(&refused);
  if (failure != NULL) {
    printf("-- FAIL libretro-missing-exec: %s (load=%d queries=%u errors=%u first-error=%s)\n",
           failure, refused.load.load_result, refused.load.queries, refused.load.errors, refused.load.first_error);
    return 1;
  }

  system_dir_arg = sibling;
  if (!observe_exec(cartridge, directory, exec_path, grom_path, &misrouted) ||
      misrouted.load.load_result != 1 || !expect_exec_failure(&misrouted, "directory-query")) {
    return 1;
  }
  system_dir_arg = directory;
  if (!observe_exec(cartridge, directory, sibling_exec, grom_path, &misplanted) ||
      !expect_exec_failure(&misplanted, "exec-lookup")) {
    return 1;
  }

  exec_observation skipped_load = refused;
  exec_observation skipped_query = refused;
  exec_observation false_success = refused;
  exec_observation missing_log = refused;
  exec_observation wrong_log = refused;
  exec_observation skipped_lookup = refused;
  exec_observation grom_access = refused;
  exec_observation fabricated_video = refused;
  skipped_load.load.load_attempts = 0u;
  skipped_query.load.queries = 0u;
  false_success.load.load_result = 1;
  missing_log.load.errors = 0u;
  (void)snprintf(wrong_log.load.first_error, sizeof wrong_log.load.first_error, "%s!",
                 missing_exec_error);
  skipped_lookup.exec.missing_stats = 0u;
  grom_access.grom.stats = accepted.grom.stats;
  fabricated_video.load.video = accepted.load.video;

  if (!expect_exec_failure(&skipped_load, "load-attempt") ||
      !expect_exec_failure(&skipped_query, "directory-query") ||
      !expect_exec_failure(&false_success, "load-result") ||
      !expect_exec_failure(&missing_log, "error-log") ||
      !expect_exec_failure(&wrong_log, "error-log") ||
      !expect_exec_failure(&skipped_lookup, "exec-lookup") ||
      !expect_exec_failure(&grom_access, "grom-access") ||
      !expect_exec_failure(&fabricated_video, "video-effect")) {
    return 1;
  }

  printf("-- libretro-missing-exec result=pass load=%d queries=%u cart-bytes=%zu exec-absent=%u "
         "grom-accesses=%u errors=%u load-video=%u run-video=%u accepted-cart-bytes=%zu "
         "accepted-exec-bytes=%zu accepted-frames=%u controls=10\n",
         refused.load.load_result, refused.load.queries, refused.cartridge.bytes, refused.exec.missing_stats,
         refused.grom.stats + refused.grom.opens, refused.load.errors, refused.load.load_video,
         refused.load.video - refused.load.load_video, accepted.cartridge.bytes, accepted.exec.bytes,
         accepted.load.frames);
  return 0;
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
  int null_path_refusal = 0;
  int demo_null_lifecycle = 0;
  const char *demo_access_mode = NULL;
  int failures = 0;
  size_t i;

  if (argc == 5 && strcmp(argv[3], "--missing-exec") == 0) {
    return run_missing_exec(argv[1], argv[2], argv[4]);
  }
  if (argc == 5 && strcmp(argv[3], "--decline-system-directory") == 0) {
    system_dir_arg = argv[1];
    return run_system_directory_refusal(argv[4]);
  }
  if (argc < 3 || argc > 4) {
    printf("usage: ivs_libretro_refusals <system dir> <scratch dir> [--misplant|--demo-access-standin|--demo-access-stat|--demo-access-query|--null-path|--demo-null-lifecycle|--decline-system-directory <cartridge>|--missing-exec <cartridge>]\n");
    return 2;
  }
  if (argc == 4) {
    if (strcmp(argv[3], "--misplant") == 0) {
      misplant = 1;
    } else if (strcmp(argv[3], "--demo-access-standin") == 0) {
      demo_access_mode = "standin";
    } else if (strcmp(argv[3], "--demo-access-stat") == 0) {
      demo_access_mode = "stat";
    } else if (strcmp(argv[3], "--demo-access-query") == 0) {
      demo_access_mode = "query";
    } else if (strcmp(argv[3], "--null-path") == 0) {
      null_path_refusal = 1;
    } else if (strcmp(argv[3], "--demo-null-lifecycle") == 0) {
      demo_null_lifecycle = 1;
    } else {
      printf("usage: ivs_libretro_refusals <system dir> <scratch dir> [--misplant|--demo-access-standin|--demo-access-stat|--demo-access-query|--null-path|--demo-null-lifecycle|--decline-system-directory <cartridge>|--missing-exec <cartridge>]\n");
      return 2;
    }
  }
  sysdir = argv[1];
  scratch = argv[2];
  system_dir_arg = sysdir;

  if (demo_access_mode != NULL) {
    calls_total = 0u;
    calls_planted = 0u;
    system_directory_queries = 0u;
    planted_path = NULL;
    return run_demo_access(demo_access_mode, scratch);
  }
  if (null_path_refusal != 0) {
    return run_null_path_refusal();
  }
  if (demo_null_lifecycle != 0) {
    return run_demo_null_lifecycle();
  }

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
