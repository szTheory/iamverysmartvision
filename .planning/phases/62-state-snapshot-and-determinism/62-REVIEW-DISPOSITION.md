---
phase: 62
review: 62-REVIEW.md
titles: json
findings:
  - id: WR-01
    severity: warning
    disposition: open
    title: "`sc_frame_ticks()` can return 0, and `SC_FRAME` is a divisor at two call sites"
  - id: IN-01
    severity: info
    disposition: open
    title: "`vf_gram_base()` / `vf_frame_ticks()` return 0 silently; the negative control lives in another executable"
  - id: IN-02
    severity: info
    disposition: open
    title: "Derivation helpers hardcode registry index 0 while the state derivation uses `st_profile_index()`"
  - id: IN-03
    severity: info
    disposition: open
    title: "`HARNESS_FPS_DEN` is a dead macro"
  - id: IN-04
    severity: info
    disposition: open
    title: "The deliberate-literals inventory is not exhaustive"
  - id: IN-05
    severity: info
    disposition: open
    title: "GRAM-06's registered mechanism proves the gating fix's liveness, not the requirement's stated determinism/performance claim"
open: 6
total: 6
recorded: 2026-12-10T04:50:17.446Z
---

# Phase 62: Code Review Disposition

| Finding | Severity | Disposition | Source |
|---------|----------|-------------|--------|
| WR-01 | warning | fixed | 62-REVIEW.md (fixed in this phase: nonzero guard) |
| IN-01 | info | open | - |
| IN-02 | info | open | - |
| IN-03 | info | open | - |
| IN-04 | info | open | - |
| IN-05 | info | open | - |

Dispositions: `open` (recorded, not yet triaged), `fixed`, `skipped`, `deferred`.
Set `deferred` by hand and put the reason in the Source cell; both are preserved. A `|` in the reason is kept as prose and escaped on the next run.
Re-running the gate keeps every row it can. A row the current review no longer reports is kept and its Source cell flagged, so a finding does not leave this record silently. ONE exception: when a finding id is REUSED by a different finding, the earlier decision cannot keep a row — the id is taken — and it is dropped. A RECORDED decision (anything but `open`) is named on the console when that happens; a row still at `open` is replaced silently, because `open` records no decision to lose.
