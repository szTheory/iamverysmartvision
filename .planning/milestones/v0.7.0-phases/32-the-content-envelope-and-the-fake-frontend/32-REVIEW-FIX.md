---
phase: 32-the-content-envelope-and-the-fake-frontend
fixed_at: 2026-12-02T00:00:00Z
review_path: .planning/phases/32-the-content-envelope-and-the-fake-frontend/32-REVIEW.md
iteration: 1
findings_in_scope: 7
fixed: 7
skipped: 0
status: all_fixed
---

# Phase 32: Code Review Fix Report

**Fixed at:** 2026-12-02
**Source review:** `.planning/phases/32-the-content-envelope-and-the-fake-frontend/32-REVIEW.md`
**Iteration:** 1
**Base commit:** `4774924c` (the phase's last plan commit; `32-REVIEW.md` was untracked)
**Mode:** sequential fixer on the main working tree, one commit per finding, hooks enabled (no `--no-verify`)
**Where the review landed:** `32-REVIEW.md` was untracked when this iteration started and is carried by the last
commit of the iteration (the one that adds this report), because the tree must not be left with an uncommitted
record.

**Summary:**
- Findings in scope: 7 (2 Critical, 5 Warning)
- Fixed: 7
- Skipped: 0
- Out of scope and left as recorded: IN-01…IN-09 (nine Info, one of them the necessity finding IN-05). None was
  taken: IN-03's fix would move the `libretro-cases` requirement token, IN-04's two unnamed refusals would need
  their own stand-in (I7's "the check, a committed stand-in and a liveness guard land together"), and IN-05 is a
  scope decision for the owner — deleting a documented knob or giving it a use are both one line and neither is a
  defect fix. The remaining five are observations the review itself says are not defects.

## The findings

| id | disposition | commit | the command whose output proves it |
|---|---|---|---|
| CR-01 | `fixed` | `ed99e9df` | `sh tools/check/libretro-refusals.sh <pin> <run> data/expected/api-reasons.ids` on a run whose `wrong-signature/magic` reports `IVS_REASON_1` → `-- FAIL libretro-refusals-reason: wrong-signature/magic printed=IVS_REASON_1 resolved=IVS_REASON_TRUNCATED expected=IVS_REASON_MAGIC`, exit 1; the accept run prints `-- libretro-refusals named=6/6 limbs=7 intercepted=20`, exit 0 |
| CR-02 | `fixed` | `13e7d38f` | the same comparator on a run whose absent case echoes the read-error line → `-- FAIL libretro-refusals-text: absent/absent`, exit 1; the pre-fix comparator printed `-- libretro-refusals named=6/6 limbs=7 intercepted=20`, exit 0, on those bytes |
| WR-01 | `fixed` | `be6d4fac` | the matrix run prints `LOG: ivs: retro_load_game refused: the content path is absent: no such file, a dangling symlink, or an unreachable directory component`; the comparator accepts it (`named=6/6 limbs=7 intercepted=20`) |
| WR-02 | `fixed` | `d2b29cb1` | `ivs_libretro_refusals … --misplant` through the comparator → seven `-- FAIL libretro-refusals-nothing: <case> intercepted=0`, exit 1; the pre-fix comparator printed `named=6/6 limbs=7 intercepted=0`, exit 0, on the same file |
| WR-03 | `fixed` | `c5c9fe02` | with one row appended to `data/expected/input-bits.ids` (temporary, reverted): old guard → `not ok 151 …` then `# -- libretro-input-drive rows=31 moved=31 bytes=4299 negative=2`; new guard → `not ok 151 …` and no token line |
| WR-04 | `fixed` | `77527051` | `ivs_libretro_probe … --mode state` → `-- libretro-state-detail frames=8 bytes=4299 reason=IVS_REASON_74 unsealed=IVS_REASON_70 liveness=1 input=1`, exit 0; with only the three clears removed and rebuilt → `-- FAIL libretro-state-input: the state load dropped a button the frontend is still holding`, exit 1 |
| WR-05 | `fixed` | `f7f20c0a` | `grep -n 'fps\|rate\|sample_rate' runner/report.c` → no row; `compare_av` reads one key (`video.geometry`); the page now says so |

## What each fix is, and how it was proved able to fail

### CR-01 — the reason is compared, and resolved through the reason table (`ed99e9df`)

The matrix printed `reason=IVS_REASON_<n>` and nothing read it. `truncated/short` and
`wrong-signature/magic` share one expected text **on purpose** (the adapter prints one sentence for both), so the
number was the only thing that told them apart — and it was unchecked. `wrong-signature` therefore passed on a
truncated image, and passed with a number the reason table does not carry.

Three pieces, in one commit because a comparison without its data is not a comparison:

1. `data/expected/libretro-refusals.ids` gains a fourth column, `<expected-reason-name|->`, **before** the text
   (the text still runs to the end of the row, which is why it cannot be fifth). The five adapter-level rows carry
   `-`; the two core rows carry `IVS_REASON_TRUNCATED` and `IVS_REASON_MAGIC`. No number is pinned. The header's
   column line is corrected and a dated note at the foot of the file records the old shape, the reason, and that
   no row was dropped, no count moved and no expected value was relaxed.
2. `tools/check/libretro-refusals.sh` takes a third argument, `data/expected/api-reasons.ids`, and per row
   resolves the printed `IVS_REASON_<n>` to a **name** through it. Both directions are compared: a `-` row
   refuses a case that suddenly prints a reason, because that is a changed claim and not a pass. An invented
   number resolves to nothing; an invented name in the pin is refused by name. `case_field` was also repaired —
   it required a trailing space after a value, so it could never have read `reason=`, which is the last field of
   the case line.
3. Two judge limbs prove it: **limb 4** swaps the two expected reason names in a scratch pin (vacuity-guarded on
   two rows with *different* names), and **limb 5** rewrites the `wrong-signature/magic` case line's `reason=` to
   the number the `truncated/short` line printed — both derived from the pin and the run, never typed.

Proof, and the direction that matters (a run whose reason is TRUNCATED where the pin says MAGIC):

```
$ sh tools/check/libretro-refusals.sh data/expected/libretro-refusals.ids run.out data/expected/api-reasons.ids
-- libretro-refusals named=6/6 limbs=7 intercepted=20                                    exit 0
$ … run-magic-truncated.out   # wrong-signature/magic prints reason=IVS_REASON_1
-- FAIL libretro-refusals-reason: wrong-signature/magic printed=IVS_REASON_1 resolved=IVS_REASON_TRUNCATED expected=IVS_REASON_MAGIC
                                                                                        exit 1
$ … run-magic-999.out         # the review's second demonstration: an uncarried number
-- FAIL libretro-refusals-reason: wrong-signature/magic printed=IVS_REASON_999 resolved=nothing expected=IVS_REASON_MAGIC
                                                                                        exit 1
$ … pin-bogus.ids             # an invented NAME in the pin
-- FAIL libretro-refusals-reason: truncated/short expected=IVS_REASON_BOGUS is not a name data/expected/api-reasons.ids carries
                                                                                        exit 1
$ … pin-dash.ids              # a core row that claims the adapter's own string
-- FAIL libretro-refusals-reason: truncated/short printed=IVS_REASON_1 resolved=IVS_REASON_TRUNCATED expected=- (the adapter's own refusal, not the core's)
                                                                                        exit 1
```

The review's own open question — "whether the pinned names are the ones the fixtures actually produce" — is
answered by the run: `truncated/short` prints `IVS_REASON_1` and `wrong-signature/magic` prints `IVS_REASON_3`,
which are `IVS_REASON_TRUNCATED` and `IVS_REASON_MAGIC` in `api-reasons.ids`. The pin's claim was right; it is now
checked.

**What moved:** the judge token is `# -- libretro-refusals-judge limbs=6 nothing=1 count=1 text=2 reason=2`.
`named=6/6 limbs=7 intercepted=20` is unmoved, and the pin's `expected-calls` column still sums to 20.

### CR-02 — the expected text is compared whole (`13e7d38f`)

The text check was `grep -F` without `-x`, i.e. a substring. The pin's `absent` sentence is a strict **prefix** of
its `read-error/io` sentence, so an absent case that reported a read error satisfied the absent row — the one
distinction the typed reader (`lr_read`) was introduced to make, unenforced by the mechanism that judged it.

The review's literal `grep -F -x` cannot be applied to the raw `LOG:` echo, and this is the one place the fix
departs from the review's wording: the echo is `ivs: <channel>: <detail>`, and for the two core rows the detail
ends in `(IVS_REASON_<n>)` — a whole-line equality would have to pin the channel name in every row *and* the
reason number in two of them, which is exactly the second copy of a number the pin refuses. So the comparator
gains `case_detail`, which reduces each echo to the refusal's own **sentence** (the fixed channel prefix and the
reason suffix removed — neither removal is a search) and compares that with `grep -F -x`: whole-line equality.
The pin's sentences are unchanged by this fix.

Proof, on the accept run's own bytes with the absent case's echo replaced by the read-error case's echo (both
taken from the run):

```
$ sh tools/check/libretro-refusals.sh <pin> run-absent-io.out <reasons>
-- FAIL libretro-refusals-text: absent/absent                            exit 1
$ git show 4774924c:tools/check/libretro-refusals.sh <pin> run-absent-io.out
-- libretro-refusals named=6/6 limbs=7 intercepted=20                    exit 0
```

The same bytes, the same pin: the old comparator accepted the run, the new one refuses it. The mutation is judge
**limb 6**, derived from the run, and it refuses itself if the two cases' lines are identical (a stand-in that
changed nothing would be judged on a comparison of nothing).

### WR-01 — the absent content path names its cause (`be6d4fac`)

`LR_ABSENT` on the content path printed `the content path could not be read` — the very sentence the file's own
header (line 32) and the comment above the switch (line 959) say the typed outcome exists to retire, and the one
case a frontend user meets with a typo'd filename. Its two siblings already named what is missing
(`exec.bin is absent from the system directory`, `grom.bin absent`), so this arm was the only one whose name did
not name the cause.

It now prints `the content path is absent: no such file, a dangling symlink, or an unreachable directory
component` — the words the `lr_read` enum already uses for `LR_ABSENT`, so the sentence and the enum cannot drift.
The pin row moves with it and `docs/libretro.md` quotes it beside the read-error sentence, which it is now
distinct from in both directions (neither is a prefix of the other), so the CR-02 comparison is robust even if a
later row's text is extended.

Proof: the matrix run prints the new line and the comparator accepts it; CR-02's limb, which makes the absent case
echo the read-error sentence, still refuses.

**What moved:** one pin cell (the absent sentence), recorded in the pin's appended note. The adapter's shipped
bytes are the pin surface (W24), so the two moved together in one commit.

### WR-02 — a zero-interception run is refused, not skipped (`d2b29cb1`)

The comparator skipped a limb whose printed `intercepted` was 0 (it has no count to compare) and still printed
`named=6/6 limbs=7 intercepted=0`, exit 0. The binary refuses such a run too, and the gate was safe because the
case checks its exit code — but the comparator is a **standalone artifact**: the plan's own verify and any reader
reproducing the phase's exit token run it directly, and `named=` is the figure the requirement names.

It now refuses the limb as `libretro-refusals-nothing` and continues. Both programs name the same token, so the
`--misplant` stand-in still yields exactly one token and the judge's complete-token-set rule is unmoved.

```
$ ivs_libretro_refusals <sys> <scratch> --misplant > misplant.out
$ sh tools/check/libretro-refusals.sh <pin> misplant.out <reasons>     # new
-- FAIL libretro-refusals-nothing: absent/absent intercepted=0
   … one line per case …
                                                                       exit 1
$ git show 4774924c:tools/check/libretro-refusals.sh <pin> misplant.out # old
-- libretro-refusals named=6/6 limbs=7 intercepted=0                    exit 0
```

### WR-03 — a failing case prints no passing token (`c5c9fe02`)

`[ "$ok" -eq 1 ] || [ "$_id_negative" -eq 2 ] || input_drive_token=` kept the token whenever the moved-row limb
had fired, so a `not ok` case could still carry a fully green `# -- libretro-input-drive rows=31 moved=31 …`.
`ok=0` is reachable with the limb intact — the control row, or a rows/bytes count mismatch — and every other case
in this phase guards with `[ "$ok" -eq 1 ] ||`. The guard is now that one shape.

Proved end to end rather than by reading the guard: one row appended to `data/expected/input-bits.ids` makes the
case fail its `rows`/`input-bits.ids` comparison while the moved-row limb still fires. The edit was temporary and
reverted (`git status` clean afterwards).

```
old guard:  not ok 151 runner-process.libretro.input-drive
            # libretro-input-drive: the probe drove 31 rows, the table names 31 and input-bits.ids names 32
            # -- libretro-input-drive rows=31 moved=31 bytes=4299 negative=2      <- a green token on a red case
new guard:  not ok 151 runner-process.libretro.input-drive
            # libretro-input-drive: the probe drove 31 rows, the table names 31 and input-bits.ids names 32
                                                                                <- no token line
```

### WR-04 — a restored snapshot re-reads the controller (`77527051`)

`retro_unserialize`'s success path called `lr_read_info()` and nothing else. It left `libretro.words` (the cached
controller words `lr_sample_input` compares against to detect a change) and `libretro.sched[]` / `sched_n` /
`consumed` (the pending event queue) belonging to the timeline the load had just replaced. Every other entry point
that replaces the machine clears both — `lr_teardown_machine`, `lr_rebuild_machine`, `retro_reset`,
`retro_load_game` — and this one did not, which is the asymmetry the review names. The user-visible failure: a
button held across a state load is compared to a word the restored machine never had, so no event is queued and
the button is dropped until it is released and pressed again; and an event queued for a tick in the old timeline
is applied at a tick that now means something else.

The three clears now happen after the restore succeeds and before `lr_read_info()`, exactly as `retro_reset` does.
Zeroing `words` is the correct post-restore semantics and not merely a reset: the next `lr_sample_input`
re-derives the word from the frontend's current answer and queues an event only when that answer is non-zero.

The case the review asked for, as `--mode state` limb 5: restore `S1`, press the first `joypad:` row of the input
table, run one frame and require `obs.input.words` to move (the vacuity guard), then restore `S1` **again with the
same button still held** and require the same input row on the next frame. The row comes from the table, never
typed; `--input-table` is now a required argument of `--mode state`; the detail line gained `input=<0|1>` and the
case requires `input=1`.

```
fixed:    -- libretro-state-detail frames=8 bytes=4299 reason=IVS_REASON_74 unsealed=IVS_REASON_70 liveness=1 input=1   exit 0
unfixed:  -- FAIL libretro-state-input: the state load dropped a button the frontend is still holding                exit 1
```

The unfixed run was produced by deleting only the three clears from the same tree and rebuilding. `docs/libretro.md`'s
snapshot section states the behaviour in words, so the page and the limb say the same thing.

### WR-05 — the timing values are not compared to anything (`f7f20c0a`)

The unmeasured list said the two timing values "are compared to the runner's own geometry for the same profile".
They are not: `compare_av` reads exactly one key (`video.geometry`) and compares it to `base`; `fps` and `rate` are
only required to be finite and strictly positive, and `runner/report.c` carries no `fps` or sample-rate row
(`grep -n 'fps\|rate\|sample_rate' runner/report.c` → no hit). The sentence now says what the case does — printed,
required finite and positive, nothing compares them to a measurement — and names the reason there is nothing to
compare them to. W26's rule is the reason this matters: no claim the tree cannot print.

## Gate evidence

**What was run here, and what was not.** The quick verify only, as the orchestrator asked:

```
cmake --build --preset dev                                                  → no work to do / clean, -Werror
IVS_TEST_OUT_DIR=<tmp> ctest --preset dev -R '^runner-process$' --output-on-failure
                                                                            → Passed 43.99 s, 1/1 tests
```

190 `ok` lines, no `not ok`, and every exit token printing from the run's own counters:

```
# -- libretro-refusals named=6/6 limbs=7 intercepted=20
# -- libretro-refusals-judge limbs=6 nothing=1 count=1 text=2 reason=2
# -- libretro-av base=159x96 runner=159x96 equal=1 fps=59.922743 rate=48000.000000 negative=1
# -- libretro-input-drive rows=31 moved=31 bytes=4299 negative=2
# -- libretro-state roundtrip=1 determinism=1 cross-build=refused
# -- libretro-state-detail frames=8 bytes=4299 reason=IVS_REASON_74 unsealed=IVS_REASON_70 liveness=1 input=1
# -- libretro-info keys=17/17 unknown=0
# -- libretro-info-judge limbs=4 missing=1 blank=1 unknown=1 value=1
# -- libretro-cases=11/11 negative=2
```

Both changed shell files are `sh -n` and `dash -n` clean:

```
tools/check/libretro-refusals.sh: sh -n + dash -n ok
tests/runner-process-tap.sh:     sh -n + dash -n ok
```

**`tools/gate.sh` and `tools/gate-linux.sh` were NOT run** — the orchestrator runs both after this iteration
returns. The one gate-visible thing this iteration changes that the quick verify cannot see is the container leg's
`-Werror` on the probe's new block; it adds no format string and no POSIX-only call, and the limb's arithmetic is
the same `size_t` comparison `--mode input` already uses.

## Figures that moved

| figure | from | to | why, and counted from |
|---|---|---|---|
| `libretro-refusals-judge limbs` | 3 | **6** | three new stand-ins (CR-01 ×2, CR-02 ×1); no new id, no new spawn — every limb reuses the accept run's bytes or a scratch pin |
| `libretro-state-detail` fields | 5 | **6** | `input=<0|1>` (WR-04) |
| refusals pin columns | 4 | **5** | `<expected-reason-name|->` inserted before the text (CR-01); row count 7, class count 6, `expected-calls` sum **20** — all unmoved |
| refusals pin cells | — | 1 | the `absent` sentence (WR-01), under the pin's appended dated note |
| `--mode state` required arguments | 2 | **3** | `--input-table` (WR-04); a missing one is a usage error, never a skip |
| `libretro-refusals.sh` arguments | 2 | **3** | `api-reasons.ids` (CR-01); a two-argument invocation is a usage error (exit 2), never a quieter comparison |
| `tests-expected` | 5160 | **5160** | **unmoved** — 2580 ids in `data/expected/tests/*.ids` × 2 presets; no id was added or removed |
| `runner-process` data rows / `libretro-cases` | 190 / 11 | **190 / 11** | **unmoved** — the new limbs ride existing ids |
| `gates` / `lines` | 173 / 504 | **173 / 504** | **unmoved** — no registry row added; the new tokens ride `libretro-refusals` |
| `rights-pinned` | 5/5 | **5/5** | **unmoved** — no rights row added |
| `docs` | 68 | **68** | **unmoved** — `docs/libretro.md` was edited, not added |
| `tracked` | 3369 | **3371** | the review's own `32-REVIEW.md` and this report; `git ls-tree -r --name-only HEAD \| wc -l` was 3369 and is 3371 with the two records |
| `libretro-abi` / `imports` / `abi-shape` / `input` | 25/25, 15/0, 61/61, 31/31 | **unmoved** | no symbol, import, shape row or input row changed |
| `core/` | — | **untouched** | `git diff 4774924c..HEAD -- core/` is empty (R9) |

## Notes a reader should carry forward

- **Two of the review's suggested fixes were not applied literally, and the difference is recorded.** CR-02's
  `grep -F -x` was applied to the refusal's **sentence** rather than the raw `LOG:` echo, because the echo carries
  the channel prefix and, for the two core rows, the reason number — a whole-line equality would have put the
  number in the pin, which is the second copy the pin's own header refuses. CR-01's "fifth column" is the fourth
  field, because the text still runs to the end of the row.
- **The plan's verify command changed shape.** `32-01-PLAN.md` and `32-01-SUMMARY.md` quote
  `sh tools/check/libretro-refusals.sh <pin> <run output>`; it now needs the third argument. The SUMMARY carries an
  appended dated note (not a rewrite) recording that, the five-column pin and `limbs=6`, so a reader reproducing
  the phase's first token is not left with a command that silently compares less. A two-argument invocation exits
  2 with a usage line.
- **`32-VERIFICATION.md` was not touched** (the orchestrator's rule). Its truth 3 cites the pin's two-column
  comparison as the evidence for the reason resolution; that citation was describing an intention, and it is now
  true rather than aspirational — the comparator performs the resolution the file names.
- **The reason column is the fourth field and the text the fifth, deliberately.** A free-form sentence cannot be
  followed by another column, and the pin's header has said since 32-01 that the text "runs to the end of the row".
- **The comparator's own header was corrected in `93270c30`** after the three fixes that changed it (it said "in
  both columns", left the inventory line orphaned under the CR-02 paragraph, and said "a non-regular file at
  either path" where three paths are now statted). No behaviour change; the accept run and the six judge limbs are
  unmoved by it.
- **Nothing was weakened to make a fix pass.** The pin gained a column and one sentence was made more specific; no
  row, class, per-path count, requirement token or id moved. `.planning/state.json` was not touched, and no `gh`,
  tag or push was run.

---

_Fixed: 2026-12-02_
_Fixer: Claude (gsd-code-fixer)_
_Iteration: 1_
