---
phase: 23-a-way-to-look
requirement: TOOL-10
exit: "exit B — the list is closed, nothing was decided"
commit_range: 07e0b026..beecd856
commit_range_as_briefed: 9586a66..HEAD
depth: deep
reviewed: 2026-11-28
status: fixed
fixed_at: 2026-11-28
fix_commit: 22476c02
files_reviewed: 42
files_reviewed_list:
  - tools/present/present.c
  - tools/present/present.h
  - tools/present/present_run.c
  - tools/present/CMakeLists.txt
  - tests/runner-process-tap.sh
  - tests/CMakeLists.txt
  - CMakeLists.txt
  - tools/check/rights-lib.cmake
  - tools/check/files.cmake
  - tools/check/integrity.cmake
  - tools/check/steps/c-build.sh
  - tools/check/steps/pkg-install.sh
  - tools/check/steps/release-assets.sh
  - tools/check/steps/important-gates.sh
  - data/rights/presented-owner-art.json
  - data/expected/rights.ids
  - data/expected/controls/rights.ids
  - data/expected/controls/runner-hygiene.ids
  - data/expected/pkg-selftests.ids
  - data/expected/release-assets-selftests.ids
  - data/expected/tests/runner-process.ids
  - data/expected/important-gates.ids
  - data/expected/important-gates-count.ids
  - docs/presenting.md
  - docs/RIGHTS.md
  - docs/handoffs.md
  - docs/owner-images.md
  - tools/check/controls/rights-presented-owner-art/CHECK
  - tools/check/controls/rights-presented-owner-art/EXPECT
  - tools/check/controls/rights-presented-owner-art/FORBID
  - tools/check/controls/rights-presented-owner-art/overlay/data/rights/toy-presented.json
  - tools/check/controls/rights-presented-owner-art/overlay/data/expected/rights.ids
  - tools/check/controls/rights-presented-owner-art/overlay/docs/RIGHTS.md
  - tools/check/controls/rights-presented-owner-art/overlay/tools/present/planted.c
  - tools/check/controls/rights-presented-owner-art/overlay/tools/present/planted_frame.c
  - tools/check/controls/rights-naming-ledger-pages/EXPECT
  - tools/check/controls/rights-naming-ledger-pages/overlay/docs/presenting.md
  - tools/check/controls/c-build-unlisted-present-source/CHECK
  - tools/check/controls/c-build-unlisted-present-source/EXPECT
  - tools/check/controls/c-build-unlisted-present-source/overlay/tools/present/extra.c
  - tools/check/controls/_good/tree/CMakeLists.txt
  - tools/check/controls/_good/tree/tools/present/good.c
  - tools/check/controls/_good/tree/data/expected/important-gates.ids
  - tools/check/controls/_good/tree/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-*/overlay/data/expected/important-gates.ids (ten registries)
  - tools/check/controls/important-gates-*/overlay/data/expected/important-gates-count.ids (nine counts)
  - tools/pcm/ivs_refpcm.h
  - tools/pcm/CMakeLists.txt
findings:
  critical: 0
  high: 1
  medium: 3
  low: 7
  total: 11
  necessity: 0
  fixed: 11
  declined: 0
---

# Phase 23: Code Review Report

**Reviewed:** 2026-11-28
**Depth:** deep (per-file read, every refusal re-driven against the built artifact, the link predicate re-run by hand, one containment defeat reproduced on a second checkout)
**Files Reviewed:** 42
**Status:** findings

## Summary

The limb is small and mostly does what the frozen page says. The three refusal tokens fire with the
right text, both outputs are decided before either is created, the `refs/` exception is narrow in the
direction the brief asks about, the exclusive create is `wbx` with `EEXIST` mapped to the exists
token, the two caps are converted into one unit before they are compared, the link closure is true,
the rights row landed before the first presented byte, and the whole tree is green at `HEAD`.

What is wrong is narrower and of one shape: **two guards the page and the code both claim do not
exist**, and **one refusal the page classifies as a token that the tool reports as an untokened
error**. Nothing here is a D-31 reversal and nothing here lets owner-derived bytes reach a tracked
path *of this checkout*; one finding shows they can reach a tracked path of *another* checkout.

**Scope correction.** The briefed range `9586a66..HEAD` also contains the whole of phase 22 and its
seven security-audit fix commits (`00360d07` … `10c24d7f`, including `bff6e553`'s new
`important-gates-count` limb). Phase 23's own commits are `e0531b6b`…`beecd856`; this review used
`07e0b026..beecd856`, the phase against its last pre-phase commit. `bff6e553`'s two new
`important-gates-count-{inventory-missing,missing}` tokens have no control — a real gap, but it is
phase 22's remediation, not this phase's, so it is reported here as an observation and not as a
finding. Phase 23's own use of that limb (the `gates 160→161`, `lines 435→438` expectation and the
nine toy counts) was checked and is consistent.

**Independently re-proved at `HEAD`** (not taken from the summaries):

| Claim | Re-measured |
|---|---|
| `sh tools/gate.sh` | rc 0, `gate: PASS steps=38/38 controls=418/418 … gates=161 lines=438 … pkg-selftest=22/22 release-selftest=14/14 … tests-expected=5126 tests-executed=5120 … rights-pinned=4/4 prefix-files=11 rights=21` |
| link closure, `nm -P` + the suite's own `norm()` | `ivs-present` 955 names / 181 `ivs_` / **0** `ivs_runner_`; stand-in `build/dev/runner/ivs-run` **24**; second negative `ivs_flatwrap` 0 |
| `git diff --name-only 9586a66..HEAD -- runner/` | empty (0 paths) |
| `git merge-base --is-ancestor a01da9b1 cc82530e` / `3726e9e7 cc82530e` | rc 0 / rc 0; `tools/present/` paths at `a01da9b1` = 0 |
| tracked `.ppm`/`.wav`/`.vraw`/`.ivst` | 0 |
| `--frames 2596` / `2597` / `3600` | rc 0 / rc 2 `4195706` / rc 2 `5816132` — the summary's projections reproduce exactly |
| ten overlay registries / nine overlay counts | all ten carry `toy-present control toy-control TOOL-10`; each of the nine counts equals its own registry's distinct-gate and row count (53/58, 53/56, 52/56, 53/56) |

**The six reported plan defects are real, not excuses.** Verified individually: the pack output is
`build/dev/tools/pack/ivs_pack` (no hyphen) and the shim is `libivs_retro.dylib`; `result()` prints
`ok <n> <id>` (`tests/runner-process-tap.sh:648-651`), so `^ok runner-process` can never match;
no control has `pkg-install` as its `CHECK`; `pkg-install.sh:103` does `cd "$ROOT"` and later `(cd "$1" …)`
subshells, so a relative `ROOT` breaks it; the gate prints `5126/5120`, not the plan's `5120/5114`;
and `run-controls.sh` matches every non-empty `FORBID` line as a forbidden token, so a comment there
would have become a third unmatchable token.

**Re-verified after the fixes** (`22476c02`; `sh tools/gate.sh` and `dash tools/gate.sh` both run to
completion and their last lines are byte-identical): `steps=38/38 controls=418/418 … fault-runs=238 …
gates=161 lines=438 … faults=238/238 goldens=29 … prefix-files=11 handoffs=9 … rights-pinned=4/4 …
claims=29 provisional=28` — every figure the brief pins is unmoved, and `controls=418/418` re-run on its own.
`runner-process executed=170 skipped=3 failed=0`.

**Containment defeats that did *not* work** (each driven against the built binary): `<root>/refs/../runner/x.ppm`
→ `present-output-tree`; `<root>/tools/../build/x.ppm` → refused; an outside symlink whose target is
`<root>/build` → refused; `<root>/x.ppm` → refused; `<root>/../iamverysmartvision/build/x.ppm` →
refused; a bare relative `refs/x.ppm` from an outside cwd → accepted (correct: it is outside the tree);
`refs/`, `./refs/` and `<root>/refs/` all accepted. The `refs/` exception is `strcmp(…,"/refs")` or a
`"/refs/"` prefix, so it is exactly one directory deep. **No committed id covers the `refs/../runner`
spelling** — worth adding, but not a defect.

## Findings

| Id | Severity | File:line | One line |
|---|---|---|---|
| CR-01 | high | `tools/present/present.c:173` | An unresolvable output parent is an untokened exit 2; the frozen page calls it a `present-output-tree` refusal |
| CR-02 | medium | `tools/present/present_run.c:409-411` | The page's and the code's "the header's index field is the cross-check" is never performed |
| WR-01 | medium | `tools/present/CMakeLists.txt:40` | The containment root is a configure-time literal, so any other checkout is "outside the tree" |
| WR-02 | medium | `tools/present/present.c:407-409`, `461-465` | `ff_st`/`af_st` are read by the identity check after an `fstat` failure, before they are written |
| IN-01 | low | `tools/present/present.h:53-58` | `res.reason` and `res.frames_delivered` are written and never read; `<fcntl.h>` is unused in `present.c` |
| IN-02 | low | `tools/present/present.c:308` | The frame cap is duplicated as the literal `3600` in the usage text, compared to nothing |
| IN-03 | low | `23-02-SUMMARY.md` counters | `tracked`/`files`/`hygiene-files` recorded as 3059 at the close commit, which holds 3060 |
| IN-04 | low | `tests/runner-process-tap.sh:4033` | The D-31 ordering assertion takes the *first* textual match of the token, so an earlier mention makes it vacuous |
| IN-05 | low | `docs/presenting.md:15`, `:177` | The page claims a byte-prefix freeze check that no committed reader performs |
| IN-06 | low | `tools/present/present_run.c:269`, `:411` | No check that `video_slot_bytes ≥ header + width×height`, so a short slot is a heap over-read in the converter |
| IN-07 | low | `tests/runner-process-tap.sh:3760-3773` | The bounds limb has no accepted case near the byte cap, so the cap's *boundary* is unpinned |

**Every finding in this report is closed** in `22476c02` (one commit; no new step, fault, golden or control —
`steps=38/38`, `controls=418/418`, `faults=238/238`, `goldens=29`, `prefix-files=11`, `handoffs=9`,
`rights-pinned=4/4`, `claims=29`, `provisional=28`, `gates=161`, `lines=438`, all unmoved). The per-finding
dispositions are the `**Disposition:**` lines below. `docs/presenting.md` was not edited; `runner/` was not
edited (`git diff --name-only 9586a66 HEAD -- runner/` prints nothing); the one finding whose correct answer
is a stated limit rather than a mechanism (WR-01) is recorded as such in the tool's own header.

---

### CR-01: an unresolvable output parent is an untokened exit 2, not the `present-output-tree` refusal

**Severity:** high
**File:** `tools/present/present.c:173` (returned as `PR_OPEN_ERROR` at `:211`, printed by the
`default:` arms at `:349-350` and `:361-362`)

**Issue.** `docs/presenting.md:94` places the unresolvable-parent case *inside* the
`present-output-tree` token block: "A parent that cannot be resolved is a refusal and never a blind
write." The page defines a refusal at `:62` as exit 1 with `ivs-present: <token>: <detail>`.
`pr_inside_tree` returns `-1` for that case, `pr_check_output` maps `-1` to `PR_OPEN_ERROR`, and
`main` prints it with `pr_error` — exit 2, no token. The tool's own header comment
(`present.c:16-18`) repeats the page's word: "an unresolvable parent refuses". Nothing in the suite
covers it: the tree id's three spellings (`$root/build/…`, `$root/tools/../build/…`, a symlink to
`$root/build`) all have resolvable parents, and the surface id compares token *literals*, which are
all present.

**Evidence** (built artifact, zero-filled images the case's own way):

```
$ env "CI=" "GITHUB_ACTIONS=" build/dev/tools/present/ivs-present --exec $T/e.bin --grom $T/g.bin \
    --frames 2 --frame-out $T/nodir/x.ppm --audio-out $T/a2.wav
ivs-present: cannot resolve the output directory /var/folders/.../tmp.RoDrGQepaF/nodir
rc=2
```

The same arm also swallows two other page-visible cases: a trailing slash on a path whose parent does
not exist (`--frame-out $T/a3.ppm/` → same line, rc 2) and an over-long path
(`present.c:168-171`). An operator or a script that distinguishes "refused" (1) from "error" (2) reads
a containment refusal as a file error, and the one refusal class the page states in the token block is
the only one with no id.

**Remediation:** return `PR_OPEN_REFUSED_TREE` (with the detail unchanged) when the parent cannot be
resolved, and add a fourth spelling to `runner-process.present.neg.present-output-tree` asserting
`present-output-tree` and exit 1 for `--frame-out <tree>/build/nodir/x.ppm`.

**Disposition:** `fixed` in `22476c02`. `pr_check_output` maps every `-1` from `pr_inside_tree` (an
unresolvable root, an unresolvable parent, a path too long to hold) to `PR_OPEN_REFUSED_TREE`, keeping the
detail the resolver filled: exit 1, one `ivs-present: present-output-tree: <detail>` stderr line, no file. The
id gains limb (b2), `--frame-out <tree>/build/nodir/present-probe.ppm`, asserting exit 1, exactly one stderr
line, the token text, no created directory, and that the accepted `refs/` sound was still not created because
both outputs are decided before either is opened. Driven by hand before and after: `rc=2
ivs-present: cannot resolve the output directory nodir` → `rc=1 ivs-present: present-output-tree: cannot
resolve the output directory nodir`.

---

### CR-02: the slot header is never parsed, so the "cross-check" the page and the code both claim does not exist

**Severity:** medium
**File:** `tools/present/present_run.c:409-411`

**Issue.** `docs/presenting.md:32` states the seam's own guard: "the header's index field is the
cross-check that the slot is a frame and never a re-derivation of one." `present_run.c:409` repeats it
verbatim — and then does nothing with it:

```c
/* The index plane starts past the 32-byte header; the header's be32 index field is the cross-check that
 * the slot is a frame, never a re-derivation of one, so nothing here parses the plane's meaning. */
if (ivs_frameppm_convert(last_slot + IVS_FRAME_HEADER_BYTES, info.video_width, info.video_height, ppm, ppm_bound,
                         &ppm_written) != IVS_FRAMEPPM_OK ||
```

The header layout is published (`core/include/ivs/ivs_machine.h:114-126`: be64 tick at 0, be64 index
at 8, be32 width at 16, be32 height at 20, be32 flags at 24) and the slot is copied whole into
`last_slot`, so the fields are there to read. No code in `tools/present/` reads any of them:

```
$ grep -n "header\|index\|be32\|be64\|IVS_FRAME" tools/present/*.c tools/present/*.h
present_run.c:409:  /* The index plane starts past the 32-byte header; the header's be32 index field is the cross-check that
present_run.c:411:  if (ivs_frameppm_convert(last_slot + IVS_FRAME_HEADER_BYTES, ...
```

This is the phase-22 review's own defect class (CR-01 there: "a field the join trusts and compares to
nothing") recurring one phase later, and it is the only guard the page names that the tool states and
does not have. It is not a memory-safety issue — `last_slot` is `video_slot_bytes` long and the
conversion reads at most `width×height` past the header (see IN-06 for the case where even that is not
checked) — it is a claimed check that a reader of either file would believe exists.

**Remediation:** read `be64 index` (offset 8), `be32 width` (16) and `be32 height` (20) from
`last_slot` and refuse with `PR_REASON_HARNESS` on a mismatch with `info.video_width/height`; or delete
the sentence from `present_run.c` and append a `## Amendments` note recording that the page's
cross-check did not ship.

**Disposition:** `fixed` in `22476c02`, by implementing the cross-check — the page is the oracle, so the
sentence stays and the code now earns it. `pr_be64`/`pr_be32` read the header of every whole slot the run
returns, and each must carry `index == res->frames_delivered` (the count of slots this capture has already
accepted; `row->count` is counted from the power-on reset the capture performs) and `width`/`height` equal to
`ivs_info`'s. A mismatch is exit 2 with the four numbers in the detail. Only those four fields are read, so no
plane meaning is parsed and the page's reading rules are intact. This also makes `frames_delivered` a read
field instead of a write-only one (IN-01). Verified over 2, 300 and 2596 frame events against the built
artifact, and by the committed `refs/` and bounds limbs, which would fail if the cross-check refused a legal
run. The `PR_REASON_HARNESS` code the remediation names no longer exists — the reason enum was itself
write-only (IN-01) — so the refusal is the tool's ordinary untokened exit-2 line.

---

### WR-01: the containment root is a compile-time literal, so a second checkout is "outside the tree"

**Severity:** medium
**File:** `tools/present/CMakeLists.txt:40` (with `tools/present/present.c:155`)

**Issue.** `target_compile_definitions(ivs_present PRIVATE "IVS_PRESENT_TREE_ROOT=\"${PROJECT_SOURCE_DIR}\"")`
bakes one absolute path into the binary at configure time, and `pr_inside_tree` compares every output's
physical parent against exactly that path. The page's rule is about "the work tree"
(`docs/presenting.md:90-95`) and `docs/handoffs.md`/`docs/owner-images.md` now state the limb "never
writes into a tracked path" — but the binary protects precisely one directory. Any other checkout of
the same repository (a second clone, a `git worktree`, a copy taken before a configure) is physically
outside that directory and therefore accepted.

**Evidence.** Built the real binary in the real tree, unpacked a second checkout of `HEAD` outside it,
and drove the limb into that checkout's tracked `runner/`:

```
$ git archive HEAD | tar -x -C /tmp/ivs2
$ env "CI=" "GITHUB_ACTIONS=" build/dev/tools/present/ivs-present --exec $T/e.bin --grom $T/g.bin \
    --frames 2 --frame-out /tmp/ivs2/runner/leak.ppm --audio-out /tmp/ivs2/runner/leak.wav
rc=0
-rw-r--r--  1 jon  wheel  45806 Nov 28 12:42 /tmp/ivs2/runner/leak.ppm
-rw-r--r--  1 jon  wheel   3248 Nov 28 12:42 /tmp/ivs2/runner/leak.wav
```

The guard fails closed in the neighbouring case (if the configure-time root no longer exists,
`realpath` fails and *every* output is refused), which is the right direction but makes the boundary a
property of the build, not of the invocation. Within this checkout the guard is sound — every
spelling the brief lists was driven and refused.

**Remediation:** resolve the root at run time from the executable's own path (or require an explicit
`IVS_PRESENT_TREE_ROOT` from the environment and refuse when it is unset) rather than from
`${PROJECT_SOURCE_DIR}`; failing that, record the limit in the page's `## Amendments` and in
`docs/handoffs.md`'s new sentence, which currently overstates it.

**Disposition:** `fixed — recorded limit` in `22476c02`, taking the second option the brief allows. The root
stays `${PROJECT_SOURCE_DIR}`, resolved physically at run time, and `present.c`'s header now states what "the
work tree" means: the tree the binary was configured against, exact for every spelling inside it, failing
closed when the root no longer resolves, and accepting a second checkout because that checkout is physically
outside it. `tools/present/CMakeLists.txt` carries the same statement beside the define. The run-time
alternative was rejected on the merits rather than for cost: a binary copied out of its tree has no tree to
resolve, so resolving from the executable's own location either refuses every output on a PATH invocation or
moves the boundary rather than closing it — and the exploit in the Evidence above (`git archive` into
`/tmp/ivs2`, which carries neither `.git` nor a build) is not closed by any resolution the tool can perform.
`docs/presenting.md` is not edited; its `:90-95` sentence stays a claim about the tree the limb belongs to.
The committed id still refuses `$root/build/…`, `$root/tools/../build/…` and the in-tree symlink, and still
accepts `refs/` — unchanged and re-run green.

---

### WR-02: the identity check reads `ff_st`/`af_st` after a failed `fstat`

**Severity:** medium
**File:** `tools/present/present.c:407-409` and `:461-465`

**Issue.** `ff_created` is set to `1` *before* `fstat` fills `ff_st`:

```c
  ff_created = 1;
  if (fstat(fileno(ff), &ff_st) != 0) {
    rc = pr_error("cannot stat the picture's file");
    goto cleanup;
  }
```

and `cleanup` then does `if (ff_created != 0) pr_remove_identity(frame_out, &ff_st);`. On that path
`ff_st` is an uninitialised stack `struct stat`, compared field-wise against a fresh `lstat`. Two
consequences, both of which break D23-09's stated rule: the partial file this invocation created may
**not** be removed (a file left behind after an exit-2, which the page's exit table forbids), and if
the garbage happens to match the current file's `(st_dev, st_ino)` — the only case where the compare
is "right" — it unlinks whatever is at that path, including a file someone else put there in the
window. `af_st` has the identical shape at `:431-433`. `fstat` on a just-created descriptor is not
realistically failable, which is why this is medium and not high; it is still an uninitialised read on
a path the phase's own safety argument depends on.

**Remediation:** set `ff_created`/`af_created` only *after* `fstat` succeeds, or `memset` both `struct
stat` values at declaration.

**Disposition:** `fixed` in `22476c02`, both halves: both `struct stat` values are `memset` at the top of
`main`, and `ff_created`/`af_created` are set only after their own `fstat` returns 0, so
`pr_remove_identity` is reached only with an identity observed on this invocation's own descriptor. A failed
`fstat` is now an exit-2 file error that removes nothing: the frozen page's "no file left behind" clause is
exit 1's, and the alternative — unlinking on a pair the limb never read — is the defect this finding names.

---

### IN-01: `res.reason` and `res.frames_delivered` are write-only; one unused include

**Severity:** low
**File:** `tools/present/present.h:53-58` (the `PR_REASON_*` block), `tools/present/present.c:36`

**Issue.** `pr_capture` sets `res->reason` at sixteen sites and `res->frames_delivered` once;
`present.c` reads neither (`grep -n "reason\|frames_delivered" tools/present/present.c` → no output).
`present.h:56-58` justifies the enum as existing "so a caller's detail can say which bound or which
file class stopped it" — the caller never does; the detail is written by `pr_capture` itself. The
second clause (the tool never reports a bound failure as a token) is true, but it is true because
`main` uses `pr_error`, not because of the enum. `<fcntl.h>` is included in `present.c` and never used
(no `open`, no `O_*`).

**Remediation:** either read `res.reason` in `main` (e.g. to keep the bound/file distinction in the
detail) or drop the field and its paragraph; drop the `#include <fcntl.h>`.

**Disposition:** `fixed` in `22476c02`, by dropping it: `int reason`, the four `PR_REASON_*` defines, the
`pr_reason()` helper and its sixteen call sites are gone (each site returns `PR_EXIT_ERROR` directly), and
`present.h` records why a field the caller never read is not carried. `frames_delivered` is kept because the
CR-02 cross-check reads it. `#include <fcntl.h>` is dropped from `present.c`; `present_run.c` keeps its own,
which it uses for `open`/`O_RDONLY`.

---

### IN-02: the frame cap is duplicated as a literal in the usage text

**Severity:** low
**File:** `tools/present/present.c:308`

**Issue.** `return pr_usage("--frames must be a whole count from 1 to 3600");` spells `PR_FRAMES_MAX`
as a literal. `runner-process.present.surface`'s bounds limb compares `docs/presenting.md`'s
`## Liveness guards` integers against `present.h`'s two defines and reads nothing else, so a change to
`PR_FRAMES_MAX` would leave the tool printing a bound it does not enforce and no id would notice.
(`PR_BYTES_MAX`'s message is correctly printed from the macro, `present.c:381`.)

**Remediation:** print the macro (`"--frames must be a whole count from 1 to %u"`, `PR_FRAMES_MAX`).

**Disposition:** `fixed` in `22476c02`. The message is built with `snprintf` from `PR_FRAMES_MAX`, exactly as
the byte-cap message is built from `PR_BYTES_MAX`; the printed text is unchanged today (`--frames must be a
whole count from 1 to 3600`, driven against the built artifact).

---

### IN-03: the summary's `tracked`/`files`/`hygiene-files` are one short of the close commit

**Severity:** low
**File:** `.planning/phases/23-a-way-to-look/23-02-SUMMARY.md` (Task 3 block 9 and the counters table)

**Issue.** The record states `tracked=3059 artifacts-tracked=0` "at the phase's last commit, not only
at Task 2's", and the counters table says `tracked`, `files`, `hygiene-files` moved "3041 → 3059".
The figures were measured at `77012bf6`; the phase's last commit is `beecd856`, which added
`23-02-SUMMARY.md` itself:

```
$ git ls-tree -r 77012bf6 --name-only | wc -l   → 3059
$ git ls-tree -r beecd856 --name-only | wc -l   → 3060
$ sh tools/gate.sh  → … tracked=3060 … files=3060 … hygiene-files=3060
```

Project policy is "recompute, never quote"; these three tokens are asserted in no direction, so this is
low, but the sentence "at the phase's last commit" is the part that is wrong.

**Remediation:** restate the three tokens as 3060 with the close commit named, or drop the "last
commit" claim.

**Disposition:** `fixed` in `22476c02`. Re-measured: `git ls-tree -r beecd856 --name-only | wc -l` → `3060`
(and `77012bf6` → `3059`). Task 3 block 9 and the counters paragraph now name `beecd856` and `3060` and record
that the earlier figure was `77012bf6`'s; the `## Deviations` sentence that quoted 3059 names the close commit
too. The Task 2 block 9 measurement is left at `3059` because it was taken at Task 2's commit, where it is
right.

---

### IN-04: the D-31 ordering assertion takes the first textual match, not the guard line

**Severity:** low
**File:** `tests/runner-process-tap.sh:4033`

**Issue.** `_guard=$(grep -n -F -e 'frame-ppm-user-content' "$root/runner/exec.c" | sed -n 's/:.*//p' | head -n 1)`
— the *first* line anywhere in `runner/exec.c` that contains the token. Today that is the `ex_observe`
call at `runner/exec.c:1541`, which is the right line (`:1542` is the `ex_create` call site, and
`_call` correctly takes `tail -n 1`). But `runner/` is the one tree the phase must not touch, and the
next phase that may touch it will likely add prose: a comment, a refusal table or a doc-comment
mentioning `frame-ppm-user-content` above line 1541 would silently become the asserted "guard", and
the ordering comparison would pass even if the real guard moved below the call — the exact regression
ROADMAP criterion 3 names. Nothing proves this limb can fail.

**Remediation:** anchor on the call itself
(`grep -n -F -e 'ex_observe(&x, IVS_RUNNER_OBS_HARNESS_FAIL, "frame-ppm-user-content")'`) so the
position asserted is the statement, not the first mention.

**Disposition:** `fixed` in `22476c02`, exactly as remediated: the grep is anchored on the `ex_observe(&x,
IVS_RUNNER_OBS_HARNESS_FAIL, "frame-ppm-user-content")` statement, so the line asserted is the guard and not
the first mention of the token. The limb still reads `1541 < 1542` at `HEAD` and the id is green; a moved
statement, a deleted statement, or a comment placed above it now reports `d31-order` instead of passing.
`runner/exec.c` was not touched.

---

### IN-05: the page claims a byte-prefix freeze check that no reader performs

**Severity:** low
**File:** `docs/presenting.md:15` and `:177`

**Issue.** The page says twice that "the freeze check is a byte-prefix comparison over everything
above that section". No committed mechanism does that for this page:

```
$ grep -rn "Amendments" tools/check tests/ data/expected/   → no output
```

The only committed reader of the page is `runner-process.present.surface`, and it compares the
`## Refusal tokens` block's three literals and the `## Liveness guards` integers — not a prefix. The
`docs/inspection.md` precedent has the same shape, so this is a family of prose claim rather than a
23-02 slip; it still tells a future agent that an edit above `## Amendments` is caught when it is not.

**Remediation:** either commit the prefix check (a digest of the text above `## Amendments` in
`data/expected/`, compared by the surface id) or reword the two sentences to describe the two
comparisons that do exist.

**Disposition:** `fixed` in `22476c02`, by committing the check inside the existing
`runner-process.present.surface` id — the page cannot be reworded, so the mechanism had to arrive. The id
digests every byte above `## Amendments` (`awk '/^## Amendments$/{exit}'` piped through `cmake -E sha256sum`,
the project's own digest helper) and compares it with one pinned value,
`cba35fb21d7b41c6a97e4638501b4fe12c8d579dd2ef9ce283a888fdba0828e4`, over 174 lines / 12,279 bytes. An appended
amendment does not move it — that is the page's own rule — and an edit above the line does. The stand-in is a
doctored copy with the first heading changed, and `surface-freeze` is the reason a dead comparison reports.
The pin is a literal in the suite, like the `45806` picture size beside it, not a new file: no golden, fault,
step or control is added.

---

### IN-06: no check that the slot is at least `header + width × height`

**Severity:** low
**File:** `tools/present/present_run.c:269` (the layout guard) and `:411` (the read)

**Issue.** `info.video_slot_bytes` is validated only as nonzero and `≤ PR_SLOT_MAX`, and
`info.video_bytes_per_frame` only as nonzero. `last_slot` is `malloc(video_slot_bytes)` and
`ivs_frameppm_convert` then reads `video_width × video_height` bytes starting at
`last_slot + IVS_FRAME_HEADER_BYTES`. If a profile ever published a slot smaller than its own geometry
— the two fields are independent in `ivs_info` — that read is past the heap allocation rather than a
refusal. Unreachable with the one registered profile (`video_bytes_per_frame = slot_bytes` at
`core/src/machine/machine.c:388`, 32 + 159×96 = 15296 here), so this is defence in depth, not a live
bug.

**Remediation:** extend the `present_run.c:269` guard with
`info.video_slot_bytes < IVS_FRAME_HEADER_BYTES + (uint64_t)info.video_width * info.video_height`
(the overflow-safe form) and refuse with `PR_REASON_FILE`.

**Disposition:** `fixed` in `22476c02`, in the overflow-safe form, as a separate refusal beside the layout
guard so the detail names the three numbers (`the profile's N-byte slot cannot hold its WxH plane`). It is
exit 2 with no token, which is where the page puts a file-class error; the reason enum the remediation names
is gone (IN-01). Unreachable with the registered profile (32 + 159 x 96 = 15,296 = `video_slot_bytes`), so it
is defence in depth, and the gate is green with it in place.

---

### IN-07: the bounds limb has no accepted case near the byte cap

**Severity:** low
**File:** `tests/runner-process-tap.sh:3760-3773`

**Issue.** The id's accepted case is `--frames 100` (160,250 bytes) and its refused case is
`--frames 3000` (4,846,784 bytes). The `4194304-byte cap` grep does pin the constant's value, and the
`--frames 3000` limb does catch the frames-vs-bytes unit bug the plan fixed twice. But nothing asserts
an accepted count *near* the cap, so a check that bound far too early (e.g. comparing `2 × bound + 44`)
would pass every limb while silently refusing legal runs. I measured the real boundary by hand —
`--frames 2596` rc 0, `--frames 2597` rc 2 with `4195706` — and the summary records the same pair, but
no committed case reads them.

**Remediation:** add `--frames 2596` to the accepted limb and keep `--frames 3000`; or change the
refused case to `2597` so the boundary itself is the assertion.

**Disposition:** `fixed` in `22476c02`, taking the first option: the id gains an accepted `--frames 2596`
limb (exit 0, both files non-empty) and keeps the refused `--frames 3000` limb. That covers both directions —
a cap that binds too early fails on 2596, a cap that binds too late (or a `2 x bound + 44` unit bug) fails on
3000 — which pinning only `2597` would not do. Measured against the built artifact: 2596 → rc 0, picture
45,806 bytes, sound 4,158,998 bytes; 2597 → rc 2, `the projected sound of 2597 frames is 4195706 bytes`.
Cost: the suite's wall time moved 21s → 24s on this machine, inside the gate's existing budget; no step,
fault, golden or control is added.

---

## What was checked and found sound

- **Refusal order and the two-outputs-before-either-created rule.** Driven: `--frame-out $T/n1.ppm
  --audio-out $R/build/n1.wav` → `present-output-tree`, `$T/n1.ppm` absent; `--frame-out $T/n2.ppm
  --audio-out $T/exists.wav` (existing) → `present-output-exists`, `$T/n2.ppm` absent, `exists.wav`
  byte-identical; the mirror case with an existing frame and a fresh sound left no sound.
- **Existence and the race.** `lstat` (not `stat`) makes a dangling symlink a refusal; `fopen(…,"wbx")`
  maps `EEXIST` to the same token; `pr_remove_identity` does compare `(st_dev, st_ino)` before
  `unlink`; a real removal was observed (picture created, sound create failed `ENOTDIR`, picture gone).
- **Bounds before the first write.** `PR_FRAMES_MAX` is checked in the parser and again in
  `pr_capture`; the projected sound is converted to bytes (`44 + 2 × bound`) before the comparison and
  refused before the run; the measured picture and sound are checked again before any `fopen`. Both
  caps are `>` comparisons with no truncation path.
- **The link closure.** Re-run with `nm -P` and the suite's `norm()` recipe: 0 `ivs_runner_` in
  `ivs-present`, 24 in `ivs-run`, 0 in `ivs_flatwrap`, 955 total names and 181 `ivs_` names, so the
  predicate is neither vacuous nor universal.
- **The six ids.** Each has a positive limb (the `refs/` write, the fresh path, the accepted `.ppm`/
  `.wav` pair, `--frames 100`, `--help` and the tool's own symbol set); each refusal has a stand-in
  except the static D-31 assertions (IN-04); every invocation goes through `pr_run`, which sets both
  `CI` and `GITHUB_ACTIONS` explicitly, and exactly two limbs set them to `1` and assert exit 2 with the
  CI line; no limb asserts bare `exit 0` — each positive also asserts the files exist and are
  non-empty, and each refusal asserts the token text and the absence of files.
- **The rights row and the naming scope.** The row parses, is in `data/expected/rights.ids`, its `item`
  is verbatim in `docs/RIGHTS.md`'s table, `rights-pinned` is still 4/4, and the widened page set is
  live: `rights-naming-ledger-pages`'s new fourth `EXPECT` line (`docs/presenting.md`) passes, and
  `rights-presented-owner-art` proves both refused spellings in a code prefix.
- **Build-only.** No `install(TARGETS …)`; `prefix-files=11`; `pkg-selftest=22/22` with
  `present-absent`; `release-selftest=14/14` with `present-unlisted-member`; the toy project writes the
  ninth list so `_good/c-build` and every c-build control stay green.
- **`docs/presenting.md` as the oracle.** The six options, `--help`'s four properties, the three exit
  statuses, the CI refusal's empty-variable rule, the `P6`/`48000`/`44 + 2n` readings, the never-evidence
  clause and the D-31 non-reversal statement all match the implementation. The two divergences found
  are CR-01 and CR-02.
- **`runner/` is untouched** and `exec.c`'s `frame-ppm-user-content` guard still precedes the
  `ex_create(&x)` call site (1541 < 1542).

## Recorded limits, not findings

- `--frame-out` accepts `.wav` and `--audio-out` accepts `.ppm`. The page's token block is generic
  ("a name that does not end in `.ppm` or `.wav`"), so the tool is not stricter than its oracle; the
  summary records this as stated limit 5 and a stricter pairing is a page amendment.
- The removal's negative half (a file replaced between the create and the removal must not be
  unlinked) cannot be interposed on without a race; the summary records it as stated limit 4. WR-02 is
  the adjacent defect that *is* provable from the source.
- `refs/../runner/x.ppm` is refused by the tool but no committed id asserts it (see Summary).

---

_Reviewed: 2026-11-28_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: deep_
