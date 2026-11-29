---
phase: 25-the-applicability-vocabulary
reviewed: 2026-11-29T00:00:00Z
depth: deep
scope: "git diff d3c613e1..HEAD (code commits 350abef3, 66ba5591, 630daa7f, 27e99dd3, c46673cd, fdf784a9, 6ae9bda7, 0ae5e6c7, 46ec5fa3)"
files_reviewed: 24
files_reviewed_list:
  - tools/check/sources-ledger.cmake
  - tools/check/steps/sources.sh
  - tools/check/profile-vocab.cmake
  - tools/check/steps/profile.sh
  - tools/check/kinds/profile-dependents.cmake
  - tools/check/kinds/profile-discharge.cmake
  - tools/check/schema/profile-dependents.txt
  - tools/check/schema/profile-discharge.txt
  - data/discharge.json
  - data/expected/discharge-rules.ids
  - data/expected/profile-applicability.ids
  - data/expected/profile-discharge.ids
  - data/expected/profile-vocab-count.ids
  - data/expected/profile-dependents.ids
  - data/expected/profile-dependents-open.ids
  - data/expected/important-gates.ids
  - data/expected/important-gates-count.ids
  - data/expected/sources-selftests.ids
  - data/expected/controls/skeleton.ids
  - tools/check/controls/profile-dependents-rights/{CHECK,EXPECT,FORBID,overlay/**}
  - tools/check/controls/profile-vocab-discharge/{CHECK,EXPECT,overlay/**}
  - tools/check/controls/sources-no-files/MAKE
  - tools/check/controls/important-gates-count-stale/EXPECT
  - tools/check/controls/_good/tree/** (the four ascii-render mirrors and the new data files)
findings:
  high: 0
  medium: 6
  low: 6
  total: 12
status: findings
---

# Phase 25: Code Review Report

**Reviewed:** 2026-11-29
**Depth:** deep
**Files Reviewed:** 24 (plus the 11 toy mirrors and the two control overlays read for cross-checks)
**Status:** findings

## Summary

The stat-before-open limb (W21/F-12) is correct in its core: one `file(GLOB)`, one `file(SIZE)` pass,
one `sh -c 'test -f'` over the zero-size candidates only, and **both** limbs consume the resulting
list — the forward limb asks `IN_LIST right_readable` (so a FIFO at a candidate slug lands on the
registered `source-ledger-rights-not-clearable`) and the reverse limb iterates `right_readable`
instead of re-globbing. I could not construct a path by which a FIFO, socket, character device or
symlink-to-FIFO reaches a `file(READ)` in that file, and the legitimate rows still read
(`rights-joined=9` beside `fifo-refused=0` on the real tree; `2` beside `1` on the stand-in).

The vocabulary pins and the count pin behave as designed: a re-pointed word, a fourth word, a lost
word and a stale/absent count each refuse by name, `denotation`'s denominator is the **stored** pin
(never `list(LENGTH)`), and `profile.sh` fails the step on any empty parsed stat. Both new controls
and `_good/profile` pass; the `sources` step passes at `sources-selftest=57/57` with
`rights-joined=9 fifo-refused=0`; the registry recomputes to `gates=165 lines=445`, which is exactly
what `important-gates-count.ids` pins; every toy registry agrees with its count file (the one
mismatch, `important-gates-count-stale`, is that control's purpose and its EXPECT was updated); all
four `_good` `.planning` mirrors are byte-identical to the `ascii-render` of their sources under the
per-byte mapping; no changed file outside `.planning/` carries a non-ASCII byte, a CR, or a missing
final newline.

The findings are all in the two new **kinds**, plus one data row and one shell detail. They are
uniformly of the milestone's own central class: a refusal that exists but can be escaped, or a
declared refusal whose removal would leave every check green.

**No high-severity findings.**

## Medium

### MD-01: a 64-hex token escapes `profile-dependents-digest` in any non-string cell

**File:** `tools/check/kinds/profile-dependents.cmake:70-92` (and `tools/check/schema/profile-dependents.txt:24-27`)

**Issue:** the digest scan walks `json_members` (top-level keys only) and `continue()`s on
`if(NOT ct STREQUAL "STRING")`, so only top-level **string** values are examined. `evidence` and
`observable` are in the schema's `keys` list but carry no `req`, no type and no rule, so their value
may be an object, an array, a number or a boolean. W18.1 states the rule as "a 64-hex token in **any
cell** except the frozen-prediction `sha256` column".

**Failure scenario (measured on a scratch copy of `_good/tree` with a 5-row ledger):**
```json
{"id":"x1","evidence":{"sha":"a1b2…8f90"},"…":"…"}          -> no refusal
{"id":"x2","evidence":["a1b2…8f90"],"…":"…"}                 -> no refusal
```
Both rows were counted **consulted** and the run's only finding for them was an unrelated
inventory mismatch. The same escape covers a key *name* (`{"a1b2…8f90": "x"}` is never read) and a
JSON `\uXXXX`-escaped spelling of the same 64 hex characters. This is the W18.1 guard — the one that
must be an ancestor of the first ledger row — so it is the guard Phase 26's 48 rows will lean on.

**Fix:** refuse the type, not just the value, then scan what is left:
```cmake
  # evidence/observable are the two cells W18.1 governs; a non-string is a blank with decoration.
  foreach(c IN ITEMS evidence observable)
    json_type(ct2 "${rec}" ${c})
    if(NOT ct2 STREQUAL "MISSING" AND NOT ct2 STREQUAL "NULL" AND NOT ct2 STREQUAL "STRING")
      gate_fail(profile-dependents-empty-evidence "${id}/${c}")
      return()
    endif()
  endforeach()
```
and for every other cell, when `ct` is `ARRAY`, walk the elements (or refuse a non-string cell
outright, which is simpler and matches the ledger's flat shape). A recursive walk is the complete
fix; the two-line type refusal closes the reachable half.

### MD-02: `applies` and `discharge` are never checked against the closed vocabularies

**File:** `tools/check/kinds/profile-dependents.cmake:66-152`; contract stated at `tools/check/schema/profile-dependents.txt:3-5`

**Issue:** the schema's own header says "`applies` and `discharge` each cite a word of a closed
vocabulary", and W18 makes those two cells part of the one-commit set that moves with the denotation
pins. Nothing in the kind validates either cell: `req applies STRING` / `req discharge STRING` is the
whole rule, and `enumfrom` cannot be used (it reads ids from a JSON record, not an `.ids` file).

**Failure scenario (measured):** a row with `"applies": "nonsense-word"` and `"discharge": "gated"`
produced no refusal at all — the dead long form this phase exists to refuse (`profile-discharge.ids`'
header says "a row carrying `gated` is refused by name") passes in the ledger, and so does a word
that is in neither vocabulary. `pd_applicability_words()` is already loaded in this file and used for
the `not-applicable:` reason; the `applies` column is not compared to it.

**Fix:** two `IN_LIST` limbs in `hook_record`, reusing the loader that is already here:
```cmake
  string(JSON ap GET "${rec}" applies)
  pd_applicability_words(words)
  if(NOT "${ap}" IN_LIST words)
    gate_fail(profile-dependents-applies "${id}/applies")
    return()
  endif()
  string(JSON dch GET "${rec}" discharge)
  if(NOT (dch STREQUAL "gate" OR dch STREQUAL "review" OR dch STREQUAL "none"))
    gate_fail(profile-dependents-discharge "${id}/discharge")
    return()
  endif()
```
Register both tokens under the existing `profile-dependents` gate name and add one doctored row per
token to `profile-dependents-rights`'s overlay (it currently holds 6 of the 8 tokens an EXPECT may).

### MD-03: the owner-observable rule misses capitalisation, hyphenated spellings and three path forms

**File:** `tools/check/kinds/profile-dependents.cmake:97-112`

**Issue:** the four `MATCHES` clauses are case-sensitive, treat `-` as a **word** character
(`[^a-z0-9-]` excludes it from the boundary class), and recognise only a leading `/` and a `..`
segment as "a path outside the work tree".

**Failure scenario (measured, one row per spelling, all accepted with no refusal):**

| `observable` | why it passes |
|---|---|
| `Picture of the title screen` | case-sensitive `(picture\|frame\|pixel)` |
| `per-frame-hash` | `-` is a word char, so `frame` has no boundary |
| `file:///Users/jon/private/title` | only `^/` is a path form |
| `~/private/title` | only `^/` is a path form |
| `C:/Users/jon/title` | only `^/` is a path form |

`per-frame-hash` is the likeliest of the five in a real ledger, and `Picture`/`Frame` are ordinary
prose capitalisations. The refusal is a stated W18.1 contract ("an observable naming a picture,
frame, pixel … or a path outside the work tree"), so a spelling that dodges it dodges the guard.

**Fix:** normalise before matching and widen the path forms:
```cmake
  string(TOLOWER "${obs}" obs_l)
  if("${obs_l}" MATCHES "(^|[^a-z0-9])(picture|frame|pixel)s?([^a-z0-9]|$)")
  …
  elseif("${obs_l}" MATCHES "[.](ppm|wav|vraw|ivsn|ivst)($|[^a-z0-9])")
  elseif("${obs_l}" MATCHES "^(/|~|[a-z]:[/\\\\]|file:)")
```
Note the boundary class drops `-` (so `the-frame` fires) and keeps `-` out of the extension rule only
where it matters. `[.](ppm|…)` is unaffected by case-folding the input.

### MD-04: the `review` resolver accepts an untracked path and a path outside the work tree

**File:** `tools/check/kinds/profile-discharge.cmake:276-300` (`pd_section_dated` at `:143-205`)

**Issue:** `rpath` is handed straight to `pd_text`, which does `file(READ "${ROOT}/${relpath}")` with
no containment check and no committed-ness check. W22 and the phase CONTEXT both say the pointer must
resolve to a **committed record**; nothing verifies either property.

**Failure scenario (measured on a scratch copy of `_good/tree`):**
```
"pointer": "build/scratch.md#1"                 -> resolved (untracked, gitignored, build/)
"pointer": "../../../../tmp/evil.md#1"          -> resolved (/tmp/evil.md, outside ROOT)
```
with a two-line scratch file carrying `## 1. notes` and `2026-11-29`. `discharge-resolved` stayed
`11/11` and the step passed. So `review` — the value that exists so a rule cannot be quietly marked
`none` — can be satisfied by a file the repository does not hold, which is the "review becomes the
polite word for none" failure in a different direction.

**Fix:** two guards in the `review` branch before `pd_section_dated`:
```cmake
      # A review pointer names a COMMITTED record inside this tree: no `..`, no absolute path,
      # and the path must be a FILELIST member (the same list the manifests step trusts).
      if(rpath MATCHES "(^|/)[.][.](/|$)" OR rpath MATCHES "^/")
        set(ok FALSE)
      else()
        file(STRINGS "${FILELIST}" pd_files)
        if(NOT "${rpath}" IN_LIST pd_files)
          set(ok FALSE)
        else()
          pd_section_dated(dated "${rpath}" "${rhead}")
          …
```
(`FILELIST` is exported by `tools/gate.sh` and by `run-controls.sh`; `manifests.cmake` already reads
it the same way. If a FILELIST-free invocation must keep working, treat an absent `FILELIST` as a
refusal rather than as agreement.)

### MD-05: W21/W21.1's discharge row names a limb W21.1 says is *not* W21

**File:** `data/discharge.json:84-96` (`W21` at `:84`, `W21.1` at `:90`)

**Issue:** both rows are `gate` with pointer `hygiene mutant hygiene-special-path`. That row is
W15's **named-path** limb — `tools/hygiene.sh`'s `HYG_CASES` special-path case. W21.1 says exactly
the opposite of what the pointer implies: "this is W15's **model**, not a second copy of it — W15
lists named paths at the root, this reads a directory; **two limbs, two stand-ins**". W21's own
discharge text names the real mechanism: "an in-step selftest of `sources-ledger.cmake` printing
`fifo-refused=1`". Plan 25-02 recorded the choice as deliberate ("W21.1 says W21 *reuses* it"), which
misreads that sentence.

**Failure scenario:** the two registered rows that *do* discharge W21 landed in this same phase
(`source-ledger-rights mutant sources-ledger-fifo-refused`, `…-fifo-regular-not-refused`), but no
discharge row cites them. If the FIFO limb, its selftest cases and those two registry rows were
deleted, `W21` would still print `discharge-resolved=11/11` — the resolver holds the triple and
cannot tell a right triple from a truthful one. That is the `gate` half of W22 failing silently.

**Fix:** re-point both rows to the mechanism that discharges them:
```json
{ "id": "W21",   "discharge": "gate", "pointer": "source-ledger-rights mutant sources-ledger-fifo-refused", … }
{ "id": "W21.1", "discharge": "gate", "pointer": "source-ledger-rights mutant sources-ledger-fifo-refused", … }
```
Both triples already resolve (verified: `discharge-resolved` stays `11/11`), so this is a
`data/discharge.json`-only change with no registry or count movement.

### MD-06: eight declared refusals have no committed stand-in, so their removal would stay green

**Files:** `tools/check/profile-vocab.cmake:118` (`-denotation`), `:129` (`-missing`), `:174-181` (`-count-missing`,
`-count-inventory-missing`); `tools/check/kinds/profile-dependents.cmake` (no limb); `tools/check/steps/profile.sh:84-88`
(`-open-stale`); `tools/check/kinds/profile-discharge.cmake:244` (the closed-token branch), `:347`
(`-derivation-missing`), `:417` (`-resolved-zero`)

**Issue:** the phase's own verification shape is "a must-fail id registered under TOOL-12, a liveness
guard, and a **committed stand-in** showing the guard fail". These refusals have no control that
fires them (measured by grepping every `EXPECT`/`FORBID`):

| refusal | what deleting the branch would leave green |
|---|---|
| `profile-vocab-denotation` | `_good/profile` + both new controls (the TOOL-12 "word→meaning pin" itself) |
| `profile-vocab-missing` | both controls |
| `profile-vocab-count-missing` | both controls |
| `profile-vocab-count-inventory-missing` | both controls |
| `profile-dependents-open-stale` | both controls (the whole A-25-05 declared-opening-state decision) |
| `profile-discharge-resolved-zero` | both controls |
| `discharge-rules-derivation-missing` | both controls |
| the closed-token branch of `profile-discharge-unregistered` | both controls — the consolidated control's `-unregistered` row is a `gate` row with the prose pointer `see the gate`, so the `if(NOT (dis STREQUAL "gate" OR …))` limb that refuses `gated` never runs |

**Failure scenario:** delete `if(NOT m STREQUAL want) … profile-vocab-denotation` from
`profile-vocab.cmake` and run the whole suite: `_good/profile` passes, `profile-vocab-discharge`
passes, `profile-dependents-rights` passes, `important-gates` passes (the registered `profile-vocab`
row's control still fires `-pair` and `-count-stale`). The denotation pin — the mechanism TOOL-12 is
named for — is unguarded against deletion. The plan-time near-misses recorded in `25-01-SUMMARY.md`
are throwaway and cannot fail in CI.

**Fix:** both controls are at 6 of the 8 tokens an EXPECT may hold, so this fits inside the existing
control cap with no new directory:
- `profile-vocab-discharge`: change one `discharge.json` row's `discharge` to `"gated"` (proves the
  closed-token branch and W22.1), add `FAIL profile-vocab-denotation: ` by re-pointing one word in
  the applicability overlay *and* keeping a `-pair` row in a second word, and drop one row from the
  count overlay to fire `-count-missing` (or delete the count overlay to fire
  `-inventory-missing` — pick one, they are two different tokens);
- `profile-dependents-rights`: raise its `open` pin to `rows 7` with one extra row, so the overlay's
  own `profile-dependents.ids`/`open` pair disagrees and `-open-stale` fires.
`profile-discharge-resolved-zero` and `discharge-rules-derivation-missing` need a row-level doctor
(zero `gate` rows; a `delete .planning/ops/GUARDRAILS-v0.6.md` MAKE line) — if that does not fit the
cap, say so in the phase record and register the gap as a debt row rather than leaving it implied.

## Low

### LO-01: a directory or dangling symlink at a globbed path aborts the whole ledger check

**File:** `tools/check/sources-ledger.cmake:872`

**Issue:** `file(SIZE)` is a hard error (measured) for a directory and for a dangling symlink:
```
CMake Error at …/sources-ledger.cmake:872 (file):
  file SIZE requested of path that is not readable: …/data/rights/x.json
```
In `cmake -P` script mode that aborts the script, so no `gate_finish`, no `fifo-refused` stat, no
pass line — the whole ledger limb (every other finding it carries) is lost. It fails **closed**, so
this is not a vacuous pass, but W21's contract is "refuses a non-regular file **by name**", and the
named refusal is `source-ledger-fifo-refused: <relpath>` plus a count, not a raw CMake error.

**Fix:** classify before sizing, in the same pass:
```cmake
  if(IS_DIRECTORY "${rp}" OR NOT EXISTS "${rp}")   # a directory, or a dangling symlink
    list(APPEND right_zero "${rp}")                # route to the one classifier, which refuses it
  else()
    file(SIZE "${rp}" _rsz)
    …
```
`IS_DIRECTORY` and `EXISTS` both follow symlinks, so a symlink-to-directory and a symlink-to-nowhere
are both caught, and `test -f` in the classifier then returns false for each.

### LO-02: the classifier's line protocol breaks on a newline (or `;`) in a filename

**File:** `tools/check/sources-ledger.cmake:881-901`

**Issue:** the `sh -c` loop prints `r <path>\n` and the parse splits on `\n` and then `STRIP`s each
line. A zero-byte **regular** file whose name contains a newline (measured: `h\ni.json`) is emitted as
two lines; the second does not match `^r `, so it is appended to `right_refused` and printed as
`source-ledger-fifo-refused:` with a truncated path, while the first line's truncated path is
appended to `right_readable`. Separately, `${right_zero}` is expanded as a CMake list, so a name
containing `;` would be split into two argv elements. Quoting against spaces, quotes, `$(…)`, `*` and
a leading `-` is otherwise **safe** (verified: all seven such names classified correctly).

**Fix:** make the protocol NUL-delimited (`printf 'r %s\0'`) and compare counts, or — simpler and
cheap — assert the invariant after parsing: `list(LENGTH right_entries _nall)` must equal
`_nall = right_readable + right_refused`, and refuse by name (`source-ledger-fifo-unclassified`) when
it does not. That turns any future protocol break into a named finding instead of a misreport.

### LO-03: a failing classifier leaves the run green for rights-only slugs

**File:** `tools/check/sources-ledger.cmake:885-890`

**Issue:** a non-zero `sh` rc prints `source-ledger-fifo-unclassified: data/rights (sh rc <n>)` —
deliberately informational, no `FAIL` prefix, no `gate_fail`. The comment justifies this by saying the
refusal "stays on `source-ledger-rights-not-clearable`", which is true only for a **candidate** slug.
For a rights-only slug (the committed stand-in's `planted.json` is one), a failed classification means
the entry is neither refused by name nor counted: `fifo-refused=0`, and nothing else fires.

**Fix:** `gate_fail` on a non-zero rc. The token is already named and documented in the header; making
it a refusal costs one line and removes the only path in this limb where the mechanism can not-run
without a finding:
```cmake
  if(NOT "${_rrc}" STREQUAL "0")
    gate_fail(source-ledger-fifo-unclassified "data/rights (sh rc ${_rrc})")
  endif()
```

### LO-04: `pstats` and `dstats` are dead, and `consulted` never reaches the merged line

**File:** `tools/check/steps/profile.sh:71-72, 110-113`

**Issue:** `kstats` is the only variable the final `printf` uses; `pstats` and `dstats` are assigned
and never read. A consequence is that the profile-dependents kind's `consulted=<n>/<rows>` stat is
never on the pass line, so once Phase 26 lands 48 rows the gate summary carries no consulted figure
(it is visible only as the informational `-- profile-dependents-consulted=…` STATUS line, which the
step prints through). A-25-04 deliberately spliced only the four discharge stats, so this may be the
intended shape — but then the two assignments are dead code.

**Fix:** either splice `pstats`' `consulted=` onto the merged line beside the discharge stats (the
header's `# Stats:` line then needs the token, and the gate summary gains W18's liveness figure), or
delete the two assignments and note in the header that `consulted` is informational-only.

### LO-05: a row refused by the rights limbs is counted as *not consulted*, so `-consulted` fires as a cascade

**File:** `tools/check/kinds/profile-dependents.cmake:91, 111, 120, 126, 134, 139, 147` (every `return()` before `:152`)

**Issue:** the header defines `consulted` as "the rows whose evidence columns were examined". A row
refused for a digest **was** examined, but each refusal `return()`s before `gate_incr(pd-consulted)`,
so the count is short by one per refused row and `profile-dependents-consulted` fires on top of the
real refusal. Measured: the committed control prints `4/5` and fires `-consulted` because `x4` was
refused for an owner-observable — the count is reporting the refusal, not an empty examination.

**Fix:** `gate_incr(pd-consulted)` before each `return()` that follows a completed cell examination
(or move the increment to the top of `hook_record` and drop it from the success path). The liveness
guard then means what its name says: a row that reached no cell at all.

### LO-06: `none` rows resolve on *any one* of several debt ids, and a "dated line" is any `NNNN-NN-NN`

**Files:** `tools/check/kinds/profile-discharge.cmake:303-325`, `:201`

**Issue:** two small widenings.
(a) `W11.2`'s pointer is `F-07 M-09` and the loop sets `found TRUE` on the **first** id it locates, so
a row whose guardrail names two debt ledgers resolves with one of them absent — the `none` value's
"the debt row id **and** a reversal condition" is satisfied by half a pointer.
(b) The dated-line test is `[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]`, which accepts `1234-56-78`,
`0000-00-00`, and any version-like or range-like number in a section.

**Fix:** (a) require every non-`-` token in `pointer` to be found (`found` becomes
`all_found`, initialised TRUE, cleared on the first miss); (b) tighten the date to a plausible range
(`(19|20)[0-9][0-9]-(0[1-9]|1[0-2])-(0[1-9]|[12][0-9]|3[01])`).

## Verified clean (what I checked and could not break)

- **Stat-before-open, both limbs.** No other glob or per-row read of `data/rights/` exists in
  `sources-ledger.cmake`. The only other `data/rights/*.json` readers in the tree are
  `tools/check/rights-lib.cmake:174` and `:471-474`, and both are driven by `FILELIST`, which
  `tools/gate.sh:83-96` builds from `git ls-files` (a FIFO cannot be listed) and
  `run-controls.sh:163` from `find . -type f` (which excludes FIFOs and symlinks) — so those limbs
  are unreachable by a non-regular entry, not merely unguarded.
- **Classification correctness.** A zero-byte **regular** file is classified readable (`test -f`
  true), a symlink to a FIFO is refused (`test -f` follows and is false), a symlink to `/dev/zero` is
  refused, and a non-empty regular file never reaches the classifier at all.
- **`sh -c` quoting.** Spaces, `'`, `"`, `$(…)`, `*` and a leading `-` all classify correctly; the
  paths are absolute (`${ROOT}/…`), so a leading `-` cannot occur in practice.
- **The refusal is not a silent skip.** `source-ledger-fifo-refused: <relpath>` (no `FAIL` prefix,
  emitted before `gate_finish` so the pass line stays last) plus `fifo-refused=<n>`, with
  `rights-joined=9` beside it — and the committed stand-in greps the three independently, so a reader
  that refuses everything is itself refused (`rights-joined=2` would become `0`).
- **Vocabulary pins.** Re-pointed meaning → `-denotation: <word>` + `denotation=2/3`; fourth word →
  `-pair` + `-count-stale` (`denotation` correctly stays `3/3`, as recorded); removed word →
  `-missing` + `denotation=2/3`; deleted count file → `-count-inventory-missing` +
  `denotation=3/0`; a comment-only count file → `-count-inventory-missing` (not agreement).
  `denotation`'s denominator is `pin_app`, never `list(LENGTH)`.
- **`profile.sh` parse.** The value line is filtered from the transcript, each of the seven parsed
  values (`app`, `dis`, `den`, `drows`, `dres`, `dsrc`, `drow`) is guarded by `[ -n ]`, and every
  guard sets `rc=1` before the two `[ "$rc" -eq 0 ] || exit 1` gates — a renamed stat cannot produce
  an empty comparison at rc 0. `dline` is anchored at `^discharge-rows=` so the suffix is proved to
  start where it claims. No sub-kind pass line can reach the gate summary: `gate.sh` extracts only
  from `^-- <step> pass `, and each kind's own line is filtered out before the one merged `printf`.
- **Shell robustness in `sources.sh`.** `run_bounded`/`rb_wd` arm the TERM trap before the sleep, bound
  the arming wait, and treat a dead or silent watchdog as a finding (`.unarmed`); `_brc` is captured
  from the command's own `wait`, not from a pipeline; `wait` is called after every `kill`; the two
  bounded cases are the only ones whose input is non-regular; the EXIT trap still removes `$tmp`
  (a backgrounded `( … ) &` subshell does **not** run the parent's EXIT trap — verified under sh,
  dash and bash).
- **Data and control trees.** `gates=165 lines=445` recomputed from `important-gates.ids` equals the
  pin; every toy registry agrees with its count file except `important-gates-count-stale` (its
  purpose, EXPECT updated to `printed 58, expected 59`); `important-gates-bad-req-phase*`'s absolute
  `line 19` is unmoved because every toy append is at the end; `controls=420` with both new ids in
  `skeleton.ids`; `sources-no-files/MAKE` deletes the new `data/discharge.json`; no changed non-
  `.planning` file is non-ASCII, CRLF, or missing a final newline; all four `_good` `.planning`
  mirrors are byte-identical to the per-byte `ascii-render` of their sources.
- **Run evidence.** `_good/profile`, `profile-dependents-rights`, `profile-vocab-discharge` and the
  13 `important-gates*` controls all pass; `steps/profile.sh` on the real tree prints
  `discharge-rows=21 discharge-resolved=11/11 debt-sources=2 debt-rows=7 applicable-vocab=3
  discharge-vocab=3 denotation=3/3` at rc 0; `steps/sources.sh` prints
  `rights-joined=9 fifo-refused=0 … sources-selftest=57/57` at rc 0 with the informational
  `sources-selftest-fifo-refused: fifo-refused=1 rights-joined=2` line present.

## Open item carried from the phase record (not a code finding)

The Linux limb of `file(SIZE)`/`test -f` was measured on macOS only; `25-03-SUMMARY.md` records the
container gate as `not run: the orchestrator's phase-exit run`. That run is the only evidence that
`file(SIZE)` returns 0 on a FIFO under the Ubuntu image, so it must land before this phase is called
verified — and, given LO-01, it is also the run that would reveal whether a planted directory or
dangling symlink aborts the limb on Linux the same way it does here.

---

_Reviewed: 2026-11-29_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: deep_
