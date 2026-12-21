/* SPDX-License-Identifier: MIT */
/* The 31-binding input case (Phase 31 code review CR-01, WR-01, I17, W19, T-31-07): the one case that
 * PRESSES a control. Until this file existed the phase proved the input TABLE was total (I17) and nothing
 * about whether the artifact READ it, which is how CR-01 shipped: the disc predicate collapsed both axis
 * classes into one, so a stick 0.29 degrees off vertical reported N|E = $06 = `disc_ene`.
 *
 * HOW IT SEES THE PREDICATE, and why that is not a copy: host/libretro/ivs_libretro.c is INCLUDED, not
 * re-implemented, so `lr_disc_word`, `lr_sample_input` and the GENERATED `ivs_bindings[]` table under test
 * are the module's own bytes. Nothing here restates a binding, a bit or a class. The module stays a
 * build-only MODULE (I16): this executable is a second, in-process reader of the same translation unit and
 * is never linked into the artifact, the package or an install rule.
 *
 * WHAT IT ASSERTS, per row of the artifact's own table, exactly one bit and no other:
 *   - an ANALOG row: `lr_disc_word(x, y)` must equal that row's IVS_CTRL_* bit for a probe inside the row's
 *     sector. The four AXIS rows are probed THREE times: on the axis itself (the minor component 0) and
 *     with the minor component at +3000 and -3000, which is still inside the axis sector (5*3000 < 20000
 *     and 20000 >= 5*3000). The off-axis probes are the ones CR-01 failed: the unfixed predicate matched
 *     the vertical row on sign_y AND fell through to the horizontal row's sign_x, so the word carried two
 *     bits and the guest decoded a different direction.
 *   - a JOYPAD row: the state callback answers 1 for exactly that row's (port, button) and 0 for every
 *     other question, `lr_sample_input` is called once, and the controller word of that port must equal the
 *     row's bit. A row whose port the artifact cannot read, or whose button id is not the one it names,
 *     moves the word and is refused.
 *   - the libretro vertical convention, INDEPENDENT of the pin: `lr_disc_word(0, -BIG)` must be
 *     `IVS_CTRL_DISC_N` and `lr_disc_word(0, +BIG)` must be `IVS_CTRL_DISC_S`, because libretro's
 *     RETRO_DEVICE_ID_ANALOG_Y is positive downward (south). Every other expectation here is read from
 *     `ivs_bindings[]`, so this pair is what keeps a pin and a module that share an inverted sign from
 *     both passing. (Phase 65 code review WR-01.)
 *
 * The probe magnitudes are test INPUTS, not a pinned copy of the artifact: 20000/10000/20000/30000 put the
 * four ratio classes at 1/2, 1 and 3 and 3000 puts the near-axis probes inside the axis sector, all within
 * the frontend's signed 16-bit axis range. A changed class boundary moves the predicate's answer and this
 * case fails by name, which is the point.
 *
 * THE OPTION PROBES (D-122) set the module's option indices directly: every dead zone at T-1 and T on both
 * axes, the four 8-way boundary pairs mirrored into all quadrants, and every START role over every joypad row.
 * Their expected values are written here and not read from the module.
 *
 * THE SCHEME SWEEPS (D-122) turn the D-pad-first option on and press through `lr_sample_input`: all 16
 * combinations of the four D-pad buttons, the 16 analog rows, the button layer with and without SELECT and the
 * START swap under it.
 *
 * Usage: ivs_libretro_input
 * Output: `-- libretro-input-bindings rows=<n> probes=<n> ok=<n>` and `-- libretro-input-options deadzones=<n>
 *   eight=<n> start=<n> ok=<0|1>` and `-- libretro-input-schemes dpad=<n> stick=<n> combos=<n> ok=<0|1>`, after one
 *   `-- FAIL libretro-input-bindings: ...`, `-- FAIL libretro-input-options: ...` or
 *   `-- FAIL libretro-input-schemes: ...` line per disagreement. Exit 0 only when every probe agreed.
 */
#include <stdint.h>
#include <stdio.h>

#include "libretro/ivs_libretro.c"

/* The probe magnitudes. BIG is the dominant axis of every sector probe, the two STEEP_* values put the
 * steep class at ratio 3, HALF puts the shallow class at ratio 1/2, and NEAR is a minor component small
 * enough that 5*NEAR < BIG (the horizontal axis sector) and BIG >= 5*NEAR (the vertical one). */
#define IVS_INPUT_BIG 20000
#define IVS_INPUT_HALF 10000
#define IVS_INPUT_STEEP_MAJOR 30000
#define IVS_INPUT_NEAR 3000

static unsigned probes;
static unsigned ok_count;
static unsigned failures;

/* One disagreement, named by the row's bit and the probe that produced it: the row's NAME is not in the
 * artifact's table, so the bit is what identifies it and the two numbers say what was asked. */
static void refuse(uint32_t want, uint32_t got, int x, int y, unsigned port, int kind)
{
  failures++;
  if (kind == IVS_LIBRETRO_BIND_ANALOG) {
    printf("-- FAIL libretro-input-bindings: analog want=%u got=%u at x=%d y=%d\n", (unsigned)want,
           (unsigned)got, x, y);
  } else {
    printf("-- FAIL libretro-input-bindings: joypad want=%u got=%u at port=%u\n", (unsigned)want,
           (unsigned)got, port);
  }
}

/* One analog probe: the predicate must name exactly the row's bit. */
static void probe_analog(const ivs_libretro_binding *b, int x, int y)
{
  uint32_t got = lr_disc_word(x, y);
  probes++;
  if (got == b->bit) {
    ok_count++;
  } else {
    refuse(b->bit, got, x, y, 0u, IVS_LIBRETRO_BIND_ANALOG);
  }
}

/* The libretro vertical convention, asserted from the interface's own statement and NOT from the table:
 * RETRO_DEVICE_ID_ANALOG_Y is positive downward (south), so a negative Y is north and a positive Y is south.
 * Every row-driven probe above takes its sign from `ivs_bindings[]`; this pair does not, so a pin and module
 * that agreed on an inverted sign would still fail here. It is the row that keeps the pin from being its own
 * oracle (Phase 65 code review WR-01). */
static void probe_libretro_vertical_convention(void)
{
  const int north = -IVS_INPUT_BIG;
  const int south = IVS_INPUT_BIG;
  uint32_t got;

  got = lr_disc_word(0, north);
  probes++;
  if (got == IVS_CTRL_DISC_N) {
    ok_count++;
  } else {
    refuse(IVS_CTRL_DISC_N, got, 0, north, 0u, IVS_LIBRETRO_BIND_ANALOG);
  }
  got = lr_disc_word(0, south);
  probes++;
  if (got == IVS_CTRL_DISC_S) {
    ok_count++;
  } else {
    refuse(IVS_CTRL_DISC_S, got, 0, south, 0u, IVS_LIBRETRO_BIND_ANALOG);
  }
}

/* The state callback a frontend installs for one joypad row: 1 for exactly that row's port and button,
 * 0 for every other question (including the two analog axes, so the disc word stays empty). */
static unsigned fake_port;
static unsigned fake_id;
static unsigned fake_hits;

static int16_t fake_state(unsigned port, unsigned device, unsigned index, unsigned id)
{
  if (device == IVS_RETRO_DEVICE_JOYPAD && index == 0u && port == fake_port && id == fake_id) {
    fake_hits++;
    return (int16_t)1;
  }
  return (int16_t)0;
}

/* One joypad probe: the artifact's own sampler must put exactly the row's bit in the row's port word. */
static void probe_joypad(const ivs_libretro_binding *b)
{
  uint32_t got;

  if (b->port >= IVS_INPUT_CONTROLLER_WORDS) {
    failures++;
    printf("-- FAIL libretro-input-bindings: joypad want=%u names port %u, which the artifact cannot read\n",
           (unsigned)b->bit, b->port);
    return;
  }
  fake_port = b->port;
  fake_id = (unsigned)b->id;
  fake_hits = 0u;
  libretro.poll = NULL;
  libretro.state = fake_state;
  libretro.sched_n = 0u;
  memset(libretro.words, 0, sizeof libretro.words);
  lr_sample_input();
  got = libretro.words[b->port];
  probes++;
  if (got == b->bit && fake_hits == 1u && libretro.sched_n == 1u) {
    ok_count++;
  } else {
    refuse(b->bit, got, 0, 0, b->port, IVS_LIBRETRO_BIND_JOYPAD);
  }
}

static unsigned option_failures;

static void option_expect(const char *what, int x, int y, uint32_t want, uint32_t got)
{
  if (got != want) {
    option_failures++;
    printf("-- FAIL libretro-input-options: %s x=%d y=%d want=%u got=%u\n", what, x, y, (unsigned)want,
           (unsigned)got);
  }
}

/* Every dead zone, T-1 and T on each axis. Returns how many of the four held. */
static unsigned probe_deadzones(void)
{
  static const int thresholds[4] = {8192, 4096, 12288, 16384};
  unsigned passed = 0u;
  unsigned i;

  for (i = 0u; i < 4u; i++) {
    const unsigned before = option_failures;
    const int t = thresholds[i];
    libretro.opt_deadzone = i;
    option_expect("deadzone", t - 1, 0, 0u, lr_disc_word(t - 1, 0));
    option_expect("deadzone", t, 0, IVS_CTRL_DISC_E, lr_disc_word(t, 0));
    option_expect("deadzone", 0, t - 1, 0u, lr_disc_word(0, t - 1));
    option_expect("deadzone", 0, t, IVS_CTRL_DISC_S, lr_disc_word(0, t));
    if (option_failures == before) {
      passed++;
    }
  }
  libretro.opt_deadzone = 0u;
  return passed;
}

/* The 8-way boundaries in all four quadrants. Returns how many distinct directions were answered. */
static unsigned probe_eight_way(void)
{
  uint32_t seen = 0u;
  unsigned count = 0u;
  int sx;
  int sy;

  libretro.opt_disc_mode = 1u;
  for (sx = -1; sx <= 1; sx += 2) {
    for (sy = -1; sy <= 1; sy += 2) {
      const uint32_t horizontal = sx > 0 ? IVS_CTRL_DISC_E : IVS_CTRL_DISC_W;
      const uint32_t vertical = sy > 0 ? IVS_CTRL_DISC_S : IVS_CTRL_DISC_N;
      const uint32_t diagonal = sy > 0 ? (sx > 0 ? IVS_CTRL_DISC_SE : IVS_CTRL_DISC_SW)
                                       : (sx > 0 ? IVS_CTRL_DISC_NE : IVS_CTRL_DISC_NW);
      const int probe[4][2] = {{20000, 8000}, {20000, 8400}, {8000, 20000}, {8400, 20000}};
      const uint32_t want[4] = {horizontal, diagonal, vertical, diagonal};
      unsigned i;
      for (i = 0u; i < 4u; i++) {
        const uint32_t got = lr_disc_word(sx * probe[i][0], sy * probe[i][1]);
        option_expect("8-way", sx * probe[i][0], sy * probe[i][1], want[i], got);
        seen |= got;
      }
    }
  }
  libretro.opt_disc_mode = 0u;
  for (; seen != 0u; seen &= seen - 1u) {
    count++;
  }
  return count;
}

/* Under each START role, one button gives ENTER (the one that gave the key) and START gives that key, and
 * every other joypad row is unchanged. Returns how many of the three roles held. */
static unsigned probe_start_roles(void)
{
  static const uint32_t keys[3] = {IVS_CTRL_KEY_1, IVS_CTRL_KEY_2, IVS_CTRL_KEY_3};
  unsigned passed = 0u;
  unsigned role;

  libretro.state = fake_state;
  libretro.poll = NULL;
  for (role = 0u; role < 3u; role++) {
    const unsigned before = option_failures;
    unsigned enter = 0u;
    unsigned key = 0u;
    size_t i;
    libretro.opt_start = role + 1u;
    for (i = 0u; i < ivs_binding_count; i++) {
      const ivs_libretro_binding *b = &ivs_bindings[i];
      uint32_t want = b->bit;
      if (b->kind != IVS_LIBRETRO_BIND_JOYPAD || b->port != 0u) {
        continue;
      }
      if (b->bit == IVS_CTRL_KEY_ENTER) {
        want = keys[role];
      } else if (b->bit == keys[role]) {
        want = IVS_CTRL_KEY_ENTER;
      }
      fake_port = 0u;
      fake_id = (unsigned)b->id;
      libretro.sched_n = 0u;
      memset(libretro.words, 0, sizeof libretro.words);
      lr_sample_input();
      option_expect("start role, button id", b->id, (int)role, want, libretro.words[0]);
      enter += libretro.words[0] == IVS_CTRL_KEY_ENTER ? 1u : 0u;
      key += libretro.words[0] == keys[role] ? 1u : 0u;
    }
    option_expect("start role, ENTER buttons", (int)role, 0, 1u, enter);
    option_expect("start role, key buttons", (int)role, 0, 1u, key);
    if (option_failures == before) {
      passed++;
    }
  }
  libretro.opt_start = 0u;
  return passed;
}

/* A frontend with any number of port-0 buttons held and the left stick pushed. */
static unsigned scheme_mask;
static int scheme_x;
static int scheme_y;
static unsigned scheme_failures;

static int16_t scheme_state(unsigned port, unsigned device, unsigned index, unsigned id)
{
  if (port != 0u || index != 0u) {
    return 0;
  }
  if (device == IVS_RETRO_DEVICE_JOYPAD) {
    return (int16_t)((scheme_mask >> id) & 1u);
  }
  if (device == IVS_RETRO_DEVICE_ANALOG) {
    return (int16_t)(id == IVS_RETRO_DEVICE_ID_ANALOG_X ? scheme_x : scheme_y);
  }
  return 0;
}

static uint32_t scheme_sample(unsigned mask, int x, int y)
{
  scheme_mask = mask;
  scheme_x = x;
  scheme_y = y;
  libretro.sched_n = 0u;
  memset(libretro.words, 0, sizeof libretro.words);
  lr_sample_input();
  return libretro.words[0];
}

static void scheme_expect(const char *what, unsigned mask, uint32_t want, uint32_t got)
{
  if (got != want) {
    scheme_failures++;
    printf("-- FAIL libretro-input-schemes: %s buttons=%#x want=%u got=%u\n", what, mask, (unsigned)want,
           (unsigned)got);
  }
}

static unsigned distinct_bits(uint32_t seen)
{
  unsigned count = 0u;
  for (; seen != 0u; seen &= seen - 1u) {
    count++;
  }
  return count;
}

/* All 16 D-pad combinations with the stick at rest: at most one disc bit and no other bit. Returns how many
 * distinct directions were answered. */
static unsigned probe_dpad(unsigned *combos)
{
  /* Indexed by up=1, down=2, left=4, right=8; opposites cancel. */
  static const uint32_t want[16] = {
      0u,               IVS_CTRL_DISC_N,  IVS_CTRL_DISC_S,  0u,
      IVS_CTRL_DISC_W,  IVS_CTRL_DISC_NW, IVS_CTRL_DISC_SW, IVS_CTRL_DISC_W,
      IVS_CTRL_DISC_E,  IVS_CTRL_DISC_NE, IVS_CTRL_DISC_SE, IVS_CTRL_DISC_E,
      0u,               IVS_CTRL_DISC_N,  IVS_CTRL_DISC_S,  0u};
  uint32_t seen = 0u;
  unsigned n;

  for (n = 0u; n < 16u; n++) {
    const unsigned mask = ((n & 1u) != 0u ? 1u << IVS_RETRO_DEVICE_ID_JOYPAD_UP : 0u) |
                          ((n & 2u) != 0u ? 1u << IVS_RETRO_DEVICE_ID_JOYPAD_DOWN : 0u) |
                          ((n & 4u) != 0u ? 1u << IVS_RETRO_DEVICE_ID_JOYPAD_LEFT : 0u) |
                          ((n & 8u) != 0u ? 1u << IVS_RETRO_DEVICE_ID_JOYPAD_RIGHT : 0u);
    const uint32_t got = scheme_sample(mask, 0, 0);
    scheme_expect("d-pad", mask, want[n], got);
    scheme_expect("d-pad bit count", mask, want[n] != 0u ? 1u : 0u, distinct_bits(got));
    seen |= got;
    (*combos)++;
  }
  return distinct_bits(seen);
}

/* The 16 analog rows through the sampler with the option enabled. Returns how many distinct bits they gave. */
static unsigned probe_scheme_stick(void)
{
  uint32_t seen = 0u;
  size_t i;

  for (i = 0u; i < ivs_binding_count; i++) {
    const ivs_libretro_binding *b = &ivs_bindings[i];
    int x;
    int y;
    uint32_t got;
    if (b->kind != IVS_LIBRETRO_BIND_ANALOG) {
      continue;
    }
    x = b->sign_x * (b->cls == IVS_LIBRETRO_DISC_STEEP ? IVS_INPUT_HALF : IVS_INPUT_BIG);
    y = b->sign_y * (b->cls == IVS_LIBRETRO_DISC_STEEP     ? IVS_INPUT_STEEP_MAJOR
                     : b->cls == IVS_LIBRETRO_DISC_SHALLOW ? IVS_INPUT_HALF
                                                           : IVS_INPUT_BIG);
    got = scheme_sample(0u, x, y);
    scheme_expect("stick", 0u, b->bit, got);
    seen |= got;
  }
  return distinct_bits(seen);
}

/* The button layer without and with SELECT, SELECT alone, and START under each START role. */
static void probe_layer(void)
{
  static const struct {
    unsigned id;
    uint32_t plain;
    uint32_t layer;
  } rows[] = {
      {IVS_RETRO_DEVICE_ID_JOYPAD_X, IVS_CTRL_SIDE_TOP, IVS_CTRL_KEY_2},
      {IVS_RETRO_DEVICE_ID_JOYPAD_B, IVS_CTRL_SIDE_LOWER_LEFT, IVS_CTRL_KEY_1},
      {IVS_RETRO_DEVICE_ID_JOYPAD_A, IVS_CTRL_SIDE_LOWER_RIGHT, IVS_CTRL_KEY_3},
      {IVS_RETRO_DEVICE_ID_JOYPAD_Y, IVS_CTRL_KEY_CLEAR, IVS_CTRL_KEY_4},
      {IVS_RETRO_DEVICE_ID_JOYPAD_L, IVS_CTRL_KEY_5, IVS_CTRL_KEY_5},
      {IVS_RETRO_DEVICE_ID_JOYPAD_R, IVS_CTRL_KEY_6, IVS_CTRL_KEY_6},
      {IVS_RETRO_DEVICE_ID_JOYPAD_L2, IVS_CTRL_KEY_7, IVS_CTRL_KEY_7},
      {IVS_RETRO_DEVICE_ID_JOYPAD_R2, IVS_CTRL_KEY_8, IVS_CTRL_KEY_8},
      {IVS_RETRO_DEVICE_ID_JOYPAD_L3, IVS_CTRL_KEY_9, IVS_CTRL_KEY_9},
      {IVS_RETRO_DEVICE_ID_JOYPAD_R3, IVS_CTRL_KEY_0, IVS_CTRL_KEY_0},
      {IVS_RETRO_DEVICE_ID_JOYPAD_START, IVS_CTRL_KEY_ENTER, IVS_CTRL_KEY_ENTER},
  };
  const unsigned select = 1u << IVS_RETRO_DEVICE_ID_JOYPAD_SELECT;
  size_t i;
  unsigned role;

  for (i = 0u; i < sizeof rows / sizeof rows[0]; i++) {
    const unsigned mask = 1u << rows[i].id;
    scheme_expect("button", mask, rows[i].plain, scheme_sample(mask, 0, 0));
    scheme_expect("button under SELECT", mask | select, rows[i].layer, scheme_sample(mask | select, 0, 0));
  }
  scheme_expect("SELECT alone", select, 0u, scheme_sample(select, 0, 0));
  for (role = 1u; role < 4u; role++) {
    static const uint32_t keys[4] = {IVS_CTRL_KEY_ENTER, IVS_CTRL_KEY_1, IVS_CTRL_KEY_2, IVS_CTRL_KEY_3};
    static const unsigned ids[4] = {0u, IVS_RETRO_DEVICE_ID_JOYPAD_B, IVS_RETRO_DEVICE_ID_JOYPAD_X,
                                    IVS_RETRO_DEVICE_ID_JOYPAD_A};
    const unsigned start = 1u << IVS_RETRO_DEVICE_ID_JOYPAD_START;
    const unsigned layered = select | (1u << ids[role]);
    libretro.opt_start = role;
    scheme_expect("START role, START", start, keys[role], scheme_sample(start, 0, 0));
    scheme_expect("START role, SELECT layer", layered, IVS_CTRL_KEY_ENTER, scheme_sample(layered, 0, 0));
  }
  libretro.opt_start = 0u;
}

int main(void)
{
  size_t i;

  probes = 0u;
  ok_count = 0u;
  failures = 0u;

  /* This reader INCLUDES the module and calls lr_sample_input directly, bypassing retro_init and the
   * forward declarations that set the per-port default there. The module's default is JOYPAD, so the reader
   * states the same default before it probes: a zeroed device[] is NONE (the unplugged state) and would
   * make every joypad probe read nothing. */
  {
    unsigned p;
    for (p = 0u; p < IVS_INPUT_CONTROLLER_WORDS; p++) {
      libretro.device[p] = IVS_RETRO_DEVICE_JOYPAD;
    }
  }

  /* The one expectation that does not come from the table: libretro's positive-Y-is-south convention. */
  probe_libretro_vertical_convention();

  /* The 31-binding table is the KEYPAD-FIRST scheme, so this reader states the disabled scheme before it
   * drives the generated joypad rows; the module's default is D-pad-first, under which those rows are
   * replaced by the button layer. */
  libretro.opt_dpad = IVS_LIBRETRO_OPT_DPAD_DISABLED;

  for (i = 0u; i < ivs_binding_count; i++) {
    const ivs_libretro_binding *b = &ivs_bindings[i];
    if (b->kind == IVS_LIBRETRO_BIND_JOYPAD) {
      probe_joypad(b);
      continue;
    }
    if (b->kind != IVS_LIBRETRO_BIND_ANALOG) {
      failures++;
      printf("-- FAIL libretro-input-bindings: row %u names kind %d, which is neither joypad nor analog\n",
             (unsigned)i, b->kind);
      continue;
    }
    switch (b->cls) {
      case IVS_LIBRETRO_DISC_AXIS:
        /* The axis itself, then the same direction with a small orthogonal component on each side. */
        if (b->sign_y != 0) {
          probe_analog(b, 0, b->sign_y * IVS_INPUT_BIG);
          probe_analog(b, IVS_INPUT_NEAR, b->sign_y * IVS_INPUT_BIG);
          probe_analog(b, -IVS_INPUT_NEAR, b->sign_y * IVS_INPUT_BIG);
        } else {
          probe_analog(b, b->sign_x * IVS_INPUT_BIG, 0);
          probe_analog(b, b->sign_x * IVS_INPUT_BIG, IVS_INPUT_NEAR);
          probe_analog(b, b->sign_x * IVS_INPUT_BIG, -IVS_INPUT_NEAR);
        }
        break;
      case IVS_LIBRETRO_DISC_SHALLOW:
        probe_analog(b, b->sign_x * IVS_INPUT_BIG, b->sign_y * IVS_INPUT_HALF);
        break;
      case IVS_LIBRETRO_DISC_DIAG:
        probe_analog(b, b->sign_x * IVS_INPUT_BIG, b->sign_y * IVS_INPUT_BIG);
        break;
      case IVS_LIBRETRO_DISC_STEEP:
        probe_analog(b, b->sign_x * IVS_INPUT_HALF, b->sign_y * IVS_INPUT_STEEP_MAJOR);
        break;
      default:
        failures++;
        printf("-- FAIL libretro-input-bindings: row %u names class %d, which is not one of the four\n",
               (unsigned)i, b->cls);
        break;
    }
  }

  /* The verdict, printed from the same counters a reader sees: `rows` is the ARTIFACT's own table length,
   * so the case that drives this file compares it against the committed table's own row count and a table
   * that shrank or grew cannot agree with itself. */
  printf("-- libretro-input-bindings rows=%u probes=%u ok=%u\n", (unsigned)ivs_binding_count, probes,
         ok_count);
  {
    const unsigned deadzones = probe_deadzones();
    const unsigned eight = probe_eight_way();
    const unsigned start = probe_start_roles();
    printf("-- libretro-input-options deadzones=%u eight=%u start=%u ok=%d\n", deadzones, eight, start,
           option_failures == 0u ? 1 : 0);
  }
  {
    unsigned combos = 0u;
    unsigned dpad;
    unsigned stick;
    libretro.poll = NULL;
    libretro.state = scheme_state;
    libretro.opt_dpad = IVS_LIBRETRO_OPT_DPAD_ENABLED;
    dpad = probe_dpad(&combos);
    stick = probe_scheme_stick();
    probe_layer();
    libretro.opt_dpad = IVS_LIBRETRO_OPT_DPAD_DISABLED;
    printf("-- libretro-input-schemes dpad=%u stick=%u combos=%u ok=%d\n", dpad, stick, combos,
           scheme_failures == 0u ? 1 : 0);
  }
  return failures == 0u && option_failures == 0u && scheme_failures == 0u ? 0 : 1;
}
