---
phase: 58-rebuild-and-re-derive-the-module-objective-case
plan: '02'
case: runner-process.libretro.objective
status: passed
created: 2026-12-09
---

# Phase 58 Plan 02 — Module Objective Case Receipt

Case id: `runner-process.libretro.objective`

This receipt is digest-bound. The binding below was established before the first child
ran; at that moment no session had run. Every digest was re-verified after the
observations and is unchanged.

## Pre-run binding

| Field | Value |
|---|---|
| ids_sha256: `data/expected/libretro-objective.ids` | `a55f94a8183f95821560a289b45c3579ac13027c18e062c79d0f35d5e686a242` |
| wrapper_sha256: `tests/libretro-objective.sh` | `6c0ab90e12c1367c5d59a3ce7a14a2203b4d13a67cf8e655f6bd973fc5f51181` |
| probe_source_sha256: `tests/ivs_libretro_probe.c` | `c7f49bce9705c9ad936001730131529dec5cee550e92c1acd30b68c39e37ca6f` |
| probe_executable_sha256: `build/dev/tests/ivs_libretro_probe` | `6cc29373d6b9fe56c426f73b06292797ab38d29f2fab787e379751367094bed8` |
| module_sha256: `build/dev/host/ivs_retro_libretro.dylib` | `735aa5897761d3842ea9b0bcc099fea1e6499ed1c4d97af56745d1a6c57e86de` |
| ivsc_sha256: `build/dev/images/beacon-catch.ivsc` | `53be6295ed7e5f1becb094e621b272cab96cba1a4451e283bc1e5b38729ac8d0` |
| exec_sha256: `build/dev/images/boot-stub-2.exec` | `a2cea795516799811a3ed1df9020d8ed80b90a5a2322d4e5feac38f350538660` |
| derivation_commit: | `df48cd996dadee50b430ee91c364a4ef5c653eef` (HEAD at the binding) |
| ids_commit: | `61b2576061762aa5ee3d70bfd398f01109168092` (the re-derived ids commit) |

The ids digest is the one the wrapper verifies against `IVS_OBJECTIVE_IDS_SHA256`; the
derivation commit is the one the wrapper verifies is an ancestor of `HEAD`. The ids file
is the only expectation source. No expected value is taken from `57-FEASIBILITY.md`,
`57-ORACLE.md`, `57-RESEARCH.md`, or a live observation.

Capture note: the wrapper prints its judged summary line and deletes its scratch root.
To record the raw `-- libretro-objective` line and its `-- libretro-objective-detail` line
for each role, the committed probe was invoked through a scratch capture shim
(`/tmp/ivs58-capture/capture-probe.sh`, untracked) that execs the committed probe
unchanged and keeps its output. The wrapper's judged verdict is the authoritative result;
the raw line below is that same child's output.

## Positive — one bounded run

Wrapper verdict:

```
positive result=pass first=none case=runner-process.libretro.objective
```

Probe observation line:

```
-- libretro-objective mode=positive result=pass first=none liveness=1 delivery=1 initial=1 catcher_move=1 beacon_move=1 score=1 pcm_prescore=1 pcm_tone=1 pcm_stereo=1 title=1 runs=8 polls=8 video_callbacks=8 audio_batches=8 audio_frames=6408 memory_view=0 distinct=5
```

Detail line:

```
-- libretro-objective-detail slot1-catcher-top=00228822 slot1-beacon-top=0022AAAA slot2-catcher-top=00000000 slot2-catcher-bottom=00228822 slot2-beacon-top=0022AAAA slot3-beacon-top=00000000 slot3-beacon-bottom=0022AAAA slot3-score=00000000 slot4-score=00AA22AA slot4-beacon-bottom=0022AAAA slot7-score=00AA22AA slot7-beacon-top=0022AAAA slot7-catcher-bottom=00228822 slot7-title=00CC8822 pcm-prescore=0 pcm-tone-high=8858 pcm-tone-low=-1147 pcm-call5-first=4005 pcm-call5-last=4805
```

The positive accepted every XRGB and PCM predicate with the exact counts
(`runs=8 polls=8 video_callbacks=8 audio_batches=8 audio_frames=6408`) and
`memory_view=0`, with two or more distinct XRGB words (`distinct=5`).

## Four fresh-session controls

Each control ran in a fresh child through the same judge and rejected exactly its named
first predicate while liveness, delivery and the unaffected lane stayed live.

### suppressed-action (KEY_9 withheld at runs 4-5) — rejects at `score`

```
suppressed-action result=reject first=score case=runner-process.libretro.objective
```

```
-- libretro-objective mode=suppressed-action result=reject first=score liveness=1 delivery=1 initial=1 catcher_move=1 beacon_move=1 score=0 pcm_prescore=1 pcm_tone=0 pcm_stereo=1 title=1 runs=8 polls=8 video_callbacks=8 audio_batches=8 audio_frames=6408 memory_view=0 distinct=4
```

```
-- libretro-objective-detail slot1-catcher-top=00228822 slot1-beacon-top=0022AAAA slot2-catcher-top=00000000 slot2-catcher-bottom=00228822 slot2-beacon-top=0022AAAA slot3-beacon-top=00000000 slot3-beacon-bottom=0022AAAA slot3-score=00000000 slot4-score=00000000 slot4-beacon-bottom=0022AAAA slot7-score=00000000 slot7-beacon-top=0022AAAA slot7-catcher-bottom=00228822 slot7-title=00CC8822 pcm-prescore=0 pcm-tone-high=0 pcm-tone-low=0 pcm-call5-first=4005 pcm-call5-last=4805
```

### beacon-stall (scratch `beacon-frozen` cart) — rejects at `beacon-move`

The cart is a scratch copy of the authored source with the unique `beacon_to_bottom:`
recipe (`        MVII  #1, R2` replaced by `        CLRR  R2`), assembled and packed in
the scratch directory; the wrapper refuses unchanged packed bytes. The authored fixture
was not modified.

```
beacon-stall result=reject first=beacon-move case=runner-process.libretro.objective
```

```
-- libretro-objective mode=beacon-stall result=reject first=beacon-move liveness=1 delivery=1 initial=1 catcher_move=1 beacon_move=0 score=0 pcm_prescore=1 pcm_tone=0 pcm_stereo=1 title=1 runs=8 polls=8 video_callbacks=8 audio_batches=8 audio_frames=6408 memory_view=0 distinct=4
```

```
-- libretro-objective-detail slot1-catcher-top=00228822 slot1-beacon-top=0022AAAA slot2-catcher-top=00000000 slot2-catcher-bottom=00228822 slot2-beacon-top=0022AAAA slot3-beacon-top=0022AAAA slot3-beacon-bottom=00000000 slot3-score=00000000 slot4-score=00000000 slot4-beacon-bottom=00000000 slot7-score=00000000 slot7-beacon-top=0022AAAA slot7-catcher-bottom=00228822 slot7-title=00CC8822 pcm-prescore=0 pcm-tone-high=0 pcm-tone-low=0 pcm-call5-first=4005 pcm-call5-last=4805
```

### video-blank (observer XRGB payload zeroed after real validation) — rejects at `initial`

```
video-blank result=reject first=initial case=runner-process.libretro.objective
```

```
-- libretro-objective mode=video-blank result=reject first=initial liveness=1 delivery=1 initial=0 catcher_move=0 beacon_move=0 score=0 pcm_prescore=1 pcm_tone=1 pcm_stereo=1 title=0 runs=8 polls=8 video_callbacks=8 audio_batches=8 audio_frames=6408 memory_view=0 distinct=5
```

```
-- libretro-objective-detail slot1-catcher-top=00000000 slot1-beacon-top=00000000 slot2-catcher-top=00000000 slot2-catcher-bottom=00000000 slot2-beacon-top=00000000 slot3-beacon-top=00000000 slot3-beacon-bottom=00000000 slot3-score=00000000 slot4-score=00000000 slot4-beacon-bottom=00000000 slot7-score=00000000 slot7-beacon-top=00000000 slot7-catcher-bottom=00000000 slot7-title=00000000 pcm-prescore=0 pcm-tone-high=8858 pcm-tone-low=-1147 pcm-call5-first=4005 pcm-call5-last=4805
```

### audio-blank (observer PCM payload zeroed after real validation) — rejects at `pcm-tone`

```
audio-blank result=reject first=pcm-tone case=runner-process.libretro.objective
```

```
-- libretro-objective mode=audio-blank result=reject first=pcm-tone liveness=1 delivery=1 initial=1 catcher_move=1 beacon_move=1 score=1 pcm_prescore=1 pcm_tone=0 pcm_stereo=1 title=1 runs=8 polls=8 video_callbacks=8 audio_batches=8 audio_frames=6408 memory_view=0 distinct=5
```

```
-- libretro-objective-detail slot1-catcher-top=00228822 slot1-beacon-top=0022AAAA slot2-catcher-top=00000000 slot2-catcher-bottom=00228822 slot2-beacon-top=0022AAAA slot3-beacon-top=00000000 slot3-beacon-bottom=0022AAAA slot3-score=00000000 slot4-score=00AA22AA slot4-beacon-bottom=0022AAAA slot7-score=00AA22AA slot7-beacon-top=0022AAAA slot7-catcher-bottom=00228822 slot7-title=00CC8822 pcm-prescore=0 pcm-tone-high=0 pcm-tone-low=0 pcm-call5-first=4005 pcm-call5-last=4805
```

The `audio-blank` control keeps every video predicate live (`initial=1 catcher_move=1
beacon_move=1 score=1`); the `video-blank` control keeps `pcm_tone=1` live.

## Two corrupted-expectation stand-ins

Each stand-in is a scratch copy of the committed ids file with exactly one row changed.
The committed ids file is unchanged (`a55f94a8…`). The wrapper verifies each copy differs
from the committed file before running; the two scratch digests are
`5c5c4206b67f869287a287c7309c94630bdffd38ecf13f749ce134ded8a9e493` (video lane) and
`1b87677bd9a4b056c326a95bb7e28743d3050c51b96f8aaf95aef28a87fdd0b3` (PCM lane), both
distinct from the committed digest. In each run every other predicate still passes, so
the comparator reads expectations rather than echoing observations.

### video-lane: `slot1-catcher-top 35,48,0x00228822` -> `0x00228823` — rejects at `initial`

```
corrupted video-lane result=reject first=initial case=runner-process.libretro.objective
```

```
-- libretro-objective mode=positive result=reject first=initial liveness=1 delivery=1 initial=0 catcher_move=1 beacon_move=1 score=1 pcm_prescore=1 pcm_tone=1 pcm_stereo=1 title=1 runs=8 polls=8 video_callbacks=8 audio_batches=8 audio_frames=6408 memory_view=0 distinct=5
```

```
-- libretro-objective-detail slot1-catcher-top=00228822 slot1-beacon-top=0022AAAA slot2-catcher-top=00000000 slot2-catcher-bottom=00228822 slot2-beacon-top=0022AAAA slot3-beacon-top=00000000 slot3-beacon-bottom=0022AAAA slot3-score=00000000 slot4-score=00AA22AA slot4-beacon-bottom=0022AAAA slot7-score=00AA22AA slot7-beacon-top=0022AAAA slot7-catcher-bottom=00228822 slot7-title=00CC8822 pcm-prescore=0 pcm-tone-high=8858 pcm-tone-low=-1147 pcm-call5-first=4005 pcm-call5-last=4805
```

Only `initial` is `0`; `liveness`, `delivery`, `catcher_move`, `beacon_move`, `score`
and every PCM predicate remain `1`. The observed `slot1-catcher-top` is the unchanged
`00228822`, so the rejection comes from the changed expectation, not the observation.

### pcm-lane: `pcm-tone-high-max 8958` -> `8000` — rejects at `pcm-tone`

```
corrupted pcm-lane result=reject first=pcm-tone case=runner-process.libretro.objective
```

```
-- libretro-objective mode=positive result=reject first=pcm-tone liveness=1 delivery=1 initial=1 catcher_move=1 beacon_move=1 score=1 pcm_prescore=1 pcm_tone=0 pcm_stereo=1 title=1 runs=8 polls=8 video_callbacks=8 audio_batches=8 audio_frames=6408 memory_view=0 distinct=5
```

```
-- libretro-objective-detail slot1-catcher-top=00228822 slot1-beacon-top=0022AAAA slot2-catcher-top=00000000 slot2-catcher-bottom=00228822 slot2-beacon-top=0022AAAA slot3-beacon-top=00000000 slot3-beacon-bottom=0022AAAA slot3-score=00000000 slot4-score=00AA22AA slot4-beacon-bottom=0022AAAA slot7-score=00AA22AA slot7-beacon-top=0022AAAA slot7-catcher-bottom=00228822 slot7-title=00CC8822 pcm-prescore=0 pcm-tone-high=8858 pcm-tone-low=-1147 pcm-call5-first=4005 pcm-call5-last=4805
```

Only `pcm_tone` is `0`; the observed `pcm-tone-high=8858` is inside the original
`8738..8958` window and outside the narrowed `8738..8000` window, so the rejection comes
from the changed expectation. Every other predicate remains `1`.

## Wrapper self-control

```
self-control result=pass forced-exit=1 case=runner-process.libretro.objective controls=4 stand-ins=4
```

It exits 0 under the script's `set -u` and shows both forced-rejection directions failing:
the synthetic positive that claims a rejection and the control that rejects at the wrong
first predicate (`beacon-stall` at `score`), alongside a control that claims `result=pass`,
a missing report and an empty report.

## Observation boundary and non-claim

- The observation boundary is the XRGB and PCM callback content only. This case is a
  regression guard, not a correctness oracle: the oracle and the observation share the
  same fixture, profile, palette and converter, so agreement is not independent evidence
  of hardware accuracy, title compatibility or raw STIC/PSG behaviour.
- The frozen Phase 57 predicate, liveness bound, tolerances, frame/sample windows and all
  four controls are preserved byte-for-byte; no predicate, bound, tolerance or control was
  weakened to make a run pass.
- Generated `.ivsc`/`.exec` images, captures, logs and the private system directory stayed
  in the build tree or a per-task `mktemp -d` / `/tmp` scratch root. None is tracked or
  packaged; `git ls-files -- '*.ivsc' '*.exec'` is empty.
- No package, release, version, tag, dependency, compatibility claim or rights record was
  changed, and the case is not registered in the fast gate.

## Wrapper self-control — exit-code proof (plan 03)

Run from the repository root, in this order:

```
sh tests/libretro-objective.sh self-control
dash tests/libretro-objective.sh self-control
```

Both exited `0` and printed the exact result line:

```
self-control result=pass forced-exit=1 case=runner-process.libretro.objective controls=4 stand-ins=4
```

| shell | exit value |
|---|---|
| `sh` | `0` |
| `dash` | `0` |

`run_one` was inspected (lines 102-125): `rc`, `hung` and `wdbad` are initialised in the
parent (lines 103-105), and `run_one` assigns `wdbad`, `rc` and `hung` in its own body, never
inside `$(...)` or another subshell; no variable the parent reads is assigned in a subshell.
The Phase 57 `hung`-in-a-command-substitution defect is therefore absent, and no wrapper
change was needed.

The synthetic set exercises both forced-rejection directions and all four failing stand-ins,
each of which makes the judge fail (the wrapper would exit `1` if any were accepted): the
control that claims `result=pass` when its role expects a reject, the synthetic positive that
claims `result=reject`, the `beacon-stall` stand-in that rejects at the wrong first predicate
(`score`), and the missing/empty (zero-child) report. The `forced-exit=1` token is the record
that this non-zero branch was exercised.

Wrapper SHA-256: `6c0ab90e12c1367c5d59a3ce7a14a2203b4d13a67cf8e655f6bd973fc5f51181`
(`tests/libretro-objective.sh`), unchanged from the plan 02 binding.

## Preservation and local gate

`runner-process` suite (the pre-phase baseline; the suite files are byte-identical to the
pre-phase HEAD `81f745289d553107207da659d86257996424a6b7`, so the counts are the baseline by
construction):

```
IVS_TEST_OUT_DIR=$(mktemp -d) IVS_TEST_NONCE=none ctest --preset dev -R '^runner-process$' --output-on-failure
```

Result: `100% tests passed out of 1`; the suite's own summary line was
`# suite=runner-process executed=200 skipped=3 failed=0` (pre-phase baseline: 200/3/0). The
four Phase 55 ordinary-content cases are unchanged and green:
`ok 159 runner-process.libretro.null-path-refusal`,
`ok 160 runner-process.libretro.lamp-tone-no-content`,
`ok 161 runner-process.libretro.lamp-tone-no-files`,
`ok 162 runner-process.libretro.lamp-tone-content-reload`; no `not ok` line. The reserved id
`runner-process.libretro.objective` is absent from `data/expected/tests/runner-process.ids`, no
`# -- libretro-objective` token exists in the suite, and `tests/CMakeLists.txt` has no new
recurring case.

Local gate, run on the to-be-committed tree in both dialects, measured wall-clock:

| dialect | command | result | wall-clock | gate's own `gate-time total` |
|---|---|---|---|---|
| `sh` | `sh tools/gate.sh` | `gate: PASS` | 128 s | 128 |
| `dash` | `dash tools/gate.sh` | `gate: PASS` | 130 s | 130 |

Both dialects printed the identical summary line:

```
gate: PASS steps=38/38 controls=420/420 api-calls=19 api-statuses=15 api-rows=61 pinned-defines=120 cc=AppleClang c-presets=2 fault-runs=238 core-imports=7 purity-selftest=7/7 ctest-runs=2 ci-runs=196 ci-uses=2 ci-workflows=2 ci-summary-selftest=11/11 claims=29 provisional=28 handoffs=12 cp1610-rows=74 patterns=1024 unclaimed=0 ambiguous=0 coincidences=1 agree=71 resolved=3 vectors=413 source=292 policy=121 rows-pending=0 policies-pending=0 bus-figure-pages=35 blind-files=13 second-read=13/13 scanned=889 waived=0 discrepancies=110 pending-resolvers=20 open=101 d10-items=47 exit-negative=6/6 exit-negative-derived=110/20/101 discrepancies-selftest=2/2 faults=238/238 tracked=3783 binaries-listed=0 rights-pinned=5/5 terms=9 doc-files=68 profile-keys=155 goldens=29 reports=33 host-dependent=3 release-only=2 mode=tree hygiene-files=3783 hygiene-selftest=3/3 history-commits=1 gates=175 lines=517 input-rows=31 input-policies=11 input-profile-fields=31 files=3783 listings=9 listing-words=1997 manifests=15 effective-yes=12 effective-no=3 rights=24 rights-cleared=3 literal-rows=80 views=2 dump-lines=160 prefix-files=11 archive=members public-symbols=19 defined=142 hdr-alone=10/10 consumer-lines=164 cxx-link=ok pkg-selftest=22/22 records=155 fields=155 unknown-fields=48 classified=48 inert-gated=5 inert-adjudicated=1 policy-refused=13 measurable=29 deferred=0 deferred-named=19 lookup-rows=48 predicted=29 partition=48/48 inert-keys=6 policy-rows=13/13 inert-reads=0 class-join=48/48 discharge-rows=21 discharge-resolved=11/11 debt-sources=2 debt-rows=7 profile-selftest=68/68 covered=4/4 live=29 measured=29 differed=0 unmeasured=0 canary=not-run class-vocab=5 deferral-vocab=4 applicable-vocab=3 discharge-vocab=3 denotation=3/3 sweep=29 psg-rules=21 psg-vectors=120 psg-policies=12 release-selftest=15/15 runner-files=18 cases=14 sources=18 refs-verified=3/4 sources-candidates=9 admissible=2 source-verdict-rows=9 prints-rule=0 ledger-ids=9/9 verdict-second-read=8/8 verdict-ids=9/9 verdict-columns=9/9 ledger-freeze=9/9 ledger-columns=9/9 rights-joined=9 fifo-refused=0 classes-covered=5/6 ledger-vocab=7/7 corpus-no=6 forms=10 stic-read-rows=8 stic-read-agree=7 stic-read-resolved=1 sources-selftest=57/57 state-rows=88 state-cuts=18 tests-expected=5202 tests-executed=5196 tests-skipped=6 tests-missing=0 docs=69 claim-refs=27 stic-rules=67 stic-rows=64 video-frames=26 video-hash-ties=18 video-frame-pairs=9 tags=10 tiers=8
```

Count movement (unchanged except `handoffs`):

| token | pre-phase | now | note |
|---|---|---|---|
| `steps` | 38/38 | 38/38 | unchanged |
| `controls` | 420/420 | 420/420 | unchanged |
| `faults` | 238/238 | 238/238 | unchanged |
| `goldens` | 29 | 29 | unchanged |
| `tests-expected` | 5202 | 5202 | unchanged (no inventory row added) |
| `handoffs` | 11 | 12 | +1 for `H18-1`, added by plan 01 (the ledger held eleven rows at the pre-phase baseline) |
| `docs` | 69 | 69 | unchanged by this plan |
| `gates` / `lines` | 175 / 517 | 175 / 517 | registry unchanged |

Requirement flips and exclusions (same commit): `COV-01`, `COV-02`, `COV-03`, `COV-04`,
`P2-01` and `P2-02` are `Complete` in `.planning/REQUIREMENTS.md`, and each has one row in
`data/expected/important-gates-excluded.ids` (the case is local-only and Phase 59 owns gate
placement, so no recurring gate mechanism exists to register). The important-gates step passes at
`-- important-gates pass gates=175 lines=517`.

The case remains local: no inventory row, no `tests/CMakeLists.txt` recurring case, no
`# -- libretro-objective` suite token, no CI lane, no package member, no release asset and no
claim movement.

One deviation (Rule 1 - bug) was required to keep the gate green with the P2 exclusion rows:
`tools/check/steps/important-gates.sh` derived its `Complete` set with `[A-Z]+-[0-9]+`, which
silently dropped `P2-NN` ids (a digit before the hyphen), so a Complete `P2-01`/`P2-02` could be
neither covered nor recorded as excluded and each exclusion row read
`important-gates-excluded-stale`. The derive regex was widened to `[A-Z][A-Z0-9]*-[0-9]+`,
matching the ledger's own malformed-row grammar `^[A-Z][A-Z0-9]*-[0-9][0-9]*$`; every existing id
(all letter-only prefixes) still matches, so no control changed and `gates`/`lines` stay 175/517.

## Status

`passed`. One bounded positive accepts every XRGB and PCM predicate; four fresh-session
controls each reject exactly their named first predicate with liveness, delivery and the
unaffected lane live; the two corrupted-expectation stand-ins fail at exactly `initial`
and `pcm-tone` while the rest pass; and the wrapper self-control passes under `set -u`.

## Post-review hardening (appended 2026-12-09)

The code review's CR-01 (`58-REVIEW.md`) found that `obj_load_coords` validated a frame's
width/height/pitch but not the coordinate pair itself, so a malformed ids row could read past
the 159x96 buffer. The fix (`7fdcd976`) makes `obj_load_coords` refuse any `x >= width` or
`y >= height` at load time, before indexing, with a named
`-- FAIL libretro-objective-ids: '<key>' coordinate X,Y is outside WxH` line.

This changed the probe source **after** the evidence run. The pre-run binding above is left
exactly as recorded, because it was true when the evidence ran (lesson 21: corrections are
appended notes, never edits to the frozen record). The full evidence was then re-run with the
fixed probe and reproduced every judged line byte-for-byte:

```
positive result=pass first=none case=runner-process.libretro.objective
suppressed-action result=reject first=score case=runner-process.libretro.objective
beacon-stall result=reject first=beacon-move case=runner-process.libretro.objective
video-blank result=reject first=initial case=runner-process.libretro.objective
audio-blank result=reject first=pcm-tone case=runner-process.libretro.objective
corrupted video-lane result=reject first=initial case=runner-process.libretro.objective
corrupted pcm-lane result=reject first=pcm-tone case=runner-process.libretro.objective
```

Current probe digests (post-fix): `tests/ivs_libretro_probe.c` =
`57d3a2a39fcdd6d2e07c5608b7ea04b48e2475e0e028bc2acf54f4cfdc5d17ca`;
`build/dev/tests/ivs_libretro_probe` =
`67f514ef31aa9a205b2b9f2f8cb88dbd9a2afbdcda00fdb06884a89822c16c2f`.

The review's WR-01 also changed the wrapper after the evidence run: `tests/libretro-objective.sh`
now computes the ids digest with `cmake -E sha256sum` instead of `shasum -a 256` (the tree's
convention; identical digest output). The pre-run binding above records the wrapper as it was at
the evidence run (`6c0ab90e…f51181`); the post-fix wrapper digest is
`e354170910db7d1fe6baa61dbf4d28ebb78598c33aa3ea60d377f497f2cf6116`. The evidence was re-run
with the fixed wrapper and reproduced every judged line above. The ids (`a55f94a8…86a242`), module
and images are unchanged by the fixes.
