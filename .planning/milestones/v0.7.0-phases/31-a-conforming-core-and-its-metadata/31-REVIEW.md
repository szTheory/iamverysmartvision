---
phase: 31-a-conforming-core-and-its-metadata
reviewed: 2026-12-01T05:40:30Z
depth: standard
files_reviewed: 18
files_reviewed_list:
  - host/libretro/ivs_libretro.h
  - host/libretro/ivs_libretro.c
  - host/CMakeLists.txt
  - tests/ivs_libretro_probe.c
  - tests/ivs_libretro_shape.c
  - tests/CMakeLists.txt
  - tests/runner-process-tap.sh
  - tools/check/libretro-shape.sh
  - tools/check/libretro-input.sh
  - data/expected/libretro-symbols.ids
  - data/expected/libretro-imports.ids
  - data/expected/libretro-abi-shape.ids
  - data/expected/libretro-input.ids
  - data/expected/tests/runner-process.ids
  - data/expected/important-gates.ids
  - data/expected/rights.ids
  - data/rights/libretro-core-info.json
  - docs/RIGHTS.md
findings:
  critical: 3
  warning: 8
  info: 4
  total: 15
  necessity: 1
status: issues_found
---

# Phase 31: Code Review Report

**Reviewed:** 2026-12-01T05:40:30Z
**Depth:** standard
**Files Reviewed:** 18
**Status:** issues_found

## Summary

Reviewed the phase's 18 changed files at `standard` depth against the phase's own
finding hierarchy (count gate compared to nothing, mechanism without a committed stand-in,
figure quoted rather than recomputed, unreachable refusal, blank as agreement, check that can
only report zero, `sh -n`/`dash -n`, stat-before-open, token printed from the regeneration it
checks, test that passes on an empty result, vendored table, writes outside named paths, home
path in output).

**What holds.** The three shell files are `sh -n` **and** `dash -n` clean. Every count in the
phase's exit line recomputes from the file it names: `libretro-symbols` 25, `libretro-imports`
14, `libretro-abi-shape` 61, `libretro-input` 31, `input-bits` 31, `rights` 22,
`rights-cleared` 2, `gates` 171 / `lines` 502; the eleven toy mirrors each recompute from their
own registry and agree with `31-03-SUMMARY.md`'s table (checked one by one), and the
`important-gates-count-stale` EXPECT literal is right on both sides with a difference of 1.
Re-running the three checkers on the release build reproduces
`-- host-symbols pass exported=25 imports=0`, `-- libretro-abi-shape 61/61`,
`-- libretro-input mapped=31/31 unmapped=0 total=31`. The shape pin's liveness claim **does**
hold: `tools/check/libretro-shape.sh` executes `tests/ivs_libretro_shape`, which includes only
`host/libretro/ivs_libretro.h` and never reads `data/expected/libretro-abi-shape.ids`, while the
export pin reads `libretro-symbols.ids` through the linker — different files, different
programs, so a swapped pair really is refused (I reproduced the swap: two
`libretro-abi-shape-stale` lines plus `libretro-abi-shape-file`, and the swap-back passes).

**What does not hold.** The three BLOCKERs are all in `host/libretro/ivs_libretro.c`/`.h`, which
is the one part of the phase no case exercises end to end: the disc predicate collapses the two
axis classes and reports a *different direction* to the guest; the two log-level constants are
one above the interface's enum, so every refusal the module names is dropped by a
level-filtering frontend; and a second `retro_load_game` returns 0 while silently killing the
game already loaded. Each is demonstrated below with a command and its output.

**On the four questions asked.** (a) the shape pin's liveness holds, but its pass token
`<m>/<m>` is one file's count printed twice and carries no information (IN-01). (b) The
one-frame probe cannot pass on *no* frame, but it can pass on a frame of nothing: `on_video`
discards the pixel pointer (WR-07). (c) The input table's totality **can** be satisfied by a row
the artifact never reads — a port outside 0..3, or an analog row with both signs 0 — and
`libretro-input.sh` also prints a self-contradicting pass line on a duplicate row (WR-05,
WR-06). (d) The import allowlist is subtracted, never checked: `allowed=<n>` is a figure
compared to nothing and a new row admits a new capability with no refusal (WR-08). (e) The
adapter can be handed a FIFO and blocks in `fopen` forever; the recorded acceptance (T-31-04)
rests on the *suite's* watchdog, which a frontend does not have (WR-04).

`necessity:` was assessed per `.pi/agent/gsd-core/references/necessity-review.md`; one finding
carries the category (IN-04).

---

## Critical Issues

### CR-01: The disc predicate collapses both axis classes and reports a different direction than the one pressed

**File:** `host/libretro/ivs_libretro.c:295-319`
**Category:** bug

`IVS_LIBRETRO_DISC_AXIS` is returned for **both** the horizontal sector (`5*ay < ax`) and the
vertical sector (`ay >= 5*ax`), and the binding loop then distinguishes the two only by trying
`sign_y` first and `sign_x` second:

```c
if (b->cls == IVS_LIBRETRO_DISC_AXIS) {
  if (b->sign_y != 0 && sy == b->sign_y)        bit |= b->bit;
  else if (b->sign_x != 0 && sx == b->sign_x)   bit |= b->bit;
```

The comment on line 312-313 states the premise — "The other sign is irrelevant once the ratio
class is AXIS" — and the premise is false. `data/expected/libretro-input.ids` carries
`IVS_CTRL_DISC_N analog:0:left:0:+:axis` (`sign_x = 0`) and
`IVS_CTRL_DISC_E analog:0:left:+:0:axis` (`sign_y = 0`), so for a nearly-vertical stick with a
non-zero horizontal component the vertical row matches on `sign_y` **and** the horizontal row
falls through to the `sign_x` arm and matches too. Two disc bits are set for one direction.

**The failure it enables** is not a near-miss: the guest decodes the port byte by ground-union
(`data/profiles/intv-2609-ntsc-family-p1.json`, `input.line_model`), and `disc_n` = `$04`,
`disc_e` = `$02`, so `N | E` = `$06` = **`disc_ene`**. A stick held 0.29° off vertical is read
by the guest as ENE — 67.5°, not 0°. The same happens in the other axis: a stick held 0.29° off
east also reads `$06` = ENE.

Demonstrated with the exact rows of the generated table (`build/dev/host/ivs_libretro_bindings.inc`)
and the function copied verbatim:

```
x=     0 y= 20000 -> N          [1 bit]     correct
x=   100 y= 20000 -> N E        [2 bits]    <- $06 = disc_ene
x= 20000 y=   100 -> N E        [2 bits]    <- $06 = disc_ene
x=  -100 y= 20000 -> N W        [2 bits]    <- $04|$08 = $0C = disc_nnw
x= 20000 y=     0 -> E          [1 bit]     correct
```

**Smallest fix:** make the axis class two classes, or gate each arm on the dominant axis. The
class test already proves the axes differ (`ay > 5*ax` or `5*ay < ax`), so:

```c
if (b->cls == IVS_LIBRETRO_DISC_AXIS) {
  if (ay > ax) { if (b->sign_y != 0 && sy == b->sign_y) bit |= b->bit; }
  else         { if (b->sign_x != 0 && sx == b->sign_x) bit |= b->bit; }
  continue;
}
```

**Root cause, reported separately as WR-01:** no case in the phase ever presses a control, so
this predicate has no test at all.

### CR-02: `IVS_RETRO_LOG_WARN` / `IVS_RETRO_LOG_ERROR` are one above the interface's log-level enum, so every refusal the module names is dropped

**File:** `host/libretro/ivs_libretro.h:135-136`
**Category:** bug

```c
#define IVS_RETRO_LOG_WARN 3  /* a substitution the frontend must show the user: grom.bin absent */
#define IVS_RETRO_LOG_ERROR 4 /* a refused call, named once per occurrence */
```

The interface's log-level enum is `DEBUG = 0, INFO = 1, WARN = 2, ERROR = 3`. The header's own
comment supplies the internal contradiction: it says "the interface's other levels are never
written, so they are not stated here" — yet with `WARN = 3` there would be *three* levels below
WARN, and the interface has two.

**The failure it enables.** A frontend that filters on the level — the normal implementation,
`if (level > max_level) return;` or a `switch (level)` with no default arm — will

- print the zero-GROM substitution at **ERROR** severity (level 3), and
- **silently drop every refusal** the module writes at level 4, because 4 is outside the enum.

That inverts the phase's central promise twice over. `host/libretro/ivs_libretro.c:18-21` says
"an absent `grom.bin` … is never silent: a substitution nobody can see is a default", and
`ivs_libretro.h:133-134` says ERROR "names a refused call". With these two numbers, the
substitution is mislabelled and all 20 `lr_log(IVS_RETRO_LOG_ERROR, …)` call sites are mute on
any frontend that honours the level. The 25 exported names, the shape and the frame all still
pass, because nothing in the phase can observe the level a frontend receives.

**Honest limit of the evidence:** this tree holds no committed oracle for the interface's enum
(R17 forbids a vendored header), so the value cannot be proved wrong from inside the repository.
It is proved wrong against the interface the header claims to carry, and the internal
contradiction above is committed evidence. That gap is the second half of this finding: **the
shape pin cannot detect a wrong constant value**, only drift between the header and the pin,
because both sides of it are this header. The two mechanisms that would catch it do not exist
(a committed statement of the log-level numbering, or a case that observes the level a frontend
receives).

**Smallest fix:** change the two defines to `2` and `3`, and append — never re-pin in place, per
`data/expected/libretro-abi-shape.ids`'s own "THE FILE IS FROZEN" rule — a dated note to that
file carrying the two corrected rows.

### CR-03: A second `retro_load_game` returns 0 but silently kills the game already loaded

**File:** `host/libretro/ivs_libretro.c:825-843` (no `loaded` precondition), `:946-963` (the `refuse` path)
**Category:** bug

`retro_load_game` has no precondition on `libretro.loaded`. On a loaded machine the first
`ivs_machine_load` returns `IVS_E_BAD_STATE` / `IVS_REASON_STATE_POWERED`
(`core/src/machine/machine_load.c:254-266`, stage 4 runs before stage 5's DUPLICATE_LOAD), so
control reaches the `refuse:` label with `committed == 0`, which sets `libretro.loaded = 0`
while the machine is still POWERED with all three images loaded. Every later entry point then
refuses: `retro_run` returns at its `!libretro.loaded` guard, `retro_serialize_size` returns 0,
`retro_reset` refuses. The log line the frontend receives is
`retro_load_game refused: the core refused one of the three images` — the wrong reason; the
images were fine.

**The failure it enables:** the frontend is told only that the *second* load failed, and the
*first* game is gone with no signal and no recovery short of `retro_unload_game` +
`retro_load_game`, which a frontend has no reason to attempt. This contradicts
`ivs_libretro.h:281-282`: "Returns 1 on success and 0 on a named refusal, **with the machine
left exactly as it was**."

Demonstrated against the release module:

```
first load = 1  serialize_size=4299
after one run: frames=1 serialize_size=4299
second load (same content) = 0
after second load + run: frames=0 serialize_size=0      <- the first game is dead
```

**Smallest fix:** refuse early and leave everything untouched:

```c
if (libretro.loaded) {
  lr_log(IVS_RETRO_LOG_ERROR, "retro_load_game refused", "a game is already loaded; unload it first");
  return 0;
}
```

---

## Warnings

### WR-01: The whole 31-binding input path has no behavioural case, which is how CR-01 shipped

**File:** `tests/ivs_libretro_probe.c:73-80`
**Category:** missing coverage

`on_state` returns `0` for every port, device, index and id, and `on_poll` only counts. Nothing
in the phase ever asserts a control: `grep -n 'DISC\|ANALOG' tests/*.c tests/*.sh` finds only
the three shape rows. The input pin proves the *table* is total (I17); it says nothing about
whether the artifact reads the table correctly, and the predicate that consumes it
(`lr_disc_word`) has no check, no stand-in and no liveness guard — the exact triple the project
requires of every mechanism. CR-01 is the direct consequence.

**Smallest fix:** one case that drives `ivs_libretro_probe` with a scripted `on_state` (a
`--press <token>` argument) and asserts, for each of the 31 rows, that exactly the one
`IVS_CTRL_*` bit named by `libretro-input.ids` is set — the table is already the expectation, so
the case reads the committed file and no number is typed.

### WR-02: `retro_load_game` opens the frontend-named content path with no stat and blocks forever on a FIFO

**File:** `host/libretro/ivs_libretro.c:262` (`fopen`), reached from `:880`
**Category:** bug (availability), accepted threat with an acceptance that does not cover the artifact

`lr_read_file` calls `fopen(path, "rb")` with no preceding `stat`. `open(2)` on a FIFO with no
writer blocks indefinitely, so a frontend handed a FIFO — or a character device — as content
hangs inside `retro_load_game` with no timeout, no log line and no way back. The same applies to
`exec.bin` and `grom.bin` inside the frontend-named system directory.

Demonstrated against the release module (still running after 4 s, then killed):

```
mkfifo "$t/fifo.ivsc"
ivs_libretro_probe ivs_retro_libretro.dylib "$t/sys" "$t/fifo.ivsc"   # never returns
```

The phase recorded this as accepted (`T-31-04`, `31-01-SUMMARY.md` "Stubs, threat flags and the
tier ceiling"), justified by "the suite's watchdog judges a blocking open as `hung` — a failure,
never a pass". That statement is true of `tests/runner-process-tap.sh:327-344` and says nothing
about the artifact: a frontend has no `wd_start`. W21/W25's rule is that a reader stats before
it opens; this is a reader.

**Smallest fix:** open, then `fstat` the descriptor and refuse anything that is not a regular
file by name (`IVS_RETRO_LOG_ERROR, "retro_load_game refused", "the content path is not a regular file"`).
`fstat`-after-`open` avoids the Darwin `$INODE64` spelling the plan was avoiding, and does not
widen the import set (`fstat` is not yet allowed — one row, or `open`+`fstat` instead of
`fopen`).

### WR-03: `retro_set_environment` clears the log writer, then logs a refusal that can never reach the frontend

**File:** `host/libretro/ivs_libretro.c:545` and `:556-558` vs `:563-565`
**Category:** unreachable refusal

`libretro.log = NULL` is assigned on line 545; the `GET_LOG_INTERFACE` fetch that would set it
happens on lines 563-565, *after* the `SET_PIXEL_FORMAT` branch that calls
`lr_log(IVS_RETRO_LOG_ERROR, "pixel format refused", …)` on line 556. `lr_log` returns
immediately when `libretro.log == NULL`, so that named refusal is dead code on every call.

Demonstrated with a frontend that refuses `SET_PIXEL_FORMAT` and answers `GET_LOG_INTERFACE`:

```
LOG: ivs: retro_load_game refused: the frontend did not accept XRGB8888     <- only line received
first load = 0                                                             <- no "pixel format refused" line
```

The refusal is still reported to the frontend as the callback's `0`, so nothing is silently
accepted; what is lost is the *named* half, which is what the module promises everywhere else.

**Smallest fix:** move the `GET_LOG_INTERFACE` block (lines 560-565) above the
`SET_PIXEL_FORMAT` block.

### WR-04: The input table's totality can be satisfied by a row the artifact never reads

**File:** `tools/check/libretro-input.sh:77-95`, `host/CMakeLists.txt:167-170`,
`host/libretro/ivs_libretro.c:348-350`
**Category:** check that can only report the covered half

`libretro-input.sh` validates three columns, the `mapped`/`unmapped:<reason>` state, the
`-`/id pairing and blanks. It does not validate that the frontend-id token names something the
artifact can act on. `host/CMakeLists.txt` transcribes `joypad:<port>:<BUTTON>` textually into
`${port}u` with no range check, and `lr_sample_input` silently `continue`s for any
`b->port >= IVS_INPUT_CONTROLLER_WORDS`. A row therefore passes every check and is dead:

```
$ awk ... 'sub(/joypad:0:B/,"joypad:7:B")' data/expected/libretro-input.ids > /tmp/port.ids
$ sh tools/check/libretro-input.sh /tmp/port.ids data/expected/input-bits.ids
-- libretro-input mapped=31/31 unmapped=0 total=31          exit 0
```

The same hole exists for an analog row whose sign pair is `0:0` (no class test can reach it) and
for a `joypad` button id outside 0..15. The phase's own words are "a bit that is neither is
refused by name" (I17) and "a check that can only ever report zero" is a top-priority finding —
here the check reports `mapped` for a mapping that can only ever report nothing.

**Smallest fix:** in the same awk pass, refuse a port outside `0..3` and a sign pair of `0:0`
(`-- FAIL libretro-input-unreachable: <name>`), and mirror the two range checks in the CMake
generator so a hand edit is a configure error as well.

### WR-05: `libretro-input.sh` prints a pass line whose own arithmetic is false on a duplicate row

**File:** `tools/check/libretro-input.sh:100-103`
**Category:** a printed figure that disagrees with the file it names

`mapped` and `unmapped` count *rows*; `total` counts *distinct names* (`sort -u` on line 63).
A bit listed twice — the natural way to add a row — makes the three figures disagree and the
script still exits 0:

```
$ printf 'IVS_CTRL_KEY_1 - unmapped:no_frontend_id\n' >> /tmp/dup.ids
$ sh tools/check/libretro-input.sh /tmp/dup.ids data/expected/input-bits.ids
-- libretro-input mapped=31/31 unmapped=1 total=31          exit 0     (31 + 1 != 31)
```

That directly contradicts the script's own header ("`mapped + unmapped = total` is a printed
arithmetic fact") and `data/expected/libretro-input.ids`'s ("`mapped + unmapped = 31` is printed
on every run by tools/check/libretro-input.sh"). The gate's case *does* catch it
(`tests/runner-process-tap.sh:3368` asserts `_m + _u == _t`), so the gate is safe; but
`tools/check/libretro-input.sh` is the artifact I17 names and the one plans run bare, and on its
own it prints a self-refuting pass line.

**Smallest fix:** add `sort | uniq -d` over `$tmp/table.rows`'s first column and refuse by name
(`-- FAIL libretro-input-duplicate: <name>`) before the counts are taken.

### WR-06: The import allowlist is only ever *subtracted*, so a new row admits a new capability and `allowed=<n>` is compared to nothing

**File:** `data/expected/libretro-imports.ids:1-20`, `tests/runner-process-tap.sh:3038`
**Category:** count gate compared to nothing

`host-symbols.sh` subtracts `libretro-imports.ids` from the object's undefined names; whatever
remains is refused. Nothing constrains what may be *added*. Appending `open`, `getenv`,
`clock_gettime`, `socket` or `system` to that file would be admitted silently, and the case's
token would simply print a larger number:

```c
imports_token="# -- libretro-imports allowed=$rows outside=$outside"   // $rows = the file's own row count
```

`allowed=` is therefore a report of the file, never a gate on it, and the phase's exit line
carries it as `allowed=<n>` with the `<n>` unspecified — so growth is invisible to the exit
line, to `FE-01`'s evidence cell and to the registry. The header's rule ("A name added here is a
new capability, never an adjustment") is policy with no mechanism behind it, and the two
incidents that proved the checker live (`__chkstk_darwin`, `__gmon_start__`) were both found by
a gate run, not by a committed control.

**Smallest fix:** give the checker a deny set it refuses even when listed — the header already
enumerates it (`open`, `openat`, `opendir`, `readdir`, `stat`, `socket`, `connect`, `getenv`,
`clock_gettime`, `time`, `system`, `popen`) — as `--deny <name>` repeatable, refused as
`host-symbols-import-forbidden`. That turns the header's prose into a mechanism and needs no new
committed file.

### WR-07: The one-frame probe discards the pixel pointer, so a frame of nothing passes `frames>=1`

**File:** `tests/ivs_libretro_probe.c:45-52` (`(void)data;` then `counts.frames++`)
**Category:** test that passes on an empty result

`on_video` counts a frame when `width && height` and never looks at `data`. The case's verdict
is `frames >= 1` (`tests/runner-process-tap.sh:3322`), so a module that delivered a frame whose
every pixel is `IVS_PIXEL_BLANK`, or a `NULL`-data dupe, satisfies it identically. The probe's
own header claims more than it checks: "a run that delivered nothing cannot pass on a comparison
of nothing" — true of *calls*, not of *content*.

**Smallest fix:** in `on_video`, require `data != NULL` and count a second figure,
`distinct` 32-bit words (or simply "at least one word differs from the first"), then require
`distinct >= 2` in the verdict and print it on the `-- libretro-frame` line. Two distinct
pixels is the cheapest statement that the palette path produced something.

### WR-08: The rights ledger now carries two rows for the same strings with different dispositions, and neither names the other

**File:** `data/rights/libretro-core-info.json:4-9` vs `data/rights/core-info-strings.json:3-8`
**Category:** record conflict / blank treated as agreement

`core-info-strings` is `owner-local-only` with the note "the descriptive strings a frontend
reports may be read from the owner's own build output and **never committed**". The new
`libretro-core-info` row is `cleared` and says the file "is authored by this project and carries
only facts this tree can print from its own build output: its own name, its own declared
extensions, and the firmware it expects the frontend to place" — i.e. the same strings, and
Phase 32 will commit the file that carries them. The new row's note addresses only the *token
list* ("a non-empty list here would make one row refuse what another clears") and never mentions
`core-info-strings`'s disposition. A reader of the ledger cannot tell which row governs the
`.info`'s `display_name`/`supported_extensions`, and Phase 32 will resolve it by accident.

**Smallest fix:** append one sentence to `libretro-core-info.json`'s note naming
`core-info-strings` and stating the split (the authored `.info` is cleared; strings read back
out of an owner's own run stay `owner-local-only`), or append the mirrored dated note to
`core-info-strings.json`. Records are appended to, never rewritten.

---

## Info

### IN-01: The shape exit token `<m>/<m>` is one file's count printed twice

**File:** `tools/check/libretro-shape.sh:123-124`

`m=$(grep -c . "$tmp/want.rows")` and the pass line prints `"$m" "$m"`. Both halves come from
`data/expected/libretro-abi-shape.ids`, so the token can never print a disagreement — unlike
`libretro-abi exported=<have>/<want>`, whose two halves come from two readers. The header is
honest about this ("the committed file's own data-row count, read here and never quoted"), and
the case's `ok`/`not ok` is the real gate, so nothing false can pass. Recorded because a
stranger reading the exit line learns the row count and not that the comparison passed.
*Suggestion:* print the probe's own trailer count on the left (`<printed>/<committed>`) and make
the check refuse a mismatch — which also closes IN-02.

### IN-02: The shape check ignores the probe's `rows=` trailer and silently drops rows of any other kind

**File:** `tools/check/libretro-shape.sh:66-67`

Only `pointer=` is parsed out of the trailer; `rows=` is discarded, and `have.rows` is filtered
to `$1 == "size" || $1 == "offset" || $1 == "enum"`. Demonstrated with a probe that prints the
61 committed rows, one extra row of a kind the filter drops, and `rows=62`:

```
-- libretro-abi-shape 61/61          exit 0
```

`tests/ivs_libretro_shape.c:23-25` claims the trailer's count "is checked against the printfs
below by the check script's both-directions comparison" — it is not. Nothing false passes today
(the only producer of rows is `row_size`/`row_offset`/`row_enum`), but a pinned quantity printed
under a fourth kind would vanish instead of being reported as `(no shape row)`.
*Suggestion:* parse `rows=` and refuse it unless it equals the count of `have.rows`; also drop
the kind filter and refuse an unknown kind by name.

### IN-03: A missing *probe* is reported under the *inventory* token

**File:** `tools/check/libretro-shape.sh:37-40`

`[ ! -f "$probe" ]` prints `libretro-abi-shape-inventory-missing: <probe>` — the same token as a
missing or non-regular `libretro-abi-shape.ids` on line 46. The case's judge wrapper
(`tests/runner-process-tap.sh:3223`) matches `libretro-abi-shape-[a-z-]*`, so the two causes are
indistinguishable to a stand-in that declares the complete token set.
*Suggestion:* use `libretro-abi-shape-probe` for the missing probe (the token already exists, on
lines 63, 69 and 77).

### IN-04: `retro_get_memory_data`/`retro_get_memory_size` branch on the four ids and then return the same value on both paths

**File:** `host/libretro/ivs_libretro.c:997-1015`
**Category:** necessity

```c
if (id == IVS_RETRO_MEMORY_SAVE_RAM || … || id == IVS_RETRO_MEMORY_VIDEO_RAM) { return NULL; }
return NULL;
```

The guarded-against state — an unrecognised memory id — cannot change the answer, so the branch
is unreachable in effect: both arms return `NULL` (and both return `0u`). The four constants
remain worth pinning (they are the interface's vocabulary and the shape file pins them); the
branch adds nothing. The comment claims the branch makes the refusal "a recognised answer for
each region rather than one silent NULL for every number", which the code does not do.
*Suggestion:* keep the comment, drop the branch (`return NULL;` with the four ids named in the
comment), or make the distinction real by logging the recognised ids at ERROR — but not both
halves as they are.

---

## Observations (not findings — no defect demonstrated)

- `host/libretro/ivs_libretro.c:369` and `:687`: `IVS_LIBRETRO_EVENTS_MAX 8` and its two
  refusals. The core applies every event whose `at_tick` is at or before the first unit's start
  (`core/src/machine/machine_bound.c:670`), and the module's event carries `at_tick = time_ticks`
  with `target_ticks = time_ticks + nominal_frame_ticks`, so at most one event is ever pending
  and the schedule is reset on every consumption (`:728-731`). Reaching the cap needs eight
  consecutive frames in which the core begins no unit at all — I could not construct that state,
  so I am not calling it a finding. If it *is* reached, the refusal at `:687` is permanent (there
  is no path that clears `sched_n` again), which is why it is worth a second look rather than a
  dismissal.
- `tests/ivs_libretro_probe.c:34`, `:36`, `:68-71`: `counts.polls` and `counts.pixel_format` are
  collected and never read by the verdict. `pixel_format` is covered indirectly (a non-XRGB8888
  answer makes `retro_load_game` refuse), `polls` is not covered at all.
- `host/libretro/ivs_libretro.c:56-58`: `IVS_LIBRETRO_EXEC_BYTES 8192`, `_GROM_BYTES 2048`,
  `_CART_MAX_BYTES 131256` restate `core/src/memmap/memsys.h:50-51` and
  `core/src/content/ivsc.h:27`, which are private headers the adapter cannot include. The
  comment names each source, and the core refuses a wrong length anyway, so this is a
  transcription with a stated provenance rather than a vendored table.
- `ivs_libretro.h:121-132`: the block is titled "Environment commands the adapter **answers**";
  the module *issues* these four and answers none. Wording only.
- `data/expected/libretro-imports.ids:20-23`: `outside=` can only ever be `0` on a passing run,
  because `host-symbols.sh` defines it as the count of *disallowed* imports. That is honest and
  documented in the case; it is noted only so the exit token `outside=0` is not read as a
  measurement of anything beyond "the checker passed".

---

_Reviewed: 2026-12-01T05:40:30Z_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: standard_
