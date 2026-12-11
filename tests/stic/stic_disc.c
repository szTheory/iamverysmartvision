/* SPDX-License-Identifier: MIT */
/* Suite stic, family disc (VID-07, plan 19-01; D-54, GUARDRAILS-v0.4 2.6 and 2.7): the rival display-path rules, each as one
 * authored guest whose **one registered observable is machine state**, read at the machine-state seam
 * (`ivs_machine_stic_state`), never a pixel and never a hash of a frame (D-51).
 *
 * The rivals, and the discrepancy row that carries each:
 *   G1  the register-access window length, 2000 CPU cycles against 2900 (C1, field stic.reg_window_cpu_cycles).
 *       Observable: the machine's blocked-write counter for a write to $0020 stamped inside the 2000-to-2900 gap.
 *   G2  whether the access windows apply while the display latch is clear (C94, field stic.access_gating_when_off).
 *       Observable: the blocked-write counter for a write stamped past both window candidates with the latch clear.
 *   G3  whether a READ of $0020 strobes the display (C82, the $0020 READ row of stic.access_effects; C84 bounds it).
 *       Observable: the frame-0 displayed word after a read of $0020 with no write.
 *   G4  whether one strobe sustains the display for more than one frame (C82, the frame-start latch clear).
 *       Observable: the displayed word of frames 0, 1 and 2 after one write that is never re-strobed.
 *
 * Each guest is driven twice, and the two readings are what makes the case a *guard* rather than a fit: the same guest's
 * observable is read again with its own field at the alternate setting, on a STACK COPY of the generated row (the
 * `stic.profile.window-close` precedent: the shipped row is never edited, because the machine rebuilds its bus context
 * from the profile index on every unit and a global edit would make the matrix unreproducible). A case fails unless its
 * observable takes both values, so a guest whose observable cannot move is red rather than vacuously green.
 *
 * The guests are this project's own content: every word is built by the suite's decle builders (`sc_w_*`, stic_progs.c)
 * from the project's own Phase 2 opcode vectors, exactly as `stic_cases.h` derives them, and no byte here is
 * rights-bearing - no EXEC, GROM, cartridge or diagnostic image is read, and nothing third-party is named.
 *
 * The report's key table is closed and carries no STIC counter (`docs/runner.md` `## Report`), so the blocked-write
 * counter has no report line and is read from machine state only. The displayed word is the opposite case: the report's
 * `frame N displayed` clause prints the delivered slot header's IVS_FRAME_F_DISPLAYED bit, which is written from the same
 * `windows_active` word this family reads. `stic.disc.displayed-equivalence` pins that they are one word.
 *
 * The stamp of every access is MEASURED at run time, never derived: `sd_measure` steps the guest unit by unit through the
 * machine's per-unit access trace seam and composes each stamp the way the bus wrapper composes it
 * (`unit_start + offset_cpu_cycles x ticks_per_cpu_cycle + access_strobe_ticks`), which is also the composition the
 * frozen page states for `ivs-inspect trace`'s own `tick=` field (docs/inspection.md). A guest supplies the stamp; the
 * case re-drives that same stamp under a perturbed row.
 *
 * Plan 19-03 adds the sweep that the four guests exist for: `stic.disc.sweep-diagonal` builds all sixteen cells of the
 * four rival fields as stack copies of the generated row and asserts ONE sentence - each guest's registered observable
 * takes its alternate value if and only if the cell sets that guest's own field, whatever the other three bits are -
 * so a guest that moves under two fields is caught by the same comparison that proves the other three diagonal, and
 * `stic.judge.disc-diagonal-two-fields` runs that comparison on G1's observable read the entangled way and is red if it
 * is accepted. The sixteen-cell matrix is one id and not sixteen: written as sixteen expected vectors it would be
 * sixteen fits, and the phase's cost line prices one in-process id. */

#include <stdint.h>
#include <string.h>

#include "ivs/ivs.h"
#include "machine/machine.h"
#include "stic_cases.h"

/* The two register-window candidates the criterion names. The shipped close is the profile's own
 * stic.reg_window_cpu_cycles (2000 CPU cycles, C1); the alternate is the figure its cite names ("SRC-intv-wiki gives
 * about 2900 (the alternate)"), so a case compares the measured stamp against p->reg_window_ticks and against this
 * converted alternate, never against a bare tick literal. */
#define SD_WINDOW_WIDE_CYCLES 2900u

/* G1's delay count. The gap write's stamp is measured at run time; this comment derives only the search start.
 * `sc_w_delay` is 15 x count + 6 cycles (stic_progs.c:65-72); the leading MVII #0, R0 is 8 and the MVO R0, $0020 that
 * carries the write is 11 with the access a couple of cycles into it, so count 149 puts the write near CPU cycle 2251,
 * i.e. tick 9004 at the profile's 4 ticks per CPU cycle - inside the 8000-to-11600 tick gap between the two candidates.
 * The case asserts the relation, so a profile whose time base moved fails rather than silently re-fitting this number. */
#define SD_G1_DELAY 149u

/* A stack copy of the shipped row with the register window at the alternate candidate: the REG_CLOSE event tick and the
 * two recorded forms of the same number move together, and nothing else in the row does. */
static int sd_row_wide(const ivs_stic_params *p, ivs_stic_params *q)
{
  uint32_t i;
  uint32_t idx = p->event_count;
  for (i = 0u; i < p->event_count; i++) {
    if (p->event_kind[i] == IVS_STIC_EV_REG_CLOSE) {
      idx = i;
      break;
    }
  }
  if (idx >= p->event_count) {
    return 0;
  }
  *q = *p;
  q->event_tick[idx] = (uint32_t)SD_WINDOW_WIDE_CYCLES * q->ticks_per_cpu_cycle;
  q->reg_window_cycles = SD_WINDOW_WIDE_CYCLES;
  q->reg_window_ticks = q->event_tick[idx];
  return 1;
}

/* ---- the guests (decle derivations in the style of stic_cases.h) ----
 *   MVII #imm, Rd   02B8 + d, then imm                                    8 cycles
 *   MVO  Rs, addr   0240 + s, then addr (MVO R0, $0020 is 0240 0020)     11 cycles, the write inside it
 *   MVI  addr, Rd   0280 + d, then addr (MVI $0020, R1 is 0281 0020)     10 cycles, the read inside it
 *   DECR R1 / BNZE back  0011 / 022C 0002       the delay loop, 15 x count + 6 cycles over the whole sc_w_delay
 *   B self          0220, 0001                                            9 cycles taken
 */

/* G1, the criterion's own guest: one strobe, at the gap, with the display still off. */
static size_t sd_prog_g1_criterion(uint16_t *w)
{
  size_t n = 0u;
  n = sc_w_mvii(w, n, 0u, 0x0000u); /* $1000 MVII #0, R0        8 cycles */
  n = sc_w_delay(w, n, SD_G1_DELAY); /* $1002 MVII #149,R1; DECR; BNZE   15 x 149 + 6 = 2241 cycles */
  n = sc_w_mvo(w, n, 0u, 0x0020u);   /* $1007 MVO R0, $0020      11 cycles, the gap write */
  return sc_w_loop(w, n);            /* $1009 B self             9 cycles taken */
}

/* G1, the witness: the same delay and the same gap write, with one strobe in front of it, so the display is already on
 * when the gap write lands. The gap write's only remaining trace is then the blocked-write counter, which is the
 * registered observable: with the latch already set the gating alternate's condition is false and the window schedule
 * alone decides the write. */
static size_t sd_prog_g1_witness(uint16_t *w)
{
  size_t n = 0u;
  n = sc_w_mvii(w, n, 0u, 0x0000u); /* $1000 MVII #0, R0        8 cycles */
  n = sc_w_mvo(w, n, 0u, 0x0020u);  /* $1002 MVO R0, $0020      11 cycles, the early strobe */
  n = sc_w_delay(w, n, SD_G1_DELAY); /* $1004 MVII #149,R1; DECR; BNZE   2241 cycles */
  n = sc_w_mvo(w, n, 0u, 0x0020u);   /* $1009 MVO R0, $0020      11 cycles, the gap write */
  return sc_w_loop(w, n);            /* $100B B self */
}

/* G1's committed stand-in: the witness shape with the delay removed, so the "gap" write lands inside the window under
 * both candidates, the blocked count is 0 in both limbs and the guard fails. It is committed code, re-run by
 * `stic.judge.disc-g1-dead` on every gate run, never built and deleted once. */
static size_t sd_prog_g1_dead(uint16_t *w)
{
  size_t n = 0u;
  n = sc_w_mvii(w, n, 0u, 0x0000u); /* $1000 MVII #0, R0        8 cycles */
  n = sc_w_mvo(w, n, 0u, 0x0020u);  /* $1002 MVO R0, $0020      11 cycles, inside the window */
  n = sc_w_mvo(w, n, 0u, 0x0020u);  /* $1004 MVO R0, $0020      11 cycles, inside the window too */
  return sc_w_loop(w, n);           /* $1006 B self */
}

/* ---- the measurement: the guest's own access stamps, composed the way the bus wrapper composes them ---- */

#define SD_HIT_MAX 8u

typedef struct sd_hits {
  size_t n;
  uint64_t stamp[SD_HIT_MAX];
  uint32_t cycle[SD_HIT_MAX];
  uint16_t addr[SD_HIT_MAX]; /* the address the guest actually touched (sd_measure_any records every address) */
  uint8_t write[SD_HIT_MAX]; /* 1 for WRITE/DW, 0 for READ/FETCH: the kind the guest actually made */
} sd_hits;

/* The kind filter of sd_measure: a guest is measured for the accesses its shape implies. SD_ANY measures either kind,
 * which is how G2's and G3's guards run the SAME guard on a stand-in that makes the other kind. */
#define SD_READS 0u
#define SD_WRITES 1u
#define SD_ANY 2u

/* Runs the guest unit by unit to machine time `until` and records the composed stamp of every access of the wanted kind
 * (at the watched address, or at every address when any_addr is set). The composition lives here alone, so the
 * address-any mode shares it rather than growing a second copy. 1 when the guest reached `until`; the caller checks the
 * count, because a guest that never strobes is the dead guest this family must not accept. */
static int sd_measure_at(const uint16_t *w, size_t n, uint32_t kind_filter, uint16_t addr, int any_addr,
                         uint64_t until, sd_hits *h)
{
  const ivs_stic_params *p = ivs_stic_params_get(SC_PROFILE);
  ivs_ms_inst x;
  const struct ivs_machine *im;
  ivs_psg_sink sink;
  uint32_t units = 0u;
  int ok = 0;
  memset(h, 0, sizeof *h);
  if (!sc_guest(&x, w, n, 0u)) {
    return 0;
  }
  im = ivs_machine_from_handle(x.m);
  ivs_psg_sink_init(&sink, NULL, 0u);
  while (im->time_ticks < until && units++ < 40000u) {
    ivs_cp1610_access acc[8];
    ivs_cp1610_result r;
    uint64_t start = im->time_ticks;
    uint32_t j;
    if (ivs_machine_step_unit_trace_internal(x.m, &r, &sink, acc, 8u) != IVS_OK) {
      goto done;
    }
    for (j = 0u; j < r.n_accesses && j < 8u; j++) {
      uint32_t write = acc[j].kind == IVS_ACC_WRITE || acc[j].kind == IVS_ACC_DW;
      if ((kind_filter != SD_ANY && write != kind_filter) || (any_addr == 0 && acc[j].addr != addr) ||
          h->n >= SD_HIT_MAX) {
        continue;
      }
      h->stamp[h->n] = start + (uint64_t)acc[j].offset_cpu_cycles * (uint64_t)p->ticks_per_cpu_cycle +
                       (uint64_t)p->access_strobe_ticks;
      h->cycle[h->n] = (uint32_t)(start / (uint64_t)p->ticks_per_cpu_cycle) + acc[j].offset_cpu_cycles;
      h->addr[h->n] = acc[j].addr;
      h->write[h->n] = (uint8_t)(write != 0u ? 1u : 0u);
      h->n += 1u;
    }
  }
  ok = im->time_ticks >= until;
done:
  ivs_ms_free(&x);
  return ok;
}

static int sd_measure(const uint16_t *w, size_t n, uint32_t kind_filter, uint16_t addr, uint64_t until, sd_hits *h)
{
  return sd_measure_at(w, n, kind_filter, addr, 0, until, h);
}

/* Records every access of the wanted kind at its own address (no address filter), so a guard that must replay both the
 * guest's arm and its tracked store does so in stamp order. */
static int sd_measure_any(const uint16_t *w, size_t n, uint32_t kind_filter, uint64_t until, sd_hits *h)
{
  return sd_measure_at(w, n, kind_filter, 0u, 1, until, h);
}

/* ---- the observation: the same stamps re-driven through the bus wrapper under a chosen row ---- */

/* Builds a machine whose own program never touches $0020 (EIS; B self), so the only accesses to the display-enable
 * strobe are the ones replayed here. */
static int sd_blank(ivs_ms_inst *x)
{
  uint16_t w[SC_PROG_MAX];
  size_t n;
  memset(w, 0, sizeof w);
  n = sc_prog_loop(w, 1u); /* $1000 EIS; $1001 B self - no access to $0020 at all */
  return sc_guest(x, w, n, 0u);
}

/* Replays ONE recorded access through the bus wrapper at the stamp the guest itself measured, with the row q (the
 * cell's row, not the profile's) and the kind the guest actually made. This is the one place the stamp is composed:
 * h->stamp[i] is the instant of the access, so its unit started that many ticks less the strobe offset (the access is
 * offset 0 of its unit). The family's whole claim rests on that composition, so a second copy of it is how a future
 * guest gets mis-stamped while the suite stays green (PLAN-LESSONS lesson 13, applied to the stamp). */
static void sd_replay_one(struct ivs_machine *im, const ivs_stic_params *q, const sd_hits *h, size_t i, uint16_t addr,
                          uint16_t value)
{
  ivs_machine_bus_ctx c;
  ivs_cp1610_access a;
  memset(&c, 0, sizeof c);
  c.m = im;
  c.unit_start_tick = h->stamp[i] - q->access_strobe_ticks; /* the access is offset 0 of its unit */
  c.ticks_per_cpu_cycle = q->ticks_per_cpu_cycle;
  c.psg = ivs_psg_params_get(im->profile);
  c.stic = q;
  c.sink = NULL;
  memset(&a, 0, sizeof a);
  a.kind = h->write[i] != 0u ? IVS_ACC_WRITE : IVS_ACC_READ; /* the kind the guest made, never a hardcoded one */
  a.addr = addr;
  a.data = value; /* the data a served store writes; ignored by a read */
  (void)ivs_machine_bus(&c, &a);
}

/* Replays the first n recorded hits through the bus wrapper with the row q, keeping only those of `filter` kind
 * (SD_READS, SD_WRITES, or SD_ANY for each hit's own kind). SD_ANY is how one guard runs unchanged on a stand-in whose
 * guest makes the other kind of access; the kind always comes from the hit and the address from the caller, so a guest
 * whose observable is read at another address replays the access it measured rather than a plausible substitute. */
static void sd_replay(struct ivs_machine *im, const ivs_stic_params *q, const sd_hits *h, size_t n, uint32_t filter,
                      uint16_t addr, uint16_t value)
{
  size_t i;
  for (i = 0u; i < n && i < h->n; i++) {
    if (filter != SD_ANY && (uint32_t)h->write[i] != filter) {
      continue;
    }
    sd_replay_one(im, q, h, i, addr, value);
  }
}

/* Replays the recorded accesses at their measured stamps under the row q, then catches the STIC up past frame 0's
 * graphics-memory close and reads the stored view. `filter` is the kind of hit to replay (SD_ANY takes each hit's own
 * kind). 1 on success. */
static int sd_observe_x(const ivs_stic_params *q, const sd_hits *h, uint32_t filter, uint16_t addr, uint16_t value,
                        ivs_stic_report *rep, uint16_t *regs)
{
  ivs_ms_inst x;
  struct ivs_machine *im;
  if (!sd_blank(&x)) {
    return 0;
  }
  im = ivs_machine_from_handle_mut(x.m);
  sd_replay(im, q, h, h->n, filter, addr, value);
  ivs_stic_catch_up(q, &im->stic, &im->mem, (uint64_t)q->gmem_window_ticks + 1u, NULL, NULL);
  memset(rep, 0, sizeof *rep);
  rep->struct_size = IVS_STIC_REPORT_V1_SIZE;
  if (ivs_machine_stic_state(x.m, rep) != IVS_OK) {
    ivs_ms_free(&x);
    return 0;
  }
  if (regs != NULL) {
    memcpy(regs, rep->regs, IVS_STIC_REG_COUNT * sizeof regs[0]);
  }
  ivs_ms_free(&x);
  return 1;
}

static int sd_observe(const ivs_stic_params *q, const sd_hits *h, uint32_t filter, uint16_t addr,
                      ivs_stic_report *rep)
{
  return sd_observe_x(q, h, filter, addr, 0u, rep, NULL);
}

/* ---- G1's guard: the witness's blocked counter takes both values under the window field alone ---- */

/* A limb of the guard that failed, one bit each, so the judge can say whether the stand-in failed for the intended
 * reason rather than merely failing. */
#define SD_G1_W_SHIPPED 0x01u /* the witness's blocked count is not 1 at the shipped window */
#define SD_G1_W_WIDE 0x02u    /* the witness's blocked count is not 0 at the alternate window */
#define SD_G1_C_SHIPPED 0x04u /* the criterion guest's displayed word is not 0 at the shipped window */
#define SD_G1_C_WIDE 0x08u    /* the criterion guest's displayed word is not 1 at the alternate window */
#define SD_G1_BROKEN 0x10u    /* a guest did not strobe $0020 the number of times its shape implies */

/* Runs G1's two-limb guard on `witness` (the real witness, or the committed stand-in) and returns the failing limbs.
 * 0 means the guard passed. */
static uint32_t sd_guard_g1(const uint16_t *witness, size_t witness_n, uint32_t *w_blocked, uint32_t *c_displayed)
{
  const ivs_stic_params *p = ivs_stic_params_get(SC_PROFILE);
  uint16_t crit[SC_PROG_MAX];
  size_t crit_n;
  ivs_stic_params wide;
  sd_hits wh;
  sd_hits ch;
  ivs_stic_report wr;
  ivs_stic_report cr;
  uint32_t bad = 0u;
  crit_n = sd_prog_g1_criterion(crit);
  if (!sd_row_wide(p, &wide)) {
    return SD_G1_BROKEN;
  }
  /* the criterion's guest strobes once; the witness (and its stand-in) strobes twice */
  if (!sd_measure(crit, crit_n, SD_WRITES, 0x0020u, p->frame_ticks, &ch) || ch.n != 1u) {
    return SD_G1_BROKEN;
  }
  if (!sd_measure(witness, witness_n, SD_WRITES, 0x0020u, p->frame_ticks, &wh) || wh.n != 2u) {
    return SD_G1_BROKEN;
  }
  /* the criterion's gap: strictly inside the 2000-to-2900 window, computed from the profile's own parameters */
  if (!(ch.stamp[0] > (uint64_t)p->reg_window_ticks &&
        ch.stamp[0] < (uint64_t)SD_WINDOW_WIDE_CYCLES * (uint64_t)p->ticks_per_cpu_cycle)) {
    ivs_test_diag("criterion stamp %llu is not strictly inside (%llu, %llu)", (unsigned long long)ch.stamp[0],
                  (unsigned long long)p->reg_window_ticks,
                  (unsigned long long)((uint64_t)SD_WINDOW_WIDE_CYCLES * p->ticks_per_cpu_cycle));
    return SD_G1_BROKEN;
  }
  /* the two limbs, each read twice: the shipped row first, then the alternate candidate */
  if (!sd_observe(p, &wh, 1u, 0x0020u, &wr)) {
    return SD_G1_BROKEN;
  }
  *w_blocked = wr.blocked_writes;
  if (wr.blocked_writes != 1u) {
    bad |= SD_G1_W_SHIPPED;
  }
  if (!sd_observe(&wide, &wh, 1u, 0x0020u, &wr)) {
    return SD_G1_BROKEN;
  }
  if (wr.blocked_writes != 0u) {
    bad |= SD_G1_W_WIDE;
  }
  if (!sd_observe(p, &ch, 1u, 0x0020u, &cr)) {
    return SD_G1_BROKEN;
  }
  *c_displayed = cr.windows_active;
  if (cr.windows_active != 0u) {
    bad |= SD_G1_C_SHIPPED;
  }
  if (!sd_observe(&wide, &ch, 1u, 0x0020u, &cr)) {
    return SD_G1_BROKEN;
  }
  if (cr.windows_active != 1u) {
    bad |= SD_G1_C_WIDE;
  }
  return bad;
}

/* G1's case. The criterion's own guest gives frame 0 displayed = no at the shipped window and yes at the alternate, which
 * is the criterion's stated observation; the witness gives a blocked count of 1 at the shipped window and 0 at the
 * alternate, which is the registered one. The two readings are the coupling, measured: the displayed word moves under the
 * window field, so it can never be a witness for one field, while the counter does not move with the pre-latch. */
static int sd_g1_window(void)
{
  const ivs_stic_params *p = ivs_stic_params_get(SC_PROFILE);
  uint16_t wit[SC_PROG_MAX];
  uint16_t crit[SC_PROG_MAX];
  size_t wit_n;
  size_t crit_n;
  uint32_t blocked = 0u;
  uint32_t displayed = 0u;
  uint32_t bad;
  ivs_stic_params open;
  sd_hits ch;
  sd_hits wh;
  ivs_stic_report r;
  wit_n = sd_prog_g1_witness(wit);
  crit_n = sd_prog_g1_criterion(crit);
  bad = sd_guard_g1(wit, wit_n, &blocked, &displayed);
  if (bad != 0u) {
    ivs_test_diag("G1 guard failed: limbs 0x%02X (witness blocked %u, criterion displayed %u)", (unsigned)bad,
                  (unsigned)blocked, (unsigned)displayed);
    return IVS_TEST_FAIL;
  }
  /* The coupling, measured in the case rather than asserted in a comment: a latch-clear access inside the gap is exactly
   * what the gating alternate unblocks, so the criterion guest's displayed word moves under the gating field as well as
   * under the window field - it can never be a witness for one field. The witness's counter does not move, because with
   * the display already on the gating alternate's condition ("the latch is clear") is false and the window schedule alone
   * decides the write. That is why the counter is the registered observable and the displayed word is not. */
  open = *p;
  open.access_gating_when_off = 0u;
  SC_CHECK(sd_measure(crit, crit_n, SD_WRITES, 0x0020u, p->frame_ticks, &ch) && ch.n == 1u);
  SC_CHECK(sd_measure(wit, wit_n, SD_WRITES, 0x0020u, p->frame_ticks, &wh) && wh.n == 2u);
  SC_CHECK(sd_observe(&open, &ch, 1u, 0x0020u, &r));
  if (r.windows_active != 1u) {
    ivs_test_diag("gating alternate: the criterion guest's displayed word is %u, not 1 (blocked %u)",
                  (unsigned)r.windows_active, (unsigned)r.blocked_writes);
    return IVS_TEST_FAIL;
  }
  SC_CHECK(sd_observe(&open, &wh, 1u, 0x0020u, &r));
  if (r.blocked_writes != 1u) {
    ivs_test_diag("gating alternate: the witness's blocked count is %u, not 1 (displayed %u)",
                  (unsigned)r.blocked_writes, (unsigned)r.windows_active);
    return IVS_TEST_FAIL;
  }
  return IVS_TEST_PASS;
}

/* G1's judge: the same guard, run on the committed degenerate guest. It passes only when the guard fails, and only when
 * it fails on the witness limbs - a guard that also failed the criterion limbs would be failing for a reason the
 * stand-in does not name. */
static int sd_judge_g1_dead(void)
{
  uint16_t dead[SC_PROG_MAX];
  size_t dead_n;
  uint32_t blocked = 0u;
  uint32_t displayed = 0u;
  uint32_t bad;
  dead_n = sd_prog_g1_dead(dead);
  bad = sd_guard_g1(dead, dead_n, &blocked, &displayed);
  if (bad == 0u) {
    ivs_test_diag("judge-vacuous: the guard passed on the stand-in (blocked %u, displayed %u)", (unsigned)blocked,
                  (unsigned)displayed);
    return IVS_TEST_FAIL;
  }
  if ((bad & (SD_G1_W_SHIPPED | SD_G1_W_WIDE)) == 0u || (bad & (SD_G1_C_SHIPPED | SD_G1_C_WIDE | SD_G1_BROKEN)) != 0u) {
    ivs_test_diag("judge-wrong-reason: limbs 0x%02X (blocked %u, displayed %u)", (unsigned)bad, (unsigned)blocked,
                  (unsigned)displayed);
    return IVS_TEST_FAIL;
  }
  return IVS_TEST_PASS;
}

/* ---- the displayed-word equivalence (research O2, settled by pinning instead of by choosing) ---- */

/* The two readings of one word, each with the machine time it was read at. The equivalence is an *instant* equality: at
 * one instant `windows_active` equals "the display latch is non-zero". Two readings taken at different instants are not
 * the same claim even when their values agree, which is the mistake this pair of ticks exists to catch. */
typedef struct sd_words {
  uint32_t displayed;
  uint64_t displayed_tick;
  uint32_t latch;
  uint64_t latch_tick;
} sd_words;

#define SD_EQ_OK 0u
#define SD_EQ_INSTANT 1u /* the two words were not read at the same machine time */
#define SD_EQ_VALUE 2u   /* at the same instant the two words disagree */

/* The guard: 0 when the pair is the equivalence, else the reason it is not. */
static uint32_t sd_equiv_guard(const sd_words *w)
{
  if (w->displayed_tick != w->latch_tick) {
    return SD_EQ_INSTANT;
  }
  if (w->displayed != (w->latch != 0u ? 1u : 0u)) {
    return SD_EQ_VALUE;
  }
  return SD_EQ_OK;
}

/* Re-drives the write at its measured stamp under the row q, catches the STIC up to tick `at` and reads both words
 * there, so both carry the same instant. */
static int sd_words_at(const ivs_stic_params *q, const sd_hits *h, uint64_t at, sd_words *w)
{
  ivs_ms_inst x;
  struct ivs_machine *im;
  ivs_stic_report rep;
  if (!sd_blank(&x)) {
    return 0;
  }
  im = ivs_machine_from_handle_mut(x.m);
  sd_replay(im, q, h, h->n, SD_WRITES, 0x0020u, 0u);
  ivs_stic_catch_up(q, &im->stic, &im->mem, at, NULL, NULL);
  memset(&rep, 0, sizeof rep);
  rep.struct_size = IVS_STIC_REPORT_V1_SIZE;
  if (ivs_machine_stic_state(x.m, &rep) != IVS_OK) {
    ivs_ms_free(&x);
    return 0;
  }
  w->displayed = rep.windows_active;
  w->displayed_tick = at;
  w->latch = rep.display_latch;
  w->latch_tick = at;
  ivs_ms_free(&x);
  return 1;
}

/* The committed stand-in: the same two words, from two different instants. `windows_active` is read at the
 * graphics-memory window close of frame 0 and the display latch after the next frame start's clear, which is the
 * plausible mistake - on the shipped row both values are 0, so a guard that compared values would accept the pair. */
static int sd_equiv_dead(const ivs_stic_params *q, const sd_hits *h, sd_words *w)
{
  ivs_ms_inst x;
  struct ivs_machine *im;
  ivs_stic_report rep;
  if (!sd_blank(&x)) {
    return 0;
  }
  im = ivs_machine_from_handle_mut(x.m);
  sd_replay(im, q, h, h->n, SD_WRITES, 0x0020u, 0u);
  /* first instant: the graphics-memory window close of frame 0 */
  ivs_stic_catch_up(q, &im->stic, &im->mem, (uint64_t)q->gmem_window_ticks, NULL, NULL);
  memset(&rep, 0, sizeof rep);
  rep.struct_size = IVS_STIC_REPORT_V1_SIZE;
  if (ivs_machine_stic_state(x.m, &rep) != IVS_OK) {
    ivs_ms_free(&x);
    return 0;
  }
  w->displayed = rep.windows_active;
  w->displayed_tick = (uint64_t)q->gmem_window_ticks;
  /* second instant: after the next frame start has cleared the latch */
  ivs_stic_catch_up(q, &im->stic, &im->mem, (uint64_t)q->frame_ticks, NULL, NULL);
  memset(&rep, 0, sizeof rep);
  rep.struct_size = IVS_STIC_REPORT_V1_SIZE;
  if (ivs_machine_stic_state(x.m, &rep) != IVS_OK) {
    ivs_ms_free(&x);
    return 0;
  }
  w->latch = rep.display_latch;
  w->latch_tick = (uint64_t)q->frame_ticks;
  ivs_ms_free(&x);
  return 1;
}

/* `stic.disc.displayed-equivalence`: `windows_active` at the graphics-memory window close equals whether the display
 * latch is non-zero at that same instant, in both polarities - both zero on the shipped row (the gap write is blocked),
 * both one on the alternate window (the same write lands). The other two readings of the same word are the delivered
 * slot header's IVS_FRAME_F_DISPLAYED bit, already held by `video.slot.displayed-flag-follows-latch`, and the runner's
 * `frame N displayed` line, which prints that bit (runner/report.c). The report's key table is closed and carries no
 * blocked-write counter, so this family reads machine state and the report line is a rendering of one of them. */
static int sd_displayed_equivalence(void)
{
  const ivs_stic_params *p = ivs_stic_params_get(SC_PROFILE);
  uint16_t crit[SC_PROG_MAX];
  size_t crit_n;
  ivs_stic_params wide;
  sd_hits ch;
  sd_words w;
  crit_n = sd_prog_g1_criterion(crit);
  SC_CHECK(sd_row_wide(p, &wide));
  SC_CHECK(sd_measure(crit, crit_n, SD_WRITES, 0x0020u, p->frame_ticks, &ch));
  SC_CHECK(ch.n == 1u);
  /* polarity 1: the shipped row, where the write is blocked and both words are zero */
  SC_CHECK(sd_words_at(p, &ch, (uint64_t)p->gmem_window_ticks, &w));
  if (sd_equiv_guard(&w) != SD_EQ_OK) {
    ivs_test_diag("shipped: displayed %u at %llu, latch %u at %llu (reason %u)", (unsigned)w.displayed,
                  (unsigned long long)w.displayed_tick, (unsigned)w.latch, (unsigned long long)w.latch_tick,
                  (unsigned)sd_equiv_guard(&w));
    return IVS_TEST_FAIL;
  }
  if (w.displayed != 0u || w.latch != 0u) {
    ivs_test_diag("shipped: the write was not blocked (displayed %u, latch %u)", (unsigned)w.displayed,
                  (unsigned)w.latch);
    return IVS_TEST_FAIL;
  }
  /* polarity 2: the alternate window, where the same write lands and both words are one */
  SC_CHECK(sd_words_at(&wide, &ch, (uint64_t)wide.gmem_window_ticks, &w));
  if (sd_equiv_guard(&w) != SD_EQ_OK) {
    ivs_test_diag("alternate: displayed %u at %llu, latch %u at %llu (reason %u)", (unsigned)w.displayed,
                  (unsigned long long)w.displayed_tick, (unsigned)w.latch, (unsigned long long)w.latch_tick,
                  (unsigned)sd_equiv_guard(&w));
    return IVS_TEST_FAIL;
  }
  if (w.displayed != 1u || w.latch != 1u) {
    ivs_test_diag("alternate: the write did not land (displayed %u, latch %u)", (unsigned)w.displayed,
                  (unsigned)w.latch);
    return IVS_TEST_FAIL;
  }
  return IVS_TEST_PASS;
}

/* The equivalence's judge: the same guard on the committed stand-in, which supplies its two words from two different
 * instants. It passes only when the guard rejects the pair, and only when it rejects it for the instant - a guard that
 * rejected the values would not be testing the claim. */
static int sd_judge_equivalence_dead(void)
{
  const ivs_stic_params *p = ivs_stic_params_get(SC_PROFILE);
  uint16_t crit[SC_PROG_MAX];
  size_t crit_n;
  sd_hits ch;
  sd_words w;
  uint32_t reason;
  crit_n = sd_prog_g1_criterion(crit);
  SC_CHECK(sd_measure(crit, crit_n, SD_WRITES, 0x0020u, p->frame_ticks, &ch));
  SC_CHECK(ch.n == 1u);
  SC_CHECK(sd_equiv_dead(p, &ch, &w));
  reason = sd_equiv_guard(&w);
  if (reason == SD_EQ_OK) {
    ivs_test_diag("judge-vacuous: the guard accepted a pair read at %llu and %llu (displayed %u, latch %u)",
                  (unsigned long long)w.displayed_tick, (unsigned long long)w.latch_tick, (unsigned)w.displayed,
                  (unsigned)w.latch);
    return IVS_TEST_FAIL;
  }
  if (reason != SD_EQ_INSTANT) {
    ivs_test_diag("judge-wrong-reason: reason %u (displayed %u at %llu, latch %u at %llu)", (unsigned)reason,
                  (unsigned)w.displayed, (unsigned long long)w.displayed_tick, (unsigned)w.latch,
                  (unsigned long long)w.latch_tick);
    return IVS_TEST_FAIL;
  }
  return IVS_TEST_PASS;
}

/* ---- G2: whether the access windows apply while the display latch is clear (C94) ---- */

/* G2's delay: `sc_w_delay(200)` is 3006 cycles, so with the leading MVII and the MVO's own offset the write is stamped
 * past 2900 CPU cycles and still short of the graphics-memory close at 3780 - the criterion's "outside both window
 * candidates", asserted as a relation in the case and never written as a tick literal. */
#define SD_G2_DELAY 200u
/* G2 writes a stored register (not the write-only $0020 strobe) whose write mask keeps bits ($0018 keeps 03FF), so the
 * observable can be the stored backing as well as the blocked counter. The value is nonzero to distinguish a served
 * store from the power-on zero a refused one leaves. */
#define SD_G2_ADDR 0x0018u
#define SD_G2_VALUE 0x00A5u

/* G2, the criterion's guest: one write to a stored register stamped past both window candidates, with the latch clear. */
static size_t sd_prog_g2(uint16_t *w)
{
  size_t n = 0u;
  n = sc_w_mvii(w, n, 0u, SD_G2_VALUE); /* $1000 MVII #$00A5, R0     8 cycles */
  n = sc_w_delay(w, n, SD_G2_DELAY);    /* $1002 MVII #200,R1; DECR; BNZE   3006 cycles */
  n = sc_w_mvo(w, n, 0u, SD_G2_ADDR);   /* $1007 MVO R0, $0018      11 cycles, past both candidates */
  return sc_w_loop(w, n);               /* $1009 B self */
}

/* G2's committed stand-in: the write lands inside the window, so it is served under both settings and the guard fails. */
static size_t sd_prog_g2_dead(uint16_t *w)
{
  size_t n = 0u;
  n = sc_w_mvii(w, n, 0u, SD_G2_VALUE); /* $1000 MVII #$00A5, R0     8 cycles */
  n = sc_w_mvo(w, n, 0u, SD_G2_ADDR);   /* $1002 MVO R0, $0018      11 cycles, inside the window */
  return sc_w_loop(w, n);               /* $1004 B self */
}

/* A stack copy with the gating member at 0: the windows are open while the display is off. */
static void sd_row_gating_open(const ivs_stic_params *p, ivs_stic_params *q)
{
  *q = *p;
  q->access_gating_when_off = 0u;
}

#define SD_G2_SHIPPED 0x01u /* the shipped row did not block the counter AND leave the backing 0 */
#define SD_G2_OPEN 0x02u    /* the gating alternate did not serve the counter AND store the backing */
#define SD_G2_BROKEN 0x04u  /* the guest did not write the tracked register exactly once */

/* G2's guard: the blocked-write counter AND the stored backing take both values under the gating field alone. The
 * backing is read from the report's register file, so a guard that watched only the counter would not catch a rule that
 * unblocks the count while still dropping the store. 0 means it passed. */
static uint32_t sd_guard_g2(const uint16_t *guest, size_t guest_n, uint32_t *shipped, uint32_t *open_count,
                            uint16_t *shipped_backing, uint16_t *open_backing)
{
  const ivs_stic_params *p = ivs_stic_params_get(SC_PROFILE);
  ivs_stic_params open;
  sd_hits h;
  ivs_stic_report r;
  uint32_t bad = 0u;
  sd_row_gating_open(p, &open);
  if (!sd_measure(guest, guest_n, SD_WRITES, SD_G2_ADDR, p->frame_ticks, &h) || h.n != 1u) {
    return SD_G2_BROKEN;
  }
  if (!sd_observe_x(p, &h, 1u, SD_G2_ADDR, SD_G2_VALUE, &r, NULL)) {
    return SD_G2_BROKEN;
  }
  *shipped = r.blocked_writes;
  *shipped_backing = r.regs[SD_G2_ADDR];
  if (r.blocked_writes != 1u || r.regs[SD_G2_ADDR] != 0x0000u) {
    bad |= SD_G2_SHIPPED;
  }
  if (!sd_observe_x(&open, &h, 1u, SD_G2_ADDR, SD_G2_VALUE, &r, NULL)) {
    return SD_G2_BROKEN;
  }
  *open_count = r.blocked_writes;
  *open_backing = r.regs[SD_G2_ADDR];
  if (r.blocked_writes != 0u || r.regs[SD_G2_ADDR] != SD_G2_VALUE) {
    bad |= SD_G2_OPEN;
  }
  return bad;
}

/* G2's case. The report's key table is closed and carries no STIC counter, so this observable has no report line at all -
 * it is read from `ivs_machine_stic_state` and nowhere else. The default is one blocked write with the backing 0: the
 * write is outside the window and the closed register gate drops it. With the test-only gating alternate (selector 0)
 * the register gate stays open while blank, so the counter is 0 and the backing holds the value. */
static int sd_g2_gating(void)
{
  uint16_t w[SC_PROG_MAX];
  size_t n = sd_prog_g2(w);
  const ivs_stic_params *p = ivs_stic_params_get(SC_PROFILE);
  uint32_t shipped = 0u;
  uint32_t open_count = 0u;
  uint16_t shipped_backing = 0u;
  uint16_t open_backing = 0u;
  uint32_t bad;
  sd_hits h;
  /* the criterion's "outside both window candidates": past the alternate and short of the graphics-memory close, both
   * converted from the profile's own parameters */
  SC_CHECK(sd_measure(w, n, SD_WRITES, SD_G2_ADDR, p->frame_ticks, &h) && h.n == 1u);
  if (!(h.stamp[0] > (uint64_t)SD_WINDOW_WIDE_CYCLES * (uint64_t)p->ticks_per_cpu_cycle &&
        h.stamp[0] < (uint64_t)p->gmem_window_ticks)) {
    ivs_test_diag("G2 stamp %llu is not strictly inside (%llu, %llu)", (unsigned long long)h.stamp[0],
                  (unsigned long long)((uint64_t)SD_WINDOW_WIDE_CYCLES * p->ticks_per_cpu_cycle),
                  (unsigned long long)p->gmem_window_ticks);
    return IVS_TEST_FAIL;
  }
  bad = sd_guard_g2(w, n, &shipped, &open_count, &shipped_backing, &open_backing);
  if (bad != 0u) {
    ivs_test_diag("G2 guard failed: limbs 0x%02X (shipped %u backing %04X, gating alternate %u backing %04X)",
                  (unsigned)bad, (unsigned)shipped, (unsigned)shipped_backing, (unsigned)open_count,
                  (unsigned)open_backing);
    return IVS_TEST_FAIL;
  }
  return IVS_TEST_PASS;
}

static int sd_judge_g2_dead(void)
{
  uint16_t w[SC_PROG_MAX];
  size_t n = sd_prog_g2_dead(w);
  uint32_t shipped = 0u;
  uint32_t open_count = 0u;
  uint16_t shipped_backing = 0u;
  uint16_t open_backing = 0u;
  uint32_t bad = sd_guard_g2(w, n, &shipped, &open_count, &shipped_backing, &open_backing);
  if (bad == 0u) {
    ivs_test_diag("judge-vacuous: the guard passed on the stand-in (shipped %u backing %04X, gating alternate %u "
                  "backing %04X)",
                  (unsigned)shipped, (unsigned)shipped_backing, (unsigned)open_count, (unsigned)open_backing);
    return IVS_TEST_FAIL;
  }
  if ((bad & SD_G2_SHIPPED) == 0u || (bad & (SD_G2_OPEN | SD_G2_BROKEN)) != 0u) {
    ivs_test_diag("judge-wrong-reason: limbs 0x%02X (shipped %u backing %04X, gating alternate %u backing %04X)",
                  (unsigned)bad, (unsigned)shipped, (unsigned)shipped_backing, (unsigned)open_count,
                  (unsigned)open_backing);
    return IVS_TEST_FAIL;
  }
  return IVS_TEST_PASS;
}

/* ---- G3: whether a READ of $0020 strobes the display (C82, bounded by C84) ---- */

/* G3, the criterion's guest: one READ of $0020, stamped inside both window candidates, and no write at all. */
static size_t sd_prog_g3(uint16_t *w)
{
  size_t n = 0u;
  n = sc_w_mvii(w, n, 0u, 0x0000u); /* $1000 MVII #0, R0        8 cycles */
  n = sc_w_mvi(w, n, 0x0020u, 1u);  /* $1002 MVI $0020, R1      10 cycles, the read */
  return sc_w_loop(w, n);           /* $1004 B self */
}

/* G3's committed stand-in: a WRITE of $0020 instead of a read, so both settings display and the guard fails. */
static size_t sd_prog_g3_dead(uint16_t *w)
{
  size_t n = 0u;
  n = sc_w_mvii(w, n, 0u, 0x0000u); /* $1000 MVII #0, R0        8 cycles */
  n = sc_w_mvo(w, n, 0u, 0x0020u);  /* $1002 MVO R0, $0020      11 cycles, a write where the guest reads */
  return sc_w_loop(w, n);           /* $1004 B self */
}

/* A stack copy with the $0020 READ row of stic.access_effects carrying the arm effect: the third rival field's parameter
 * is that row, not a member, because the row already exists in the profile with the effect `none`. */
static int sd_row_read_arms(const ivs_stic_params *p, ivs_stic_params *q)
{
  uint32_t i;
  uint32_t found = 0u;
  *q = *p;
  for (i = 0u; i < q->effect_count; i++) {
    if ((uint32_t)q->effect_access[i] == IVS_STIC_ACCESS_READ && (uint32_t)q->effect_addr[i] == 0x0020u) {
      q->effect_code[i] = IVS_STIC_EFFECT_ARM;
      found = 1u;
    }
  }
  return (int)found;
}

#define SD_G3_SHIPPED 0x01u /* the read displayed frame 0 at the shipped row */
#define SD_G3_ARMED 0x02u   /* the read did not display frame 0 under the arming row */
#define SD_G3_BROKEN 0x04u  /* the guest did not touch $0020 the way its shape implies */

/* G3's guard: the frame-0 displayed word takes both values under the $0020 READ row alone. 0 means it passed. */
static uint32_t sd_guard_g3(const uint16_t *guest, size_t guest_n, uint32_t *shipped, uint32_t *armed)
{
  const ivs_stic_params *p = ivs_stic_params_get(SC_PROFILE);
  ivs_stic_params arms;
  sd_hits h;
  ivs_stic_report r;
  uint32_t bad = 0u;
  if (!sd_row_read_arms(p, &arms)) {
    return SD_G3_BROKEN;
  }
  if (!sd_measure(guest, guest_n, SD_ANY, 0x0020u, p->frame_ticks, &h) || h.n != 1u) {
    return SD_G3_BROKEN;
  }
  if (!sd_observe_x(p, &h, SD_ANY, 0x0020u, 0u, &r, NULL)) {
    return SD_G3_BROKEN;
  }
  *shipped = r.windows_active;
  if (r.windows_active != 0u) {
    bad |= SD_G3_SHIPPED;
  }
  if (!sd_observe_x(&arms, &h, SD_ANY, 0x0020u, 0u, &r, NULL)) {
    return SD_G3_BROKEN;
  }
  *armed = r.windows_active;
  if (r.windows_active != 1u) {
    bad |= SD_G3_ARMED;
  }
  return bad;
}

/* G3's case, and C84's three limbs in the same comparison. The default is "not displayed": a read has no effect, because
 * the profile's $0020 READ row carries `none` (rule STIC-R15). The guard's second limb sets that row's effect on a stack
 * copy, which is the whole of the third rival field. The three further limbs are what the exact-address READ match must
 * not have swallowed: the read leaves the register file unchanged; a read of $0040 has no effect even on the arming row,
 * because a match that also armed on a mirrored address is a defect the diagonal would never catch; and a read of $4021
 * still switches Color Stack mode, because the mode-select limb is what the exact-address match keeps. */
static int sd_g3_read(void)
{
  const ivs_stic_params *p = ivs_stic_params_get(SC_PROFILE);
  uint16_t w[SC_PROG_MAX];
  size_t n = sd_prog_g3(w);
  uint32_t shipped = 0u;
  uint32_t armed = 0u;
  uint32_t bad = sd_guard_g3(w, n, &shipped, &armed);
  ivs_stic_params arms;
  sd_hits h;
  sd_hits none;
  ivs_stic_report r;
  uint16_t before[IVS_STIC_REG_COUNT];
  uint16_t after[IVS_STIC_REG_COUNT];
  if (bad != 0u) {
    ivs_test_diag("G3 guard failed: limbs 0x%02X (shipped %u, arming row %u)", (unsigned)bad, (unsigned)shipped,
                  (unsigned)armed);
    return IVS_TEST_FAIL;
  }
  SC_CHECK(sd_row_read_arms(p, &arms));
  SC_CHECK(sd_measure(w, n, SD_READS, 0x0020u, p->frame_ticks, &h) && h.n == 1u);
  memset(&none, 0, sizeof none);
  /* limb 1: the read leaves the register file exactly as power-on left it */
  SC_CHECK(sd_observe_x(p, &none, 0u, 0x0020u, 0u, &r, before));
  SC_CHECK(sd_observe_x(p, &h, 0u, 0x0020u, 0u, &r, after));
  if (memcmp(before, after, sizeof before) != 0) {
    ivs_test_diag("the read of $0020 changed the register file");
    return IVS_TEST_FAIL;
  }
  /* limb 2: a read of $0040 has no effect, even with the $0020 READ row arming - C84's stated default */
  SC_CHECK(sd_observe(&arms, &h, 0u, 0x0040u, &r));
  if (r.windows_active != 0u || r.mode != 0u) {
    ivs_test_diag("a read of $0040 had an effect (displayed %u, mode %u)", (unsigned)r.windows_active,
                  (unsigned)r.mode);
    return IVS_TEST_FAIL;
  }
  /* limb 3: a read of $4021 still selects Color Stack mode - the register-index limb the exact match must not swallow */
  SC_CHECK(sd_observe(p, &h, 0u, 0x4021u, &r));
  if (r.mode != IVS_STIC_MODE_COLOR_STACK) {
    ivs_test_diag("a read of $4021 did not select Color Stack mode (mode %u)", (unsigned)r.mode);
    return IVS_TEST_FAIL;
  }
  return IVS_TEST_PASS;
}

static int sd_judge_g3_dead(void)
{
  uint16_t w[SC_PROG_MAX];
  size_t n = sd_prog_g3_dead(w);
  uint32_t shipped = 0u;
  uint32_t armed = 0u;
  uint32_t bad = sd_guard_g3(w, n, &shipped, &armed);
  if (bad == 0u) {
    ivs_test_diag("judge-vacuous: the guard passed on the stand-in (shipped %u, arming row %u)", (unsigned)shipped,
                  (unsigned)armed);
    return IVS_TEST_FAIL;
  }
  if ((bad & SD_G3_SHIPPED) == 0u || (bad & (SD_G3_ARMED | SD_G3_BROKEN)) != 0u) {
    ivs_test_diag("judge-wrong-reason: limbs 0x%02X (shipped %u, arming row %u)", (unsigned)bad, (unsigned)shipped,
                  (unsigned)armed);
    return IVS_TEST_FAIL;
  }
  return IVS_TEST_PASS;
}

/* ---- G4: whether one strobe sustains the display for more than one frame (C82) ---- */

/* G4, the criterion's guest: one write to $0020 inside both windows, never re-strobed. */
static size_t sd_prog_g4(uint16_t *w)
{
  size_t n = 0u;
  n = sc_w_mvii(w, n, 0u, 0x0000u); /* $1000 MVII #0, R0        8 cycles */
  n = sc_w_mvo(w, n, 0u, 0x0020u);  /* $1002 MVO R0, $0020      11 cycles, inside the window */
  return sc_w_loop(w, n);           /* $1004 B self, forever */
}

/* G4's committed stand-in: re-strobes every frame, so both rules give (yes, yes, yes) and the guard fails. The delay is
 * 15 x 995 + 6 = 14931 cycles, just under the 14934-cycle frame, so the three strobes land in frames 0, 1 and 2. */
static size_t sd_prog_g4_dead(uint16_t *w)
{
  size_t n = 0u;
  n = sc_w_mvii(w, n, 0u, 0x0000u); /* $1000 MVII #0, R0        8 cycles */
  n = sc_w_mvo(w, n, 0u, 0x0020u);  /* $1002 MVO R0, $0020      frame 0 */
  n = sc_w_delay(w, n, 995u);       /* $1004 14931 cycles */
  n = sc_w_mvo(w, n, 0u, 0x0020u);  /* $1009 MVO R0, $0020      frame 1 */
  n = sc_w_delay(w, n, 995u);       /* $100B 14931 cycles */
  n = sc_w_mvo(w, n, 0u, 0x0020u);  /* $1010 MVO R0, $0020      frame 2 */
  return sc_w_loop(w, n);           /* $1012 B self */
}

/* A stack copy with the latch member at 0: the latch persists across frame starts. */
static void sd_row_latch_persists(const ivs_stic_params *p, ivs_stic_params *q)
{
  *q = *p;
  q->display_latch_cleared_each_frame = 0u;
}

/* The displayed word at each of the first three graphics-memory window closes, so the observable is a three-element
 * vector and not a scalar. 1 on success. */
static int sd_g4_vector(const ivs_stic_params *q, const sd_hits *h, uint32_t v[3])
{
  ivs_ms_inst x;
  struct ivs_machine *im;
  ivs_stic_report rep;
  size_t i = 0u;
  uint32_t k;
  if (!sd_blank(&x)) {
    return 0;
  }
  im = ivs_machine_from_handle_mut(x.m);
  for (k = 0u; k < 3u; k++) {
    uint64_t at = (uint64_t)k * (uint64_t)q->frame_ticks + (uint64_t)q->gmem_window_ticks;
    /* every write stamped at or before this frame's close is replayed first, then the close is read: one ascending pass,
     * so a guest that re-strobes cannot move the cursor past an earlier close before that close has been read */
    for (; i < h->n && h->stamp[i] <= at; i++) {
      sd_replay_one(im, q, h, i, 0x0020u, 0u);
    }
    ivs_stic_catch_up(q, &im->stic, &im->mem, at, NULL, NULL);
    memset(&rep, 0, sizeof rep);
    rep.struct_size = IVS_STIC_REPORT_V1_SIZE;
    if (ivs_machine_stic_state(x.m, &rep) != IVS_OK) {
      ivs_ms_free(&x);
      return 0;
    }
    v[k] = rep.windows_active;
  }
  ivs_ms_free(&x);
  return 1;
}

#define SD_G4_SHIPPED 0x01u /* the shipped vector is not (yes, no, no) */
#define SD_G4_PERSIST 0x02u /* the persist vector is not (yes, yes, yes) */
#define SD_G4_BROKEN 0x04u  /* the guest did not strobe, or the vector could not be read */

/* G4's guard: the three-element displayed vector takes both values under the latch field alone. 0 means it passed. */
static uint32_t sd_guard_g4(const uint16_t *guest, size_t guest_n, uint32_t shipped[3], uint32_t persist[3])
{
  const ivs_stic_params *p = ivs_stic_params_get(SC_PROFILE);
  ivs_stic_params keep;
  sd_hits h;
  sd_row_latch_persists(p, &keep);
  if (!sd_measure(guest, guest_n, SD_WRITES, 0x0020u, 3u * (uint64_t)p->frame_ticks, &h) || h.n == 0u) {
    return SD_G4_BROKEN;
  }
  if (!sd_g4_vector(p, &h, shipped) || !sd_g4_vector(&keep, &h, persist)) {
    return SD_G4_BROKEN;
  }
  /* a guest that stops inside frame 0 cannot distinguish the two rules: fail with a diagnostic, never pass on a partial
   * vector. One strobe in frame 0 is enough for the shipped rule, so the requirement is on the reading, not on the count. */
  if (shipped[0] != 1u && persist[0] != 1u) {
    ivs_test_diag("G4 could not read a displayed frame 0 at all (shipped %u %u %u, persist %u %u %u)",
                  (unsigned)shipped[0], (unsigned)shipped[1], (unsigned)shipped[2], (unsigned)persist[0],
                  (unsigned)persist[1], (unsigned)persist[2]);
    return SD_G4_BROKEN;
  }
  {
    uint32_t bad = 0u;
    if (shipped[0] != 1u || shipped[1] != 0u || shipped[2] != 0u) {
      bad |= SD_G4_SHIPPED;
    }
    if (persist[0] != 1u || persist[1] != 1u || persist[2] != 1u) {
      bad |= SD_G4_PERSIST;
    }
    return bad;
  }
}

/* G4's case. The default is (yes, no, no): one strobe displays the frame it lands in and the frame start clears the
 * latch. The alternate is (yes, yes, yes): the latch persists until something else clears it. */
static int sd_g4_latch(void)
{
  uint16_t w[SC_PROG_MAX];
  size_t n = sd_prog_g4(w);
  uint32_t shipped[3] = {0u, 0u, 0u};
  uint32_t persist[3] = {0u, 0u, 0u};
  uint32_t bad = sd_guard_g4(w, n, shipped, persist);
  if (bad != 0u) {
    ivs_test_diag("G4 guard failed: limbs 0x%02X (shipped %u %u %u, persist %u %u %u)", (unsigned)bad,
                  (unsigned)shipped[0], (unsigned)shipped[1], (unsigned)shipped[2], (unsigned)persist[0],
                  (unsigned)persist[1], (unsigned)persist[2]);
    return IVS_TEST_FAIL;
  }
  return IVS_TEST_PASS;
}

static int sd_judge_g4_dead(void)
{
  uint16_t w[SC_PROG_MAX];
  size_t n = sd_prog_g4_dead(w);
  uint32_t shipped[3] = {0u, 0u, 0u};
  uint32_t persist[3] = {0u, 0u, 0u};
  uint32_t bad = sd_guard_g4(w, n, shipped, persist);
  if (bad == 0u) {
    ivs_test_diag("judge-vacuous: the guard passed on the stand-in (shipped %u %u %u, persist %u %u %u)",
                  (unsigned)shipped[0], (unsigned)shipped[1], (unsigned)shipped[2], (unsigned)persist[0],
                  (unsigned)persist[1], (unsigned)persist[2]);
    return IVS_TEST_FAIL;
  }
  if ((bad & SD_G4_SHIPPED) == 0u || (bad & (SD_G4_PERSIST | SD_G4_BROKEN)) != 0u) {
    ivs_test_diag("judge-wrong-reason: limbs 0x%02X (shipped %u %u %u, persist %u %u %u)", (unsigned)bad,
                  (unsigned)shipped[0], (unsigned)shipped[1], (unsigned)shipped[2], (unsigned)persist[0],
                  (unsigned)persist[1], (unsigned)persist[2]);
    return IVS_TEST_FAIL;
  }
  return IVS_TEST_PASS;
}

/* ---- the sixteen-cell sweep (plan 19-03, VID-07 criterion 2) ---- */

/* The four rival fields, one bit each. A cell is a four-bit number: bit 0 the register-window length, bit 1 the gating
 * rule, bit 2 the $0020 READ row's effect, bit 3 the latch sustain rule; a bit SET means "the alternate setting". */
#define SD_FIELD_WINDOW 0u
#define SD_FIELD_GATING 1u
#define SD_FIELD_READ 2u
#define SD_FIELD_LATCH 3u
#define SD_CELLS 16u

/* The index of the first event of `kind`, or p->event_count when the row carries none. */
static uint32_t sd_event_index(const ivs_stic_params *p, uint8_t kind)
{
  uint32_t i;
  for (i = 0u; i < p->event_count; i++) {
    if (p->event_kind[i] == kind) {
      return i;
    }
  }
  return p->event_count;
}

/* Builds cell `cell` as a STACK COPY of the shipped row and nothing else - the `stic.profile.window-close` mechanism,
 * generalised to four bits. It returns 0 when a row it must perturb has no such member, event or effect row, so a field
 * that stops being reachable is a red case rather than a silent no-op (research Pitfall 1: sweeping a field that
 * produces no parameter passes trivially). Nothing here writes to the profile index, to a global or to a const row: the
 * machine rebuilds its bus context from the profile index on every unit, so a cell that edited the profile would leave
 * every later cell comparing against its own predecessor and the matrix would be unreproducible. */
static int sd_cell(const ivs_stic_params *p, ivs_stic_params *out, uint32_t cell)
{
  uint32_t idx;
  uint32_t i;
  uint32_t found = 0u;
  *out = *p;
  if ((cell & (1u << SD_FIELD_WINDOW)) != 0u) {
    idx = sd_event_index(p, IVS_STIC_EV_REG_CLOSE);
    if (idx >= p->event_count) {
      return 0;
    }
    out->event_tick[idx] = (uint32_t)SD_WINDOW_WIDE_CYCLES * out->ticks_per_cpu_cycle;
    out->reg_window_cycles = SD_WINDOW_WIDE_CYCLES;
    out->reg_window_ticks = out->event_tick[idx];
  }
  if ((cell & (1u << SD_FIELD_GATING)) != 0u) {
    if (out->access_gating_when_off == 0u) {
      return 0; /* already at the alternate: the field is not reachable as a parameter */
    }
    out->access_gating_when_off = 0u;
  }
  if ((cell & (1u << SD_FIELD_READ)) != 0u) {
    for (i = 0u; i < out->effect_count; i++) {
      if ((uint32_t)out->effect_access[i] == IVS_STIC_ACCESS_READ && (uint32_t)out->effect_addr[i] == 0x0020u) {
        out->effect_code[i] = IVS_STIC_EFFECT_ARM;
        found = 1u;
      }
    }
    if (found == 0u) {
      return 0;
    }
  }
  if ((cell & (1u << SD_FIELD_LATCH)) != 0u) {
    if (out->display_latch_cleared_each_frame == 0u) {
      return 0;
    }
    out->display_latch_cleared_each_frame = 0u;
  }
  return 1;
}

/* How one guest's registered observable is read. G4's observable is a three-element vector and is encoded as
 * (v0 << 2) | (v1 << 1) | v2, so every guest's reading is one number and the matrix is one comparison. */
#define SD_OBS_BLOCKED 0u    /* ivs_stic_report.blocked_writes */
#define SD_OBS_DISPLAYED 1u  /* ivs_stic_report.windows_active, the frame-0 displayed word */
#define SD_OBS_DISPLAYED3 2u /* the displayed word at the first three graphics-memory closes */

/* One guest of the sweep: its own field, the program, the kind and count of its $0020 accesses, the horizon its
 * observation needs, and the two values 19-01's observable table recorded for it. `default_v` and `alternate_v` are the
 * values that guest's own guard already asserts on the shipped row and on its one-field reversal; the sweep does not
 * invent them, it requires every cell to agree with the rule "alternate if and only if this guest's own bit is set". */
typedef struct sd_guest {
  const char *name;
  uint32_t field;
  size_t (*prog)(uint16_t *w);
  uint8_t is_write;
  uint32_t frames;
  size_t accesses;
  uint8_t obs;
  uint16_t addr; /* the address the guest touches: measured and replayed here, never a fixed 0x0020 */
  uint32_t default_v;
  uint32_t alternate_v;
} sd_guest;

static const sd_guest sd_guests[] = {
    {"G1", SD_FIELD_WINDOW, sd_prog_g1_witness, 1u, 1u, 2u, SD_OBS_BLOCKED, 0x0020u, 1u, 0u},
    {"G2", SD_FIELD_GATING, sd_prog_g2, 1u, 1u, 1u, SD_OBS_BLOCKED, SD_G2_ADDR, 1u, 0u},
    {"G3", SD_FIELD_READ, sd_prog_g3, 0u, 1u, 1u, SD_OBS_DISPLAYED, 0x0020u, 0u, 1u},
    {"G4", SD_FIELD_LATCH, sd_prog_g4, 1u, 3u, 1u, SD_OBS_DISPLAYED3, 0x0020u, 4u, 7u},
};

/* Reads one guest's registered observable under the row q, encoded as one number. 0 on success. */
static int sd_observe_guest(const ivs_stic_params *q, const sd_guest *g, const sd_hits *h, uint32_t *v)
{
  ivs_stic_report r;
  uint32_t vec[3];
  switch (g->obs) {
    case SD_OBS_BLOCKED:
      if (!sd_observe(q, h, g->is_write != 0u ? 1u : 0u, g->addr, &r)) {
        return 0;
      }
      *v = r.blocked_writes;
      return 1;
    case SD_OBS_DISPLAYED:
      if (!sd_observe(q, h, g->is_write != 0u ? 1u : 0u, g->addr, &r)) {
        return 0;
      }
      *v = r.windows_active;
      return 1;
    default:
      if (!sd_g4_vector(q, h, vec)) {
        return 0;
      }
      *v = (vec[0] << 2) | (vec[1] << 1) | vec[2];
      return 1;
  }
}

/* Why the diagonal did not hold. FOREIGN is the one the stand-in judge must produce: a guest took its alternate value in
 * a cell that does not set its own field, so it moves under a field that is not its own and must be re-derived. */
#define SD_DIAG_OK 0u
#define SD_DIAG_FOREIGN 1u /* a guest moved under a field that is not its own */
#define SD_DIAG_MASKED 2u  /* a guest did not move under its own field */
#define SD_DIAG_NEITHER 3u /* a guest's observable is neither its default nor its alternate */
#define SD_DIAG_BROKEN 4u  /* a cell could not be built, or a guest did not make the accesses its shape implies */

typedef struct sd_diag {
  uint32_t reason;
  uint32_t cell;
  uint32_t bits;
  const char *guest;
  uint32_t observed;
  uint32_t expected;
} sd_diag;

/* The diagonal, as ONE comparison over sixteen cells: each guest's registered observable takes its alternate value if and
 * only if the cell sets that guest's own field, whatever the other three bits are. Comparing against a literal table of
 * sixteen expected vectors would be sixteen fits; this is one rule, so a guest that moves under two fields is caught by
 * the same sentence that proves the other three diagonal. `masks`, when not NULL, receives per guest the sixteen-bit mask
 * of the cells in which its alternate value was observed (the readable form of the matrix). 0 when the diagonal holds. */
static uint32_t sd_diagonal(const sd_guest *guests, size_t n_guests, uint16_t *masks, sd_diag *d)
{
  const ivs_stic_params *p = ivs_stic_params_get(SC_PROFILE);
  size_t g;
  uint32_t cell;
  memset(d, 0, sizeof *d);
  for (g = 0u; g < n_guests; g++) {
    const sd_guest *gs = &guests[g];
    uint16_t prog[SC_PROG_MAX];
    size_t n = gs->prog(prog);
    sd_hits h;
    if (masks != NULL) {
      masks[g] = 0u;
    }
    if (!sd_measure(prog, n, gs->is_write != 0u ? SD_WRITES : SD_READS, gs->addr,
                    (uint64_t)gs->frames * (uint64_t)p->frame_ticks, &h) ||
        h.n != gs->accesses) {
      d->reason = SD_DIAG_BROKEN;
      d->guest = gs->name;
      return d->reason;
    }
    for (cell = 0u; cell < SD_CELLS; cell++) {
      ivs_stic_params q;
      uint32_t own = (cell >> gs->field) & 1u;
      uint32_t expect = own != 0u ? gs->alternate_v : gs->default_v;
      uint32_t v = 0u;
      if (!sd_cell(p, &q, cell)) {
        d->reason = SD_DIAG_BROKEN;
        d->cell = cell;
        d->bits = cell & 0x0Fu;
        d->guest = gs->name;
        return d->reason;
      }
      if (!sd_observe_guest(&q, gs, &h, &v)) {
        d->reason = SD_DIAG_BROKEN;
        d->cell = cell;
        d->bits = cell & 0x0Fu;
        d->guest = gs->name;
        return d->reason;
      }
      if (masks != NULL && v == gs->alternate_v) {
        masks[g] |= (uint16_t)(1u << cell);
      }
      if (v == expect) {
        continue;
      }
      d->cell = cell;
      d->bits = cell & 0x0Fu;
      d->guest = gs->name;
      d->observed = v;
      d->expected = expect;
      if (own == 0u && v == gs->alternate_v) {
        d->reason = SD_DIAG_FOREIGN;
      } else if (own != 0u && v == gs->default_v) {
        d->reason = SD_DIAG_MASKED;
      } else {
        d->reason = SD_DIAG_NEITHER;
      }
      return d->reason;
    }
  }
  return SD_DIAG_OK;
}

/* `stic.disc.sweep-diagonal`: one id, sixteen cells, one comparison. Each guest's decisive stamps are MEASURED from the
 * guest itself (the same `sd_measure` the guest cases use), then every cell re-drives that access sequence through the
 * hand-built bus context with `c.stic` set to the cell's stack-copied row, and the guest's registered observable is read.
 * The diagnostic on a break names the cell, the four bits, the guest and the observed value, so a break is one line. On
 * success one line per guest carries the sixteen-bit mask of the cells in which its alternate value was observed: for a
 * diagonal guest that mask is exactly the cells with its own bit set, which is the matrix in one number. */
static int sd_sweep_diagonal(void)
{
  sd_diag d;
  uint16_t mask[sizeof sd_guests / sizeof sd_guests[0]];
  size_t g;
  uint32_t reason = sd_diagonal(sd_guests, sizeof sd_guests / sizeof sd_guests[0], mask, &d);
  if (reason != SD_DIAG_OK) {
    ivs_test_diag("sweep-diagonal: reason %u at cell %u (bits 0x%X) guest %s observed %u expected %u",
                  (unsigned)reason, (unsigned)d.cell, (unsigned)d.bits, d.guest != NULL ? d.guest : "?",
                  (unsigned)d.observed, (unsigned)d.expected);
    return IVS_TEST_FAIL;
  }
  for (g = 0u; g < sizeof sd_guests / sizeof sd_guests[0]; g++) {
    ivs_test_diag("sweep-diagonal: %s field %u mask 0x%04X default %u alternate %u", sd_guests[g].name,
                  (unsigned)sd_guests[g].field, (unsigned)mask[g], (unsigned)sd_guests[g].default_v,
                  (unsigned)sd_guests[g].alternate_v);
  }
  return IVS_TEST_PASS;
}

/* `stic.judge.disc-diagonal-two-fields`: the committed stand-in that makes the diagonal falsifiable. It runs the SAME
 * comparison with G1's observable read the entangled way - the criterion's single-strobe guest, whose frame-0 displayed
 * word also moves when the gating field flips, which is the 19-01 measurement that made the blocked counter G1's
 * registered witness - and passes only when the comparison rejects it for that reason. `judge-vacuous` when the
 * comparison accepts a guest that moves under two fields; `judge-wrong-reason` when it fails for any other reason. */
static int sd_judge_diagonal_two_fields(void)
{
  static const sd_guest entangled = {"G1-criterion", SD_FIELD_WINDOW, sd_prog_g1_criterion, 1u, 1u, 1u,
                                     SD_OBS_DISPLAYED, 0x0020u, 0u, 1u};
  sd_diag d;
  uint32_t reason = sd_diagonal(&entangled, 1u, NULL, &d);
  if (reason == SD_DIAG_OK) {
    ivs_test_diag("judge-vacuous: the diagonal accepted a guest that moves under two fields");
    return IVS_TEST_FAIL;
  }
  if (reason != SD_DIAG_FOREIGN) {
    ivs_test_diag("judge-wrong-reason: reason %u at cell %u (bits 0x%X) guest %s observed %u expected %u",
                  (unsigned)reason, (unsigned)d.cell, (unsigned)d.bits, d.guest != NULL ? d.guest : "?",
                  (unsigned)d.observed, (unsigned)d.expected);
    return IVS_TEST_FAIL;
  }
  ivs_test_diag("judge: the diagonal rejected the entangled guest at cell %u (bits 0x%X), observed %u",
                (unsigned)d.cell, (unsigned)d.bits, (unsigned)d.observed);
  return IVS_TEST_PASS;
}

/* ---- the stored-word witness (GRAM-02/03/04, D60-08, D61-03, D61-05) ---- */

/* The GRAM card 26 row 0 word and the nonzero value written to it. The value must be nonzero so a served store
 * ($0080) can never be confused with the power-on-zeroed backing ($0000) that a dropped store leaves. */
#define SD_GRAM_STORE_ADDR 0x38D0u /* card 26 row 0: gram[(26 * 8) + 0] = gram[208] */
#define SD_GRAM_STORE_INDEX (26u * 8u)
#define SD_GRAM_STORE_VALUE 0x0080u

/* The second, content-agnostic card: card 31 row 5 at $3800 + 31 * 8 + 5 = $38FD with a different byte pattern. The
 * address and the backing index are both derived from the GRAM card formula, never from a title or a capture. */
#define SD_GRAM_STORE2_CARD 31u
#define SD_GRAM_STORE2_ROW 5u
#define SD_GRAM_STORE2_ADDR ((uint16_t)(0x3800u + (SD_GRAM_STORE2_CARD * 8u) + SD_GRAM_STORE2_ROW))
#define SD_GRAM_STORE2_INDEX ((uint32_t)(SD_GRAM_STORE2_CARD * 8u + SD_GRAM_STORE2_ROW))
#define SD_GRAM_STORE2_VALUE 0x002Au

/* The delay count. `sc_w_delay(count)` is 15 x count + 6 cycles; the leading MVII is 8 and the SDBD/MVII that loads the
 * high address into R3 is a dozen more, so count 300 puts the MVO@ well past the graphics-memory close (3780 CPU cycles
 * on the profile) and far short of the frame end (14934 cycles). The cases assert the relation against the profile's own
 * gmem_window_ticks, frame_ticks and ticks_per_cpu_cycle, never against a tick literal. */
#define SD_GRAM_STORE_DELAY 300u

/* The positive guest: load a NONZERO value into R0, delay until the graphics-memory window has closed (the display latch
 * is never strobed, so it is clear throughout), then store it to the parameterised GRAM word. This is the OPPOSITE of G2,
 * whose write is stamped short of gmem_window_ticks: here the store is stamped past it. */
static size_t sd_prog_gram_store_to(uint16_t *w, uint16_t value, uint16_t addr)
{
  size_t n = 0u;
  n = sc_w_mvii(w, n, 0u, value);             /* $1000 MVII #value, R0     8 cycles */
  n = sc_w_delay(w, n, SD_GRAM_STORE_DELAY);  /* 15 x 300 + 6 = 4506 cycles, past the gmem close */
  n = sc_w_mvo(w, n, 0u, addr);               /* MVO@ R0, R3 into the GRAM word, out of window */
  return sc_w_loop(w, n);
}

/* The judge's stand-in: the guest arms the display itself (a $0020 write inside the register window) before the
 * out-of-window store, so replaying the guest's own accesses makes the store drop on the blank limb as well. A guard that
 * replayed only the store would lose the arm and accept this stand-in; the judge catches exactly that vacuity. */
static size_t sd_prog_gram_store_armed(uint16_t *w)
{
  size_t n = 0u;
  n = sc_w_mvii(w, n, 0u, 0x0000u);
  n = sc_w_mvo(w, n, 0u, 0x0020u);            /* arm the display inside the register window */
  n = sc_w_mvii(w, n, 0u, SD_GRAM_STORE_VALUE);
  n = sc_w_delay(w, n, SD_GRAM_STORE_DELAY);
  n = sc_w_mvo(w, n, 0u, SD_GRAM_STORE_ADDR); /* the same out-of-window store, now with the display on */
  return sc_w_loop(w, n);
}

/* What one replay leaves behind: the raw GRAM backing word and the blocked-write counter, read at the same instant. */
typedef struct sd_gram_obs {
  uint16_t word;   /* im->mem.gram[SD_GRAM_STORE_INDEX]: the pure backing, not the gate-sensitive assert-mem read path */
  uint32_t blocked; /* im->stic.blocked_writes */
} sd_gram_obs;

/* 1 when any recorded hit touched addr (used to tell whether the guest armed the display itself). */
static int sd_hits_touch(const sd_hits *h, uint16_t addr)
{
  size_t i;
  for (i = 0u; i < h->n; i++) {
    if (h->addr[i] == addr) {
      return 1;
    }
  }
  return 0;
}

/* Replays every recorded access at its own measured stamp and address, carrying store_value only to the tracked store
 * and 0 to any other (the guest's arm). This is what makes the guard replay the guest's own $0020 arm instead of a
 * caller-supplied address. */
static void sd_replay_recorded(struct ivs_machine *im, const ivs_stic_params *q, const sd_hits *h,
                               uint16_t store_addr, uint16_t store_value)
{
  size_t i;
  for (i = 0u; i < h->n; i++) {
    sd_replay_one(im, q, h, i, h->addr[i], h->addr[i] == store_addr ? store_value : 0u);
  }
}

/* Replays the recorded accesses through the bus wrapper under the row q (optionally injecting a $0020 arm at a stamp
 * inside the register window), then reads BOTH the stored backing word and the blocked-write counter. The blank limb
 * replays the guest's own accesses only; the display-on limb injects an arm only when the guest did not arm itself. */
static int sd_observe_gram_store(const ivs_stic_params *q, const sd_hits *h, uint16_t store_addr, uint16_t store_value,
                                 uint32_t store_index, uint32_t inject_arm, sd_gram_obs *o)
{
  ivs_ms_inst x;
  struct ivs_machine *im;
  sd_hits arm;
  if (!sd_blank(&x)) {
    return 0;
  }
  im = ivs_machine_from_handle_mut(x.m);
  if (inject_arm != 0u) {
    memset(&arm, 0, sizeof arm);
    arm.n = 1u;
    arm.stamp[0] = q->access_strobe_ticks; /* unit 0: inside the register window */
    arm.write[0] = 1u;
    arm.addr[0] = 0x0020u;
    sd_replay_one(im, q, &arm, 0u, 0x0020u, 0u);
  }
  sd_replay_recorded(im, q, h, store_addr, store_value);
  o->word = im->mem.gram[store_index];
  o->blocked = im->stic.blocked_writes;
  ivs_ms_free(&x);
  return 1;
}

/* One bit per limb a stand-in may fail, so the judge can say whether the guard failed for the intended reason. */
#define SD_GRAM_STORE_LANDS 0x01u  /* blank limb: the backing is not the stored value, or the counter is not 0 */
#define SD_GRAM_STORE_DROPS 0x02u  /* display-on limb: the backing is not 0, or the counter is not 1 */
#define SD_GRAM_STORE_BROKEN 0x04u /* the guest did not make exactly one store at the tracked address */

/* The guard, 0 when it passed. Blank limb: under the shipped open-while-blank row the guest's own out-of-window store
 * lands (backing == store_value) and nothing is counted. Display-on limb: the same store, with the display armed, drops
 * (backing 0) and is counted (1). Both limbs replay the guest's own accesses, so the arm is observed, not assumed. */
static uint32_t sd_guard_gram_store(const uint16_t *guest, size_t guest_n, uint16_t store_addr, uint16_t store_value,
                                    uint32_t store_index, sd_gram_obs *blank, sd_gram_obs *on)
{
  const ivs_stic_params *p = ivs_stic_params_get(SC_PROFILE);
  sd_hits h;
  uint32_t stores = 0u;
  uint32_t bad = 0u;
  size_t i;
  if (!sd_measure_any(guest, guest_n, SD_WRITES, p->frame_ticks, &h)) {
    return SD_GRAM_STORE_BROKEN;
  }
  for (i = 0u; i < h.n; i++) {
    if (h.addr[i] == store_addr) {
      stores++;
    }
  }
  if (stores != 1u) {
    return SD_GRAM_STORE_BROKEN;
  }
  if (!sd_observe_gram_store(p, &h, store_addr, store_value, store_index, 0u, blank)) {
    return SD_GRAM_STORE_BROKEN;
  }
  if (!sd_observe_gram_store(p, &h, store_addr, store_value, store_index,
                             sd_hits_touch(&h, 0x0020u) != 0 ? 0u : 1u, on)) {
    return SD_GRAM_STORE_BROKEN;
  }
  if (!(blank->word == store_value && blank->blocked == 0u)) {
    bad |= SD_GRAM_STORE_LANDS;
  }
  if (!(on->word == 0u && on->blocked == 1u)) {
    bad |= SD_GRAM_STORE_DROPS;
  }
  return bad;
}

/* The positive case on one GRAM word: measure the store's stamp (past the graphics close, short of the frame), then run
 * the guard. Both `stic.disc.gram-store` and the second-card case call this with different card-derived parameters. */
static int sd_gram_store_check(uint16_t store_addr, uint32_t store_index, uint16_t store_value)
{
  const ivs_stic_params *p = ivs_stic_params_get(SC_PROFILE);
  uint16_t w[SC_PROG_MAX];
  size_t n = sd_prog_gram_store_to(w, store_value, store_addr);
  sd_hits h;
  sd_gram_obs blank;
  sd_gram_obs on;
  uint32_t bad;
  memset(&blank, 0, sizeof blank);
  memset(&on, 0, sizeof on);
  SC_CHECK(sd_measure(w, n, SD_WRITES, store_addr, p->frame_ticks, &h) && h.n == 1u);
  /* the OPPOSITE of G2's `stamp < gmem_window_ticks`: here the store is stamped PAST the close and short of the frame */
  if (!(h.stamp[0] > (uint64_t)p->gmem_window_ticks && h.stamp[0] < (uint64_t)p->frame_ticks &&
        h.cycle[0] > (uint32_t)(p->gmem_window_ticks / p->ticks_per_cpu_cycle))) {
    ivs_test_diag("gram-store stamp %llu (cycle %u) is not past the gmem close (%llu ticks, %u cycles) and short of the "
                  "frame (%llu ticks)",
                  (unsigned long long)h.stamp[0], (unsigned)h.cycle[0], (unsigned long long)p->gmem_window_ticks,
                  (unsigned)(p->gmem_window_ticks / p->ticks_per_cpu_cycle), (unsigned long long)p->frame_ticks);
    return IVS_TEST_FAIL;
  }
  bad = sd_guard_gram_store(w, n, store_addr, store_value, store_index, &blank, &on);
  if (bad != 0u) {
    ivs_test_diag("gram-store guard failed at %04X: limbs 0x%02X (blank word %04X blocked %u, display-on word %04X "
                  "blocked %u)",
                  (unsigned)store_addr, (unsigned)bad, (unsigned)blank.word, (unsigned)blank.blocked, (unsigned)on.word,
                  (unsigned)on.blocked);
    return IVS_TEST_FAIL;
  }
  if (blank.word != store_value || blank.blocked != 0u) {
    ivs_test_diag("gram-store blank limb did not land at %04X (word %04X blocked %u)", (unsigned)store_addr,
                  (unsigned)blank.word, (unsigned)blank.blocked);
    return IVS_TEST_FAIL;
  }
  return IVS_TEST_PASS;
}

/* `stic.disc.gram-store`: the positive guest stores a nonzero word past the graphics-memory window with the latch clear.
 * Under the shipped open-while-blank row the store lands (backing $0080, counter 0); with the display armed the same
 * store drops (backing $0000, counter 1). Both limbs are read from machine state (the raw `mem.gram[]` backing and
 * `stic.blocked_writes`), never from a pixel or a hash, and the stamp is checked against the profile's own parameters. */
static int sd_gram_store_case(void)
{
  return sd_gram_store_check(SD_GRAM_STORE_ADDR, (uint32_t)SD_GRAM_STORE_INDEX, SD_GRAM_STORE_VALUE);
}

/* `stic.disc.gram-store-second-card`: the same guard on a different card number and byte pattern, derived from the GRAM
 * card formula (card 31 row 5 is $38FD, backing 253), never from a title. It proves the fix is content-agnostic. */
static int sd_gram_store_second_card_case(void)
{
  SC_CHECK(SD_GRAM_STORE2_ADDR == (uint16_t)(0x3800u + SD_GRAM_STORE2_CARD * 8u + SD_GRAM_STORE2_ROW));
  SC_CHECK(SD_GRAM_STORE2_INDEX == (uint32_t)(SD_GRAM_STORE2_CARD * 8u + SD_GRAM_STORE2_ROW));
  SC_CHECK(SD_GRAM_STORE2_ADDR != SD_GRAM_STORE_ADDR && SD_GRAM_STORE2_VALUE != SD_GRAM_STORE_VALUE);
  return sd_gram_store_check(SD_GRAM_STORE2_ADDR, SD_GRAM_STORE2_INDEX, SD_GRAM_STORE2_VALUE);
}

/* `stic.judge.disc-gram-store-dead`: the guard on a stand-in that arms the display itself before its out-of-window store.
 * The blank limb replays that arm, so the store drops and the guard fails on the lands limb; the display-on limb holds.
 * It is red if the guard passes (vacuous - exactly what a guard replaying only the store would do), fails on the wrong
 * limb, or could not find the store (BROKEN). */
static int sd_judge_gram_store_dead(void)
{
  uint16_t w[SC_PROG_MAX];
  size_t n = sd_prog_gram_store_armed(w);
  sd_gram_obs blank;
  sd_gram_obs on;
  uint32_t bad;
  memset(&blank, 0, sizeof blank);
  memset(&on, 0, sizeof on);
  bad = sd_guard_gram_store(w, n, SD_GRAM_STORE_ADDR, SD_GRAM_STORE_VALUE, (uint32_t)SD_GRAM_STORE_INDEX, &blank, &on);
  if (bad == 0u) {
    ivs_test_diag("judge-vacuous: the guard accepted a guest that armed the display itself (blank word %04X blocked %u, "
                  "display-on word %04X blocked %u)",
                  (unsigned)blank.word, (unsigned)blank.blocked, (unsigned)on.word, (unsigned)on.blocked);
    return IVS_TEST_FAIL;
  }
  if ((bad & SD_GRAM_STORE_LANDS) == 0u || (bad & (SD_GRAM_STORE_DROPS | SD_GRAM_STORE_BROKEN)) != 0u) {
    ivs_test_diag("judge-wrong-reason: limbs 0x%02X (blank word %04X blocked %u, display-on word %04X blocked %u)",
                  (unsigned)bad, (unsigned)blank.word, (unsigned)blank.blocked, (unsigned)on.word, (unsigned)on.blocked);
    return IVS_TEST_FAIL;
  }
  return IVS_TEST_PASS;
}

/* `stic.judge.disc-gram-store-old-close` (GRAM-06): the selector-2 (pre-Phase-61 shipped) policy closes the graphics gate at
 * GMEM_CLOSE, so the same authored out-of-window blank store that lands under the shipped open-while-blank policy
 * (`stic.disc.gram-store`) must drop here (backing 0, counter 1). The row is a STACK COPY of the generated one; the shipped
 * row is never edited. If the old close ever lands the store the judge is vacuous (`judge-vacuous`); any other unexpected
 * limb is the wrong reason (`judge-wrong-reason`), so the positive blank-limb result above cannot be vacuous. */
static int sd_judge_gram_store_old_close(void)
{
  const ivs_stic_params *p = ivs_stic_params_get(SC_PROFILE);
  ivs_stic_params old;
  uint16_t w[SC_PROG_MAX];
  size_t n = sd_prog_gram_store_to(w, SD_GRAM_STORE_VALUE, SD_GRAM_STORE_ADDR);
  sd_hits h;
  sd_gram_obs o;
  SC_CHECK(sd_measure(w, n, SD_WRITES, SD_GRAM_STORE_ADDR, p->frame_ticks, &h) && h.n == 1u);
  /* the store is stamped PAST the graphics close and short of the frame, the same relation `stic.disc.gram-store` asserts */
  SC_CHECK(h.stamp[0] > (uint64_t)p->gmem_window_ticks && h.stamp[0] < (uint64_t)p->frame_ticks);
  old = *p;
  old.access_gating_when_off = IVS_STIC_BLANK_GROM_READ; /* selector 2: the exact pre-Phase-61 shipped policy */
  memset(&o, 0, sizeof o);
  SC_CHECK(sd_observe_gram_store(&old, &h, SD_GRAM_STORE_ADDR, SD_GRAM_STORE_VALUE, (uint32_t)SD_GRAM_STORE_INDEX, 0u, &o));
  if (o.word == SD_GRAM_STORE_VALUE && o.blocked == 0u) {
    ivs_test_diag("judge-vacuous: the old close landed the store (word %04X blocked %u)", (unsigned)o.word,
                  (unsigned)o.blocked);
    return IVS_TEST_FAIL;
  }
  if (!(o.word == 0u && o.blocked == 1u)) {
    ivs_test_diag("judge-wrong-reason: word %04X blocked %u", (unsigned)o.word, (unsigned)o.blocked);
    return IVS_TEST_FAIL;
  }
  return IVS_TEST_PASS;
}

/* ---- the family table ---- */

const ivs_test_case ivs_stic_disc_cases[] = {
    {"stic.disc.g1-window", sd_g1_window, NULL},
    {"stic.judge.disc-g1-dead", sd_judge_g1_dead, NULL},
    {"stic.disc.displayed-equivalence", sd_displayed_equivalence, NULL},
    {"stic.judge.disc-equivalence-dead", sd_judge_equivalence_dead, NULL},
    {"stic.disc.g2-gating", sd_g2_gating, NULL},
    {"stic.disc.g3-read", sd_g3_read, NULL},
    {"stic.disc.g4-latch", sd_g4_latch, NULL},
    {"stic.judge.disc-g2-dead", sd_judge_g2_dead, NULL},
    {"stic.judge.disc-g3-dead", sd_judge_g3_dead, NULL},
    {"stic.judge.disc-g4-dead", sd_judge_g4_dead, NULL},
    {"stic.disc.sweep-diagonal", sd_sweep_diagonal, NULL},
    {"stic.judge.disc-diagonal-two-fields", sd_judge_diagonal_two_fields, NULL},
    {"stic.disc.gram-store", sd_gram_store_case, NULL},
    {"stic.disc.gram-store-second-card", sd_gram_store_second_card_case, NULL},
    {"stic.judge.disc-gram-store-dead", sd_judge_gram_store_dead, NULL},
    {"stic.judge.disc-gram-store-old-close", sd_judge_gram_store_old_close, NULL},
};

const size_t ivs_stic_disc_count = sizeof ivs_stic_disc_cases / sizeof ivs_stic_disc_cases[0];
