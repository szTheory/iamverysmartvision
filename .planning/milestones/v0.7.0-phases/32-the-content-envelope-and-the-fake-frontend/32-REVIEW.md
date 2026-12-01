---
phase: 32
phase_name: the-content-envelope-and-the-fake-frontend
reviewed: 2026-12-02T00:00:00Z
depth: standard
range: d5e10a8f..HEAD
files_reviewed: 19
files_reviewed_list:
  - host/libretro/ivs_libretro.c
  - tests/ivs_libretro_refusals.c
  - tools/check/libretro-refusals.sh
  - tests/ivs_libretro_probe.c
  - tools/check/libretro-info.sh
  - host/libretro/ivs_retro_libretro.info
  - data/expected/libretro-info.ids
  - data/expected/libretro-refusals.ids
  - data/expected/libretro-state.ids
  - data/expected/rights-pinned.ids
  - data/expected/tests/runner-process.ids
  - data/expected/important-gates.ids
  - data/expected/important-gates-count.ids
  - tests/runner-process-tap.sh
  - tests/CMakeLists.txt
  - tools/check/rights-lib.cmake
  - tools/check/controls/rights-naming-ledger-pages/EXPECT
  - tools/check/controls/rights-naming-ledger-pages/overlay/docs/libretro.md
  - docs/libretro.md
status: findings
critical: 2
warnings: 5
info: 9
findings:
  critical: 2
  warning: 5
  info: 9
  total: 16
  necessity: 1
---

# Phase 32: Code Review Report

**Reviewed:** 2026-12-02
**Depth:** standard
**Files Reviewed:** 19
**Range:** `d5e10a8f..HEAD`
**Status:** findings

## Summary

Reviewed the phase's 19 source and data files against the questions this review was asked to answer:
a refusal that is not a refusal, a count satisfiable for the wrong reason, the interposition's fidelity,
the reseal, the `.info` checker, the input drive's controls, the rights widening, and any claim in
`docs/libretro.md` the build did not produce. Every finding below is reproduced with a command and its
output except where it says otherwise; the four that could be run are run against scratch inputs, not the
tree.

**What holds, stated first because two of the three questions the phase's own record asks are answered
correctly.**

- **The interposition's signatures are faithful.** `wrap_fopen`/`wrap_fread`/`wrap_fclose`/`wrap_stat`
  match the real declarations parameter for parameter, all four macros are function-like so
  `struct stat sb;` survives, the wrappers are defined *before* the macros so they cannot recurse, and the
  `#undef`s are in place before the fixture code. `lstat` is deliberately not renamed. The `io` limb's
  route (`fmemopen(buf, n, "w")`, so the *real* `fread` sets the *real* `ferror`) is the only way a
  `fread` wrapper can make `ferror` fire, and it is recorded as measured on both gate platforms.
- **The reseal is correct over the correct range, and a no-op reseal cannot pass.** The trailer is
  recomputed over `[0, trailer-offset)` into `d + trailer` with no aliasing, and the anchors
  (`trailer-offset + 32 == len`, `total-bytes == len`, `header-prefix-hex`,
  `params-digest-sha256` at offset 120, the `IVSD`/18/`00 01`/count-4 INPUT frame) are all checked before
  any offset is used. `unsealed == sealed` is refused by name, so a reseal that changed nothing fails.
  `IVS_REASON_SNAP_TRAILER` (70) and `IVS_REASON_SNAP_PROFILE_PARAMS` (74) both resolve in
  `data/expected/api-reasons.ids`, and `expected-reason 74` agrees.
- **The `.info` checker survives the four probes the review was asked to make.** Run against scratch
  copies: a duplicated key → `libretro-info-duplicate`; a half-quoted cell → `libretro-info-value … a cell
  quoted on one side only`; a value inside its closed vocabulary but not the pinned word → `expected
  true`; a value with a trailing comment → refused. `@version` is substituted from
  `core/include/ivs/ivs.h`'s `IVS_API_VERSION_{MAJOR,MINOR,PATCH}`, which is the same chain
  `CMakeLists.txt`'s `project()` reads and the same chain `IVS_RETRO_BUILD_VERSION` comes from, and the
  substituted value is compared to *both* the file's cell and the artifact's own answer. No key name
  appears in the script. `libretro-info keys=17/17` recomputes: 17 pin rows, 17 file keys.
- **The rights widening is real and proved live.** `set(pages ...)` carries 12 entries including
  `docs/libretro.md`; the control's `_good` tree contains neither `docs/libretro.md` nor
  `docs/presenting.md`, so the *overlay* page plus its `EXPECT` line is the only thing that can make the
  limb fire — which is exactly the "prove it live rather than assume it" shape. `controls=420` unmoved.
- **The recomputed figures all reproduce.** `tests-expected` 2580 × 2 = 5160; `runner-process.ids` 190
  rows of which 12 match `^runner-process\.libretro\.` (11 + the printer, so `libretro-cases=11/11` is
  right); `gates=173 lines=504`; `rights-pinned=5`; `docs=69`; the refusals pin is 7 rows / 6 classes /
  column sum 20. `binaries-listed=0`, `prefix-files=11` and no `install(` line in `host/CMakeLists.txt`,
  so the module and the `.info` are non-members as claimed.
- **The adapter gained no hook.** The three edits are the typed reader, the load path's `refuse:` block
  and `retro_unserialize`'s report; `grep` finds no `#ifdef`, no test macro and no function pointer in
  `host/libretro/ivs_libretro.c`. The `LR_ABSENT`-only grom substitution is correct, and every other
  outcome on that path is a refusal.

**What does not hold.** Two Criticals, both in the *comparison* rather than in the code under test, and
both demonstrable by feeding `tools/check/libretro-refusals.sh` a hand-written run file:

- The matrix **never compares the `reason=` field** it prints. `wrong-signature/magic` therefore passes
  while the core reports `IVS_REASON_TRUNCATED`, and passes with a reason number
  `api-reasons.ids` does not carry at all. `data/expected/libretro-refusals.ids:27-28,37-38` states that
  the case resolves those numbers through `api-reasons.ids`; nothing does.
- The comparator's expected-text check is `grep -F`, and the `absent` expectation
  (`the content path could not be read`) is a **prefix** of the `read-error/io` sentence
  (`… could not be read after it was opened`). The `absent` limb therefore passes while reporting a read
  error — the one distinction the typed reader was introduced to make, unenforced by the mechanism that
  judges it.

The five Warnings are: the absent arm still prints the old ambiguous sentence (contradicting the
adapter's own header note and the plan's must-have); the comparator prints `named=6/6 limbs=7
intercepted=0` and exits 0 on a run where every case intercepted nothing; `libretro-input-drive` prints a
fully green token on a `not ok` case; `retro_unserialize` leaves the adapter's input cache and event
schedule stale so held buttons are dropped after a state load; and `docs/libretro.md`'s unmeasured list
claims a comparison of the two timing values that the case does not make.

`necessity:` was assessed per the necessity-review rubric; one finding carries the category (IN-05).

## Critical Issues

### CR-01: The refusal matrix never compares the `reason=` it prints, so `wrong-signature` passes on a truncated image and any reason number passes

**File:** `tools/check/libretro-refusals.sh:82-103`, `tests/ivs_libretro_refusals.c:300-312`, `data/expected/libretro-refusals.ids:27-28,37-38`

The matrix binary prints `reason=IVS_REASON_<n>` on every case line (from the core's own report, through
the adapter's new `refuse:` detail string) and `case_reason()` exists only to produce it. The comparator
reads three things per row — `intercepted`, the `LOG:` text and `named` — and **never reads `reason=`**.
Neither does the case: `check_refusals` (`tests/runner-process-tap.sh:3728-3757`) parses only
`^-- FAIL libretro-refusals-…` lines, runs the comparator, and greps the pass line
`-- libretro-refusals named=…/… limbs=… intercepted=…`. `api_reasons` is read by the **state** case only
(`:4167`, `:4170`), never by the refusal-matrix case.

Two of the seven rows share one expected text on purpose (`truncated/short` and `wrong-signature/magic`
both expect `the core refused one of the three images`), and both intercept 4 calls. The reason number is
the *only* thing that distinguishes them, and it is unchecked. So:

- a fixture planted as `wrong-signature` that the core actually refuses as **truncated** passes
  identically, and
- a `reason=` value that is not in `api-reasons.ids` at all passes identically.

Demonstrated with a hand-written run file in which `wrong-signature/magic` reports `IVS_REASON_1`
(`IVS_REASON_TRUNCATED`), then the same file with `reason=IVS_REASON_999`:

```
$ sh tools/check/libretro-refusals.sh data/expected/libretro-refusals.ids /tmp/run.out
-- libretro-refusals named=6/6 limbs=7 intercepted=20          exit 0
```

That is `named=6/6` printed on a run in which only five of `FE-02`'s six classes were exercised and the
sixth was a second copy of the first. `data/expected/libretro-refusals.ids` states the opposite:

```
27: # The two core-refusal limbs (`truncated`, `wrong-signature`) print `reason=IVS_REASON_<n>` and the CASE resolves
28: # the number through data/expected/api-reasons.ids; this file names no number, because a second copy of a reason
38: # the case resolves through data/expected/api-reasons.ids - 1 for `truncated`, 3 for `wrong-signature`.
```

`1` and `3` do resolve to `IVS_REASON_TRUNCATED` and `IVS_REASON_MAGIC`, so the expectation the record
describes is correct — it is simply not implemented. `32-01-PLAN.md`'s must-have names the same
resolution, and `32-VERIFICATION.md` truth 3 cites the pin's two-column comparison as the whole of the
evidence, so the gap is invisible to every automated case in the phase.

**Fix** — make the resolution real, in the comparator so the accept limb, the three stand-ins and the
plan's verify all get it from one code path:

1. Add a fifth column to `data/expected/libretro-refusals.ids`: `<expected-reason-name|->`, carrying
   `-` for the five adapter-level rows and `IVS_REASON_TRUNCATED` / `IVS_REASON_MAGIC` for the two core
   rows. Keep it a *name*: the number stays in `api-reasons.ids`.
2. Give `libretro-refusals.sh` a third argument, `api-reasons.ids`, and per row:
   ```sh
   got_reason=$(case_field "$key" reason)                # IVS_REASON_<n> | -
   if [ "$want_reason" != "-" ]; then
     got_name=$(awk -v r="${got_reason#IVS_REASON_}" '$2 == r { print $1; exit }' "$reasons")
     [ "$got_name" = "$want_reason" ] || bad libretro-refusals-reason "$key printed=$got_reason resolved=${got_name:-nothing} expected=$want_reason"
   fi
   ```
3. Declare `libretro-refusals-reason` in the three judge limbs' complete token sets, and add a fourth
   limb that swaps the two reason names in a scratch pin (the same shape as the existing text limb) so the
   new comparison is shown able to fail.

Without step 2, `wrong-signature` is not a class this phase tests; with it, the pin's own sentence becomes
true.

### CR-02: The comparator's expected-text check is a substring match, and the `absent` expectation is a prefix of the read-error sentence

**File:** `tools/check/libretro-refusals.sh:96-98`, `data/expected/libretro-refusals.ids:40,43`

```sh
if ! case_field "$key" LOG | grep -q -F -e "$want_text"; then
  bad libretro-refusals-text "$key"
fi
```

`grep -F` without `-x` accepts a *substring*. The pin's two adapter-level sentences are:

```
absent        absent        1  the content path could not be read
read-error    io            4  the content path could not be read after it was opened
```

The first is a strict prefix of the second, so a run in which the **absent** case prints the **read-error**
sentence satisfies the `absent` row's text check. Demonstrated:

```
$ sh tools/check/libretro-refusals.sh data/expected/libretro-refusals.ids /tmp/run.out   # absent prints the io sentence
-- libretro-refusals named=6/6 limbs=7 intercepted=20          exit 0
```

This matters more than a generic "use `-x`" note, because the whole point of `lr_read` (the phase's
headline deliverable, `32-CONTEXT.md`'s third decision) is that "an absent content path and a read error
print the **same** string". They no longer print the same string — but the mechanism that judges the fix
cannot tell them apart, so a regression that re-merged them (which is one `lr_log` edit) would leave
`named=6/6 limbs=7 intercepted=20` green. It is also why the `io` limb is not currently protected by its
own text: `io`'s expectation is the longer string, so *that* row is checked strictly, but only because the
prefix relation happens to point one way.

**Fix:**

```sh
if ! case_field "$key" LOG | grep -q -F -x -e "$want_text"; then
```

`case_field … LOG` emits one line per `LOG:` echo of that case, so `-x` is exact-per-line and correct.
Then re-run the three judge limbs: the text limb (`runner-process.judge.libretro-refusal-matrix` limb 3)
still fires because it swaps two *different* sentences, and the substring escape closes. Consider also
lengthening the `absent` expectation to a sentence that cannot be a prefix of anything else (see WR-01),
which makes the pin robust even if a later row's text is extended.

## Warnings

### WR-01: The `LR_ABSENT` arm on the content path still prints the old ambiguous sentence the typed reader exists to remove

**File:** `host/libretro/ivs_libretro.c:964-966` (and the header note at `:32-34`)

```c
    case LR_ABSENT:
      lr_log(IVS_RETRO_LOG_ERROR, "retro_load_game refused", "the content path could not be read");
```

The file's own header, added by this plan, states the goal:

```
32: *   - the whole-file reader returns a TYPED outcome (lr_read) … because an
33: *     `int` plus two out-parameters let an ABSENT content path and a READ ERROR print the same string, and a
34: *     frontend user cannot act on "could not be read" when the file was simply not there.
```

and line 959 restates it ("before plan 32-01 ABSENT and IO shared `the content path could not be read`,
which is the defect the typed outcome removes"). The `absent` arm then prints **exactly that string**. The
two sibling arms do better — `exec.bin`'s absent arm says `exec.bin is absent from the system directory`,
and `grom.bin`'s substitutes — so the content path, which is the case a user hits with a typo'd filename,
is the only one that does not say the file is missing.

The other two must-have statements are satisfied (`absent`/`open`/`io` now print three *different*
strings, and `the content path is not a regular file` is verbatim), so this is not a broken refusal — it
is a refusal whose name does not name the cause, contradicting both the comment above it and
`32-01-PLAN.md`'s must-have ("`absent`, `open` and `io` each print their own name"). `32-01-SUMMARY.md`
records the fix as complete. The pin locks the string in
(`data/expected/libretro-refusals.ids:33`), so it cannot be improved without a coordinated edit — which is
the "costly" reversibility the CONTEXT accepted for the log strings.

**Fix:**

```c
    case LR_ABSENT:
      lr_log(IVS_RETRO_LOG_ERROR, "retro_load_game refused",
             "the content path is absent: no such file, a dangling symlink, or an unreachable directory component");
```

plus the same sentence in `data/expected/libretro-refusals.ids:33`, and `docs/libretro.md`'s refusal
section gains the sentence alongside the two it already quotes verbatim. Do this together with CR-02's
`-x`: the new sentence is not a prefix of the read-error one.

### WR-02: The comparator prints `named=6/6 limbs=7 intercepted=0` and exits 0 on a run where every case intercepted nothing

**File:** `tools/check/libretro-refusals.sh:90-99`

```sh
  if [ "$got_calls" -ne 0 ]; then
    …count and text comparison…
  fi
```

A zero-interception limb is skipped entirely and `sum` still accumulates its `0`; nothing sets `rc`. The
script's header documents the delegation ("The binary has already refused it as
`libretro-refusals-nothing`"), and the *gate* is safe because the binary also exits 1 and the case checks
`[ "$rc" -ne 0 ]`. But the comparator is a standalone artifact: `32-01-PLAN.md`'s verify runs
`sh tools/check/libretro-refusals.sh <pin> <run output>` directly, and any reader reproducing the phase's
first exit token runs the same command. On a misplanted or wholly broken run it answers:

```
$ sh tools/check/libretro-refusals.sh data/expected/libretro-refusals.ids /tmp/misplant.out
-- libretro-refusals named=6/6 limbs=7 intercepted=0            exit 0
```

`named=6/6` is the phase's exit token and it prints on a run that read nothing. The visible `intercepted=0`
is the only thing that betrays it, and `named=` — the requirement's own figure — does not.

**Fix:** refuse it in the comparator rather than skipping it, which keeps the "exactly one token per
defect" property the ordering exists for (the token name is the one the judge already declares):

```sh
  if [ "$got_calls" -eq 0 ]; then
    bad libretro-refusals-nothing "$key intercepted=0"
    continue
  fi
```

The `--misplant` limb's declared set stays exactly `libretro-refusals-nothing`, and the comparator can no
longer print a pass line from a run that intercepted nothing.

### WR-03: `libretro-input-drive` prints a fully green token on a `not ok` case

**File:** `tests/runner-process-tap.sh:4124`

```sh
[ "$ok" -eq 1 ] || [ "$_id_negative" -eq 2 ] || input_drive_token=
```

This clears the token only when `ok` is 0 **and** the moved-row limb did not fire. So when the accept limb
failed *and* the limb fired, the token survives — and `ok=0` is reachable while `moved=31` and
`_id_negative=2` both hold. The concrete path is the control row
(`:4075-4076`): `_id_ctl != 0` sets `ok=0` because the frame alone moved `obs.input.words`, i.e. the
comparison is not a measurement, and then the limb still runs, fires, and sets `_id_negative=2`. The
results file then carries

```
not ok 44 runner-process.libretro.input-drive
# libretro-input-drive: the control row moved (control=1), so the comparison is not a measurement
# -- libretro-input-drive rows=31 moved=31 bytes=4299 negative=2
```

Reproduced from the exact guard:

```
ok=0 (the case is not ok) -> token: [# -- libretro-input-drive rows=31 moved=31 bytes=4299 negative=2]
```

Every other case in this phase guards the same way and correctly — `[ "$ok" -eq 1 ] || av_token=`
(`:4025`), `[ "$ok" -eq 1 ] || … info_token=` (`:4394-4396`), `if [ "$ok" -eq 1 ]; then cases_token=…`
(`:4531`). This one is the odd shape, and it is the token the plan's verify greps.

**Fix:**

```sh
[ "$ok" -eq 1 ] || input_drive_token=
```

The other three failure branches already make their own figures visible (`rows=`, `moved=`, `bytes=` print
the measured value), and the `negative=2` limb's own findings still reach `$tmp/why` — so nothing is lost
by requiring `ok`.

### WR-04: `retro_unserialize` leaves the adapter's input cache and event schedule stale, so a held button is dropped after a state load

**File:** `host/libretro/ivs_libretro.c:829-856` (contrast `:717-731`, `:884-892`, `:1057-1059`)

`retro_unserialize`'s success path calls `lr_read_info()` and nothing else. It does not reset
`libretro.words` (the cached controller words `lr_sample_input` compares against) and it does not clear
`libretro.sched[]` / `sched_n` / `consumed` (the pending event queue). Three other entry points do:

| entry point | `words` | `sched_n`/`consumed` |
|---|---|---|
| `lr_teardown_machine` (`:258-263`) | zeroed | cleared |
| `lr_rebuild_machine` (`:884-889`) | zeroed | cleared |
| `retro_reset` (`:717-719`) | — | cleared |
| `retro_load_game` (`:1056-1059`) | zeroed | cleared |
| **`retro_unserialize`** | **kept** | **kept** |

The failure this enables is a state that makes a later entry point lie — the CR-03 shape from
`31-REVIEW.md`. A frontend that holds button *A* and loads a save state:

1. frame *N*: `lr_sample_input` polls *A*, sees it differ from `libretro.words`, caches `words = A`, queues
   an event at `at_tick = time_ticks`, and the same `retro_run` consumes it;
2. `retro_unserialize(S)` restores an earlier state. `words` is still `A` and any event queued for a tick
   in the old timeline is still queued;
3. frame *N+1*: `lr_sample_input` polls *A*, compares to `words == A`, sees **no change**, and queues
   nothing. The restored machine's input row is whatever `S` carried — probably zero — and *A* is never
   delivered again until the user releases and re-presses.

The pending-event half is the same defect from the other side: an event whose `at_tick` is in the future of
the *restored* timeline stays queued and is applied at a tick that means something else after the restore.

`--mode state` cannot see any of this: it drives no input and its determinism limb restores `S1` from a
run whose `words` were already zero. I did not build a demonstration harness for this one, so it is a
Warning and not a Critical; the code path and the asymmetry with the other four entry points are the
evidence.

**Fix:** in `retro_unserialize`, after the restore succeeds and before `lr_read_info()`:

```c
  libretro.sched_n = 0u;
  libretro.consumed = 0u;
  memset(libretro.words, 0, sizeof libretro.words);
```

Zeroing `words` is the correct choice and not merely a reset: the next `lr_sample_input` then re-derives
the word from the frontend's *current* answer and queues an event only if that answer is non-zero, which
is exactly the desired post-restore semantics. Add one line to `docs/libretro.md`'s snapshot section
("a restored snapshot re-reads the controller state on the next frame rather than replaying the input of
the frame before it") and a limb to `--mode state` that presses a row, restores `S1`, and requires the
pressed bit to reach `obs.input.words` on the next frame.

### WR-05: `docs/libretro.md` says the two timing values are compared to the runner's geometry; they are compared to nothing but themselves

**File:** `docs/libretro.md:166-168`

```
- **The two timing values the geometry case reports have no second reader.** They are printed, they are
  compared to the runner's own geometry for the same profile, and no independent measurement
  corroborates either of them.
```

The `av` case compares exactly one figure to the runner's report — `base` against
`video.geometry` (`tests/runner-process-tap.sh:3946-3957`) — and `runner/report.c` carries no `fps` or
`sample_rate` row at all (its key list is `video.geometry`, `video.row_lines`, `video.frame.last_tick`,
`audio.*`, `output.*`). `fps` and `rate` are required only to match
`^[0-9]+(\.[0-9]+)?$` and be `> 0` (`pos_num`, `:3934-3937`), and the token prints them beside `equal=1`
as if they had been judged the same way. So the sentence asserts a comparison that does not exist, in the
section whose whole purpose is to be honest about what was not measured — and the `[nc]`-free line above
it is not the problem, the claim itself is.

`docs/libretro.md` is a phase deliverable (`FE-02` names it), and W26's rule — no claim the tree cannot
print — is the reason this matters.

**Fix:**

```
- **The two timing values the geometry case reports have no second reader.** They are printed and required
  to be finite and strictly positive, and nothing compares them to a measurement; only the geometry is
  compared, and it is compared to the runner's own `video.geometry` for the same profile.
```

If the intent was to give them a second reader, the cheaper route is a `video.fps`/`audio.rate` row in
`runner/report.c` — but that is a runner change with its own report-pin consequences, so the honest
sentence is the right one for this phase.

## Info

### IN-01: `unknown=0` in the `.info` pass line is a literal, not a count

**File:** `tools/check/libretro-info.sh:189`

```sh
printf -- '-- libretro-info keys=%s/%s unknown=0\n' "$_n" "$_m"
```

`keys=<n>/<m>` comes from two readers (matched rows and the pin's own row count) but `unknown=0` is typed
into the format string. It is honest — the pass line prints only when `rc == 0`, and `rc == 0` requires
that no `libretro-info-unknown` fired — but it is the only figure on the phase's four exit tokens that is
not printed from a counter, and the unknown-key branch could be deleted and the token would still read
`unknown=0`. Same shape as `31-REVIEW.md`'s observation about `outside=0`.
*Suggestion:* count it (`nunk`) in the same awk and print `unknown=%s`, so the figure names a counter a
reader can move.

### IN-02: `libretro-info-duplicate` has a refusal but no stand-in

**File:** `tools/check/libretro-info.sh:138`, `tests/runner-process-tap.sh:4314-4396`

The checker refuses a duplicated key by name (I reproduced it: `-- FAIL libretro-info-duplicate:
savestate`), but the judge case has four limbs (missing, blank, unknown, value) and none of them is a
duplicate. Every other refusal token in this phase's two checkers has a limb that shows it firing (I7's
"the check, a committed stand-in and a liveness guard land together"). A reader counting the four limbs
would conclude the duplicate branch is untested, and would be right.
*Suggestion:* a fifth limb on a scratch copy — append the first pin key's row a second time — declaring
exactly `libretro-info-duplicate`, and bump the judge's token to `limbs=5`.

### IN-03: `libretro-cases=<n>/<n>` cannot print a disagreement on a passing run

**File:** `tests/runner-process-tap.sh:4439-4472`, `:4531`

The numerator is the results file's `ok`-followed-by-token count and the denominator is the ids file's own
counted-id count, so they are two readers — but `cases_view` emits `libretro-cases-token`,
`-missing` and `-extra` findings that make the case `not ok` *before* the token can print, and the sets are
required equal. So on any run that prints the token, `<n> == <n>` is arithmetically forced. That is not
wrong (the `ok`/`not ok` is the real gate), but a stranger reading `libretro-cases=11/11` learns the
population and not that the comparison passed — the same observation `31-REVIEW.md` made as IN-01 about
`libretro-abi-shape 61/61`.
*Suggestion:* print the two figures that can disagree — `cases=<seen>/<want>` from the ids file and
`tokened=<n>` from the results — so the token carries the information the case actually computed.

### IN-04: Two snapshot refusals return 0 with no named log line

**File:** `host/libretro/ivs_libretro.c:812-814`, `:826`, `:833-835`

`retro_serialize` returns 0 with no log when `machine == NULL || !loaded || data == NULL` (`:812-814`) and
when `written != need` (`:826`); `retro_unserialize` returns 0 with no log on the same precondition
(`:833-835`). Every other refusal in the adapter names itself, and this phase's own rule is that the
adapter's refusals are named on the frontend's channel (`FE-02`, W25 applied to the snapshot path by the
plan's third edit). These are pre-existing lines this phase did not touch, so they are Info rather than a
finding against the phase — but the phase's `retro_unserialize` edit stopped one line short of the same
rule.
*Suggestion:* `lr_log(IVS_RETRO_LOG_ERROR, "retro_unserialize refused", "no machine is loaded")` (and the
mirror in `retro_serialize`), and a named line for `written != need`.

### IN-05: Necessity — the `ROOT` environment variable in `libretro-info.sh` is documented, passed and never read

**File:** `tools/check/libretro-info.sh:13`, `tests/runner-process-tap.sh:4225`

**Category:** necessity (generality without instantiation)

```sh
# Env: ROOT (repository root; default: two levels above this script).
```

`grep -n ROOT tools/check/libretro-info.sh` returns **only** that comment line. The script resolves nothing
through `ROOT` — every path it needs arrives as an argument — yet the case passes `ROOT="$root"` when it
calls the checker, and the judge's `check_info` does the same. The knob is inert: no input, no default, no
reader. It was copied from the `libretro-shape.sh`/`host-symbols.sh` invocation shape, where `ROOT` *is*
read, so the premise of the copy does not hold here.

The guarded state cannot occur, and that is provable from the repository: the script contains no
`${ROOT…}` expansion, and no caller's value can change any behaviour.
*Suggestion:* delete the `Env: ROOT` line from the header and drop `ROOT="$root"` from the two call sites,
or give it a use. Either is a one-line diff; leaving a documented knob that nothing reads is what makes a
later reader believe the script has a root-relative fallback.

### IN-06: `f_is_planted` is a single global, so `fread`/`fclose` are attributed by "the last stream opened" and not by pointer

**File:** `tests/ivs_libretro_refusals.c:88-176`

`wrap_fopen` sets `f_is_planted = 0` unconditionally at entry and `1` only for the planted path;
`wrap_fread` and `wrap_fclose` then attribute on the flag, never on the `FILE *` they were handed. That is
correct today because `lr_read_file` reads one file at a time, and the file says so. It is a fidelity gap
rather than a defect: a future adapter edit that opened the planted path and a firmware path before
closing the first would silently drop the planted `fclose` from the count (or, worse, attribute a firmware
`fclose` to it), and the per-path expectation would move for a reason that has nothing to do with the
refusal under test.
*Suggestion:* keep a small array of planted `FILE *` (the io limb already needs one special case) and
attribute on membership instead of on a flag.

### IN-07: `ferror` is not interposed; the `io` limb rests on a libc behaviour of `fmemopen`'s write-only stream

**File:** `tests/ivs_libretro_refusals.c:103-106,415-425`, `host/libretro/ivs_libretro.c:314-318`

The review was asked whether `ferror` is covered. It is not renamed, and it cannot be made to fire from a
`fread` wrapper, so the `io` limb hands the adapter `fmemopen(io_buf, sizeof io_buf, "w")` and relies on
the real `fread` failing with `_IO_ERR_SEEN` set. The record states this was measured on this host and in
the Ubuntu container (`fmemopen=ok fread=0 ferror=1`), which is the right evidence for a libc behaviour.

The limb is safe from passing for the wrong reason *only because* of the expected-text comparison: if a
future libc made that `fread` return 0 **without** setting the error indicator, `lr_read_file` would return
`LR_OK` with `len == 0`, the core would refuse `TRUNCATED`, and the log text would become `the core refused
one of the three images` — which the `io` row's expectation rejects. That protection is real but it is the
*longer* string; after CR-02's `-x` fix it stays real, and before it, a text that happened to be a prefix
of the io sentence would not have protected it. Recorded so the dependency is not invisible.
*Suggestion:* none required; if the limb is ever touched, add `-- FAIL libretro-refusals-route` when
`fmemopen` returns a stream whose first `fread` does **not** set `ferror`, so the route's premise is
asserted rather than assumed.

### IN-08: `-- libretro-input-drive` proves a row moved, not which bit moved

**File:** `tests/ivs_libretro_probe.c:888-894`

The mode compares the 20-byte `obs.input.words` row and counts a row as moved when the bytes differ; it
never inspects which bit. A row whose binding produced the *wrong* bit still yields `moved=31`. This is a
recorded decision (`32-CONTEXT.md`: "the record says only *the bit reached `obs.input.words`* and never a
guest semantic") and the exact-bit statement lives in Phase 31's `tests/ivs_libretro_input.c`, so nothing
is missing from the phase's coverage. It is noted because the token `moved=31` reads as "each row's own
bit arrived", which is one claim stronger than what the case checks, and because CR-01 of `31-REVIEW.md`
was exactly this failure mode.
*Suggestion:* print the mask (`moved=31 bits=<hex>`) or compare against the row's `IVS_CTRL_*` name resolved
through `data/expected/libretro-input.ids`, which the probe already reads.

### IN-09: `anchor_input` hardcodes the INPUT words row count

**File:** `tests/ivs_libretro_probe.c:789-793`

```c
  count = be32(snap + soff + 7u);
  if (count != 4u) {
    printf("-- FAIL %s: the obs.input.words row count is %lu, not 4\n", token, (unsigned long)count);
```

The `4` is a typed constant in the probe. It is cross-checked in `--mode state` against
`data/expected/libretro-state.ids`'s `input-words-bytes 20` (`:1011-1015`), so the two cannot drift, but
`--mode input` has no such cross-check — it derives `row_bytes = 4 + 4*count` from whatever the frame says.
A pin row carrying the count (or deriving `4` from `(input-words-bytes - 4) / 4`) would keep the literal
out of the probe, which is the rule the state mode's own six rows follow.
*Suggestion:* read the count from the ids file, or assert `row_bytes == input-words-bytes` in `--mode input`
as well as in `--mode state`.

## What this review could not judge

- **Whether the pinned `reason=` names for `truncated` and `wrong-signature` are the ones the fixtures
  actually produce.** CR-01 says the comparison is missing; I did not build and run the matrix binary to
  confirm that a 66-byte all-zero file yields `IVS_REASON_MAGIC` (3) rather than, say,
  `IVS_REASON_VERSION` (4). Once CR-01's fifth column exists, the run answers it.
- **Whether the `retro_unserialize` staleness in WR-04 is observable through a real frontend's load-state
  gesture.** The mechanism is in the code and the asymmetry with the other four entry points is cited, but
  I did not write the two-frame demonstration harness. WR-04 is rated on the code path alone.
- **Whether `fmemopen(…, "w")` sets `ferror` on every libc this project will meet.** The record says it was
  measured on Apple clang and gcc 13; I did not re-run it, and the correctness of the `io` limb depends on
  it (IN-07).
- **The behaviour of the `io`/`open` limbs under a root container.** `mode-000` was correctly refused as a
  fixture for this reason; nothing else in the matrix depends on file permissions.
- **Anything about a real frontend.** `docs/libretro.md`'s unmeasured list is accurate on this point, and
  the seventeen `.info` key spellings remain the recorded `[ASSUMED]` block in
  `data/expected/libretro-info.ids` — a wrong spelling cannot fail this gate, by construction.
- **`docs/libretro.md`'s prose quality and the twelve-section order** were read for false claims and count
  literals (one found, WR-05) but not audited as editorial work.

---

_Reviewed: 2026-12-02_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: standard_
