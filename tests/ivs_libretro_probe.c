/* SPDX-License-Identifier: MIT */
/* The one-frame probe (plan 31-01, FE-01, W24): dlopen the build-only MODULE ivs_retro_libretro, resolve
 * the 25 names data/expected/libretro-symbols.ids pins, answer the frontend's six callbacks with counting
 * stubs, load the project's own content through the module's OWN entry points, and run exactly one frame.
 * It is NOT linked against ivs_core, and that is the point: everything it knows about the machine arrives
 * through the module's entries, which is what makes the one-frame case a statement about the ARTIFACT
 * rather than about the runner.
 *
 * The frontend it imitates is the distributable path of the scoping record (section 3.4), and nothing
 * more: its system directory holds `exec.bin` = the project's own boot stub and NO `grom.bin`, so the
 * module's zero-GROM substitution is the branch taken and its log line names the file. The six named
 * refusals, the per-case `intercepted` counts, the `.info` firmware declarations and a full fake frontend
 * are the content envelope's and land in Phase 32 (31-CONTEXT.md's appended boundary resolution).
 *
 * Usage: ivs_libretro_probe <module> <system dir> <cart path> [--refuse-format]
 *   --refuse-format answers SET_PIXEL_FORMAT with 0, the frontend that will not take XRGB8888: the module
 *   must refuse the format, name the refusal on the log channel it installed, and refuse the load.
 * Output: `-- libretro-load rc=<n> ms=<n>` (the load call's return and its elapsed milliseconds), then
 * `-- libretro-levels grom=<n|-> refuse=<n|->` (the levels the module handed this frontend), then
 * one line `-- libretro-frame frames=<n> audio=<n> api=<n> reload=<n> distinct=<n>`, plus one `LOG:` line per
 * log line the module wrote. Exit 0 only when api is 1, TWO video frames were delivered (one run each side of
 * a refused second load), that second load returned 0, and the run carried at least TWO DISTINCT pixel words -
 * a run that delivered nothing, a frame of nothing, or a refused load that silently killed the loaded game
 * cannot pass on a comparison of nothing. A missing argument or a module
 * that will not load is a finding (exit 1 with a `-- FAIL` line), never a skip.
 */
/* The load timer reads CLOCK_MONOTONIC, which is POSIX and not ISO C: under the project's -std=c17 the
 * declaration is hidden on glibc unless the feature-test macro is stated before the first include. Apple's
 * libc exposes it either way, which is why the host gate could not see this and the Ubuntu leg could. */
#define _POSIX_C_SOURCE 200809L

#include <dlfcn.h>
#include <stdarg.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#include "libretro/ivs_libretro.h"

/* What the probe observed, filled by the counting stubs below. */
typedef struct probe_counts {
  unsigned frames;      /* video_refresh calls */
  unsigned audio_frames; /* frames handed to audio_sample_batch, plus single samples */
  unsigned polls;       /* input_poll calls */
  const char *system_dir;
  int pixel_format;     /* the format the module asked for, 0 when it asked for none */
  int log_lines;        /* lines the module wrote on the log channel */
  int named_grom;       /* 1 when a log line named grom.bin */
  int grom_level;       /* the level the grom.bin substitution arrived at, -1 when no such line */
  int refuse_level;     /* the level of the first line that is not the grom line, -1 when none */
  unsigned distinct;    /* distinct 32-bit pixel words over every delivered frame (capped) */
  unsigned null_frames; /* video_refresh calls that handed a NULL pixel pointer */
} probe_counts;

/* How many distinct pixel words the probe will remember. Two is the number the verdict needs (one word is a
 * frame of nothing); the cap keeps the comparison bounded and the count is a lower bound beyond it. */
#define PROBE_DISTINCT_MAX 64u
static uint32_t seen_words[PROBE_DISTINCT_MAX];
static unsigned seen_n;

static probe_counts counts;

/* 1 when this frontend refuses SET_PIXEL_FORMAT, which is the WR-03 limb: a refusal the module logs before
 * it installs the log writer can never reach the frontend, and this is the only way to see the difference. */
static int refuse_format;

/* The six callbacks a frontend installs. Each counts what reached it, so "the module delivered nothing"
 * is a number and not an impression. */
static void on_video(const void *data, unsigned width, unsigned height, size_t pitch)
{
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

static int16_t on_state(unsigned port, unsigned device, unsigned index, unsigned id)
{
  (void)port;
  (void)device;
  (void)index;
  (void)id;
  return 0;
}

static void on_log(int level, const char *fmt, ...)
{
  char line[512];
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

/* The environment channel, answered the way a frontend answers it: exactly the four commands the module
 * issues, and 0 for everything else. */
static int on_environment(unsigned cmd, void *data)
{
  switch (cmd) {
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

int main(int argc, char **argv)
{
  const char *module;
  const char *system_dir;
  const char *cart;
  void *handle;
  probe_api api;
  ivs_retro_game_info game;
  unsigned version;
  int reload;
  int load_rc;
  long long load_t0;

  if (argc != 4 && argc != 5) {
    printf("usage: ivs_libretro_probe <module> <system dir> <cart path> [--refuse-format]\n");
    return 1;
  }
  if (argc == 5) {
    if (strcmp(argv[4], "--refuse-format") != 0) {
      printf("usage: ivs_libretro_probe <module> <system dir> <cart path> [--refuse-format]\n");
      return 1;
    }
    refuse_format = 1;
  }
  module = argv[1];
  system_dir = argv[2];
  cart = argv[3];
  memset(&counts, 0, sizeof counts);
  counts.grom_level = -1;
  counts.refuse_level = -1;
  memset(&api, 0, sizeof api);
  memset(&game, 0, sizeof game);
  counts.system_dir = system_dir;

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
  api.init();
  api.set_environment(on_environment);
  api.set_video_refresh(on_video);
  api.set_audio_sample(on_audio);
  api.set_audio_sample_batch(on_audio_batch);
  api.set_input_poll(on_poll);
  api.set_input_state(on_state);
  api.set_controller_port_device(0u, IVS_RETRO_DEVICE_JOYPAD);

  load_t0 = now_ms();
  game.path = cart;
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
