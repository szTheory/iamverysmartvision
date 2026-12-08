# Phase 56 No-Go: Frozen public output witness absent

**Disposition:** no-go; Phase 56 is de-scoped before Plan 56-02.
**Date:** 2026-12-07
**Tested source commit:** `2e298461e4ff43a938a38cd3822a20b3a0432251`
**Oracle commit and digest:** `dfa3e07ac4e1ad63aa88541b3818d7ae5c139353`, SHA-256 `cf38628296fa6e362df9a7cd797d1364c713a199e59879ab7d3ad5ad2f9c4524`
**Requirement:** PLAY-04 remains unfulfilled and is moved to deferred scope.

## What was derived and attempted

The source-derived eight-call schedule and public callback oracle are preserved
in [56-ORACLE.md](56-ORACLE.md). The disposable driver and watchdog identities,
pre-run binding, and complete machine result are in
[56-FEASIBILITY.md](56-FEASIBILITY.md). The schedule offered KEY_3 at zero-based
run call 1 and KEY_9 at call 3, aligned to slots 1 and 3; it completed through
slot 7 within the 15-second child bound.

The one permitted positive session used the ordinary file-backed dynamic
module route, generated Beacon Catch IVSC, generated synthetic boot stub, and
the profile `intv-2609-ntsc-family-p1`. Build inputs and outputs were:

| Artifact | SHA-256 |
|---|---|
| Module `ivs_retro_libretro.dylib` | `9950acccbe2458153b1a324d89f1c070092837f7d5843f4c625091c110c249f0` |
| Generated `beacon-catch.ivsc` | `53be6295ed7e5f1becb094e621b272cab96cba1a4451e283bc1e5b38729ac8d0` |
| Generated `boot-stub-2.exec` / private `exec.bin` | `a2cea795516799811a3ed1df9020d8ed80b90a5a2322d4e5feac38f350538660` |

The source-derived oracle remained unchanged after launch. No real firmware,
commercial or owner media, personal RetroArch session, production edit, or
recurring test edit was used.

## Exact failure and independent liveness

The command was `sh "$phase56_scratch/feasibility.sh" positive`. It returned
exit 1 without a timeout. The first frozen positive content predicate failed
at slot 1: catcher-top `(35,48)` was `0x00000000`, expected `0x00228822`.
The same callback's beacon-top marker was `0x0022AAAA`. At slot 2 the
catcher-bottom and beacon-top markers matched `0x00228822` and `0x0022AAAA`;
at slot 3 the beacon-bottom marker matched `0x0022AAAA`. Thus the first
documented movement witness was absent even though later selected movement
pixels arrived.

The slot-3 pre-score pixel was `0x00000000`, as expected, but the slot-7 score
cell was also `0x00000000`, expected `0x00AA22AA`. PCM indices 3,190, 4,292,
and 4,295 were all stereo `(0,0)`, so the two predeclared score-tone witnesses
were absent. The judge returned `movement=0 score=0 tone=0`.

The public route and callback machinery were live: 8 run calls, 8 input polls,
136 input-state queries, 8 valid 159×96 XRGB video callbacks, 8 audio-batch
callbacks with 801 frames each (6,408 total), one system-directory query, and
XRGB8888 accepted. Held-input masks were `02` for KEY_3 at call 1 and `08` for
KEY_9 at call 3. Invalid geometry, audio extent errors, and callbacks outside
a run were all zero. These counts establish delivery and execution only; they
do not substitute for the missing guest-output markers.

## Controls not run

The positive failed, so Plan 56-01's no-go branch applied and no control was
launched. The recorded scratch matrix remains a proposal, not an executed
result:

| Control | Disposition |
|---|---|
| Suppressed action | Unrun |
| `beacon-frozen` objective-progress control | Unrun |
| Video observation blanking | Unrun |
| Audio observation blanking | Unrun |

No second positive or retry was run. Plan 56-02 did not start.

## Evidence needed to reopen

Reopen only through a new reviewed phase plan after a source derivation
explains the absent first pixel and provides a predeclared public witness that
the unchanged objective can satisfy. The derivation must start from the
authored Beacon Catch source and listing, unchanged IVSS, selected profile,
frame-export palette, and module call/slot boundaries. It must state an exact
pixel coordinate, palette word, and bounded callback slot for the initial
catcher and beacon movement, then re-freeze the later score pixels and PCM
samples before another positive run. A callback observation alone is not an
oracle and must not be used to retrofit the expected value.

Any new feasibility attempt must first bind its frozen oracle and exact
disposable comparator by commit and digest. It must then demonstrate one
bounded ordinary-content positive with separate offered-input, callback,
XRGB, and PCM observations. Only after that passes may fresh sessions show the
same judge rejecting suppressed action, the source-authored beacon-lane
freeze at the earlier movement witness, video blanking, and audio blanking,
while each unaffected output and the run/callback liveness checks pass. No
RAM/debug API or hidden counter observation is allowed.

## Accepted debt

PLAY-04 remains deferred and unfulfilled. The actual public module did not
satisfy the frozen output witness in the bounded positive session, and all
negative-control evidence is unavailable because the positive gate failed.
No recurring coverage, production change, verification-as-passed, or Plan
56-02 admission is justified by this result.
