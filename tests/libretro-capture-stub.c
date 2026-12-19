/* SPDX-License-Identifier: MIT */
/* The capture gate's stub module (plan 95-02, CAP-02, D-95-07): a project-authored libretro-shaped
 * surface that LOADS and DELIVERS NOTHING. It is the exact stand-in for the "count the callbacks
 * instead of reading the bytes" loophole: a frontend can resolve all 25 entry points, call init,
 * load, run and unload, and receive no video frame and no audio sample at all.
 *
 * The capture helper refuses it BEFORE it is run, by the sentinel this file's `library_name` answers:
 * `ivs-capture-stub`. The sentinel is a distinctive committed string, so the helper's byte scan
 * (tools/check/capture-selftest.sh --module-is-stub) finds it in this module and not in the real
 * module; a file without it is reported as `module=real`.
 *
 * WHAT THIS FILE IS NOT. It is not a second adapter and it links no core: it includes only
 * host/libretro/ivs_libretro.h for the ABI types and the 25 names, and every function below is a
 * no-op or a constant answer. It is built as a MODULE with the SAME generated export list the real
 * module uses (data/expected/libretro-symbols.ids), so its exported set is exactly the pin's 25 names
 * and -fvisibility=hidden cannot hide one of them.
 *
 * The A/V answers are deliberately finite: geometry is zeroed and the timing is 60 fps at 48 kHz, so
 * a frontend that sizes a buffer from this module never divides by zero or asks for an unbounded
 * block. The stub never installs a callback it was given, so nothing can reach a frontend through it. */
#include <stddef.h>
#include <stdint.h>

#include "libretro/ivs_libretro.h"

/* The six setters: the frontend's callbacks are accepted and dropped, so no callback can fire. */
IVS_API void retro_set_environment(ivs_retro_environment_t cb) { (void)cb; }

IVS_API void retro_set_video_refresh(ivs_retro_video_refresh_t cb) { (void)cb; }

IVS_API void retro_set_audio_sample(ivs_retro_audio_sample_t cb) { (void)cb; }

IVS_API void retro_set_audio_sample_batch(ivs_retro_audio_sample_batch_t cb) { (void)cb; }

IVS_API void retro_set_input_poll(ivs_retro_input_poll_t cb) { (void)cb; }

IVS_API void retro_set_input_state(ivs_retro_input_state_t cb) { (void)cb; }

/* No state is created or released. */
IVS_API void retro_init(void) {}

IVS_API void retro_deinit(void) {}

/* The api version the 25-name surface answers. */
IVS_API unsigned retro_api_version(void) { return IVS_RETRO_API_VERSION; }

/* The sentinel the capture helper reads: library_name is exactly `ivs-capture-stub`. The version is
 * `0` and no extension is claimed, because this module is never a content route. */
IVS_API void retro_get_system_info(ivs_retro_system_info *info)
{
  if (info == NULL) {
    return;
  }
  info->library_name = "ivs-capture-stub";
  info->library_version = "0";
  info->valid_extensions = NULL;
  info->need_fullpath = 0;
  info->block_extract = 0;
}

/* Zeroed geometry and finite timing: a frontend sizing an audio buffer from this module gets 60 fps at
 * 48 kHz, never a zero rate it would divide by. */
IVS_API void retro_get_system_av_info(ivs_retro_system_av_info *av)
{
  if (av == NULL) {
    return;
  }
  av->geometry.base_width = 0u;
  av->geometry.base_height = 0u;
  av->geometry.max_width = 0u;
  av->geometry.max_height = 0u;
  av->geometry.aspect_ratio = 0.0f;
  av->timing.fps = 60.0;
  av->timing.sample_rate = 48000.0;
}

/* Device, reset, run and cheat calls are no-ops: a run delivers nothing because nothing is stored. */
IVS_API void retro_set_controller_port_device(unsigned port, unsigned device)
{
  (void)port;
  (void)device;
}

IVS_API void retro_reset(void) {}

IVS_API void retro_run(void) {}

/* No snapshot: a size of 0 is the interface's "no state" answer and no buffer is ever read or written. */
IVS_API size_t retro_serialize_size(void) { return 0u; }

IVS_API int retro_serialize(void *data, size_t size)
{
  (void)data;
  (void)size;
  return 0;
}

IVS_API int retro_unserialize(const void *data, size_t size)
{
  (void)data;
  (void)size;
  return 0;
}

IVS_API void retro_cheat_reset(void) {}

IVS_API void retro_cheat_set(unsigned index, unsigned char enabled, const char *code)
{
  (void)index;
  (void)enabled;
  (void)code;
}

/* Loading succeeds so the frontend keeps the module loaded and runs it: that run is the zero-capture
 * path the gate refuses. Nothing is read from the path. */
IVS_API int retro_load_game(const ivs_retro_game_info *game)
{
  (void)game;
  return 1;
}

IVS_API int retro_load_game_special(unsigned game_type, const ivs_retro_game_info *info, size_t num_info)
{
  (void)game_type;
  (void)info;
  (void)num_info;
  return 0;
}

IVS_API void retro_unload_game(void) {}

IVS_API unsigned retro_get_region(void) { return IVS_RETRO_REGION_NTSC; }

IVS_API void *retro_get_memory_data(unsigned id)
{
  (void)id;
  return NULL;
}

IVS_API size_t retro_get_memory_size(unsigned id)
{
  (void)id;
  return 0u;
}
