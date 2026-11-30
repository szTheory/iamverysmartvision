---
phase: 26-classify-and-freeze
reviewed: 2026-11-30T00:00:00Z
depth: deep
files_reviewed: 12
files_reviewed_list:
  - tools/check/kinds/profile-dependents.cmake
  - tools/check/profile-predictions.cmake
  - tools/check/profile-vocab.cmake
  - tools/check/schema/profile-dependents.txt
  - tools/check/steps/profile.sh
  - data/profile-dependents.json
  - data/expected/profile-classes.ids
  - data/expected/profile-classes-count.ids
  - data/expected/profile-deferral.ids
  - data/expected/profile-dependents.ids
  - data/expected/profile-predictions.ids
  - data/expected/profile-measurements-open.ids
findings:
  high: 2
  medium: 6
  low: 6
  total: 14
status: findings
---

# Phase 26: Code Review Report

**Reviewed:** 2026-11-30
**Depth:** deep
**Files Reviewed:** 12 primary (plus the 29 prediction files, the 25-case harness inventory, the
eleven toy mirrors and the `profile-*` controls, all read or exercised)
**Status:** issues_found

## Summary

The phase's mechanisms are real and mostly well built: the class is genuinely derived, every printed
class figure is read from a counter and compared to a pin in a *different* file, `partition=48/48`
uses the pin as its denominator, the prediction pin refuses all three stale shapes, `prediction-missing`
is reachable, the falsifier's pair is real, and the two refusal-shaped limbs (`profile-dependents-policy`,
`profile-dependents-inert-source`) refuse by name instead of crashing CMake. I ran the profile step, the
`important-gates` step and the fourteen `profile-*` controls on the real tree and on the toy mirror:
all green, `gates=166 lines=459` recomputed from the registry, `profile-selftest=25/25`,
`controls=14/14`.

The defects are in what the figures *cover*, not in whether they are computed. Two are high: 19 of the
29 frozen predictions have no join key, so their `observable_expected` can never be compared and a
*correct* Phase 27 measurement will print `prediction-missing`; and `partition=48/48` / `class-join=48/48`
are *count* joins, so a same-size substitution of the ledger's id set — e.g. a renamed profile field —
keeps every limb green. Six medium findings follow, each with a reproducible mutation.

All findings below were produced by running the code, not by reading it. Reproduce with:

```sh
rsync -a --exclude=.git --exclude=build ./ /tmp/ivs-probe/tree/
cd /tmp/ivs-probe/tree && find . -type f | sed 's|^\./||' | sort > /tmp/fl.txt
ROOT=/tmp/ivs-probe/tree CHECK_DIR=/tmp/ivs-probe/tree/tools/check FILELIST=/tmp/fl.txt \
  sh tools/check/steps/profile.sh     # baseline: rc=0, partition=48/48, predicted=29
```

Not run: the full `tools/gate.sh` and the container gate (out of this review's scope); the step-level,
registry-level and control-level runs above are green.

---

## High

### H-1: 19 of the 29 frozen predictions have no join key, so `observable_expected` is never compared and a correct measurement reads as `prediction-missing`

**File:** `tools/check/profile-predictions.cmake:262-300` (the `deps` collection), with
`data/profiles/predictions/*.json` (19 files) and `data/expected/profile-measurements-open.ids:18`

**Issue.** The falsifier's prediction side is keyed *only* by `dependents`:

```cmake
foreach(d IN LISTS deps)
  set(mk "${id}/${d}")        # 295
```

and `deps` explicitly drops the token `none-predicted` (lines 275-276 and 283). Nineteen of the 29
predictions declare `"dependents": ["none-predicted"]`, so for those fields `pkeys` is **empty**. The
prediction's actual content — `observable_expected` — is therefore unreachable: nothing can ever be
compared against it.

Worse, the measurement side pre-registers the opposite convention. `data/expected/profile-measurements-open.ids:18`
tells Phase 27 to write `{"id": "<dependent id or ->", "observed": "<token>"}` — i.e. `-` as the id when
there is no dependent. A prediction with `none-predicted` emits no `field/-` key either, so the two
halves cannot meet.

Measured (one measurement file for a `none-predicted` field, observed **exactly** the prediction's
`observable_expected`):

```sh
printf 'rows 1\nuntil x\n' > data/expected/profile-measurements-open.ids
printf '{"field":"stic.bus.count","rows":[{"id":"-","observed":"bus_count=12"}]}\n' \
  > data/profiles/measurements/stic.bus.count.json
# -> rc=0
# -- prediction-missing: stic.bus.count/-
# -- profile-dependents-prediction compared=1 differed=13
```

So a measurement that matches its prediction perfectly is reported as a missing prediction, and
`differed` is 13 on a tree where nothing is actually wrong. Because the prediction is frozen (W19
forbids editing it after the run), Phase 27 cannot repair this: the 19 predictions are structurally
unfalsifiable for the life of the milestone, and `differed` — one of Phase 27's exit tokens — will be
dominated by a constant offset that no measurement can remove.

**Fix.** Give every prediction a key, so `dependents` is a *pointer list*, not a gate on comparability.
Emit the `none-predicted` declaration as the sentinel key the measurement side already expects:

```cmake
  if(NOT dterr AND dpt STREQUAL "STRING")
    string(JSON dpe GET "${js}" dependents)
    string(STRIP "${dpe}" dpe)
    if(NOT dpe STREQUAL "none-predicted")
      gate_fail(profile-predictions-dependents "${id}")
    endif()
    list(APPEND deps "-")            # the pre-registered "no dependent" id
  endif()
```

and keep the array branch as it is (a list of real ids). Then `field/-` is a real key, `compared`
counts it, and `observable_expected` is compared for all 29. If the intent really is that
`none-predicted` fields are uncomparable, say so in the module header and in
`profile-measurements-open.ids` — the current header claims the falsifier is "one check, three printed
figures", not "one check over ten of twenty-nine predictions".

### H-2: `partition=48/48` and `class-join=48/48` are count joins, so a same-size substitution of the ledger's id set stays green

**File:** `tools/check/kinds/profile-dependents.cmake:519,581` (the partition), `tools/check/steps/profile.sh:249-262`
(the join), `data/expected/profile-dependents.ids`

**Issue.** Nothing binds the ledger's *ids* to the profile record's 48 `unknown-default-chosen` fields.
`records.cmake` compares the ledger to `data/expected/profile-dependents.ids` (a second hand-written
inventory), and `class-join` compares `classified` to `unknown-fields` — two **counts**. A rename of a
profile field therefore leaves the ledger classifying a field that no longer exists while the renamed
field is unclassified, with every figure unmoved.

Measured — replace one real field id with an id that is in no inventory, in the ledger and in its
inventory (a one-line-each edit, exactly what a field rename without the ledger follow-up produces):

```sh
# board_revision -> bogus.not_a_field  (both files, counts unchanged)
# -> rc=0
# classified=48  partition=48/48  class-join=48/48
```

That is the phase's central claim ("each of the 48 `unknown-default-chosen` fields is in exactly one
class") closing on a set that is not the 48. The `field` column cannot help: it is a required STRING
that the kind never reads (`grep -c 'GET "${rec}" field' kinds/profile-dependents.cmake` → 0), so it
duplicates `id` and is not compared to anything either.

**Fix.** Add one set comparison in `hook_finish`, from the same source the join's denominator already
uses, so the numerator is a set and not a count. Cheapest form, inside the kind (which already loads
`.ids` files):

```cmake
# after the partition closes
set(fields "${ROOT}/data/expected/profile-fields.ids")
set(unknown "")
# the profile record's unknown-tagged field ids, read once, in hook_record's own order
foreach(f IN LISTS pd_row_ids)
  if(NOT f IN_LIST pd_profile_fields)
    gate_fail(profile-dependents-field-unknown "${f}")
  endif()
endforeach()
```

or, if a JSON read in the kind is unwanted, a third inventory `data/expected/profile-unknown-fields.ids`
derived from the record and compared both ways by `records.cmake` — the same shape
`profile-dependents.ids` already uses. Either way the assertion is `ledger ids == the record's
unknown-tagged ids`, not `len(ledger) == unknown-fields`.

---

## Medium

### M-1: a string-typed `generated_member` skips both the member grammar and the decorative refusal

**File:** `tools/check/profile-predictions.cmake:236-256`

**Issue.** Both refusals live inside `if(NOT gterr AND gmt STREQUAL "ARRAY")` (line 236). A prediction
whose `generated_member` is a *string* passes the earlier non-empty key check (lines 200-214 accept any
non-blank STRING), skips the member grammar, skips the decorative refusal, and leaves `mem0` empty so the
per-row print reads `member=`.

Measured (change one prediction's `generated_member` to the table body digest as a string, then re-pin
it — which is the legitimate act and moves the sha, so `-stale` is silent by design):

```sh
# "generated_member": "ivs_stic_params.inc ivs_stic_params_body_digest"  + recomputed pin line
# -> rc=0, predicted=29, no refusal of any kind
```

The module header says the decorative refusal exists because the body digest "moves on EVERY accepted
mutation (measured on `stic.bus.count` 13->12) … so a prediction naming it is satisfied by any field at
all". This edit makes exactly that prediction and the log says nothing.

**Fix.** Refuse a non-array `generated_member` outright, and keep the array branch's checks:

```cmake
  string(JSON gmt ERROR_VARIABLE gterr TYPE "${js}" generated_member)
  if(gterr OR NOT gmt STREQUAL "ARRAY")
    gate_fail(profile-predictions-member "${id}/<not an array>")
  else()
    ... existing member loop ...
  endif()
```

(A one-element array is the documented shape; nothing in the 29 files needs the string form, unlike
`dependents`, where the string form is deliberate and documented.)

### M-2: deleting the `predicted` line from the count pin silences the comparison, contrary to the file's own promise

**File:** `tools/check/steps/profile.sh:236-242` and `tools/check/kinds/profile-dependents.cmake:562-563`

**Issue.** `predicted` is compared only by the step, and only when the pin line exists:

```sh
pin_pred=$(awk '... $1 == "predicted" { print $2; exit }' .../profile-classes-count.ids 2> /dev/null)
if [ -n "$pin_pred" ] && [ "$predicted" != "$pin_pred" ]; then ...
```

The kind's required-token list (`foreach(need rows classified … measurable-floor)`) does **not** include
`predicted`, so the pin may omit it. Measured:

```sh
grep -v '^predicted ' data/expected/profile-classes-count.ids > pin && mv pin ...
# -> rc=0, predicted=29 printed and compared to nothing
```

This is the exact defect the same function's comment names: "A token the pin omits is refused by name,
so a deleted line cannot silence a figure."

**Fix.** Add `predicted` to the `need` list in `hook_finish` (the kind then refuses
`profile-classes-count-missing: predicted`), and make the step treat an absent pin figure as a refusal
rather than a skip:

```sh
if [ -z "$pin_pred" ]; then
  printf -- '-- FAIL profile-classes-count-missing: predicted\n'
  rc=1
elif [ "$predicted" != "$pin_pred" ]; then ...
```

### M-3: a `reason` cell that contradicts the derived class is silently discarded for `generator-unread` rows

**File:** `tools/check/kinds/profile-dependents.cmake:411-423`

**Issue.** The derivation's first branch ignores `reason` entirely:

```cmake
if(ap STREQUAL "generator-unread")
  if(dch STREQUAL "review") ... inert-adjudicated else ... inert-gated
elseif(rsn STREQUAL "policy-refused") ...
```

So a row may hold `reason=policy-refused` (or `owner-hard-stop`, or `no-capability-in-this-tree`) and be
classified `inert-gated`, with no pointer required (the policy limb fires only on `cls=policy-refused`)
and no count moved. Measured — change the `reason` of one inert row:

```sh
# board_revision: reason none -> policy-refused   (applies stays generator-unread)
# -> rc=0, -- field=board_revision class=inert-gated, policy-rows=13/13, every figure unmoved
```

The row now asserts "a closed set in the generator refuses every alternate value" while the class says
"no generator reads this field", and the phase's own invariant ("a row cannot state a class that
contradicts its own evidence") is unmet for the one cell that is *supposed* to carry the reason.
`owner-hard-stop` is the sharpest case: an owner stop silently becomes "a gate discharges it".

**Fix.** Refuse the combination, in the derivation itself, by name:

```cmake
if(ap STREQUAL "generator-unread")
  if(NOT rsn STREQUAL "none")
    gate_fail(profile-dependents-reason "${id}/${rsn} (inert row)")
    gate_incr(pd-consulted)
    return()
  endif()
  ...
```

The five `inert-gated` rows and the one `inert-adjudicated` row all already carry `reason=none`, so the
refusal costs no data change and makes the cell load-bearing.

### M-4: a policy pointer's line number is unverifiable for 5 of the 13 rows

**File:** `tools/check/kinds/profile-dependents.cmake:467-478`

**Issue.** The limb checks the cited line for (a) a refusal call and (b) the value token as a
**substring**. For short value tokens many unrelated lines satisfy both, so the line number is not bound
to the field. Measured — repoint `psg.clock_phase_ticks` (value `0`, cited 481) at an unrelated refusal
in the same file:

```sh
# cmake/IvsPsgTable.cmake:481 -> :304   ("pt_fail(\"value must be an object {\"polarity\": 0, ...\")")
# -> rc=0, policy-rows=13/13
```

Line-interchangeability count per row (lines in the cited file containing both a refusal call and the
value token): `psg.clock_phase_ticks` **17**, the four `power_on_fill.*` (`value=zero`) **9** each; the
other eight rows are 1. So 5 of 13 pointers can cite a wrong line and still read as agreement, while the
CONTEXT's contract is that the row "names the exact value and the generator line".

**Fix.** Two cheap tightenings, either sufficient: require the value token to appear as a *quoted
literal* in the refusal call (`"${pd_tok}"` with its quotes, which is how all 13 lines spell it), and
require the refusal call to be the statement's own `*_fail(`/`st_policy(` on that line rather than a
substring anywhere. Concretely:

```cmake
if(NOT pd_src MATCHES "(mm_fail|pt_fail|st_fail|ct_fail)[ \t]*\\([^)]*[\"']${pd_tok}[\"']")
   AND NOT pd_src MATCHES "st_policy[ \t]*\\([^)]*[\"']${pd_tok}[\"']")
  gate_fail(profile-dependents-policy "${id}/${pd_ptr} (value ${pd_tok})")
  ...
```

### M-5: `profile-selftest=<ok>/<total>`'s denominator is pinned by nothing, so a case — including W19's liveness half — can be deleted silently

**File:** `tools/check/steps/profile.sh:1037-1071`, `data/expected/profile-selftests.ids`

**Issue.** The harness reads case names from the inventory and runs them; `total` is whatever the file
happened to hold. Eleven of the 25 cases are not registered in `data/expected/important-gates.ids` as
`mutant` ids, so nothing outside the harness notices their removal. Measured — delete the pair's
liveness half:

```sh
grep -v '^predictions-differ-zero$' data/expected/profile-selftests.ids > ...
# -> rc=0, profile-selftest=24/24
```

`predictions-differ-zero` is the case W19 requires ("one predicts X and measures X and must report
`differed=0`"), and its disappearance leaves `predictions-differ-one` — the half that *can* fail —
looking like the whole proof. The inventory's own comment carries `selftests=25`, a figure nothing
compares, which is the F-05 defect class this phase names twice.

**Fix.** Pin the count the way every other count in this phase is pinned: add `profile-selftest-total 25`
to `data/expected/profile-classes-count.ids` (or a small `profile-selftests-count.ids`) and compare
`st_total` to it in the step, refusing `profile-selftest-count-stale` on a mismatch. Registering the
remaining eleven cases in the registry would close it too, at the cost of eleven registry lines.

### M-6: the stored meaning of `inert-gated` describes `policy-refused`'s mechanism and is contradicted by the five rows' own evidence

**File:** `data/expected/profile-classes.ids:12` (and its mirror `tools/check/profile-vocab.cmake:60`)

**Issue.** The vocabulary is the definition of the exit tokens, and the denotation limb pins the file's
meaning against `CLASS_PAIRS`. But both carry the same string:

```
inert-gated       a-generator-refuses-any-alternate-value
policy-refused    the-generator-compares-the-value-against-a-closed-set-and-refuses-any-other-member
```

`inert-gated` is derived from `applies=generator-unread`, and the five rows it applies to carry
`"note": "accepted; all four generated includes byte-identical to the base run"` — the opposite of "a
generator refuses any alternate value". The `profile-vocab-denotation` limb cannot catch this, because
the pair list repeats the wrong meaning, so `denotation=3/3` is green on a self-consistent-but-wrong
pair. A reader (or Phase 29's lookup) taking `class=inert-gated` at its stored meaning concludes the
generator refuses the value, which is `policy-refused`'s state.

**Fix.** State the inert state, and keep `policy-refused`'s meaning unique:

```
inert-gated       no-generator-reads-the-field-and-a-gate-proves-it-inert
```

in both `data/expected/profile-classes.ids` and `profile-vocab.cmake`'s `CLASS_PAIRS` (the two must move
together, which is what the denotation limb enforces).

---

## Low

### L-1: an orphan prediction file is never read — `profile-predictions-extra` covers pin lines, not files

**File:** `tools/check/profile-predictions.cmake:183-188`

The reverse-direction limb compares `pin_paths` to `req_paths`; nothing globs `data/profiles/predictions/`.
Measured: adding `data/profiles/predictions/board_revision.json` with `"dependents": []` and a nonsense
member leaves `rc=0, predicted=29`. Fix: `file(GLOB)` the directory and refuse any file whose stem is not
in the measurable set (`profile-predictions-extra` with the same token).

### L-2: `inert-reads` is a hit count, not a read count, and the scanned set is 4 of the tree's 7 `Ivs*Table.cmake` generators

**File:** `tools/check/kinds/profile-dependents.cmake:621-651`

`pd_reads` counts *hits*, so `inert-reads=0` is printed identically when four files were scanned clean and
when the scan was skipped — the header's claim that this figure stops "a scanner that read no file" from
reading as zero is not met by the figure itself (the real guards are `inert-keys` and
`profile-dependents-inert-source`, both of which do work: a renamed generator prints
`profile-dependents-inert-source: IvsCtrlTable.cmake (missing)`). The scanned set is also hard-coded to
`Memmap Psg Stic Ctrl` while the tree has seven such generators, and `cmake/IvsCartTable.cmake` reads the
profile record and is the natural home for the inert field `cartridge.slots`. Fix: add a
`inert-files=<n>` stat counting the files actually opened, and derive the scanned list from
`file(GLOB cmake/Ivs*Table.cmake)` with a named refusal for any generator the four-word set does not cover.

### L-3: the prediction limb's per-path reads have no stat-before-open probe

**File:** `tools/check/profile-predictions.cmake:163` (`cmake -E sha256sum`) and `:194` (`file(READ)`)

W21's guard is applied to the globbed measurement directory (`IS_DIRECTORY` + `file(SIZE)`, which I
confirmed returns 0 on a FIFO without blocking on cmake 4.4.3). The prediction paths come from the
ledger, are not globbed and are not stat'd, and the module header itself says `file(READ)` and
`cmake -E sha256sum` both block on a FIFO — so a non-regular file at a pinned prediction path hangs
rather than refusing. Git cannot store a FIFO, so this needs a local actor; the asymmetry is still worth
closing. Fix: reuse the same `file(SIZE)` probe before both reads.

### L-4: `compared` counts result rows, not distinct keys

**File:** `tools/check/profile-predictions.cmake:322,371`

`ncmp` increments per row while `mkeys` deduplicates, so two measurement files reporting the same
`<field>/<id>` print `compared=2` for one comparison. `compared` is one of Phase 27's exit tokens (I14),
so the figure should mean "keys compared". Fix: increment `ncmp` inside the `if(mseen LESS 0)` branch.

### L-5: the ledger's `field` column is a required, unread duplicate of `id`

**File:** `tools/check/schema/profile-dependents.txt:29` (`req field STRING`), `data/profile-dependents.json`

All 48 rows carry `field == id`, and the kind never reads the column. It is dead weight that invites the
illusion that the field identity is cross-checked (see H-2). Fix: drop `field` from `keys`/`req`, or make
it load-bearing by comparing it to the profile record's field inventory.

### L-6: `# freeze-commit=<sha>` is prose nothing verifies

**File:** `data/expected/profile-predictions.ids:46`

The line names `acaf86c8`, and today that is the commit that last touched `data/profiles/predictions/`
(`git log --oneline 41a2f1b2..HEAD -- data/profiles/predictions` → one commit). Nothing binds the two: a
later legitimate re-pin leaves the recorded ancestry claim pointing at a commit that no longer holds the
frozen content, and W19's ancestry probe is review-discharged by design. Fix: either a `hygiene`-style
comparison of the named sha against `git log -1 --format=%H -- data/profiles/predictions`, or one
sentence in the phase record saying the line is a label, not a pin.

Two more, one line each, for the record: a policy pointer's path is `[^:]+` with no work-tree guard
(`kinds/profile-dependents.cmake:453-459`), so a row may cite a path outside the tree — the
`observable` cell has that guard and this one does not; and the refusal-call regex does not exclude
comment lines, so a pointer may cite a comment that mentions `pt_fail(`.

---

## What I verified as working

- `partition=48/48` uses the pin's `rows` as its denominator (P6), and `profile-dependents-partition: 2/3`
  is reachable (`classes-partition`).
- Every printed class figure is compared to `data/expected/profile-classes-count.ids`, a different file
  from the ledger, and `classified` is in the compared set. `inert-keys` is derivable from two pinned
  figures; `policy-rows`' numerator increments only on a fully resolved pointer.
- The 13 policy pointers all resolve to the correct line today (file exists, line exists, refusal call,
  value token) — verified against the source, not just the log.
- The prediction pin recomputes all 29 shas at HEAD; no prediction file is unpinned; `(no pin line)`,
  `(missing)` and the bare stale token are all reachable and proved; the `(no pin line)` shape works
  (measured).
- `dependents: []` is refused (`classes`-harness `predictions-content`); `prediction-missing` is reachable
  and the falsifier's pair really does print `differed=0` with no `prediction-` line and `differed=1` with
  one.
- `compared=0` is a refusal once the pin is armed (`profile-dependents-compared-zero`), and the
  `mkfifo` case is bounded and does not hang: `file(SIZE)` on a FIFO returns 0 without blocking.
- The inert tripwire refuses a missing generator by name (not a CMake FATAL) and its residual — a
  prefix-branch read — is stated in the header.
- The ledger's 48 ids are exactly the record's 48 `unknown-default-chosen` fields **today**; the three
  vocabularies' counts match their files (5/4/3/3); no non-ASCII in any changed `data/`, `tools/` or
  `cmake/` file; all nine toy registries and their count files are consistent; `gates=166 lines=459`
  recomputed from the registry; the 25 harness names match the 25 implemented cases exactly; the
  `profile-*` controls are `14/14`.
- No absolute line number in any changed control's `EXPECT` (the one changed numeric expectation is a
  *count*, `lines (printed 59, expected 60)`, and it is correct).

---

_Reviewed: 2026-11-30_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: deep_
