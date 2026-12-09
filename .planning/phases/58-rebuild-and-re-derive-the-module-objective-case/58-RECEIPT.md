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

## Status

`passed`. One bounded positive accepts every XRGB and PCM predicate; four fresh-session
controls each reject exactly their named first predicate with liveness, delivery and the
unaffected lane live; the two corrupted-expectation stand-ins fail at exactly `initial`
and `pcm-tone` while the rest pass; and the wrapper self-control passes under `set -u`.
