# Milestone context: v0.8.0 "The Real Executive"

**Frozen upstream artifact.** Written 2026-12-02 at the v0.8.0 opening by the standing ritual of
`.planning/ops/MILESTONE-RITUAL.md`. It is the whole milestone's upstream set: why this milestone, the phase
shape, the decisions frozen before a plan is written, the verification strategy, the cost arithmetic, the
risks, and what it refuses. A phase planner invents none of it.

**Owner direction, 2026-12-02, verbatim in substance:** "set us up to do a proper milestone on this so that
we're not just doing a bunch of random one offs." The one-off that prompted it is recorded in
`.planning/ops/SMOKE-2026-12-02-retroarch.md`: a real RetroArch loads this project's module and runs frames,
the project's own content renders, and **three commercial cartridges load, execute 2 million ticks with no
fault, and draw nothing.** That is the gap this milestone exists to close.

---

## 1. Why this milestone, and what it is not

### The state it starts from

| fact | value | source |
|---|---|---|
| the host chain works | RetroArch 1.22.2 `dlopen`s the module, reads its A/V info, gets the system directory, runs `retro_run`, renders the project's own `lamp-tone` content (2 distinct colours), writes an 1112-byte savestate | the smoke record, measured |
| commercial content loads | `slot.exec.status ok` (8192 B), `slot.grom.status ok` (2048 B), `slot.cart.status ok`, `cpu.run_state running`, `cpu.fault_reason none`, 2,000,020 ticks | the runner, measured |
| commercial content draws nothing | the runner's own PPM is 1 distinct colour; the audio is 0 non-zero bytes of 144,204 | measured |
| **the fault is localized** | the EXEC boots and runs to `$1F79`, then transfers to **`$02D3`** (system RAM) instead of **`$5054`** — the cartridge entry it had already computed into `R3`. `$02D3` is the *value* of the word at `$1F7B` in the EXEC's own instruction stream | the spike, measured |
| **why the frame is black, mechanically** | `stic_state` reports `regs[0x20] = 0` on every sample while `frame_index` advances; `$0020` is the display-enable register, so the STIC produces frames with the display off | the spike, measured |
| what it is not | not the adapter, not the video conversion, not the `.ivsc` container, not the EXEC image (4096/4096 words equal), not the GROM (installed; `digest.images` moves with it), not the system directory | the spike, ruled out one at a time |

### What this milestone is

**Make commercial content boot the machine and draw a picture**, and make that statement checkable without a
single rights-bearing byte in the tree.

### What it is not

- **Not a compatibility claim.** A cartridge drawing a frame is not a cartridge being playable, and this
  milestone mints at most one `provisional` claim whose wording says exactly what was observed.
- **Not a host, an installer or a release of anything but source.** `prefix-files=11` stays unmoved, the
  module stays build-only, and nothing is installed.
- **Not a second frontend, an importer of other people's formats, or a shader/overlay/UI milestone.**
- **Not a re-measurement of the machine.** No tier moves; no source is read into a tier.

---

## 2. The lens fan-out, and the one recommendation auto-selected

Five lenses, run by the orchestrator against the tree and the records (the ritual's step 3; the dispatch path
was not used because it has timed out on this repository three times and the context here is the orchestrator's
own measurements).

| lens | what it says the next milestone is | verdict |
|---|---|---|
| **product / integrator** | the only thing standing between this project and a person using it is that no commercial cartridge draws. Every host-layer piece already works and is measured | **chosen** |
| **technical / architecture** | the fault is one control transfer in the CPU's execution of the EXEC, already localized to `$1F78-$1F7C` with the registers on record. It is bounded, it needs no new mechanism, and it is exactly the kind of defect a vector test exists for | **chosen** — this is what makes the milestone small enough to be honest about |
| **QA / evidence** | the fix is provable **without** the owner's images: a `cp1610` vector for the sequence, plus a committed synthetic program that reproduces the boot contract. The operator run is a handoff row whose precondition is a printed figure (W27) | **chosen** — the milestone is gate-able |
| **rights / security / devops** | the images stay in the ignored `refs/` tree; no byte, no digest and no path of them enters a tracked file. A raw-cartridge reader (if taken) needs its own rights row before it exists (W12.1) | **constrains** the phase shape |
| **cost** | the hosted CI figures are recorded automatically and cost nothing to keep, but the *budget/ceiling/checkpoint-word* apparatus built on top of them has been over its line for three milestones and produced no decision the owner wanted. **The owner retired it on 2026-12-02 (D-86).** | **constrains** nothing; the only surviving rule is that a run which gets slow gets one look |

**Recommendation, auto-selected: v0.8.0 "The Real Executive".** Named for what is missing — the Executive ROM
is the thing the machine has never actually run.

**Rejected, with the reason each lost** (re-triage, not append):

| candidate | why it lost now |
|---|---|
| *A playable original program, end to end* | it would produce a demo, not compatibility, and needs two gate renegotiations (a new golden, a committed `.ivsl` that policy forbids). The real-EXEC path is strictly higher value **because the fault is now localized** |
| *The reader cartridge (D10 kit)* | unchanged gate: an owner act that has never been performed, and an instrument that cannot be validated without the hardware it measures |
| *Variant profiles* | per-image rights review; PAL has no evidence at all. Nothing about it got cheaper |
| *Content formats with persistence* | larger than one milestone, rights-gated per format, and it reverses OQ8 |
| *Every Unknown Measured, part two* | v0.6.0 left `deferred=0`; there is no measurable remainder |
| *A shipped host (D-49 reversal)* | owner instruction required; it moves the eleven-file prefix and puts the trademark in a binary |
| *Evidence and record debt alone* | deleted as a candidate at the v0.7.0 opening and still assigned, not chosen |

**Stop condition reached:** a sixth lens (performance, fuzzing) does not change the recommendation, because the
milestone cannot measure a workload that does not yet draw a frame. Recorded rather than run.

---

## 3. The upstream scoping pass (five decision points, frozen)

### 3.1 Phase decomposition and sequencing

| # | Phase | Exits with | Droppable |
|---|---|---|---|
| **34** | **The Control Transfer** | a `cp1610` vector that **fails first** on the exact sequence `$1F78-$1F7C` (`0200 0004 0100 02D3`, `R3=$5054`, `R5=$1F7C`) and passes after the fix; a committed synthetic program that transfers to a known address; and a recorded answer to the one question the spike left open — **decode or corruption** | no |
| **35** | **The Operator's Cartridge** | a host-side reader that takes the operator's own raw cartridge file and hands the core the bytes it needs, with its rights row landed **before** the first line of it (W12.1), replacing `refs/ra/mkivsc.py`; the eleven-file prefix unmoved and the reader a non-member | **yes — C11** |
| **36** | **The Boot Contract** | the EXEC reaches its display-enable write: the operator run prints `stic.regs20-display=1`, and every cause found on the way is either a named test or a recorded gap with its owner | no |
| **37** | **The Picture** | the runner's own PPM for operator content reports `distinct-colours>1` on a named frame index, and `H31-1` (a person sees a picture in their own RetroArch) is a handoff row with `evidence: none` whose precondition is that printed figure | no |
| **38** | **The Close, the Claim and the Release** | one `provisional` claim in the only allowed wording with its condition on the same line, the rights record for the operator images, the archive, and the release decision line | no |

**Why 35 sits between the fix and the contract:** the boot contract is found by iterating operator runs, and
iterating through a throwaway Python wrapper is exactly the friction the owner named. It is droppable because
the contract can be found with the wrapper if the cost line says no.

**Why 37 is separate from 36:** "the display is enabled" and "a picture appears" are different observations,
and the project's whole method is that a state and a picture are not the same evidence. Phase 36 can pass with
a black-but-enabled screen; Phase 37 is the first phase that must produce colours.

### 3.2 Gate cost and evidence durability

- **No new gate step.** `steps=38` is a standing invariant and this milestone does not move it. Every new
  check is an **id** inside an existing step: `cp1610` vectors, `runner-process` cases, `pkg`/`release`
  absence cases.
- **`faults=238`, `goldens=29`, `controls=420`, `prefix-files=11`, `binaries-listed=0` are standing
  invariants.** A new fault or control is allowed only if the milestone retires one, and the plan must say
  which and why.
- **Every new capability ships with a must-fail control and a liveness guard** (the standing shift-left
  rule). The vector in Phase 34 is itself the must-fail proof: it is committed **red**, in its own commit,
  before the fix.
- **Evidence durability:** every exit figure is printed by a step that computes it. No figure in this
  milestone's records is quoted from another record.

### 3.3 Rights, format and packaging policy

- **Operator images live only in the ignored `refs/` tree.** No byte, no digest, no path inside the tree, no
  fixture, no golden, no case. A cartridge may be **named by title** in a record (a reader needs to know which
  one was tried); nothing else about it may be written down.
- **The gate's oracle is never an operator image.** It is a committed synthetic program that reproduces the
  contract the EXEC exercises. W30 makes that a rule.
- **If Phase 35 is taken**, the raw-cartridge reader gets a rights row **before** its first line:
  `data/rights/raw-cartridge-reader.json`, class `format`, `taken: "nothing"`, `tokens: []`, basis the decision
  row that authorises it. The format is "the operator's own file, 16-bit big-endian decle dump, read at run
  time"; nothing of any cartridge is committed, and the reader is build-only — not installed, not an archive
  member, not a release asset.
- **Packaging is unmoved:** `prefix-files=11`, `binaries-listed=0`, and the reader is a non-member with an
  absence case in `release-assets` if it is taken.

### 3.4 Verification strategy

| what | how | where |
|---|---|---|
| the control transfer | a `cp1610` vector committed **red**, then green; the same sequence also driven by a committed synthetic program | gate (`cp1610`, `runner-process`) |
| the boot contract | a printed state figure (`stic.regs20-display=1`) from the runner on operator content | orchestrator run, recorded; **not** a gate step |
| the picture | the runner's PPM colour count on a named frame index | gate id on committed content, plus an orchestrator run on operator content |
| the person's own check | `H31-1`, a handoff row with `evidence: none` and a gate-checked precondition | `docs/handoffs.md` |
| the RetroArch smoke run | **throwaway**, kept in `refs/ra/`, never in CI | the orchestrator, at each phase boundary |

**The must-fail rule, stated for this milestone:** every fix in it is preceded by a check that fails for the
reason the fix removes, and that check is committed before the fix. A fix whose test was written afterwards is
not evidence.

### 3.5 Downstream guardrails and autonomous execution

`GUARDRAILS-v0.8.md` carries the v0.7.0 rows forward by citation and adds:

- **W29** — a fault localized to an instruction sequence is fixed with a vector that fails first. The run
  passing is not the evidence; the vector is.
- **W30** — an operator's image is never a gate input. The gate's oracle is a committed synthetic program
  reproducing the contract; the operator run is a handoff row whose precondition is a printed figure.
- **W31** — a boot is measured by **state** (the display-enable bit is set), never by the absence of a fault.
  This core reports `fault_reason none` while executing `FFFF` for ever, and the smoke record proves it.
- **I18** — no new gate step, fault, golden or control without a named retirement.
- **C10** — **retired 2026-12-02 (D-86).** There is no per-milestone cost budget, no checkpoint word and no per-phase cost line. `tools/ci-record.sh` keeps appending a row per hosted run because it is free and it is the only record of how long the gate takes; a run whose `total_s` exceeds 300 s gets one review, and that is the whole rule.
- **R19** — an operator-supplied format reader gets its rights row first, is build-only, and is never an
  archive member.

The close follows `MILESTONE-RITUAL.md` §7 unchanged, including the clean-state reconciliation.

---

## 4. Frozen decisions

| id | decision | reversal evidence |
|---|---|---|
| **D-81** | **The milestone's goal is "commercial content boots and draws", and the acceptance oracle is a state figure plus a colour count, never a compatibility label.** Phase 36 exits on `stic.regs20-display=1`; Phase 37 on `distinct-colours>1` at a named frame index. A cartridge reaching those two figures is *not* playable and the records must not say it is | a milestone that can measure playability (input, progression, audio) end to end; or an owner instruction to state a compatibility label, which would need its own claim tier |
| **D-82** | **The EXEC's control transfer is fixed as a CPU defect, not worked around in the adapter or by patching the image.** The vector test is the deliverable and the answer to "decode or corruption" is recorded, not inferred. No adapter shim, no image patch, no "skip the boot" | the sequence decodes correctly in isolation, the register is corrupted earlier, and the real defect is upstream — which the phase then records as its own finding rather than widening the fix |
| **D-83** | **The operator's images stay in the ignored `refs/` tree, and the milestone's gate never reads them.** The smoke harness is throwaway; the gate's oracle is a committed synthetic program. A cartridge may be named by title in a record and nothing else about it may be written down | an owner decision to commit a redistributable image with documented permission — a rights decision, not a phase |
| **D-84** | **The raw-cartridge reader (Phase 35) is build-only and droppable.** It exists to remove the owner's setup friction, not to become a format surface: no `.cfg`, no bank switching, no Intellicart/CC3/JLP, no persistence, and nothing about it is installed or shipped. Dropped by C11 if the cost line says so | a milestone that takes content formats seriously (FMT-02/FMT-03), which needs its own rights review per format and reverses OQ8 |
| **D-85** | **This milestone mints at most one `provisional` claim, and only if Phase 37 passes.** Its wording is the project's only allowed form for this tier — "boots and draws a picture for the operator's own cartridge on the operator's own images, for the named profile" — with the condition on the same line. `measured-hardware` stays unreachable; `CL-0002` remains the only `established` claim | a physical measurement (D10) or a second independent oracle; neither exists |

---

## 5. Cost: measured, not budgeted (D-86, owner decision 2026-12-02)

**The owner retired this apparatus, and the reason is worth keeping in the record:** it was ceremony. The
number is hosted CI CPU-seconds — how much compute GitHub burns running this project's gate for a milestone.
It is not the owner's machine and it was never a decision they wanted to make. For three milestones the records
carried a `5.6 hard ceiling`, a `21 hosted cpu-s allowance`, three checkpoint words and a standing
`reprice` decision, and the only effect was a paragraph in every close that changed nothing.

**What survives, and why:** `tools/ci-record.sh` keeps appending one row per hosted run to
`.planning/ci-runs.tsv`, because the row is free, it is written by a tool rather than by an agent, and it is
the only record of how long the gate takes and whether it is getting slower. **One alarm:** a run whose
`total_s` exceeds **300 s** gets a single look at what changed. That is the whole cost rule.

**What is gone:** the ceiling, the allowance, the checkpoint words (`discharged-within-allowance` /
`reprice` / `lever-required`), the pre-committed lever order, the per-phase cost line, and any owner decision
about re-pricing. No phase prints a cost line. No close prints one. `D-58`'s ceiling is retired by `D-86`, and
the historical entries that cite it stay exactly as written, because archives are append-only.

**What this does not license:** unbounded gate growth. `steps=38`, `faults=238`, `goldens=29`, `controls=420`
stay stated invariants for their own reasons (I18: a new mechanism has to retire one), and the gate's wall time
is still visible in the rows if it ever regresses.

## 6. Risks, each with its mitigation

| risk | mitigation |
|---|---|
| **the fix is not where the spike says** | Phase 34's first task is the vector that reproduces the transfer in isolation. If it passes, the register was corrupted earlier and the phase's own finding says so; the phase then follows the corruption rather than widening the patch (D-82) |
| **the boot needs many causes, not one** | Phase 36 is explicitly a *loop*: each cause becomes a named test or a recorded gap. The phase exits on one state figure, not on "it looks right" |
| **a picture needs the GROM's gated window, which has never been exercised** | the spike established that `$3000-$37FF` is `gate=gmem` and reads undriven while the display is off. Phase 36's display-enable figure is the precondition for the GROM window; if the picture needs more, it is a named cause in Phase 37 |
| **the operator images make the milestone unrepeatable for a stranger** | D-83 and W30: the gate's oracle is committed and synthetic; a stranger can run the whole gate and every phase exit except the two operator figures, and those two are printed as figures, not as prose |
| ~~the cost line is already breached~~ | retired: §5, D-86. There is no cost line to breach |
| **scope creep into "make it playable"** | D-81 and D-85: the milestone's words are "boots and draws", the claim is one `provisional` row with its condition, and every host-layer feature is on the refusal list |

---

## 7. What this milestone refuses

| Refused | Why |
|---|---|
| Any compatibility label, percentage, or the word "playable" outside its claim tier | D-81, D-85, W14′ |
| A real-RetroArch lane in the gate, or a screenshot comparison as a phase exit | W27/W30 — it needs a GUI; it is a handoff row with a gate-checked precondition |
| A committed EXEC, GROM, cartridge, digest or path of the operator's images | D-83, R3, D-11 |
| An adapter shim, an image patch, or "skip the boot" as a way to a picture | D-82 |
| A new gate step, fault, golden or control | I18; `steps=38 faults=238 goldens=29 controls=420` |
| `.cfg`, bank switching, Intellicart/CC3/JLP/LTO, persistence, a content database | D-84, FMT-01..03, OQ8 |
| Installing or shipping the module, the `.info`, the reader or any host | D-35/D-48/D-49; `prefix-files=11` |
| A second frontend adapter | D-13 — no named consumer exists; `D-79` deferred it on its own condition |
| Input, progression, audio or playability measurement | D-81 — a different milestone with a different oracle |

---

## 8. Where the record of this milestone starts

The closing tree of v0.7.0, recomputed at `a106feb6` and unchanged by this document:

```
gate: PASS steps=38/38 controls=420/420 gates=173 lines=505 goldens=29 faults=238/238
      controls=420/420 prefix-files=11 binaries-listed=0 claims=29 provisional=28
      handoffs=10 rights=23 rights-cleared=3 rights-pinned=5/5 sources=18
      tests-expected=5160 tests-executed=5154 tests-missing=0 docs=69 ci-runs=138
```

**Release:** `v0.6.0` published 2026-12-02 on `4525884d` (`D-80`: the software version follows the last
published one, never the milestone label). **The next release this milestone may cut is `0.7.0`.**
