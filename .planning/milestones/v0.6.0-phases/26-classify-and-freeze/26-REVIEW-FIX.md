---
phase: 26-classify-and-freeze
fixed_at: 2026-11-30T00:00:00Z
review_path: .planning/phases/26-classify-and-freeze/26-REVIEW.md
iteration: 1
findings_in_scope: 14
fixed: 12
skipped: 2
status: partial
---

# Phase 26: Code Review Fix Report

**Fixed at:** 2026-11-30
**Source review:** `.planning/phases/26-classify-and-freeze/26-REVIEW.md`
**Iteration:** 1

**Summary:**
- Findings in scope: 14 (2 high, 6 medium, 6 low)
- Fixed: 12 (H-1, H-2, M-1, M-2, M-3, M-4, M-5, M-6, L-1, L-2, L-3, L-4, L-5, L-6 — L-5 by H-2)
- Accepted (recorded, not fixed): the review's two one-line extras (no ids in the numbered list) and the
  two `L-2` halves that would need a new gate step or a new control directory.
- Skipped: 0 review findings refused; 2 scope decisions recorded below.

Every proof below was run against a throwaway copy of this tree
(`rsync -a --exclude=.git --exclude=build ./ /tmp/ivs-rf/tree/`), never against the working tree, and
every scratch tree, FIFO and copy was removed afterwards (`ls -d /tmp/ivs-rf /tmp/fifotest` prints
nothing).

Baseline on the real tree before any edit, and after every edit:

```sh
$ ROOT=$PWD CHECK_DIR=$PWD/tools/check FILELIST=/tmp/fl sh tools/check/steps/profile.sh | tail -1
-- profile pass records=155 fields=155 unknown-fields=48 classified=48 inert-gated=5
   inert-adjudicated=1 policy-refused=13 measurable=29 deferred=0 predicted=29 partition=48/48
   inert-keys=6 policy-rows=13/13 inert-reads=0 class-join=48/48 discharge-rows=21
   discharge-resolved=11/11 debt-sources=2 debt-rows=7 profile-selftest=25/25 class-vocab=5
   deferral-vocab=4 applicable-vocab=3 discharge-vocab=3 denotation=3/3
$ sh tools/check/run-controls.sh | tail -1
controls=420/420
$ ROOT=$PWD CHECK_DIR=$PWD/tools/check FILELIST=/tmp/fl sh tools/check/steps/important-gates.sh | tail -1
-- important-gates pass gates=166 lines=459
```

The pass line is **byte-identical** to the pre-fix line: no printed figure moved, which is the point —
the two high findings were about what those figures COVER.

## Fixed Issues

### H-1: a declaration is not a list member — `none-predicted` fields are comparable again

**Files modified:** `data/profiles/predictions/*.json` (19), `data/expected/profile-predictions.ids`,
`data/expected/profile-measurements-open.ids`, `tools/check/profile-predictions.cmake`
**Commit:** `12918557124f519e22a941d7b5bee79aadccc642`
**Applied fix:** the 19 predictions carry the pre-registered shape `"dependents": "none-predicted"`
(the bare token) instead of a one-element list; the falsifier accepts the two legal shapes and nothing
else — the exact STRING token becomes the sentinel key `<field>/-` (the id the measurement side
already pre-registers for "no dependent"), a non-empty array of ids is the other, and a LIST HOLDING
the token is refused by name. 19 digests re-pinned; all 29 recompute at HEAD.

**Proving command** (one-field tree: its own pin line, its own prediction, `MEASURABLE` one id):

```sh
$ cmake -DROOT=$M -DCHECK_DIR=$M/tools/check -DSTATE=closed \
    -DMEASURABLE=/tmp/ivs-rf/measurable.ids -P $M/tools/check/profile-predictions.cmake
```

**Measured output** — a measurement that MATCHES its prediction:

```
-- field=stic.bus.count variant=- member=.bus_count predicted=bus_count=12 observed=bus_count=12 differ=0
-- profile-dependents-prediction compared=1 differed=0
predictions=1/1 compared=1 differed=0            rc=0   (no `prediction-` line at all)
```

and the same row one unit off:

```
-- field=stic.bus.count variant=- member=.bus_count predicted=bus_count=12 observed=bus_count=11 differ=1
-- profile-dependents-prediction compared=1 differed=1
predictions=1/1 compared=1 differed=1            rc=0
```

the old shape, refused by name — and the defect it caused is in the same output:

```
-- FAIL profile-predictions-dependents: stic.bus.count/none-predicted (a list holding the token)
-- prediction-missing: stic.bus.count/-
```

### H-2: `partition` and `class-join` are set comparisons, and `field` is read

**Files modified:** `tools/check/kinds/profile-dependents.cmake`, `tools/check/steps/profile.sh`,
`tools/check/controls/profile-dependents-rights/overlay/data/profile-dependents.json`
**Commit:** `12918557124f519e22a941d7b5bee79aadccc642`
**Applied fix:** `field` must equal `id` (`profile-dependents-field: <row>/<field>`); every ledger id
must be a member of `data/expected/profile-fields.ids`
(`profile-dependents-field-unknown: <id>`); the ledger's id set must EQUAL the profile record's
`unknown-default-chosen` id set, read from the record itself
(`profile-dependents-class-unjoined: <ledger>/<unknown>`, the two SET SIZES); `class-join=` now carries
that pair, so it is no longer `classified`/`unknown-fields`. The step no longer computes the join; the
kind owns it and prints a STATUS twin.

**Proving command** — swap one real id for an id in no inventory, in the ledger AND in its inventory,
then run the step on the scratch tree:

```sh
$ python3 -c "... board_revision -> bogus.not_a_field in data/profile-dependents.json ..."
$ sed -i '' s/board_revision/bogus.not_a_field/ data/expected/profile-dependents.ids
$ ROOT=$T CHECK_DIR=$T/tools/check FILELIST=/tmp/ivs-rf/fl.txt sh $T/tools/check/steps/profile.sh
```

**Measured output:**

```
-- FAIL profile-dependents-field-unknown: bogus.not_a_field
-- FAIL profile-dependents-class-unjoined: 48/48
-- profile-dependents-field-set=48/48
```

The pre-fix run of the same edit printed `classified=48 partition=48/48 class-join=48/48` at rc 0. The
refusal naming **48/48** is the finding: same size, different set.

**Fixture consequence, stated:** the rights control's overlay rows carried `field: cpu.part` beside
`id: pd-a`, so the new equality limb preempted seven of its nine EXPECT tokens. The eight overlay rows
now state their own ids (`field` = `id`); no EXPECT token and no other overlay data moved.

### M-1: a string-typed `generated_member` is refused

**Files modified:** `tools/check/profile-predictions.cmake`
**Commit:** `12918557124f519e22a941d7b5bee79aadccc642`
**Applied fix:** the array branch is the only branch; a string falls into
`profile-predictions-member: <id>/<not an array>`, so the member grammar AND the body-digest refusal
can no longer be skipped together.

**Proving command / measured output** (`generated_member` set to the body-digest string, pin recomputed
— the exact shape the review used):

```
-- FAIL profile-predictions-member: stic.bus.count/<not an array>
```

Before the fix the same edit printed `predicted=29` at rc 0 with no refusal of any kind.

### M-2: a deleted `predicted` line is refused by name

**Files modified:** `tools/check/kinds/profile-dependents.cmake`, `tools/check/steps/profile.sh`
**Commit:** `12918557124f519e22a941d7b5bee79aadccc642`
**Applied fix:** `predicted` is in the kind's required-token list, and the step treats an ABSENT pin
figure as a refusal instead of a skip (both halves, so either alone closes the hole).

**Proving command / measured output** (`grep -v '^predicted '` on the count pin):

```
-- FAIL profile-classes-count-missing: predicted
```

### M-3: an inert row may not carry a reason that names a mechanism

**Files modified:** `tools/check/kinds/profile-dependents.cmake`
**Commit:** `12918557124f519e22a941d7b5bee79aadccc642`
**Applied fix:** the derivation refuses `applies=generator-unread` with `reason != none`
(`profile-dependents-reason: <row>/<word> (inert row)`), so the cell is load-bearing instead of being
discarded by the branch that classifies the row.

**Proving command / measured output** (`board_revision`'s reason set to `policy-refused`):

```
-- FAIL profile-dependents-reason: board_revision/policy-refused (inert row)
-- profile-dependents-policy-rows=13/13
```

The second line is the other half of the finding: the policy limb never fired, the class stayed
`inert-gated`, and no count moved.

### M-4: a policy pointer's line is bound to its value

**Files modified:** `tools/check/kinds/profile-dependents.cmake`
**Commit:** `12918557124f519e22a941d7b5bee79aadccc642`
**Applied fix:** the named line must hold the refusal call AND the row's value token *inside that call*,
as a quoted literal or as the word the message says the value is not — the two spellings all 13 real
pointers use. A bare substring anywhere on the line no longer agrees.

**Proving command / measured output** (repoint `psg.clock_phase_ticks`, value `0`, from :481 to :304,
the unrelated refusal the review used):

```
-- FAIL profile-dependents-policy: psg.clock_phase_ticks/cmake/IvsPsgTable.cmake:304 (value 0)
-- profile-dependents-policy-rows=12/13
```

On the real tree all 13 pointers still resolve (`policy-rows=13/13`), so the tightening refuses the
repoint and nothing else. The interchangeable-line count for the two short-token shapes drops from 17
and 9 to 1 each (measured by re-running the review's own count with the new predicate).

### M-5: the selftest inventory's count is pinned

**Files modified:** `data/expected/profile-selftests-count.ids` (new),
`tools/check/controls/_good/tree/data/expected/profile-selftests-count.ids` (new),
`tools/check/steps/profile.sh`
**Commit:** `12918557124f519e22a941d7b5bee79aadccc642`
**Applied fix:** a count pin in the `important-gates-count.ids` shape (`selftests 25`, recomputed from
the inventory with `awk '!/^#/ && NF' data/expected/profile-selftests.ids | wc -l`), compared at depth 0
only (a child run executes no case and reports `0/0` by design). An absent pin file is
`profile-selftest-count-inventory-missing`; a deleted or added case is `-stale`.

**Proving command / measured output** (`grep -v '^predictions-differ-zero$'`, W19's liveness half):

```
-- FAIL profile-selftest-count-stale: selftests (printed 24, expected 25)
```

### M-6: `inert-gated`'s stored meaning says what the word is

**Files modified:** `data/expected/profile-classes.ids`,
`tools/check/controls/_good/tree/data/expected/profile-classes.ids`, `tools/check/profile-vocab.cmake`,
`tools/check/steps/profile.sh` (fixture copy), `26-01-SUMMARY.md` (appended note)
**Commit:** `152a6c7d`
**Applied fix:** `inert-gated` reads
`no-generator-reads-the-field-and-a-gate-proves-it-inert`, in both copies that the denotation limb
compares (they must move together, which is what that limb enforces). No vocabulary change: five words,
`class-vocab=5`, `denotation=3/3`, no ledger row moved. A spelling fix, not a W9 append; the note is
appended to `26-01-SUMMARY.md`, the record that defined the word.

### L-1: an orphan prediction file is refused

**Files modified:** `tools/check/profile-predictions.cmake`
**Commit:** `12918557124f519e22a941d7b5bee79aadccc642`
**Applied fix:** the prediction directory is globbed and a stem that is not a measurable field id is
refused with the token the pin's reverse direction already uses (the stem is the file name minus
`.json`, not `NAME_WE` — a field id contains dots).

**Proving command / measured output** (`data/profiles/predictions/board_revision.json` planted):

```
-- FAIL profile-predictions-extra: data/profiles/predictions/board_revision.json
```

### L-2: `inert-reads` states what it covers — ACCEPTED, header only

**Files modified:** `tools/check/kinds/profile-dependents.cmake` (header)
**Commit:** `12918557124f519e22a941d7b5bee79aadccc642`
**Applied fix / why accepted in part:** the header now states that the figure scans FOUR of the tree's
SEVEN `cmake/Ivs*Table.cmake` generators — the four that take the profile record as parameters and the
four the mutation probe re-ran — and that it counts HITS, so `inert-reads=0` reads the same whether four
files were scanned clean or the scan was skipped; the guards that make that non-vacuous are named
(`inert-keys`, `profile-dependents-inert-source`). The review's two stronger halves are **accepted, not
implemented**: an `inert-files=<n>` stat and a `file(GLOB cmake/Ivs*Table.cmake)`-derived scan list with
a named refusal for an uncovered generator would move the pass line's token set (every control EXPECT
and the frozen exit string) or add a gate step, which the dispatch forbids. Recorded here as a scope
decision, not a silent omission.

### L-3: the prediction paths stat before they open

**Files modified:** `tools/check/profile-predictions.cmake`
**Commit:** `12918557124f519e22a941d7b5bee79aadccc642`
**Applied fix:** the `file(SIZE)` probe W21 made standard is reused in BOTH prediction limbs (the pin
limb's `sha256sum` and the content limb's `file(READ)`); `IS_DIRECTORY` and a zero size both refuse with
a fourth shape of the existing token.

**Proving command / measured output** (`mkfifo data/profiles/predictions/stic.bus.count.json`, then run
the step):

```
-- FAIL profile-predictions-stale: data/profiles/predictions/stic.bus.count.json (not a regular file)
real 0m0.811s
```

Measured before the content limb had its probe: the same FIFO hung the run to a 90 s timeout. The
second-`FAIL` line is the pin limb and the content limb each refusing the same path by name.

### L-4: `compared` counts keys

**Files modified:** `tools/check/profile-predictions.cmake`
**Commit:** `12918557124f519e22a941d7b5bee79aadccc642`
**Applied fix:** the increment moved inside the deduplicating branch, so `compared` means "keys
compared". `compared` is one of Phase 27's exit tokens (I14), so the figure now names what it counts.

**Proving command / measured output** (two rows reporting the same `<field>/<id>`):

```
-- field=stic.bus.count variant=- member=.bus_count predicted=bus_count=12 observed=bus_count=12 differ=0
-- profile-dependents-prediction compared=1 differed=0
```

### L-5: the `field` column is read — closed by H-2

**Files modified:** `tools/check/kinds/profile-dependents.cmake` (H-2's limb)
**Commit:** `12918557124f519e22a941d7b5bee79aadccc642`
**Applied fix:** `field` must equal `id`, so the column is no longer a required, unread duplicate; it is
the cross-check the H-2 join needed.

### L-6: `# freeze-commit` names a real commit, verified

**Files modified:** `data/expected/profile-predictions.ids`
**Commit:** the metadata commit that carries this report
**Applied fix:** the H-1 fix changed the frozen CONTENT, so a line still naming `acaf86c8` would be an
ancestry claim no longer true of the files above it. The line is RE-POINTED at the fix commit and the
checks are written beside it.

**Proving command / measured output:**

```sh
$ git log -1 --format=%H -- data/profiles/predictions
12918557124f519e22a941d7b5bee79aadccc642
$ for p in $(grep -v '^#' data/expected/profile-predictions.ids | awk 'NF {print $1}'); do
    cmake -E sha256sum "$p" | awk '{print $1"  "$2}'; done \
  | diff - <(grep -v '^#' data/expected/profile-predictions.ids | awk 'NF {print $2"  "$1}')
pins recompute at HEAD (29/29)
```

## Skipped Issues

None refused. Two scope decisions, both recorded above and repeated here so a reader does not have to
infer them:

1. **L-2's two structural halves** (`inert-files=<n>`, a GLOB-derived scan list with a named refusal for
   an uncovered generator) are accepted. Either would move the pass line's token set — every control
   EXPECT and the frozen exit string — or add a gate step, and the dispatch forbids both. The header now
   states the four-of-seven coverage and why, which is the honest half.
2. **The review's two unnumbered one-line extras** (a work-tree guard on the policy pointer's path, and
   excluding comment lines from the refusal-call match) are accepted. Neither is in the fix list, both
   are single-line tightenings with no measured exploit attached, and adding them here would put
   unproven refusals into a commit whose message claims every refusal was measured.

## Counts that moved, and the counts that did not

| figure | before | after | why |
|---|---|---|---|
| `profile-selftest` total pin | (none — 25 unpinned) | `selftests 25` | M-5: a new pin file, not a new figure |
| `data/expected/` files | 12 `profile-*` | 13 | M-5's count pin |
| `gates` / `lines` | 166 / 459 | **unmoved** | no registry row |
| `steps` / `controls` / `faults` / `goldens` | 38 / 420 / 238 / 29 | **unmoved** | no gate step, no control directory |
| `fields` / `unknown-fields` | 155 / 48 | **unmoved** | `data/profiles/` gained no file |
| `class-vocab` / `denotation` | 5 / 3/3 | **unmoved** | M-6 is a meaning text, not a word |
| `predictions` / `predicted` | 29/29 / 29 | **unmoved** | H-1 changed 19 shapes, not the count |
| `partition` / `class-join` / `policy-rows` | 48/48 / 48/48 / 13/13 | **unmoved** | H-2/M-4 tightened the comparison, not the result |
| toy mirrors | — | `_good` gains the selftest count file and the corrected class meaning | both counted above |

## Open items

1. **Phase 27's ancestry probe still does not exist.** The `# freeze-commit` now names
   `12918557`, which is verifiably the commit that holds the frozen content, but the second half of W19
   ("is it an ancestor of the first measurement commit?") is still Phase 27's to run and append.
2. **`compared`/`differed` are still not spliced** into the pass line — unchanged, they are Phase 27's
   exit tokens (I14).
3. **The full gate and the container gate were not run here** (dispatch budget): `sh tools/gate.sh`,
   `dash tools/gate.sh` and `tools/gate-linux.sh` are the orchestrator's phase-exit run. W16 makes the
   container gate mandatory for this fix because it changes gate code.
4. **L-2's coverage limit stands**: `IvsCartTable.cmake` (the natural home for the inert field
   `cartridge.slots`) is not scanned, and a prefix-branch read still leaves no literal occurrence. Both
   are stated in the header; the proof of the class remains 26-02's mutation probe.

---

_Fixed: 2026-11-30_
_Fixer: Claude (gsd-code-fixer)_
_Iteration: 1_
