---
phase: 38-the-close-the-claim-and-the-release
plan: "01"
subsystem: release
tags: [source-archive, ivsn, rights, milestone]
requires: [executive-display-enable, named-operator-preview-frame]
provides: [verified-v0.7.0-prerelease]
requirements-completed: [BOOT-05]
completed: 2026-12-02
---

# Phase 38 Plan 01 Summary

The reviewed v0.7.0 artifact removed the earlier firmware excerpt and
private setup details from the shipped source tree. The smoke record
retains the project-authored control and diagnostic conclusions. The
approved IVSN profile change drives the minor bump and is described
in the release notes and package guide. The claim ledger is
unchanged.

The protected merge kept the tested candidate tree. Its main
push and tag workflow passed. The cold source rehearsal, installed
consumer, member checks and checksum comparison passed. The
downloaded source tar equals the archive of the artifact commit.
The draft and published notes, asset sizes and prerelease state
passed the same assertions. Planted changes to lifecycle, notes and
checksum were refused.

The close binds BOOT-05 to the existing release-posture control that
refuses a planted source archive binary. The artifact phase checks
used the Phase 37 baseline and the exact candidate's native and
Ubuntu logs. Changing a package-inventory count made the W32
comparison fail. The records binding changes only the gate-line
inventory and leaves the six invariant fields fixed.

Exact artifact tree at `d519c27b`, before the records update.

```text
steps=38/38 controls=420/420 faults=238/238 goldens=29 prefix-files=11 binaries-listed=0
gates=173 lines=510 claims=29 provisional=28 handoffs=11 rights=24 rights-cleared=3
tests-expected=5170 tests-executed=5164 tests-missing=0 docs=69
invariants-unchanged=yes
operator-run: none this phase
```

See `.planning/milestones/v0.8.0-MILESTONE-CLOSE.md` for P1–P8 and the release record.
