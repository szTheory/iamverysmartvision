/* SPDX-License-Identifier: MIT */
/* The conforming core's declaration (plan 31-01, FE-01, W24, R17, I17, D-48): the 25 retro_* entry
 * points a frontend resolves by name from the build-only module ivs_retro_libretro, the six structs it
 * fills, and every constant whose VALUE is part of the interface.
 *
 * PROJECT-AUTHORED and LIBRETRO-SHAPED, NEVER COMPATIBLE. Nothing was vendored: no upstream header, no
 * prose and no constant table (D-48; rights row `libretro-abi`, disposition cleared, taken: nothing).
 * Do not read this header as an offer of compatibility with any frontend.
 *
 * WHAT IS THE ABI, AND WHAT IS NOT. A frontend resolves the entry points BY NAME with `dlsym` and fills
 * the structs from ITS OWN header, so exactly two things are the interface:
 *   - the ENTRY-POINT NAMES: data/expected/libretro-symbols.ids, made true by the linker (the export
 *     list is generated from that file) and checked against the built artifact in both directions;
 *   - the LAYOUT of the structs below and the VALUES of the constants below:
 *     data/expected/libretro-abi-shape.ids, made true by tests/ivs_libretro_shape.c printing these
 *     numbers and by tools/check/libretro-shape.sh comparing them in both directions.
 * A names-only pin is NOT an ABI conformance check, and neither pin claims compatibility with any
 * frontend: they are statements about this tree's own object.
 * Everything else is this project's. The struct TAGS are project names (ivs_retro_*), the members are
 * spelled as this project spells them, and every constant is a #define this project states with its own
 * one-line reason. There is no enum and no transcribed table: a constant exists because the number has
 * to be the one a frontend's own header supplies, and its reason line says which input or command it is
 * for. Booleans in a struct are `unsigned char` (one byte in every C ABI this project builds for) and
 * booleans returned from an entry point are `int` (0 or 1): this project keeps no `bool` in a public
 * header, and the shape pin proves the layout is unchanged by pinning the offsets that follow them.
 *
 * Standard headers only. */
#ifndef IVS_LIBRETRO_IVS_LIBRETRO_H
#define IVS_LIBRETRO_IVS_LIBRETRO_H

#include <stddef.h>
#include <stdint.h>

/* IVS_API is empty unless the target defines it: host/CMakeLists.txt defines it for the MODULE alone as
 * default visibility, because every project target carries -fvisibility=hidden. The guard is here so this
 * header compiles ON ITS OWN - the one-frame probe includes it and links no core, which is the point of
 * that case. */
#ifndef IVS_API
#define IVS_API
#endif

#ifdef __cplusplus
extern "C" {
#endif

/* ---- The api version ---------------------------------------------------------------- */

/* The version retro_api_version answers: 1. A frontend compares it with its own api-version constant
 * and refuses a core that disagrees, so the number belongs to the interface; this project answers 1
 * because the entry-point set this header declares is the one that version names. */
#define IVS_RETRO_API_VERSION 1u

/* ---- Pixel formats the environment command may name --------------------------------- */

/* The three pixel-format values a frontend can name. This project ANSWERS only XRGB8888 and refuses the
 * other two by name, but all three are pinned so the numbering is a stated fact of the interface rather
 * than an assumption about the two it never uses. */
#define IVS_RETRO_PIXEL_FORMAT_0RGB1555 0 /* the packed 15-bit form: named by a frontend, never accepted */
#define IVS_RETRO_PIXEL_FORMAT_XRGB8888 1 /* 0x00RRGGBB, one 32-bit word per pixel: the ONE form accepted */
#define IVS_RETRO_PIXEL_FORMAT_RGB565 2   /* the packed 16-bit form: named by a frontend, never accepted */

/* ---- Input devices ------------------------------------------------------------------ */

/* The three device classes this module names on a controller port. NONE is the unplugged state; JOYPAD is the
 * button class and the default; ANALOG names a controller with stick axes. The 16 disc directions are read from
 * the left axis pair under JOYPAD and ANALOG alike (D-122), because a disc direction is an angle and a button
 * set cannot express sixteen of them. retro_set_controller_port_device
 * accepts all three per port and refuses every other id by name. The three values are pinned in
 * data/expected/libretro-abi-shape.ids with every other interface constant. */
#define IVS_RETRO_DEVICE_NONE 0   /* no device on the port: the port's word stays 0 */
#define IVS_RETRO_DEVICE_JOYPAD 1 /* the button class: every keypad and side binding is read here */
#define IVS_RETRO_DEVICE_ANALOG 5 /* the axis class: its left pair carries the disc, as it does under JOYPAD */

/* The two analog-axis selectors. The 16 disc directions are read from the left analog axes, because a
 * disc direction is an angle and a button set cannot express sixteen of them. */
#define IVS_RETRO_DEVICE_ID_ANALOG_X 0 /* the horizontal axis of the analog device, read as a signed value */
#define IVS_RETRO_DEVICE_ID_ANALOG_Y 1 /* the vertical axis of the analog device, read as a signed value */
#define IVS_RETRO_DEVICE_INDEX_ANALOG_LEFT 0 /* the axis pair the disc is read from (the left stick) */

/* ---- Joypad button ids -------------------------------------------------------------- */

/* The sixteen button ids of the joypad class, in the order the interface numbers them. Each reason names
 * the Intellivision control it carries in data/expected/libretro-input.ids; the mapping is this
 * project's choice and it is pinned there, not here. Under the default scheme DOWN is the one id no control
 * uses: the three side buttons take UP, LEFT and RIGHT, and the twelve keypad keys take the remaining twelve.
 * The D-pad-first scheme (D-122) replaces that assignment and reads DOWN as a disc direction. */
#define IVS_RETRO_DEVICE_ID_JOYPAD_B 0      /* keypad 1 */
#define IVS_RETRO_DEVICE_ID_JOYPAD_Y 1      /* keypad 2 */
#define IVS_RETRO_DEVICE_ID_JOYPAD_SELECT 2 /* keypad CLEAR */
#define IVS_RETRO_DEVICE_ID_JOYPAD_START 3  /* keypad ENTER */
#define IVS_RETRO_DEVICE_ID_JOYPAD_UP 4     /* side button TOP */
#define IVS_RETRO_DEVICE_ID_JOYPAD_DOWN 5   /* no control by default; disc S under D-pad-first */
#define IVS_RETRO_DEVICE_ID_JOYPAD_LEFT 6   /* side button LOWER LEFT */
#define IVS_RETRO_DEVICE_ID_JOYPAD_RIGHT 7  /* side button LOWER RIGHT */
#define IVS_RETRO_DEVICE_ID_JOYPAD_A 8      /* keypad 3 */
#define IVS_RETRO_DEVICE_ID_JOYPAD_X 9      /* keypad 4 */
#define IVS_RETRO_DEVICE_ID_JOYPAD_L 10     /* keypad 5 */
#define IVS_RETRO_DEVICE_ID_JOYPAD_R 11     /* keypad 6 */
#define IVS_RETRO_DEVICE_ID_JOYPAD_L2 12    /* keypad 7 */
#define IVS_RETRO_DEVICE_ID_JOYPAD_R2 13    /* keypad 8 */
#define IVS_RETRO_DEVICE_ID_JOYPAD_L3 14    /* keypad 9 */
#define IVS_RETRO_DEVICE_ID_JOYPAD_R3 15    /* keypad 0 */

/* ---- Region ------------------------------------------------------------------------- */

/* The region values retro_get_region answers. This project answers NTSC because the one registered
 * profile is the NTSC family; PAL is pinned so the vocabulary is a pair and a value outside it would be
 * a finding rather than a silently accepted number. */
#define IVS_RETRO_REGION_NTSC 0 /* the registered profile's family: the value retro_get_region answers */
#define IVS_RETRO_REGION_PAL 1  /* the other region of the interface's vocabulary: never answered here */

/* ---- Memory ids --------------------------------------------------------------------- */

/* The four memory ids a frontend may ask retro_get_memory_data/size about. This module answers NULL/0
 * for every one of them and that is its FINAL behaviour, not a stub: the core owns its memory, the
 * project installs no battery and the four regions are not exposed. The ids are pinned so the refusal is
 * a recognised answer for each region rather than one silent NULL for every number. */
#define IVS_RETRO_MEMORY_SAVE_RAM 0   /* battery-backed save memory: none exists (D-12) */
#define IVS_RETRO_MEMORY_RTC 1        /* real-time clock memory: the core has no clock */
#define IVS_RETRO_MEMORY_SYSTEM_RAM 2 /* the machine's work RAM: owned by the core, never aliased */
#define IVS_RETRO_MEMORY_VIDEO_RAM 3  /* the display RAM: owned by the core, never aliased */

/* ---- Environment commands the adapter answers ---------------------------------------- */

/* The NINE environment commands this module issues. Every other command returns 0, which is a
 * frontend's normal "not supported" answer and not a refusal. The numbers belong to the interface: a
 * frontend passes them to the callback it installed through retro_set_environment. */
#define IVS_RETRO_ENVIRONMENT_GET_CAN_DUPE 3       /* answered true: retro_run may pass NULL for a repeated frame */
#define IVS_RETRO_ENVIRONMENT_GET_SYSTEM_DIRECTORY 9 /* answered with the frontend's own directory, never a default */
#define IVS_RETRO_ENVIRONMENT_SET_PIXEL_FORMAT 10  /* answered true for XRGB8888 alone; 0RGB1555 and RGB565 are refused */
#define IVS_RETRO_ENVIRONMENT_SET_INPUT_DESCRIPTORS 11 /* answered with one descriptor per mapped row, before init */
#define IVS_RETRO_ENVIRONMENT_GET_VARIABLE 15        /* asks the frontend for the value of one core option */
#define IVS_RETRO_ENVIRONMENT_SET_VARIABLES 16       /* declares the core options and their value lists */
#define IVS_RETRO_ENVIRONMENT_GET_VARIABLE_UPDATE 17 /* asks whether an option changed since the last read */
#define IVS_RETRO_ENVIRONMENT_SET_SUPPORT_NO_GAME 18 /* advertised true: exact NULL requests launch the project demo */
#define IVS_RETRO_ENVIRONMENT_GET_LOG_INTERFACE 27 /* answered with this module's log writer, so a substitution is named */

/* ---- Log levels --------------------------------------------------------------------- */

/* The log levels this module writes, stated as positions in the interface's own four-value enum so a
 * frontend that filters on the level behaves: DEBUG = 0, INFO = 1, WARN = 2, ERROR = 3. INFO names the one
 * informational line (a saved ivs_dpad_first=disabled is noticed by name), WARN names the zero-GROM
 * substitution and a refused option, and ERROR names a refused call; DEBUG is never written. Phase 31's
 * code review (CR-02) found the two lower constants one above their positions (3 and 4), which printed the
 * substitution at ERROR severity and put every refusal outside the enum, where a level-filtering frontend
 * drops it. The numbering is committed a second time in data/expected/libretro-log-levels.ids, which
 * runner-process compares against the level this module actually hands the frontend, so a wrong value here
 * is refused by a case and not only by this comment. */
#define IVS_RETRO_LOG_INFO 1  /* the one informational line: a saved option the user should know about */
#define IVS_RETRO_LOG_WARN 2  /* something replaced that the user must see: an absent grom.bin, a refused option */
#define IVS_RETRO_LOG_ERROR 3 /* a refused call, named once per occurrence */

/* ---- The callbacks a frontend installs ---------------------------------------------- */

/* The environment callback: `cmd` is one of the IVS_RETRO_ENVIRONMENT_* values, `data` its argument.
 * Returns 1 when the command was handled and 0 otherwise. */
typedef int (*ivs_retro_environment_t)(unsigned cmd, void *data);

/* One completed frame: XRGB8888 words at `data`, `width` by `height`, `pitch` bytes per row. `data` is
 * NULL for a frame the frontend already has (dupe), which this module only does when asked. */
typedef void (*ivs_retro_video_refresh_t)(const void *data, unsigned width, unsigned height, size_t pitch);

/* One stereo sample. */
typedef void (*ivs_retro_audio_sample_t)(int16_t left, int16_t right);

/* A block of interleaved stereo frames; returns the frames consumed. */
typedef size_t (*ivs_retro_audio_sample_batch_t)(const int16_t *data, size_t frames);

/* Called once per retro_run, before the frame's input is read. */
typedef void (*ivs_retro_input_poll_t)(void);

/* The state of one input on one port: `device` is IVS_RETRO_DEVICE_*, `index` an axis pair for the
 * analog device, `id` a button id or an axis id. */
typedef int16_t (*ivs_retro_input_state_t)(unsigned port, unsigned device, unsigned index, unsigned id);

/* The log writer the frontend installs; `level` is one of IVS_RETRO_LOG_*. */
typedef void (*ivs_retro_log_printf_t)(int level, const char *fmt, ...);

/* ---- The structs a frontend fills from its own header -------------------------------- */

/* What the frontend reads to describe the core. The two flags are one byte each: a frontend's own header
 * spells them as its boolean type, and the offsets pinned in data/expected/libretro-abi-shape.ids (25 for
 * block_extract, 32 for the size) are what proves the layout. */
typedef struct ivs_retro_system_info {
  const char *library_name;
  const char *library_version;
  const char *valid_extensions;
  unsigned char need_fullpath;  /* 1: the frontend hands a path and this module opens it */
  unsigned char block_extract;  /* 0: nothing is extracted */
} ivs_retro_system_info;

/* The content the frontend names. Only `path` is read: this module opens the path itself, because
 * need_fullpath is 1 and because the core takes bytes, not a file. `data` and `size` are never read. */
typedef struct ivs_retro_game_info {
  const char *path;
  const void *data;
  size_t size;
  const char *meta;
} ivs_retro_game_info;

/* A frame slot's geometry. `aspect_ratio` is the interface's four-byte real, so the size is 20 and the
 * following struct starts at 20: the shape pin states both numbers. */
typedef struct ivs_retro_game_geometry {
  unsigned base_width;
  unsigned base_height;
  unsigned max_width;
  unsigned max_height;
  float aspect_ratio;
} ivs_retro_game_geometry;

/* The frame rate and the audio rate. Both are eight-byte reals: 0 and 8 are the pinned offsets. */
typedef struct ivs_retro_system_timing {
  double fps;
  double sample_rate;
} ivs_retro_system_timing;

/* Everything a frontend needs to place a frame and size an audio buffer. */
typedef struct ivs_retro_system_av_info {
  ivs_retro_game_geometry geometry;
  ivs_retro_system_timing timing;
} ivs_retro_system_av_info;

/* The log writer, as the environment command hands it over. */
typedef struct ivs_retro_log_callback {
  ivs_retro_log_printf_t log;
} ivs_retro_log_callback;

/* One input descriptor this module answers SET_INPUT_DESCRIPTORS with: `port` the frontend controller
 * port, `device` an IVS_RETRO_DEVICE_* class, `index` an axis pair for the analog device, `id` a button
 * or axis id, and `description` the user-facing label (NULL terminates the array). The struct is
 * project-named and libretro-shaped; no upstream header is vendored (D-48). Its size is 24 on a 64-bit
 * host - four 4-byte unsigned fields at 0, 4, 8 and 12 and one 8-byte pointer at 16 - and the offsets are
 * pinned in data/expected/libretro-abi-shape.ids. */
typedef struct ivs_retro_input_descriptor {
  unsigned port;
  unsigned device;
  unsigned index;
  unsigned id;
  const char *description;
} ivs_retro_input_descriptor;

/* One core option: SET_VARIABLES takes an array of them ended by two NULLs, with `value` written as
 * "<description>; <first value is the default>|..."; GET_VARIABLE takes one with `key` set and writes `value`.
 * 16 bytes on a 64-bit host, offsets 0 and 8, pinned in data/expected/libretro-abi-shape.ids. */
typedef struct ivs_retro_variable {
  const char *key;
  const char *value;
} ivs_retro_variable;

/* ---- The 25 entry points ------------------------------------------------------------ */

/* The version of the shape this module implements: IVS_RETRO_API_VERSION. */
IVS_API unsigned retro_api_version(void);

/* Creates the instance storage (aligned by hand: the core takes no allocator, D-01) and the machine.
 * A failed creation leaves every later call refusing. */
IVS_API void retro_init(void);

/* Releases every buffer this module owns. */
IVS_API void retro_deinit(void);

/* Installs the frontend's environment callback and answers SET_PIXEL_FORMAT. A refused pixel format
 * leaves the module usable and is reported to the frontend as 0, never silently accepted. */
IVS_API void retro_set_environment(ivs_retro_environment_t cb);

/* Installs the frame callback. */
IVS_API void retro_set_video_refresh(ivs_retro_video_refresh_t cb);

/* Installs the single-sample audio callback. */
IVS_API void retro_set_audio_sample(ivs_retro_audio_sample_t cb);

/* Installs the block audio callback. */
IVS_API void retro_set_audio_sample_batch(ivs_retro_audio_sample_batch_t cb);

/* Installs the per-frame poll callback. */
IVS_API void retro_set_input_poll(ivs_retro_input_poll_t cb);

/* Installs the input-state callback. */
IVS_API void retro_set_input_state(ivs_retro_input_state_t cb);

/* Fills *info with this project's names and the version the BUILD produced (a compile definition
 * derived from core/include/ivs/ivs.h's own macros, never a hand-typed string). */
IVS_API void retro_get_system_info(ivs_retro_system_info *info);

/* Fills *av with the geometry and timing of the core's own profile, read through ivs_machine_info. */
IVS_API void retro_get_system_av_info(ivs_retro_system_av_info *av);

/* Accepts IVS_RETRO_DEVICE_NONE, IVS_RETRO_DEVICE_JOYPAD and IVS_RETRO_DEVICE_ANALOG on every port, storing the
 * device per port (JOYPAD until a frontend says otherwise), and refuses every other id by name. */
IVS_API void retro_set_controller_port_device(unsigned port, unsigned device);

/* Resets the loaded machine with the core's own power-on reset. A reset with nothing loaded does
 * nothing and says so on the log. */
IVS_API void retro_reset(void);

/* Runs exactly one frame and delivers it. Nothing is delivered when no machine is loaded. */
IVS_API void retro_run(void);

/* The exact snapshot length of the loaded machine, from ivs_machine_snapshot_size; 0 when nothing is
 * loaded. */
IVS_API size_t retro_serialize_size(void);

/* Writes the machine's snapshot (IVSN v1, the core's own container) into `data`. Returns 1 only when the
 * core wrote a snapshot of exactly `size` bytes. */
IVS_API int retro_serialize(void *data, size_t size);

/* Restores a snapshot into the loaded machine through the core's own restore, which refuses a snapshot
 * of another profile, build or image set. Returns 1 only when the core accepted it. */
IVS_API int retro_unserialize(const void *data, size_t size);

/* Cheats are refused by name: this project has no cheat engine and does not pretend to have one. */
IVS_API void retro_cheat_reset(void);

/* Refused by name, once per call, on the frontend's log. */
IVS_API void retro_cheat_set(unsigned index, unsigned char enabled, const char *code);

/* Loads the content the frontend names: the cartridge at game->path, `exec.bin` from the system
 * directory the frontend named, and `grom.bin` when it is there (a 2048-byte zero GROM made in memory
 * and LOGGED BY NAME when it is not). Returns 1 on success and 0 on a named refusal, with the machine
 * left exactly as it was - including a second load while a game is loaded, which is refused by name and
 * changes nothing (Phase 31 review CR-03). */
IVS_API int retro_load_game(const ivs_retro_game_info *game);

/* Refused by name: this project has one content format and no special game types. */
IVS_API int retro_load_game_special(unsigned game_type, const ivs_retro_game_info *info, size_t num_info);

/* Tears the machine down; after it every run is refused, so a frontend that only pretends to unload
 * cannot pass. */
IVS_API void retro_unload_game(void);

/* IVS_RETRO_REGION_NTSC. */
IVS_API unsigned retro_get_region(void);

/* NULL for every id, which is this module's final answer (no battery, no clock, no aliased memory). */
IVS_API void *retro_get_memory_data(unsigned id);

/* 0 for every id, for the same reason. */
IVS_API size_t retro_get_memory_size(unsigned id);

#ifdef __cplusplus
}
#endif

#endif
