---
phase: 37-the-picture
plan: "01"
subsystem: video
tags: [stic, preview, handoff]
requires: [executive-display-enable]
provides: [named-operator-preview-frame]
affects: [38]
requirements-completed: [BOOT-04]
completed: 2026-12-02
---

# Phase 37 Plan 01 Summary

The orchestrator ran the build-only presenter from the corrected
release tree with the Phase 35 wrapped cartridge and local system
images. The expected first nonblank frame was 5. Two captures in a
mode-0700 scratch directory bracketed the Phase 36 display-enable
transition.

A separate public-API stream requested one complete slot at a time
with STOP_ON_FRAME. It checked monotonic progress, the exact slot
count, contiguous indices, the slot header and registered geometry.
The same slot check refused the skipped-index and extra-slot
stand-ins for their intended reasons. The runner converter's PPM
bytes from each named slot matched the presenter's entire file.
The preceding complete frame was uniform. The positive scalar below
counts the RGB entries of the preview palette. The operator's
RetroArch visual observation is recorded in H31-1 with evidence none
and disposition not performed.

The synthetic judge reuses the Lamp Tone record run and the unstrobed
runner output. It validates the whole stream and the last slot header
before comparing colours. The retained development and release TAP
reports show `frame=12 distinct-colours=3` and the expected
`picture-blank-stand-in=one-colour` refusal. The same suite passes the
owner-content export refusal and the original Phase 34 transfer
witness. The judge adds an ID under an existing step. Review fixed
the diagnostic placement so the TAP artifact retains both results.

The workstation-specific reference in an unpublished plan draft was
removed from the phase history before retesting. The displayed
picture came from the operator-local run. Captured outputs and the
probe were removed. The gate continues to use project-authored
content and retains the recorded runner restriction.

## Verification

Both native shells and tree hygiene passed on the Phase 37 tested
tree. The native summary lines match byte for byte. The opening
Phase 36 and closing Phase 37 checks agree on each invariant.
Changing a count in a disposable summary was rejected. The final
release candidate will run the Ubuntu gate before publication.

Tested tree: `276ab195`.

```text
steps=38/38 controls=420/420 faults=238/238 goldens=29 prefix-files=11 binaries-listed=0
gates=173 lines=510 claims=29 provisional=28 handoffs=11 rights=24 rights-cleared=3
tests-expected=5170 tests-executed=5164 tests-missing=0 docs=69
invariants-unchanged=yes
operator-run: frame=5 distinct-colours=9
```
