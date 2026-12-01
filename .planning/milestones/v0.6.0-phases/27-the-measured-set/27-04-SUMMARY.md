---
phase: 27-the-measured-set
plan: 04
subsystem: evidence/profile-exit
tags: [tool-11, i14, i13, c6, d-75, w9, w11, w14-prime, w15, w16, w18, w19, w20.1, w21, w22, i12, a10, r6, r11, r12, r15, r16, exit-tokens, measured, unmeasured, registry-rows, toy-mirrors, count-stale-expect, appended-note]

requires:
  - phase: 27-the-measured-set
    plan: 03
    provides: "29 measurement rows under data/profiles/measurements/ with their 29 raw logs, the falsifier's `compared=31 differed=0`, the live inventory at 29 rows and both count pins, the deviation pin at `rows 0`, and 27-CENSUS.md's figures"
  - phase: 27-the-measured-set
    plan: 02
    provides: "the variant limb's exports (`covered` in BOTH declared states, the recomputed `live` pin, `canary-live`, the manifest's DECLARED `canary` state), the declared-not-run debt row with its reason, and the two in-step cases that keep the run path live"
  - phase: 26-classify-and-freeze
    plan: 03
    provides: "the measurable set as the profile-dependents kind derives it (29 `field=<id> class=measurable` lines, already on disk for the prediction limb) and the falsifier's `differed`"

provides:
  - "the ONE pass line carries the six Phase 27 exit tokens between `profile-selftest=` and the frozen `class-vocab=` suffix: `covered=4/4 live=29 measured=29 differed=0 unmeasured=0 canary=not-run`"
  - "`-- profile-measured measured=29 unmeasured=0 of=48 rows-taken-once-and-pinned no-generated-variant-table-reread canary=not-run`: the I14 sentence in its honest D-75 form, printed on every run"
  - "three `profile-variant` registry rows registering the two run-path refusals and the deviation pin; `gates` 166 -> 167 and `lines` 459 -> 462, both recomputed from the file"
  - "TOOL-11 flipped to `Complete` with its measured exit token, and an APPENDED dated D-75 note inside the requirement's own text so `canary=not-run` has stated authority"
  - "the eleven toy registries, their ten count files and the toy requirements tables moved in the same commit, and the `important-gates-count-stale` EXPECT literal moved from `(printed 59, expected 60)` to `(printed 60, expected 61)` with its DIFFERENCE still 1"
  - "the phase exit: both shells green and identical after normalising the measured timing lines, the container gate PASS with its log copied first, hygiene silent, every invariant unmoved, the tree clean"
affects: [the milestone close (the title sentence, the debt row), phase 29's deferred list, the phase cost checkpoint]

actuals:
  tokens: 8449   # chars/4 over `git diff 208d968c..fec17d06` (33,796 chars) at SUMMARY write
  tasks: 3
  commits: 2      # MEASURED: git rev-list --count 208d968c..HEAD at SUMMARY write; the record commit is the third
  plan_head_before: 208d968ce9e8fee636acc021a77dce35c4ba5602
  plan_head_after: fec17d063285005d4704ebc6a8fe95f92ba01539
  estimate_tokens: 90000

tech-stack:
  added: []
  patterns:
    - "six figures, six named sources, one line: `covered` from the variant limb's two-substrate read, `live` from the count pin recomputed in BOTH declared states, `measured` from a directory intersected with the kind's own measurable set, `differed` from the falsifier spliced not recomputed, `unmeasured` as the complement in the same set, `canary` from the manifest's DECLARED state -- so `measured + unmeasured = measurable` closes arithmetically on the line"
    - "a figure that cannot move is not evidence: the scratch run removes one measurement row and the line prints `measured=28 unmeasured=1 differed=1`, with the scratch tree declaring `rows 1` so the removal's own difference is a recorded one and the run stays rc=0 -- an undeclared removal suppresses the pass line entirely"
    - "a toy mirror set is enumerated by `find`, never transcribed: eleven registries and ten count files each recomputed from their own tree, and the count-stale control's EXPECT literal moves on BOTH sides so its DIFFERENCE -- the control's defect -- stays 1"
    - "a superseded requirement clause is never edited: TOOL-11's text keeps `inside c-build` readable and gains an appended dated D-75 note with the measured 4.12 against the 1.94 of room and its reversal evidence (W9/I9)"

key-files:
  created:
    - .planning/phases/27-the-measured-set/27-04-SUMMARY.md
  modified:
    - tools/check/steps/profile.sh
    - data/expected/important-gates.ids
    - data/expected/important-gates-count.ids
    - .planning/REQUIREMENTS.md
    - tools/check/controls/_good/tree/.planning/REQUIREMENTS.md
    - tools/check/controls/_good/tree/data/expected/important-gates.ids
    - tools/check/controls/_good/tree/data/expected/important-gates-count.ids
    - tools/check/controls/important-gates-count-stale/EXPECT
    - tools/check/controls/important-gates-complete-uncovered/overlay/.planning/REQUIREMENTS.md
    - tools/check/controls/important-gates-{bad-req,req-uncovered,uncovered-gate,unknown-id,count-stale}/overlay/data/expected/important-gates*.ids (10 overlays)
    - .planning/ROADMAP.md
    - .planning/STATE.md
    - .planning/WINDOWS.md

key-decisions:
  - "the six tokens are spliced BETWEEN `profile-selftest=` and the frozen `class-vocab=` suffix in the order `covered live measured differed unmeasured canary`, and the I14 sentence is printed on its OWN line immediately before the pass line rather than merged into it -- a statement about what the gate does NOT read must be met on every run, not remembered"
  - "`differed` is spliced from the falsifier's `pdiffered` and never recomputed, because limb (e) already compares it to the deviation pin in both directions; a second comparison would be a second mechanism for one question"
  - "a row for a field OUTSIDE the measurable set is counted by neither figure and printed as `-- profile-measured-extra` rather than folded into `measured`: the complement is taken in the measurable set, so such a row can only be an orphan, and the arithmetic stays honest instead of looking closed"
  - "`measured`/`unmeasured`/`of` print `not-asserted` when the ledger is open or the partition unclosed, the same gate the prediction limb uses -- an unclosed partition has no denominator to divide, and printing 48 there would assert a partition that did not close"
  - "TOOL-11's flip and its D-75 note land in the SAME commit as the three registry rows, because a row naming a requirement outside the derived accepted set is `important-gates-unknown-id`; the note is APPENDED so the superseded `inside c-build` clause stays readable (W9/I9)"
  - "the `important-gates-complete-uncovered` control's own overlay requirements table had to gain the TOOL-11 row too (Rule 3, deviation 16 in WINDOWS.md): it replaces the good tree's table, so the good registry's new `toy-variant ... TOOL-11` row would otherwise raise `important-gates-unknown-id` in that control and the runner fell to 419/420"
  - "the phase's title condition `unmeasured=0` IS earned: 29 of 48 measurable-by-this-tree fields carry a committed measurement row and the complement is 0, so the milestone's point holds on this tree's own arithmetic"

metrics:
  duration: "about 70 minutes (three tasks, two task commits, both shells, the container gate, the control runner)"
  completed: 2026-11-30
  gate: "sh and dash both `gate: PASS steps=38/38 controls=420/420 ... gates=167 lines=462 ... profile-selftest=27/27 covered=4/4 live=29 measured=29 differed=0 unmeasured=0 canary=not-run` (identical after normalising the measured step-time / gate-time total / gate-cpu lines); container gate PASS under Ubuntu 24.04 / gcc 13.3; hygiene pass mode=tree hygiene-files=3277"
status: complete
---

# Phase 27 Plan 04: The Measurement Printed, and the Phase Closed Summary

Every figure the census measured is now on the line the gate prints on every run, each from a file a
reader can re-derive, and the phase closes in a state a stranger can check. The exit reads
`covered=4/4 live=29 measured=29 differed=0 unmeasured=0 canary=not-run`, the I14 sentence says out
loud that the gate no longer re-reads a generated variant table, three registry rows under one new
name register the mechanisms, and TOOL-11 is `Complete` with its own text carrying the appended D-75
note that makes `canary=not-run` a legal exit rather than a contradiction.

## The window, at this plan's own start commit

```sh
git rev-parse HEAD        # 208d968ce9e8fee636acc021a77dce35c4ba5602
git rev-list --count 208d968c..fec17d06   # 2 (the record commit is the third)
tail -5 .planning/ci-runs.tsv | cut -f8,10,13
# 36  140  424
# 42  167  529
# 36  144  432
# 36  134  428
# 41  159  519
```

Every figure below was recomputed from its own file at this start commit and after the edits; none is
quoted from a previous record.

## The two lines, verbatim

The ONE pass line (the six new tokens are the ones between `profile-selftest=` and `class-vocab=`):

```
-- profile pass records=155 fields=155 unknown-fields=48 classified=48 inert-gated=5 inert-adjudicated=1 policy-refused=13 measurable=29 deferred=0 predicted=29 partition=48/48 inert-keys=6 policy-rows=13/13 inert-reads=0 class-join=48/48 discharge-rows=21 discharge-resolved=11/11 debt-sources=2 debt-rows=7 profile-selftest=27/27 covered=4/4 live=29 measured=29 differed=0 unmeasured=0 canary=not-run class-vocab=5 deferral-vocab=4 applicable-vocab=3 discharge-vocab=3 denotation=3/3
```

The I14 line, printed on its own line immediately before it:

```
-- profile-measured measured=29 unmeasured=0 of=48 rows-taken-once-and-pinned no-generated-variant-table-reread canary=not-run
```

And the debt row that `canary=not-run` is read from, printed by the variant limb (C6/D-75):

```
-- profile-variant not-asserted canary=intv-2609-ntsc-family-p1-variant-video-mob-line-sample (not run: measured 4.12 hosted against the 1.94 of room the 5.6 ceiling leaves, with no lever in L1-L6 remaining) covered=4/4
```

## The six figures and where each one comes from

| token | figure | the file or limb it is read from | why it can fail |
|---|---|---|---|
| `covered` | `4/4` | the variant limb's two-substrate read: the four base includes' `IVS_{MM,PSG,CTRL,STIC}_PROFILE_COUNT` macros against the base root's own `data/profiles/*.json` glob, in the DECLARED `not-run` state (27-02's limb) | a stale generated include reads `3/4` or `0/4` and refuses `profile-variant-covered` before the line prints |
| `live` | `29` | `data/expected/profile-live-count.ids`, recomputed from `data/expected/profile-live.ids` in limb (d) in BOTH declared states | the pin and the inventory disagreeing is `profile-live-count-stale` |
| `canary` | `not-run` | the manifest's DECLARED third column, `data/expected/profile-variant-canary.ids` | a blank is `profile-variant-canary-state: <field>/(blank)` (W23); `run`/`none` are the other two legal values |
| `measured` | `29` | the `field` cells of the regular files under `data/profiles/measurements/`, intersected with the measurable set the kind derived (`$tmp/measurable.ids`) | removing one row prints `28`; a non-regular entry or a file with no `field` is refused by name (W21) |
| `unmeasured` | `0` | the complement of `measured` in the SAME set (29 - 29) | it moves with `measured`, so `measured + unmeasured = measurable` closes on the line |
| `differed` | `0` | the falsifier's own `differed` from `tools/check/profile-predictions.cmake`, SPLICED and not recomputed | it is already compared to the deviation pin in both directions by limb (e) |

`canary-live=` (the probe's runtime row) is printed by the variant limb's own line and is
`not-asserted` in the `not-run` state; `live=` is the pin's count. Two different sources for two
different questions, and neither is ever the other.

`of=48` is the profile kind's own `unknown-fields` figure, and `not-asserted` when the ledger is open
or the partition unclosed — an unclosed partition has no denominator to divide.

**The figure was shown able to move (lesson 34).** On a scratch copy of the tree with one measurement
file removed and the four base includes planted (`#define IVS_<X>_PROFILE_COUNT 1u`), the step prints

```
-- profile pass ... profile-selftest=27/27 covered=4/4 live=29 measured=28 differed=1 unmeasured=1 canary=not-run class-vocab=5 ...
-- profile-measured measured=28 unmeasured=1 of=48 rows-taken-once-and-pinned no-generated-variant-table-reread canary=not-run
```

with `rc=0` because that scratch tree declares `rows 1` in its own `profile-deviations.ids` — the
removal creates exactly the difference it records. `covered` stays a COMPUTED `4/4` (the planted
includes against the one-profile glob), which is what proves the token is a figure and not a constant.
The same scratch tree before the includes are planted refuses by name:
`-- FAIL profile-variant-covered-include: build/dev/core/gen/ivs_profiles.inc (missing)` — the
declared-not-run state has no generated table to read.

## The I14 sentence, in words

The rows were taken once and pinned: 29 frozen predictions, each sha256-pinned before the run and
proved an ancestor of the measurement commit, were compared against the machine once, and the row and
the process output it was copied from are committed together — `compared=31 differed=0`.

And the gate no longer re-reads a generated variant table: under D-75 the canary is declared
`not-run`, so no variant root is generated on the gate path at all, and a later change to a generator,
a value or a range can make a committed row false while the gate stays green. That is the honest form
of I14 on this tree, and it is printed on every run as
`no-generated-variant-table-reread canary=not-run`, not left to a reader's memory.

**The debt row, named with its reason (C6, D-75):**

```
canary: not run: measured 4.12 hosted against the 1.94 of room the 5.6 ceiling leaves, with no lever in L1-L6 remaining
```

Reversal: a measured canary build delta at or below 1.94 hosted cpu-s, or an owner decision to raise
the 5.6 ceiling; either re-opens the note by a further appended line and never edits the requirement
text.

## The registry delta, recomputed

```sh
awk '!/^#/ && NF { n++; if (NF==4 && $1 ~ /^[a-z0-9][a-z0-9-]*$/ && ($2=="fault"||$2=="control"||$2=="mutant")) g[$1]=1 }
     END { ng=0; for (x in g) ng++; print "gates=" ng, "lines=" n }' data/expected/important-gates.ids
# gates=167 lines=462
```

`gates` 166 -> 167 and `lines` 459 -> 462: **+3 lines, +1 name**. The three rows, appended at the END
so the controls whose EXPECT names an absolute line number keep their line numbers:

```
profile-variant mutant predictions-differ-one TOOL-11
profile-variant mutant probe-member-absent TOOL-11
profile-variant mutant variant-not-live TOOL-11
```

`predictions-differ-one` registers the DEVIATION PIN through the case that already exercises it in
both directions; the falsifier's own mechanism stays registered by the existing
`profile-predictions mutant predictions-differ-one TOOL-13` row, so one case is not registered twice
for one mechanism. Every id resolves as a `mutant` because it is a line of
`data/expected/profile-selftests.ids` — the registered must-fail id and the committed stand-in are the
same object (I7's strongest form). The step prints `-- important-gates pass gates=167 lines=462`.

## TOOL-11's flip, and the appended note that makes it legal

`.planning/REQUIREMENTS.md`'s traceability row moved from `Pending` to `Complete` in the SAME commit
as the rows, with the measured exit token:

```
| TOOL-11 | 27 | Complete | `covered=4/4 live=29 measured=29 differed=0 unmeasured=0 canary=not-run` |
```

The flip would contradict the requirement without its note: the bullet still says the probe runs
"inside `c-build`", and nothing else in the tree said otherwise. So the note is **appended** to the
bullet's own text (indented continuation lines, W9/I9 — an appended note, never an edit): it records
D-75, the measured **4.12 hosted** against the **1.94** of room the 5.6 ceiling leaves, that every
target in the canary's chain is `EXCLUDE_FROM_ALL`, that the gate prints `canary=not-run` with the
debt row's reason, that the measurement half is unchanged, and the reversal evidence. The superseded
`inside \`c-build\`` clause is still readable above it.

The toy requirements tables mirror the flip (`| TOOL-11 | Phase 27 | Complete |`), so the toy
registries' new `toy-variant ... TOOL-11` row resolves in the toy tree's own accepted set.

## The eleven toy mirrors, before and after

Each count was recomputed from ITS OWN registry, never transcribed:

| toy tree | before | after |
|---|---|---|
| `_good` | 56 / 60 | **57 / 61** |
| `important-gates-bad-req-phase5` | 56 / 61 | **57 / 62** |
| `important-gates-bad-req-phase6` | 56 / 61 | **57 / 62** |
| `important-gates-req-uncovered-phase5` | 56 / 59 | **57 / 60** |
| `important-gates-req-uncovered-phase6` | 55 / 59 | **56 / 60** |
| `important-gates-req-uncovered-phase7` | 55 / 59 | **56 / 60** |
| `important-gates-uncovered-gate` | 56 / 59 | **57 / 60** |
| `important-gates-unknown-id-phase5` | 56 / 61 | **57 / 62** |
| `important-gates-unknown-id-phase6` | 56 / 61 | **57 / 62** |
| `important-gates-unknown-id` | 56 / 61 | **57 / 62** |
| `important-gates-count-stale` (no count file) | 56 / 59 | **57 / 60** |

The `count-stale` control carries NO count file: its defect is the registry-vs-pin disagreement, so
the toy row moved BOTH sides by one and the EXPECT literal moved with them —
`lines (printed 59, expected 60)` becomes `lines (printed 60, expected 61)`. **Both literals moved;
their DIFFERENCE stayed 1**, and that difference IS the control's defect. An unedited literal dropped
the control runner to 419/420 (measured), which is why the file is in this plan's `files_modified`.

## The phase exit, in GUARDRAILS §4.2's order

1. **Both shells, sequentially, never concurrently (lesson 33).** `sh tools/gate.sh` rc 0 and
   `dash tools/gate.sh` rc 0; the logs are byte-identical after normalising the three measured line
   families the gate emits by design — `step-time <step> <n>`, `gate-time total=<n>` and
   `gate-cpu user=<u> sys=<s>`. Nothing else differs (measured: two differing lines before
   normalising, both `gate-cpu`).
2. **The container gate (W16).** `sh tools/gate-linux.sh` — Ubuntu 24.04, gcc 13.3.0, cmake 3.28.3,
   `gate: PASS steps=38/38 controls=420/420 ...`, `gate-time total=455`. The log was copied FIRST:
   `/tmp/ivs-gate-linux-1795976716.log` (byte-identical to `build/gate-linux.log`). It carries the six
   exit tokens. The host-dependent figures differ from the host run exactly where they are declared
   host-dependent (`core-imports` 7 -> 5, `archive=members` -> `sha256`, `refs-verified` 3/4 -> 0/4)
   and the line still PASSes.
3. **Hygiene (W15/W21).** `sh tools/hygiene.sh --tree` ->
   `-- hygiene pass mode=tree hygiene-files=3277 hygiene-selftest=3/3`.
4. **The profile tree (I12/R14).** `git diff --name-only 208d968c..HEAD -- data/profiles/` is EMPTY:
   this plan moves nothing under `data/profiles/`, which holds only `predictions/` and `measurements/`
   beside the frozen base profile, and no profile file was added.
5. **The invariants, each from its own named file.**

   | figure | file | value |
   |---|---|---|
   | `steps` | `tools/check/steps/*.sh` | **38** |
   | `controls` | `tools/check/controls/*/` minus `_good` | **420** |
   | `faults` | `data/expected/faults/*.ids` | **238** |
   | `goldens` | `data/golden/` | **29** |
   | `fields` | `data/expected/profile-fields.ids` | **155** |
   | `unknown-fields` | the profile kind's own stat | **48** |
   | `gates` / `lines` | `data/expected/important-gates.ids` | **167 / 462** |
   | `prefix-files` | the archive step | **11** |
   | `rights-pinned` | the rights step | **4/4** |
   | `handoffs` | the claims step | **9** |

   Unmoved against 27-03 except the declared registry delta.
6. **THE COMPARISON (I14).** On the gate log: `-- profile-dependents-prediction compared=31
   differed=0`, `-- profile-variant ... covered=4/4`, `-- profile-measured measured=29 unmeasured=0
   of=48 rows-taken-once-and-pinned no-generated-variant-table-reread canary=not-run`, and the pass
   line's `covered=4/4 live=29 measured=29 differed=0 unmeasured=0 canary=not-run`. The stand-in pair
   that proves the falsifier can report both `differ=0` and `differ=1` is the
   `predictions-differ-zero` / `predictions-differ-one` case pair inside `profile-selftest=27/27`.
7. **The claims line, WITH its condition (W14′).**

```
claims=29 provisional=28   # no phase of v0.6.0 can mint: no tag moves, no source is read, no handoff resolves
```

   Every artifact here is evidence tier `none` (W14′.2). No tag, digest, snapshot literal, golden or
   frozen prediction moved; nothing under `data/profiles/` gained a profile file.

## The phase charge, from this plan's own start commit

The six tokens cost six parses of figures already computed (no new process); `measured` costs one
directory listing and one set intersection; the I14 line costs one `printf`; the three registry rows
cost 0.015 (unit); the eleven toy recomputes are `awk` over eleven small files. Priced **0.05**
hosted, and that 0.05 sits INSIDE the `0.93` term rather than beside it, so nothing is charged twice.

Recomputed from the files and printed with its terms (never a quoted window, R15/I5):

```
Phase 27  = 0.93 (the frozen non-canary part) + 0.13 (27-02's declared-not-run limb) = 1.06 hosted
milestone = 2.590 + 1.06 + 0.14 = 3.79 against the 5.6 ceiling -> 1.81 of room
```

The lever is named: **C6's debt row under D-75**, taken because the canary measured 4.12 hosted
against 1.94 of room and L1-L6 is exhausted. No lever is invented for a figure that moved by runner
speed (lesson 29). The container gate is a local helper and never enters this ledger.

## Was the milestone's title earned?

**Yes: `measured=29 of 48`.** The exit prints `measured=29 unmeasured=0 of=48`, and `unmeasured` is
the complement of `measured` in the same measurable set the classification derived, so the arithmetic
closes rather than restating a count: 29 of the 48 `unknown-default-chosen` fields carry a committed
measurement row and the other 19 are `policy-refused`, `inert-gated` or `inert-adjudicated` by the
tree's own probe evidence. The title's condition is `unmeasured=0`, and this tree meets it on its own
figures.

The other branch was predicted and not taken: if O1's reversal had been read strictly,
`measured=25 of 48` would have printed and this section would say the title was not earned while the
TOOL-11 flip stayed legal on the requirement's own text ("or recorded as not measurable").

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] The `important-gates-complete-uncovered` control's own requirements table had to mirror the TOOL-11 row**

- **Found during:** Task 2, when the control runner reported `controls=419/420`
- **Issue:** that control replaces the good tree's `.planning/REQUIREMENTS.md` with its own table, so
  the good registry's new `toy-variant control toy-control TOOL-11` row named a requirement absent
  from ITS derived accepted set and raised `important-gates-unknown-id`, which the control's `FORBID`
  lists. The file is not in the plan's `files_modified`; only `_good`'s table was.
- **Fix:** appended `| TOOL-11 | Phase 27 | Complete |` to that overlay's traceability table in the
  same commit, so every toy tree that reads the good registry accepts the row it now carries. The
  control's own EXPECT is untouched and its defect (a Complete requirement with neither a row nor an
  exclusion) is still what it proves.
- **Files modified:** `tools/check/controls/important-gates-complete-uncovered/overlay/.planning/REQUIREMENTS.md`
- **Commit:** `fec17d06`; recorded as deviation 16 in `.planning/WINDOWS.md`

### Not a deviation, recorded because it is the one check a reader might expect verbatim

The plan's Task 3 verify wrote `cmp /tmp/ivs-27-04-sh.log /tmp/ivs-27-04-dash.log` with no
normalisation. The gate log carries `step-time <step> <n>`, `gate-time total=<n>` and
`gate-cpu user=… sys=…` by design, so a raw `cmp` cannot pass on any tree — the project rule and every
earlier phase in this milestone read "`cmp`-identical after normalising the timing lines". The
comparison was run with exactly those three families normalised and nothing else; the remaining
output is byte-identical.

## Auth gates

None. No authentication was needed or attempted; no package manager ran and no dependency was added.

## Known Stubs

None. The one figure that is a DECLARATION rather than a measurement — `canary=not-run` — is not a
stub: it is printed as the debt row with its reason on the same line, it refuses nothing it should
refuse, and it is the honest state D-75 chose. The `not-asserted` shapes in the open/unclosed ledger
state are declared states, not unwired data: the toy tree and every scratch tree without a census are
in exactly that state and say so out loud.

## Threat Flags

None. This plan adds no network surface, no auth path, no file-access pattern outside the gate's own
`data/` and `tools/check/` readers, and no schema change at a trust boundary. It removes one
capability from the gate's reach (the variant-table re-read), which narrows rather than widens the
surface.

## Self-Check: PASSED

- `tools/check/steps/profile.sh` — FOUND
- `data/expected/important-gates.ids` recomputes to `gates=167 lines=462` — FOUND
- `data/expected/important-gates-count.ids` carries `gates 167` / `lines 462` — FOUND
- `.planning/REQUIREMENTS.md` TOOL-11 row `Complete` with the measured token and the appended D-75
  note — FOUND
- eleven toy registries carry `toy-variant control toy-control TOOL-11`; ten toy counts equal their
  own recompute — FOUND
- `tools/check/controls/important-gates-count-stale/EXPECT` reads `(printed 60, expected 61)` — FOUND
- commits `c2821ae8` and `fec17d06` are ancestors of HEAD — FOUND
- both shells rc 0 and identical after normalising the measured timing lines — PASSED
- container gate `gate: PASS`, log copied — PASSED
- `sh tools/hygiene.sh --tree` silent, `git status --porcelain` clean, no `ivs-` container, image or
  volume, no `build/dev/profile-variant/census-*` root — PASSED

## Appended 2026-11-30 (27-REVIEW-FIX, H-1): what `live` is an AND of, per family

The frozen text above calls `live` a two-substrate verdict. For 22 of the 29 rows that is right; for
SEVEN it is not, and 27-REVIEW H-1 measured why. The correction is appended, never edited into the
frozen lines (W9/I9):

* `live` = 1 only when BOTH of these moved: (a) the named member's compiled value against the base
  profile's value read from the same table -- the substrate every row has; and (b) for the 22 rows
  whose include is one of the three parameter tables (`ivs_stic_params.inc` 18, `ivs_psg_params.inc`
  4), the variant's generated profile piece against the base profile's piece in the SAME include.
* For the SEVEN rows carried by `ivs_profiles.inc` (the six `memmap.*` fields and
  `cpu.interrupt_accept_clears_intff`), (b) is a **constant 1**: that include's
  `ivs_mm_rd_region`/`ivs_mm_wr_region`/`ivs_mm_hook_rd`/`ivs_mm_hook_wr` blocks encode a
  root-global region index per granule (`14 x profile index`), so any two profiles in one root differ
  there whether or not the mutation touches the memory map (measured: two variants that touch no
  memory-map field differ from each other and from the base by exactly +14 per block). Those rows are
  single-substrate, `live` reduces to the member's compiled value, and W20's independent liveness
  witness does not exist for them.

The verdict itself is unchanged and still sound (a dropped mutation makes the member's value equal the
base's and `live` becomes 0), so no row's figure moved and the two counts are unmoved (`rows 29`,
`live 29`). The `live` column grammar in `data/expected/profile-live.ids`, the probe's own header and
loop comment, and `tests/profile/profile_variant_members.h` carry the same statement.
