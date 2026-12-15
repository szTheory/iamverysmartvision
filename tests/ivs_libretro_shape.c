/* SPDX-License-Identifier: MIT */
/* The ABI shape probe (plan 31-01, FE-01, W24, T-31-02): print the size of every struct a frontend fills,
 * the offset of every field it reads and the value of every constant whose number is part of the
 * interface - all of them from host/libretro/ivs_libretro.h, which is the ONLY source of these numbers.
 *
 * This file is the liveness guard of the shape pin and it is why the pin cannot compare a file to itself:
 * it reads the HEADER and computes nothing from data/expected/libretro-abi-shape.ids. tools/check/
 * libretro-shape.sh compares its rows against the committed file in both directions, so a reordered field
 * or a changed size moves a number and fails by name. It links ivs_warnings and ivs_san and NOT ivs_core:
 * a layout is a property of the declaration, and linking the core would say nothing extra.
 *
 * Output: one row per pinned quantity, `<kind> <name> <value>` where kind is `size`, `offset` or `enum`,
 * then one trailer line `-- libretro-shape rows=<n> pointer=<n>`. The pointer width is printed because a
 * 32-bit host would silently shift every offset: the check refuses it by name instead of comparing.
 * Usage: ivs_libretro_shape
 */
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>

#include "libretro/ivs_libretro.h"

/* The number of rows this file prints; the trailer's own count is checked against the printfs below by
 * the check script's both-directions comparison, so a row added here without a row in the committed file
 * is `(no shape row)` rather than a silent widening of the pin. */
static unsigned rows;

static void row_size(const char *name, size_t bytes)
{
  printf("size %s %llu\n", name, (unsigned long long)bytes);
  rows++;
}

static void row_offset(const char *name, size_t offset)
{
  printf("offset %s %llu\n", name, (unsigned long long)offset);
  rows++;
}

static void row_enum(const char *name, unsigned long long value)
{
  printf("enum %s %llu\n", name, value);
  rows++;
}

int main(void)
{
  rows = 0u;

  /* The four struct sizes, LARGEST FIRST. The order is not cosmetic: the two structs a frontend fills most
   * often (system_info and game_info) are both 32 bytes, so with a natural order the pin's first two rows
   * would carry the SAME value and swapping them would be a no-op - a stand-in that could not fail. Largest
   * first makes the first two rows differ, so a swapped pair is a value change the comparison must catch. */
  row_size("ivs_retro_system_av_info", sizeof(ivs_retro_system_av_info));
  row_size("ivs_retro_system_info", sizeof(ivs_retro_system_info));
  row_size("ivs_retro_game_info", sizeof(ivs_retro_game_info));
  row_size("ivs_retro_game_geometry", sizeof(ivs_retro_game_geometry));

  /* The 19 field offsets a frontend reads. */
  row_offset("ivs_retro_system_info.library_name", offsetof(ivs_retro_system_info, library_name));
  row_offset("ivs_retro_system_info.library_version", offsetof(ivs_retro_system_info, library_version));
  row_offset("ivs_retro_system_info.valid_extensions", offsetof(ivs_retro_system_info, valid_extensions));
  row_offset("ivs_retro_system_info.need_fullpath", offsetof(ivs_retro_system_info, need_fullpath));
  row_offset("ivs_retro_system_info.block_extract", offsetof(ivs_retro_system_info, block_extract));
  row_offset("ivs_retro_game_info.path", offsetof(ivs_retro_game_info, path));
  row_offset("ivs_retro_game_info.data", offsetof(ivs_retro_game_info, data));
  row_offset("ivs_retro_game_info.size", offsetof(ivs_retro_game_info, size));
  row_offset("ivs_retro_game_info.meta", offsetof(ivs_retro_game_info, meta));
  row_offset("ivs_retro_system_av_info.geometry", offsetof(ivs_retro_system_av_info, geometry));
  row_offset("ivs_retro_system_av_info.timing", offsetof(ivs_retro_system_av_info, timing));
  row_offset("ivs_retro_game_geometry.base_width", offsetof(ivs_retro_game_geometry, base_width));
  row_offset("ivs_retro_game_geometry.base_height", offsetof(ivs_retro_game_geometry, base_height));
  row_offset("ivs_retro_game_geometry.max_width", offsetof(ivs_retro_game_geometry, max_width));
  row_offset("ivs_retro_game_geometry.max_height", offsetof(ivs_retro_game_geometry, max_height));
  row_offset("ivs_retro_game_geometry.aspect_ratio", offsetof(ivs_retro_game_geometry, aspect_ratio));
  row_offset("ivs_retro_system_timing.fps", offsetof(ivs_retro_system_timing, fps));
  row_offset("ivs_retro_system_timing.sample_rate", offsetof(ivs_retro_system_timing, sample_rate));
  row_offset("ivs_retro_log_callback.log", offsetof(ivs_retro_log_callback, log));

  /* The api version. */
  row_enum("IVS_RETRO_API_VERSION", (unsigned long long)IVS_RETRO_API_VERSION);

  /* The pixel formats. */
  row_enum("IVS_RETRO_PIXEL_FORMAT_0RGB1555", (unsigned long long)IVS_RETRO_PIXEL_FORMAT_0RGB1555);
  row_enum("IVS_RETRO_PIXEL_FORMAT_XRGB8888", (unsigned long long)IVS_RETRO_PIXEL_FORMAT_XRGB8888);
  row_enum("IVS_RETRO_PIXEL_FORMAT_RGB565", (unsigned long long)IVS_RETRO_PIXEL_FORMAT_RGB565);

  /* The device classes. */
  row_enum("IVS_RETRO_DEVICE_NONE", (unsigned long long)IVS_RETRO_DEVICE_NONE);
  row_enum("IVS_RETRO_DEVICE_JOYPAD", (unsigned long long)IVS_RETRO_DEVICE_JOYPAD);
  row_enum("IVS_RETRO_DEVICE_ANALOG", (unsigned long long)IVS_RETRO_DEVICE_ANALOG);

  /* The sixteen joypad button ids. */
  row_enum("IVS_RETRO_DEVICE_ID_JOYPAD_B", (unsigned long long)IVS_RETRO_DEVICE_ID_JOYPAD_B);
  row_enum("IVS_RETRO_DEVICE_ID_JOYPAD_Y", (unsigned long long)IVS_RETRO_DEVICE_ID_JOYPAD_Y);
  row_enum("IVS_RETRO_DEVICE_ID_JOYPAD_SELECT", (unsigned long long)IVS_RETRO_DEVICE_ID_JOYPAD_SELECT);
  row_enum("IVS_RETRO_DEVICE_ID_JOYPAD_START", (unsigned long long)IVS_RETRO_DEVICE_ID_JOYPAD_START);
  row_enum("IVS_RETRO_DEVICE_ID_JOYPAD_UP", (unsigned long long)IVS_RETRO_DEVICE_ID_JOYPAD_UP);
  row_enum("IVS_RETRO_DEVICE_ID_JOYPAD_DOWN", (unsigned long long)IVS_RETRO_DEVICE_ID_JOYPAD_DOWN);
  row_enum("IVS_RETRO_DEVICE_ID_JOYPAD_LEFT", (unsigned long long)IVS_RETRO_DEVICE_ID_JOYPAD_LEFT);
  row_enum("IVS_RETRO_DEVICE_ID_JOYPAD_RIGHT", (unsigned long long)IVS_RETRO_DEVICE_ID_JOYPAD_RIGHT);
  row_enum("IVS_RETRO_DEVICE_ID_JOYPAD_A", (unsigned long long)IVS_RETRO_DEVICE_ID_JOYPAD_A);
  row_enum("IVS_RETRO_DEVICE_ID_JOYPAD_X", (unsigned long long)IVS_RETRO_DEVICE_ID_JOYPAD_X);
  row_enum("IVS_RETRO_DEVICE_ID_JOYPAD_L", (unsigned long long)IVS_RETRO_DEVICE_ID_JOYPAD_L);
  row_enum("IVS_RETRO_DEVICE_ID_JOYPAD_R", (unsigned long long)IVS_RETRO_DEVICE_ID_JOYPAD_R);
  row_enum("IVS_RETRO_DEVICE_ID_JOYPAD_L2", (unsigned long long)IVS_RETRO_DEVICE_ID_JOYPAD_L2);
  row_enum("IVS_RETRO_DEVICE_ID_JOYPAD_R2", (unsigned long long)IVS_RETRO_DEVICE_ID_JOYPAD_R2);
  row_enum("IVS_RETRO_DEVICE_ID_JOYPAD_L3", (unsigned long long)IVS_RETRO_DEVICE_ID_JOYPAD_L3);
  row_enum("IVS_RETRO_DEVICE_ID_JOYPAD_R3", (unsigned long long)IVS_RETRO_DEVICE_ID_JOYPAD_R3);

  /* The region vocabulary. */
  row_enum("IVS_RETRO_REGION_NTSC", (unsigned long long)IVS_RETRO_REGION_NTSC);
  row_enum("IVS_RETRO_REGION_PAL", (unsigned long long)IVS_RETRO_REGION_PAL);

  /* The four memory ids. */
  row_enum("IVS_RETRO_MEMORY_SAVE_RAM", (unsigned long long)IVS_RETRO_MEMORY_SAVE_RAM);
  row_enum("IVS_RETRO_MEMORY_RTC", (unsigned long long)IVS_RETRO_MEMORY_RTC);
  row_enum("IVS_RETRO_MEMORY_SYSTEM_RAM", (unsigned long long)IVS_RETRO_MEMORY_SYSTEM_RAM);
  row_enum("IVS_RETRO_MEMORY_VIDEO_RAM", (unsigned long long)IVS_RETRO_MEMORY_VIDEO_RAM);

  /* The nine environment commands the module issues: five pinned here, SET_INPUT_DESCRIPTORS and the three
   * core-option commands appended below in the pin's order. */
  row_enum("IVS_RETRO_ENVIRONMENT_GET_CAN_DUPE", (unsigned long long)IVS_RETRO_ENVIRONMENT_GET_CAN_DUPE);
  row_enum("IVS_RETRO_ENVIRONMENT_GET_SYSTEM_DIRECTORY",
           (unsigned long long)IVS_RETRO_ENVIRONMENT_GET_SYSTEM_DIRECTORY);
  row_enum("IVS_RETRO_ENVIRONMENT_SET_PIXEL_FORMAT", (unsigned long long)IVS_RETRO_ENVIRONMENT_SET_PIXEL_FORMAT);
  row_enum("IVS_RETRO_ENVIRONMENT_GET_LOG_INTERFACE", (unsigned long long)IVS_RETRO_ENVIRONMENT_GET_LOG_INTERFACE);
  row_enum("IVS_RETRO_ENVIRONMENT_SET_SUPPORT_NO_GAME",
           (unsigned long long)IVS_RETRO_ENVIRONMENT_SET_SUPPORT_NO_GAME);

  /* The analog selectors the disc predicate reads. */
  row_enum("IVS_RETRO_DEVICE_ID_ANALOG_X", (unsigned long long)IVS_RETRO_DEVICE_ID_ANALOG_X);
  row_enum("IVS_RETRO_DEVICE_ID_ANALOG_Y", (unsigned long long)IVS_RETRO_DEVICE_ID_ANALOG_Y);
  row_enum("IVS_RETRO_DEVICE_INDEX_ANALOG_LEFT", (unsigned long long)IVS_RETRO_DEVICE_INDEX_ANALOG_LEFT);

  /* The two log levels the module writes. */
  row_enum("IVS_RETRO_LOG_WARN", (unsigned long long)IVS_RETRO_LOG_WARN);
  row_enum("IVS_RETRO_LOG_ERROR", (unsigned long long)IVS_RETRO_LOG_ERROR);

  /* The input descriptor struct and its environment command (plan 65-03, DESC-03), appended in the pin's order. */
  row_size("ivs_retro_input_descriptor", sizeof(ivs_retro_input_descriptor));
  row_offset("ivs_retro_input_descriptor.port", offsetof(ivs_retro_input_descriptor, port));
  row_offset("ivs_retro_input_descriptor.device", offsetof(ivs_retro_input_descriptor, device));
  row_offset("ivs_retro_input_descriptor.index", offsetof(ivs_retro_input_descriptor, index));
  row_offset("ivs_retro_input_descriptor.id", offsetof(ivs_retro_input_descriptor, id));
  row_offset("ivs_retro_input_descriptor.description", offsetof(ivs_retro_input_descriptor, description));
  row_enum("IVS_RETRO_ENVIRONMENT_SET_INPUT_DESCRIPTORS",
           (unsigned long long)IVS_RETRO_ENVIRONMENT_SET_INPUT_DESCRIPTORS);

  /* The core-option struct and its three environment commands (D-122), appended in the pin's order. */
  row_size("ivs_retro_variable", sizeof(ivs_retro_variable));
  row_offset("ivs_retro_variable.key", offsetof(ivs_retro_variable, key));
  row_offset("ivs_retro_variable.value", offsetof(ivs_retro_variable, value));
  row_enum("IVS_RETRO_ENVIRONMENT_GET_VARIABLE", (unsigned long long)IVS_RETRO_ENVIRONMENT_GET_VARIABLE);
  row_enum("IVS_RETRO_ENVIRONMENT_SET_VARIABLES", (unsigned long long)IVS_RETRO_ENVIRONMENT_SET_VARIABLES);
  row_enum("IVS_RETRO_ENVIRONMENT_GET_VARIABLE_UPDATE",
           (unsigned long long)IVS_RETRO_ENVIRONMENT_GET_VARIABLE_UPDATE);

  printf("-- libretro-shape rows=%u pointer=%llu\n", rows, (unsigned long long)sizeof(void *));
  return 0;
}
