---
phase: make-a-moving-object-measurable
gate: pre-planning-entry-differential
status: passed
recorded: "2026-12-03"
---

# Phase 43 Entry Probe

## Decision

The frozen differential passed. Retain Phase 43 and `PLAY-03`; proceed to the
phase discussion and planning. The probe and its synthetic source are local and
throwaway. No emulator, fixture, scenario, gate, inventory item, or CI change
was committed by this probe.

## Frozen Differential

Profile: `intv-2609-ntsc-family-p1`, 59,736 master ticks per frame. A project-
authored synthetic cart had two interacting STIC MOBs. A scheduled KEY_3 press
moved MOB1 from guest X register 60 to 44. Its raw visible position changed
from plane X 52 to X 36 (the MOB field offset is 8); it partially overlapped
MOB0 and produced C0 bit `0x0002`. Input events were KEY_3 at tick 160,000 and
neutral at tick 220,000. The IVSS scenario captured frames 1–4 and stopped at
150,000, 260,000, and 320,000 ticks, under the 60-second runner watchdog.

| Stop | Guest observations | Raw video observations |
|---:|---|---|
| 150,000 | V_FRAME=2, no input response yet, MOB1 X=60, collision=0, score=0 | Frame 1 displayed; pixel (58,40)=5 |
| 260,000 | V_FRAME=4, input response=1, MOB1 X=44, collision=2 | Frame 3 displayed; pixel (42,40)=5 and (58,40)=1 |
| 320,000 | V_FRAME=5, input response=1, MOB1 X=44, collision=2, score=1 | Frame 4 displayed |

The final positive runner report showed `input.events=2` and
`input.consumed=2`; all 21 IVSS assertions passed and the outcome was `pass`
(exit 0).

The same IVSS and assertion set then ran against a stand-in cart. Its sole
source mutation branched from the stored collision observation directly to
collision clearing, bypassing the collision-to-score transition. Input
consumption, both MOB positions, corresponding raw pixels, and collision=2
all remained live. The run failed only assertion 20, the final score check
(`expected 1, got 0`), and returned `guest-fail` (exit 10). Its report still
showed `input.events=2`, `input.consumed=2`, and five delivered video slots
(startup slot 0 plus frames 1–4).

## Existing Coverage Still Passes

The low-level STIC suite passed 112/112 cases; the video MOB/collision suite
passed 155/155. The existing `diag-stic2-mob-pass`,
`diag-stic2-collision-pass`, and Beacon Catch scenarios each returned `pass`.
Their scheduled input was fully consumed (1/1, 1/1, and 4/4 events
respectively). Thus the same-judge collision-to-progress failure is not caught
by the pre-existing static STIC/MOB coverage or Beacon Catch.

The runner and low-level suites used the existing `build/dev` executables.
Their corresponding implementation and scenario sources have no changes
between Phase 42 implementation commit `d8f83027` and the Phase 42 transition
record commit. Phase 43's full `runner-process` checks in both development and
release presets remain part of planned implementation verification.

## Probe Calibration Notes

The first frozen run confirmed that the service at tick 59,736 is followed by
an undisplayed startup slot; the first captured frame is frame 1 at the next
service. The second run showed that an input-updated MOB register is visible in
the following delivered frame. The final calibration also recorded background
color 1 outside the moved MOB. The schedule and assertions were amended before
each subsequent runner invocation; the final differential above passed.

No human judgment or hardware observation was used. D10 and D11 remain
unperformed, and the result supports only the synthetic integration gate.
