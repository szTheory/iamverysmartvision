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
 * Usage: ivs_libretro_input
 * Output: one line `-- libretro-input-bindings rows=<n> probes=<n> ok=<n>`, then one `-- FAIL
 *   libretro-input-bindings: ...` line per disagreement. Exit 0 only when every probe agreed.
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
  return failures == 0u ? 0 : 1;
}
