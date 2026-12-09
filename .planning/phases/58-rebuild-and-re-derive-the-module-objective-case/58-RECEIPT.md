---
phase: 58-rebuild-and-re-derive-the-module-objective-case
plan: '02'
case: runner-process.libretro.objective
status: pending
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

## Status

Pending the corrupted-expectation stand-ins and the wrapper self-control (next task).
