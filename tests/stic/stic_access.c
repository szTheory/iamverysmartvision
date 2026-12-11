/* SPDX-License-Identifier: MIT */
/* Suite stic, family access (plan 06-06; D-04, D-05, D-06, A-07): the register file, the write and read aliases, the access
 * windows, the blocked policy and its counters, the display-enable handshake and the mode select, seen from stand-in guests
 * (stic_progs.c; decles derived in stic_cases.h) and from synthesized accesses through the machine's bus wrapper.
 * Blocked-policy rows are POLICY (the register and graphics-memory windows are unknown-default-chosen, discrepancies C5 and
 * C94): they assert the outcome of an access after a window edge, never a number as its own expected value (D-02).
 * Expected values are literals of the independent register file (the register literal of data/stic: $0000 keeps 07FF, $0018 keeps
 * and reads 03FF with FC00 above, the strobes keep nothing) or relations to the parameters.
 *   stic.alias.*   the write aliases at $4000, $8000 and $C000 reach the register file; the read alias at $0040 mirrors it;
 *                  a read of $4021 (decoded to the cartridge in the read view) selects Color Stack when the register window
 *                  is open, counts as a blocked read when it is closed, and returns exactly what the read view returns
 *   stic.window.*  the register window applies while blank; the graphics-memory edge at the table tick under an armed
 *                  display, while a blank frame under open-while-blank keeps the graphics gate open to the frame end
 *   stic.blocked.* a closed window drops a write or returns undriven fill and counts the refusal
 *   stic.boot.*    a loaded GROM read is served while blank because the graphics gate is open under open-while-blank,
 *                  not by a special case (the strict selector 2 keeps only the GROM read)
 *   stic.enable.*  the display-enable strobe and its latch
 *   stic.mode.*    the Foreground/Background write and the Color Stack read */
#include <stdint.h>
#include <string.h>

#include "ivs/ivs.h"
#include "machine/machine.h"
#include "stic_cases.h"

#define SA_FILL 0xFFFFu /* memmap.undriven_read of the registry profile (the independent memmap literal's undriven rows) */

static struct ivs_machine *sa_im(ivs_ms_inst *x)
{
  return ivs_machine_from_handle_mut(x->m);
}

/* Builds the guest, runs it until ticks (machine time) and leaves the instance for the checks; 0 on failure. */
static int sa_run(ivs_ms_inst *x, const uint16_t *w, size_t n, uint32_t cart_addr, uint64_t ticks)
{
  if (!sc_guest(x, w, n, cart_addr)) {
    return 0;
  }
  if (!sc_run_until(x, ticks)) {
    ivs_ms_free(x);
    return 0;
  }
  return 1;
}

/* An access through the machine's bus wrapper at a chosen stamp, without a guest: the unit starts at unit_start and the
 * access is offset 0 of it, so the stamp is unit_start + the profile's access strobe ticks. The STIC parameters the wrapper
 * reads are q, which is the generated row for every shipped case and a stack copy for a judge (sd_replay_one's shape). */
static ivs_bus_reply sa_bus_params(ivs_ms_inst *x, const ivs_stic_params *q, uint64_t unit_start, uint8_t kind,
                                   uint16_t addr, uint16_t data)
{
  struct ivs_machine *im = sa_im(x);
  ivs_machine_bus_ctx c;
  ivs_cp1610_access a;
  memset(&c, 0, sizeof c);
  c.m = im;
  c.unit_start_tick = unit_start;
  c.ticks_per_cpu_cycle = q->ticks_per_cpu_cycle;
  c.psg = ivs_psg_params_get(im->profile);
  c.stic = q;
  c.sink = NULL;
  memset(&a, 0, sizeof a);
  a.kind = kind;
  a.addr = addr;
  a.data = data;
  return ivs_machine_bus(&c, &a);
}

static ivs_bus_reply sa_bus(ivs_ms_inst *x, uint64_t unit_start, uint8_t kind, uint16_t addr, uint16_t data)
{
  return sa_bus_params(x, ivs_stic_params_get(sa_im(x)->profile), unit_start, kind, addr, data);
}

/* ---- aliases ---- */

/* The guest stores $355 (a 10-bit decle holds it) through a write alias; a register that keeps 07FF holds 0355 (the independent
 * register literal) and nothing is blocked inside the window. */
static int sa_alias_write(uint32_t addr, uint32_t reg)
{
  uint16_t w[SC_PROG_MAX];
  size_t n = 0u;
  ivs_ms_inst x;
  int ok;
  n = sc_w_mvii(w, n, 0u, 0x0355u);
  n = sc_w_mvo(w, n, 0u, addr);
  n = sc_w_loop(w, n);
  SC_CHECK(sa_run(&x, w, n, 0u, 400u));
  ok = sa_im(&x)->mem.stic_reg[reg] == 0x0355u && sa_im(&x)->stic.blocked_writes == 0u;
  ivs_ms_free(&x);
  if (!ok) {
    ivs_test_diag("write of 0355 at %04X did not reach register %02X as 0355", (unsigned)addr, (unsigned)reg);
  }
  return ok ? IVS_TEST_PASS : IVS_TEST_FAIL;
}

static int sa_alias_w4000(void)
{
  return sa_alias_write(0x4000u, 0u);
}

static int sa_alias_w8000(void)
{
  return sa_alias_write(0x8001u, 1u); /* register $01, mob1-x, keeps 07FF */
}

static int sa_alias_wc000(void)
{
  return sa_alias_write(0xC002u, 2u);
}

/* The read alias mirrors the register file: a collision register written in the window reads back FC00 OR its stored bits
 * at $0058 as at $0018; a write-only register reads FFFF at $0040. */
static int sa_alias_read_0040(void)
{
  uint16_t w[SC_PROG_MAX];
  size_t n = 0u;
  ivs_ms_inst x;
  int ok;
  n = sc_w_mvii(w, n, 0u, 0x00A5u);
  n = sc_w_mvo(w, n, 0u, 0x0018u); /* collision register 0: keeps 03FF */
  n = sc_w_mvi(w, n, 0x0058u, 1u);
  n = sc_w_mvo(w, n, 1u, 0x0200u);
  n = sc_w_mvi(w, n, 0x0040u, 2u);
  n = sc_w_mvo(w, n, 2u, 0x0201u);
  n = sc_w_loop(w, n);
  SC_CHECK(n <= SC_PROG_MAX);
  SC_CHECK(sa_run(&x, w, n, 0u, 600u));
  ok = sa_im(&x)->mem.sysram[0] == 0xFCA5u && sa_im(&x)->mem.sysram[1] == SA_FILL && sa_im(&x)->stic.mode == 0u;
  ivs_ms_free(&x);
  return ok ? IVS_TEST_PASS : IVS_TEST_FAIL;
}

static int sa_alias_read_4021_switches(void)
{
  uint16_t w[SC_PROG_MAX];
  size_t n = 0u;
  ivs_ms_inst x;
  int ok;
  n = sc_w_mvi(w, n, 0x4021u, 1u);
  n = sc_w_mvo(w, n, 1u, 0x0200u);
  n = sc_w_loop(w, n);
  SC_CHECK(sa_run(&x, w, n, 0u, 400u));
  ok = sa_im(&x)->stic.mode == 1u && sa_im(&x)->stic.blocked_reads == 0u;
  ivs_ms_free(&x);
  return ok ? IVS_TEST_PASS : IVS_TEST_FAIL;
}

/* The CPU receives what the read view returns for $4021, never STIC data: the undriven fill without a cartridge word there
 * and the cartridge word with one (a segment at $4020-$402F). The wrapper never alters a reply. */
static int sa_alias_read_4021_value(void)
{
  uint16_t w[SC_PROG_MAX];
  size_t n = 0u;
  ivs_ms_inst x;
  int ok;
  n = sc_w_mvi(w, n, 0x4021u, 1u);
  n = sc_w_mvo(w, n, 1u, 0x0200u);
  n = sc_w_loop(w, n);
  SC_CHECK(sa_run(&x, w, n, 0u, 400u));
  ok = sa_im(&x)->mem.sysram[0] == SA_FILL && sa_im(&x)->stic.mode == 1u;
  ivs_ms_free(&x);
  SC_CHECK(ok);
  SC_CHECK(sa_run(&x, w, n, 0x4020u, 400u));
  {
    const struct ivs_machine *im = sa_im(&x);
    uint16_t want = ivs_memsys_read(&im->mem, 0x4021u);
    ok = want != SA_FILL && im->mem.sysram[0] == want && im->stic.mode == 1u;
    if (!ok) {
      ivs_test_diag("the CPU received %04X, the read view gives %04X", (unsigned)im->mem.sysram[0], (unsigned)want);
    }
  }
  ivs_ms_free(&x);
  return ok ? IVS_TEST_PASS : IVS_TEST_FAIL;
}

static int sa_alias_read_4021_closed(void)
{
  uint16_t w[SC_PROG_MAX];
  size_t n = 0u;
  ivs_ms_inst x;
  int ok;
  n = sc_w_delay(w, n, SC_DELAY_PAST_REG);
  n = sc_w_mvi(w, n, 0x4021u, 1u);
  n = sc_w_mvo(w, n, 1u, 0x0200u);
  n = sc_w_loop(w, n);
  SC_CHECK(sa_run(&x, w, n, 0u, 40000u));
  ok = sa_im(&x)->stic.mode == 0u && sa_im(&x)->stic.blocked_reads == 1u && sa_im(&x)->mem.sysram[0] == SA_FILL;
  if (!ok) {
    ivs_test_diag("mode %u blocked_reads %u", (unsigned)sa_im(&x)->stic.mode, (unsigned)sa_im(&x)->stic.blocked_reads);
  }
  ivs_ms_free(&x);
  return ok ? IVS_TEST_PASS : IVS_TEST_FAIL;
}

/* $4020 and $402F share the 16-word granule of $4021 but are not mode-select addresses: no effect and no count, in the
 * window and after it. */
static int sa_alias_read_neighbour(void)
{
  uint16_t w[SC_PROG_MAX];
  size_t n = 0u;
  ivs_ms_inst x;
  int ok;
  n = sc_w_mvi(w, n, 0x4020u, 1u);
  n = sc_w_delay(w, n, SC_DELAY_PAST_REG);
  n = sc_w_mvi(w, n, 0x4020u, 1u);
  n = sc_w_mvi(w, n, 0x402Fu, 2u);
  n = sc_w_loop(w, n);
  SC_CHECK(n <= SC_PROG_MAX);
  SC_CHECK(sa_run(&x, w, n, 0u, 40000u));
  ok = sa_im(&x)->stic.mode == 0u && sa_im(&x)->stic.blocked_reads == 0u && sa_im(&x)->stic.blocked_writes == 0u;
  ivs_ms_free(&x);
  return ok ? IVS_TEST_PASS : IVS_TEST_FAIL;
}

/* ---- windows and the blocked policy ---- */

/* With the display latch clear, a read after the register window is still blocked. */
static int sa_window_applies_when_off(void)
{
  uint16_t w[SC_PROG_MAX];
  size_t n = 0u;
  ivs_ms_inst x;
  int ok;
  n = sc_w_delay(w, n, SC_DELAY_PAST_REG);
  n = sc_w_mvi(w, n, 0x0018u, 1u);
  n = sc_w_loop(w, n);
  SC_CHECK(sa_run(&x, w, n, 0u, 40000u));
  ok = sa_im(&x)->stic.display_latch == 0u && sa_im(&x)->stic.blocked_reads == 1u;
  ivs_ms_free(&x);
  return ok ? IVS_TEST_PASS : IVS_TEST_FAIL;
}

/* The graphics-memory edge under both display states. Blank limb: the latch is clear, so the graphics gate stays open
 * for the whole frame under the shipped open-while-blank policy (3) and a GRAM store one tick below, exactly at and one
 * tick after the graphics close all land (the tie rule A-06 still steps first, but the gate is open at every stamp); a
 * loaded GROM read is served by the same open gate. Display-on limb: the display is armed inside the register window,
 * then the timeline edge is unchanged - one tick below is served, exactly at the close is blocked and counted, and a GROM
 * read at the edge returns the undriven fill. Every tick is a relation to p->gmem_window_ticks. */
static int sa_window_gmem_edges(void)
{
  uint16_t w[SC_PROG_MAX];
  size_t n = 0u;
  ivs_ms_inst x;
  const ivs_stic_params *p;
  struct ivs_machine *im;
  uint16_t want_grom;
  uint32_t k;
  n = sc_w_loop(w, n);
  SC_CHECK(sc_guest(&x, w, n, 0u));
  im = sa_im(&x);
  p = ivs_stic_params_get(im->profile);
  want_grom = ivs_memsys_read(&im->mem, 0x3000u);

  /* Blank limb: below, at and after the close all land with the latch clear and nothing is counted. */
  for (k = 0u; k < 3u; k++) {
    uint64_t at = (uint64_t)p->gmem_window_ticks + (uint64_t)k - 1u;
    uint64_t start = at - p->access_strobe_ticks;
    SC_CHECK(ivs_machine_reset(x.m, IVS_RESET_POWER_ON) == IVS_OK);
    SC_CHECK(im->stic.display_latch == 0u);
    (void)sa_bus(&x, start, IVS_ACC_WRITE, 0x3801u, 0x00ABu);
    SC_CHECK(im->mem.gram[1] == 0x00ABu);
    SC_CHECK(im->stic.blocked_writes == 0u);
  }
  /* A loaded GROM read while blank is served because the graphics gate is open, not by a D-88 special case. */
  SC_CHECK(ivs_machine_reset(x.m, IVS_RESET_POWER_ON) == IVS_OK);
  SC_CHECK(sa_bus(&x, (uint64_t)p->gmem_window_ticks - p->access_strobe_ticks, IVS_ACC_READ, 0x3000u, 0u).data == want_grom);
  SC_CHECK(im->stic.blocked_reads == 0u);

  /* Display-on limb: arm the display inside the register window, then the edge is exactly the table tick. */
  for (k = 0u; k < 2u; k++) {
    uint64_t at = (uint64_t)p->gmem_window_ticks - (k == 0u ? 1u : 0u);
    uint64_t start = at - p->access_strobe_ticks;
    uint16_t got;
    SC_CHECK(ivs_machine_reset(x.m, IVS_RESET_POWER_ON) == IVS_OK);
    (void)sa_bus(&x, 0u, IVS_ACC_WRITE, 0x0020u, 0u);
    SC_CHECK(im->stic.display_latch == 1u);
    (void)sa_bus(&x, start, IVS_ACC_WRITE, 0x3801u, 0x00ABu);
    SC_CHECK(im->mem.gram[1] == (k == 0u ? 0x00ABu : 0u));
    SC_CHECK(im->stic.blocked_writes == k);
    SC_CHECK(ivs_machine_reset(x.m, IVS_RESET_POWER_ON) == IVS_OK);
    (void)sa_bus(&x, 0u, IVS_ACC_WRITE, 0x0020u, 0u);
    SC_CHECK(im->stic.display_latch == 1u);
    got = sa_bus(&x, start, IVS_ACC_READ, 0x3000u, 0u).data;
    if (k == 0u) {
      SC_CHECK(got == want_grom && im->stic.blocked_reads == 0u);
    } else {
      SC_CHECK(got == SA_FILL && im->stic.blocked_reads == 1u);
    }
  }
  ivs_ms_free(&x);
  return IVS_TEST_PASS;
}

/* The five register-window limbs of frame 1 (FLK-02; derivations docs/video/diag-flicker-1-derivation.md): before open,
 * at open, last inside, at close and after close. Each is a relation to the params, never a tick literal: the only numeric
 * constants are the 4-tick access stride and the $0020 write-only strobe address. */
#define SA_REG_LIMBS 5u
#define SA_REG_STRIDE 4u
#define SA_REG_STROBE 0x0020u

/* What one write leaves behind at its limb: the write-only strobe's blocked counter and the display latch it did or did not
 * arm, plus the stored backing of $0020 (a strobe register keeps nothing). */
typedef struct sa_reg_limb {
  uint32_t blocked_writes;
  uint32_t display_latch;
  uint16_t reg;
} sa_reg_limb;

/* Drives one $0020 write of value 0 through sa_bus at each of the five limbs of frame 1 under the parameter row q, resetting
 * the machine first so every limb is an independent observation (E-06). The stamps are S - 4, S, S + W - 4, S + W and
 * S + W + 4, with S = q->frame_ticks and W = q->reg_window_ticks; the at-close limb is the tie rule (an event at or below the
 * stamp applies first). 1 on success, the five readings in out[]. */
static int sa_window_reg_edges_observe(const ivs_stic_params *q, sa_reg_limb out[SA_REG_LIMBS])
{
  uint16_t w[SC_PROG_MAX];
  size_t n = 0u;
  ivs_ms_inst x;
  struct ivs_machine *im;
  uint64_t s;
  uint32_t k;
  n = sc_w_loop(w, n);
  if (!sc_guest(&x, w, n, 0u)) {
    return 0;
  }
  im = sa_im(&x);
  s = (uint64_t)q->frame_ticks;
  for (k = 0u; k < SA_REG_LIMBS; k++) {
    uint64_t at;
    uint64_t start;
    switch (k) {
    case 0u:
      at = s - SA_REG_STRIDE; /* before open */
      break;
    case 1u:
      at = s; /* at open: FRAME_START of frame 1 at this tick */
      break;
    case 2u:
      at = s + (uint64_t)q->reg_window_ticks - SA_REG_STRIDE; /* last inside */
      break;
    case 3u:
      at = s + (uint64_t)q->reg_window_ticks; /* at close: REG_CLOSE at this tick applies first */
      break;
    default:
      at = s + (uint64_t)q->reg_window_ticks + SA_REG_STRIDE; /* after close */
      break;
    }
    start = at - q->access_strobe_ticks; /* the access is offset 0 of its unit */
    if (ivs_machine_reset(x.m, IVS_RESET_POWER_ON) != IVS_OK) {
      ivs_ms_free(&x);
      return 0;
    }
    (void)sa_bus_params(&x, q, start, IVS_ACC_WRITE, SA_REG_STROBE, 0u);
    out[k].blocked_writes = im->stic.blocked_writes;
    out[k].display_latch = im->stic.display_latch;
    out[k].reg = im->mem.stic_reg[SA_REG_STROBE & 0x3Fu];
  }
  ivs_ms_free(&x);
  return 1;
}

/* The register-window edge case at frame 1. Under the shipped row the five limbs are blocked, accepted, accepted, blocked,
 * blocked (blocked_writes 1,0,0,1,1; display_latch 0,1,1,0,0), and the write-only $0020 stores nothing at any limb: the
 * blocked counter, which the runner report does not carry, separates the before-open early limb from the last-inside
 * accepted twin. */
static int sa_window_reg_edges(void)
{
  const ivs_stic_params *p = ivs_stic_params_get(SC_PROFILE);
  static const uint32_t want_blocked[SA_REG_LIMBS] = {1u, 0u, 0u, 1u, 1u};
  static const uint32_t want_latch[SA_REG_LIMBS] = {0u, 1u, 1u, 0u, 0u};
  sa_reg_limb limbs[SA_REG_LIMBS];
  uint32_t k;
  if (!sa_window_reg_edges_observe(p, limbs)) {
    ivs_test_diag("could not run the five register-window limbs");
    return IVS_TEST_FAIL;
  }
  for (k = 0u; k < SA_REG_LIMBS; k++) {
    if (limbs[k].blocked_writes != want_blocked[k] || limbs[k].display_latch != want_latch[k] || limbs[k].reg != 0u) {
      ivs_test_diag("limb %u: blocked_writes %u (want %u), display_latch %u (want %u), reg %04X (want 0000)", (unsigned)k,
                    (unsigned)limbs[k].blocked_writes, (unsigned)want_blocked[k], (unsigned)limbs[k].display_latch,
                    (unsigned)want_latch[k], (unsigned)limbs[k].reg);
      return IVS_TEST_FAIL;
    }
  }
  return IVS_TEST_PASS;
}

/* The judge's same-helper control: run the five limbs again under a STACK COPY of the generated row with
 * access_gating_when_off = 0, the test-only broad alternate (no profile selects it). REG_CLOSE does not close the register
 * gate while the display latch is clear under selector 0, so the three limbs the shipped row blocks (before open, at close,
 * after close) must move to accepted, while at open and last inside stay accepted. The shipped row is re-read and asserted
 * unchanged first, so a copy that leaked into the generated row cannot pass. judge-vacuous when the broad alternate does not
 * move the before-open limb; judge-wrong-reason when any other limb is wrong or the shipped row moved. */
static int sa_judge_reg_window_edges(void)
{
  const ivs_stic_params *p = ivs_stic_params_get(SC_PROFILE);
  ivs_stic_params alt;
  static const char *const names[SA_REG_LIMBS] = {"before-open", "at-open", "last-inside", "at-close", "after-close"};
  static const uint32_t want_blocked[SA_REG_LIMBS] = {1u, 0u, 0u, 1u, 1u};
  static const uint32_t want_latch[SA_REG_LIMBS] = {0u, 1u, 1u, 0u, 0u};
  sa_reg_limb shipped[SA_REG_LIMBS];
  sa_reg_limb under[SA_REG_LIMBS];
  uint32_t k;
  if (!sa_window_reg_edges_observe(p, shipped)) {
    ivs_test_diag("judge-wrong-reason: could not observe the shipped row");
    return IVS_TEST_FAIL;
  }
  for (k = 0u; k < SA_REG_LIMBS; k++) {
    if (shipped[k].blocked_writes != want_blocked[k] || shipped[k].display_latch != want_latch[k] ||
        shipped[k].reg != 0u) {
      ivs_test_diag("judge-wrong-reason: the shipped row moved at %s (blocked_writes %u, display_latch %u, reg %04X)",
                    names[k], (unsigned)shipped[k].blocked_writes, (unsigned)shipped[k].display_latch,
                    (unsigned)shipped[k].reg);
      return IVS_TEST_FAIL;
    }
  }
  alt = *p;
  alt.access_gating_when_off = 0u; /* the test-only broad alternate */
  if (!sa_window_reg_edges_observe(&alt, under)) {
    ivs_test_diag("judge-wrong-reason: could not observe the broad alternate");
    return IVS_TEST_FAIL;
  }
  /* before open: the blocked pole must move to accepted under the one moved field. */
  if (under[0].display_latch != 1u || under[0].blocked_writes != 0u) {
    ivs_test_diag("judge-vacuous: the broad alternate did not move the before-open limb (blocked_writes %u, "
                  "display_latch %u)",
                  (unsigned)under[0].blocked_writes, (unsigned)under[0].display_latch);
    return IVS_TEST_FAIL;
  }
  /* at open and last inside stay accepted; at close and after close move to accepted. */
  for (k = 1u; k < SA_REG_LIMBS; k++) {
    if (under[k].display_latch != 1u || under[k].blocked_writes != 0u || under[k].reg != 0u) {
      ivs_test_diag("judge-wrong-reason: the broad alternate did not reach accepted at %s (blocked_writes %u, "
                    "display_latch %u, reg %04X)",
                    names[k], (unsigned)under[k].blocked_writes, (unsigned)under[k].display_latch,
                    (unsigned)under[k].reg);
      return IVS_TEST_FAIL;
    }
  }
  return IVS_TEST_PASS;
}

/* A guest that stores a collision register in the window and then touches the closed regions after the edges. */
static int sa_blocked_reg_read(void)
{
  uint16_t w[SC_PROG_MAX];
  size_t n = 0u;
  ivs_ms_inst x;
  int ok;
  n = sc_w_mvii(w, n, 0u, 0x00AAu);
  n = sc_w_mvo(w, n, 0u, 0x0018u);
  n = sc_w_delay(w, n, SC_DELAY_PAST_REG);
  n = sc_w_mvi(w, n, 0x0018u, 1u);
  n = sc_w_mvo(w, n, 1u, 0x0200u);
  n = sc_w_loop(w, n);
  SC_CHECK(n <= SC_PROG_MAX);
  SC_CHECK(sa_run(&x, w, n, 0u, 40000u));
  /* open it would read FCAA; closed the CPU receives the undriven fill, and the stored word is untouched */
  ok = sa_im(&x)->mem.sysram[0] == SA_FILL && sa_im(&x)->stic.blocked_reads == 1u && sa_im(&x)->mem.stic_reg[0x18] == 0x00AAu;
  ivs_ms_free(&x);
  return ok ? IVS_TEST_PASS : IVS_TEST_FAIL;
}

static int sa_blocked_reg_write(void)
{
  uint16_t w[SC_PROG_MAX];
  size_t n = 0u;
  ivs_ms_inst x;
  int ok;
  n = sc_w_mvii(w, n, 0u, 0x0055u);
  n = sc_w_delay(w, n, SC_DELAY_PAST_REG);
  n = sc_w_mvo(w, n, 0u, 0x0018u);
  n = sc_w_loop(w, n);
  SC_CHECK(sa_run(&x, w, n, 0u, 40000u));
  ok = sa_im(&x)->mem.stic_reg[0x18] == 0u && sa_im(&x)->stic.blocked_writes == 1u && sa_im(&x)->stic.blocked_reads == 0u;
  ivs_ms_free(&x);
  return ok ? IVS_TEST_PASS : IVS_TEST_FAIL;
}

/* A blank out-of-window GRAM read is served from the raw backing and counted by neither counter; with the display armed
 * inside the register window first, the same read is refused and counted. */
static int sa_blocked_gram_read(void)
{
  uint16_t w[SC_PROG_MAX];
  size_t n = 0u;
  ivs_ms_inst x;
  int ok;
  /* blank limb */
  n = sc_w_delay(w, n, SC_DELAY_PAST_GMEM);
  n = sc_w_mvi(w, n, 0x3800u, 1u); /* GRAM read, past the graphics close with the latch clear */
  n = sc_w_mvo(w, n, 1u, 0x0200u);
  n = sc_w_loop(w, n);
  SC_CHECK(n <= SC_PROG_MAX);
  SC_CHECK(sa_run(&x, w, n, 0u, 55000u));
  ok = sa_im(&x)->mem.sysram[0] == sa_im(&x)->mem.gram[0] && sa_im(&x)->stic.blocked_reads == 0u &&
       sa_im(&x)->stic.blocked_writes == 0u;
  ivs_ms_free(&x);
  if (!ok) {
    ivs_test_diag("blank GRAM read was not served from the raw backing");
    return IVS_TEST_FAIL;
  }
  /* display-on limb: the arm inside the register window, then the same read is blocked */
  n = 0u;
  n = sc_w_mvii(w, n, 0u, 0x0000u);
  n = sc_w_mvo(w, n, 0u, 0x0020u);
  n = sc_w_delay(w, n, SC_DELAY_PAST_GMEM);
  n = sc_w_mvi(w, n, 0x3800u, 1u);
  n = sc_w_mvo(w, n, 1u, 0x0200u);
  n = sc_w_loop(w, n);
  SC_CHECK(n <= SC_PROG_MAX);
  SC_CHECK(sa_run(&x, w, n, 0u, 55000u));
  ok = sa_im(&x)->mem.sysram[0] == SA_FILL && sa_im(&x)->stic.blocked_reads == 1u &&
       sa_im(&x)->stic.blocked_writes == 0u;
  ivs_ms_free(&x);
  return ok ? IVS_TEST_PASS : IVS_TEST_FAIL;
}

/* A blank out-of-window nonzero GRAM store lands (backing holds the word, no count); the display-on control arms the
 * display inside the register window first and the same store is dropped and counted (GRAM-04: the display-on window is
 * never widened). */
static int sa_blocked_gram_write(void)
{
  uint16_t w[SC_PROG_MAX];
  size_t n = 0u;
  ivs_ms_inst x;
  int ok;
  /* blank limb */
  n = sc_w_mvii(w, n, 0u, 0x0055u);
  n = sc_w_delay(w, n, SC_DELAY_PAST_GMEM);
  n = sc_w_mvo(w, n, 0u, 0x3800u); /* GRAM write, past the graphics close with the latch clear */
  n = sc_w_loop(w, n);
  SC_CHECK(n <= SC_PROG_MAX);
  SC_CHECK(sa_run(&x, w, n, 0u, 55000u));
  ok = sa_im(&x)->mem.gram[0] == 0x0055u && sa_im(&x)->stic.blocked_writes == 0u &&
       sa_im(&x)->stic.blocked_reads == 0u;
  if (!ok) {
    ivs_test_diag("blank GRAM store did not land (backing %04X, blocked %u)", (unsigned)sa_im(&x)->mem.gram[0],
                  (unsigned)sa_im(&x)->stic.blocked_writes);
  }
  ivs_ms_free(&x);
  if (!ok) {
    return IVS_TEST_FAIL;
  }
  /* display-on limb: the arm inside the register window, then the same store is dropped and counted */
  n = 0u;
  n = sc_w_mvii(w, n, 0u, 0x0000u);
  n = sc_w_mvo(w, n, 0u, 0x0020u);
  n = sc_w_mvii(w, n, 0u, 0x0055u);
  n = sc_w_delay(w, n, SC_DELAY_PAST_GMEM);
  n = sc_w_mvo(w, n, 0u, 0x3800u);
  n = sc_w_loop(w, n);
  SC_CHECK(n <= SC_PROG_MAX);
  SC_CHECK(sa_run(&x, w, n, 0u, 55000u));
  ok = sa_im(&x)->mem.gram[0] == 0u && sa_im(&x)->stic.blocked_writes == 1u &&
       sa_im(&x)->stic.blocked_reads == 0u;
  ivs_ms_free(&x);
  return ok ? IVS_TEST_PASS : IVS_TEST_FAIL;
}

/* The active-display GROM read after the graphics close still returns the undriven fill. */
static int sa_blocked_grom_read(void)
{
  uint16_t w[SC_PROG_MAX];
  size_t n = 0u;
  ivs_ms_inst x;
  int ok;
  n = sc_w_mvii(w, n, 0u, 0x0000u);
  n = sc_w_mvo(w, n, 0u, 0x0020u);
  n = sc_w_delay(w, n, SC_DELAY_PAST_GMEM);
  n = sc_w_mvi(w, n, 0x3000u, 1u);
  n = sc_w_mvo(w, n, 1u, 0x0200u);
  n = sc_w_loop(w, n);
  SC_CHECK(n <= SC_PROG_MAX);
  SC_CHECK(sa_run(&x, w, n, 0u, 55000u));
  ok = sa_im(&x)->mem.sysram[0] == SA_FILL && sa_im(&x)->stic.blocked_reads == 1u &&
       sa_im(&x)->stic.blocked_writes == 0u;
  ivs_ms_free(&x);
  return ok ? IVS_TEST_PASS : IVS_TEST_FAIL;
}

/* A loaded GROM read after the graphics close. While blank the graphics gate is open under the shipped open-while-blank
 * policy (gmem_window_open 1) and the word is served with no blocked count - the policy subsumes D-88 rather than
 * special-casing a GROM read. With the display armed inside the register window the gate is closed and the read returns
 * the undriven fill and is counted. */
static int sa_boot_grom_read(uint32_t display_latch, uint32_t expected_gmem_open, uint16_t expected,
                             uint32_t expected_blocked)
{
  uint16_t w[SC_PROG_MAX];
  size_t n = 0u;
  ivs_ms_inst x;
  ivs_stic_report report = {.struct_size = IVS_STIC_REPORT_V1_SIZE};
  ss_snap before = {0};
  uint16_t copy = 0u;
  uint16_t grom = 0u;
  int ok;
  if (display_latch != 0u) {
    n = sc_w_mvii(w, n, 0u, 0u);
    n = sc_w_mvo(w, n, 0u, 0x0020u);
  }
  n = sc_w_delay(w, n, SC_DELAY_PAST_GMEM);
  n = sc_w_mvi(w, n, 0x3000u, 2u);
  n = sc_w_mvo(w, n, 2u, 0x0200u);
  n = sc_w_loop(w, n);
  SC_CHECK(n <= SC_PROG_MAX);
  SC_CHECK(sa_run(&x, w, n, 0u, 55000u));
  ok = ivs_machine_stic_state(x.m, &report) == IVS_OK && report.frame_index == 0u &&
       report.display_latch == display_latch && report.regs_window_open == 0u &&
       report.gmem_window_open == expected_gmem_open &&
       ss_snap_take(&before, &x) && ivs_machine_peek(x.m, 0x0200u, 1u, &copy) == IVS_OK &&
       ivs_machine_peek(x.m, 0x3000u, 1u, &grom) == IVS_OK && ss_snap_same(&before, &x);
  ivs_test_diag("display=%u gmem_open=%u copy=%04X peek=%04X blocked=%u", (unsigned)report.display_latch,
                (unsigned)report.gmem_window_open, (unsigned)copy, (unsigned)grom, (unsigned)report.blocked_reads);
  ok = ok && copy == expected && grom == expected && report.blocked_reads == expected_blocked;
  ss_snap_free(&before);
  ivs_ms_free(&x);
  return ok ? IVS_TEST_PASS : IVS_TEST_FAIL;
}

static int sa_boot_grom_read_while_blank(void)
{
  int blank = sa_boot_grom_read(0u, 1u, 0x0003u, 0u);
  int active = sa_boot_grom_read(1u, 0u, SA_FILL, 1u);
  return blank == IVS_TEST_PASS && active == IVS_TEST_PASS ? IVS_TEST_PASS : IVS_TEST_FAIL;
}

/* The counters count each refused access of their kind and saturate at 0xFFFFFFFF; GROM and GRAM count with the registers.
 * The primary limb arms the display so every past-window access meets a closed gate and the same 2 read / 3 write counts
 * are exercised; a blank limb proves that a served out-of-window GRAM access increments neither counter. */
static int sa_blocked_counters(void)
{
  uint16_t w[SC_PROG_MAX];
  size_t n = 0u;
  ivs_ms_inst x;
  const ivs_stic_params *p;
  struct ivs_machine *im;
  uint64_t after;
  n = sc_w_loop(w, n);
  SC_CHECK(sc_guest(&x, w, n, 0u));
  im = sa_im(&x);
  p = ivs_stic_params_get(im->profile);
  after = (uint64_t)p->gmem_window_ticks + 100u; /* past both windows */
  /* Blank limb: a GRAM read and a GRAM store past the close are served and increment neither counter. */
  (void)sa_bus(&x, after, IVS_ACC_READ, 0x3800u, 0u);
  (void)sa_bus(&x, after, IVS_ACC_WRITE, 0x3800u, 0x0055u);
  SC_CHECK(im->stic.blocked_reads == 0u && im->stic.blocked_writes == 0u);
  SC_CHECK(im->mem.gram[0] == 0x0055u);
  /* Primary limb: arm the display, then the past-window accesses meet closed gates. */
  SC_CHECK(ivs_machine_reset(x.m, IVS_RESET_POWER_ON) == IVS_OK);
  (void)sa_bus(&x, 0u, IVS_ACC_WRITE, 0x0020u, 0u);
  SC_CHECK(im->stic.display_latch == 1u);
  (void)sa_bus(&x, after, IVS_ACC_READ, 0x0018u, 0u);
  (void)sa_bus(&x, after, IVS_ACC_READ, 0x3800u, 0u);
  (void)sa_bus(&x, after, IVS_ACC_WRITE, 0x0018u, 1u);
  (void)sa_bus(&x, after, IVS_ACC_WRITE, 0x3800u, 1u);
  (void)sa_bus(&x, after, IVS_ACC_WRITE, 0x4018u, 1u);
  SC_CHECK(im->stic.blocked_reads == 2u && im->stic.blocked_writes == 3u);
  im->stic.blocked_reads = 0xFFFFFFFEu;
  im->stic.blocked_writes = 0xFFFFFFFFu;
  (void)sa_bus(&x, after, IVS_ACC_READ, 0x0018u, 0u);
  (void)sa_bus(&x, after, IVS_ACC_READ, 0x0018u, 0u);
  (void)sa_bus(&x, after, IVS_ACC_WRITE, 0x0018u, 1u);
  SC_CHECK(im->stic.blocked_reads == 0xFFFFFFFFu && im->stic.blocked_writes == 0xFFFFFFFFu);
  ivs_ms_free(&x);
  return IVS_TEST_PASS;
}

/* ---- the display-enable strobe ---- */

/* One strobe guest: optional delay, then count strobes of $0020 (or the alias $4020), then a loop; runs to ticks. */
static int sa_strobe(uint32_t delay, uint32_t count, uint32_t addr, uint64_t ticks, uint32_t want_latch,
                     uint32_t want_blocked_writes)
{
  uint16_t w[SC_PROG_MAX];
  size_t n = 0u;
  uint32_t i;
  ivs_ms_inst x;
  int ok;
  n = sc_w_mvii(w, n, 0u, 0x0000u);
  if (delay != 0u) {
    n = sc_w_delay(w, n, delay);
  }
  for (i = 0u; i < count; i++) {
    n = sc_w_mvo(w, n, 0u, addr);
  }
  n = sc_w_loop(w, n);
  SC_CHECK(n <= SC_PROG_MAX);
  SC_CHECK(sa_run(&x, w, n, 0u, ticks));
  ok = sa_im(&x)->stic.display_latch == want_latch && sa_im(&x)->stic.blocked_writes == want_blocked_writes &&
       sa_im(&x)->mem.stic_reg[addr & 0x3Fu] == 0u;
  if (!ok) {
    ivs_test_diag("latch %u blocked_writes %u", (unsigned)sa_im(&x)->stic.display_latch,
                  (unsigned)sa_im(&x)->stic.blocked_writes);
  }
  ivs_ms_free(&x);
  return ok ? IVS_TEST_PASS : IVS_TEST_FAIL;
}

static int sa_enable_in_window(void)
{
  return sa_strobe(0u, 1u, 0x0020u, 600u, 1u, 0u);
}

static int sa_enable_outside(void)
{
  return sa_strobe(SC_DELAY_PAST_REG, 1u, 0x0020u, 40000u, 0u, 1u);
}

static int sa_enable_second(void)
{
  return sa_strobe(0u, 2u, 0x0020u, 600u, 1u, 0u);
}

static int sa_enable_via_alias(void)
{
  return sa_strobe(0u, 1u, 0x4020u, 600u, 1u, 0u);
}

/* The latch is cleared at the next frame start: a strobe in frame 0 is gone once machine time passes the frame end. */
static int sa_enable_latch_cleared(void)
{
  uint16_t w[SC_PROG_MAX];
  size_t n = 0u;
  ivs_ms_inst x;
  const ivs_stic_params *p;
  int ok;
  n = sc_w_mvii(w, n, 0u, 0x0000u);
  n = sc_w_mvo(w, n, 0u, 0x0020u);
  n = sc_w_loop(w, n);
  SC_CHECK(sc_guest(&x, w, n, 0u));
  p = ivs_stic_params_get(sa_im(&x)->profile);
  if (!sc_run_until(&x, 600u) || sa_im(&x)->stic.display_latch != 1u || !sc_run_until(&x, (uint64_t)p->frame_ticks + 100u)) {
    ivs_ms_free(&x);
    return IVS_TEST_FAIL;
  }
  ok = sa_im(&x)->stic.display_latch == 0u && sa_im(&x)->stic.frame_index == 1u;
  ivs_ms_free(&x);
  return ok ? IVS_TEST_PASS : IVS_TEST_FAIL;
}

static int sa_enable_reset_clears(void)
{
  uint16_t w[SC_PROG_MAX];
  size_t n = 0u;
  ivs_ms_inst x;
  int ok;
  n = sc_w_mvii(w, n, 0u, 0x0000u);
  n = sc_w_mvo(w, n, 0u, 0x0020u);
  n = sc_w_loop(w, n);
  SC_CHECK(sa_run(&x, w, n, 0u, 600u));
  ok = sa_im(&x)->stic.display_latch == 1u && ivs_machine_reset(x.m, IVS_RESET_POWER_ON) == IVS_OK &&
       sa_im(&x)->stic.display_latch == 0u && sa_im(&x)->stic.blocked_writes == 0u;
  ivs_ms_free(&x);
  return ok ? IVS_TEST_PASS : IVS_TEST_FAIL;
}

/* ---- the mode select ---- */

static int sa_mode_write_fgbg(void)
{
  uint16_t w[SC_PROG_MAX];
  size_t n = 0u;
  ivs_ms_inst x;
  int ok;
  n = sc_w_mvii(w, n, 0u, 0x0000u);
  n = sc_w_mvi(w, n, 0x0021u, 1u); /* mode becomes Color Stack */
  n = sc_w_loop(w, n);
  SC_CHECK(sa_run(&x, w, n, 0u, 600u));
  ok = sa_im(&x)->stic.mode == 1u;
  ivs_ms_free(&x);
  SC_CHECK(ok);
  n = 0u;
  n = sc_w_mvii(w, n, 0u, 0x0000u);
  n = sc_w_mvi(w, n, 0x0021u, 1u);
  n = sc_w_mvo(w, n, 0u, 0x0021u); /* a write selects Foreground/Background again */
  n = sc_w_loop(w, n);
  SC_CHECK(sa_run(&x, w, n, 0u, 800u));
  ok = sa_im(&x)->stic.mode == 0u && sa_im(&x)->mem.stic_reg[0x21] == 0u;
  ivs_ms_free(&x);
  return ok ? IVS_TEST_PASS : IVS_TEST_FAIL;
}

static int sa_mode_read_cs(void)
{
  uint16_t w[SC_PROG_MAX];
  size_t n = 0u;
  ivs_ms_inst x;
  int ok;
  n = sc_w_mvi(w, n, 0x0021u, 1u);
  n = sc_w_mvo(w, n, 1u, 0x0200u);
  n = sc_w_loop(w, n);
  SC_CHECK(sa_run(&x, w, n, 0u, 600u));
  /* a strobe register has read mask 0: the CPU receives the undriven fill, and the read still selects Color Stack */
  ok = sa_im(&x)->stic.mode == 1u && sa_im(&x)->mem.sysram[0] == SA_FILL && sa_im(&x)->stic.blocked_reads == 0u;
    ivs_ms_free(&x);
  return ok ? IVS_TEST_PASS : IVS_TEST_FAIL;
}

static int sa_mode_read_outside(void)
{
  uint16_t w[SC_PROG_MAX];
  size_t n = 0u;
  ivs_ms_inst x;
  int ok;
  n = sc_w_delay(w, n, SC_DELAY_PAST_REG);
  n = sc_w_mvi(w, n, 0x0021u, 1u);
  n = sc_w_loop(w, n);
  SC_CHECK(sa_run(&x, w, n, 0u, 40000u));
  ok = sa_im(&x)->stic.mode == 0u && sa_im(&x)->stic.blocked_reads == 1u;
  ivs_ms_free(&x);
  return ok ? IVS_TEST_PASS : IVS_TEST_FAIL;
}

const ivs_test_case ivs_stic_access_cases[] = {
    {"stic.alias.write-4000", sa_alias_w4000, NULL},
    {"stic.alias.write-8000", sa_alias_w8000, NULL},
    {"stic.alias.write-C000", sa_alias_wc000, NULL},
    {"stic.alias.read-0040", sa_alias_read_0040, NULL},
    {"stic.alias.read-4021-switches-mode", sa_alias_read_4021_switches, NULL},
    {"stic.alias.read-4021-returns-read-view-value", sa_alias_read_4021_value, NULL},
    {"stic.alias.read-4021-closed-gate-counts-blocked", sa_alias_read_4021_closed, NULL},
    {"stic.alias.read-non-member-granule-neighbour-no-effect", sa_alias_read_neighbour, NULL},
    {"stic.window.applies-when-display-off", sa_window_applies_when_off, NULL},
    {"stic.window.gmem-edges", sa_window_gmem_edges, NULL},
    {"stic.window.reg-edges", sa_window_reg_edges, NULL},
    {"stic.judge.reg-window-edges", sa_judge_reg_window_edges, NULL},
    {"stic.blocked.reg-read", sa_blocked_reg_read, NULL},
    {"stic.blocked.reg-write", sa_blocked_reg_write, NULL},
    {"stic.blocked.gram-read", sa_blocked_gram_read, NULL},
    {"stic.blocked.gram-write", sa_blocked_gram_write, NULL},
    {"stic.blocked.grom-read", sa_blocked_grom_read, NULL},
    {"stic.blocked.counters", sa_blocked_counters, NULL},
    {"stic.boot.grom-read-while-blank", sa_boot_grom_read_while_blank, NULL},
    {"stic.enable.seq.strobe-in-window", sa_enable_in_window, NULL},
    {"stic.enable.seq.strobe-outside-window-dropped", sa_enable_outside, NULL},
    {"stic.enable.seq.second-strobe", sa_enable_second, NULL},
    {"stic.enable.seq.latch-cleared-at-frame-start", sa_enable_latch_cleared, NULL},
    {"stic.enable.seq.reset-clears", sa_enable_reset_clears, NULL},
    {"stic.enable.seq.strobe-via-write-alias", sa_enable_via_alias, NULL},
    {"stic.mode.write-selects-fgbg", sa_mode_write_fgbg, NULL},
    {"stic.mode.read-selects-cs", sa_mode_read_cs, NULL},
    {"stic.mode.read-outside-window-no-effect", sa_mode_read_outside, NULL},
};
const size_t ivs_stic_access_count = sizeof ivs_stic_access_cases / sizeof ivs_stic_access_cases[0];
