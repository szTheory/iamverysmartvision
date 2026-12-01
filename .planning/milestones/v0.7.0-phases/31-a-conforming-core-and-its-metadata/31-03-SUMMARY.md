---
phase: 31-a-conforming-core-and-its-metadata
plan: 03
subsystem: records
tags: [fe-01, a12-third-third, w12-1, w16, w22, w28, i15, i16, i7, d-78, libretro-abi, libretro-input,
       container-gate, gmon-start, cost]

# Dependency graph
requires:
  - phase: 31-01
    provides: the four ids files (25 / 13 / 61 / 31 rows at this plan's start commit), the two
      non-gate-step comparison scripts, and the `MODULE` the four exit tokens are printed about
  - phase: 31-02
    provides: the four `runner-process` pin cases and their three `judge` stand-ins, whose ids are the
      three registry rows' `mutant` mechanisms, and the four `# -- libretro-*` TAP comment lines the
      phase's exit line is assembled from
  - phase: 30-02
    provides: the history pin whose `scanned-through=e7db6980` is the W28 phase-boundary baseline, and
      the incremental limb (`release-readiness.sh --history-incremental`) that prints `new=0`
provides:
  - data/rights/libretro-core-info.json — the rights row the Phase 32 `.info` will need, landed first
  - three `mutant` registry rows under two new gate names (`libretro-abi`, `libretro-input`),
    `gates` 169 -> 171 and `lines` 499 -> 502, recomputed
  - `FE-01` `Complete` in the same commit as its rows, with its four exit tokens re-counted
  - the eleven toy registries, the ten toy count files, the count-stale `EXPECT` and the two toy
    requirement records moved in that one commit, each figure recomputed from its own tree
  - the appended A13 correction in `GUARDRAILS-v0.7` §1.4 and the roadmap's phase record
  - the container gate's first Linux run of this phase — and the defect it found (`__gmon_start__`)
affects: [32 (the `.info` lands with its rights row already in place; the input table is here, not
          there), 33 (the handoff row and the close), the phase checkpoint (whose word is
          `lever-required` and whose price this phase did not meet)]

actuals:
  tokens: 17894    # chars/4 over the realized diff: 71,579 chars of diff from plan_head_before through
                   # this SUMMARY (36,675 committed code+records before it, 34,904 of records after)
  tasks: 3
  commits: 6       # 2bca27f9 rights row, 1797de85 rows+FE-01+mirrors, 389c9403 guardrails+roadmap,
                   # 1b994667 the __gmon_start__ fix, c5d2772d the A13 note reflow, and the records
                   # commit that carries this file
  plan_head_before: 88706f83922f5126933864ec375f99afad30d57b
  plan_head_after: the records commit that carries this file (a commit cannot name its own sha)

tech-stack:
  added: []
  patterns:
    - "an accepted requirement and its registry rows are ONE commit because the step derives the
      accepted set from the traceability table and refuses both directions — proved live, not asserted:
      a lost row is `important-gates-count-stale` with both numbers printed, a lost set of rows is
      `important-gates-complete-uncovered: FE-01`, and a Pending requirement under a landed row is
      `important-gates-unknown-id: line <n>`"
    - "a rights row is written BEFORE the artifact it governs, and an empty token array is a recorded
      answer: the field names it would otherwise refuse are governed by the `libretro-abi` row, which is
      cleared, and a non-empty list would make one row refuse what another clears"
    - "every toy mirror is recomputed from ITS OWN registry with the count file's header command; the
      eleven trees disagree with each other by design, so a copied figure is a finding"
    - "the container gate is an oracle, not a formality: the only defect in this phase's own contract
      that the host gate could not see was found by it"

key-files:
  created:
    - data/rights/libretro-core-info.json
    - .planning/phases/31-a-conforming-core-and-its-metadata/31-03-SUMMARY.md
  modified:
    - data/expected/rights.ids
    - docs/RIGHTS.md
    - data/expected/important-gates.ids
    - data/expected/important-gates-count.ids
    - data/expected/libretro-imports.ids
    - the eleven toy registries, the ten toy count files, the count-stale EXPECT
    - tools/check/controls/_good/tree/.planning/REQUIREMENTS.md and
      .planning/milestones/v0.1.0-REQUIREMENTS.md
    - .planning/REQUIREMENTS.md
    - .planning/ROADMAP.md
    - .planning/ops/GUARDRAILS-v0.7.md

decisions:
  - "the rights row's `source` is SRC-libretro-api-docs, not null: a `cleared` row with a null source is
    `rights-source-missing` (measured), and the field names this row covers are described by the same
    Libretro Docs page the `libretro-abi` row cites"
  - "the W28 phase-boundary instrument is `release-readiness.sh --history-incremental`, not the full
    `hygiene.sh --history` the plan named: the full scan is documented as release-only and costs
    6,927.64 local cpu-s"
  - "`__gmon_start__` is a UNION ROW in the import allowlist, never a narrowed case: the paragraph above
    it already named the crt's four weak stubs and wrote three"
---

# Phase 31 Plan 03: The Records, the Rights Row and the Exit Line Summary

Three `mutant` registry rows under two new gate names cover `FE-01`, which leaves `Pending` for
`Complete` in the same commit; the rights row the Phase 32 `.info` will need lands before the artifact;
and the phase's exit line is printed from the gate's own TAP file with every figure re-counted.

## The phase's exit line, printed as written

```
libretro-abi exported=25/25 extra=0 missing=0 libretro-imports allowed=14 outside=0 libretro-abi-shape 61/61 libretro-input mapped=31/31 unmapped=0
```

Assembled at the start commit of the final gate run (`c5d2772d`) by reading the four `# --` comment
lines out of `build/gate/dev/runner-process.txt` and stripping the `# -- ` prefix, then compared
character for character with a string built in the same shell from the four ids files:

| token | figure | re-counted from | command |
|---|---|---|---|
| `libretro-abi exported` | **25/25** extra=0 missing=0 | `data/expected/libretro-symbols.ids` | `awk '!/^#/ && NF' … \| wc -l` |
| `libretro-imports allowed` | **14** outside=0 | `data/expected/libretro-imports.ids` | same |
| `libretro-abi-shape` | **61/61** | `data/expected/libretro-abi-shape.ids` | same |
| `libretro-input mapped` | **31/31** unmapped=0 | `data/expected/input-bits.ids` | same |

`allowed` reads **14** and not the 13 that `31-02-SUMMARY.md` records, because this plan added one row
to that file (deviation 6 below). The 31-02 figure stays a true statement about `de1218d6`.

The module itself, in the same gate run: `# -- libretro-frame frames=1 audio=801 api=1` — it dlopens and
delivers a frame.

## The counts, each read from its own file

| count | file | at `88706f83` | here | arithmetic |
|---|---|---|---|---|
| `gates` | `data/expected/important-gates.ids` (distinct names) | 169 | **171** | +`libretro-abi`, +`libretro-input`, recomputed after the append |
| `lines` | same (data rows) | 499 | **502** | +3 `mutant` rows |
| `rights` | `data/rights/*.json` (selected rows) | 21 | **22** | +`libretro-core-info` |
| `rights-cleared` | rows whose disposition is `cleared` | 1 | **2** | +`libretro-core-info` (basis `D-78`) |
| `rights-pinned` | `data/expected/rights-pinned.ids` | 4/4 | **4/4** | unmoved: the new row's token array is empty |
| `tests-expected` | the ids inventories × two presets | 5140 | **5140** | unmoved here; the `+14` was 31-02's `7 × 2` |
| `steps` | gate pass line | 38 | **38** | I15 |
| `controls` | gate pass line | 420 | **420** | I15 |
| `faults` | gate pass line | 238 | **238** | I15 |
| `goldens` | gate pass line | 29 | **29** | I15 |
| `prefix-files` | `data/expected/pkg-install-files.ids` | 11 | **11** | I16 |
| `binaries-listed` | gate pass line | 0 | **0** | I16 |
| `handoffs` | gate pass line | 9 | **9** | the `H30-1` row is Phase 33's |
| `claims` / `provisional` | `data/expected/claims.ids` | 29 / 28 | **29 / 28** | W14′: no phase of v0.7.0 can mint |

**The `gates`/`lines` move, recomputed and not incremented:**
`awk '!/^#/ && NF { n++; x[$1]=1 } END { for (y in x) ng++; print ng, n }' data/expected/important-gates.ids`
→ `171 502`, and `data/expected/important-gates-count.ids` carries `gates 171` / `lines 502` with the
command and the move recorded in its own header block.

**The eleven toy mirrors, each recomputed from its own registry** (the trees disagree with each other by
design, so no figure below is a copy of the `_good` tree's):

| toy tree | registry | after this plan |
|---|---|---|
| `_good/tree` | `data/expected/important-gates.ids` | **60 / 64** (was 59 / 63) |
| `important-gates-bad-req-phase5` | overlay | **60 / 65** (was 59 / 64) |
| `important-gates-bad-req-phase6` | overlay | **60 / 65** (was 59 / 64) |
| `important-gates-count-stale` | overlay, **no count file** | **60 / 63** (was 59 / 62) |
| `important-gates-req-uncovered-phase5` | overlay | **60 / 63** (was 59 / 62) |
| `important-gates-req-uncovered-phase6` | overlay | **59 / 63** (was 58 / 62) |
| `important-gates-req-uncovered-phase7` | overlay | **59 / 63** (was 58 / 62) |
| `important-gates-uncovered-gate` | overlay | **60 / 63** (was 59 / 62) |
| `important-gates-unknown-id` | overlay | **60 / 65** (was 59 / 64) |
| `important-gates-unknown-id-phase5` | overlay | **60 / 65** (was 59 / 64) |
| `important-gates-unknown-id-phase6` | overlay | **60 / 65** (was 59 / 64) |

One toy line per registry, appended at the END (`toy-libretro control toy-control FE-01`) because two
controls' `EXPECT` names a line number; one `| FE-01 | Phase 31 | Complete |` row in each of the two toy
requirement records; and one recomputed count line per count file. The count-stale control's `EXPECT`
literal moved on **both** sides and its **difference was re-derived from both files** rather than
trusted: printed **63** (its own overlay registry) against expected **64** (the `_good` pin it inherits)
— difference **1**, which is the control's whole defect.

## The two refusal directions, proved live rather than asserted

Every limb below ran on a scratch copy of the tree, not on this one.

| direction | tree state | token it printed |
|---|---|---|
| rows + `FE-01` together | this tree | `-- important-gates pass gates=171 lines=502` |
| ONE of three rows lost | scratch | `-- FAIL important-gates-count-stale: lines (printed 501, expected 502)` |
| ALL three rows lost | scratch | `-- FAIL important-gates-complete-uncovered: FE-01` |
| rows landed, `FE-01` still `Pending` | scratch | `-- FAIL important-gates-unknown-id: line 1230` (and 1231, 1232 — the three rows' own lines) |
| page row dropped | scratch | `-- FAIL rights-doc-row: libretro-core-info` |
| ledger row deleted (`git rm` shape: file AND its filelist line) | scratch | `-- FAIL rights-id-missing: libretro-core-info` |

The first two of those are the reason `FE-01`'s status and its rows cannot land apart, and the third is
the reason the count pin exists: one lost row is invisible to the coverage rule when its siblings still
name the requirement, and the pin is what refuses it.

## Verification

**The gate, under both shells, on the final tree** (`c5d2772d`):

```
sh tools/gate.sh   → gate: PASS steps=38/38 controls=420/420 faults=238/238 goldens=29
                     gates=171 lines=502 rights=22 rights-cleared=2 prefix-files=11
                     binaries-listed=0 handoffs=9 claims=29 provisional=28 tests-expected=5140
dash tools/gate.sh → gate: PASS (the same figures)
```

The two logs are **byte-identical** after normalising the three timing families (`step-time`,
`gate-time`, `gate-cpu`): `diff` of the normalised logs is **0 lines**, and those three families are the
only difference in the raw logs. `sh -n tools/gate.sh` and `dash -n tools/gate.sh` are both clean.

**Hygiene (W15, W21, W28):** `-- hygiene pass mode=tree hygiene-files=3340 hygiene-selftest=3/3`, and the
tree is clean (`git status --porcelain` empty) with that pass line.

**The history scan, compared to the pin's baseline and never to a count (W28):**

```
history findings: 0 (accepted 0, new 0)
history-scan=incremental baseline=e7db698000 scanned=33 new=0
```

The full `hygiene.sh --history` is recorded as **`not run: release-only by its own header`**. Its
documentation in `tools/release-readiness.sh` says it "takes minutes and belongs to the release, never to
an executor" and records its cost as 6,927.64 local cpu-s over 1,063 commits; this plan ran the
incremental limb the same file documents as "the PHASE-BOUNDARY limb of W28" instead. A start was made
and abandoned after the tool timeout, so no partial result is quoted as evidence.

## The container gate (W16) — it ran, it failed, and the failure was the phase's own

This is the phase's last plan to change gate-visible data, so it owed the Ubuntu leg. Docker was
available (`docker info` clean), the host is arm64 and `GATE_LINUX_PLATFORM` defaults to `linux/amd64`,
so the run is emulated and slow.

**First run — FAIL, and it is the finding of this plan:**

```
not ok 139 runner-process.libretro.exports
# libretro-exports: -- FAIL host-symbols-import: __gmon_start__
# -- libretro-abi exported=25/25 extra=0 missing=0
# -- libretro-imports allowed=13 outside=1
not ok 140 runner-process.judge.libretro-symbols
gate: FAIL steps=36/38 controls=420/420 ... cc=GNU c-presets=2
```

Both presets, both the case and its judge stand-in. `crtbeginS`/`crtendS` emit `__gmon_start__`
`weak undefined` into every ELF shared object, and Mach-O has no such stub, so the host gate could never
have seen it. `data/expected/libretro-imports.ids` is a union across the two gate platforms that is only
ever subtracted, and the paragraph listing the GNU runtime's four weak stubs already **named** this one
("the profiling startup hook") while writing three rows: the row was missing, not the reasoning. One row
added, `allowed` 13 → **14** recomputed from the file, `outside=0` on both host presets (deviation 6).

**Second run — PASS:**

```
gate-env ncpu=8 cc=GNU-13.3.0
gate: PASS steps=38/38 controls=420/420 faults=238/238 goldens=29 gates=171 lines=502
            rights=22 rights-cleared=2 prefix-files=11 binaries-listed=0 tests-expected=5140
            tests-missing=0 handoffs=9 claims=29 provisional=28
gate-linux: exit 0
```

The container leg's `-- FAIL` list is empty; `gate-time total=600`, wall 881 s. The log was copied out of
`build/gate-linux.log` before anything else. The container `ivs-gate-linux`, its volume `ivs-gate-linux`
and the `ubuntu:24.04` image it pulled are **removed**: `docker ps -a` and `docker volume ls` hold no
`ivs-` resource and the image is untagged. Two environment differences between the legs are recorded and
not defects: `archive=sha256` on the host against `archive=members` in the container (the `git archive`
form available), and `core-imports=5` against 7 (the toolchain's own lowering).

## Measured cost — 0.02 hosted cpu-s, and the phase did not meet its price

The plan predicted **0.15 hosted**. This plan adds no case and no step: it is three pure checkers re-run
and 33 mechanical file edits. The priced limb is therefore the three checkers, measured with the
alternated protocol (`/usr/bin/time -p`, user+sys of the child, three pairs, at the start commit in a
detached worktree and again on this tree):

| checker | before (local cpu-s, 3 pairs) | median | after (3 pairs) | median | delta |
|---|---|---|---|---|---|
| `manifests.sh` | 0.12 / 0.13 / 0.13 | 0.13 | 0.12 / 0.12 / 0.13 | 0.12 | −0.01 |
| `text.sh` | 0.87 / 0.77 / 0.75 | 0.77 | 0.78 / 0.72 / 0.82 | 0.78 | +0.01 |
| `important-gates.sh` | 0.15 / 0.13 / 0.14 | 0.14 | 0.15 / 0.15 / 0.15 | 0.15 | +0.01 |
| **total of medians** | | **1.04** | | **1.05** | **+0.01 local → 0.02 hosted** |

The whole-gate protocol **cannot resolve this plan's addition** and is recorded for honesty rather than
priced at: three gate runs at 140 s / 147 s / 140 s wall reported 375.61 / 408.42 / 413.88 local cpu-s,
a spread of 38 cpu-s against a 0.01 change. The three-checker pair values above are the number charged.

**The phase's charge against its frozen price:**

```
1.31 (31-01, predicted 0.30) + 2.61 (31-02, predicted 0.55) + 0.02 (31-03, predicted 0.15) = 3.94 hosted
3.94 / 1.63 = 2.42x the frozen price
3.94 - 0.98 = 2.96 over the room the milestone had left at this phase's start
milestone: 4.62 (Phase 30) + 3.94 = 8.56 of the 5.6 ceiling = 152.9 %, room -2.96
```

**The checkpoint's word is `lever-required`, and this phase did not land inside its price.** The record
says so plainly rather than implying otherwise. Both causes are measured, not guessed: 31-01's duplicate
compile of `runner/frame_export.c` (1.60 local cpu-s per dev build, removed by one shared `OBJECT`
library, 3.74 → 1.31) and 31-02's twelve child spawns per preset where the plan priced eight (2.61
against 0.55). 31-03 came in under its own prediction because it added no case, which is also why it
cannot pay for either overrun. The levers that would have to be taken are named in
`.planning/CI-EFFICIENCY.md` ("2026-11-30 — Phase 30 close").

## Tier ceiling, and the two sentences the scoping record requires

Every artifact this plan produced is evidence tier **`none`**: a registry row, a rights row, a metadata
page and a roadmap entry are records about this tree, not evidence about a machine.

```
claims=29 provisional=28   # no phase of v0.7.0 can mint: no tag moves, no source is read into a tier,
                           # no handoff resolves
```

**A names-only pin is not an ABI conformance check** (W24). The export set and the import set are name
sets; the shape pin is a cell-by-cell comparison of this project's own declaration against this
project's own printer. None of the three says anything about a frontend.

**An adapter passing its own harness is not a compatibility claim.** The harness is this project's,
written by the same author as the adapter; agreement between them is deterministic repeatability at
best, and it is not an independent oracle. `installed-host-behavior`, `playable-guest-progress` and
`measured-hardware` are all unreachable from anything in this phase.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] A `cleared` rights row cannot have a null source**
- **Found during:** Task 1, first run of the plan's own `manifests` limb.
- **Issue:** the plan fixes `source: null`. `tools/check/rights-lib.cmake` refuses exactly that state:
  measured, `-- FAIL rights-source-missing: libretro-core-info`. The plan's other fixed values
  (`cleared`, basis `D-78`, `taken: "nothing"`, empty tokens) are all accepted.
- **Fix:** `source` is `SRC-libretro-api-docs`, the same reading the `libretro-abi` row cites — the
  Libretro Docs core development page is where the `.info`'s field names are described — and the row's
  note states why `null` is not an option. `taken` stays `"nothing"`, so the row still takes nothing.
- **Files modified:** `data/rights/libretro-core-info.json`.
- **Commit:** `2bca27f9`.

**2. [Rule 1 - Bug] The plan's "ledger row deleted" limb could not print its token**
- **Found during:** Task 1.
- **Issue:** the limb deletes `data/rights/libretro-core-info.json` from a scratch tree but leaves the
  path in `FILELIST`. `rights_select()` selects it from the file list and `file(READ)` then aborts the
  step with a cmake error instead of a named finding, so `rights-id-missing` can never appear. A real
  deletion (`git rm`) removes the file **and** its `git ls-files` line, which is the state the limb meant.
- **Fix:** the scratch limb rebuilds the file list without the deleted path; the token then prints. The
  reachable-by-a-corrupt-file-list state (a `FILELIST` naming a file that does not exist) is a
  **pre-existing** behaviour of `rights_select()` that this plan did not cause and did not change; it is
  recorded here rather than fixed, because the real gate's file list is `git ls-files` and cannot reach it.
- **Files modified:** none (a verify-text correction).
- **Commit:** `2bca27f9`.

**3. [Rule 1 - Bug] The plan's "exactly three FE-01 rows" limb selected the wrong column**
- **Found during:** Task 2.
- **Issue:** `awk '… $1 == "FE-01" { print }'` selects on column 1, which is the **gate name**; `FE-01`
  is column 4. The limb printed nothing and the count was 0.
- **Fix:** `$4 == "FE-01"`, and the three rows are printed so the figure is visible in the transcript.
- **Files modified:** none (a verify-text correction).
- **Commit:** `1797de85`.

**4. [Rule 1 - Bug] "Drop one row" cannot produce `complete-uncovered` when three rows cover the requirement**
- **Found during:** Task 2.
- **Issue:** the plan's limb drops one of the three `FE-01` rows and expects
  `important-gates-complete-uncovered: FE-01`. Coverage is a set membership over the requirement, so two
  remaining rows keep it covered and the token cannot fire.
- **Fix:** the limb is split into the two states that actually exist. ONE row lost →
  `important-gates-count-stale: lines (printed 501, expected 502)`, which is the pin doing exactly the
  job it exists for. ALL three rows lost → `important-gates-complete-uncovered: FE-01`. Both are live.
- **Files modified:** none (a verify-text correction).
- **Commit:** `1797de85`.

**5. [Rule 1 - Bug] The "rows land while FE-01 stays Pending" limb greps a form the branch never prints**
- **Found during:** Task 2.
- **Issue:** the plan greps `^-- FAIL important-gates-unknown-id: mutant `. The awk tests the requirement
  before it resolves the mechanism, so a row naming a `Pending` requirement is refused as
  `important-gates-unknown-id: line <n>`.
- **Fix:** the limb asserts one `line <n>` refusal per row, with the line numbers computed from that
  copy's registry, so the refusal is proved to be about **these** rows and not about a count.
- **Files modified:** none (a verify-text correction).
- **Commit:** `1797de85`.

**6. [Rule 1 - Bug] The import allowlist was missing `__gmon_start__`, and the container gate is what found it**
- **Found during:** Task 3's W16 obligation, first `tools/gate-linux.sh` run.
- **Issue:** on Ubuntu 24.04 / gcc 13 both presets printed
  `-- FAIL host-symbols-import: __gmon_start__` and `-- libretro-imports allowed=13 outside=1`, failing
  `runner-process.libretro.exports` and its judge stand-in on both presets. The symbol is the crt's own
  `weak undefined` profiling stub, emitted into every ELF shared object and absent from Mach-O, so the
  host gate structurally could not see it. The file's own paragraph enumerates the GNU runtime's four
  weak stubs and already names "the profiling startup hook" — the row was simply never written.
- **Fix:** one row `__gmon_start__` with its reason, in the union list that is only ever subtracted.
  `allowed` 13 → 14, recomputed from the file; `outside=0` on both host presets; the container leg then
  passed at `steps=38/38 controls=420/420 gates=171 lines=502`.
- **Files modified:** `data/expected/libretro-imports.ids`, and the `FE-01` evidence cell in
  `.planning/REQUIREMENTS.md` (whose figure is recomputed, not quoted).
- **Commit:** `1b994667`.

### Corrections to the plan's own figures and wording (no code change)

**7. The plan's step-3 table was off by one on `rights`.** It predicted `22 → 23` ledger paths. Measured
at this plan's start commit `88706f83`: `awk '!/^#/ && NF' data/expected/rights.ids | wc -l` = **21** and
`ls data/rights/*.json | wc -l` = **21**, so the move is `21 → 22` and the plan's own Task-1 verify
(`= 22` on both sides, `rights=22 rights-cleared=2`) is the measured truth. The `rights-cleared` move
(`1 → 2`) is as predicted.

**8. The roadmap already read "three waves" when this plan started.** 31-02 had already replaced the
two-wave shape and recorded the reason. The plan's instruction (replace "two waves" with "three waves")
was therefore already satisfied, but its verify anchors the whole line
(`^\*\*Plans\*\*: 3, three waves\.$`) while the line continued into the reason sentence. The sentence is
now on its own line beneath it; no word of the reason changed.

**9. The W28 instrument is the incremental limb, not the full scan.** The plan names
`sh tools/hygiene.sh --history`; that file's own documentation and `tools/release-readiness.sh` both say
the full scan belongs to the release and never to an executor, and record its cost. The boundary check
this plan ran is `sh tools/release-readiness.sh --history-incremental`, which prints the arithmetic line
W28 asks for. The full scan is recorded as `not run: release-only by its own header`.

**10. `allowed` in the phase's exit line is 14, not 13.** A consequence of deviation 6. `31-02`'s
`allowed=13 outside=0` is left as written: it was true at `de1218d6`, and a record is appended to, never
rewritten.

### Scope boundary (out of scope, recorded and not fixed)

- `rights_select()` + `file(READ)` abort with a cmake error when `FILELIST` names a ledger path that does
  not exist (deviation 2). Pre-existing, unreachable from the real gate (`FILELIST` is `git ls-files`),
  and not caused by this plan.
- Two host/container environment differences are recorded above and are not defects:
  `archive=sha256` vs `archive=members`, `core-imports=7` vs `5`.

## Deferred, each naming its next owner

| not closed here | owner |
|---|---|
| the content envelope and its six named refusals | Phase 32 (A13) |
| the `.info`, `data/expected/libretro-info.ids` and the key pin | Phase 32 (A13, W26) |
| `docs/libretro.md` and its unmeasured list | Phase 32 / 33 |
| the LibFuturo decision, `H30-1` and the unmeasured list | Phase 33 (A14, W27) |
| a real-RetroArch lane in the gate, a second adapter | refused (R17, D-13) |
| the phase's cost overrun and its levers | the phase checkpoint — `lever-required` |

## Known stubs

None. Every artifact this plan landed is a record about a mechanism that exists and is registered; no
placeholder value flows to any output, and no path this plan wrote is read by a consumer that does not
exist yet.

## Threat flags

None. The one new file under `data/` is a rights ledger row whose key set the checker validates, no
package manager was invoked, no network surface was added, and the container leg's resources were removed.

## Self-Check: PASSED

Every created or modified file this plan names exists at HEAD, every task commit is an ancestor of HEAD
(`2bca27f9`, `1797de85`, `389c9403`, `1b994667`, `c5d2772d`), and `core/` is untouched:
`git status --porcelain -- core/` is empty and `git rev-parse 88706f83:core` equals `git rev-parse
HEAD:core` (`82fb2f380e3b89228d1e458a32139d6740fdb201`).
