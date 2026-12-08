---
feasibility_status: passed
oracle_commit: 06a960d1c0755a64e90f9b620b0cac3c200cd546
oracle_sha256: 5cd404eedf5a386a517fbd7f3f704ee96b7d7049d1eb98e3abae5794ba46b2d5
driver_source_sha256: 8f38febf7af7d7bff43d35b9415692becc0ffa132dfa4a697ab11f450a1d09bc
capture_impl_sha256: 8f38febf7af7d7bff43d35b9415692becc0ffa132dfa4a697ab11f450a1d09bc
wrapper_sha256: 7d1178756a0e311635289f9bb4f1fc1e9d04cf1c83300fa0508e0746dd10b868
driver_executable_sha256: dee5a3bf45b0e2e39bd9f085055271f5064d35e4a688ac8096230f79d2aee799
positive_run: passed
controls_run: passed
---

# Phase 57 feasibility receipt

## Frozen pre-run binding

The corrected schedule, XRGB/PCM witness, control matrix and 15-second child bound are frozen
in [57-ORACLE.md](57-ORACLE.md). This receipt binds that exact oracle commit and digest before
the first positive module session. The oracle bytes were checked with `shasum -a 256`.

| Binding | Value |
|---|---|
| Oracle commit | `06a960d1c0755a64e90f9b620b0cac3c200cd546` |
| Oracle SHA-256 | `5cd404eedf5a386a517fbd7f3f704ee96b7d7049d1eb98e3abae5794ba46b2d5` |

No positive module session or objective control has run yet.

## Disposable comparator and command binding

The disposable comparator, capture implementation, command wrapper and compiled driver
executable are hashed and committed here **before** the positive.

| Item | SHA-256 |
|---|---|
| Scratch driver source (feasibility mode + callback capture, one TU) | `8f38febf7af7d7bff43d35b9415692becc0ffa132dfa4a697ab11f450a1d09bc` |
| Callback capture implementation (same translation unit) | `8f38febf7af7d7bff43d35b9415692becc0ffa132dfa4a697ab11f450a1d09bc` |
| Watchdog and command wrapper | `7d1178756a0e311635289f9bb4f1fc1e9d04cf1c83300fa0508e0746dd10b868` |
| Sanitized driver executable | `dee5a3bf45b0e2e39bd9f085055271f5064d35e4a688ac8096230f79d2aee799` |

The disposable build was configured exactly as recorded in the oracle (Debug, `-O1 -g`,
`IVS_SAN=ON`, `IVS_WERROR=ON`, `IVS_FAULT_CONTROLS=ON`, install libdir `lib`) and built the
targets `ivs_retro_libretro ivs_libretro_probe ivs_images ivs_asm ivs_pack`. The wrapper passed
`sh -n` and the watchdog self-control (quiet stop plus a one-second expiry observing the marker
before TERM and reaping both children) before the positive.

Built identities for this run:

| Artifact | SHA-256 |
|---|---|
| Module `host/ivs_retro_libretro.dylib` | `4d3953e6003bfbee7a0d0ea91ee6f210e2a85a1a13af980fec99e8d6d8e4395d` |
| Generated `images/beacon-catch.ivsc` | `53be6295ed7e5f1becb094e621b272cab96cba1a4451e283bc1e5b38729ac8d0` |
| Generated `images/boot-stub-2.exec` / private `exec.bin` | `a2cea795516799811a3ed1df9020d8ed80b90a5a2322d4e5feac38f350538660` |

The generated IVSC and boot stub are byte-identical to the Phase 56 build; the module digest
differs because the module was rebuilt from the Phase 57 source base. The private scratch system
directory contains only `exec.bin`; the absent `grom.bin` is supplied by the module as its
documented in-memory zero GROM.

## Positive result and disposition

Exactly one bounded ordinary-content positive ran: `sh "$SCRATCH/feasibility.sh" positive`, a
single child process, eight `retro_run` calls, armed 15-second watchdog (no timeout marker
written). The driver loaded the ordinary non-null Beacon Catch path and returned a **full
acceptance** of every frozen predicate:

```text
-- feasibility mode=positive result=pass first=none liveness=1 delivery=1 offered=key3@2,key9@4
   initial=1 catcher_move=1 beacon_move=1 score=1 pcm_prescore=1 pcm_tone=1 pcm_stereo=1
   video=1 pcm=1 runs=8 polls=8 video_callbacks=8 audio_batches=8 audio_frames=6408
   pcm_samples=6408 slot0=00000000 memory_view=0
-- feasibility-detail slot1_catcher_top=00228822 slot1_beacon_top=0022AAAA
   slot2_catcher_top=00000000 slot2_catcher_bottom=00228822 slot3_beacon_top=00000000
   slot3_beacon_bottom=0022AAAA slot4_score=00AA22AA slot7_score=00AA22AA
   pcm3190=0 pcm4292=8858 pcm4295=-1147
```

Every observed value is inside the frozen witness: slot-1 initial catcher/beacon
`0x00228822`/`0x0022AAAA`; slot-2 catcher-move with the top cell erased; slot-3 beacon-move
with the top cell erased; slot-4 and slot-7 score `0x00AA22AA`; PCM 3,190 = 0, 4,292 = 8,858
in [8,738, 8,958], 4,295 = -1,147 in [-1,267, -1,047]; stereo equal; slot 0 is the
display-off border fill `0x00000000` (diagnostic only). Liveness and delivery are independent
of the content predicates: 8 polls, 8 runs, 8 video callbacks, 8 audio batches of 801 frames
(6,408 total), no malformed geometry, no NULL frame, no callback outside a run, and the module
exposed no memory view.

The single positive run is the one permitted session; it was not retried. The frozen wrapper's
`positive` subcommand printed the passing verdict above and then hit a `set -u` defect in its
own exit-code path (`hung` is set inside the command-substitution subshell and is unbound in
the parent), so the wrapper itself exited 1. That is a defect in the disposable shell wrapper's
plumbing, not a content-predicate failure: the driver's verdict line is a full acceptance and
no timeout marker was written. The wrapper file and its frozen SHA-256 are unchanged; the
`controls` subcommand does not read that variable and runs against the same frozen driver.

`feasibility_status` stayed `pending` until the four controls ran and resolved.

## Controls result and final disposition

Because the positive was a full acceptance, the four controls ran through the same frozen driver
and judge, each in a fresh child process with a fresh module handle, machine load,
input/callback state, the same eight-call bound and the same armed 15-second watchdog. Each
rejected exactly its named predicate while liveness and delivery stayed live and the unaffected
output lane passed:

| Control | First predicate | Liveness | Delivery | Unaffected lane | Verdict |
|---|---|---|---|---|---|
| `suppressed-action` (KEY_9 withheld) | `score` | live | live | slot-1/2/3 movement all pass | rejected at score |
| `beacon-stall` (scratch `beacon-frozen` variant) | `beacon-move` | live | live | slot-2 catcher-move passes | rejected at movement |
| `video-blank` (observer video payload zeroed) | `initial` | live | live | PCM score signature passes | rejected at video only |
| `audio-blank` (observer PCM payload zeroed) | `pcm-tone` | live | live | video movement/score passes | rejected at audio only |

Observed control lines:

```text
-- feasibility mode=suppressed-action result=reject first=score liveness=1 delivery=1 initial=1 catcher_move=1 beacon_move=1 score=0 video=0 pcm=0
-- feasibility mode=beacon-stall result=reject first=beacon-move liveness=1 delivery=1 initial=1 catcher_move=1 beacon_move=0 score=0
-- feasibility mode=video-blank result=reject first=initial liveness=1 delivery=1 video=0 pcm=1
-- feasibility mode=audio-blank result=reject first=pcm-tone liveness=1 delivery=1 video=1 pcm=0
```

The `beacon-frozen` mutation changed only the scratch copy at the `beacon_to_bottom:`
`MVII #1, R2` line (to `CLRR R2`); the authored fixture was not modified. The wrapper's
`controls` subcommand exited 0 only after all four matched. The positive plus all four controls
therefore close the feasibility latch as **`feasibility_status: passed`**: PLAY-04 is fulfilled
and Phase 57's gate objective is met. The scratch tree, generated images, captures and logs are
removed at handoff; no production, authored-source, IVSS, profile, palette, converter or
recurring-test file was modified.
