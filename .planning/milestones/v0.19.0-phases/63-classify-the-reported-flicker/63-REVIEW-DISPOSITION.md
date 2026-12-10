---
phase: 63
review: 63-REVIEW.md
titles: json
findings:
  - id: CR-01
    severity: critical
    disposition: fixed
    title: "flicker-probe.sh overwrites an input image when --out resolves to the same path"
  - id: WR-01
    severity: warning
    disposition: fixed
    title: "The probe's classify match is no-flag-fired, not vector equality"
  - id: WR-02
    severity: warning
    disposition: fixed
    title: "Run mode reports a failed run as a successful all-dash table"
  - id: WR-03
    severity: warning
    disposition: fixed
    title: "Positional arguments are re-split and globbed under POSIX sh"
  - id: WR-04
    severity: warning
    disposition: fixed
    title: "The probe's image-containment refusal is never exercised by any gate case"
  - id: WR-05
    severity: warning
    disposition: fixed
    title: "Run-mode report parsing is not judged; the yes branch is never taken"
  - id: WR-06
    severity: warning
    disposition: fixed
    title: "The late and early edge scenarios cannot distinguish the two boundary limbs"
  - id: WR-07
    severity: warning
    disposition: fixed
    title: "video_add has no section-array bound; the array is now exactly full"
  - id: WR-08
    severity: warning
    disposition: fixed
    title: "The malformed-plane judge accepts a refusal for any reason"
  - id: IN-01
    severity: info
    disposition: deferred
    title: "Dead harness state added by the delivery modes"
  - id: IN-02
    severity: info
    disposition: deferred
    title: "Documented refusal order does not match the probe"
  - id: IN-03
    severity: info
    disposition: deferred
    title: "Several refusal branches are claimed but untested"
  - id: IN-04
    severity: info
    disposition: deferred
    title: "A skip or interruption leaves a stale or unmarked table"
open: 0
total: 13
recorded: 2026-12-10T08:10:00.000Z
---

# Phase 63: Code Review Disposition

| Finding | Severity | Disposition | Source |
|---------|----------|-------------|--------|
| CR-01 | critical | fixed | 63-REVIEW.md (fixed in 56c3e82f: same-path and symlink refusal; gate case `runner-process.flicker-probe.same-path`) |
| WR-01 | warning | fixed | 63-REVIEW.md (fixed in 56c3e82f: per-index vector equality and OR flag set) |
| WR-02 | warning | fixed | 63-REVIEW.md (fixed in 56c3e82f: run-mode failure exits 3; gate case `.run-failure`) |
| WR-03 | warning | fixed | 63-REVIEW.md (fixed in 56c3e82f: quoted positional rebuild; space-in-path assertion) |
| WR-04 | warning | fixed | 63-REVIEW.md (fixed in 56c3e82f: gate case `.image-tree`) |
| WR-05 | warning | fixed | 63-REVIEW.md (fixed in 56c3e82f: gate case `.run-parse` pins the yes extraction) |
| WR-06 | warning | fixed | 63-REVIEW.md (fixed in 56c3e82f: new `diag-flicker-1-edge-steady` scenario; the BE/DE boundary remains indistinguishable in the runner report and the in-process counter is the recorded discriminator) |
| WR-07 | warning | fixed | 63-REVIEW.md (fixed in 05cb575b: `video_add` exits when the section array is full) |
| WR-08 | warning | fixed | 63-REVIEW.md (fixed in 56c3e82f: exact short-row reason required) |
| IN-01 | info | deferred | 63-REVIEW.md (INFO; out of scope) |
| IN-02 | info | deferred | 63-REVIEW.md (INFO; out of scope) |
| IN-03 | info | deferred | 63-REVIEW.md (INFO; out of scope) |
| IN-04 | info | deferred | 63-REVIEW.md (INFO; out of scope) |

Dispositions: `open` (recorded, not yet triaged), `fixed`, `skipped`, `deferred`.
Set `deferred` by hand and put the reason in the Source cell; both are preserved. A `|` in the reason is kept as prose and escaped on the next run.
Re-running the gate keeps every row it can. A row the current review no longer reports is kept and its Source cell flagged, so a finding does not leave this record silently.
