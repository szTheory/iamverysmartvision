# Phase 27: The Measured Set - Context

**Gathered:** 2026-11-29
**Status:** Ready for planning

<domain>
## Phase Boundary

Phase 27 builds the variant-profile probe once and runs every frozen prediction against the
machine, recording per field what moved and what did not. It is the milestone's point: the 29
`measurable` fields either produce a measurement row compared against their frozen prediction, or
are named `unmeasured` with the mechanism this tree lacks.

It moves no field's value in the shipped profile, no tag, digest, snapshot literal or golden, and
mints no claim:
`claims=29 provisional=28   # no phase of v0.6.0 can mint: no tag moves, no source is read, no handoff resolves`.

Exit line:

```
-- profile pass … measured=<n> differed=<k> unmeasured=<n> covered=4/4 live=<n> … partition=48/48
```

</domain>

<decisions>
## Implementation Decisions

### The probe and the canary

- **The 29-variant census is a throwaway LOCAL act, never a gate act.** Measured: generating 29
  variants costs **19.79 local user cpu-s ≈ 33 hosted**, 10–13× the phase's 2.74 line, because the
  memmap generator caps a root at **18 profiles** (`cmake/IvsMemmapTable.cmake:555-557`, "more than
  253 regions"; 14 regions per profile × 18 = 252) so 29 variants plus the base need **two batches**.
  The gate therefore regenerates **exactly one canary variant** (W20.1, C6) and the 29 rows are
  produced once, off the gate path, and committed. The local run is recorded with its commands and
  its measured cost, and charged to nothing. — **Reversibility:** costly — the rows are committed
  evidence and the canary is the only limb that re-reads a generated table, so the shape decides
  what a later generator change can silently falsify.
- **`cmake/IvsProfileVariant.cmake`** (build tree only) copies `data` into a scratch root (the four
  generators read `data/expected/input-bits.ids` through `ROOT`, so `data` must come along), writes
  one variant profile per requested field change (the id rewritten, one `fields.<f>.value` set to the
  prediction's `variant_value`), and runs the four generators **once per root** — they glob
  `data/profiles/*.json`, so N variants in one root cost one generator run each, not four per
  variant. Two roots (base+17, base+12) cover the 29.
- **The probe executables rebuild all four consumers.** Measured: the four generated includes are
  consumed by one core TU each (`memsys.c` → `ivs_profiles.inc`, `machine_input.c` →
  `ivs_ctrl_lines.inc`, `psg_regs.c` → `ivs_psg_params.inc`, `stic_params.c` →
  `ivs_stic_params.inc`), and rebuilding only one leaves `ivs_stic_params_get(1)` NULL. The
  `GEN_`/`CONSUMER core:<src>` shape in `tests/faults.cmake:202-212` is the idiom to extend to four
  consumers per probe, with the variant gen dir first on the include path. It lives under `tests/` or
  `cmake/`, **never `tools/`** (W20.2), and under the existing dev-only guard so release never builds
  it.
- **The canary is one variant, STIC family, built by `c-build`** (not `EXCLUDE_FROM_ALL`, so
  `cmake --build --preset dev` builds it) and run from `steps/profile.sh`. Its field is the one with
  the most unprobed dependents (the measured distribution is 18 STIC, 7 memmap, 4 psg, 0 ctrl). The
  step refuses a missing canary by name rather than trusting producer order.
- `covered=4/4` is read from the four generated includes' own `#define IVS_*_PROFILE_COUNT <n>u`
  compared to the scratch root's own glob count — two substrates, so a short table is reachable and
  `covered=3/4` is a real outcome. The existing `machine.create.tables-cover-registry` test is
  necessary but not sufficient: all four macros fall together if the memmap generator drops a row.

### What is measured, and what `live` means

- **`live` is a table diff against the base row, printed by the probe and pinned.** Measured: a
  variant whose mutation is dropped (value equal to the shipped one, or a typo'd field key) generates
  `rc=0` with a row identical to the base — the generators range-check nothing (the scoping pass's
  finding 3, reproduced). So `live` counts variants whose mutation was **found in the generated
  table**, and the canary's `live` can be 0, which is what makes the limb able to fail.
- **`live` gets its own pinned file** (`data/expected/profile-live.ids`: `<field> <variant-id>
  <member> <live 0|1>` plus its own count pin) rather than a change to the falsifier's frozen row
  schema: the falsifier's `variant=` field prints the **dependent id**, not the variant profile id
  (19 of 29 print `-`), and re-freezing a shipped contract is a W9 append with its own decision.
- **`measured` is a field count, not a key count.** The falsifier's `compared` counts keys
  (19×1 + 8×1 + 2×2 = 31) while `measured` can only be 29, so `measured` is derived from
  `data/profiles/measurements/*.json` ∩ the measurable set and printed beside `compared` — two
  different sources, so `measured=29` cannot be a restatement of `compared=31`.
- **The measurement row** is the pre-registered shape in `data/expected/profile-measurements-open.ids`
  (`{"field": "<id>", "rows": [{"id": "<dependent id or ->", "observed": "<token>"}]}`), with the pin
  flipped `rows 0` → `rows 29` in A10's commit. The probe's raw stdout is committed beside the rows
  (one file per variant) so "the row was copied from the probe" is checkable: the row alone cannot
  distinguish a measurement from a transcription.
- **`observable_expected`'s spelling is the probe's contract.** The profile spells hex as `$00FF`
  and the generated C emits `0x00FFu`; the probe renders to the prediction's spelling, or every
  hex-valued field is a permanent `differ=1` — a formatting exercise dressed as a finding.
- **`unmeasured` is honest, and it costs the title.** 0 of the 29 variants is refused by a generator
  (all 29 generate `rc=0`), but four `memmap.device.*.fill` fields have no public accessor
  (`ivs_mm_devices` is static) and are readable only behaviourally or from the generated text. A
  field with no committed accessor and no behavioural read is `unmeasured` with its reversal named,
  and TOOL-11's title condition requires `unmeasured=0` — so an honest `unmeasured>0` means the close
  prints `measured=<n> of 48` and says the title was not earned. That is the correct outcome, not a
  failure (K2).

### The comparison, the deviation and the stand-ins

- **A `differ=1` row is an appended deviation with its own commit** (A10): a new file naming
  `field=<id> predicted=<token> observed=<token> differ=1` and what it means; the frozen prediction
  is never edited, and the 29 pins still recompute (`profile-predictions-stale` silent) plus
  `git merge-base --is-ancestor <measurement> <deviation>` proves the append.
- **Two new in-step harness cases, no new control directory**: `variant-not-live` (a mutation dropped:
  generator `rc=0`, member identical to base → `profile-variant-not-live: <variant>/<member>` and
  `live=0`) and `probe-member-absent` (a probe naming a member absent from the variant table must be
  refused by name, not left as a compile error — a source-text/accessor-shape probe, not a build).
  `steps=38` and `controls=420` hold by construction.
- **The I14 sentence is printed at the exit and carried to the close**, and it is true by
  measurement: the falsifier's only I/O is the two committed directories, `cmake -E sha256sum` and
  `file(SIZE)` — no generator, no probe — so a later generator, value or range change can make a row
  false without the gate noticing.

### Cost and counts

- **Price from 2.590 cumulative and print the arithmetic.** Phase 26's checkpoint left **3.01** under
  the 5.6 ceiling; the frozen price for 27 and 29 is 2.88, so the spare is **0.13**. The canary's
  frozen 1.81 and the scoping pass's `delta_cpu(N=1)=1.71 local` (×1.675 = 2.86 hosted) disagree with
  each other — a defect to correct where it lives, in 27-01's own checkpoint, not to average.
- Measured at HEAD `231ca7dc`: `gates=166 lines=459 controls=420 steps=38 fields=155
  unknown-fields=48 profile-selftests=25`; window `cpu_s 432 / build_s 36 / gate_s 144` over 129 rows.
  I13's `167/449` is already superseded by measurement and the close records it (R15).
- The phase declares its own registry delta from the file, and the eleven toy mirrors move in the
  same commit as any row.

### Decided autonomously
- [Probe] Q: "Is the 29-variant census a gate act?" → Selected: "no — a throwaway local act with the rows committed" — measured 33 hosted cpu-s, 12× the line.
- [Probe] Q: "One generator run per variant or per root?" → Selected: "per root" — the generators glob the profile directory, so N variants in one root cost one run each.
- [Live] Q: "Can `live` be the generator's exit code?" → Selected: "no — a table diff against the base row" — measured: a dropped mutation and a typo'd key both generate rc=0.
- [Live] Q: "Change the falsifier's frozen schema to carry the variant id?" → Selected: "no — a separate pinned file" — re-freezing a shipped contract is a W9 append with its own decision.
- [Measured] Q: "Is `measured` the falsifier's `compared`?" → Selected: "no — a field count from the measurements directory" — `compared` counts keys (31) and would make `measured` a restatement.
- [Unmeasured] Q: "Is a field without an accessor measured behaviourally?" → Selected: "only if a committed read reaches it; otherwise `unmeasured` with its reversal" — a behavioural read that cannot be written down is not evidence.
- [Stand-ins] Q: "New control directory for the not-live case?" → Selected: "no — two in-step cases" — 0.10 against 0.31 and the controls are budgeted for 29.

### Claude's Discretion
The scratch root's exact layout, the probe executable's name and output format, and the two-batch
split of the 29 are the planner's, provided each batch's commands are recorded and the rows are
committed with their raw probe output.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `cmake/IvsPsgDacIndependence.cmake` — the copy-mutate-regenerate recipe (scratch root, one
  generator run per variant set, remove on exit).
- `tests/faults.cmake:202-212` — `GEN_`/`CONSUMER core:<src>` with the variant gen dir first on the
  include path; extend it to four consumers per probe.
- `tools/check/profile-predictions.cmake` — the falsifier: derives `member`, `predicted`, `differ`
  and the `<field>/<id>` key, prints `compared=`/`differed=`, and refuses a missing key.
- `data/expected/profile-measurements-open.ids` — the pre-registered row shape and its `rows 0` pin.
- `tools/check/steps/profile.sh` — the three-kind loop, the `profile_selftest_case` harness (25
  cases) and its count pin.
- `cmake/Ivs{Memmap,Psg,Ctrl,Stic}Table.cmake` — the four generators; the memmap 253-region cap.

### Established Patterns
- A measurement is a printed comparison; a count is read from a file; a pin has a `-stale` refusal.
- The gate is history-blind; ancestry is `review`-discharged with a recorded probe.
- Throwaway probes are legitimate and recorded as thrown away; nothing new enters CI.

### Integration Points
- `cmake/IvsProfileVariant.cmake`, the probe executables, `data/profiles/measurements/`,
  `data/expected/profile-measurements-open.ids` and `profile-live.ids`,
  `tools/check/profile-predictions.cmake`, `tools/check/steps/profile.sh` and its inventory,
  `data/expected/important-gates.ids` + its count pin, the eleven toy mirrors.

</code_context>

<specifics>
## Specific Ideas

- The census's commands and its measured local cost go in the phase record so a stranger can re-run
  it; the gate re-checks the rows by join and never regenerates more than the canary.
- `live=0` must be reachable, so the canary's `live` prints beside the census's count.

</specifics>

<deferred>
## Deferred Ideas

- The lookup, the deferred list and the close are Phase 29's.
- `deferred=0` stands from Phase 26; Phase 29 repeats it and names the 13 policy-refused and 6 inert
  fields as "this tree cannot measure" with their reversal conditions.
- D2 (`profile-dependents-inert-source` has no stand-in) and D1 (the consulted-count refusal) stay
  accepted debt rows.
- The 31 parked records-debt rows stay parked by name (R16, D-74).

</deferred>

## Appended note (2026-11-30, D-75): the canary is not run in the gate

**No line above is edited; one decision above is superseded.** The decision "The canary is one
variant, STIC family, built by `c-build` (not `EXCLUDE_FROM_ALL`, so `cmake --build --preset dev`
builds it) and run from `steps/profile.sh`" is superseded by **D-75** (`PROJECT.md`, Delegated
decisions; `.planning/research/v0.6.0-scoping-cost.md` §12). The canary measured **4.12 hosted
cpu-s** end to end against the **1.94** of room the 5.6 ceiling leaves, and the pre-committed lever
order L1–L6 is exhausted for a measured reason (the probe creates the machine by variant id, so the
variant must be in the memmap registry: two generators before any compile, 2.50 hosted). C6's debt
row is taken, never a pass:

    canary: not run: measured 4.12 hosted against the 1.94 of room the 5.6 ceiling leaves, with no lever in L1-L6 remaining

What stands from the decisions above, unchanged: the probe, `cmake/IvsProfileVariant.cmake`, the
committed name→read mapping, the two in-step cases (`variant-not-live`, `probe-member-absent`), the
29-variant census as a throwaway local act with committed rows, `live` as a two-substrate table diff,
`measured` as a field count, and an honest `unmeasured` that costs the title.

What this note replaces: the target moves out of the default dev build (`EXCLUDE_FROM_ALL`, the whole
chain), the manifest carries a declared state as a third column and this tree commits `not-run` with
its reason, the step prints that state and refuses nothing for it, `covered=4/4` is read from the four
real base includes against the base root's glob when the canary is not run, and the exit line carries
`canary=not-run` beside the I14 sentence's second half — the gate no longer re-reads a generated
variant table. Phase 27 prices at `0.93 + 0.13 = 1.06`; the milestone at `2.590 + 1.06 + 0.14 = 3.79`
under 5.6. The reversal is D-75's: a measured canary build delta ≤ 1.94 hosted, or an owner decision
to raise the 5.6 ceiling — an appended note, never an edit of the frozen text.
