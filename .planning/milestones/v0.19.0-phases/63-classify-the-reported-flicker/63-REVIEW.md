---
phase: 63-classify-the-reported-flicker
reviewed: 2026-12-10T00:00:00Z
depth: standard
files_reviewed: 20
files_reviewed_list:
  - tests/video/video_flicker.c
  - tests/video/video_cases.h
  - tests/video/video_main.c
  - tests/stic/stic_access.c
  - tests/host/ivs_host_harness.c
  - tests/runner-process-tap.sh
  - tools/flicker-probe.sh
  - fixtures/FX-diag-flicker-1/flicker-vbl.asm
  - fixtures/FX-diag-flicker-1/flicker-edge.asm
  - data/scenarios/diag-flicker-1-steady.ivss
  - data/scenarios/diag-flicker-1-skip.ivss
  - data/scenarios/diag-flicker-1-late.ivss
  - data/scenarios/diag-flicker-1-early.ivss
  - tools/pack/CMakeLists.txt
  - tools/check/steps/claims.sh
  - tests/flicker/reports/steady.report
  - tests/flicker/reports/extra-blank.report
  - tests/flicker/reports/dropped-frame.report
  - tests/flicker/reports/stalled-transition.report
  - tests/flicker/reports/malformed.report
findings:
  critical: 1
  warning: 8
  info: 4
  total: 13
  necessity: 0
status: issues_found
---

# Phase 63: Code Review Report

**Reviewed:** 2026-12-10T00:00:00Z
**Depth:** standard
**Files Reviewed:** 20
**Status:** issues_found

## Summary

Phase 63 is test-only and, at the level the gate can see, it is internally consistent. I re-ran the
evidence rather than trusting the green validation: both flicker listings regenerate byte-identically
from their `.asm` sources; all four authored scenarios pass through the real release `ivs-run` with
exactly the asserted `displayed`/pixel vectors; `stic.window.reg-edges`, `stic.judge.reg-window-edges`,
and the three `video.judge.flicker-*` cases pass; the host `--expect-frame` case exits 0 with
`delivery.checked 13` and `--flip-pixel 6 51 35` fails at exactly `index 1`; the probe classifies the
five committed reports as the suite expects; and the ledgers agree (`important-gates` 530 lines/175
gates, the 13 pinned handoff ids including `H63-1`, the `displayed-table` rights row and its
`rights.ids` line, and the ids/listings/scenario inventories). The manifest hashes match the committed
files, and I found no necessity (category 4) findings.

The defects are concentrated in the new owner-facing `tools/flicker-probe.sh`: it can silently
truncate an owner input image (verified 8192 → 140 bytes, exit 0), its classify mode's `match` is not
vector equality and reports a false agreement, and its run mode turns any runner failure into a
successful all-`-` table. The in-tree C/parser code is sound (the flicker classifier, the register-
window helper, and the F-S1 parser all fail closed within bounds); the remaining findings are test
strength (judges that accept a refusal for the wrong reason, probes whose parsing is never judged) and
one latent section-array bound in `video_main.c`.

## Narrative Findings (AI reviewer)

### Critical Issues

#### CR-01: `flicker-probe.sh` overwrites an input image when `--out` resolves to the same path

**File:** `tools/flicker-probe.sh:165-198` (also `:169-173`, `:176-182`)
**Issue:** The probe resolves and checks the *parent* of `--out` against `refs/`, then writes the table
header with `> "$out"` before any run. It never checks that `--out` is distinct from the EXEC image, the
GROM image, the cartridge or the replay log it was handed. A same-path invocation therefore truncates an
owner image before the runner opens it. I reproduced it with the documented shape:

```text
exec size before:     8192
rc=0
exec size after:      140
# flicker-probe: 2 frames in batches of at most 16, ...
frame 0 displayed -
frame 1 displayed -
```

The image is destroyed, the runner then fails on the truncated file, the report carries no frames, every
row is written `-`, and the tool exits 0. This is data loss in a tool whose entire reason for the
`refs/` containment is to keep owner content safe. The same hole has a second trigger: only the output's
directory is resolved (`od=$(cd -P -- "${out%/*}")`), so a symlink placed at an allowed `refs/` path
(including a symlink to an image) is followed by `> "$out"` and written through; the file component is
never resolved.
**Fix:** Before the header write, resolve the output with `cd -P` on its parent *and* compare the final
component physically against every input; refuse with exit 2 on identity. Resolve/replace the file
atomically rather than following a symlink:

```sh
outp=$(cd -P -- "${od:-/}" && pwd -P)/${out##*/}
for p in "$ex" "$gr" ${cart:+"$cart"} ${replay:+"$replay"}; do
  pp=$(cd -P -- "${p%/*}" 2>/dev/null && pwd -P)/${p##*/}
  [ -e "$outp" ] && [ "$outp" -ef "$pp" ] && die "the output $out resolves to the input $p"
  [ "$outp" = "$pp" ] && die "the output $out resolves to the input $p"
done
( set -C; printf '...' > "$out" ) || die "the output $out already exists"
```

At minimum, refuse when `$out` and any input name the same file; the `-ef` comparison also covers a
hard link, and resolving the final component closes the symlink redirect.

### Warnings

#### WR-01: The probe's classify `match` is "no flag fired", not vector equality

**File:** `tools/flicker-probe.sh:134-147`
**Issue:** `matched` starts at 1 whenever `ne == n` and is cleared only in the three flag branches. The
C classifier (`tests/video/video_flicker.c:105-130`) sets `match` from `o != e` at every index. The probe
has no branch for expected blank observed missing, so a vector that plainly differs reports
`match 1`. Verified:

```text
$ sh tools/flicker-probe.sh --classify r.report --expect yes,no
frames 2 blank 0 content 1 missing 1 ... pattern CM match 1 flags none
```

`pattern CM` against expected `yes,no` is a mismatch, yet the tool says `match 1`. The classification
record (`docs/video/flicker-classification.md:7,15`) states the probe prints "the same schema and flags"
as the C classifier, so this is a false agreement from the owner-facing classifier. A second, lower-
severity divergence in the same loop: the C classifier ORs one bit per named flag, while the shell
`flagset` keeps only the first flag in index order, so a vector with two defects loses one in the
report.
**Fix:** Compute `matched` from per-index equality independent of flags, and either print the OR of
all flags or state the single-flag presentation in the docs:

```awk
if (ne == n) {
  matched = 1
  for (i = 0; i < n; i++) {
    if ((exv[i+1] == "yes") ? "yes" : "no" != obs[i]) matched = 0
    # ... existing flag branches, without touching matched ...
  }
}
```

#### WR-02: Run mode reports a failed run as a successful all-`-` table

**File:** `tools/flicker-probe.sh:202-250` (the four `|| true` invocations at `:227,:229,:232,:234`, the
`* ) v=-` mapping at `:242`, `exit 0` at `:250`)
**Issue:** The runner's exit status is discarded and every frame whose report line cannot be parsed is
recorded `-`; the script then exits 0. A missing GROM (one of the two images present), a wrong-sized
image, a load refusal, a per-run wall timeout, or a whole-batch wall-bound trip all produce the same
thing: a syntactically valid table where every affected frame says `-`, with exit 0. Verified with only
the GROM path missing:

```text
# flicker-probe: 4 frames ...
frame 0 displayed -
frame 1 displayed -
frame 2 displayed -
frame 3 displayed -
rc=0
```

`-` is documented as "the frame was never delivered", and the drop rule in
`docs/video/flicker-classification.md:39` is applied to "displayed frames"; an all-`-` table has no
displayed frames, so a failed conversion can be mistaken for an observation. The absence of any error
signal (exit code or diagnostic) is what makes this silent. The wall-bound path (`:208-212`) has the
same conflation for timed-out batches.
**Fix:** Distinguish "the runner produced a report" from "the report said not delivered". Require a
non-empty `ivsr 3` report with `report.end`, record the runner's exit/reason in the header (or exit 1)
when it is absent, and mark wall-bound frames with a distinct token rather than `-`:

```sh
"$run" ... || { printf 'flicker-probe: the runner failed (%s)\n' "$?" >&2; exit 1; }
grep -q '^ivsr 3$' "$tmp/report" || { printf 'flicker-probe: no runner report\n' >&2; exit 1; }
```

#### WR-03: Positional arguments are re-split (and globbed) under POSIX `sh`

**File:** `tools/flicker-probe.sh:64-80`
**Issue:** Positionals are accumulated by string concatenation (`positionals="$positionals $1"`) and
then reconstructed with an unquoted `set -- $positionals`. Under `sh` this performs field splitting and
pathname expansion: an image path containing a space becomes two positionals (arity refusal), and an
argument containing `*`, `?` or `[` is expanded against the caller's cwd, so a different file can be
passed than the one named. Verified with `sh -c 'x="a b"; set -- $x; ...'` (count=2) and with a glob
(count=3). Worse than a refusal: with an EXEC path `refs/my exec.bin`, the re-split yields ex=`refs/my`,
gr=`exec.bin`, cart=`refs/g.bin`; the skip test then sees neither `refs/my` nor `exec.bin` and the
probe prints `SKIPPED flicker-probe: no operator images (D11)` and exits 77 for a run that had both
images. If the mis-split bare name happens to exist, the wrong file becomes the GROM and the intended
GROM is passed as `--cart`; the load fails and WR-02 then turns it into an exit-0 all-`-` table. The
gate's scratch paths contain no spaces or metacharacters, so no case notices.
**Fix:** Keep the positional list as a separate quoted array-like accumulation, or dispatch on `$@`
directly instead of round-tripping through a string. The simplest portable form is to stop collecting:
branch on the option loop and then use `"$@"` (the `--` case already only needs to stop option
parsing).

#### WR-04: The probe's image-containment refusal is never exercised by any gate case

**File:** `tests/runner-process-tap.sh:3496-3522`; the untested branch is
`tools/flicker-probe.sh:169-173`
**Issue:** The probe has two containment rules: images (and the replay log) must resolve under `refs/`,
and the output's parent must. The `output-tree` case exercises only the output rule for three spellings;
no case passes an image under the scratch root outside `refs/`. I confirmed the branch works today
(`flicker-probe: an image is inside the work tree outside refs/`, exit 2), but a regression in it — the
rule that keeps owner images from being read out of the tracked tree — would be completely silent.
`tools/owner-run.sh` and `tools/disc-sweep.sh` both have image-containment cases; the new helper does
not.
**Fix:** Add one case analogous to the output-tree one: a zero-filled image under `$sr/data` with
`--out "$sr/refs/x.tsv"`, asserting exit 2 and the exact
`flicker-probe: an image is inside the work tree outside refs/: <path>` line, and that no output was
created.

#### WR-05: Run-mode report parsing is not judged; the `yes` branch is never taken

**File:** `tests/runner-process-tap.sh:3513-3521`; parsing under test is
`tools/flicker-probe.sh:236-243`
**Issue:** The accepted-write case asserts only that the table holds 20 `frame N displayed (yes|no|-)`
rows. With the project-made zero images the runner delivers one blank frame and stops, so only frame 0
yields a value (`no` in my run) and the `yes` arm of `case $v in yes | no)` is never exercised. A
regression that made the `awk` extraction return nothing (every row `-`), or that mis-mapped `yes`,
would leave every one of these gate cases green. The case proves containment and table shape, not that
the probe reads a runner report at all.
**Fix:** Have the case seed a runner-produced report (or a tiny stand-in runner like the fake `ivs-run`
used elsewhere in the suite) with a known mix of `got yes`/`got no`/`got -` and assert the exact table
rows, so both the `yes` and `no` extractions are pinned.

#### WR-06: The late and early edge scenarios cannot distinguish the two boundary limbs

**File:** `data/scenarios/diag-flicker-1-late.ivss:21-27`, `data/scenarios/diag-flicker-1-early.ivss:23-29`,
`fixtures/FX-diag-flicker-1/flicker-edge.asm:58-62,110-126`
**Issue:** Both scenarios assert the identical vector `displayed no,no,yes` and pixels `0,0,2` (the docs
say so explicitly). The `blocked_writes` counter that separates before-open from at-close is not in the
runner report, and the in-process case (`stic.window.reg-edges`) drives the bus at computed ticks — it
does not run the guest. Consequently nothing checks that `BE` takes the `late` branch and `DE` takes the
`early` branch, or that either branch places its write at its derived stamp: any two stamps that are
both blocked produce exactly these reports. A bug that routed both selectors to `late`, or that moved the
"early" write to `S - 40` instead of `S - 4`, would pass both cases. The `steady` limb of the dispatch is
also never exercised (no scenario uses a non-`BE`/`DE` selector for `flicker-edge`).
**Fix:** Add a discriminator the guest can produce and the report can carry, e.g. a second witnessed
effect whose timing differs between the limbs (a value written inside vs outside the window, or a
`displayed` difference at a later frame), or assert a report key that exposes the blocked counter; and
add a third scenario for the `flicker-edge` steady limb.

#### WR-07: `video_add` has no section-array bound; the array is now exactly full

**File:** `tests/video/video_main.c:20-30,104-107`
**Issue:** `video_add` writes `video_sections[video_n_sections++]` with no check against
`VIDEO_MAX_SECTIONS`, and the new flicker family is the 16th add, exactly filling a 16-entry array. The
only guard afterwards counts *cases* (`VIDEO_MAX_CASES`), not sections, so a future 17th family
corrupts static memory before any diagnostic is printed. This is latent, not currently triggered.
**Fix:** Bound the section add and fail loudly:

```c
static void video_add(const ivs_test_case *fixed, size_t n_fixed)
{
  if (video_n_sections >= VIDEO_MAX_SECTIONS) {
    fprintf(stderr, "video: more than %u sections; raise VIDEO_MAX_SECTIONS\n", VIDEO_MAX_SECTIONS);
    exit(1);
  }
  ...
}
```

#### WR-08: The malformed-plane judge accepts a refusal for any reason

**File:** `tests/runner-process-tap.sh:3930-3941`; producer at `tests/host/ivs_host_harness.c:403-405`
**Issue:** The judge requires a nonzero exit and any line beginning `fail frame-plane `. Every parse
failure — including "the expected plane could not be read", "no plane line", "fewer than 96 plane rows",
or a future unrelated regression — uses that key. I confirmed a nonexistent path yields
`fail frame-plane the expected plane could not be read`, which this judge would accept. The intended
reason ("a plane row does not hold 160 symbols") is not pinned, so the negative control can pass on a
harness that never parsed the passed file.
**Fix:** Require the specific detail the mutation produces, the way the flip case pins its coordinate:

```sh
grep -q '^fail frame-plane a plane row does not hold 160 symbols$' "$_f" || ...
```

### Info

#### IN-01: Dead harness state added by the delivery modes

**File:** `tests/host/ivs_host_harness.c:138-150,249-263`
**Issue:** `expect_bad`, `bad_frame`, `bad_x`, `bad_y`, `bad_index`, `bad_expected` and `bad_got` are
assigned but never read; the only consumer of the mismatch is the local `detail` buffer. They are dead
fields (the struct is a callback context, not an observation).
**Fix:** Drop them, or print them as the observation they appear intended to be.

#### IN-02: Documented refusal order does not match the probe

**File:** `tools/flicker-probe.sh:34-39,157-163`
**Issue:** The header says refusals occur in the order "a CI environment; bad arguments; a `--frames`
value above the bound; ...". The code checks `--out`/`--frames` presence, arity and the frame bound
*before* the CI test (`:163`), so a CI environment with an out-of-range `--frames` reports the bound, not
the CI refusal. The CI case uses valid arguments, so no test catches the drift.
**Fix:** Either move the CI test to the top of run mode (before argument validation) or correct the
documented order.

#### IN-03: Several refusal branches are claimed but untested

**File:** `tests/host/ivs_host_harness.c:406-483`, `tools/flicker-probe.sh:89-154`,
`tests/runner-process-tap.sh:3525-3572`
**Issue:** The plane parser has seven named refusals; only the short-row one is exercised. The probe's
classify grammar has named refusals (`header`, `line`, `got`, `word`, duplicate/arity/line-after-end,
count, expect); only `count` is exercised, and `malformed.report` fails by count while the test comment
claims it proves a *real* report's non-assert lines are refused — that branch (`$1` not `step...`) has no
stand-in. The grammar also never validates the `pass|fail` token it documents. The `malformed-plane`
case's counterpart for a real report is therefore asserted more strongly than it is evidenced.
**Fix:** Add one stand-in per refusal branch the docs claim (a line that is not a `step` assert, a
161-symbol row, content after row 96, a non-hex symbol), or narrow the comments to what is proven.

#### IN-04: A skip or interruption leaves a stale or unmarked table

**File:** `tools/flicker-probe.sh:184-187,196-198,250`
**Issue:** Exit 77 ("neither image exists") does not remove a pre-existing `--out` file, so an owner
re-running after a skip can read the previous run's table; an interrupt during the batch loop exits 1
but leaves a header plus a prefix of rows with no completion marker, so a truncated table looks like a
short but complete one.
**Fix:** Refuse to start if `--out` exists (or write to a temporary and rename on success), and write a
final `# complete <n>` trailer only after the loop.

---

_Reviewed: 2026-12-10T00:00:00Z_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: standard_
