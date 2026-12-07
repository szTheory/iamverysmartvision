---
feasibility_status: no_go
oracle_commit: dfa3e07ac4e1ad63aa88541b3818d7ae5c139353
oracle_sha256: cf38628296fa6e362df9a7cd797d1364c713a199e59879ab7d3ad5ad2f9c4524
positive_run: failed
---

# Phase 56 feasibility receipt

## Frozen pre-run binding

The run schedule, public callback predicates, liveness requirements, control
matrix, and 15-second child bound are frozen in [56-ORACLE.md](56-ORACLE.md).
This receipt binds that exact oracle commit and digest before the first
positive module session. The oracle bytes were checked with `shasum -a 256`.

The module and fixture identities are those recorded in the oracle: dynamic
module `9950acccbe2458153b1a324d89f1c070092837f7d5843f4c625091c110c249f0`,
Beacon Catch IVSC `53be6295ed7e5f1becb094e621b272cab96cba1a4451e283bc1e5b38729ac8d0`,
and generated boot stub `a2cea795516799811a3ed1df9020d8ed80b90a5a2322d4e5feac38f350538660`.
No positive module session or objective control has run yet.

## Disposable command and guard validation

The disposable driver is a scratch copy of `tests/ivs_libretro_probe.c` with a
feasibility-only mode and an adjacent callback capture implementation. It was
compiled with the project probe's strict warning, `-Werror`, ASan, and UBSan
flags. The wrapper passed `sh -n`. Its watchdog self-control passed a quick
quiet stop and a one-second expiry, observing the timeout marker before TERM
and reaping both children.

The exact disposable driver inputs and executable were frozen before launch:

| Item | SHA-256 |
|---|---|
| Scratch copy with feasibility dispatch | `dc2e2180147c942400660cd91fdec4e6cc5d67ce2ae37df138578f6198b74712` |
| Callback capture implementation | `6b3180e73b62eb96b2216a0a61167ec8a5abca7cd18fa08fc11745986c73c254` |
| Watchdog and command wrapper | `198890577f6db94b2f291babc64304933fbb58c9c6346289549c21bd53b6a04a` |
| Sanitized driver executable | `d6e801a87e1823a2b257c461f215b7ddadd537c2de5683c900142e400efa924a` |

The predeclared positive command was:

```sh
sh "$phase56_scratch/feasibility.sh" positive
```

The child used the ordinary dynamic module path and the synthetic private
system directory described by the oracle. The build source was commit
`2e298461e4ff43a938a38cd3822a20b3a0432251`; the disposable Ninja build used
Debug, `-O1 -g`, ASan/UBSan, `IVS_WERROR=ON`, and
`IVS_FAULT_CONTROLS=ON`, as specified in the linked oracle.

## Positive result and disposition

The child completed within the 15-second bound and returned exit code 1. It
loaded the ordinary non-null Beacon Catch path. The module, image, boot stub,
oracle commit/digest, scratch comparator, and watchdog inputs are the exact
identities listed above and in `56-ORACLE.md`. The first frozen content
predicate failed: on slot 1, the catcher-top marker at `(35,48)` was
`0x00000000`, expected `0x00228822`. The other slot-1 beacon-top pixel was
`0x0022AAAA`. Slot 2's catcher-bottom marker was `0x00228822`, and the slot-2
beacon-top marker was `0x0022AAAA`. Slot 3's beacon-bottom marker was
`0x0022AAAA`; its pre-score marker remained `0x00000000`. The slot-7 score
marker was `0x00000000`, expected `0x00AA22AA`.

The independent liveness and callback observations were: 8 run calls, 8 input
polls, 136 input-state queries, 8 valid video callbacks, 8 audio-batch
callbacks containing 6,408 stereo frames total, one system-directory query,
and XRGB8888 accepted. Observed held-input masks were `02` for KEY_3 at call 1
and `08` for KEY_9 at call 3. There were no invalid geometries, malformed
audio extents, or callbacks outside a run. PCM indices 3,190, 4,292, and 4,295
were each `(0,0)`; the required positive tone bounds were absent. The judge
reported `movement=0 score=0 tone=0`; the first failure is the slot-1
catcher-top pixel, before the score and tone predicates.

The positive result closes the feasibility latch as `no_go`. The four
predeclared controls are all **unrun** because the positive failed. No second
positive or control session was started. No Plan 56-02 work is admitted.
