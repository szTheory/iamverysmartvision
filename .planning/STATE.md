---
gsd_state_version: "1.0"
milestone: v0.19.0
status: Awaiting next milestone
stopped_at: Phase 63 complete — all phases complete
last_updated: "2026-12-10T17:07:37.051Z"
last_activity: 2026-12-10
last_activity_desc: "v0.19.0 branch pushed; PR creation blocked by GitHub HTTP 500 (request ids E201:187C49:1A67C5C:4B4D12E:6B1ADC36 / D9EC:3F119D:1BA55BB:4F1E178:6B1ADBBA)"
state_head: 2d4caa39ea80dc33d450537e0a37e1e4858a714f
progress:
  total_phases: 4
  completed_phases: 2
  total_plans: 14
  completed_plans: 14
milestone_name: Visible Playfield
current_phase: 63
---

# Project State

## Project Reference

See: .planning/PROJECT.md (updated 2026-12-10)

**Core value:** A deterministic, observable machine core whose every compatibility claim is bound to an exactly named profile and independent evidence — never an unqualified "it runs Intellivision games" label.
**Current focus:** Planning the next milestone (v0.19.0 is closed)
**Current milestone scope:** None active. v0.19.0 Visible Playfield closed on 2026-12-10 with all 11 requirements Complete; its [requirements](milestones/v0.19.0-REQUIREMENTS.md) and [roadmap](milestones/v0.19.0-ROADMAP.md) are archived. Start the next milestone with `/gsd-new-milestone`.
**Last closed milestone:** v0.19.0 Visible Playfield closed 2026-12-10: the display-off GRAM witness reproduced, the open-while-blank fix landed, state/snapshot/determinism reconciled, and the flicker classified `unknown` with the title verdict deferred under VIS-03. [Requirements](milestones/v0.19.0-REQUIREMENTS.md) · [Roadmap](milestones/v0.19.0-ROADMAP.md) · [Audit](milestones/v0.19.0-MILESTONE-AUDIT.md) · [Phase records](milestones/v0.19.0-phases/)
**Release boundary:** Software v0.7.3 is the latest published prerelease (2026-12-10, tag `v0.7.3`, commit `3acc64ea`), carrying the Linux x86_64 libretro player asset beside the source and install archives. Release cadence is at each milestone close plus small patch prereleases as fixes land (D-112). D10/D11, content rights and package readiness remain unchanged; no compatibility claim is minted.
**Claim ledger:** `claims=29 provisional=28`; v0.17.0 evidence is limited to the module-driven authored-objective gate and mints no claim.

## Pre-start State Snapshot

The following is the pre-start state snapshot retained across the milestone reset. The `Current Position`
section appended below is authoritative for the current milestone lifecycle and progress.

**v0.8.0 "The Real Executive" — scoped 2026-12-02, not yet planned.** The upstream set is frozen in
`.planning/milestones/v0.8.0-CONTEXT.md`; the guardrails are `.planning/ops/GUARDRAILS-v0.8.md`; the requirements are
`BOOT-01` to `BOOT-05` in `.planning/milestones/v0.8.0-REQUIREMENTS.md`.

**Why this milestone.** A real RetroArch loads this project's module, reads its A/V info, runs frames, renders
the project's own content and writes a savestate — and **three commercial cartridges load, execute 2,000,020
ticks with `cpu.fault_reason none`, and draw nothing**. The diagnostic spike localized it to one control
transfer: the Executive ROM computes the cartridge entry `$5054` into `R3`, holds a return address `$1F7C` in
`R5`, and transfers to **`$02D3`** — system RAM, and the value of the word at `$1F7B` in its own instruction
stream. From there the CPU executes `FFFF` for ever, and the STIC's display-enable register `$0020` is never
written, which is why the frame is black while frames still advance. Record:
`.planning/ops/SMOKE-2026-12-02-retroarch.md`.

**The phase shape (frozen, D-81 to D-85):**

| # | Phase | Exits with | Droppable |
|---|---|---|---|
| 34 | The Control Transfer | a `cp1610` vector **committed red** on `$1F78-$1F7C`, green after the fix, plus the measured answer *decode or corruption* | no |
| 35 | The Operator's Cartridge | a build-only reader for the operator's raw cartridge file, rights row first | **yes — C11** |
| 36 | The Boot Contract | `stic.regs20-display=1` on the operator run, every cause named | no |
| 37 | The Picture | `frame=<n> distinct-colours=<m>`, `m>1`, plus `H31-1` | no |
| 38 | The Close, the Claim and the Release | at most one `provisional` claim, the rights record, the archive, one release line | no |

**The starting tree**, recomputed at `a106feb6` and unmoved by the scoping documents:

```
gate: PASS steps=38/38 controls=420/420 gates=173 lines=505 goldens=29 faults=238/238
      controls=420/420 prefix-files=11 binaries-listed=0 claims=29 provisional=28
      handoffs=10 rights=23 rights-cleared=3 rights-pinned=5/5 sources=18
      tests-expected=5160 tests-executed=5154 tests-missing=0 docs=69 ci-runs=138
```

**Cost.** No budget, no ceiling, no checkpoint words — retired by the owner on 2026-12-02 (`D-86`). Hosted runs
still get one row each in `.planning/ci-runs.tsv` (free, tool-written); a run whose `total_s` exceeds 300 s gets
one look.

**What the owner owes: nothing to start this milestone.** The only open owner item in the project is `H30-1`
(your own eyes on a real frontend), and v0.8.0's Phase 37 is where it becomes reachable.

**What it inherits and must not re-ask:** the v0.7.0 audit's nine debt rows with their owners; `H30-1` (a real
frontend loading the module — now *performed* by the smoke test, with the row left to the owner); the
`[ASSUMED]` `.info` key spellings; and the lesson *a figure that must not move needs its non-movement asserted,
not assumed* — made a rule as `W32`.

**Resume with** `/gsd-autonomous`: the ritual's step 6 hands the owner one command, and this is it.

### Phase-boundary cost checkpoints (`GUARDRAILS-v0.6` §6, formerly `GUARDRAILS-v0.5` §2)

One line per phase boundary, recomputed by arithmetic from `.planning/ci-runs.tsv` and charged
against the 21 hosted cpu-s allowance with its 5.6 hard ceiling. The vocabulary is exactly three
words: `discharged-within-allowance` / `reprice` / `lever-required`. The lines below are **v0.4.0 and
v0.5.0 history, kept as recorded**; v0.6.0's checkpoints begin at Phase 25 and use the same rule
(D-58: the allowance is a standing constant; its `r`-headroom derivation is retired).

**Correction appended 2026-11-28 at the v0.6.0 opening.** The two hosted rows owed by the termination
rule (lesson 30) were appended as the opening act — run `46201040321` (`pull_request`, sha `17233727`,
build 36 / gate 144 / cpu 432) and run `46201320513` (`push`, sha `2e0e472e`, build 36 / gate 134 /
cpu 428) — and the window was recomputed from the file (now **128 data rows**; last five
`46194980889`, `46195293244`, `46195570451`, `46201040321`, `46201320513`):

```
cpu_s 428   build_s 36   gate_s 140
```

The `388 / 37 / 117` figure quoted at the v0.5.0 opening and in the phase checkpoints below was
**correct for the 122-row file at that time** and is superseded by measurement, not wrong. No phase of
v0.6.0 may price or checkpoint against it (R15); every plan prints the window at its own start commit.

- **v0.6.0 opening — `discharged-within-allowance` (by construction).** The milestone prices **5.07**
  hosted cpu-s of the 21 allowance — **90.5 percent of the 5.6 ceiling**, which is the binding
  constraint: 25 = 1.01, 26 = 1.18, 27 = 2.74, 29 = 0.14. Phase 28's 1.05 is excluded because the
  phase is dropped at the opening (D-73): with it the sum is 6.12 = 109.3 percent. The naive
  mechanism (a per-variant regeneration of four tables under both presets) is 81.2 hosted cpu-s =
  1,450 percent of the ceiling, which is why the canary and the consolidations are frozen at the
  opening rather than negotiated at plan time.

**Second recomputation, 2026-11-29 — the release run's own row.** The v0.5.0 tag push ran the release
workflow (run `46225765697`, `push`, `2e0e472e`, `success`, build 41 / gate 159 / cpu 519), and its row
was appended because every hosted run is a row. The last five are now `46195293244`, `46195570451`,
`46201040321`, `46201320513`, `46225765697`, and the medians recompute to

```
cpu_s 432   build_s 36   gate_s 144
```

over **129 data rows**. The opening figure `428 / 36 / 140` was correct for the 128-row file before the
release row and is superseded by measurement, not wrong. The movement is monitored, not decisive: the
milestone is priced from local measurements (D-55), and Phase 25's first plan prints the window at its
own start commit before any pricing sentence.

- **Phase 17 — `reprice`.** Window at the plan's own start commit `fb50835`: last-five medians
  `cpu_s` **572**, `build_s` **49**, `gate_s` **164**, against the previous **367 / 34 / 115**; the
  gate's token line did not move and `r` stayed inside 10.5143 to 11.6735. The median moved far more
  than the phase's 0.11 priced addition, so this is a runner event: no lever invented. Charge 0.11
  against 21.
- **Phase 18 — `discharged-within-allowance`.** Priced 2.96; shipped **3.59** (14 process-launch ids
  + 5 in-case stand-ins + 1 control + 6 registry rows + 2 in-step selftests), a 21 percent overrun —
  **inside** the 25 percent band, so no reprice is owed and the frozen figure is not edited. Charge
  3.59 against 21. **No hosted row was added in this phase** (nothing was pushed yet), so the window
  is unchanged from Phase 17's and this checkpoint is arithmetic, not a new measurement; the push
  run's own row lands at the milestone close.

- **Phase 19 — `reprice`.** Window recomputed at the plan's own start commit `15db4e6`: medians
  **572 / 49 / 164** from 584,580,572,530,368 · 51,51,49,49,35 · 171,165,164,154,115, against the
  frozen 361 / 34 / 118 — a runner event with an unchanged token line, so no lever is invented.
  Phase charge **1.21** of the 1.64 line (0.65 in-process ids + 0.40 process ids + 0.16 registry
  rows and controls).

- **Phase 21 — `reprice`.** Window recomputed at the phase's close commit `9586a66` from
  `.planning/ci-runs.tsv` (122 rows): last-five medians `cpu_s` **388**, `build_s` **37**,
  `gate_s` **117** over runs `45850438592`, `45850984597`, `45965306684`, `46025270573`,
  `46025721444` — the same five-run window frozen at the v0.5.0 opening, because **no hosted run
  was added this milestone yet**, so this checkpoint is arithmetic and not a new measurement; the
  push run's own row lands at the milestone close. The phase's frozen line was **1.425**; the
  plans priced **1.65** (five controls, one selftest inventory, one registry-row block) and the
  security close added two control directories (**2.25–2.27** as recorded in `21-SECURITY.md`'s
  cost deviation and `21-VALIDATION.md`), which is **+58 percent** over the line and **past** the
  25 percent trigger (**1.78125**), so the word is `reprice`, not
  `discharged-within-allowance`. Charge **2.27** against the 21 hosted cpu-s allowance (10.8
  percent); the 5.6 hard ceiling is not approached. What moved the line is the one thing this
  phase's own audits proved was worth it: four high-severity evidence-integrity holes (an
  unpinned tier ceiling, an unpinned class vocabulary, an underived printed count, and a `cleared`
  rights row with no invariant) were each closed with a token, a stand-in and a re-run exploit.
  The next phase's plan must price from 2.27 rather than from 1.425.

- **Phase 22 — `reprice`.** Window recomputed at the phase's close commit `e3d7a77` from
  `.planning/ci-runs.tsv` (122 rows): last-five medians `cpu_s` **388**, `build_s` **37**,
  `gate_s` **117** over the same five runs (`45850438592`, `45850984597`, `45965306684`,
  `46025270573`, `46025721444`) — still no hosted run this milestone, so this is arithmetic,
  not a new measurement. The phase priced **0.66** (two controls at 0.31 and eight registry
  rows) against the **2.27** carry-forward Phase 21's checkpoint required it to price from:
  **29.1 percent** of the carry-forward, **2.13 times** the ROADMAP's frozen 0.310 line.
  Because the frozen line is the one the roadmap prints, the word is `reprice`; cumulative
  charge against the 21 hosted cpu-s allowance is **2.93** (14 percent), well inside the 5.6
  hard ceiling, so the word is neither `discharged-within-allowance` (the frozen 0.310 line was
  exceeded) nor `lever-required` (the allowance is not near). The phase's priced addition is
  what its two audits bought: the review's two high findings and two mediums closed with
  tokens, stand-ins and re-run exploits, and `ledger-freeze` grew 8/8 to 9/9 as the page the
  joins read joined the pin.

- **Phase 23 — `discharged-within-allowance`.** Window recomputed at the phase's close commit
  `05a7efee` from `.planning/ci-runs.tsv` (122 rows): last-five medians `cpu_s` **388**,
  `build_s` **37**, `gate_s` **117** over the same five runs (`45850438592`, `45850984597`,
  `45965306684`, `46025270573`, `46025721444`) — still no hosted row this milestone, so the
  median half of this checkpoint is arithmetic and not a new measurement. The frozen line was
  **1.335** and the phase's measured addition is **1.335**: six process ids (0.60),
  `present-absent` (0.05), `present-unlisted-member` (0.05), the two controls
  `c-build-unlisted-present-source` and `rights-presented-owner-art` (0.62) and three registry
  rows under one new gate name (0.015) — 0 percent over the line, inside the 25 percent reprice
  band, so the word is `discharged-within-allowance` and not `reprice`. Charge **1.335**;
  cumulative against the 21 hosted cpu-s allowance is **4.265** (20.3 percent), and the 5.6 hard
  ceiling is not approached.

- **Phase 24 — `discharged-within-allowance`.** Window recomputed at `9abdfdca`, the commit this
  line was written against, from `.planning/ci-runs.tsv` (122 rows): last-five medians `cpu_s`
  **388**, `build_s` **37**, `gate_s` **117** over runs `45850438592`, `45850984597`,
  `45965306684`, `46025270573`, `46025721444` — the same five-run window the v0.5.0 opening
  froze, because no hosted row has been added this milestone yet, so the median half is inside
  the frozen figure plus 0.365 **trivially**; this is arithmetic, not a measurement, and the
  phase's own push row lands one commit after the close rows with its word re-derived there. The
  frozen line was **0.365** and the measured addition is **0.055**: the `hygiene` step's three
  selftest cases (0.05) and one registry row (0.005), with `steps=38`, `faults=238`,
  `goldens=29` and `controls=418` unmoved. The container gate this phase took is a local helper
  and never enters this ledger. Charge **0.055**; cumulative against the 21 hosted cpu-s
  allowance is **4.32** (20.6 percent). The milestone's four frozen prices sum to **3.435**
  (`1.425 + 0.310 + 1.335 + 0.365`), which is the roadmap's figure and not this table's charge.

- **Phase 25 — `reprice`.** Window recomputed at the phase's close commit `2b3cb95a` from
  `.planning/ci-runs.tsv` (129 data rows): last-five medians `cpu_s` **432**, `build_s` **36**,
  `gate_s` **144** over runs `46195293244`, `46195570451`, `46201040321`, `46201320513`,
  `46225765697` — **no hosted run was added in this phase**, so the median half is arithmetic and
  not a new measurement; the phase's push row lands one commit after the close rows with its word
  re-derived there. The frozen line was **1.01**; the phase's measured addition is **1.425**:
  two extra kind dispatches in the existing `profile` step (0.40, measured 0.24 local cpu-s), two
  consolidated controls (0.62), the seven-case in-step `profile-selftest` harness (0.35), seven
  registry rows (0.035) and the `profile-vocab.cmake` limb (0.02). That is **+41 percent** over
  the line and **past** the 25 percent trigger (**1.2625**), so the word is `reprice`, not
  `discharged-within-allowance`. Charge **1.425** against the 21 hosted cpu-s allowance (6.8
  percent); cumulative against the 5.6 hard ceiling is **1.425 = 25.4 percent**. The milestone's
  frozen Σ was 5.07 = 90.5 percent of the ceiling and this phase's overrun moves the projected
  Σ to **5.485 = 98.0 percent**, so **the remaining headroom is 0.115 hosted cpu-s** and Phase 26
  must price from 1.425 rather than from 1.18. No lever is taken yet; the pre-committed order
  (cost scoping §4.1, L1–L6) decides if Phase 26's own checkpoint crosses. What the overrun
  bought is named, not implied: the two controls prove every refusal the phase declares, and the
  seven-case harness closed the five stand-in gaps the code review found that two controls'
  eight-token EXPECT caps could not carry.

- **Phase 26 — `discharged-within-allowance`.** Window recomputed at the phase's close commit
  `8eb11aab` from `.planning/ci-runs.tsv` (129 data rows): last-five medians `cpu_s` **432**,
  `build_s` **36**, `gate_s` **144** — unchanged, because no hosted run was added this phase; the
  median half is arithmetic, not a new measurement, and the phase's push row lands one commit after
  the close rows with its word re-derived there. The frozen line was **1.18** and the measured
  addition is **1.165**: thirteen registry rows (0.065), eighteen new in-step cases (0.90, the
  falsifier pair and every review-fix stand-in among them, and **zero** control directories), the
  predictions script and its 29 sha256 pins (0.15) and the two vocabulary additions with their count
  rows (0.05). That is **1.3 percent under** the line, inside the 25 percent band, so the word is
  `discharged-within-allowance`. Charge **1.165**; cumulative against the 5.6 hard ceiling is
  **2.590 = 46.3 percent**, leaving **3.01** for phases 27 and 29, which the frozen prices put at
  2.88 (2.74 + 0.14) — **0.13 of spare headroom**, so Phase 27 prices from 2.590 and its checkpoint
  is the milestone's decisive one. The phase bought, by name: the class derived rather than stored,
  every class figure compared to a pin, the two count joins made set-based after the review found
  them counting, and the prediction freeze proved an ancestor of HEAD.

- **Phase 27 — `discharged-within-allowance`.** Window recomputed at the phase's close commit
  `fec17d06` from `.planning/ci-runs.tsv` (129 data rows): last-five medians `cpu_s` **432**,
  `build_s` **36**, `gate_s` **144** — unchanged, because no hosted run was added this phase; the
  median half is arithmetic, not a new measurement, and the phase's push row lands one commit after
  the close rows with its word re-derived there. The frozen line was **2.74** (of which the canary
  1.81) and the measured addition is **1.06**: the frozen non-canary part **0.93** (27-01's residual
  plus 27-04's six exit tokens and three registry rows) + **0.13** (27-02's declared-not-run limb:
  `0.05` limb + `0.02` four include reads and the glob + `0.02` live-count pin + `0.01` deviation pin
  + `0.03` the two in-step cases) + **0.00** for 27-03's census, which is a throwaway local act off
  the gate path. That is **61.3 percent under** the line, inside the 25 percent band, so the word is
  `discharged-within-allowance` and not `reprice`. Charge **1.06**; cumulative against the 5.6 hard
  ceiling is **2.590 + 1.06 = 3.65 = 65.2 percent**, leaving **1.95** for Phase 29's frozen 0.14 —
  the milestone projects **`2.590 + 1.06 + 0.14 = 3.79`** under 5.6 with **1.81 of room**, and under
  C5's 4.55 restoration condition. The lever is named: **C6's debt row under D-75**, taken because
  the canary measured 4.12 hosted against the 1.94 of room the 5.6 ceiling leaves and L1-L6 is
  exhausted — a debt row is never a pass, and the exit prints `canary=not-run` with its reason on
  the same line. What the phase bought, by name: 29 frozen predictions compared against the machine
  once with the row and its raw log committed together (`compared=31 differed=0`), the measurement
  printed on the gate's own pass line from six named files, and `measured=29 of 48` with
  `unmeasured=0`, which is the milestone's title condition.

- **Phase 29 — `discharged-within-allowance`** (the close, plan 29-03). Window recomputed at the close's
  own start commit `e13f734d` from `.planning/ci-runs.tsv` (129 data rows; last five `46195293244`,
  `46195570451`, `46201040321`, `46201320513`, `46225765697`): last-five medians `cpu_s` **432**,
  `build_s` **36**, `gate_s` **144** — the same three 29-02 recomputed, because no hosted row landed in
  this phase; the median half is arithmetic, not a new measurement, and the phase's push row lands one
  commit after the close rows with its word re-derived there (it is the orchestrator's to append). The
  frozen price is **0.14** and this close's own share is **0.03** — 21.4 percent of the price and
  *under* it, so neither the 25 percent `reprice` trigger nor `lever-required` is reachable. Charge
  **0.14** (the frozen price, labelled a price and not a measurement); cumulative against the 5.6 hard
  ceiling is **`2.590 + 1.06 + 0.14 = 3.79` = 67.7 percent**, room **1.81**, and under C5's 4.55
  restoration condition — which is what **D-76** acts on. `5.07` (the opening's frozen
  `1.01 + 1.18 + 2.74 + 0.14`) and 27-04's `3.79` were both **superseded as pricing inputs** by this
  recomputation (R15); the figure that holds is 3.79, re-derived from its four terms. What the close
  bought, by name: the exit line and the title sentence printed from the files, the I14 sentence in its
  D-75 form, D-76, the sixteen re-booked debt cells, one `CI-EFFICIENCY.md` entry ending
  `phase29-close: no-lever` and one release-decision line. Full arithmetic in `.planning/CI-EFFICIENCY.md`
  ("2026-11-30 — Phase 29 close") and `.planning/milestones/v0.6.0-MILESTONE-CLOSE.md` section 1.

- **Phase 30 — `lever-required`** (the close, plan 30-02). Window recomputed at the close's own commit
  `45eb5ba7` from `.planning/ci-runs.tsv` (129 data rows; last five `46195293244`, `46195570451`,
  `46201040321`, `46201320513`, `46225765697`): last-five medians `cpu_s` **432**, `build_s` **36**,
  `gate_s` **144** — the same three Phase 29's close recomputed, because no hosted row landed in this
  phase; the median half is arithmetic, not a new measurement, and the phase's push row lands after
  these close rows with its word re-derived there (it is the orchestrator's to append). The frozen
  price is **1.05** and the MEASURED addition is **4.62** hosted cpu-s: 30-01's **3.03** (eight
  `profile-sweep` in-step cases, 1.80 local) plus 30-02's **1.59** (six readiness history-range cases,
  0.9490 local, median of three alternated pairs against the same script at four cases). That is **4.4
  times** the price and past the 25 percent `reprice` trigger (**1.3125**). Replacing Phase 30's price
  with its measurement makes the milestone **`4.62 + 1.63 + 1.19 + 0.08 = 7.52` = 134.3 percent** of
  the 5.6 hard ceiling, room **−1.92**, before Phase 31 runs — so the word is neither
  `discharged-within-allowance` (4.62 of 1.05) nor `reprice` (the ceiling is breached, not merely the
  line wrong) but **`lever-required`**. No lever was taken in this phase: both plans' case counts are
  pinned by their own verifies (eight `profile-sweep` registry rows; the `selftest 10/10` literal),
  and 30-02's cases must spawn the real script to stay end-to-end honest. The three candidate levers,
  each with what would have to be measured, are in `.planning/CI-EFFICIENCY.md` ("2026-11-30 — Phase
  30 close"): run the in-step cases in-process (measured unit cost 0.158 local per readiness case and
  0.219 per profile case against a limb whose whole logic on an empty range is 0.126 — the cost is
  spawn, not logic; up to 4.60 hosted recovered), scope `hygiene.sh`'s two whole-history `git log
  --all` walks to the range (the 1-commit boundary limb measures 7.92 local = 13.27 hosted-equivalent,
  none of it in the gate), or accept 4.62 and reprice once Phases 31 and 32 are measured.

**The orchestrator's decision on that checkpoint, recorded 2026-11-30 at the Phase 30 close.** The word
stays **`lever-required`** and the lever is named, not deferred:

- **Lever 2 is taken, by the code review's blocker.** `CR-01` showed that `hygiene.sh --since` scoped
  only three of its five rules, so the two `git log --all` walks were the O(1,063-commit) cost. Commit
  `0a9455ce` gives every read the same `$rng`, and the boundary limb now reads
  `history-scan=incremental baseline=e7db698000 scanned=13 new=0` in **8.83 / 9.38 / 10.03 s wall** and
  **92.60 / 97.79 / 104.07 cpu-s local** over a 13-commit range (three runs, `--allow-dirty`, the
  three timing families not normalised) — about 7 cpu-s per commit, so the cost is now per-commit work
  rather than per-history. The saving moves **no milestone figure**, because the limb is not a gate
  step; it removes the 13.27 hosted-equivalent spent at every phase boundary.
- **Lever 1 becomes a binding design constraint on Phases 31 to 33, and this is the act that satisfies
  the checkpoint.** Any phase that adds in-step cases must either run them **in-process** (no child
  spawn per case) or price them at the measured spawn cost — **0.219 local cpu-s per `profile` case**
  and **0.158 per readiness case** — and its plan must state which it chose and why. Phase 31's plan
  carries that line; its measurement lands at Phase 31's close.
- **Lever 3 is not available to this run.** The 5.6 ceiling is a standing constant (D-58) and
  re-pricing it is an owner-level act, so the remaining room is what it is: **0.98** hosted cpu-s for
  three phases whose frozen prices total 2.90. Phase 31 and Phase 32 are therefore planned and priced
  from measurement, and a phase that cannot fit its price takes a lever rather than moving the ceiling.

### Planning overrides recorded by the autonomous run

The v0.2.0 overrides are archived with that milestone's phase records
(`.planning/milestones/v0.2.0-phases/`), and the audit's dispositions are in
`.planning/milestones/v0.2.0-MILESTONE-AUDIT.md` ("Closure recorded at the
milestone close").

- **[Phase 13] The decision-coverage gate is overridden as `could-not-parse`, not
  as a coverage gap.** `check.decision-coverage-plan` cannot extract decision
  bullets from `13-CONTEXT.md` because smart-discuss deliberately writes
  decisions with no `D-NN` prefix (its reference says the gate therefore tracks
  no smart-discuss decisions). The plans instead cite the frozen decision ids
  directly — D-32, D-46, D-48, D-49, D-50, D-51 and D-09-06 — and each plan's
  `must_haves` restates the property it discharges. Re-writing a discuss record
  to quiet a scanner is the anti-pattern; the override is recorded here instead.
- **[Phase 13] `workflow.ui_phase`'s `plan:pre` UI hook was skipped.** The
  `ui-plan-gate` heuristic matched the token "page" in the phase goal's phrase
  "operator page" and reported `frontend: true`. Phase 13 is C/CMake gate work
  with no presentation surface, so generating a UI-SPEC would have produced a
  design contract for a library. The skip is recorded rather than silently
  taken; the gate's `block` was `false`.
- **[Phase 15] The decision-coverage gate is overridden as `could-not-parse` for
  the same reason as Phase 13, and the plans cite the frozen ids instead.**
  `check.decision-coverage-plan` returns `could-not-parse` on `15-CONTEXT.md`
  because smart-discuss writes its decisions with no `D-NN` prefix (measured:
  `reason: could-not-parse`, `total: null`). The three plans name the decisions
  they discharge by id in their `<objective>` blocks and restate the property in
  `must_haves`: D-48 (no vendored frontend header; the subset is project-authored
  and *libretro-shaped*, never compatible), D-35 (the package stays static, so
  `IVS_API` is defined for the shared target only), D-49 (the package stays
  eleven files and a shared object is refused by name), D-50 (the claim ceiling
  is enforced mechanically), and D-01 (the core takes no allocator, so the shim
  owns its instance storage). Re-writing the discuss record to quiet a scanner
  is the anti-pattern; the override is recorded here instead.
- **[Phase 15] `workflow.ui_phase`'s UI hook is not applicable.** Phase 15 adds
  no presentation surface: the fake frontend is a headless `dlopen` harness
  whose evidence is nine digest lines, and the CONTEXT's deferred list refuses a
  window explicitly. No UI-SPEC is generated and the skip is recorded rather
  than silently taken.
- **[Phase 21] The decision-coverage gate is overridden as `could-not-parse` for
  the same reason as Phases 13 and 15** (measured on `21-CONTEXT.md`: `reason:
  could-not-parse`, `total: null`, `covered: null`). Smart-discuss writes its
  decisions with no `D-NN` prefix, so `check.decision-coverage-plan` extracts no
  bullet; the three plans cite the frozen ids directly instead — D-59 (the
  closed rights-first ledger with a final negative), D-24 (the read shape), D-58
  (the standing cost allowance), D-60 (a field takes a document's tier only on a
  hashed tier 1–3 source) and W11–W13 — and each plan's `must_haves` restates
  the property it discharges. Re-writing the discuss record to quiet a scanner
  is the anti-pattern; the override is recorded here instead.
- **[Phase 21] `workflow.ui_phase`'s `plan:pre` UI hook was skipped.** The
  `ui-plan-gate` heuristic matched the token "page" in the phase goal's phrase
  "before any page is opened" and reported `frontend: true`
  (`matchedToken: page`, `block: false`). Phase 21 is records and CMake gate work
  that opens no document page and adds no presentation surface, so a UI-SPEC
  would be a design contract for nothing. Recorded rather than silently taken.
- **[Phase 21] The decision that carries the phase is a delegated one and owes a
  `PROJECT.md` row.** `GUARDRAILS-v0.5` W11.3 freezes **one** seven-word
  disposition vocabulary while `v0.5.0-scoping-3` §2.2 and `-1` §2 require **two
  stored axes** (`admissibility` + `read_disposition`), and W11.3's words contain
  no word for `admissible`, so `admissible=<k>` would have no source. The plans
  implement the two axes and supersede W11.3 by an **appended** line plus a
  mapping table, and land the `PROJECT.md` decision row in the same phase. This
  is a delegated decision under `.planning/AUTONOMY.md` §1, not an owner ask.
- **[Phase 63] The decision-coverage gate is overridden as `could-not-parse` for
  the same reason as Phases 13, 15 and 21** (measured on `63-CONTEXT.md`:
  `reason: could-not-parse`, `total: null`, `covered: null`). Smart-discuss wrote
  the phase's decisions with no `D-NN` prefix, so the gate extracts no bullet. The
  five plans instead cite the durable ids directly — `D-111` (the new decision
  row), `D-103` (flicker tracked separately behind its own gate), `D11` (the
  owner-local hard stop and `H63-1 not-performed`), `D60-04` (derive before the
  first run), and `D10-VID-08`/`D10-VID-06`/`D10-VID-03` (the resolver and its
  support) — and each plan restates the discharged property in `must_haves`.
  Re-writing the discuss record to quiet a scanner is the anti-pattern; the
  override is recorded here instead.

## Releases

| Version | Date | Commit | Assets | Notes |
| `v0.7.0` (prerelease) | 2026-12-02T10:36:43Z | `d519c27b` | `ivs-v0.7.0-install-linux-x86_64.tar.gz` (83,872 B), `ivs-v0.7.0-source.tar.gz` (10,180,258 B), `SHA256SUMS` (196 B) | Published and verified against the exact tested commit. See `v0.8.0-MILESTONE-CLOSE.md`. |
| `v0.6.0` (pre-release) | 2026-12-02T02:12:04Z | `4525884d` (the release-prep merge commit, the artifact commit) | `ivs-v0.6.0-source.tar.gz` (10,111,867 B), `ivs-v0.6.0-install-linux-x86_64.tar.gz` (83,562 B), `SHA256SUMS` (196 B) | **`PUBLISHED v0.6.0 (prerelease)`.** The first release since `v0.5.0`, and the first whose **software version is not the milestone label**: `0.6.0` is the next version after the last *published* one, and it carries two milestones (v0.6.0 "Every Unknown Measured" and v0.7.0, the frontend one) because neither was released on its own (D-80, D-30). Source-only; **no claim minted** (`claims=29`, `provisional=28`), so the release carries the same 29-claim table and nothing at `measured-hardware`. Created as a draft by the tag-triggered workflow (run `46792726841`, `success`, `cpu_s=547`), read with `gh release view --json` (3 assets, notes body equal to the `## [0.6.0]` section minus its heading, 29 `CL-` rows), both archives verified against `SHA256SUMS` (`shasum -a 256 -c`, both OK), the install archive confirmed at **11 files** (20 members with directory entries) and no `.so`/`.dylib`/`.dll`/`.bundle`/`.rom`/`.bin`/`.cfg`/`.ivsc`/`.ivsn`/`.ivst` in either archive, then published. **P1** by run `46790092167` on the same commit plus the local `sh`, `dash` and container gates on the same tree (`gate-linux: exit 0`, `cc=GNU`); **P2** `history-scan=full scanned=1177 new=0` (40 findings, all accepted by recorded disposition); **P3** `binaries-listed=0`, install list 11, name check 0; **P4** `release-assets version ok 0.6.0` (tag = macros = package); **P5** the rendered table is byte-identical to `data/claims.json`; **P6** D-33's disposition, owner may veto; **P7** `ci-parity` and `release-assets` green, tag ruleset `28169381` applied; **P8** this read. The tag is immutable under that ruleset, so it was verified before it was pushed. |
 | 2026-11-29T04:43:08Z | `2e0e472e` (the v0.5.0 archive merge commit, the artifact commit) | `ivs-v0.5.0-source.tar.gz` (8,408,521 B), `ivs-v0.5.0-install-linux-x86_64.tar.gz` (83,557 B), `SHA256SUMS` (196 B) | **`PUBLISHED v0.5.0 (prerelease)`.** Source-only; **no claim minted** (`claims=29`, `provisional=28`), so the release carries the same 29-claim table as v0.4.0 and nothing at `measured-hardware`; the display-path field stays `unknown-default-chosen` because Phase 22 took Exit B. Created as a draft by the tag-triggered workflow (run `46225765697`, `success`, `gate-time total=159`), read with `gh release view --json` (3 assets, 29 `CL-` rows in the notes), both archives verified against `SHA256SUMS` (`shasum -a 256 -c`, both OK), the install archive confirmed at **11 files** with no `.so`/`.dylib`/`.dll`/`.bundle`/`.rom`/`.bin`/`.cfg`/`.ivsc`/`.ivsn`/`.ivst` in either archive, then published. P1 is discharged by run `46201320513` on the same commit; P4 cleared by the tag equalling the `0.5.0` macros and the installed package version. |
| `v0.4.0` (pre-release) | 2026-11-27T15:35:33Z | `c11fc30` (the release-prep merge commit, the artifact commit) | `ivs-v0.4.0-source.tar.gz` (7,472,508 B), `ivs-v0.4.0-install-linux-x86_64.tar.gz` (83,556 B), `SHA256SUMS` (196 B) | Source-only; **no claim minted** (`claims=29`, `provisional=28`), so the release carries the same 29-claim table as v0.3.0 and nothing at `measured-hardware`; the display-path field stays `unknown-default-chosen` because Phase 19 took Exit B. Created as a draft by the tag-triggered workflow (run `46025721444`, `success`), read with `gh release view --json` (3 assets, notes carrying 29 claim rows), both archives verified against `SHA256SUMS` (`shasum -a 256 -c`, both OK), the install archive confirmed at **11 members** with no `.so`/`.dylib`/`.dll`/`.bundle`/`.rom`/`.bin`/`.cfg`/`.ivsc`/`.ivsn`/`.ivst` in either archive, then published. The release-prep PR (#46) ran green at `46025270573`. |

|---------|------|--------|--------|-------|
| `v0.3.0` (pre-release) | 2026-11-26T14:46:24Z | `35373f5` (the release-bump merge commit, the artifact commit) | `ivs-v0.3.0-source.tar.gz` (6,819,532 B), `ivs-v0.3.0-install-linux-x86_64.tar.gz` (83,458 B), `SHA256SUMS` (196 B) | Source-only; one claim (`CL-0029`, `provisional`); eight handoff rows `evidence: none`; no claim at `measured-hardware`. Created as a draft by the tag-triggered workflow (run `45841732895`, `success`), read with `gh release view --json` (3 assets, notes carry the claim table), both archives verified against `SHA256SUMS` (`shasum -a 256 -c`, both OK), the install archive confirmed at **11 members** with no `.so`/`.dylib`/`.dll`/`.bundle`/`.rom`/`.bin`/`.cfg`/`.ivsc` in either archive, then published. `sh tools/release-rehearse.sh --no-gate --release --source-route` matched 124 of 124 golden lines from `ivs-v0.3.0-source.tar.gz` (prefix `ivs-v0.3.0`). |

| `v0.2.0` (pre-release) | 2026-11-26T18:42:27Z | `8f017e7` (the release-prep merge commit, the artifact commit) | `ivs-v0.2.0-source.tar.gz` (6,086,787 B), `ivs-v0.2.0-install-linux-x86_64.tar.gz` (83,465 B), `SHA256SUMS` (196 B) | Source-only; claims provisional and nothing measured; D10 and D11 not performed. P5 cleared by the v0.3.0 housekeeping pass (version 0.2.0, the `[0.2.0]` CHANGELOG section, the claim table). Created as a draft by the tag-triggered workflow (run `45677885614`, `success`), read with `gh release view --json`, then published. `sh tools/release-rehearse.sh --release --source-route` matched 124 of 124 golden lines from the source archive. No EXEC, GROM, ROM, manual, overlay or host artifact of any kind. |
| `v0.1.0` (pre-release) | 2026-11-24T05:02:08Z | `3fe5373` (the Phase 8 merge commit, the artifact commit) | `ivs-v0.1.0-source.tar.gz` (5,295,098 B), `ivs-v0.1.0-install-linux-x86_64.tar.gz` (83,468 B), `SHA256SUMS` (196 B) | Source-only; claims provisional and nothing measured; D10 and D11 not performed. Created as a draft by the tag-triggered workflow (run `45328905701`, `success`), read with `gh release view --json`, both archives verified against `SHA256SUMS` (`shasum -a 256 -c`, both OK), then published. No EXEC, GROM, ROM, manual or overlay of any kind. |

The release is a **pre-release**: the first 0.x release, published through the delegated flow (D9, D29). Deleting a published release remains an owner-only hard stop.

## Performance Metrics

**Velocity:**
- Total plans completed: 220
- Average duration: -
- Total execution time: -

**By Phase:**

| Phase | Plans | Total | Avg/Plan |
|-------|-------|-------|----------|
| 1 | 14 | - | - |
| 2 | 18 | - | - |
| 3 | 14 | - | - |
| 4 | 27 | - | - |
| 5 | 12 | - | - |
| 6 | 14 | - | - |
| 9 | 9 | - | - |
| 10 | 6 | - | - |
| 11 | 5 | - | - |
| 13 | 5 | - | - |
| 14 | 4 | - | - |
| 15 | 3 | - | - |
| 16 | 5 | - | - |
| 17 | 3 | - | - |
| 18 | 3 | - | - |
| 19 | 3 | - | - |
| 20 | 2 | - | - |
| 21 | 3 | - | - |
| 22 | 3 | - | - |
| 23 | 2 | - | - |
| 24 | 3 | - | - |
| 25 | 3 of 3 | - | - |
| 27 | 4 | - | - |
| 30 | 2 | - | - |
| 31 | 3 | - | - |
| 32 | 3 | - | - |
| 33 | 1 | - | - |
| 34 | 1 | - | - |
| 35 | 1 | - | - |
| 36 | 1 | - | - |
| 37 | 1 | - | - |
| 38 | 1 | - | - |
| 39 | 1 | - | - |
| 40 | 2 | - | - |
| 41 | 1 | - | - |
| 42 | 5 | - | - |
| 43 | 5 | - | - |
| 44 | 1 | - | - |
| 47 | 1 | - | - |
| 50 | 1 | - | - |
| 53 | 1 | - | - |
| 54 | 2 | - | - |
| 55 | 3 | - | - |
| 57 | 2 | - | - |
| 58 | 3 | - | - |
| 59 | 2 | - | - |
| 60 | 3 | - | - |
| 61 | 4 | - | - |
| 62 | 2 | - | - |
| 63 | 5 | - | - |

*Updated after each plan completion*
**Per-Plan Metrics:**

| Plan | Duration | Tasks | Files |
|------|----------|-------|-------|
| Phase 1 P01 | 30min | 2 tasks | 90 files |
| Phase 1 P14 | 6min | 2 tasks | 1 files |
| Phase 1 P02 | 35min | 3 tasks | 1 files |
| Phase 01 P03 | 5min | 3 tasks | 1 files |
| Phase 01 P04 | 15min | 2 tasks | 18 files |
| Phase 1 P05 | 20min | 2 tasks | 26 files |
| Phase 1 P06 | 35min | 2 tasks | 60 files |
| Phase 1 P07 | 25min | 2 tasks | 41 files |
| Phase 1 P08 | 25min | 2 tasks | 24 files |
| Phase 1 P13 | 15min | 2 tasks | 12 files |
| Phase 1 P09 | 25min | 2 tasks | 15 files |
| Phase 1 P01-11 | 40min | 2 tasks | 16 files |
| Phase 1 P10 | 40min | 3 tasks | 11 files |
| Phase 1 P12 | 15min | 2 tasks | 1 files |
| Phase 02 P01 | 12 min | 3 tasks | 23 files |
| Phase 02 P02 | 14min | 3 tasks | 72 files |
| Phase 02 P03 | 6min | 2 tasks | 5 files |
| Phase 02 P04 | 15min | 2 tasks | 114 files |
| Phase 02 P05 | 16min | 2 tasks | 89 files |
| Phase 02 P06 | 8min | 2 tasks | 8 files |
| Phase 02 P07 | 14min | 3 tasks | 50 files |
| Phase 02 P08 | 19min | 3 tasks | 10 files |
| Phase 02 P09 | 13min | 3 tasks | 10 files |
| Phase 02 P10 | 12min | 3 tasks | 11 files |
| Phase 02 P11 | 9min | 3 tasks | 9 files |
| Phase 02 P12 | 10min | 2 tasks | 13 files |
| Phase 02 P13 | 18min | 3 tasks | 16 files |
| Phase 02 P14 | 18min | 3 tasks | 7 files |
| Phase 02 P15 | 15min | 3 tasks | 14 files |
| Phase 02 P16 | 15min | 3 tasks | 39 files |
| Phase 02 P17 | 7min | 3 tasks | 6 files |
| Phase 02 P18 | 15min | 3 tasks | 3 files |
| Phase 03 P01 | 8min | 2 tasks | 22 files |
| Phase 03 P02 | 15min | 3 tasks | 13 files |
| Phase 03 P03 | 8min | 3 tasks | 31 files |
| Phase 03 P04 | 15min | 3 tasks | 14 files |
| Phase 03 P05 | 8min | 2 tasks | 40 files |
| Phase 03 P06 | 12min | 3 tasks | 29 files |
| Phase 03 P07 | 15min | 3 tasks | 16 files |
| Phase 03 P08 | 14min | 3 tasks | 14 files |
| Phase 03 P09 | 16min | 3 tasks | 16 files |
| Phase 03 P10 | 12min | 3 tasks | 16 files |
| Phase 03 P11 | 20min | 3 tasks | 21 files |
| Phase 03 P12 | 15min | 3 tasks | 22 files |
| Phase 03 P13 | 10min | 3 tasks | 46 files |
| Phase 03 P14 | 12min | 3 tasks | 4 files |
| Phase 04 P01 | 45min | 3 tasks | 36 files |
| Phase 04 P02 | 15min | 2 tasks | 19 files |
| Phase 04 P03 | 40min | 2 tasks | 24 files |
| Phase 4 P04 | 30min | 2 tasks | 28 files |
| Phase 4 P05 | 45min | 2 tasks | 8 files |
| Phase 4 P06 | 30min | 2 tasks | 12 files |
| Phase 4 P07 | 55min | 3 tasks | 12 files |
| Phase 04 P08 | 20 min | 2 tasks | 20 files |
| Phase 04 P09 | 45 min | 2 tasks | 16 files |
| Phase 04 P10 | 40 min | 2 tasks | 14 files |
| Phase 04 P11 | 95 min | 3 tasks | 18 files |
| Phase 04 P12 | 35 min | 2 tasks | 13 files |
| Phase 04 P13 | 35 min | 3 tasks | 18 files |
| Phase 04 P14 | 16 min | 2 tasks | 14 files |
| Phase 04 P15 | 8 min | 3 tasks | 45 files |
| Phase 04 P16 | 15 min | 3 tasks | 21 files |
| Phase 04 P17 | 20 min | 3 tasks | 12 files |
| Phase 04 P18 | 19 min | 3 tasks | 10 files |
| Phase 04 P19 | 17 min | 3 tasks | 14 files |
| Phase 04 P20 | 14 min | 3 tasks | 17 files |
| Phase 04 P21 | 20 min | 3 tasks | 47 files |
| Phase 04 P22 | 15 min | 3 tasks | 9 files |
| Phase 4 P23 | 14min | 3 tasks | 8 files |
| Phase 04 P24 | 35 min | 3 tasks | 15 files |
| Phase 4 P25 | 40min | 3 tasks | 5 files |
| Phase 05 P01 | 40 min | 5 tasks | 118 files |
| Phase 5 P02 | 35 min | 4 tasks | 33 files |
| Phase 5 P03 | 70 min | 4 tasks | 21 files |
| Phase 5 P04 | 150 min | 5 tasks | 54 files |
| Phase 5 P05 | 6h | 5 tasks | 85 files |
| Phase 5 P06 | 5h | 5 tasks | 60 files |
| Phase 5 P07 | 4h | 5 tasks | 37 files |
| Phase 05 P08 | 45min | 5 tasks | 35 files |
| Phase 5 P09 | 3h | 5 tasks | 54 files |
| Phase 5 P10 | 4h | 5 tasks | 56 files |
| Phase 05 P11 | 40min | 5 tasks | 44 files |
| Phase 05 P12 | 55min | 4 tasks | 30 files |
| Phase 6 P01 | about 5 hours | 5 tasks | 96 files |
| Phase 6 P02 | 2h | 3 tasks | 2 files |
| Phase 06 P03 | 3h | 3 tasks | 22 files |
| Phase 06 P04 | about 4 hours | 4 tasks | 24 files |
| Phase 6 P05 | 3h | 4 tasks | 24 files |
| Phase 06 P06 | 9h | 5 tasks | 60 files |
| Phase 06 P07 | 2h | 4 tasks | 14 files |
| Phase 06 P08 | 8h | 5 tasks | 30 files |
| Phase 06 P09 | 6h | 5 tasks | 50 files |
| Phase 06 P10 | 2h | 4 tasks | 20 files |
| Phase 06 P11 | 180min | 3 tasks | 28 files |
| Phase 6 P12 | about 6 hours | 4 tasks | 40 files |
| Phase 6 P13 | about 3 hours | 5 tasks | 38 files |
| Phase 6 P14 | about 3 hours | 4 tasks | 22 files |
| Phase 7 P01 | 66 min | 3 tasks | 3 files |
| Phase 7 P02 | about 50 min measured, plus reading | 4 tasks | 47 files |
| Phase 7 P03 | about 32 min measured, plus reading | 3 tasks | 20 files |
| Phase 7 P04 | about 45 min measured to the last task commit, plus reading | 4 tasks | 41 files |
| Phase 7 P05 | about 1 h measured to the last task commit (a machine restart inside), plus reading | 4 tasks | 35 files |
| Phase 7 P06 | 25min | 3 tasks | 14 files |
| Phase 7 P07 | 40min | 4 tasks | 14 files |
| Phase 7 P08 | 40min | 3 tasks | 5 files |
| Phase 7 P09 | 35min | 3 tasks | 7 files |
| Phase 7 P10 | 32min | 4 tasks | 34 files |
| Phase 7 P11 | 38min | 3 tasks | 7 files |
| Phase 7 P12 | 58min | 3 tasks | 19 files |
| Phase 8 P01 | about 55 min measured, plus reading | 3 tasks | 42 files |
| Phase 8 P02 | 31min | 3 tasks | 16 files |
| Phase 08 P03 | about 3h | 3 tasks | 41 files |
| Phase 08 P04 | about 45 min | 3 tasks | 26 files |
| Phase 08 P05 | about 50 min | 3 tasks | 22 files |
| Phase 08 P06 | about 45 min | 3 tasks | 19 files |
| Phase 08 P07 | about 75 min | 3 tasks | 35 files |
| Phase 08 P08 | about 55 min | 3 tasks | 25 files |
| Phase 8 P09 | about 50 min | 3 tasks | 37 files |
| Phase 8 P10 | about 80 min | 3 tasks | 17 files |
| Phase 8 P11 | about 70 min | 3 tasks | 28 files |
| Phase 8 P12 | about 55 min | 2 tasks | 17 files |
| Phase 8 P13 | about 60 min | 3 tasks | 25 files |
| Phase 8 P14 | about 150 min | 3 tasks | 22 files |
| Phase 8 P15 | about 65 min | 3 tasks | 10 files |
| Phase 8 P16 | about 75 min | 3 tasks | 17 files |
| Phase 8 P17 | about 40 min | 3 tasks | 30 files |
| Phase 8 P18 | about 120 min | 3 tasks | 22 files |
| Phase 8 P19 | about 150 min (two sessions, the baseline input taken between them) | 3 tasks | 22 files |
| Phase 8 P20 | about 45 min | 3 tasks | 51 files |
| Phase 8 P21 | about 65 min (estimated: no start time was taken) | 3 tasks | 10 files |
| Phase 09 P03 | 15m | 2 tasks | 2 files |
| Phase 09 P04 | ~70 min | 3 tasks | 13 files |
| Phase 9 P05 | 47m | 2 tasks | 11 files |
| Phase 9 P6 | 41m | 2 tasks | 11 files |
| Phase 09 P07 | 13 | 3 tasks | 11 files |
| Phase 09 P08 | 32m | 3 tasks | 3 files |
| Phase 9 P09 | 22m | 3 tasks | 8 files |
| Phase 10 P01 | 7m40s | 2 tasks | 3 files |
| Phase 10 P02 | ~28m | 2 tasks | 1 files |
| Phase 10 P03 | 24 min | 2 tasks | 2 files |
| Phase 10 P04 | 18m | 2 tasks | 3 files |
| Phase 10 P6 | ~55 min wall clock | 3 tasks | 12 files |
| Phase 11 P01 | 14m | 2 tasks | 1 files |
| Phase 11 P02 | 27m | 3 tasks | 8 files |
| Phase 11 P03 | 24m | 3 tasks | 2 files |
| Phase 11 P4 | 1h 02m | 2 tasks | 4 files |
| Phase 11 P5 | 55m | 3 tasks | 20 files |
| Phase 13 P01 | 34min | 1 tasks | 25 files |
| Phase 13 P02 | 20min | 1 tasks | 11 files |
| Phase 13 P03 | 27min | 2 tasks | 27 files |
| Phase 13 P04 | 26min | 3 tasks | 25 files |
| Phase 14 P01 | 26 min | 2 tasks | 15 files |
| Phase 14 P02 | 145 min | 2 tasks | 15 files |
| Phase 14 P03 | 80 min | 3 tasks | 6 files |
| Phase 14 P04 | 28 min | 2 tasks | 21 files |
| Phase 15 P01 | 17 min | 2 tasks | 12 files |
| Phase 15 P02 | 22 min | 3 tasks | 17 files |
| Phase 15 P03 | 48 min | 3 tasks | 27 files |
| Phase 16 P01 | 14 | 2 tasks | 4 files |
| Phase 16 P02 | 21 min | 2 tasks | 3 files |
| Phase 16 P03 | 30min | 2 tasks | 8 files |
| Phase 16 P04 | 15min | 2 tasks | 17 files |
| Phase 17 P01 | 19min | 2 tasks | 1 files |
| Phase 17 P02 | 96min | 3 tasks | 18 files |
| Phase 17 P03 | 15min | 2 tasks | 5 files |
| Phase 22 P01 | single session | 3 tasks | 22 files |
| Phase 22 P02 | single session, two commits | 2 tasks | 21 files |
| Phase 22 P03 | single session | 3 tasks | 20 files |
| Phase 25 P01 | about 100min | 4 tasks | 63 files |
| Phase 25 P02 | about 55min | 3 tasks | 23 files |
| Phase 25 P03 | about 45min | 2 tasks | 5 files |
| Phase 27 P01 | 70m | 2 tasks | 5 files |
| Phase 27 P02 | about 95min | 3 tasks | 17 files |
| Phase 27 P03 | 80 | 2 tasks | 65 files |
| Phase 27 P04 | about 70min | 3 tasks | 28 files |
| Phase 29 P01 | 78min | 3 tasks | 32 files |
| Phase 29 P02 | 25min | 2 tasks | 4 files |
| Phase 30 P01 | 1h 34m | 3 tasks | 32 files |
| Phase 31 P02 | 74 min | 3 tasks | 4 files |
| Phase 31 P03 | 2h 41m | 3 tasks | 33 files |
| Phase 39 P01 | 42min | 3 tasks | 4 files |
| Phase 40 P01 | 19m | 2 tasks | 9 files |
| Phase 40 P02 | 46m | 2 tasks | 15 files |
| Phase 42 P01 | 21m | 3 tasks | 13 files |
| Phase 42 P02 | 15m 37s | 2 tasks | 9 files |
| Phase 42 P03 | 11m 54s | 3 tasks | 10 files |
| Phase 42 P04 | 4m 04s | 3 tasks | 10 files |
| Phase 42 P05 | 3m 57s | 2 tasks | 8 files |
| Phase 43 P01 | 42min | 2 tasks | 9 files |
| Phase 43 P02 | 22min | 2 tasks | 8 files |
| Phase 43 P03 | 12min | 2 tasks | 8 files |
| Phase 43 P04 | 11m 24s | 1 task | 2 files |
| Phase 43 P05 | 39m 27s | 3 tasks | 14 files |
| Phase 43 P05 | 41m 40s | 3 tasks | 14 files |
| Phase 44 P01 | 19min | 1 tasks | 4 files |
| Phase 47 P01 | 54min | 3 tasks | 3 files |
| Phase 50 P01 | 14 min | 1 tasks | 5 files |
| Phase 53 P01 | 15 min | 3 tasks | 6 files |
| Phase 54 P01 | 38m | 2 tasks | 2 files |
| Phase 54 P2 | 11m+ | 2 tasks | 6 files |
| Phase 55 P01 | 43m 26s | 2 tasks | 4 files |
| Phase 55 P02 | 27min | 2 tasks | 12 files |
| Phase 55 P03 | 35m 35s | 3 tasks | 10 files |
| Phase 57 P01 | 8m | 3 tasks | 5 files |
| Phase 57 P02 | ~12m | 2 tasks | 1 files |
| Phase 60 P01 | 14min | 2 tasks | 11 files |
| Phase 60 P02 | 10min | 2 tasks | 6 files |
| Phase 60 P03 | 7min | 2 tasks | 2 files |
| Phase 61 P01 | 25 | 2 tasks | 7 files |
| Phase 61 P02 | ~45 min | 3 tasks | 9 files |
| Phase 61 P03 | ~45 minutes | 2 tasks | 9 files |
| Phase 61 P04 | ~29 minutes | 1 tasks | 12 files |
| Phase 62 P01 | 12min | 3 tasks | 5 files |
| Phase 62 P02 | 12min | 3 tasks | 11 files |
| Phase 63 P01 | 75 | 2 tasks | 18 files |
| Phase 63 P04 | 25min | 2 tasks | 5 files |
| Phase 63 P02 | 25min | 2 tasks | 3 files |
| Phase 63 P03 | 8m | 2 tasks | 3 files |
| Phase 63 P05 | 35m | 3 tasks | 28 files |

## Accumulated Context

### Roadmap Evolution

- Phase 57 added: Derive and Freeze a Corrected Source-Bound Public Witness for Beacon Catch — supersedes the de-scoped Phase 56 and preserves its evidence; reopens deferred PLAY-04 only if its bounded positive passes.

### Decisions

Decisions live in the PROJECT.md Decision Register (owner decisions /
recommendations / GSD defaults / open questions are kept separate).

- [v0.17.0]: Phase 56 was de-scoped after its bounded positive missed the frozen slot-1 catcher-top witness; Phase 57 corrected the schedule (KEY_3 at run 2, KEY_9 at run 4), froze the oracle and comparator digests before the run, and passed one positive plus four same-judge controls. PLAY-04 fulfilled; no production, package or release change.
- [v0.19.0]: Phase 62 verified the Phase 61 gate change end to end: the blank-cut snapshot round-trip asserts `mem.gate_open[GMEM] == 1` and refuses the old-close state with reason 79; the selector-2 `stic.judge.disc-gram-store-old-close` makes the fix non-vacuous; `machine.stic.params.shared-constants` derives the frame length and GRAM base from the registry/generated decode. No core, golden, dependency, claim or release change.
- [v0.17.0]: The original phase branch is not published because its range history carries private-path findings; two files were renamed to relative paths and a sanitized snapshot is the publication route. The cited commit SHAs remain local evidence.
- [Init]: Roadmap order follows research (foundations → CPU → memory/refusal → Slice 0 runner+consumer → controllers+PSG → STIC first pass → visible scenario → STIC completion+state+perf). GSD default, reversible.
- [Init]: Visible scenario (Phase 7) placed directly after the first STIC pass, ahead of full STIC coverage (conflict C26). GSD default, reversible.
- [Init]: Variant profiles and peripherals (the research summary's proposed variants stage) are v2 and are not in this roadmap.
- [Phase 1]: 01-01: gate summary steps=<passed>/<expected>; vocab step prints its own pass line; duplicate JSON keys stay a documented undetectable limit
- [Phase 1]: 01-14: sources registry keeps community wiki and docs tree reference-only (no stable single-document hash); Blue Sky page re-hash matches research
- [Phase 1]: C17 recorded resolved-primary from page-image reading of pdf 24, 46, 48, 62 (01-02)
- [Phase 1]: Interrupt-entry (9 microcycles) and reset sequence counts in CP-1610 notes are inferred from timing-diagram time slots, not printed tables (01-02)
- [Phase 01]: 01-03: opcode family table has 74 rows (below D-19's about 90: SDBD as attributes, aliases on one row, one jump row); NOPP transcribed as printed 7 cycles not 7/9; interruptible is no only where the page prints it, else manual-silent
- [Phase 01]: 01-04: C17 resolved-primary, C19 partial; notes candidates became C29-C35 (device-supplied reset PC is C32); log holds 35 entries
- [Phase 01]: 01-04: open/partial default-policy prefix is checked in the discrepancy hook because the records DSL cannot hold a space in a regex
- [Phase 1]: Claim ids are CL-NNNN, strictly ascending; only CL-0002 is established, claims resting on tier4-community, inference or unknown-default-chosen fields stay provisional
- [Phase 1]: text step exempts only the literal placeholder CL-NNNN from claim-reference resolution
- [Phase 1]: 01-06: files step reports tracked=<n> (integrity already owns files=<n>); unknown derived_from ids and cycles resolve to effective-no
- [Phase 1]: 01-07: denylist stat named scanned= (not files=) to avoid clashing with the integrity step key; reference-only registry entries must carry null digests and a note mentioning hashing
- [Phase 1]: 01-08: D-11 unit-suffix rule applies to duration/offset profile keys; ticks_per_X and X_per_Y ratio keys name their units and comply; enforced by the glossary step
- [Phase 1]: 01-08: glossary success line uses doc-files= (text step already emits docs=)
- [Phase 1]: 01-09: cite and sdbd regexes checked in the cp1610-row hook (DSL cannot hold spaces); no cycle value required so NOPP 7 passes; cp1610 step measured 0.7 s so decode stays in cmake -P
- [Phase 1]: 01-11: hygiene success line uses key hygiene-files (not files) to avoid a duplicate gate stat key; allow patterns anchored on grep -o output
- [Phase 1]: 01-11: cmake line budget measured 2154 vs plan limit 1500; not shrunk, recorded as deviation for owner/orchestrator
- [Phase 1]: 01-10: page-internal figure-vs-table differences (GSWD, RSWD, XOR@ printed form) are recorded as resolved second-reader entries; the family table is unchanged
- [Phase 1]: 01-12: single CI job, no cache/matrix/path filter; macOS leg with the C build; revisit ubuntu-24.04 pin after 2026-11-19
- [Phase 02]: C58 (JSR return address) resolved-primary: PC+3 legible on pdf 56; A-06 gap mapping G1-G6 = C46-C51, G7 = C37, G8 = C58
- [Phase 02]: Profile flag fields cpu.interrupt_accept_clears_intff and cpu.ebci_default are JSON numbers (0 = false); the schema has no boolean value type
- [Phase 02]: 02-02: the CPU access log carries read data and the applied wait; the bus port sees the request (wait 0, read data 0)
- [Phase 02]: 02-02: a wait above wait_limit_cpu_cycles abandons the unit with sticky BUS_WAIT_LIMIT, elapsed = offset + 1 + wait (inference)
- [Phase 02]: 02-02: step refuses lines outside 0/1 and an invalid config (IVS_E_BAD_ARG)
- [Phase 02]: 02-02: vector units and events asserted only when listed; full state and 64K memory always asserted
- [Phase 02]: 02-03: harness self-test compiles ivs_test.c directly and links only ivs_warnings and ivs_san, so it cannot depend on core or test-bus code
- [Phase 02]: 02-03: refuse-small-log covers log_cap 0..7 (0 is below the 8-record minimum); log_cap 8 is the accepted control
- [Phase 02]: 02-03: bus-order-matches-log compares kind, flags, addr, offset between port call and log record; data only for WRITE/DW; reads must show port data 0 and wait 0
- [Phase 02]: 02-04: Fault executables (tests/faults.cmake) recompile only the owning TU with IVS_FAULT_<ID> and link plain core and harness copies with ivs_warnings only; c-faults runs them, faults-verdict judges them as a pure checker
- [Phase 02]: 02-04: vector-program-mismatch compares a program word's binary with the whole hex word (generator rule), not only the low 10 bits
- [Phase 02]: 02-04: vector-row-mismatch accepts only leaf rows for a decle; the 0BF TSTR/JR coincidence accepts TSTR or JR, never MOVR (plan 02-05 shows the MOVR R7 bonus with SSS != 7)
- [Phase 02]: 02-04: mame lives only in tools/check/vector-emulator-names.txt; widening the shared denylist-cite.txt stays open for plan 02-18 (6 in-scope lines today)
- [Phase 02]: cp1610-vectors counts a coverage tag only after the vector's own data proves it; a row or policy leaves cp1610-coverage-pending.ids only with all its derived needs (flags, cycles, required addr/branch tags, bus, and for policies a fault naming them)
- [Phase 02]: MVI@ cycles:mod is witnessed by a single-step PULR cycles:base vector of 11 cycles (cp1610-modifier-witness.ids, A-13); the branch direction bit is bit 5 (S on pdf 54, meaning on pdf 47)
- [Phase 02]: Strobes are access records through the bus port (addr = data = 0): STROBE_TCI at elapsed_cpu_cycles + 1 (pdf 33), STROBE_PCIT at cycle 4 of SIN (pdf 34); HLT reports HALT_LATCHED when it sets halt_pending
- [Phase 02]: core-symbols external= counts imports not defined inside the input; c-purity reports the -O2 count as core-imports (2: __stack_chk_fail, __stack_chk_guard)
- [Phase 02]: c-purity source layer is a C preprocessing-number tokenizer (comments/strings/char literals removed); float-literal rule also scans core headers; float/double words .c-only
- [Phase 02]: core-purity-lto is a purity-selftest case, not an overlay control: c-purity forces -fno-lto (D-21 allows the drop since the class stays covered)
- [Phase 02]: Sanitizer prefixes reach the core-symbols ctest only via IVS_SYMBOL_PREFIX_ARGS when IVS_SAN is ON; release archive gets the strict check
- [Phase 02]: 02-08: The decode table holds all 74 rows, most specific first; rows without semantics carry OP_NONE and report UNIMPLEMENTED; decle $0BF decodes to TSTR (TSTR/JR/MOVR give the same result)
- [Phase 02]: 02-08: A register read of R7 sees the PC incremented by the fetch (inference, pdf 28, POL-STK-01); every register-group write goes through ivs_wreg, where an R7 write overrides the PC
- [Phase 02]: 02-08: The MOVR/TSTR/JR coincidence decle is $0BF, not $2FF as plan text says; the vector is cpu.MOVR.coincidence-0bf and plan 02-13 should rename its high-bits vector to match
- [Phase 02]: Immediate reads/writes are figure-basis bus records at offset 4 (pdf 29 read, pdf 31 write) with EA = PC+1 (Fig 3.2.5, pdf 49)
- [Phase 02]: S after right shifts and SWAP is bit 7 (C47); RLC/RRC N=1 use the C48 18-bit link strings with OV as input; N=0 forms keep OV
- [Phase 02]: SARC N=1 takes the RRC link layout (bit 0 to C, bit 1 to OV): inference, the page names no positions
- [Phase 02]: 02-10: direct reads record FETCH, READ of the address word at 4 and ADAR of the effective address at 6 (pdf 30, pdf 11); direct MVO writes at the ADAR phase (inference)
- [Phase 02]: 02-10: pull reads (PULR, @ rows with MMM=6) put the READ at offset 7, after the 3 extra cycles (inference, C36)
- [Phase 02]: 02-10: POL-STK-02 pointer moves before the operation; result wins; ADD@ R4,R4 adds the word to R4+1
- [Phase 02]: 02-10: POL-MVO-01 refuses $264 $26D $276 $27F as sticky UNSUPPORTED_MVO_SSS_EQ_MMM before any effect
- [Phase 02]: 02-11: branch condition = pdf 54 test of bits 2..0 xor bit 3 (negate); NOPP (1000) is B negated and never branches
- [Phase 02]: 02-11: branch displacement read through ivs_imm_read (one PC-advance site); backward target = PC+2 + 16-bit one's complement (C50); taken adds 2 to the base 7 (POL-BR-01)
- [Phase 02]: 02-11: branch bus lists are FETCH at 0 and the displacement READ at 4, figure basis pdf 32; nothing after the displacement BAR is listed
- [Phase 02]: 02-12: BEXT asks port->ebci(ctx, decle & $F) after the displacement READ (pdf 11, pdf 32); NULL provider is false (C57); vector ebci key absent = NULL provider, present (even empty) = provider via has_ebci
- [Phase 02]: 02-12: Jump target = bits 7..2 of word 2 << 10 | bits 9..0 of word 3 (pdf 52); JSR saves R7 after both operand reads (PC+3, C58) in R4+BB; DE 01/10 set/clear INTFF; bus READ at 4 and 8 is inference (C36)
- [Phase 02]: 02-12: Jump DE=11 stops after word 2 with R7 at the offender, 8 cycles, temporary UNIMPLEMENTED (02-13 renames); cpu.J.target-ffff uses JSR R4 so JUMP_TARGET_BITS can fail
- [Phase 02]: 02-13: SDBD double byte data is read inside the shared immediate and indirect readers; every other target after SDBD is refused with UNSUPPORTED_SDBD_TARGET before execution (SDBD check before POL-MVO-01); the high byte READ offset 7 is an inference (C36)
- [Phase 02]: 02-13: The temporary unimplemented fault reason and OP_NONE are removed; jump DE = 11 faults UNSUPPORTED_JUMP_DE; FAULT_LAST bounds validation
- [Phase 02]: 02-13: Suite cpu-sweep compares every decle (with and without DBD) and all 65536 words against the Phase 1 family table via cmake/IvsSweepTable.cmake; no readings differed
- [Phase 02]: 02-14: Interrupt acceptance runs at the start of a RUNNING step (prev_interruptible open, DBD clear; INTR, or INTRM with INTFF; levels never latched); the INT_ENTRY unit is INTAK@0 (R6), DW@2 of R7, R6+1, IAB@5 into R7, 9 cycles, prev_interruptible 0 after it
- [Phase 02]: 02-14: One IAB helper serves reset and interrupt entries (no vector constant); acceptance leaves INTFF unless config interrupt_accept_clears_intff = 1; all 39 interrupt vectors are kind policy
- [Phase 02]: 02-14: Fault prefixes grow only by exact ids: MVO_INTERRUPTIBLE (row-flag site) also fails 12 existing MVO-family vectors, JE_AFTER_BOUNDARY also fails cpu.J.je-sets-intff and cpu.J.jsre-r5; LINES_LATCHED uses a fault-only static latch, which 02-15 HLT vectors holding INTR may leave set
- [Phase 02]: 02-15: Step start order is STPST edge (toggle in RUNNING, resume in HALTED), then a held grant (hold 1 cycle / release = config latency), then at an interruptible boundary stop > BUSRQ > INTR > INTRM; grants never change prev_interruptible (A-02)
- [Phase 02]: 02-15: HALTED units are 1 cycle and ignore INTR/INTRM while BUSRQ is granted and released; the stop entry reports STOPPED; a STPST edge does not report HALT_LATCHED
- [Phase 02]: 02-15: The BUS_WAIT_LIMIT fault unit ends at access offset + 1 + limit + 1 (bounded by config, not the device reply); release latency 0 is refused as a bad config
- [Phase 02]: 02-16: blinded vector copies use opaque v-indices and opaque policy tokens p01..p19 (sha256 order); the gate projects all 12 files every run with a leak scan; the last HANDOFF line for a stem is authoritative
- [Phase 02]: 02-17: all 30 second-reader disagreements resolved for the committed value from the page (pdf 23/30 ADAR labels, pdf 33 TCI order, pdf 48 increment order, pdf 58 SDBD pair total kept under open C34); no vector or core change; second-read=12/12
- [Phase 02]: 02-17: reader protocol and p07 policy statement completed where their wording caused disagreements (bus kind meanings, per-unit record order, increment before operation)
- [Phase 02]: 02-18: D-22 lever 2 applied (4-lane control runner, byte-identical output, runner 73.0 s -> 32.3 s under load); levers 1 and 3 not applied (warm c-build 0.5 s, c-faults 3.2 s); host never idle so the 25 s local budget stays unjudged
- [Phase 02]: 02-18: hosted gate budget (30 s) stays an open item for the final 190-control gate; D-24 supersedes the CI-EFFICIENCY macOS-leg line; C43 independent re-adjudication of the 30 second-read disagreements recommended
- [Phase 03]: 03-01: fault suites registered once in tests/CMakeLists.txt (ivs_fault_suite, ivs_fault_gen); faults .ids files stay pure inventory with a suite header
- [Phase 03]: 03-01: site faults of a suite share one plain object library ivs_fault_suite_obj_<suite> (W7 lever applied)
- [Phase 03]: 03-01: fault ids unique across all faults files (also within a file); site checks use the union of non-GEN_ ids (H3)
- [Phase 03]: 03-02: SHA-256 context has an explicit reserved word: 112 bytes, no implicit padding, assignment is a snapshot (A-04)
- [Phase 03]: 03-02: IvsShaVectors re-derives every vectors.txt line, including the 1,000,000 x a rep line, with string(SHA256); build fails closed on mismatch
- [Phase 03]: 03-02: c-faults runs fault executables in at most 4 lanes: projected phase-end c-faults 9.4 s serial exceeded the 8 s A-07 trigger
- [Phase 03]: 03-03: ivs_core exports only core/include; tests reach core/src through the interface target ivs_core_internal (D-06)
- [Phase 03]: 03-03: a generated core include is accepted only via data/expected/core-generated.ids (read from ROOT); c-purity runs the generator, scans and compiles its output (A-06)
- [Phase 03]: 03-03: writable-data rule (nm b B d D c C) runs only on c-purity's own -fno-pie archives; ctest core-symbols stays imports-only (D-07)
- [Phase 03]: 03-04: the only mutable decode state is a committed segment table of at most 16 {addr, len_words} entries scanned by a bounded loop; it replaces D-20's per-256-word page table because A-01 allows one-word segments at any address (A-08 c)
- [Phase 03]: 03-04: ivs_memsys backing arrays hold 16-bit words for every device; install and raw-poke store whole words and the width formula masks on read (A-05a)
- [Phase 03]: 03-04: a region's physical device is its name up to the first underscore; regions sharing one share its backing and must agree on size_words and device kind
- [Phase 03]: 03-04: write-only alias regions carry conflict C61; C21 stays on stic_regs, stic_alias_read and gram
- [Phase 03]: 03-04: GEN faults on a core-consumed table use ivs_fault_gen CONSUMER core:<src>; an -DMUTATE= in ARGS replaces the default must-fail id
- [Phase 03]: 03-05: literal map mirror column = backing words when the row is an alias or exceeds its backing, - for the sole full-extent home of a device; write-view width = bits a store keeps (0 when dropped)
- [Phase 03]: 03-05: memmap step adds memmap-literal-unknown-tag and memmap-literal-orphan with controls (controls=212; plan 03-06 expects 215); tier-5 refused by tag and by source authority tier
- [Phase 03]: 03-06: profile alias gates follow the literal (STIC aliases stic-regs, GRAM aliases gmem; inference, C61); describe reports the shared backing as an alias's mirror
- [Phase 03]: 03-06: MEM-01/MEM-02 complete by gate evidence (decode dump equals literal in dev and release; row probes at every literal boundary; faults 84); CL-0006 provisional
- [Phase 03]: 03-07: IVSC v1 reasons have stable numbers 1..18, each mapped to one status (spec table in docs/formats/ivsc-v1.md); the parser checks the table size before reading any entry so a lying segment_count cannot over-read
- [Phase 03]: 03-07: long IVSC fixtures (P05, B07, B10, B12) are JSON build records with typed cmake -E sha256sum trailers; any data/cart/*.json edit refreshes FX-ivsc-vectors via tools/cart/manifest-outputs.sh in the same commit
- [Phase 03]: 03-07: SHA fault prefixes not widened (sha256 faults run suite machine only); the loader plan 03-11 still owes the widening; MEM-05/MEM-04 stay open until 03-08/03-11
- [Phase 03]: 03-08: IVSC_TRUST_TOTAL_BYTES drops only the table-smaller half of the implied-size check (memory-safe in the plain fault build); new fixture ivsc.N34-table-short pins that half, which no fixed fixture pinned before
- [Phase 03]: 03-08: IVSC_COUNT_17 lets count 17 pass the count rule and reads the table as 16 entries so the plain fault build stays in bounds
- [Phase 03]: 03-08: CL-0007 is source-expectation and provisional (cartridge.slots unknown-default-chosen); IVSC conformance is to the project's own spec
- [Phase 03]: 03-08: optional libFuzzer target sanitizer list is the cache string IVS_LIBFUZZER_SANITIZERS (default fuzzer,address,undefined; fuzzer,undefined where the ASan runtime hangs)
- [Phase 03]: 03-09: create zeroes exactly the instance bytes (113,456; 16-aligned); calls taking a handle check BAD_ARG before BAD_HANDLE; create order BAD_ARG, UNSUPPORTED, UNKNOWN_PROFILE, BUFFER_TOO_SMALL
- [Phase 03]: 03-09: state digest = per-domain SHA-256 from one 49-row field table (u32 count before arrays, profile index serialized as the id, magic/padding declared not serialized) and the IVSSTATE composite; SHA faults K_WRONG/ROTATE_WRONG/LENGTH_LE widened to machine.digest.
- [Phase 03]: 03-10: load ladder per A-08 (BAD_ARG, BAD_HANDLE, UNSUPPORTED options, BAD_STATE, DUPLICATE_LOAD, OVERSIZED, wrap-proof overlap BAD_ARG, content, expect DIGEST_MISMATCH); refused report writes detail only, image zero
- [Phase 03]: 03-10: IVS_REASON_* 1..18 equal the IVSC reason table, 19..33 are load reasons (span, features, system-image size/width, expect digest, argument, handle, option, state, slot)
- [Phase 03]: 03-10: parser computes trailer check and whole-file SHA-256 in one pass (view.file_sha256); layer-2 span check is the internal seam ivs_machine_cart_span_check
- [Phase 03]: 03-10: no requirement marked complete; MEM-03 system-image shape refusals are tested by 03-11
- [Phase 03]: 03-11: out parameters (load report, info out, digest out, create out) overlapping the instance storage are refused BAD_ARG with nothing written (orchestrator addition; fault REPORT_INSIDE_UNCHECKED); faults now 110
- [Phase 03]: 03-11: refusal rows run per ladder stage: argument BAD_ARG/UNSUPPORTED on priors f,s,c; later classes on f,x; DUPLICATE_LOAD only on occupied slots; lying lengths in heap and inside placements
- [Phase 03]: 03-11: load-level cartridge fixtures name segments with span-relative addresses resolved from the literal map; MEM-03 and MEM-05 complete, MEM-04 waits for 03-12 reset rows, API-06 for 03-13
- [Phase 03]: 03-12: machine time stays in master ticks: the step seam adds elapsed CPU cycles times the registry's ticks_per_cpu_cycle (new registry field in the former reserved u16)
- [Phase 03]: 03-12: reset checks BAD_ARG (kind), BAD_HANDLE, then MISSING_SYSTEM_IMAGE (EXEC before GROM) before any write; power cycle from POWERED; nothing returns to OFF (A-08 d)
- [Phase 03]: 03-12: one shared out-parameter check (ivs_machine_out_overlaps) for create, info and state_digest, guarded by fault OUT_OVERLAP_UNCHECKED
- [Phase 03]: 03-13: data/api/api-effects.json is the D-06 symbol list and D-15 effect table (10 calls, 27 rows, effect none); step api-effects checks it against ivs_status.h, api-statuses.ids, IVS_API lines and the test inventories; OQ-5 residual kept (cited id exists, not that it asserts the status)
- [Phase 03]: 03-13: ninth token/control api-effects-format for table shape; controls=224/224
- [Phase 03]: D5 recorded as decided by D-24 in reset.r7, C32 and C25; hardware read-back stays D10, boot stub stays Phase 4
- [Phase 03]: Hosted gate budget re-baselined 30 s -> 40 s, revisit trigger 50 s (D-38, A-07); no lever applied at phase end
- [Phase 04]: 04-01: gate.sh prints gate-env/gate-cpu (POSIX times via 'command times' in the main shell after the controls wait); job summary only through the EXIT-trap helper tools/check/ci-summary.sh; ci-parity bans any action but actions/checkout, secrets, strategy, runs-on other than ubuntu-24.04 and a gate timeout other than 5
- [Phase 04]: 04-02: ci-record.sh converts ISO times with awk civil-date arithmetic in the shared parser (offline --from-files tests it); ci-log also requires digit run ids and 40-hex shas
- [Phase 04]: 04-02: PKG-04 stays Pending until hosted rows exist in .planning/ci-runs.tsv; orchestrator runs tools/ci-record.sh after each hosted run and evaluates D-45 after 04-10 and 04-19
- [Phase 04]: 04-03: Fault owner TUs are repo-relative (core/ and runner/); file stems unique across both, checked at configure (D-24)
- [Phase 04]: 04-03: Runner outcome values equal their exit codes; F_WALL 0x100 separates wall from budget timeout; non-outcome values map to harness-fail 14
- [Phase 4]: 04-04: runner-scan confines POSIX headers and feature macros to runner/hostio.c (also refusing feature macros as runner CMake compile definitions); no runner file, hostio.c included, may include core internals
- [Phase 4]: 04-05: observation rows (obs.video/audio/input, 144 bytes) sit before slot[] after an explicit obs_pad word; instance 113,600 bytes with no tail padding (asserted); domains 16..18 live, never in the version 1 composite over 1..4
- [Phase 4]: 04-06: ivs_cpu_state_report is 36 bytes; IVS_CPU_STATE_*/IVS_CPU_FAULT_* mirror the CPU internals, pinned by static asserts; observation calls use ivs_machine_span_overlaps directly; run/observation tests live in suite run
- [Phase 4]: 04-07: ivs_machine_run loop tests fault then halt (flag) before each unit; any zero-progress unit ends the loop (INTERNAL unless FAULTED); refusal reasons IVS_REASON_RUN_* 34..40 (BAD_HANDLE reuses IVS_REASON_HANDLE); refusal detail never written into the bytes the handle names
- [Phase 04]: 04-08: generic define pin in api-effects (class table PREFIX|PIN|FORM|EXCL); IVS_STOP_ and IVS_REASON_ pinned; a missing pin file or an empty class fails closed as api-define-unpinned
- [Phase 04]: 04-09: ivs_info grows to 256 bytes (timebase, nominal_frame_ticks, output layout NONE/0); minimum struct_size stays the v1 size 216 (IVS_INFO_V1_SIZE), copy is min(struct_size, sizeof) (A-02); the slicing reference is seam-stepped so a run-path fault cannot move its own oracle (D-07)
- [Phase 04]: 04-10: ivs_machine_run checks caller-owned output buffers in the D-05 slots (BAD_ARG after UNSUPPORTED, BUFFER_TOO_SMALL after OUT_OF_RANGE) and wraps the internal env seam ivs_machine_run_env_internal with the profile layout; a report overlapping a buffer gets no refusal detail
- [Phase 04]: 04-11: the input floor is set by the step seam when the CPU accepts a unit, so run-stepped and seam-stepped twins stay byte-identical
- [Phase 04]: 04-11: per-event validation is two whole-array passes after BUFFER_TOO_SMALL (BAD_ARG order/range/floor, then UNSUPPORTED content); lowest failing index reported
- [Phase 04]: 04-11: an event_count above 65536 names no span for the report rule (found by gate-linux under gcc)
- [Phase 04]: 04-12: input.controllers (profile, tier2-first-party-adjacent, SRC-bsr-2609, C14, D6) = 2; a nonzero controller word at or above it is UNSUPPORTED (IVS_REASON_INPUT_EXTRA_CONTROLLER 54), last check per event in pass 2
- [Phase 04]: 04-13: IVS_CTRL_ bits are pinned by bit index through a new bit value form ((1u << n) read as n) of the generic define pin
- [Phase 04]: 04-13: v1 sizes frozen (request 64 on LP64, report 112, event 32, cpu_state_report 36, ivs_info 216/256); A-02 applies to them from here
- [Phase 04]: 04-13: C14 stays open with the D6 policy; C63-C67 record the D10 hardware questions and the unit-start granularity; next discrepancy id C68
- [Phase 04]: 04-14: stub listing zero fill carries row HLT with text fill ('-' only for operand words); bit groups are exactly 10 digits; header keys are '# key: value' lines
- [Phase 04]: 04-14: tools/pack writes images only to build/<preset>/images (IVS_IMAGES_DIR); the C include of image bytes is generated in tests/CMakeLists.txt and is GENERATED for the run fault suite
- [Phase 04]: listing step copies the vector checker's row loader, decle_leaves and program_word; operand count from the family table's words column; SDBD not modelled (fails closed)
- [Phase 04]: suite pack: ivs_pack --dump-words vs listing.cmake -DDUMP parse, byte for byte; never the core
- [Phase 04]: 04-16: the diag-cpu-1 predicate (data/golden/diag-cpu-1.expect) was derived by hand and committed before the program first ran; run.diag.predicate reads it through a generated include (tests/expect-inc.cmake)
- [Phase 04]: 04-16: run.diag.slice reuses family slice's oracle via ivs_run_slice_halting; it also detects RUN_STOP_BEFORE_OVERSHOOT, RUN_BUDGET_CARRY and INPUT_STATIC_CARRY (allowed collateral)
- [Phase 04]: 04-16: CL-0008 provisional (original-diagnostic); C68 records the stub's $5000 entry and $0340 stack as project conventions; next ids C69 and CL-0009
- [Phase 04]: 04-17: IVSS v1 parser in runner/scenario.c (pure, fixed-size, 42 reason tokens, line 0 = whole file); id and profile required; one unit for all run-to lines and one for all input lines; inputs nondecreasing, run-to strictly increasing, times at most 2^62
- [Phase 04]: 04-17: mem A..B asserts mean every word of the inclusive range equals the value; digest domains by name (composite cpu mem images instance video audio input), 64 lower-case hex
- [Phase 04]: 04-17: -P cmake scripts must start with cmake_minimum_required(VERSION 3.25): cmake 3.28 runs them with CMP0054 OLD and a quoted string in if() can dereference a same-named variable (found by gate-linux)
- [Phase 04]: 04-18: the executor runs every run-to with IVS_RUN_F_STOP_ON_HALT; halted where target was expected is guest-fail, the bound reached where halted/faulted was expected is timeout budget, IVS_STOP_INTERNAL is harness-fail (ivs_runner_stop_observation, pure)
- [Phase 04]: 04-18: report key names pinned (slot.*, exec:/grom: labels, step.<k>.*, step.<k>.assert.<j> with scenario-wide j, cpu.*, input.*, digest.<8 domains>, output.*, host.calls, report.end); host.calls counts read_file/read_user/now_ms/cancel_requested and is the only host-dependent key
- [Phase 04]: 04-18: host vtable read_file(relpath, cap, buf[cap+1]) plus optional read_user(role) for user roles; a matching expect-load refusal ends as pass, a wrong reason or an unrefused load is harness-fail
- [Phase 4]: 04-19: every run-to runs as slices (min(limit, now + slice_ticks), default 1<<22) with the unconsumed input suffix; cancel_requested then now_ms once before every slice; ivs_runner_options {flags, wall_timeout_ms, slice_ticks, max_ticks}, 0 = default
- [Phase 4]: 04-19: --max-ticks (default 2^40) cutting a run-to is timeout budget (detail max-ticks=<m>); the wall cap is timeout 'wall step=<k> cap-ms=<n>' (never golden); scenario wall-timeout-ms only lowers; cancel+wall at one check resolves to cancelled
- [Phase 4]: 04-19: ivs-run: POSIX only in runner/hostio.c (+hostio.h); --content-dir defaults to the scenario's directory; usage errors, unreadable or refused scenarios are exit 14 with no report; --self-signal-after-slices N raises SIGINT in the cancel check after slice N
- [Phase 04]: 04-20: scenario expectations beyond the six inventory columns live in the scenario as # expect-detail: / # expect-stderr: comments; the judge pins outcome.detail exactly and requires each outcome/exit.code pair in data/expected/runner-outcomes.ids
- [Phase 04]: 04-20: D-32 mutants are <FROM>-<TO> ids checked against the listing row; PSHR to MVO@ is MVO@ R3 via R1 (R1=8080), so R6 stays 0340
- [Phase 04]: 04-21: golden key list (scenario.id/profile, outcome, detail, exit.code, slot.*, step.*, cpu.*, input.*, digest.cpu/mem/images/instance/composite, output counts, live-domain digests only when observed); written by ivs-run --update-golden in C and re-derived by the golden step in awk
- [Phase 04]: 04-21: step golden judges dev vs release byte equality apart from host.calls, excluding host-dependent ids (column 4); a live domain is observed only when its report count is nonzero, else none with no digest line
- [Phase 04]: 04-22: archive equality is whole-file sha256 on Linux, member-wise on Darwin (CMake re-runs ranlib at install); pass line archive=sha256|members
- [Phase 04]: 04-22: version-refused also refuses an older minor (SameMinorVersion vs AnyNewerVersion) and requires the built major.minor found under the moved prefix
- [Phase 4]: 04-23: the installed consumer (tests/installed-consumer) replays diag-input-pass from the moved prefix only; its digest lines must equal the runner golden; independence is read from ninja -t deps, the link line and ivs_DIR; pkg-selftest=10/10
- [Phase 04]: 04-24: RUN-04 is gate-checked: data/expected/important-gates.ids (102 lines, 26 gates) and the pure step important-gates; mutant ids also resolve as <suite>.judge.* / <suite>.mutant.*; gap fills api-stop-orphan, pack.judge.patched-word, runner-process.judge.outcome-uncovered, no new fault
- [Phase 4]: Hosted gate budget re-baselined (04-25): 30/40 s wall budgets superseded by median gate_s 75 s plus median cpu_s 200; revisit at last-5 gate_s median > 90 s, any run > 120 s, or last-5 cpu_s median > 200
- [Phase 05]: 05-01: oracle-first plan done with no C; page-reading verdict equations no, shapes yes, amplitude no, DAC labels no; shape and printed-chain rate vectors are source, DAC and unprinted topics are policy; C69..C80 and CL-0009..CL-0015 allocated
- [Phase 05]: 05-01: controller literal (31 rows) transcribed from the cached pin matrix and wiki image before any planning-note table; input and psg-vectors gate steps, 13 controls, steps 35/35 controls 294/294
- [Phase 5]: 05-02: request v2 (psg_log, psg_log_capacity) and report v2 (audio_first_index, psg_log_bytes_written, psg_log_first_index) grow behind pinned minimums IVS_RUN_REQUEST_V1_SIZE 64 and IVS_RUN_REPORT_V1_SIZE 112; the report is written as min(struct_size, 136) bytes and its overlap span is the written byte count
- [Phase 5]: 05-02: write log is the third buffer after video and audio (reasons 55..57); a NULL buffer with capacity 0 means channel not requested (D-17); psg_log versus events is RUN_PSGLOG_OVERLAP decided in stage 4b; steps 35/35 controls 296/296 faults 152/152 under sh, dash and the Ubuntu container
- [Phase 5]: 05-03: PSG storage joins the instance (psg_reg and port_pulldown in MEM, 72-byte ivs_psg_state in INSTANCE, audio rows emitted and prev_levels, domain 19 PSGLOG); composite version 2 with the v1 literals recorded first (5114d8a); IVS_MACHINE_BYTES 113760; goldens moved only on digest.mem, digest.instance and digest.composite, digest.cpu and digest.images equal v1
- [Phase 5]: 05-04: PSG region is device kind psg8 (upper byte 0, C64) with masks from psg.regmap through IvsPsgTable.cmake; every guest access goes through ivs_machine_bus (forwards unchanged until 05-06/05-08); shape and port registers are declared exception rows (x=reads-zero, x=pins) observed in psg_reg; suite psg 40 ids, steps 35/35 controls 300/300 faults 158/158, goldens unchanged; checkpoint-1: lever-required (projection 188.7-195.5 cpu-s vs trigger 190, 0.144 cpu-s per fault)
- [Phase 5]: 05-05: ivs_input_rederive is the only setter of port_pulldown (apply and the refused-step take-back call it); the port read is pure and lives in memsys.c
- [Phase 5]: 05-05: the memmap read rows of the two port registers have w=0 x=pins; the input-visible fuzz compares whole-instance snapshots instead of MEM digests
- [Phase 5]: Time chain: one PSG step = 8 chip clocks = 16 master ticks = 4 CPU cycles; step k stamped k x 16; first chip step after reset is step 1 (05-06)
- [Phase 5]: PSG caught up to the write stamp before the masked store and to the unit end at every unit end, never to a call target (05-06)
- [Phase 5]: Audio layout real: 4-byte samples, 15,060 bytes per frame with slack ceil(U/P)+1; U = 468 ticks derived by exhaustive probe, g = 28 ticks overall (36 instruction only) (05-06)
- [Phase 5]: A layout whose audio format is not PSG levels, and a NULL buffer, use the counting sink: same code, same state (05-06)
- [Phase 5]: Noise register is a profile-driven right-shifting Galois LFSR; shifts every 2 NP steps from the reload; reset loads the seed (05-07)
- [Phase 5]: Envelope is the 16-state machine of the 16 shapes: one state per 2 EP steps, restart on a shape write through the shared write path (ivs_psg_after_write), held at level 0 after reset (05-07)
- [Phase 5]: The DAC table psg.dac.levels is profile data the core never reads: not an ivs_psg_params member, byte-identical core parameters proven at build time (05-07)
- [Phase 5]: Every tagged noise, envelope, period-zero and mixer parameter is proven to be data by a stack-copy perturbation test (psg.profile.*), faults hard-coding one fail exactly its test (05-07)
- [Phase 05]: 05-08: the write log record is appended after the masked store with the catch-up stamp; domain-19 index is the record count; ivs_info publishes W_log from the env so the cut fault is visible to callers
- [Phase 5]: 05-09: audio.chain.check is - unless an audio buffer was delivered on every slice; a mismatch is harness-fail audio-chain; the golden observed rule is count-based for video, audio, input and psglog
- [Phase 5]: 05-09: operator raw outputs are vtable hooks plus options (--audio-raw, --psg-log-out, --audio-out-max-bytes), created exclusively in hostio.c; a capture or stream assert without output buffers is a harness failure
- [Phase 05]: 05-11: fixture pointers use R4 and R5 (only they auto-increment); derivation corrected in dated section (g), original text kept
- [Phase 05]: 05-11: .refpcm golden written from a runner report by a documented recipe; golden step compares it with dev and release refpcm reports
- [Phase 05]: 05-12: C73 text aligned to the profile tag unknown-default-chosen; the D-22 listening check recorded as deferred (no listenable tone), not handed off; AUD-01 confirmed complete with the C11 caveat
- [Phase 6]: 06-01: page-reading verdict: BACKTAB address and 14-bit use are tier 1 (partial), registers, windows and bus hold are tier 4 or defaults; allocation table fixes C81..C105 and CL-0016..CL-0022
- [Phase 6]: 06-01: the diagnostic reads one BACKTAB word set in both modes and is derived against the frame-0 timeline before its listing (133 words, 4 branches, margins in docs/video/diag-stic-1-derivation.md)
- [Phase 6]: 06-02: -g0 on fault-only targets applied (paired cold fault build minus 35.6 container cpu-s, about 18 hosted, no evidence change); r = cpu_s / build_s recorded beside raw triggers (budget 7.8, revisit above 8.3)
- [Phase 06]: 06-03: v3 report and v4 info tails are zeroed locals copied min(struct_size, sizeof); IVS_RUN_F_STOP_ON_FRAME stays refused until 06-09
- [Phase 06]: 06-04: STIC window, interrupt and hold figures tagged tier4-community per the timing-notes evidence table; first_start, fetch_offset and policies stay unknown-default-chosen
- [Phase 6]: 06-05: STIC storage joins the instance (stic_reg[64] in MEM, 528-byte ivs_stic_state in INSTANCE, 12 row latches); composite version 3 with the v2 literals recorded first (21b1ad5); IVS_MACHINE_BYTES 114416; goldens moved only on digest.mem, digest.instance and digest.composite, digest.cpu and digest.images equal v2
- [Phase 06]: 06-06: ADAR (the operand read of a direct-addressed instruction) is a read-like kind for the STIC hook; the plan text listed read, fetch, write and DW only
- [Phase 06]: 06-07: ivs_machine_stic_state reports all 64 stored register words (gate independent); peek stays the bus view; effects only in the bus wrapper
- [Phase 06]: 06-08: stand-in interrupt stack in 16-bit system RAM; release-latency fault drops one cycle (stepper refuses 0)
- [Phase 06]: 06-09: the core renders one card row at a time (the platform stack probe of a 15 KB plane is a forbidden import); ivs_stic_render_plane is a caller-buffer entry point
- [Phase 06]: 06-09: a flagged frame-stop call needs exactly one video slot; the pre-unit INTERNAL guard fires only when a frame could complete in the unit
- [Phase 06]: Plan 06-10: renderer is row-granular and pure (graphics bytes only via ivs_memsys_stic_gfx_byte_internal); Color Stack interim pinned by video.frame.cs-not-decoded for 06-11
- [Phase 06]: 06-11: Color Stack pointer carried through ivs_stic_render_cards_row (cs_pos); frame event stores the final pointer of a display-on frame in cs_ptr; Colored Squares implemented, cut line documented not applied
- [Phase 6]: 06-12: golden keep list moved into the library (ivs_runner_golden_keep); ivsr 3 video row live-gated by the output.video.bytes count rule; operator video outputs mode 0600 with Phase 5 cleanup rules
- [Phase 7]: 07-01: the queued premise (every member lookup parses the whole file) did not hold; the lever was re-aimed at lookups in the vector object, the file-sized element fetch and per-object command overhead, with identical findings (vectors.cmake -46 percent, vector-blind.cmake -50 percent instructions retired)
- [Phase 7]: 07-01: phase7-start: lever-applied; last-five hosted r median 8.02; expected hosted saving about 2 to 3 cpu-s (not 5), headroom about 14 hosted cpu-s against the Phase 7 estimate of 10 to 19; checkpoints C-B after 07-08, C-C after 07-09, close in 07-12
- [Phase 7]: 07-02: oracle first and no C; re-arm form B (main-loop wait) with N = 500 in a band N 183 to 808, mutants N = 100 and 1,150, negative control N = 300; first EIS at frame-0 cycle 6,564 to 6,631 (frame-1 band)
- [Phase 7]: 07-02: channel C is the constant-level gate (mixer 003C) with the tone amplitude deferred one frame through pending words 02F6/02F7; PSG init is 6 writes; 30 PSG records for pass; exact audio windows at ticks 100000, 140000, 160000, 690000, 740000, 760000
- [Phase 7]: 07-02: the settling rule is a time distance (events at least 16,832 ticks from a frame end), so frames 3, 5, 7, 9, 11 and 12 are asserted in pass; SCN-01 accepted by important-gates; the blind second read is requested and plan 07-06 waits for its record
- [Phase 7]: 07-03: ivs_asm is one C17 file of 806 lines (hard stop 1,200) with a shape-driven operand parser, 19 mnemonics and 17 of the 20 refusal tokens; registered like tools/pcm, never installed; the three tokens left (asm-imm-range, asm-sdbd-target, asm-decle-range) arrive with SDBD and DECLE in 07-04
- [Phase 7]: 07-03: the twins of the boot stub (22 words) and diag-cpu-1 (56 words) reproduce the hand listings word for word and column for column; no hand slip, no escape; the comparison is shown able to fail (asm.judge.mutated-twin); suite asm costs 0.05 s release, 0.63 s dev
- [Phase 7]: 07-03: file and usage errors carry no token; the source path must be relative; the header must carry a window; forecast asm.c size after 07-04 is about 975 lines, lever is table packing
- [Phase 7]: 07-04: ivs_asm is complete at 1,137 lines (hard stop 1,200): 78 spellings cover 73 of 74 leaf rows (not MVOI), explicit SDBD, DECLE with row DATA, 20 pinned refusal tokens with one case each; hand slips found by the twins 0, table errors found by the corpus 0
- [Phase 7]: 07-04: tests/asm/pairs.txt has 304 pairs (301 copied from the Phase 2 vectors with SDBD immediate operand words masked to the low byte, three hand cases), all agree at the first run; the four twins reproduce all 300 hand-typed words; asm-imm-range made reachable by widening the evaluator to 0 to 16777215 with per-use limits
- [Phase 7]: 07-04: listing.cmake gains the DATA row rule with two controls (350 to 352) and the toy listing holds one DATA word; docs/diagnostics.md documents the decision, grammar, generated listing form, explicit SDBD and twin discipline; discrepancy C106 records the printed branch range against the decle arithmetic (105 to 106)
- [Phase 7]: 07-04: a gcc-only -Wsign-conversion error in the pairs result line was found by the container gate and fixed in b05a222; suite asm has 45 cases (dev about 3 s, release about 0.4 s on a loaded laptop)
- [Phase 7]: 07-05: boot stub contract 2 (FX-boot-stub-2) is assembled by ivs_asm from boot-stub-2.asm (ISR EQU 5004, JD ISR at 1004) with the reset path word for word that of contract 1; assumption A6 holds (a JD word decodes as row J, so the stub guards and bootstub-rows.ids are unchanged); contract 1, the three diagnostics, every golden and scenario are byte-identical
- [Phase 7]: 07-05: the manifests step now checks recipe.sources digests and tool_sha256 (token manifest-recipe-digest-mismatch, table RECIPE_TOOL_SOURCES for ivs_asm and ivs_pack, control manifests-recipe-source-digest, 352 to 353); asm.c and pack.c are frozen by their recorded digests until a plan refreshes the manifests that name them; asm.regen-<id> regenerates every fixtures asm source and requires byte equality
- [Phase 7]: 07-05: runner content token boot-stub-2 (kind 5, reserved file boot-stub-2.exec, exec only) labelled project boot stub contract 2, not an EXEC from the symbolic kind only; ivsr stays 3; the refusals are runner.parse.edge.* because reasons-named allows one refuse case per reason; one fuzz base names boot-stub-2 so the seeded run reaches kind 5
- [Phase 7]: 07-05: run.stub2.path, run.stub2.handoff and run.stub2.jd-as-j (control STUB2_JD_AS_J, no core fault) count interrupt entries by single-unit stepping: JD gives one entry and R6 0341, a plain J gives more than one (179 measured once) and R6 above 0341; the prefix run.stub2. joins RUN_STOP_BEFORE_OVERSHOOT and RUN_BUDGET_CARRY, the only faults under which the family fails (faults 222/222)
- [Phase 7]: Phase 7 plan 06: Lamp Tone written from the derivation after the oracle and blind record; form B with N=500, render reloads the last byte (+19 cycles, A8 bounds hold)
- [Phase 7]: Phase 7 plan 06: SCN-REARM-LONG uses N=1023 (largest one-word MVII patch); section (g) stays frozen
- [Phase 7]: Phase 7 plan 06: files-trademark-name rule scoped to fixtures, data/scenarios, data/golden, tools, tests; control writes its toy file directly under fixtures/
- [Phase 7]: Phase 7 plan 07: Lamp Tone scenarios and .expect files are mechanical copies of the derivation blocks (pass 55, idle 29, shift 55, swap 49 asserts); the pass .expect is the first playable-guest-progress file and passes golden-shape
- [Phase 7]: Phase 7 plan 07: the pair judge (runner-process.pair.<idA>.<idB>, data/expected/scenario-pairs.ids) relates two reports of one run; idle is decided from input.events 0 in the report; three self-controls reject fake pairs for pair-not-different, input-not-consumed and idle-audible
- [Phase 7]: Phase 7 plan 07: 12 runner-process cases per preset added (71 to 83 executed); local suite time dev 12.0 to 14.4 s, release 6.2 to 6.8 s; repeat, slices and cwd cover the pass scenario only
- [Phase 7]: Phase 7 plan 08: 12 Lamp Tone mutants and one negative row judged on the first clause (with the value read pinned where the derivation states it) and, on the isolation rows, on the complete failing set (fails= column); stub-window rows patch boot-stub-2.exec through ivs_pack --exec
- [Phase 7]: Phase 7 plan 08: SCN-HLT-IDLE patches both words of the two-word idle branch (a halt takes effect after the next instruction; a left-over displacement word ran as SDBD and faulted); SCN-REARM-LONG is N=1023
- [Phase 7]: Phase 7 plan 08: checkpointB-07: lever-required (projection 8.02 + 25 x 0.7 / 41 = 8.45 above 8.3); lever (2), mutant inventories on the release preset only, for the orchestrator; no further test case until it lands
- [Phase 7]: Phase 7 plan 09: the installed consumer replays demo-lamp-tone-pass (prefix scn., six image arguments) and agrees with the runner golden on all nine digest lines and the observed set; it checks slot headers, six lamp pictures, seven declared pair diffs, audio windows and 30 write-log records with its own code, and a 14-call STOP_ON_FRAME loop must end with the same streams and digests
- [Phase 7]: Phase 7 plan 09: the audio window starts are the latest-write bounds of specification A8 (gate before cycle 1,300, deferred amplitude before cycle 250), because the as-built gate write is 14 cycles after the reference figures of derivation section (d); the oracle is untouched
- [Phase 7]: Phase 7 plan 09: checkpointC-07: no-lever (last-five median 8.02, projection 8.04; pkg-install step cost within load noise, at most +0.33 local cpu-s); forward bound for the SCN-02 cases about 8.30 at the S-4 upper unit cost, re-read at the close
- [Phase 7]: Phase 7 plan 10: owner-exec-title is the template of the owner-local route (content exec user and grom user, no cartridge, no assert, run-to 600 frames); skip-ok rows take tests-skipped 2 to 4 and tests-inventory prints one -- SKIPPED line per skipped id and preset; SCN-02 stays Pending until the helper of plan 07-11 and the 07-12 close-out
- [Phase 7]: Phase 7 plan 10: the golden step ties user content to skip-ok in both directions (golden-user-content-not-skip-ok, golden-skip-ok-without-user-content, controls 354 to 356); SCN-02 is an accepted and covered important-gates requirement; FX-owner-exec and FX-owner-grom are uncommitted redistributable-no manifests (manifests 8 to 10, effective-no 1 to 3); no digest and no image enter the tree, D11 not performed
- [Phase 7]: Phase 7 plan 11: ivs-run refuses --audio-raw, --psg-log-out and --audio-wav for a scenario with user content (exit 14, one line, no file, before any storage), so all six derived outputs are refused; tools/owner-run.sh (80 lines) refuses CI, an in-tree path outside refs/, a wrong size and a missing or malformed lock (exit 2), prints the SKIPPED line with exit 77 when no image exists, and hands the runner a temp copy of the template with expect-sha256 lines from the owner's lock (--record writes the lock and refuses to replace one)
- [Phase 7]: Phase 7 plan 11: nine runner-process.owner-run.* cases and the self-control runner-process.judge.owner-run-refusal test every helper refusal, the skip and the identity mismatch on a copy of the helper in a scratch root outside the work tree with zero-filled files only (tests-expected 4598 to 4624, gates 77, lines 264); SCN-02 stays Pending for the 07-12 close-out; cost about 3.0 local cpu-s, projection at most 8.25 under the 8.3 trigger, lever (2) still queued; D11 not performed
- [Phase 7]: Phase 7 plan 12: CL-0023 (playable-guest-progress) and CL-0024 (installed-host-behavior) are provisional by the weakest-field rule, the only allowed wording is 'playable guest progress, for this original program only', and plays and playable are text tripwire claim words (the tier identifier is exempt; control text-untagged-playable, controls 356 to 357)
- [Phase 7]: Phase 7 plan 12: SCN-01 and SCN-02 close on 07-VERIFICATION.md (V1 to V20 automated, H7-1 to H7-5 handed off); SCN-02 is complete on documented-route terms only, D11 stays open and not performed, no claim and no tier; README and packaging state the source-only release posture; D4 records ivs_asm
- [Phase 7]: Phase 7 plan 12: phase7-close: no-lever (last-five hosted median r 7.78 against budget 7.8 and trigger 8.3; gate 146 s and cpu median 335 fire on the slowest build_s of the file, a runner-speed event); final gates sh, dash and container PASS with controls=357/357 faults=222/222 claims=24 provisional=23 tests-skipped=4
- [Phase 8]: 08-01: the new gate step release-assets is step 37 and the later state step becomes 38 (08-CONTEXT D-38 numbered it 37); the step scans FILELIST for binary extensions and selftests tools/check/release-assets.sh on five synthetic-archive cases (four must fail for their token, outer-name-pass must pass)
- [Phase 8]: 08-01: the release asset check is content-based: archive members are judged (prefix, path, extra, missing, binary extension from binary-ext.txt), never the outer name, and the binary rule does not depend on the list (a listed .rom member is still refused)
- [Phase 8]: 08-01: release.yml is held by a per-file ci-parity exemption table (strict tag glob, job-level contents write only there, two run lines, GITHUB_TOKEN only, timeout 15) with nine new controls; tools/release.sh refuses --publish outside GitHub Actions and with --no-gate, and gh is reached only after every check
- [Phase 8]: 08-01: phase8-start: no-lever (last-five median r 7.78 against line 8.3; projection about 7.84 with the measured additions: release-assets costs 0.33 local cpu-s per run and runs three times in a gate); the GNU tar path of release.sh is rehearsed only in an emulated Ubuntu container, the Darwin install archive is not byte-reproducible (ranlib restamp)
- [Phase 8]: 08-02: version policy is three separate numbers; tag == IVS_API_VERSION macros == installed PACKAGE_VERSION is checked by a mode of tools/check/release-assets.sh that the release-assets gate step proves able to fail
- [Phase 8]: 08-02: history findings are pinned by (token, short sha) pair in data/expected/hygiene-history-pinned.ids; a new pair fails the release check, no pass verdict is printed, the baseline file is untouched
- [Phase 8]: 08-02: any commit that changes data/claims.json regenerates the CHANGELOG claim table in the same commit; --release and --publish halt on release-changelog-section-missing until plans 08-20 and 08-21 write the 0.1.0 section
- [Phase 8]: 08-02: the release rehearsal accepts one named Darwin host effect (ranlib restamp of the first member header of lib/libivs_core.a) and requires byte-equal install archives on Linux
- [Phase 08]: 08-03: the oracle derives the delayed frames with shift-tolerant card cells (no grammar construct beyond the plan); F-M4 to F-M6 are hashed under the pinned defaults PD-8 and PD-9, carried by the claim exclusions
- [Phase 08]: 08-03: collision truth table reads sticky bits in the routines of frames 3 and 4 and writes only zero to a collision register; no row depends on a read side effect or a nonzero write
- [Phase 08]: 08-04: the MOB overlay gives a position to the lowest index with a set pixel and only then tests the owner's priority bit against the card layer (a hidden owner still blocks a higher index); part of the pinned priority behavior, nothing asserts it
- [Phase 08]: 08-04: the composition is one path (ivs_stic_compose_card_row) shared by the streamed slot and the whole plane; with every MOB register zero it returns the card row untouched, and the vertical-delay carry of plan 08-06 must not be a stack buffer in the deliver frame (the chain deliver, compose, overlay is 3,040 bytes at -O0)
- [Phase 08]: 08-05: collision is evaluated per television line over the 167 x 105 object grid (ivs_stic_collide_lines per card row inside the one composition path, ivs_stic_collide_edges for the grid lines above and below the plane), accumulated in a local uint32_t[8] and ORed into the register file at the frame end by ivs_memsys_stic_collision_or_internal; the grid has no column right of the plane, so the border bit never comes from the right edge
- [Phase 08]: 08-05: the own bit of a collision register is never set by the frame writer, but a CPU write of it is still stored (write mask 03FF kept as the plan and the Phase 6 tests say); rule STIC-R44's own-bit write rule is an open item for the owner of the regmap literal
- [Phase 08]: 08-06: the plane rows of a frame, streamed or whole, come out of one row generator (ivs_stic_rows): source card rows composed in order into the one card-row buffer, output row y is source row y - v finished in place (delay shift, exposed area, MOB margin, strips painted last); no carry buffer or re-render exists, the deliver frame is 2,528 bytes at -O0 and the chain deliver, rows_next, compose, collide is 3,536
- [Phase 08]: 08-06: collision is evaluated on the undelayed scene (an unpinned choice, stated in stic_frame.c and the reference notes); the three delay selectors video.border_follows_delay, video.delay_exposed_fill and video.delay_mob_in_exposed are exempted by name from the glossary duration-suffix rule (the word names the picture delay registers, not a time): the orchestrator confirms the exemption or renames the fields
- [Phase 08]: 08-07: the scene words of ivs-diag-stic-2 are ten tables of 27 words (two decles per word) written by a loop of eight groups of three plus three straight words, so the longest routine (selector BD, frame 3) ends its register work at frame cycle 1,634 (bound 1,900, window close 2,000); a table word is two decles, so a mutant patches the decle that carries the change (STIC2-MOB-X-ZERO leaves X word 0600, X coordinate 0)
- [Phase 08]: 08-07: the six STIC2 program mutants run their scenario only on a Release build (fifth argument of runner-process, a genex) and are judged statically otherwise, same ids and no skip-ok (D-40); the program follows A5 to the letter, so the frame counter relies on the zero power-on RAM default (open item for the owner: an explicit store would be a new oracle commit)
- [Phase 8]: 08-08: the own bit of a collision register on a CPU write is an explicit unknown-default-chosen pin (the source says it reads 0, the default keeps the write mask 03FF; frozen Phase 6 literal and tests unchanged, PD-7 amended by an addition to the derivation); collision on the undelayed scene and the zero power-on RAM frame counter are claim exclusions and assumptions, not oracle changes
- [Phase 8]: 08-08: checkpoint A reads lever-required (median r 7.78, projection 8.06 to 8.18 against the 8.0 rule of the orchestrator): no further test id, fault or control in waves B and C until the orchestrator answers; lever (2) is queued as the first task of the next wave; the D-36 split trigger is the orchestrator's decision
- [Phase 8]: 08-09: wave B opens oracle first and with no C: the state gate step (38) holds the digest field table text, the 88-row hidden-state checklist (STATE 51, IMAGE_BEARING 3, BOUND 28, PAD 6; magic is BOUND), the 18 hard-point cuts and the hand-derived schema literal with its SHA-256 pin; IVSN v1 is 612 + 3,655 + 32 = 4,299 bytes and its eight machine-level digests are informational (D-41); one witness per row and every cut used (the plan examples left four cuts without a row)
- [Phase 8]: 08-09: the blind read of the checklist (member list from the struct headers, class definitions only) is requested in docs/state/checklist-second-read-request.md with first line pending; the orchestrator builds the blinded files and runs the reader, plan 08-10 starts only when the record docs/state/checklist-second-read-record.md says state: closed; STA-01 and STA-02 stay Pending
- [Phase 8]: 08-10: the digest field table is the single serializer: every one of the 88 rows carries its snapshot class in the former reserved member (now snap, same size), written as the seventh argument of the row macro and held equal to the checklist by the state step; one filter line after the domain test and a state-only sink flag give ivs_machine_state_preimage (lengths 35, 2761, 615, 51, 63, 79, 51 as derived on paper); the digest path leaves the flag 0, so no digest literal, golden or DIGEST fault site moved (8 sites before and after)
- [Phase 8]: 08-10: ivs_psg_state_validate carries every bound derived from the chip step functions (three more than the plan listed: the noise counter, the running-envelope level relation, held implies counter 0), refuses the all-zero state of an OFF instance (save is refused while OFF), and is shown true of the grid, 52 engine vectors and the nine stand-in programs; the Lamp Tone runs reach it only in the round trip of plan 08-12
- [Phase 8]: 08-11: the IVSN v1 writer reproduces the oracle of plan 08-09 in every figure: header 612, sections 35, 2761, 615, 51, 63, 79, 51 at 612, 647, 3408, 4023, 4074, 4137, 4216, trailer at 4267, total 4299, and the schema digest 6cd4932f...b193 built from the live table descriptors equals the hand-pinned literal; the profile parameter digest 89ad6507...0522 hashes four per-profile constants over generator table text with the comments removed (a cite edit moved none, a value edit moved exactly one)
- [Phase 8]: 08-11: ivs/ivs_state.h adds ivs_machine_snapshot_size and ivs_machine_snapshot_save (refusal order arguments, handle, overlap, OFF, capacity; nothing written into the buffer on a refusal; out_written inside the buffer and a capacity past the address space are BAD_ARG); no image byte is ever written (state.save.no-image-bytes, fault SNAPSHOT_IMAGE_BYTES_EMBEDDED); the stepped boot snapshot is pinned (5000 units) and identical in the dev and release presets; IVS_E_STATE_MISMATCH stays with plan 08-13; STA-01 and STA-02 stay Pending
- [Phase 8]: 08-12: ivs_snapshot_describe is the instance-free face of a separate reader (machine_snapshot_read.c, the layout constants moved into machine.h without changing a byte): it checks the container in the order of the specification up to the trailer and the form of the profile id (the length bound before any read, magic, versions, schema, total against the length and the derived size, section count, the section table entry by entry, the trailer, then the id form), with the 14 reasons 58 to 71 on five statuses; where the plan prose read differently the specification won: the id form is judged after the trailer and the section lengths are not compared with the derived lengths by the reader (restore does, reason 80, so it stays reachable)
- [Phase 8]: 08-12: a refusal writes only reason, byte_offset, section_index and the header facts the supplied length let it read (versions from 12 and 24 bytes, total from 16) and keeps struct_size and every other member, a success writes the 360 bytes and keeps a larger caller's tail; the matrix of 406 rows (381 refusals and 25 accepted rows) is written from the specification, each row runs twice into a 400-byte report poisoned 0xA5 and 0x5A, the sweep of every length from 0 to 4300 uses exact heap buffers under the dev sanitizer (a fault build adds a zeroed tail), every reason is expected and produced by a row, and a self-control corrupts one expectation per family; faults SNAPSHOT_TRAILER_UNCHECKED and SNAPSHOT_LENGTH_TRUSTED fail exactly their ids; STA-01 and STA-02 stay Pending
- [Phase 8]: 08-13: ivs_machine_snapshot_restore validates everything into a probe (the CPU, PSG and STIC structs, the input row and the few scalars the invariants read, about 800 bytes) and then commits with a table-driven pass that cannot refuse: STATE rows decoded, PAD rows zeroed, no BOUND or IMAGE row written, the phase becomes POWERED; the check order is the specification's (arguments, handle, overlap 81, the reader 60 to 71, profile 72 73 74, slots 78 75 76, lengths 80, counts 77, frames and ranges 78, derived invariants 79); IVS_E_STATE_MISMATCH (-24) is added in one change with the reserved band narrowed to -25..-31, the ten reasons 72 to 81 are pinned and the call has 9 refusal rows
- [Phase 8]: 08-13: the matrices are written from the specification (180 table rows against four targets and 20 argument rows, each run twice into a poisoned 400-byte report compared whole, the whole target instance byte-identical afterwards, repeated against poisoned non-trivial targets with the nine digests), a restore into a poisoned target equals the source byte for byte at 13 cuts, three faults fail the id named for them, and the invariants were held against 411,075 unit boundaries of 23 programs: INV-2 corrected (the reset state), INV-3 strengthened (previous levels three four-bit levels and a byte of 0), INV-6 kept (decided true), none dropped
- [Phase 8]: 08-13: cost checkpoint B reads the median of the last five hosted rows, 7.98 (row c57328a contains plans 08-09 to 08-12): checkpointB-08 no-lever, with the margin to 8.0 (0.02) and the reading about 8.16 to 8.27 at the end of wave B stated; the wave B additions are priced by measurement (suite state 2.17 dev and 1.05 release cpu-s, 8 fault runs 5.87, the nine digests of the atomicity sweep the first trim); STA-01 and STA-02 stay Pending until the hard-point suite of plan 08-14
- [Phase 8]: 08-14: the hard-point suite: 18 cuts found by a witness scan over the step seam, pinned in data/expected/state-cuts.ids through a generated include and re-proved by three witness ids (first occurrence equals the pin, the public run call ends exactly on it with the scan's bytes, the instance part of the predicate holds); the comparison restores each cut into a 0xA5-poisoned target and compares the whole instance and the nine digests at once, then the concatenated video, audio and PSG log streams, the first indexes, the run and public reports and the final instance with the uninterrupted run; every cut agrees; the designed latch program discriminates a restore that recomputes stic.row_latch (8 of 15,296 bytes differ); the fault SNAPSHOT_STIC_ROWS_OMITTED is caught by state.cut.stic-points (its must-pass id is state.witness.stic-points); the snapshot at every cut is a fixed point and independent of slicing and the SHA-256 at three cuts is pinned and equal in the dev and release presets
- [Phase 8]: 08-14: the runtime row-omission sweep puts each of the 51 STATE rows back at its witness cut with other values (the complement first, each candidate judged by the restore's validators and invariants): 39 rows diverge in behaviour, 3 in a public report only, 9 are exempt (four chains, obs.input.count, obs.input.words, psg.env_level, stic.cs_ptr, stic.late_grants) with an argument each; it found weak witnesses and the cuts were corrected (HP-STEAL-A the boundary before the first grant 74,928, HP-STEAL-B the boundary before a release 79,008, P-PSG a triangle envelope so env_dir is non-default, HP-ENV-MID 9,504) while the frozen checklist was left untouched: the amendments are the appended notes data/expected/state-sweep-notes.ids (an edit of the checklist file was refused by the permission system); the cost stop rule did not fire (about 3.2 hosted cpu-s added, the nine fault runs sum to 6.7 local cpu-s); STA-02 stays Pending until plans 08-16 and 08-17
- [Phase 8]: 08-15: the corruption and fuzz family (state_fuzz.c, 12 ids, no core change, no fault, no control): every case runs through one checker (a documented status and reason pair, a refusal leaves the whole 114,416-byte target equal to a baseline copy and writes only a poisoned 400-byte report, an acceptance writes only STATE and PAD rows, zeroes the PAD rows and re-encodes every changed section, on a bounded subset all seven sections, a full save with the eight informational digest fields and the trailer taken from the input, the report of describe and a 6,000-tick run, two attempts identical) and its expectation is written from docs/formats/ivsn-v1.md: a position classifier of 19 classes for a single flipped byte (reason, offset, section and slot kind) and a model of the container layer for several bytes or a lie about the length; the classifier agreed with the code on 8,598 unsealed, 8,598 resealed and 9,792 header-bit flips at the first run and the model on 4,484 describe cases
- [Phase 8]: 08-15: truncations 4,299 and byte flips 8,598 all refused; resealed flips 3,190 (1,258 refused, 1,932 accepted), header bits 3,968, 126 length and table lies, 28 semantic lies, saturated counters and the clock at its largest (the machine reaches 2^63), 1,200 seeded random cases, 4,484 describe cases on heap buffers of exactly the input size, 10 handle cases, 623 cases twice, and a judge of 49 controls; the plan's literal sets (8,598 resealed attempts and 9,792 header bit cases) were run once in a scratch edit and pass, and are not built (+1.3 dev and +0.8 release cpu-s); two acceptances are pinned and recorded, not closed (the STIC register words are not checked against their write masks, machine time is not tied to a unit boundary); the libFuzzer target fuzz_snapshot.c was built with Homebrew LLVM 21 and ran 100,000 times from one valid snapshot without a violation; the cost stop rule did not fire (suite +1.55 dev, +1.00 release, fault runs +1.0 to 1.4: about 6.2 hosted cpu-s, the projection about 8.13 to 8.21 against the line 8.3); STA-01 and STA-02 stay Pending until plan 08-17
- [Phase 8]: 08-16: the round-trip hook of ivs-run (ivs_runner_options.roundtrip_ticks with the flag IVS_RUNNER_OPT_ROUNDTRIP, ivs-run --roundtrip-at-ticks <n>): at the first unit boundary at or after every multiple of n the executor saves the machine into a buffer of its own, resets it to power-on and restores the bytes, and the report is the plain report apart from host.calls for five scenario families in both presets (diag-boot-pass 600: 3 cuts, diag-ctrl-psg-pass 5,000: 3 with input events, diag-stic-fgbg-pass 20,000: 4 in a displayed frame, demo-lamp-tone-pass 90,000: 8 across twelve frames and six events, diag-stic2-collision-pass 150,000: 4 with the collision registers of frame 1 carried through the cut that the scenario's own asserts read out in frame 3); no cut at the end of a run-to, more than 64 cuts is the harness failure roundtrip-cut-cap, and machine time is read after the reset and the restore so a cut that did not happen is a harness failure and not a silent no-op; the process comparison has a host.calls vacuity guard and a self-control with two fake runners; a core that skips the STIC register words on restore fails exactly the two STIC process cases; no report key, no golden, no file, no core file
- [Phase 8]: 08-16: the fifth installed-consumer replay (snap_session, no new image argument, 29 snap. lines, consumer-lines 135 to 164, pkg-selftest 17 to 19): Lamp Tone saved mid-frame (tick 450,032, frame 7, three events applied) through ivs_machine_snapshot_size and _save, described without an instance, restored into a machine another run dirtied after a damaged copy was refused by its trailer, equal to the source through nine digests and the CPU and STIC reports, a save of the target is the snapshot, and the end digests are those of the straight run, compared with data/golden/demo-lamp-tone-pass.digests through the prefix snap; the public API has no call reporting the applied-event count, so the host keeps it beside the snapshot (open item for 08-17); the file options of the runner stay deferred (D-18); 10 test ids (tests-expected 4912 to 4932), no fault, no control; the cost stop rule fired on the upper end before the cost commit (3.2 local cpu-s, 8.25 to 8.33) and not after it (1.6 local cpu-s: the 65 cuts of the cap id run whole in the normal executables only, reported under the 19 runner fault executables): the projection about 8.18 to 8.28 against the line 8.3; STA-01 and STA-02 stay Pending until plan 08-17
- [Phase 8]: 08-17: the state wave closes on recorded terms: ivsn is a rights-bearing extension by name (tools/check/binary-ext.txt and .gitignore, the control files-unlisted-binary-ivsn shown to fail without the list line, controls 378 to 379), docs/owner-images.md states that a snapshot of an owner-image run is derived rights-bearing material and that the core writes no file and the runner has no snapshot file option in this phase; the persistence policy (open question 8) is decided as a delegated decision: bytes only from the core, files are a host's policy, no default location, exact-build and not archival, reversible by adding sections and raising the schema version (text in the 08-17 SUMMARY for the Decision Register)
- [Phase 8]: 08-17: CL-0028 (provisional, tier deterministic-repeatability, artifact tests/state/state_cut.c, 51 profile members) states for one build and one profile that snapshot, restore into a poisoned or dirtied target and run equals the uninterrupted run at the 18 hard points and that the named classes of bad snapshots are refused with the instance unchanged; the note carries the oracles, the same-model-family caveat, the 9 exemptions of plan 08-14 (data/expected/state-sweep-notes.ids), the two known acceptances and the Excluded on purpose list (no cross-build, hardware, timing or file claim; informational digests; trailer is integrity not authenticity; no big-endian host; D10 and D11 not performed); claims 28, provisional 27, CHANGELOG table regenerated
- [Phase 8]: 08-17: important-gates.sh accepts STA-01 and STA-02 and the registry names 22 mechanisms over six gates (nine faults, six judges, seven controls; gates 83 to 89, lines 282 to 304) with one toy line per requirement in each of the ten toy registries and no CHECK, EXPECT or FORBID file changed; STA-01 and STA-02 are marked complete in REQUIREMENTS on stated terms (provisional claim, one build and one profile, same-family blind reader, nine exempt rows, informational digests, no file persistence, file options deferred, applied-event count without a getter, nothing measured); PRF-01 and REL-01 stay Pending
- [Phase 8]: 08-18: ivs-bench (tools/bench, target ivs_bench, two C17 files: bench.c in ISO C and bench_host.c, the only file with the monotonic clock and the process CPU time) verifies iteration 0 of every workload against the committed golden through ivs_runner_golden_keep and against the final tick of the workload table before any clock is read, and refuses a mismatch with `bench-refuse`, exit 15 and a row with every numeric column empty; TSV `bench-format 1` in three groups plus the ci_time pointer, tier repeatability-only; --verify-only reads no clock and is the only mode the gate runs; workloads bench-lamp-idle (120 frames), bench-lamp-input (64 events: the six of demo-lamp-tone-pass verbatim, 58 self-recorded, 32 moved by the settling rule) and bench-lamp-cold (the existing demo-lamp-tone-pass) in data/bench/workloads.tsv with two new scenarios and goldens (goldens 27 to 29); suite bench with 8 ids, shown able to fail against two broken stand-ins of the tool; control c-build-unlisted-bench-source (controls 379 to 380); no file under core/ or runner/ changed, no claim, no threshold; PRF-01 stays Pending until plan 08-19
- [Phase 8]: 08-18: cost: the bench suite adds about 1.94 local cpu-s (dev 1.69, release 0.25) and the two scenario ids 0.38, in all about 2.3 local (3.9 hosted, about +0.075 in r): the checkpoint C bound of about 0.4 local for the remaining plans is exceeded, the projection reads about 7.94 by the last-five median 7.86 and stays under 8.3; the cost is process start-up under the sanitizers (15 launches of about 0.09 cpu-s); trims are named in the 08-18 SUMMARY and not applied
- [Phase 8]: 08-19: bench-lamp-snapshot is a row of data/bench/workloads.tsv over the idle scenario (cadence 1,792,080 ticks, three cuts in the 120-frame run) and ivs-bench hands the cadence to every execution through IVS_RUNNER_OPT_ROUNDTRIP, so its digest precondition is the idle golden: a save, reset and restore every 30 frames must reproduce the idle report before any figure is printed; a run in which the hook made no cut is a harness failure of the tool; ids bench.verify.bench-lamp-snapshot, bench.workloads.table-consistent (with three broken scratch tables) and bench.baseline.record-format (with four broken scratch records); docs/bench.md says what a figure is and is not (repeatability-only, never evidence, never a claim; lat_first_ms is the first timed iteration of a warm process; about 43 percent of a verified run is SHA-256); important-gates.sh accepts PRF-01 with two lines under the gate prf01-digest-first (gates 89 to 90, lines 304 to 306) and each of the ten toy registries covers it; no claim row for a benchmark
- [Phase 8]: 08-19: the baseline record data/bench/baseline-darwin-arm64.tsv is the orchestrator's release-preset input unchanged under a three-line comment block, host class darwin arm64 18 cpus, 2026-11-15, and it was taken on a host that was NOT idle (load average 5.96 on 18 cpus, kept verbatim on its idle line), so it is informational and an idle-host record replaces it by a reviewed change; only its format is checked and no number is compared with a threshold; PRF-01 is marked complete on stated terms (named workloads verified before any figure, refusal control, separate groups, CI time a pointer, no threshold, no optimization in Phase 8, no claim, repeatability-only); REL-01 stays Pending; cost of the plan about 0.33 local cpu-s (+0.011 in r), projection about 7.95 by the median, under 8.3
- [Phase 8]: 08-17: cost checkpoint C reads the median of the last five hosted rows, 7.98 (rows 8.17, 7.98, 7.28, 7.86, 8.29; the newest row 1a27cdd contains wave B as far as plan 08-16): checkpointC-08 no-lever by the rule, with the readings at the lines stated (newest row plus the remaining additions 8.30, median row counted 8.18 to 8.29), wave B measured at about 21.4 hosted cpu-s (suite state 3.30 dev and 1.94 release, nine fault runs 5.50 under the target of about 6), the remaining plans bound to about 0.4 local cpu-s, the lever order (3) next and the first trims named
- [Phase 8]: 08-20: the stale-text sweep fixed false statements before the tag: the README sentence that no release exists (now a tense-free statement that releases are pre-releases of an exact tested commit and that publication follows the delegated release flow), the installed file counts and the Release content of docs/packaging.md, the CHANGELOG section [0.1.0] (the former Unreleased body, eleven files and five headers), the digest composite version 3 in one header comment and one call record, the ROADMAP, REQUIREMENTS, STATE and PROJECT statements that showed D1 to D9 and D12 open, the Phase 8 plan list, the PROJECT validated list on recorded terms (REL-01 excluded) and the register rows OQ8 (persistence) and OQ11 (performance targets), and Phase 7 lessons 13 to 18 in PLAN-LESSONS; no count, test id, fault, control or golden moved (steps=38/38 controls=380/380 faults=235/235 goldens=29 tests-expected=4958 tests-executed=4954 tests-skipped=4)
- [Phase 8]: 08-20: requirements-completed was backfilled into the 39 SUMMARY files of Phases 4 to 7 that lacked it (the plan's own requirements field verbatim, one added line each); the three-source check over Phases 1 to 7 reads 45 requirements and 0 findings (11 requirements of Phases 5 and 6 had no SUMMARY before); 08-ACCEPTED-DEBT.md records the six draft validations, the STATE deferred items, the open review items of Phases 4 to 7 and the items deferred out of Phase 8 (the snapshot file options, 192-line video publication, libFuzzer in CI, SHA-256 frame-hash optimization, D10, D11, a history rewrite, name clearance); it changes no requirement mark and no claim; REL-01 stays Pending (D-28)
- [Phase 8]: 08-21: stage 1 of REL-01 is recorded and REL-01 stays Pending: 08-MILESTONE-CLOSE.md holds the eleven sections A to K with A, F, G and J pasted from tools/release-readiness.sh (the full history scan: six findings, all six on the pinned list and printed with their recorded disposition, none new, never recorded as a pass; 253 s of wall time on the head of plan 08-20), 08-VERIFICATION.md follows the Phase 7 layout (status human_needed: SC1 to SC4 hold on recorded terms, SC5 at stage 1; 20 V-rows with the commits read from git log), every fact that exists only after the merge is the literal placeholder (the push run, the open pull request and issue counts, the ruleset read, the artifact commit and the release decision), and the release is not started: paused by the owner's decision after Phase 8, relayed by the orchestrator, so no tag, draft, release, push or gh call exists
- [Phase 8]: 08-21: the Decision Register gained four rows (the draft pre-release D-29, the three version numbers D-30, the milestone tool's tag step D-31 and D-42, the history disposition D-33 with the owner-veto note), PLAN-LESSONS gained lessons 19 to 24, the STATE deferred items were refreshed from 08-ACCEPTED-DEBT.md, and RELEASE-OPS.md item h holds the grep that proves no placeholder remains and the order of the orchestrator's stage 2 actions; cost close phase8-close no-lever (the last-five median r is 7.80 against the budget 7.8 and the line 8.3; the five rows contain wave B and the newest contains every plan through 08-20; both raw triggers fire and r sits at the budget, read as runner speed with the stated caveat)
- [Phase 09]: Wave A1's cost record recomputes the last-five window from the committed rows (median 7.696) and prints the allowance as priced with its recomputation beside it, never instead of it
- [Phase 09]: Lever (3) is recorded as a 0.12 local cpu-s ceiling that cannot move r; trim (b) is declined in writing; the lever and trim (a) alternated before/after stays an open item with its reason rather than a figure that was not taken
- [Phase 09]: The header's phase enumeration was replaced by one phase-to-plan table rather than extended in place: a prose list of phases is what rotted (it said Phase 4 to Phase 8 and omitted Phase 1 to Phase 3), and the two token sentences now say 'the accepted set above' instead of re-listing phases.
- [Phase 09]: The real registry is counted over non-comment rows (24/0 filtered) and the ten toy registries over git diff --numstat (17/0 each); the 68-vs-24 numstat gap on the real registry is its # Plan 09-04 and 17 # <REQ>: comment blocks, which lines= never counted.
- [Phase 9]: 09-05: the important-gates must-be-covered set is derived from the requirement records minus a seven-row exclusion ledger; EV-02 joined the ledger because 09-04 marked it Complete (51 - 7 = 44 = registered)
- [Phase 9]: The toy-registry drift check excludes comments and runs in both directions, so an undeclared drift and a stale DEVIATION declaration are both refused; the nine declarations were copied from measured comm output (44/43/45 rows, not the plan's stale 27/26/28)
- [Phase 9]: The per-step pass line is required to be the last non-empty line in good_one, proved by a copied-CHECK_DIR case in runner-selftest.sh because no control directory can reach a token the runner itself emits (A-02/O2)
- [Phase 09]: 09-07: the SRC- class is [A-Za-z0-9_-]+ with no dot, measured (11 tokens, 0 unregistered; the research's dot class extracts 3 unregistered .pdf tokens)
- [Phase 09]: 09-07: manifest outputs are anchored to two roots, fixtures/<dirname>/ or data/, because FX-ivsc-vectors writes data/cart/*.json and a fixtures-only rule refuses the pristine tree
- [Phase 09]: 09-07: the memmap generator's refusal is additive, not a short-circuit, so the six existing memmap controls keep their pinned tokens; memmap-generator-missing is proved by a committed selftest case
- [Phase 09]: The preflight class is derived by grep over step source text (neither IVS_GATE_DIR nor build/) and printed in the run header, so a reclassification is visible rather than silent
- [Phase 9]: Plan 09-09: every bookkeeping correction is an appended note beside the measured value, the seven draft VALIDATION.md files are rows citing 08-ACCEPTED-DEBT.md section 1, and the EV-01/EV-03/EV-04 flip lands with its three exclusion rows so 54 - 10 = 44 = 44 holds
- [Phase 10]: The documented route is the source archive plus the release preset; nothing downloadable is runnable, so the route is build-from-source and no install claim is made (A-01)
- [Phase 10]: docs/running.md quotes the measured nine-line tail with host.calls qualified by slice size (11 default, 1599 at --slice-ticks 1000) rather than dropped
- [Phase 10]: The golden comparison is the committed data/golden/demo-lamp-tone-pass.digests body (124 of 124 lines) against a 131-line report; no second expectation was invented
- [Phase 10]: docs/presentation.md cites tools/check/core-symbols.sh:163-173 and its committed stand-in instead of adding a second colour mechanism (A-02); the mechanism (51515f1) is an ancestor of the policy (b5ad01d), an inversion of GUARDRAILS 2.9 recorded rather than claimed away
- [Phase 10]: the release rehearsal gains --source-route: the archive a release carries is extracted, built cold, run on the demo and compared with the committed golden by a verbatim copy of the gate's filter; release-time only, no gate step, no control, no claim
- [Phase 10]: Amendment A-04 predicted lines=335; the mechanism's stats line counts registry rows only, so the measured value is 333 (three registry rows; the two exclusion rows live in a different file). gates 107->109. The rule stands, the figure is corrected by measurement.
- [Phase 10]: The three requirement flips land with their five ledger rows in one commit: EV-05 gets three registry rows (two claims controls, one text control), PKG-05 and TOOL-04 get exclusion rows. Identity 57 - 12 = 45 = 45.
- [Phase 11]: Nine refusal tokens, not seven (A-11-02): arity carries the line-shape triggers and trailing the file-shape triggers
- [Phase 11]: The ivsl v1 document is committed before any code; the seven-field table cannot express a digest, a name, a length, a byte or a path, and the absence is enforced by the writer and runner.record.no-content-digest
- [Phase 11]: the document's content-value trigger is fed to arity, where the document and the parser both put it, not to unknown-directive
- [Phase 11]: a 20-digit at_tick field is arity, not tick-bound: the decimal reader refuses the field's width before the bound is judged
- [Phase 11]: the tick bound is pinned as IVS_SCN_TIME_MAX - 1 accepted and IVS_SCN_TIME_MAX refused, because the parser refuses tick >= IVS_IVSL_TICK_MAX
- [Phase 11]: hex runs are counted in both cases in runner.record.no-content-digest: the project's digests are lower case, so an upper-case-only scan would miss the stand-in's value
- [Phase 11]: no-content-digest lands in 11-03 rather than 11-04: both halves live in the record section of tests/runner/runner_exec.c
- [Phase 11]: the log is deliberately absent from the three content-user refusal blocks (D15) and a static assertion keeps it so; the no-log witness of the stripped demo copy ends guest-fail, not pass
- [Phase 13]: The rights ledger is judged as a second limb of the manifests step (rights_check() before the single gate_finish), never as a new step: steps stays 38 and the ledger row resolves through data/expected/controls/rights.ids.
- [Phase 13]: A ledger row's id is collected before the shape verdict, so a row whose disposition is missing is refused once by name and never also produces a spurious rights-id-missing.
- [Phase 13]: Rights ledger: every new RTS-01 row is refused or owner-local-only with source null, so libretro-abi stays the only cleared row and rights-cleared=1 is the count that catches a row added to make the ledger look answered.
- [Phase 13]: Rights ledger: core-info-strings carries an empty tokens list as a recorded answer, because the field names it would refuse are governed by the cleared libretro-abi row and a non-empty list would make one row refuse what another clears.
- [Phase 13]: Rights ledger: cfg-container is enforced on the hyphenated noun, not the file extension, because under the character-bounded rule a leading-dot token can only match at a boundary; the extension refusal stays in the binary-extension list and the ignore file.
- [Phase 13]: The naming limb scans every row whose disposition is refused or owner-local-only, not only the refused rows: the four measured pins belong to the two owner-local-only rows, and because a stale pin is a failure, scanning only refused rows would make all four stale on the first run.
- [Phase 13]: A rights pin that no longer matches is a failure (rights-pinned-stale), not a NOTE as release-readiness.sh treats a history pin: history pins a commit, which cannot disappear, while a rights pin names a path, which can.
- [Phase 13]: rights_scan_naming() runs after the two file gate_stat() calls and before gate_finish(files), so rights-pinned prints last and a finding is a FAIL line rather than a NOTE.
- [Phase 13]: D-50 lands as two conditions in claim.cmake and claim-overstated is kept rather than subsumed: D-50 is strictly stronger, both are findings, and a control's EXPECT is a substring match, so a row that trips both keeps every existing control satisfied.
- [Phase 13]: The claim ceiling's legal positive is a control whose EXPECT names an unrelated refusal and whose FORBID names both new tokens, because a control directory can never express "this passes" (ctl_one refuses control-exit-zero).
- [Phase 13]: 13-04: EV-07 registered as 6 control + 4 mutant rows (deviation from EV-07's literal "mutant row" wording: five mechanisms are proved by control directories that already exist and one by a directory this plan adds, so a mutant row for them would be a second registration of one proof; zero new faults holds).
- [Phase 13]: The selftest-inventory rule lives in tools/check/selftest-inventory.sh, not inlined in the step, because a guard inside the step is reachable only by the step running itself; its failure is committed as the st-no-such-case case rather than demonstrated on a scratch copy the commit discards.
- [Phase 13]: important-gates-excluded-stale keeps the good tree's FND-98 row in its overlay: dropping it would make FND-98 Complete-and-uncovered and add the two coverage tokens the control's own FORBID list names, so the control would be unsatisfiable for the wrong reason.
- [Phase 13]: The important-gates baseline is the step's own printed stat, re-derived by running it: gates=114 is 113 plus one new gate name and lines=352 is 342 plus ten rows, and RESEARCH's lines=347 was 337 + 10 (it omitted the five rows RTS-01, RTS-02 and EV-06 add).
- [Phase 13]: 13-05: checkpoint: reprice (cpu_s 357 363 366 435 497, median 366; gate_s 114 121 121 137 148, median 121; priced addition 1.935; allowance 21). Recomputed by arithmetic from the last five `.planning/ci-runs.tsv` rows (45683886915, 45683331636, 45682845654, 45682366772, 45677865721), never quoted: the frozen 361/118 figures are stale by measurement, by +5 and +3. `discharged-within-allowance` is not reachable because 366 > 361 + 1.935 = 362.935. `lever-required` is not reached because the cumulative milestone spend is 1.935 of 21 and this phase's additions landed at exactly the priced count (controls 395 to 401, important-gates lines 337 to 352, steps 38, faults 238 and goldens 29 unmoved), so no line overran by 25 percent. The residual +5 cpu-s is a runner event on the shared series with the token line where it was predicted, so no lever is invented.
  **Recomputed again after this phase's own hosted rows landed** (`45717868904`, `pull_request`, `cpu_s` 360, `gate_s` 120; `45718553735`, `pull_request`, 363, 119; `45720934719`, `pull_request`, 438, 135): the last five `cpu_s` are now 357 360 363 438 497 (median **363**) and `gate_s` 119 120 121 135 148 (median **121**). The verdict is unchanged — 363 > 361 + 1.935 = 362.935 still rules out `discharged-within-allowance`, and the margin is 0.065 cpu-s rather than 3.065 — because the window moved, not the work. Recorded here rather than left as the pre-row figure, per "recompute, never quote".
  **Final recompute at the phase close, after the merge push row landed** (`45723269901`, `push`, `cpu_s` 368, `gate_s` 122, the merge commit `151b688`): the last five `cpu_s` are **357 360 363 368 438 → median 363** and the last five `gate_s` are **119 120 121 122 135 → median 121**. Same verdict, same margin (363 > 362.935 by 0.065), same reason: the window moved, the work did not. This is the figure the milestone's Phase-13 checkpoint is read at.
- [Phase 14]: The wrap tool's executable is ivs_flatwrap while its build-written source list is the hyphenated ivs-flatwrap-sources.txt; the eight container magic bytes are restated in the tool rather than exported, so no core symbol set moves
- [Phase 14]: The SPDX alternation in tools/check/integrity.cmake gains flatwrap with no fourth control directory (the tools/bench plan 08-18 precedent); the phase's priced addition stays 1.535, not 1.845
- [Phase 14]: the profile field cpu.interrupt_accept_clears_intff is 1 on the owner-local observation (D-51) and the tag stays unknown-default-chosen — an observation is not a hardware probe: the tag, not the number, keeps the claim ceiling honest, and C41 stays open with the hardware probe as its resolver
- [Phase 14]: ivs_cp1610_config_default moves to 1 with the profile and the five vectors that rested on it state config 0 explicitly — leaving the library default at 0 would keep a public default contradicting the only registered profile, with nothing in the gate comparing the two (RESEARCH Pitfall 4)
- [Phase 14]: run.stub2.jd-as-j and runner-process.mutant.SCN-STUB-JD-AS-J are re-expressed as the flip's own negative pins rather than deleted — measured: at the profile's value 1 a plain J and a JD execute with the enable already clear, so no re-expression exists in which the J half takes more entries; both cases fail again when the field returns to 0
- [Phase 14]: the cartridge is --cart <cart-image>, an option and not a third positional: nine ids pass exactly two positionals and the lock's grammar is asserted against a cart role
- [Phase 14]: no cart size rule in the route: the core refuses a short container (reason 1) and a long one (reason 2) at load with a precise report line
- [Phase 14]: the route's pass path pins the measured outcome.detail line=24, not the research's predicted line=23: the inserted content cart user line shifts the halted step's scenario line
- [Phase 14]: 14-04: checkpoint: reprice (cpu_s 357 360 363 368 438, median 363; build_s 33 34 35 35 39, median 35; gate_s 119 120 121 122 135, median 121; priced addition 1.535; allowance 21). Recomputed by arithmetic from the last five .planning/ci-runs.tsv rows (45683886915, 45717868904, 45718553735, 45720934719, 45723269901), never quoted: the frozen 361/34/118 figures are stale by measurement, by +2/+1/+3. discharged-within-allowance is not reachable because 363 > 361 + 1.535 = 362.535, by 0.465. lever-required is not reached because the cumulative milestone spend is 3.470 of 21 (1.935 from Phase 13 plus 1.535 here) and this phase's additions landed at the priced count (steps 38, faults 238 and goldens 29 unmoved, one control directory, five registry rows, thirteen toy files), so no line overran by 25 percent (1.535 against 1.3 is +18.1 percent). The median moved more than the priced addition while the token line is where it was predicted, so reprice is what the rule names.
- [Phase 15]: The host shim exports exactly the nine names of data/expected/host-symbols.ids, enforced by the linker on both platforms and checked in both directions; IVS_API is defined for that target alone so the static package stays eleven files.
- [Phase 15]: A dlopen frontend over the build-only object reproduces the runner nine digest lines byte-for-byte on lamp-tone.ivsc at tick 806568 (frames 13, plane bytes 198432, PCM frames 10815), so the seam is proved before nine more assertions build on it.
- [Phase 15]: The pixel probe counts delivered pixels (198432 = 13 x 159 x 96), not frames: runner-process.host.frames requires pixel.probes ok <n> to equal video.plane.bytes and be positive, which is the equality the plan's 'pixel.probes ok 13' would have lost.
- [Phase 15]: No important-gates row is written for the two new binary controls: PKG-06 is Pending until Phase 16 and important-gates.sh refuses a row naming a Pending requirement; a control runs from its directory and its rights.ids line.
- [Phase 15]: 15-03: checkpoint: reprice (cpu_s 363 438 368 366 359, median 366; build_s 35 39 35 34 34, median 35; gate_s 119 135 122 115 120, median 120; priced addition 1.535; allowance 21). Recomputed by arithmetic from the last five .planning/ci-runs.tsv rows (45718553735, 45720934719, 45723269901, 45747709457, 45751979661), never quoted: the frozen 361/34/118 figures are stale by measurement, by +5/+1/+2. discharged-within-allowance is not reachable because 366 > 361 + 1.535 = 362.535, by 3.465. lever-required is not reached because the cumulative milestone spend is 5.005 of 21 (1.935 from Phase 13, 1.535 from Phase 14 and 1.535 here) and this phase's additions landed at the priced count (steps 38, faults 238 and goldens 29 unmoved, two registry rows, one claim row, thirteen toy files), so no line overran by 25 percent (1.535 against the plan's 1.5 comparison line is +2.33 percent, and 0.055 under the research's frozen 1.59). The median moved more than the priced addition while the token line is where it was predicted, so reprice is what the rule names. container: gate: PASS, gate-time total=279, four documented host tokens differing (cc=GNU, core-imports=5, archive=sha256, refs-verified=0/4) and no other token. Window note: three newer hosted runs exist on GitHub for Phase 14's close (45752237522, 45756308953, 45756570481) and are not in the committed TSV; tools/ci-record.sh is orchestrator-only, so they are not appended here and this verdict must be recomputed if they land.
- [Phase 16]: The concurrency lever is taken cost-only: c-faults runs in the background, c-tests in the foreground, the partner is joined on both paths and killed by the EXIT trap; both step scripts take one byte-identical inline mkdir build lock because a shared helper file would move the token line
- [Phase 16]: The measured lever gives back 13 s of the pair's 37 s (gate 79 s to 72 s, cpu inside its band); the frozen 164 to 115 s hosted estimate is recorded as optimistic because an overlap absorbs the smaller member, so the prediction is about 144 s, to be settled by the first hosted row after the push
- [Phase 16]: The owner route from the source archive is performed inside --source-route after the existing golden comparison, on dd-made zero-filled images, with the archive's own ivs_flatwrap at base 4000 hi-first and the archive's own owner-run.sh --record --cart, so the route a person has is the route the rehearsal performs and the endpoint stays the committed demo-lamp-tone-pass golden
- [Phase 16]: The route's pass path is proved able to fail in the same run: after --record one EXEC byte is flipped and the --cart-only rerun (a second --record is refused with exit 2) is refused at load with IVS_E_DIGEST_MISMATCH, exit 14, cpu.run_state unreset; the exec: label stays - so D11 stays not-performed and no claim cites RELEASE-OPS section (j)
- [Phase 16]: The ledger's row count is a stat on the claims pass line (handoffs=<n>), counted from the file, not a check and not a control: the pinned id set and dispositions are the mechanism, and a control of the count would prove the count rather than the ledger.
- [Phase 16]: 16-04: the release-assets so-member case is deliberately not registered as a row - a mutant row resolves only through the three selftest inventories or a <suite>.judge.<slug>/<suite>.mutant.<slug> test id, so registering it would make the row important-gates-unknown-id; the archive surface is named in RELEASE-OPS section (i.1) and in the row comment instead
- [Phase 16]: 16-05: checkpoint: reprice (cpu_s 368 366 359 441 352, median 366; build_s 35 34 34 38 33, median 34; gate_s 122 115 120 145 115, median 120; priced addition 0.4; allowance 21). Recomputed by arithmetic from the last five `.planning/ci-runs.tsv` rows (45723269901, 45747709457, 45751979661, 45778926664, 45779277467), never quoted: the frozen 361/34/118 figures are stale by measurement, by +5/0/+2. `discharged-within-allowance` is not reachable because 366 > 361 + 0.4 = 361.4, by 4.6. `lever-required` is not reached because the cumulative priced total is 5.2 of 21 (2.0 + 1.3 + 1.5 + 0.4; the four recorded actuals sum to 5.02) and this phase's actual addition is 0.015 against the 0.4 it priced - 0.385 under, so no line overran by 25 percent. The median moved more than the priced addition while the token line is exactly where the five plans predicted (only the four entitled growth gates moved: `gates` 118 to 119, `lines` 361 to 364, `handoffs` 5 to 8, toy 47/50 to 48/51), so reprice is what the rule names - a runner event, no lever invented. `steps=38/38` is an invariant, not a target. container: one run, `gate: PASS`, `gate-linux: exit 0`, `gate-time total=793`, the four documented host tokens differing (cc=GNU, core-imports=5, archive=sha256, refs-verified=0/4) and no other token. Two-shell: `sh` and `dash` final lines `cmp` clean at 1,520 bytes each (`gate-time total=104` and `204`).
- [Phase 17]: 17-01: checkpoint: reprice (cpu_s 572, build_s 49, gate_s 164 from the last five .planning/ci-runs.tsv rows 584/51/171, 580/51/165, 572/49/164, 530/49/154, 368/35/115, per-column median by sort -n then sed -n 3p; previous window 367/34/115; priced addition 0.11; allowance 21). Recomputed by arithmetic at the plan's own start commit 21d023c, never quoted: the roadmap's prose figures do not survive recomputation, so the record prints the file's own values instead — the seven release-records rows carry build_s 34 to 51 (the roadmap says 47 to 51) and r over the last five rows spans 10.5143 to 11.6735 (the roadmap says 10.6 to 11.7), and r is printed as arithmetic only because lesson 29 retires it as a signal. discharged-within-allowance is not reachable because 572 > 367 + 0.11 by 204.89. lever-required is not reached because the priced addition is 0.11 against the roadmap's 0.10 line, +10 percent and inside the 25 percent repricing threshold, and the cumulative milestone total is 0.11 of 21. The median moved more than the priced addition while the token line is exactly where the plan predicted, so reprice is what the rule names — a runner event, no lever invented. The seven rows were verified present once each (118 data rows over 119 lines, seven counts compared as one whole file against seven lines of 1) and .planning/ci-runs.tsv is byte-identical to what the plan started from. Two-shell: sh and dash final lines cmp clean at 1,520 bytes each; container: one run, gate: PASS, gate-linux: exit 0, gate-time total=249, the four documented host tokens differing (cc=GNU, core-imports=5, archive=sha256, refs-verified=0/4) and no other token. Only the three git ls-files counts moved, by exactly +1, and it is the record file itself.
- [Phase 17]: The eight flatwrap refusal tokens are documented in the inventory's append-only order, each alone on its line, with the trigger and the accepted boundary; the inventory itself is unchanged at the start commit.
- [Phase 17]: The flatwrap-to-shim join is one committed id with five limbs and no typed digest value, and its must-fail stand-in is the case's own second container judged by the same shim_join, so plan 15's two-id precedent is not repeated and the 0.10 cpu-s line holds.
- [Phase 17]: 17-03: lesson 32's three clauses are indented list items with the number inside the item, because the file's column-1 shape is `N. **title**` and a clause written as `1. ` at column 1 would read as lessons 1, 2 and 3 to anything that parses the file by that shape, including the check that the last numbered lesson is 32. The mechanical clause is carried by `count-gate mutant extra-file EV-08`, which points at the `pkg-install` step's existing `extra-file` case (also registered for PKG-01) rather than minting one: `check_inventory` reads the named file data/expected/pkg-install-files.ids and the case's committed stand-in plants share/ivs/stray.txt in a copy of the installed prefix, refused by the same function the real prefix is judged by and re-run on every gate run as `pkg-selftest=20/20`. The gate name is new because the row registers a contract, not a step, and that is what makes `gates` read 120. Clause 3 cites the already-registered `d09-06-registration mutant st-pass-line EV-07` row instead of duplicating it, and clause 2 has no mechanism at all — no gate step parses plans — so it is registered nowhere and the lesson says so in as many words. Baselines measured at start commit 1dc57c2 before the first edit: gates=119 lines=365, registry rows 365, tracked files 2808; after: gates=120 lines=366 with faults=238/238, goldens=29, claims=29, provisional=28, steps=38/38, prefix-files=11 unchanged. Two-shell sh and dash final lines cmp clean, and the container gate ran once after the log was copied aside: gate-linux: exit 0, gates=120 lines=366, gate-time total=258, no ivs- container left behind.
- [Phase 22]: the exit pair is printed from two record files by sources-stats.cmake; the step prints that derivation and not either kind's line, so prints-rule cannot come from a literal
- [Phase 22]: the record, its frozen copy and data/stic/second-reader.json are three of the eight pinned paths: the first two are where the pair is counted from and the third is the authority input 22-02's join refuses a rule on
- [Phase 22]: the blind second read was one enforced-order pass by the executing agent, not an isolated reader, and the record says so in its own `reader` string: the answer was written before the committed block was opened, and the plan's prediction was already in context, so no independence is claimed
- [Phase 22]: a `resolved` reader row blocks `prints-rule` for its own field only; the finding names the field taken from the question list at the reference's own position, and `not-printed`/`prints-partial`/`prints-other-part` rows are not examined by that clause
- [Phase 22]: a fifth control overlay (source-verdict-record) holds the toy `data/stic/second-reader.json` pin line, so the toy line was re-taken in five overlay copies and not the four the plan named: a stale copy there is that control's forbidden token
- [Phase 22]: the exit statement is written in its one literal form and the other form appears nowhere in this phase's records; PROJECT.md's frozen D-61 row, which quotes both forms by design, is asserted byte-unchanged rather than reworded to satisfy a grep
- [Phase 22]: the six appended resolver sentences follow each row's existing pending: sentence inside the same JSON string, so the schema anchor and pending-resolvers=20 are unmoved and no discrepancy is closed
- [Phase 23]: the decision ids `D23-01` to `D23-23` in `23-CONTEXT.md` are **phase-local tracking handles, not provenance** — smart discuss records decisions without ids, but `check.decision-coverage-plan` hard-blocks a `<decisions>` block that is decision-shaped and holds no `- **D-…-NN:**` bullet, so each bullet was given one in the parser's phase-prefixed grammar and each plan cites the ids it implements; the authority for every one is the upstream record named in its own text
- [Phase 23]: the link-closure check is `nm -P` plus `core-symbols.sh`'s `norm()` over **all** symbols, not `tools/check/host-symbols.sh` as the frozen scoping proposed: that script's export limb is pinned to the shim's nine names and its palette limb refuses `palette|rgb|ppm|framepreview`, which fires on `ivs_frameppm_palette` under GNU ELF and not under Darwin; bare `nm` also prints the address first on BSD, so it matched nothing (24 `ivs_runner_` on `ivs-inspect` under `nm -P`, 0 under bare `nm`)
- [Phase 23]: the containment root is the **configure-time** `${PROJECT_SOURCE_DIR}`, so a second checkout of the repository is "outside the tree" and accepted — recorded as a stated limit (WR-01/F-03), because run-time resolution from the binary's own location only moves the boundary; the page describes a path and was not edited
- [Phase 23]: the output's approved **parent directory** is held as an `O_DIRECTORY` descriptor across the machine run and each output is created with `openat(…, O_CREAT|O_EXCL|O_NOFOLLOW)` on it, with an identity re-check immediately before each create — the security audit's F-01 proved the pre-fix code could be redirected into `runner/` mid-run with rc 0 and the gate green; a swapped parent is now a `present-output-tree` refusal (no fourth token)
- [Phase 23]: six of the plan's own `<automated>` commands could not run as written (wrong artifact names `ivs_pack`/`libivs_retro.dylib`, an anchored `^ok runner-process` grep, a `_good/pkg-install` control that cannot exist, `ROOT=.` breaking the `cd`-ing step, a one-preset test count, and a `FORBID` comment read as a third token) — recorded as a planning lesson in `23-VERIFICATION.md` and `23-VALIDATION.md` §2, not as phase failures; the delivered tree is green under the commands that exist
- [Phase 23]: `runner/frame_export.h`'s stale "one consumer" sentence is deliberately **not** corrected, because ROADMAP criterion 3 requires `git diff --name-only <phase-21-close> <phase-23-close> -- runner/` to be empty; the criterion outranks the comment, and the deviation is recorded in `23-02-SUMMARY.md`
- [Phase 25]: 25-01: the denotation numerator counts PINNED rows and `applicable-vocab=` counts the file's rows, because both limbs are only non-vacuous that way - a fourth word must print `applicable-vocab=4` so `profile-vocab-count-stale` fires, while a re-pointed word must print `denotation=2/3` so `3/3` really means both vocabularies fully pinned
- [Phase 25]: 25-01: the ledger's dispatch is driven by `data/expected/profile-dependents-open.ids`, never by the record file's existence, because `records.cmake` refuses a zero-length collection; the pin is what makes both directions falsifiable with one comparison (`profile-dependents-open-stale` for pin 0 with rows, the kind's own `-file-missing` for pin N>0 with no record)
- [Phase 25]: 25-01: a registry row is registered per (gate name, proving mechanism), not per refusal token - three discharge rows would be three byte-identical lines naming one control under this phase's two-control cap, and `lines` would count one proof three times
- [Phase 25]: 25-01: the empty-ledger stand-in is a zero-row record, not a zero-byte file, because the committed `integrity` step refuses an empty file anywhere in the tree (`-- FAIL integrity-empty-file`); the plan's own text already treats a zero-row array as 0
- [Phase 25]: 25-01: `sources-no-files`' `MAKE` gained `delete data/discharge.json`, because that control's premise is a tree with no `data/**/*.json` at all and the toy tree now carries one
- [Phase 25]: 25-02: a blank evidence cell, a bare `not-applicable`, an absent key and an empty array are ONE token (`profile-dependents-empty-evidence`) because a bare token is a blank with decoration; an unknown reason is a second token, so the two defects stay distinguishable and neither can be swallowed by the other
- [Phase 25]: 25-02: a stat that must be visible on a FAILING run is printed twice - `gate_stat` for the pass line and `message(STATUS ...)` before `gate_finish` - because `lib.cmake:35-44` emits the stats only on the pass branch, which is the branch that did not fire
- [Phase 25]: 25-02: the two inventory comparisons keep their own prefixes - `profile-discharge-id-*` is the schema's record-vs-inventory question and `discharge-rules-id-*` is the derived-set-vs-inventory question; one doctored inventory line fires both, and the two consolidated controls prove one direction each
- [Phase 25]: 25-02: the mirror drift limb (`ascii-render <src> | cmp - <mirror>`) is a verify and not a committed check; a rotted mirror is caught by its effect on the derived set or a resolver's answer, and adding the `cmp` would be a new mechanism under a phase whose token list is fixed (R16) - recorded as an accepted limitation
- [Phase 25]: 25-02: `STATE.md` is a mirror SOURCE, so completing a plan re-renders `tools/check/controls/_good/tree/.planning/STATE.md` in the metadata commit; the four `cmp`s are silent at HEAD and `_good/profile` stays green
- [Phase 25]: 25-03: `if(EXISTS <path>)` is TRUE for a FIFO, so it proves nothing about readability; the only POSIX-safe pre-open test is `file(SIZE)` (a bare stat, 0 on a FIFO, no block) followed by one `sh -c 'test -f'` over the zero-size candidates, which is also false for a FIFO and true for an empty regular file. `cmake -E sha256sum` blocks on a FIFO and `if(IS_READABLE)` (3.29+) is TRUE for one, so both are refused
- [Phase 25]: 25-03: a refusal that must be counted AND named needs two carriers on one classification -- `gate_stat(fifo-refused)` for the number on the pass line and one `message(STATUS ...)` per entry for the name -- because a stat cannot carry a path and a message cannot carry a total; `rights-joined` beside it is the liveness limb, since a reader that refuses everything drives it to 0
- [Phase 25]: 25-03: a PASS-branch selftest case's finding lives only in its temp dir, so a planted value is unreachable from a committed artifact unless the case prints it; `sources-selftest-fifo-refused: fifo-refused=1 rights-joined=2` is that line, and it is deliberately `sources-selftest-` prefixed rather than a stat so `gate.sh`'s `^-- <step> pass ` token extraction cannot mistake it for one
- [Phase 25]: 25-03: `sources.sh` had no timeout anywhere, so the two new cases run under `run_bounded` (background the command, arm a `sleep`+`kill -TERM` watchdog behind an `.armed` marker, poll bounded) -- `c-faults.sh`'s shape and lesson 10's arming rule. A regression in the bounded read is now a named refusal in 20 s instead of a hung gate whose only backstop is CI's `timeout-minutes`
- [Phase 25]: 25-03: `source-ledger-fifo-unclassified: data/rights (sh rc <n>)` is deliberately INFORMATIONAL and unregistered (an I7 deviation, recorded): a third selftest case plus a third registry row would move the phase's declared `sources-selftest=57/57` and `lines=445`. It names the CAUSE; the refusal stays on the registered `source-ledger-rights-not-clearable`, which every unclassified candidate slug draws

- [v0.5.0 close]: the audit's M-01 was a real close blocker, not a rounding difference — four hosted runs were missing from `.planning/ci-runs.tsv` (`46026555910`, `46026960695`, `46195293244`, `46195570451`). Completed from their own ids, the last-five window is `cpu_s` **387** / `build_s` **35** / `gate_s` **120** and Phase 24 is `discharged-within-allowance` (387 ≤ 388 + 0.365); with only the two newest rows it would have been 424 and `reprice`. The window is arithmetic over the file and the word is path-dependent, which is why an incomplete ledger is a blocker.
- [v0.5.0 close]: the audit's M-02 was real too — `ROADMAP.md` carried two stale `24 … 0/3 Pending` rows and an "in execution" block that plan 24-03 had recorded as "reconciled". Both tables and both prose blocks now read all four phases `Complete` on 2026-11-28, and the reconciliation is checked by reading the rows rather than by grepping for one stale phrase.
- [v0.5.0 close]: the audit's M-04 stands as **carried debt with a reason**, not as a silent gap: Phase 24 has no `24-SECURITY.md` and no `24-REVIEW.md`, and `24-VALIDATION.md` is `draft`. Phase 24 adds no *capability*, but it is **not** source-free: `git diff --stat 05a7efee HEAD -- . ':!.planning'` measures **44 files**, led by `tools/hygiene.sh` **+146** (the clean-state limb EV-09 rests on) and `tools/gate-linux.sh` **+35** (the `ivs-gate-linux` naming), plus the GCC `format-truncation` portability fix in `tools/present/present.c`. The honest reason the skip is carried rather than a gap is narrower: the limb reads named paths and opens none of them, `gate-linux.sh` is a local pre-push helper that never enters CI, and the only code that handles operator-named output paths is `present.c`, whose surface Phase 23's `threats_open: 0` audit covers and whose four diagnostics the container gate itself forced closed. That is a judgement, not a measurement, and it is booked as debt (audit M-04/T-03) rather than claimed as done. The debt is booked for v0.6.0's records pass rather than claimed as done.
- [v0.5.0 close]: the audit's M-05 is the milestone's most important lesson: **W16's container gate did not run at Phases 22 and 23, and Phase 23's new C limb did not compile under GCC 13.** Its `passed` verdict was a false green on Linux until Phase 24's first container run found four `-Werror=format-truncation` sites. A phase that adds C cannot be called green on a macOS-only gate.
- [Phase 27]: 27-01: the variant id is <base>-variant-<field> with every non-[a-z0-9] character of the field id written as '-', because cmake/IvsMemmapTable.cmake:241 accepts a profile id only as ^[a-z0-9][a-z0-9-]*$ of at most 63 characters; the plan's literal '<base>-variant.<field>' is refused by the generator, and the field id is recovered from manifest column 1 so nothing joins on the variant id's spelling
- [Phase 27]: 27-01: the canary measured 2.46 local cpu-s = 4.12 hosted (dev only; the release preset's delta is zero by measurement), against the 1.94 of room the 5.6 ceiling leaves; Phase 27 re-prices to 5.05 and the milestone to 7.78, over the ceiling by 2.18; lever order L1-L6 exhausted, so C6's debt row is recorded and the keep-or-drop decision is escalated to the orchestrator
- [Phase 27]: 27-02: the 29-row mapping, the render contract with three self-checked kinds, live as a two-substrate diff (1 of 29 live on the canary), the whole canary chain out of the default dev build (D-75), the canary declared not-run with its reason, the three pins and the two run-path cases; profile-selftest 25 -> 27
- [Phase 27]: the variant id is <base>-variant-<slug> cut to 30 characters: the IVSN profile-id cell is 63 bytes (docs/formats/ivsn-v1.md:52) and four of the 29 derived ids overrun it (70/66/65/64), so cmake/IvsProfileVariant.cmake truncates the slug to 63 - length(prefix), refuses two lines deriving one id, and prints truncated=<n>
- [Phase 27]: the census is a throwaway local act charged to nothing: 21.44 local user cpu-s measured against the 19.79 projection, and 0.00 hosted on the gate because D-75 means no step runs a variant
- [Phase 27]: differed=0: all 29 measured tokens are byte-equal to their frozen observable_expected, so profile-deviations.ids stays rows 0 and T-27-16's spelling-vs-integer classification never had to be made
- [Phase 29]: 29-01: deferred-named=19 is NOT the class pin's deferred=0 — an equality with a constant cannot fail (W19/lesson 20). The 19 are the rows the ledger cannot measure (13 policy-refused + 5 inert-gated + 1 inert-adjudicated), each with its missing mechanism from an ALREADY COMMITTED closed vocabulary and its reversal key resolved by name in data/expected/profile-reversals.ids; deferred=0 prints unchanged immediately before them so the two figures cannot be read for each other, and the limb's own measurement line spells its 19 as named= so it never reuses the class pin's token.
- [Phase 29]: 29-01: the lookup is GENERATED and pinned, never hand-written — tools/check/profile-retarget.cmake derives the 48 rows from data/profile-dependents.json joined to the committed prediction files and to the kind's OWN class words (an input, never a second derivation, T-26-01), and the gate regenerates them on every run and compares cell by cell in both directions AND by whole-file sha256 last, so a hand-edited row is a red gate. The class column is read from $tmp/classes.ids, produced by ONE awk read that also feeds $tmp/measurable.ids.
- [Phase 29]: 29-01: nine registry rows name TOOL-13, not EV-10 — the lookup and the deferred list are readings of the ledger TOOL-13 froze, and a row naming a Pending requirement is important-gates-unknown-id. The tenth case (deferred-reversal) is registered by 29-03 under EV-10 in the same commit as the flip, and the appended registry block says so rather than leaving a reader to count nine where there are ten.
- [Phase 29]: 29-02: deferred-named=19 and deferred=0 move independently, and a throwaway scratch-ledger flip PROVES it — one measurable row flipped to policy-refused in a mktemp copy moves the ledger's figure 19 -> 20 while the class pin's deferred stays 0. The 19 are named one row each in 29-DEFERRED.md with a class, a missing mechanism from an already-committed closed vocabulary and a reversal key resolved by name in data/expected/profile-reversals.ids; the record reads NOTHING from 29-01's generated profile-deferred.ids (two independent derivations, compared by the close).
- [Phase 29]: 29-03: the close's debt figure is a DEFINED PREDICATE, never a presence test — `debt-rows` is the number of `STATE.md` Deferred Items table rows whose Milestone cell reads `the next milestone's records pass` (`grep -c "^|.*the next milestone's records pass" .planning/STATE.md`), which is exactly the 16 rows this milestone re-booked and did not discharge; the same command over the start commit's copy (`git show <start>:.planning/STATE.md | grep -c "^|.*v0.6.0's records pass"`) gives the same 16, so a row dropped or invented by the re-booking is a failure and not a figure. The **31** the three records carry is a DIFFERENT quantity with no derivable predicate in this tree: it is printed beside it as `recorded 31` and is never the checked one
- [Phase 29]: 29-03: two of the plan's own verify literals were unsatisfiable by a correct tree and were corrected at execution (both recorded in `29-03-SUMMARY.md`): the two-shell `cmp` normalisation removed only `gate-time`/`gate-cpu` while the gate also emits one `step-time <step> <n>` line per step (38 of them differ between the two shells), so the tree's established three-family normalisation is used; and the record-side id extraction ran over the whole of `29-DEFERRED.md`, which pastes a SECOND id-shaped table (Command B's output) in its section 3, so it returned 38 against the plan's asserted 19 — the 19-row assertion fired exactly as designed (loudly, not by quietly widening the set) and the extraction is scoped to the section-2 table, where it yields 19 and the set equals the generated 19 in both directions
- [Phase 29]: 29-03: the milestone charge is `2.590 + 1.06 + 0.14 = 3.79` hosted (67.7 percent of 5.6, room 1.81) with each term naming its file, and Phase 29's 0.14 is labelled a FROZEN PRICE rather than a measurement because no hosted row exists for this phase yet (the push row is the orchestrator's, `tools/ci-record.sh` is executor-forbidden); `5.07` and 27-04's `3.79` are superseded as pricing INPUTS by the close's recomputation (R15), while the figure that holds after it is 3.79 re-derived from its four terms
- [Phase 29]: 29-02: the stale-text sweep (29-SWEEP.md) quotes each sentence AS RENDERED — a literal joined from two wrapped lines matches nothing, so the three that wrap are grepped by a line-local fragment — and the four appended notes are additions only: each superseded phrase keeps its grep -c against the start commit, both files only grew, and the requirements diff has zero removed lines. `.planning/milestones/v0.6.0-CONTEXT.md`'s 8/4 projection and 3-registry-rows figure are frozen and left alone with their reasons; the v0.6.0 charge is recomputed to 2.590 + 1.06 + 0.14 = 3.79 (67.7 percent of 5.6, room 1.81), superseding 5.07 / 90.5 percent.
- [Phase 30]: 30-01: the sweep reads the committed census by FAMILY (3 families: 18+7+4=29) and corrects the records' four-family prose; sweep=29 is appended after denotation= so the frozen suffix does not move
- [Phase 30]: 30-01: measured cost is 3.03 hosted cpu-s against the frozen 1.05 (limb 0.019, eight cases 3.01 because each spawns a full child step; eight pre-existing cases cost the same 1.75 local). The case count was held because the plan's own verify pins eight registry rows; the overrun is recorded for 30-02 to charge

- [Phase 31]: 31-01: the disc's 16 directions are read from the left analog axis pair with a dead zone of
  8192 and four ratio classes at 1/5, 2/3, 3/2 and 5 — within 0.07 degrees of the exact 22.5-degree sector
  boundaries, all integer arithmetic, no libm. The 12 keypad keys and 3 side buttons take 15 of the 16
  joypad ids; DOWN is the spare.
- [Phase 31]: 31-01: the shape pin holds 61 rows, not the predicted 55 — the adapter needs six constants
  the prediction did not count (the axis class, two analog axis selectors, the analog index, two log
  levels). The count is recomputed from the file and the token prints `<m>/<m>` from the file.
- [Phase 31]: 31-01: the four struct sizes are committed LARGEST FIRST, because system_info and game_info
  are both 32 bytes and a natural order made the plan's own swapped-pair stand-in a no-op.
- [Phase 31]: 31-01: measured cost 1.31 hosted cpu-s against a predicted 0.30. The measured cause of the
  3.74 before the lever: the module compiled `runner/frame_export.c` a SECOND time (1.60 local cpu-s per
  dev build, 72 % of the whole addition). The lever — one `OBJECT` library shared by the shim and the
  module — cut it by 65 %. The phase checkpoint's word stays `lever-required`.
- [Phase 31]: 31-01: the content path does NOT stat before open; that is the system-directory reader's
  rule and lands with it in Phase 32 (T-31-04 accepted with its residual recorded). The bounded read is
  what replaces it here.
- [Phase 31]: 31-02: the four libretro pin cases and their three judge stand-ins ride the existing runner-process suite as seven new ids (173 to 180) and print each exit token as a '# --' TAP comment, which tests-inventory skips by its first rule; the shape stand-in's limb 1 declares TWO tokens (libretro-abi-shape-stale and -file) because one swapped pair is judged by two limbs of one checker; the release preset's module imports __chkstk_darwin, so the union allowlist gained that row (Rule 2, allowed=12 to 13); measured 2.61 hosted cpu-s against the plan's 0.55
- [Phase 39]: The first authored 13-frame Lamp Tone path did not reproduce a guest/raw/callback mismatch after calibrating frame 0 as undisplayed startup; keep product code unchanged and require a same-occurrence callback plus frontend presentation result to investigate downstream black frames.
- [Phase 40]: Keep the authored program and IVSS schedule in separate manifest records; the directly authored schedule has recipe: null.
- [Phase 40]: Keep generated images under the preset build tree and judge guest state, scheduled input, raw video, PSG writes, and raw audio through separate predicates.
- [Phase 40]: Keep the objective in the existing runner-process path and preserve its 60-second process watchdog.
- [Phase 40]: Add two unique preset-neutral pack IDs for the build-only Beacon Catch image; each runs once in dev and once in release.
- [Phase 40]: CR-01 fixed the amplitude-only DC false positive with a channel-C waveform transition assertion and tone-disabled same-judge control.
- [Phase 40]: PLAY-02 passed verification and is complete; no compatibility claim or hardware qualification was added.
- [Phase 42]: Keep the full tracked-file source archive and require every selected committed fixture output to join to an effectively redistributable manifest with explicit `release` permission; apply prospectively and preserve published v0.7.1 artifacts.
- [Phase 42]: Register PKG-07 through existing release-posture and manifest-control paths; recompute each registry/count independently and preserve all existing negative findings.
- [Phase 43]: The entry differential passed before planning; retain `PLAY-03` and require the same input, visible-motion, collision, and guest-progress observations through `runner-process` in both presets.
- [Phase 43]: Under intv-2609-ntsc-family-p1, MOB-X reads are masked; record the exact written X word in guest RAM and keep raw pixels as an independent render observable.
- [Phase 43]: Append the shared PLAY-03 toy row after existing rows so line-specific refusal expectations remain stable.
- [Phase 43]: Recompute each overlay count from its own registry while preserving its original named finding.
- [Phase 43]: Append PLAY-03 to the existing toy-libretro gate and recompute the Phase 7 overlay pin from its own registry.
- [Phase 43]: Keep PLAY-03 Active until plan 43-05 lands the main registry evidence and completes the requirement.
- [Phase 43]: Use the existing listing, asm, and pack inventories for the build-only generated objective listing.
- [Phase 43]: Complete PLAY-03 after the main mapping, control mirrors, and both preset gates pass.
- [Phase 47]: VIS-01 closes with bounded authored evidence; the reported title behavior remains unverified.
- [Phase 47]: Defer Phase 48 until a permitted witness reproduces a relevant geometry failure.
- [Phase 47]: Defer Phase 49 until a separate permitted transition sequence has independent expected frames.
- [Phase 53]: Q1 remains the pre-checkout blocker because the exact executable source/object/link and dependency closure, including installed SDL path terms, is unresolved.
- [Phase 53]: Q2–Q4 remain gated and technically unknown; the positive route and both live controls were not run.
- [Phase 53]: ORACLE-05 closes as a verified bounded no-go; Phase 54 is dropped before planning and ORACLE-04 remains deferred under its existing reopening condition.
- [Phase 54]: Keep DIAG-01 completion pending normal phase verification.
- [Phase 54]: Normal verification passed on 2026-12-06; DIAG-01 is complete and Phase 55 / DIAG-02 remains dropped before planning.
- [Phase 54]: D-107 resolves as a bounded no-go; keep Phase 55 / DIAG-02 dropped until permitted independent source evidence and live same-judge controls qualify a target.
- [Phase 55]: Keep adapter source and module metadata unchanged until the test-only feasibility gate passes.
- [Phase 55]: Record exact-NULL after-unload lifecycle behavior separately from the fresh-load named refusal.
- [Phase 55]: Share validation, machine load, rollback, reset, and runtime initialization between generated demo bytes and ordinary content buffers while retaining distinct ownership.
- [Phase 55]: Keep the tracked libretro metadata as a template and generate the runtime same-stem .info beside the module in the build tree.
- [Phase 55]: Advertise true no-content support through retro_set_environment and verify it before retro_init.
- [Phase 55]: Keep the module and generated metadata build-only; the source archive carries only the metadata template.
- [Phase 55]: Reuse existing runner judges and gates without changing install/release membership, version, tags, claims, or CI.
- [Phase 57]: Phase 56 failed by an input-timing off-by-one-frame; the corrected schedule offers KEY_3 at run 2 and KEY_9 at run 4
- [Phase 57]: Frozen witness: slot-1 initial catcher/beacon, slot-2 catcher-move, slot-3 beacon-move, slot-4/7 score, PCM 3190=0 / 4292 in [8738,8958] / 4295 in [-1267,-1047] stereo equal
- [Phase 57]: One bounded positive passed every predicate and four same-judge controls each rejected exactly their named predicate with liveness live; feasibility_status: passed, PLAY-04 fulfilled
- [Phase 57]: Phase 57 left in progress at 1/2 because 57-02 preservation/hygiene remains; the gate outcome and PLAY-04 fulfillment are recorded without falsely marking the phase complete
- [Phase 57]: Phase 55 ordinary-content behavior preserved; runner-process green (200 executed, 3 skipped, 0 failed) with the gate's IVS_TEST_OUT_DIR, no test or production edit.
- [Phase 57]: Phase 57 stays local-only and disposable (guardrail 12); no CI lane or gate step; recurring coverage deferred to a later phase from the passed verdict.
- [Phase 60]: Exit A: the old core drops the display-off out-of-window GRAM write; the positive fails the frozen mem 38D0 == 0080 with got 0000
- [Phase 60]: The GRAM address is loaded with SDBD + MVII into R2 and stored with MVO@ because the direct address word is a 10-bit decle
- [Phase 60]: The blocked-write counter expectation (1) is deferred to 60-03's in-process stic.disc.gram-store; the runner does not expose it
- [Phase 60]: Positive diag-gram-1-pass is keyed to Exit A (guest-fail 10) with the first failing assert pinned as assert=1 line=19 mem 38D0 == 0080 got 0000
- [Phase 60]: All three GRAM mutants first fail mem 38D0 == 0080 on the old core (split-gate drop dominates); three-way discrimination deferred to the Phase 61 landing core (GRAM-05)
- [Phase 60]: The twin's halted bound is 140000 ticks vs the positive's 130000, following the documented displayed-frame bus-window drift
- [Phase 60]: The GRAM store carries $0080 (nonzero) so a served store is distinguishable from the zeroed dropped backing 0x0000; the guard reads both mem.gram[] and blocked_writes (D60-08)
- [Phase 61]: open-while-blank (selector 3) is the shipped access-gating policy; the graphics gate stays open for a blank-display frame and D-88 grom-read-while-blank remains the strict test alternate
- [Phase 61]: 61-02: re-derived every STIC gate expectation with a blank limb and a display-on limb; a display-on out-of-window GRAM store remains a drop
- [Phase 61]: 61-02: the gram-store guard replays the guest's own $0020 arm (address-any measurement), so a vacuous store-only replay fails the judge; a second card (31/5, $38FD, $002A) proves content-agnostic
- [Phase 61]: 61-02: INV-2 and the top-of-clock replay consult the restored display latch and selector; snapshot literals remain plan 61-04
- [Phase 61]: D61-05: diag-gram-1-pass is the post-fix positive witness (pass 0); the twin stays the display-on still-gated control
- [Phase 61]: GRAM-STALL first fails mem 38D0 == FFFF (blank frame 1 keeps the graphics gate open); GRAM-WRONG-CARD first fails frame 1 pixel 0 0 == 1
- [Phase 61]: IN-01 withdrawn: both gates are open at 60,736 (frame start 59,736, REG_CLOSE 67,736, GMEM_CLOSE 74,856)
- [Phase 61]: D61-06 closed: the parameter digest moved by construction (only the STIC table body digest changed with selector 2 -> 3; memmap/PSG/controller bodies unchanged), the blank stand-in snapshot differs in header digest and gate bytes, and the display-on cuts differ in the header digest only
- [Phase 61]: Phase 61 ends gate-green: the three actually-moved runner goldens (diag-ctrl-psg-pass, diag-stic-cstack-pass, diag-stic-fgbg-pass) move only on digest.mem/digest.composite; the plan's predicted diag-cpu-1/diag-input-pass/timeout-budget did not move
- [Phase 62]: 62-01: GRAM-06 evidence lands here but the requirement stays in progress; its Complete flip and the important-gates.ids row (lines 524→525) are 62-02 task 3, a two-way constraint.
- [Phase 62]: 62-01: a selector-2 (IVS_STIC_BLANK_GROM_READ) stack-copy stand-in is the exact pre-Phase-61 policy, proving the open-while-blank fix non-vacuous without editing the shipped row.
- [Phase 62]: State frame length is derived from ivs_profile_get primitives via sc_frame_ticks; sc_ends holds frames+tail so sc_cut_end computes frames * sc_frame_ticks() + tail at run time
- [Phase 62]: Video frame/GRAM constants derive from vf_frame_ticks/vf_gram_base; the seven per-file inline frame literals stay as deliberate local restatements
- [Phase 63]: 63-01: the flicker derivation freezes the five register-window limbs, the four displayed vectors and one pixel per frame before the first run; the early scenario is the before-open blocked limb and the last-inside accepted twin stays in-process in 63-02
- [Phase 63]: 63-01: late and early run to 4 frames with stop halted because an exact halt boundary under bus-grant stalls is not robust; the halt is bracketed inside frame 3 and only frames 0-2 are delivered
- [Phase 63]: The flicker classifier rejects a count above 64 before any array read; bounded arrays plus the count guard close the out-of-range read path (T-63-10).
- [Phase 63]: Each flicker judge asserts the uncorrupted steady vector reports flags none before judging its corrupted vector, making a passing classifier known to be live (T-63-11).
- [Phase 63]: FLK-04 stays Pending until plan 63-05 adds the judge ids' important-gates rows; a Complete requirement with no row would fail the gate.
- [Phase 63]: One shared five-limb helper (sa_window_reg_edges_observe) runs under either the generated row or a stack copy, so the register-window positive case and its judge cannot diverge.
- [Phase 63]: The register-window judge re-reads the shipped row first and requires the shipped blocked/accepted sequence, so a stack copy leaking into the generated row is judge-wrong-reason.
- [Phase 63]: stic.judge.reg-window-edges joined the allowed-failure prefixes of STIC_WINDOW_OFF_BY_ONE and STIC_MODE_SWITCH_OUTSIDE_WINDOW because it detects both faults legitimately.
- [Phase 63]: Core-to-host delivery: --expect-frame and --flip-pixel share the empty-poll drive and one bounded F-S1 parser; both take the plane PATH so a scratch cwd resolves it.
- [Phase 63]: The 1:1 judge is proven able to fail by shifting exactly one coordinate (frame 6, x 51, y 35, index 1 -> 2) so palette membership passes and only equality fails.
- [Phase 63]: The probe's classify mode is a second implementation of the pure classifier, checked against it on the five synthetic reports and never applied to an owner run.
- [Phase 63]: FLK-02/FLK-03 important-gates rows landed in the records commit because those requirements were already Complete; the final registry is gates 175 lines 530.
- [Phase 63]: FLK-01 stays Pending with handoff H63-1 not-performed; the title verdict is unknown under a frozen drop rule.

### Pending Todos

None yet.

### Blockers/Concerns

Decision gates (PROJECT.md Decision Register; owner authorization 2026-11-09, `.planning/AUTONOMY.md`):
- Delegated decisions, recorded: D1 C17 + CMake; D2 master tick (u64); D3 `intv-2609-ntsc-family-p1`; D4 fixture assembler policy (Phase 4, re-evaluated in Phase 7: `ivs_asm`); D5 system images user-supplied only with a project boot stub (Phase 3); D6 logical controller input (Phase 4); D7 reference PCM outside the core (Phase 5); D8 159 x 96 framebuffer (Phase 6); D9 MIT, public repository, publication through the delegated release flow; D12 one hosted job, no matrix (Phase 4).
- Hard stops (not delegated), open and not performed: D10 physical measurement and D11 owner-local EXEC/GROM runs; evidence is marked missing and work continues.
- Deferred: D13 (LibFuturo adapter or shared-contract change), not before a real consumer exists.
- **v0.5.0 carries the display-path question to its last software route.** v0.4.0 separated the four rivals and no cell prefers a setting (Phase 19 Exit B), so the display-enable strobe written at `$0020` still never latches and the frames stay black. `data/discrepancies.json` keeps C1, C6, C82 and C94 `open`; `D10-VID-08` is the only recorded hardware resolver. Phase 22 asks whether an obtainable tier 1–3 document prints the rule: Exit A decides the field from it, Exit B closes the class with a bounded final negative and retires six source resolvers. A fitted default remains forbidden (D-54).
- The persistence policy (open question 8) was decided in Phase 8 (plan 08-17) as a delegated decision: bytes only from the core, files are a host's policy, exact-build and not archival. Performance targets (open question 11): PRF-01 sets none.

Open questions that remain: unusual cartridge memory maps and further import formats (OQ4; IVSC v1 is the one format, others are v2), IntelliVoice, ECS, Intellivision II and clones (OQ6; a later roadmap decision), the first consumer and any LibFuturo adapter (OQ10; D13 deferred). The first scenario program (OQ9) was decided in Phase 7 (Lamp Tone).

Concerns:
- **The milestone tool appends a stray `</summary>` to `.planning/state.json`'s `milestone` string** (seen at the v0.2.0 close as audit G-06 and again at the v0.3.0 switch, 2026-11-26, where it took the token from the ROADMAP's `<details><summary>` line). Corrected by hand in the same commit both times. It is a tool defect, not a record defect: check `grep -c '</summary>' .planning/state.json` at every milestone boundary until the tool is fixed. **Recurred at the 30-01 boundary (2026-11-30) and it is worse than the leak: `state.advance-plan` re-injected the token AND dropped phases 25-29 from the `phases` array.** Repaired with `git checkout -- .planning/state.json`, which is the rule anyway (`EXEC-RULES.md`: `state.json` is never staged by an executor), so the corruption never entered git.
- **The milestone tool derives `milestone_name` from the ROADMAP's generated archived-milestone heading, not from its own "Current milestone:" line.** At the v0.4.0 opening it wrote `milestone_name: scoped 2026-11-26 (in progress)` into this file's frontmatter and `"milestone": "v0.4.0 — scoped 2026-11-26 (in progress)"` into `.planning/state.json`, both taken from `### v0.4.0 - scoped 2026-11-26 (in progress)` (`ROADMAP.md:410`) instead of `Inspectable Machine, One Default Decided`. Corrected by hand on 2026-11-26 in the same commit as the Phase 17 planning state; the generated heading is left as the tool wrote it, so check both fields at every milestone boundary until the tool is fixed. This is a tool defect, not a record defect, and it is the same class as the `</summary>` leak below.
- **Two deferred rows are discharged by Phase 17 and must be closed at the v0.4.0 close, not left to look open:** `W3` ("the `flatwrap` → host-shim join is true today but no committed case guards it", Deferred At "Phase 16 close") is closed by `runner-process.judge.flatwrap-shim`; `W4` ("none of the eight `flatwrap` typed tokens appears under `docs/`", Deferred At "Phase 16 close") is closed by the `## Wrap tool refusals` section of `docs/formats/ivsc-v1.md`. Both rows say "the milestone that next touches the container format or the shim", which is this one. They are named here because the plans do not carry them and a records gap is cheaper to close from a note than from a replan.
- **The document class may be empty.** The 1980 and 1982 catalogs the project holds are already measured null for this question, and no obtainable tier 1–3 source is known to print the rule. That is why the acquisition is one bounded, pre-registered phase with an entry gate (`admissible=<k>`) and a pre-authorized Exit B, and why Phase 23 is independent of it.
- **The Ubuntu container gate did not run for the whole of v0.4.0** (docker was unresponsive; the close push row compiled the tree on `ubuntu-24.04` and was green). Docker answers again (`docker info` rc 0), so `GUARDRAILS-v0.5` W16 restores it as a phase exit and Phase 24 books its copied log.
- **The close's clean-state limbs are blind to named pipes.** `fifo.in` and `fifo.out` are FIFOs at the root that `git status`, `git ls-files --others` and `git check-ignore` all fail to report, and a recursive reader over the root blocks forever; `two.bin` is hidden by `*.bin`. `GUARDRAILS-v0.5` W15 adds a named-path limb with a planted-FIFO stand-in and Phase 24 removes the three paths.
- 8 phases exceeds `standard` granularity guidance (4-6); justified by five high-uncertainty subsystems (PIT-18). Revisit at milestone discussion.
- No tier-1 AY-3-8914 datasheet found; STIC timing constants disputed (C1-C4); controller matrix from one LOW source (C16).
- The release flow after Phase 8 is **done as far as the release itself**: pull request 7 merged as `3fe5373`, REL-01 stage 2 recorded, `v0.1.0` tagged on the artifact commit and published as a pre-release after P1 to P8 held. `git.create_tag` was set to `false` in its own commit (`6f800cc`) before the milestone tool was used. What remains of the milestone is the lifecycle (audit, complete, cleanup) and, as settings actions, the branch and tag rulesets recommended in `.planning/AUTONOMY.md` section 1, which are still **not applied**.

## Deferred Items

Refreshed by plan 08-21 from `.planning/phases/08-stic-completion-save-state-performance-baselines/08-ACCEPTED-DEBT.md`. Phase 8 resolved none of the four earlier rows, so none is removed; each keeps its status and gets the milestone it now waits for. Refreshed again by plan 09-09 (2026-11-25): the gate-hardening row (IN-01 to IN-04), the memmap-gen row and the machine-digest comment row are closed, the seven draft `VALIDATION.md` files of Phases 2 to 8 are now one row each (cited to `08-ACCEPTED-DEBT.md` section 1, never rewritten), and the two items Phase 9 declined plus the nine deferred registrations of D-09-06 have rows of their own. The "Milestone" column says when the item is next looked at, and "next milestone" means the one that follows the first.

**v0.6.0's records scope, recorded 2026-11-28 (D-74).** This milestone takes **three** of the
rows below, not the register: **F-12** (the unbounded `data/rights/*.json` read) lands in **Phase 25**
as a mechanism with its stand-in; **M-04**'s restated skip reason and the **stale cost window** land in
the **opening commit**. Every row whose Milestone column reads "v0.6.0's records pass" is **re-booked
by name to the next records pass** — v0.6.0's Phase 25 is a vocabulary phase, not a backlog sweep, and
folding the register into it would be the "evidence and record debt alone" milestone the roadmap
refuses. The rows keep their evidence, their owners and their reasons unchanged.

| Category | Item | Status | Deferred At | Milestone |
| Evidence | **G-01 — `data/expected/source-classes.ids` is not in the freeze pin.** Deleting a class line leaves the gate green and silently shrinks `classes-covered`, which would dissolve D-66's bounded negative. | **Closed** by the security audit's fix `fix(21): pin the deciding-tier ceiling and the class vocabulary`: the file is the fifth `FREEZE_REQUIRED` line (`ledger-freeze=5/5`), with case `ledger-class-vocab-stale` as the stand-in and the audit's deletion re-run and refused (`source-ledger-freeze-stale: data/expected/source-classes.ids`). Evidence: `SECURITY.md` `## High findings closed` (F-04) | Phase 21 close | Closed post-audit |
| Evidence | **G-02 — the deciding-tier ceiling is not pinned.** Appending `tier4-community` to `data/expected/source-deciding-tiers.ids` leaves the gate green, which is the c2 emulator/wiki threat re-opened. | **Closed** by the same commit: the file is the fourth `FREEZE_REQUIRED` line, with case `ledger-tier-ceiling-stale` as the stand-in and the audit's append re-run and refused. Pinned rather than compared to a required set because the same script is pointed at the control tree, whose ceiling names two tiers and not three. Evidence: `SECURITY.md` F-01, T-21-03 now CLOSED | Phase 21 close | Closed post-audit |
| Evidence | **G-03 — `ledger-class-unknown` has no `important-gates.ids` row** (an I7 violation). | **Closed** by `fix(21): pin the W11.3 denotations, register the class gate, widen the naming scan`: `source-candidates-class mutant ledger-class-unknown ORACLE-01`. Evidence: `SECURITY.md` F-09 | Phase 21 close | Closed post-audit |
| Evidence | **G-04 — the two printed counts (`sources-candidates`, `admissible`) are not pinned**: deleting the `gate_stat` leaves the step green with the token gone. | **Closed** by `fix(21): derive the two ledger counts at the print site`: `tools/check/sources-stats.cmake` re-derives both from the ledger and refuses `sources-stat-missing` / `sources-stat-underived`; the step prints the derivation, so Phase 22's entry gate reads a number the ledger holds. Stand-ins `ledger-stat-missing`, `ledger-stat-underived`; both audit edits re-run and refused. Evidence: `SECURITY.md` F-03 | Phase 21 close | Closed post-audit |
| Evidence | **G-05 — W11.3's denotations are unpinned**: a wrong mapping-table pair still reads `ledger-vocab=7/7`. | **Closed** by `fix(21): pin the W11.3 denotations, register the class gate, widen the naming scan`: `VOCAB_PAIRS` pins each word to its pair and a mismatch is `source-ledger-vocab-denotation: <word>`; case `ledger-vocab-denotation`; the audit's re-pointing re-run and refused. Evidence: `SECURITY.md` F-05, `REVIEW.md` L-06 now closed | Phase 21 close | Closed post-audit |
| Evidence | **G-06 — two trusted one-offs**: the form-commit sha is unchecked and the selftest inventory↔arm parity is a hand `diff`, so an arm with no name is silently dead while the comment says they "cannot disagree". | **Open**, and the only gap keeping `21-VALIDATION.md` at `nyquist_compliant: false` (19/24). Its two halves are now `SECURITY.md` **F-06** and **F-10**, each with its own row below; the cheapest closure is unchanged | Phase 21 close | the next milestone's records pass — not taken at the v0.6.0 close (`v0.6.0-MILESTONE-CLOSE.md` section 3, D-74, R16), carried with its evidence unchanged |
| Evidence | **F-06 — the `form-commit` sha is machine-read by nothing**, and both records that carry it are unpinned, so zeroing it in `data/expected/source-ledger-freeze.ids:10,12` and `docs/stic/source-ledger.md:145` leaves the gate green. Needs a pure cross-check that the records carry the same value (no git, so the history-blind container gate can run it). | Open (`SECURITY.md` F-06 = G-06a) | Security audit 2026-11-28 | the next milestone's records pass — not taken at the v0.6.0 close (`v0.6.0-MILESTONE-CLOSE.md` section 3, D-74, R16), carried with its evidence unchanged |
| Evidence | **F-07 — W11.2's append-only rule has no mechanism**: an in-place `read_disposition` edit passes once the pin is re-taken, because the gate is history-blind by design. The audit's own remedy is to state the rule as a review act in the ledger page or to keep an append-only `id`+`read_disposition` inventory. Phase 22 read dispositions but did not land the inventory — it landed a **derived** disposition join (`source-verdict-candidate-disposition`, CR-01) instead, which catches an inconsistent pair but not an in-place edit, so the row is re-pointed rather than closed. | Open (`SECURITY.md` F-07; re-pointed at Phase 22's close) | Security audit 2026-11-28 | the next milestone's records pass — not taken at the v0.6.0 close (`v0.6.0-MILESTONE-CLOSE.md` section 3, D-74, R16), carried with its evidence unchanged |
| Evidence | **F-10 — a selftest `case` arm with no inventory line is silently dead**: the step refuses a name with no arm (`sources-selftest-missing`) and not an arm with no name, while its comment claims the two "cannot disagree". Needs a `sources-selftest-dead: <name>` token and one `mutant` row. | Open (`SECURITY.md` F-10 = G-06b) | Security audit 2026-11-28 | the next milestone's records pass — not taken at the v0.6.0 close (`v0.6.0-MILESTONE-CLOSE.md` section 3, D-74, R16), carried with its evidence unchanged |
| Evidence | **F-11 — the frozen list's header `candidates=<n>` is compared to nothing**: setting it to 12 over a 9-row list and re-pinning reads `ledger-ids=9/9`. Low because the bytes are pinned, so only a re-pinned edit can move it. | Open (`SECURITY.md` F-11) | Security audit 2026-11-28 | the next milestone's records pass — not taken at the v0.6.0 close (`v0.6.0-MILESTONE-CLOSE.md` section 3, D-74, R16), carried with its evidence unchanged |
| Evidence | **F-12 — a FIFO at `data/rights/*.json` hangs `sources-ledger.cmake`** (`file(GLOB)` then `file(READ)`; measured, killed at 20 s). Not reachable through git and not reachable from `FILELIST`, so it needs a locally hand-crafted tree. | Open, low (`SECURITY.md` F-12) | Security audit 2026-11-28 | **v0.6.0 Phase 25** — taken as a mechanism (W21): stat-before-open, a named refusal, a planted-FIFO stand-in and a consulted-count limb |
| Evidence | **F-13 — the in-step selftest inventory is unbounded**: N lines in `data/expected/sources-selftests.ids` build N trees and run three cmake scripts each, so a tracked-file edit is a linear cost multiplier on every gate run. Advisory: an actor who can edit tracked files has larger levers. | Open, advisory (`SECURITY.md` F-13) | Security audit 2026-11-28 | Next milestone's cost review |
| Evidence | **F-01 (Phase 22) — the exit's bounded final negative was retirable with the gate green**: the six `resolver` rows' `open` status was a count compared to nothing (`open=100`, rc 0) and their appended `closed-negative:` sentence was compared to nothing (`open=101`, rc 0). This is Phase 21 F-03's shape on the phase's own subject. | **Closed** by `fix(22): F-01 make the exit's bounded final negative checkable` (`4c950ed4`): `tools/check/exit-negative.cmake` re-derives the three counts at the print site and compares the six rows to `data/expected/exit-negative.ids` with their dated append required; tokens `exit-negative-count-{missing,underived}`, `exit-negative-{status,retracted}`; stand-ins are the two in-step cases plus the `exit-negative-retracted` control; both exploits re-run and refused, and an appended re-open accepted. Evidence: `SECURITY.md` `## High findings closed` (F-01), T-22-13 now CLOSED | Phase 22 close | Closed post-audit |
| Evidence | **F-02 (Phase 22) — the five-word disposition vocabulary was written twice**, so a sixth schema-legal word made every join skip the row (`prints-rule=0`, green). | **Closed** by `fix(22): F-02 write the disposition vocabulary once and refuse an unknown word` (`a9cc7b1d`): the schema's `match disposition` is gone, `VOCAB_DISP` in the join is the one list, and an unknown word is `source-verdict-disposition-vocab: <id>`; stand-in `ledger-verdict-disposition-vocab`; the audit's `prints-rule-claimed` row re-run and refused. Evidence: `SECURITY.md` F-02 | Phase 22 close | Closed post-audit |
| Evidence | **F-04 (Phase 22) — the second-read protocol page was outside the refused-spelling scan**: three planted spellings left seven scanning steps green (Phase 21 F-08's shape one phase later). | **Closed** by `fix(22): F-04 put the second-read protocol page inside the naming scan` (`96d90a89`): the page joins `rights_scan_naming`'s exact-page set (nine → ten), measured 0 hits for all 18 refused and owner-local tokens before the widening; the `rights-naming-ledger-pages` control plants a spelling in it; the audit's three spellings re-run and refused. The pin half is deliberately not taken (no checker reads the page) and that decision is stated in `rights-lib.cmake`. Evidence: `SECURITY.md` F-04 | Phase 22 close | Closed post-audit |
| Evidence | **F-05 (Phase 22) — the `important-gates` registry's count was compared to nothing**: deleting one `VID-09` row read `gates=156 lines=429` at rc 0, so 12 of the 13 rows could be deleted one at a time. | **Closed** by `fix(22): F-05 compare the registry's own count to a named expectation` (`bff6e553`): `gates`/`lines` are compared to `data/expected/important-gates-count.ids`, carried per tree (real, good tree, nine registry overlays); tokens `important-gates-count-{inventory-missing,missing,stale}`; stand-in the `important-gates-count-stale` control; the audit's deletion re-run and refused on both tokens. Evidence: `SECURITY.md` F-05 | Phase 22 close | Closed post-audit |
| Evidence | **F-03 (Phase 22) — a duplicate JSON member key defeats the paraphrase bound**: `"paraphrase": "<55 words incl. a quotation>", "paraphrase": "-"` passes every limb once the pin is re-taken, because `string(JSON …)` returns the last value and `kinds/source-verdict.cmake` bounds only that one. Same class as the accepted `.planning/` residual but on the one column that is supposed to be bounded. Needs the kind to count `"<key>":` occurrences in each row's raw text and refuse a repeated key by name, and the limit stated in the kind's header where the bound is claimed. | Open, medium (`SECURITY.md` F-03) | Security audit 2026-11-28 | the next milestone's records pass — not taken at the v0.6.0 close (`v0.6.0-MILESTONE-CLOSE.md` section 3, D-74, R16), carried with its evidence unchanged |
| Evidence | **F-06 (Phase 22) — a FIFO at `data/rights/*.json` hangs `sources-ledger.cmake`** (`file(GLOB)` then `file(READ)` at `:870-873`; measured `timeout 15` → rc 124, no output). Not reachable through git, so it needs a locally hand-crafted tree. | Open, low (`SECURITY.md` F-06) — the **same item** as the Phase 21 `F-12` row above, carried rather than re-opened; no second row of debt is booked for it | Security audit 2026-11-28 | Next milestone, with the W15 named-path limb |
| Evidence | **F-07 (Phase 22) — `data/expected/sources-selftests.ids` is unbounded**: each line builds a tree and runs five cmake scripts, and this audit's F-02 fix grew it 54 → 55. Advisory: an actor who can edit tracked files has larger levers. | Open, advisory (`SECURITY.md` F-07) — the **same item** as the Phase 21 `F-13` row above, carried rather than re-opened, with the count updated | Security audit 2026-11-28 | Next milestone's cost review |
| Evidence | **F-08 (Phase 22) — at `prints-rule=0` the eight reader `verdict` cells are joined to nothing**, and `important-gates.ids` said otherwise. Confirmed by the audit: the disagreement clause is scoped to `prints-rule` rows and this tree holds none, so flipping a reader row's `verdict` with the pin re-taken leaves the ledger green. Needs either a join of every reading row's references to their verdicts (printing the count actually consulted) or the registry sentence softened. | Open, low (`SECURITY.md` F-08) — the **same item** as the `WR-05 (Phase 22 review)` row above, now confirmed by the audit; one owner, one closure route | Security audit 2026-11-28 | the next milestone's records pass — not taken at the v0.6.0 close (`v0.6.0-MILESTONE-CLOSE.md` section 3, D-74, R16), carried with its evidence unchanged |
| Evidence | **20 generic `records.cmake` DSL tokens are newly reachable** through the two new kinds and have no stand-in (6 confirmed by mutation); the 35 hook/limb tokens do all have one. | Open (`21-VALIDATION.md`) | Phase 21 close | the next milestone's records pass — not taken at the v0.6.0 close (`v0.6.0-MILESTONE-CLOSE.md` section 3, D-74, R16), carried with its evidence unchanged |
| Integration | **W3** the `flatwrap` → host-shim join is true today but no committed case guards it: `runner-process.host.digests` loads the `ivs_pack` image and `pack.judge.flatwrap-roundtrip` loads a wrap output through the *runner*, so the two writers (each restating the 8 magic bytes) could diverge with both suites green. The integration check measured them byte-identical on 2026-11-26 | **Closed** by plan 17-02 (`be69a5e`): `runner-process.judge.flatwrap-shim` asserts the shim's digest against the container the tool wrote, with a committed replay stand-in | Phase 16 close | Closed at the v0.4.0 close |
| Integration | **W4** none of the eight `flatwrap` typed tokens appears under `docs/`: the write-side contract lives only in `tools/flatwrap/flatwrap.c` and `data/expected/flat-refusals.ids`, and `docs/formats/ivsc-v1.md` is a parser spec with no writer section. The load side and the six derived-output refusals are documented | **Closed** by plan 17-02 (`4e0c894`): `docs/formats/ivsc-v1.md` carries `## Wrap tool refusals`, the eight tokens in the inventory's order, `diff`-silent | Phase 16 close | Closed at the v0.4.0 close |

|----------|------|--------|-------------|-----------|
| Evidence | **M-04 (v0.5.0 audit) — Phase 24 has no `24-SECURITY.md`, no `24-REVIEW.md`, and `24-VALIDATION.md` is `draft`.** Phase 24 is not source-free (44 non-`.planning` files, led by `tools/hygiene.sh` +146 and `tools/gate-linux.sh` +35), so the skip is a judgement about a bounded surface, not a measurement. | Open, low (`v0.5.0-MILESTONE-AUDIT.md` M-04/T-03) | v0.5.0 close | **v0.6.0's opening commit** — the skip reason restated over the three real changes, with this row kept |
| Gate hardening | IN-01 whole `SRC-` token match; IN-02 fail glossary/sources on zero documents; IN-04 require each step's pass line; IN-03 anchor manifest outputs to their own fixture dir; IN-05 runner-selftest coverage of remaining tokens; denylist grep status 2 read as no-hit (`denylist.sh`); `--tree` grep-error control | **IN-01 to IN-04 closed by Phase 9** (plan 09-09 update): IN-01 `sources-src-token-whole`, IN-02 the glossary/sources zero-document controls and their verification (09-07 items 1 and 2), IN-03 `manifests-output-anchor` (09-07 item 4), IN-04 `control-pass-line-not-last` (09-06) plus the three 09-07 controls. IN-05, the denylist status-2 reading and the `--tree` grep-error control stay open, low severity (01-REVIEW.md, 01-SECURITY.md residual risks) | Phase 1 | IN-05 and the two remaining items: next milestone, a gate-hardening quick task |
| Gate speed | Run negative controls in parallel if the hosted gate step passes ~30 s | Watching; now governed by the cost rule of `.planning/CI-EFFICIENCY.md` (median `r` 7.80 at the Phase 8 close against the budget 7.8 and the line 8.3; the hosted gate step reads 113 s on run 43732465524); the lever order is recorded there. **Phase 9 (plan 09-09) did not land it**: the phase priced three controls plus one verification plus one step-side mechanism for EV-03 (amendment A-02) and no more, and running negative controls in parallel moves no figure this phase measured, so the idea stays a watching item, governed by the cost rule | Phase 1 | Next milestone: the cost rule decides |
| Gate hardening | memmap-gen-* gate-level controls of cmake/IvsMemmapTable.cmake (needs a dedicated toy memmap profile fixture and a way for a pure step to run the generator; 03-04, 03-05, 03-06 open item) | **Closed by 09-07 item 5**: the generator now runs under the gate, `memmap-generator-refused` is the control and `memmap-generator-missing` its liveness guard (plan 09-09 update) | Phase 3 | Closed 2026-11-25 |
| Evidence | C11 AY-3-8914 datasheet not found; CP-1600 vs CP-1610 inference (C31); same-model second reader (the two Phase 8 blind reads were the same model family too) | Open, carried by the discrepancy log | Phase 1 | Owner gate D10, or a primary AY-3-8914 data sheet, or an independent reader |
| Review items | the open review items of Phases 4 to 7 by name (IN-04, IN-06, IN-09 to IN-11 of Phase 4; IN-01, IN-03, IN-05, IN-06 of Phase 5; IN-02, IN-03 of Phase 6; the owner-run helper's symbolic-link gap and two wording items of Phase 7) and the residuals of the Phase 5 and 6 security records | Open, low severity, carried (`08-ACCEPTED-DEBT.md` section 3) | Phases 4 to 7 | Next milestone |
| Validation | `.planning/milestones/v0.1.0-phases/02-cp-1610-cpu-core/02-VALIDATION.md` | Accepted tech debt, status `draft`; dispositioned by `08-ACCEPTED-DEBT.md` section 1 (every check in its map ran in its own plan and runs again in every gate), cited here rather than rewritten (GUARDRAILS 2.10) | Phase 2 | Next milestone, or never (plan 09-09, 2026-11-25) |
| Validation | `.planning/milestones/v0.1.0-phases/03-memory-map-content-loading-and-refusal/03-VALIDATION.md` | Accepted tech debt, status `draft`; dispositioned by `08-ACCEPTED-DEBT.md` section 1, cited not rewritten (GUARDRAILS 2.10) | Phase 3 | Next milestone, or never (plan 09-09, 2026-11-25) |
| Validation | `.planning/milestones/v0.1.0-phases/04-headless-runner-and-installed-consumer/04-VALIDATION.md` | Accepted tech debt, status `draft`; dispositioned by `08-ACCEPTED-DEBT.md` section 1, cited not rewritten (GUARDRAILS 2.10) | Phase 4 | Next milestone, or never (plan 09-09, 2026-11-25) |
| Validation | `.planning/milestones/v0.1.0-phases/05-hand-controllers-and-psg-sound/05-VALIDATION.md` | Accepted tech debt, status `draft`; dispositioned by `08-ACCEPTED-DEBT.md` section 1, cited not rewritten (GUARDRAILS 2.10) | Phase 5 | Next milestone, or never (plan 09-09, 2026-11-25) |
| Validation | `.planning/milestones/v0.1.0-phases/06-stic-video-first-pass/06-VALIDATION.md` | Accepted tech debt, status `draft`; dispositioned by `08-ACCEPTED-DEBT.md` section 1, cited not rewritten (GUARDRAILS 2.10) | Phase 6 | Next milestone, or never (plan 09-09, 2026-11-25) |
| Validation | `.planning/milestones/v0.1.0-phases/07-first-visible-original-scenario/07-VALIDATION.md` | Accepted tech debt, status `draft`; dispositioned by `08-ACCEPTED-DEBT.md` section 1, cited not rewritten (GUARDRAILS 2.10) | Phase 7 | Next milestone, or never (plan 09-09, 2026-11-25) |
| Validation | `.planning/milestones/v0.1.0-phases/08-stic-completion-save-state-performance-baselines/08-VALIDATION.md` | Accepted tech debt, status `draft`; dispositioned by `08-ACCEPTED-DEBT.md` section 1, cited not rewritten (GUARDRAILS 2.10). `01-VALIDATION.md` is `status: validated` and is not one of these rows | Phase 8 | Next milestone, or never (plan 09-09, 2026-11-25) |
| Snapshots | the file options `--snapshot-out` and `--snapshot-in` (runner-only, explicit path, refused for user content) | Deferred (D-18 optional last plan; policy decided in the register row OQ8) | Phase 8 | Next milestone, when a consumer needs a file; owner scope choice H8-7 |
| Video | 192-line video publication (D8 stays at 159 by 96) | Deferred | Phase 8 | Next milestone, only on evidence that reverses D8 |
| Fuzzing | libFuzzer runs of `tests/fuzz/fuzz_snapshot.c` in CI | Deferred outside the gate (TOOL-05) | Phase 8 | When a failure class appears that no gate step catches |
| Performance | optimization of the SHA-256 frame hashing; an idle-host benchmark baseline (the committed record is informational); the timed path run on macOS arm64 only | Open, informational. The two benchmark golden commands are no longer missing: plan 09-09 added the `bench-lamp-idle` and `bench-lamp-input` writing commands to `docs/runner.md` (GUARDRAILS R11) | Phase 8 | When a consumer states a frame-rate need; the baseline by owner choice H8-8 |
| State | the applied-event count has no public getter; two pinned acceptances (a STIC register word with a bit outside its write mask, machine time not tied to a unit boundary); a non-default witness for `stic.late_grants` | Open (`08-ACCEPTED-DEBT.md` section 6) | Phase 8 | Next milestone (an API addition and a designed program) |
| Hygiene | an internal comment in `core/src/machine/machine_digest.c` that still names composite version 2 | **Closed by plan 09-09** (2026-11-25): the header comment now says version 3 since plan 06-05, matching `IVS_DIGEST_COMPOSITE_VERSION 3u` (`core/src/machine/machine.h:157`); it was a comment and only a comment (`08-ACCEPTED-DEBT.md` section 5) | Phase 8 | Closed |
| Gate hardening | the two uncontrolled zero-document tokens `denylist-no-files` (`tools/check/steps/denylist.sh:43`) and `runner-scan-empty` (`tools/check/steps/runner-scan.sh:58`) | **Declined, not silently dropped** (plan 09-07, dispositioned by plan 09-09): amendment A-02's honest count for EV-03 is three controls plus one verification plus one step-side mechanism, and two more controls is scope the phase did not price. They stay uncontrolled and are visible here | Phase 9 | Next milestone, if the cost rule prices two controls |
| Evidence | GUARDRAILS 2.3's registration limb for the **ten** mechanisms Phase 9 landed with no `data/expected/important-gates.ids` row: `important-gates-complete-uncovered`, `important-gates-excluded-stale`, `control-toy-drift`, `control-deviation-unused`, `control-pass-line-not-last`, `sources-src-token-whole`, `manifests-output-anchor`, `memmap-generator-refused`, `memmap-generator-missing` (the liveness guard for the one before it), and `important-gates-excluded-malformed` (added by the review fix WR-01, `0d84484`) | **Registration deferred, visibly** — *discharged by Phase 13 plan 13-04; see the amendment below this table* (deviation D-09-06, `09-05-SUMMARY.md` is the canonical list): the registry row count is frozen at `lines=330` by ROADMAP Phase 9 criterion 3 and amendment A-08, so any row added after 09-04 makes the phase end at a count its own criterion forbids. The other two limbs of 2.3 are met: each mechanism has a liveness guard and a committed, re-runnable stand-in showing the guard fail. Reversal condition: a later milestone re-derives the `lines=330` baseline, then adds these ten rows under EV-03/EV-04 with the non-vacuity sentence every other row carries | Phase 9 | A later milestone that re-derives the registry baseline |
| Gate hardening | the four low-severity findings of the Phase 9 security audit (`09-SECURITY.md`): **F1** `GATE_TMP` is exported with deterministic `step.out.<name>` buffers, so a step can overwrite another step's buffer (the verdict cannot be flipped — `rc.<name>` is the driver's own file — but a step's body, `-- FAIL` lines and summary tokens can be mis-attributed); **F2** an exclusion-ledger reason is validated for shape, not for truth; **F3** three stale pointers inside the mechanisms' own prose (the ledger header says "seven rows" where it holds ten, the step header says "six requirements", and `state_fuzz.c:945-948` is cited where the refusal is at `:954`); **F4** `manifests.cmake:136` interpolates the fixture directory name into a CMake regex, so a `.` in a directory name widens one character, and `^data/` is broader than the two measured files need | **Recorded, not fixed** (plan 09-09 close, security audit `09-SECURITY.md`): none is high or medium, none can flip a verdict, and each fix would move the gate after the phase's verification record was taken. F1 is one line (stop exporting `GATE_TMP`; no step reads it — verified by `grep -ln GATE_TMP tools/check/steps/*.sh` returning nothing) | Phase 9 | Next milestone's gate-hardening pass |
| Owner items | D10 physical measurement (44 hardware items), D11 owner-local real EXEC and GROM runs, a history rewrite veto, name clearance, the immutable-release setting | Owner hard stops or gates, none performed; no claim above provisional | Phases 1 to 8 | Owner (section K of the close record) |
| Release | the flow after Phase 8: the merge, stage 2 of REL-01, the `git.create_tag` change, the tag, the draft and its publication | **Done**: merged as `3fe5373`, REL-01 complete, `create_tag` false, `v0.1.0` published as a pre-release | Phase 8 | Closed |
| Milestone lifecycle | the milestone audit, the milestone completion and the cleanup of Phase 8 | Next: the lifecycle sequence after the records pull request | Phase 8 | Now |
| Settings | the branch ruleset (PR + `gate`, no force push, no deletion) and the tag ruleset (no update, no deletion, from a green `main`) recommended in `.planning/AUTONOMY.md` section 1 | **Not applied** (the close read returned no ruleset) | Phase 4 / Phase 8 | Orchestrator, at the next repository-settings action |

| Evidence | **WR-02 (Phase 22 review) — the verdict record's `pdf_page` column is grammar-checked and joined to nothing.** Changing `gi-1980-catalog`'s `pdf_page` from `pdf 191, 192, 193, 199` to `pdf 999` with the pin re-taken leaves every limb green, so the one column that says *which committed evidence* a reading rests on is unchecked. Needs a join of each reading row's page numbers to the pages the block names for that row's question keys. | Open, medium (`REVIEW.md` WR-02) | Phase 22 code review 2026-11-28 | the next milestone's records pass — not taken at the v0.6.0 close (`v0.6.0-MILESTONE-CLOSE.md` section 3, D-74, R16), carried with its evidence unchanged |
| Evidence | **WR-04 (Phase 22 review) — the `sources` step header's stat list no longer matches its pass line.** The header omits `verdict-second-read` and `verdict-columns` and orders `verdict-ids` differently, which is the L-02 defect the header itself records as fixed once; nothing checks header against line. Needs the list regenerated from the printed line (or one derived from the other at run time). | Open, medium (`REVIEW.md` WR-04) | Phase 22 code review 2026-11-28 | the next milestone's records pass — not taken at the v0.6.0 close (`v0.6.0-MILESTONE-CLOSE.md` section 3, D-74, R16), carried with its evidence unchanged |
| Evidence | **WR-05 (Phase 22 review) — the second-read disagreement clause never runs at `prints-rule=0`.** On this tree the eight `verdict` cells of `data/stic/second-reader.json` are read into the cache and compared to nothing; only the freeze pin stands between them and an edit, and `important-gates.ids:860` overstates what runs. Needs either a join of every reading row's references to their verdicts, or the sentence softened to name the referential join. | Open, medium (`REVIEW.md` WR-05) | Phase 22 code review 2026-11-28 | the next milestone's records pass — not taken at the v0.6.0 close (`v0.6.0-MILESTONE-CLOSE.md` section 3, D-74, R16), carried with its evidence unchanged |
| Evidence | **WR-06 (Phase 22 review) — the six appended `resolver` sentences assert a closed negative over a question the cited record never asked.** One literal string names no question key; the cited artifact answers four display-path keys, none of which is C7/C81/C86/C96/C97/C98's question. Needs each sentence to name the keys its negative rests on. | Open, medium (`REVIEW.md` WR-06) | Phase 22 code review 2026-11-28 | the next milestone's records pass — not taken at the v0.6.0 close (`v0.6.0-MILESTONE-CLOSE.md` section 3, D-74, R16), carried with its evidence unchanged |
| Evidence | **IN-01 (Phase 22 review) — the paraphrase guard's non-ASCII half has no case.** The third refusal (`^[ -~]*$`) is live but nothing committed proves it; needs one case whose paraphrase carries a curly quote assembled from bytes so no non-ASCII literal enters a tracked file. | Open, low (`REVIEW.md` IN-01) | Phase 22 code review 2026-11-28 | the next milestone's records pass — not taken at the v0.6.0 close (`v0.6.0-MILESTONE-CLOSE.md` section 3, D-74, R16), carried with its evidence unchanged |
| Evidence | **IN-02 (Phase 22 review) — two cases are refused for more reasons than they state.** A `-` on a non-`not-read` row fires both `-second-read-missing` and `-count`, and the two paraphrase cases set `second_read: "-"` on a `not-printed` row; hygiene only, the tokens are right. Needs the rows to carry a resolving second read, or the double-report stated in the case comment. | Open, low (`REVIEW.md` IN-02) | Phase 22 code review 2026-11-28 | the next milestone's records pass — not taken at the v0.6.0 close (`v0.6.0-MILESTONE-CLOSE.md` section 3, D-74, R16), carried with its evidence unchanged |
| Evidence | **IN-03 (Phase 22 review) — `verdict-second-read`'s numerator and denominator come from one loop.** A record with no reading rows would print `0/0`, not the `0/8` the comment and `22-02-SUMMARY.md` claim; the guard that catches that shape is `source-verdict-empty`/`-second-read-missing`. Needs the denominator counted from the reading rows' question keys. | Open, low (`REVIEW.md` IN-03) | Phase 22 code review 2026-11-28 | the next milestone's records pass — not taken at the v0.6.0 close (`v0.6.0-MILESTONE-CLOSE.md` section 3, D-74, R16), carried with its evidence unchanged |
| Evidence | **IN-04 (Phase 22 review) — the frozen verdict copy's header counts are compared to nothing at gate time.** `rows=9 prints-rule=0` is correct today but a stale header would be green; only a plan `<verify>` command compares it (the open F-11 shape). Needs the comparison moved into the ledger limb that parses the file, or the counts dropped. | Open, low (`REVIEW.md` IN-04) | Phase 22 code review 2026-11-28 | the next milestone's records pass — not taken at the v0.6.0 close (`v0.6.0-MILESTONE-CLOSE.md` section 3, D-74, R16), carried with its evidence unchanged |
**Note on the Evidence / D-09-06 row above (Phase 13, plan 13-04, 2026-11-25):** that row's
deferral is **discharged**, and its text is left as written (GUARDRAILS 2.10) because the deferral
was true of Phase 9 and the discharge is this amendment. Plan 13-04 met the row's own reversal
condition in both halves: it re-derived the registry baseline by running the step rather than
quoting the frozen figure (`gates=114 lines=352`, against the `lines=330` the deferral names), and
it added the ten rows one per mechanism, at `data/expected/important-gates.ids:525-534` — six
`control` rows (`important-gates-excluded-stale`, `-complete-uncovered`, `-excluded-malformed`,
`sources-src-token-whole`, `manifests-output-anchor`, `memmap-generator-refused`) and four `mutant`
rows (`st-toy-drift`, `st-deviation-unused`, `st-pass-line`, `st-memmap-generator-missing`). Every
one of the ten names resolves to a live inventory id: the six controls exist and print `control ok`,
and the four case names are in `data/expected/runner-selftest.ids`, which
`tools/check/selftest-inventory.sh` refuses to let the step skip. The kind deviation from EV-07's
literal "mutant row" wording (6 control + 4 mutant) is recorded in `13-04-SUMMARY.md`, in the
ROADMAP criterion's inline amendment and in the `[Phase 13]: 13-04` decision bullet above. The
ten toy registries gained exactly one line each with zero deletions, and `faults` stayed 238, so
the discharge added no fault and no step.

**Appended by plan 11-05 (2026-11-25), Phase 11's five deferred items.** Each is recorded here
because a later run reads this table, not the plan's prose. None was silently dropped, and none is
a new mechanism: `lines` moves only for the four TOOL-01 registry rows this plan added.

| Category | Item | Status | Deferred At | Milestone |
|----------|------|--------|-------------|-----------|
| Input log | the `scenario`/`profile` **mismatch** refusals (research O-1, O-2): a log whose `scenario` or `profile` line disagrees with the scenario it is replayed into is currently accepted, because the replay substitutes the schedule and the two header fields are descriptive. Stated as the format's own limit in `docs/formats/ivsl-v1.md` `## Identity`, not as a defect | Deferred, reader-side change: refusing it is a new `ivsl` refusal token and therefore a version decision, and no run has yet wanted it | Phase 11 | Next milestone that opens the format (a v2 `ivsl`), with a token and a control of its own |
| Input log | a **content-identity field** in the log (a content digest, image name or length) so a log names the content it was recorded against | Deferred by D15 and by the format's posture: the log is an input artifact and carries no content bytes or digest, which is what makes it rights-clean and what `runner.record.no-content-digest` checks. The supported route is `expect-sha256` on the report | Phase 11 | Never as an `ivsl` v1 field; a v2 decision only if a consumer needs the binding |
| Evidence | promoting the **process case** (`runner-process.record.command-line`) from the script-driven suite to a real-executable case inside the gate | Deferred: the process case already runs the built `ivs-run` binary end to end on `demo-lamp-tone-pass` (319-byte log, byte-identical report, no-log witness), and a gate-level copy would be a new step, which GUARDRAILS 2.1 forbids. Reversal trigger: a defect found only at the process boundary and invisible to the in-process equality | Phase 11 | Next milestone, only on that trigger |
| Snapshots | the file options `--snapshot-out` and `--snapshot-in` | Still deferred from Phase 8 (the row above); Phase 11 neither needed nor touched them | Phase 8 | Unchanged: when a consumer needs a file (owner scope choice H8-7) |
| Gate shape | a **new gate step** for the record/replay evidence | Forbidden by GUARDRAILS 2.1 and by ROADMAP Phase 11's own cost gate (`steps=38/38` never moved); the two faults run inside the existing `c-faults` step and the registry rows inside the existing `important-gates` step | Phase 11 | Not a deferral with a trigger: a step is added only by a milestone that re-derives the step count |

**Note on the Owner items row above (plan 10-06, 2026-11-25):** the 44 in that row's
D10 figure and the 47 in Recorded Constraints item 4 below are one measurement read two
ways - 44 `D10-*` rows plus 3 `D11-*` rows, 47 in total - so neither sentence is wrong on
its own and neither should be quoted alone. Measured with
`awk '!/^#/ && NF {print $1}' data/expected/d10-measurements.ids | sed 's/-.*//' | sort | uniq -c`.
The row itself is left as recorded and this note sits under it.

**Milestone close record:** `.planning/milestones/v0.1.0-phases/08-stic-completion-save-state-performance-baselines/08-MILESTONE-CLOSE.md` (sections A to K; every stage-2 placeholder is filled by the records commit) and `08-VERIFICATION.md` in the same directory. The milestone archive moved both here on 2026-11-24; this line is the pointer that does not move.

**Milestone archive:** `.planning/milestones/v0.1.0-ROADMAP.md`, `v0.1.0-REQUIREMENTS.md`, `v0.1.0-MILESTONE-AUDIT.md` (status `tech_debt`) and `v0.1.0-phases/` (the eight phase directories). `MILESTONES.md` holds the shipped entry.

## Session Continuity

Last session: 2026-12-10T07:38:26.598Z
Stopped at: Phase 63 complete — all phases complete
Resume file: None

**Superseded, kept as recorded — the previous entry:** Phase 30 complete, ready to plan Phase 31
with `scanned-through=`, the incremental range limb, six stand-in cases at `selftest 10/10`, and the
phase's cost checkpoint (`lever-required`)
Resume file: None

**Phase 26 review-fix disposition (2026-11-30).** `26-REVIEW-FIX.md` records 14 findings in scope,
12 fixed and 2 accepted with reasons (`L-2`'s two structural halves would move the pass line's token
set or add a gate step; the review's two unnumbered one-line extras have no measured exploit).
`freeze-commit` is re-pointed at the commit that now holds the frozen content — the H-1 fix changed 19
prediction shapes, so a line still naming `acaf86c8` would be an ancestry claim no longer true — and
`git log -1 --format=%H -- data/profiles/predictions` verifies it. No pinned figure moved:
`steps=38 controls=420 faults=238 goldens=29 fields=155 unknown-fields=48 gates=166 lines=459` and the
profile pass line is byte-identical. `data/expected/profile-selftests-count.ids` is the one new file.
Still owed to Phase 27: the completed W19 ancestry probe against its first measurement commit.

The milestone is complete and archived, and no milestone is open. `.planning/milestones/` holds
`v0.5.0-ROADMAP.md`, `v0.5.0-REQUIREMENTS.md`, `v0.5.0-CONTEXT.md`, `v0.5.0-phases/` (the four
phase directories, 48 files) and the two records `v0.5.0-MILESTONE-AUDIT.md` (status `tech_debt`)
and `v0.5.0-MILESTONE-CLOSE.md`; `MILESTONES.md` holds the shipped entry. The next version is
v0.6.0, started with `/gsd-new-milestone`.

The stale Phase 13 note that stood here (record that phase's hosted row with
`sh tools/ci-record.sh <run-id>`) is removed: Phase 13 closed in v0.3.0 and its hosted rows are in
`.planning/ci-runs.tsv` — the row the note asked for is not outstanding, and a resuming session that
read it would re-ask a question a record already answers.

## Recorded Constraints for the Next Milestone

These are binding on v0.6.0, not suggestions. Each came from a recorded decision, a
recomputed figure or an owner hard stop. The set is archived with the milestone in
`.planning/ops/GUARDRAILS-v0.6.md` and `.planning/milestones/v0.6.0-CONTEXT.md`; v0.7.0's own
ritual writes the set that binds it.

1. **Cost is `cpu_s`, and the allowance is a standing constant (D-58).** 21 hosted
   cpu-s, hard ceiling **5.6**; the `r`-headroom derivation is retired and the **ceiling** is the
   binding constraint. Recomputed at the opening: last-five `cpu_s` **428**, `build_s` **36**,
   `gate_s` **140** over 128 data rows. This milestone prices **5.07** (25 = 1.01, 26 = 1.18,
   27 = 2.74, 29 = 0.14) — 90.5 percent of the ceiling — and Phase 28's 1.05 is excluded by its
   drop (D-73). A phase is priced from an alternated local measurement times 1.675 and the hosted
   row is recorded to monitor, not to decide (D-55). The checkpoint vocabulary is
   `discharged-within-allowance` / `reprice` / `lever-required`.
2. **Zero new gate steps, faults or goldens.** 38 / 238 / 29 stay, `prefix-files` stays 11,
   `rights-pinned` stays 4/4 and `handoffs` stays 9. Every capability lands as ids inside an
   existing suite, a consolidated control, an in-step selftest or a registry row. The declared
   registry delta is `gates=162→167`, `lines=439→449`, `controls=418→423`, and every figure is
   recomputed at Phase 25's start commit, never incremented (I13).
3. **A variant profile lives only in a build-tree scratch root (D-67, W20).** One canary variant,
   dev preset, inside `c-build`; `data/profiles/` gains no profile file (`profile-fields.ids` stays
   155); no params-injection seam is added to `ivs_create_options` (R9). `live=<n>` counts mutations
   found in the generated table, because generator acceptance is not liveness.
4. **The applicability and discharge vocabularies are closed at three words each (D-68, W22, W23).**
   A blank cell is a refusal, never agreement; `none` is a legal discharge that names its debt row and
   its reversal condition; a fourth word is refused; one spelling only; the kind prints the number of
   rows it consulted.
5. **A prediction precedes its measurement (D-69, W19).** Committed and sha256-pinned before the run,
   proved an ancestor of the first measurement commit; a difference is an appended deviation with its
   own commit; the falsifier is a count legal in both directions, and a check that can only report
   zero is refused at plan review.
6. **The milestone mints no claim (D-70, W14′).** `claims=29 provisional=28` is printed with its
   condition on the same line; every artifact is tier `none`; `measured-hardware` stays unreachable;
   the `claims-exit.ids` mechanism stays parked by name (M-08).
7. **W1's hand-written retarget search is retired only by the lookup (D-71, C7).** Until Phase 29
   prints `lookup-rows=48`, W1 binds exactly as written; a row with no measured dependents reads
   `none-measured`, never a blank.
8. **No rights row, no page, no owner-image identity (D-72, R14).** `data/rights/` gains no row and
   reuses none; no page is opened; no owner-image byte, digest, name, size or frame appears anywhere.
   The kind's two refusals are an ancestor of the first ledger row (W18.1).
9. **A directory reader stats before it opens (W21, F-12).** A FIFO at a globbed path is a named
   refusal in under a second, never a hang; the limb reads the directory's legitimate rows too, so a
   reader that refuses everything is itself refused.
10. **The container gate is a phase exit (W16).** Docker is probed at each phase's start commit; the
    log is copied before anything else; the `ivs-gate-linux` image, container and volume are removed;
    a `not run` line is written as `not run: <reason>`, never a pass.
11. **The milestone ritual and the guardrails are standing policy.** `.planning/ops/MILESTONE-RITUAL.md`,
    `.planning/ops/GUARDRAILS-v0.6.md` and `.planning/ops/INDEX.md`. Read the index before asking the
    owner anything.
12. **The carried debt is booked, not silent (D-74).** Three rows are owed now — F-12 to Phase 25,
    `M-04`'s restated skip reason and the stale cost window to the opening commit. The other 31 keep
    their rows, their milestones and their reasons in the Deferred Items table. The `claims-exit.ids`
    mechanism is parked with its consumer named; Phase 28 is dropped with its reversal condition
    recorded; and the roadmap's TOOL-11 gate and falsifier are corrected by an appended note, not an
    edit of the archived record.

## Operator Next Steps

- Start the next milestone with /gsd-new-milestone

### v0.7.0 phase checkpoints (appended, newest last)

- **phase32-close — `lever-required`.** Priced **1.19** frozen; measured **2.06-2.08** hosted
  (`32-01` 1.81 = two TUs at `0.19 + 0.21` dev and `0.16` release local, plus 8 children at the measured
  `0.065` per child, times `1.675`; `32-02` 0.25 = 5 children per preset; `32-03` 0.02), so the milestone
  stands at **≈10.62 of the 5.6 hard ceiling = 189.6 %, room -5.02** with Phase 33 (0.08) still to run.
  Levers available **L1 + L2 + L3 = 1.25**, taken **none**: the whole set is 42 % of a breach that already
  exists, and **L2 is unavailable for correctness** (a dlopened DSO binds `fopen`/`stat` to libc, so
  `intercepted` would print 0 and W25 would be unprovable). The window this checkpoint divides by is the
  same 129-row file: `cpu_s 432 build_s 36 gate_s 144 test_s 108 total_s 156`, recomputed at the phase's
  own start commit `d5e10a8f`, not quoted. **The ceiling decision is the owner's one line at the milestone
  close** (D-58): reprice 5.6, or record the milestone as over and say so.

### Phase 33 boundary (appended 2026-12-01 at plan 33-01's close)

**Phase 33 is complete and v0.7.0 is closed.** `FE-03` is `Complete`; the milestone record is
`.planning/milestones/v0.7.0-MILESTONE-CLOSE.md`. The exit line, printed by the steps that own each
figure and not counted here:

- `frontend-decision=second-adapter-deferred:D13` — the bounded read returned `read-outcome:
  not-libretro-shaped` (an experimental C source API, not a frontend-facing module), and `D-13`'s own
  condition ("not before a real consumer exists") is what defers the adapter, not a preference. `D-79`
  records it with its reversal on the same row.
- `handoffs=10` — from `-- claims pass claims=29 provisional=28 handoffs=10`, counted from
  `data/expected/handoffs.ids`. `H30-1` is `handed-off`, `evidence: none`, never a phase exit criterion.
- `claims=29 provisional=28   # no phase of v0.7.0 can mint: no tag moves, no source is read into a tier, no handoff resolves`
- `gates=173 lines=505` (recomputed from `data/expected/important-gates.ids`), `sources=18`,
  `rights=23 rights-cleared=3`, `rights-pinned=5/5`, `docs=69`, `controls=420/420`, `steps=38/38`.

**The checkpoint word is `reprice`, and the reason it changed.** Phases 31 and 32 both read
`lever-required` because a lever existed and was taken inside the phase. The pre-committed set is now
exhausted for a measured reason — the remaining lever (in-process case execution) is 0.158-0.219 local
cpu-s **per case** and is a new mechanism, which `R17` refuses mid-milestone — so **no lever was taken and
no saving is claimed**. The milestone closes at **10.62 of the 5.6 hard ceiling (189.6 %, room −5.02)**
recomputed from its three measured terms (Phase 30 `4.62`, Phase 31 `3.94`, Phase 32 `2.06`), with Phase
33's own addition **owed** to the orchestrator's alternated measurement (frozen `0.08`, predicted `0.02`;
at the frozen figure the milestone closes at `10.70`, at the predicted one about `10.64`). Re-pricing the
ceiling is a standing constant (`D-58`) and an owner-level act; the close prints that one line.

**Release: `READY, NOT PUBLISHED: blocked by P8`** (the draft read and the publication act need `gh`; no
tag exists).

> **Superseded 2026-12-02 — released as `v0.6.0`, not `v0.7.0`.** The line above was written by the phase-33
> close and is kept as recorded. The release that cleared it carries the software version `0.6.0` (the next one
> after the last published `0.5.0`, D-80) and ships this milestone's work together with v0.6.0's; the tag is on
> the release-prep merge commit `4525884d` and the draft was read and published under P1–P8. The paragraph
> below is the close's own list of who owns each row: every row in it is now discharged except `H30-1`, the
> ceiling line (`D-58`) and the two hosted rows the next opening appends (lesson 30).

**The next owner of every open row** is in the close record's §3. In summary: the owner for `H30-1` and
for the ceiling line; the orchestrator for this milestone's push row, the `<stage2>` placeholders, PR and
issue triage, the ruleset read, the tag, the release publication and the alternated cost measurement; the
next milestone's roadmap re-triage for `TOOL-14` (`D-76`); a source-acquisition phase for the
`trade-press-teardown` class (`K1`/`D-66`); the owner may veto the pinned history disposition for
`7026f019dc`.

**Next opening:** `/gsd-new-milestone` — re-triage the roadmap and use the
acknowledged playability seed as an input before freezing upstream scope.

**Acknowledged at the v0.9.0 close (2026-12-03).** This dormant seed remains a
next-milestone input; the acknowledgment records the close choice without
changing the seed's status.

| Category | Item | Status | Deferred At | Milestone |
|----------|------|--------|-------------|-----------|
| seeds | SEED-261202-0ih — Make playability measurable with lightweight tests | dormant | 2026-12-03 | v0.9.0 |

**v0.11.0 accepted debt:** ORACLE-04 remains deferred as recorded in
`.planning/milestones/v0.11.0-ACCEPTED-DEBT.md`; the next milestone planner owns reopening it only
after the permitted independent candidate and required observations meet the documented reversal
condition.

| Category | Item | Status | Deferred At | Milestone |
|----------|------|--------|-------------|-----------|
| Evidence | ORACLE-04 and ORACLE-05 — independent reference | Displaced unstarted MAME proposal. Reopen only under the documented comparison conditions. | v0.12.0 visual scope amendment | Future milestone choice |
| Product | Natural controller defaults | Owner confirmed D-pad Up and Down. Player selection remains unresolved. Reopen when representative gameplay geometry is visible. | 2026-12-04 owner report | Controller defaults seed |
| seeds | SEED-261204-pqj — Make Intellivision games pick-up-and-play | dormant; reopen when representative gameplay geometry is visible and controller usability can be scoped | 2026-12-05 | v0.12.0 |
| seeds | SEED-261204-q8m — Investigate BurgerTime scene rendering and flicker | dormant; reopen on a permitted deterministic geometry witness or a distinct transition sequence with independent expected frames | 2026-12-05 | v0.12.0 |

**Acknowledged at the v0.16.0 close (2026-12-07).** Phase 55 fixed the current tracked
references that caused the initial path findings. The actual-history scan remains a release gate;
historical commits are not rewritten.

| Category | Item | Status | Deferred At | Milestone |
|----------|------|--------|-------------|-----------|
| Hygiene | Initial `hygiene-home-path` and `hygiene-history-home-path` findings from phase-owned text | acknowledged; current tracked references corrected | Phase 55 | v0.16.0 close |
| Hygiene | Publication-only history scan of actual repository commits | acknowledged; review separately before release, with no history rewrite | Phase 55 | v0.16.0 close |

## Current Position


Phase: Milestone v0.19.0 complete
Plan: —
Status: Awaiting next milestone
Last activity: 2026-12-10 -- v0.19.0 branch pushed; PR creation blocked by GitHub HTTP 500 (request ids E201:187C49:1A67C5C:4B4D12E:6B1ADC36 / D9EC:3F119D:1BA55BB:4F1E178:6B1ADBBA)


### Owner-visible checkpoint (D-110)

The post-fix libretro core (`sha256 6dfad34d…`, built 2026-12-09 21:24) was
installed into the owner's RetroArch on 2026-12-09; the previous core
(`abd14afe…`) is preserved as `ivs_retro_libretro.dylib.bak-2026-12-09b`.
The owner re-runs BurgerTime and reports whether the ladders render. Recorded
as a lead with `evidence: none` (D61-07), never as a claim.
