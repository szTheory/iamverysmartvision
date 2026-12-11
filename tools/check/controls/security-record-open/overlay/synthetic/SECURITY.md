---
phase: synthetic
status: secured
threats_total: 1
threats_closed: 0
threats_open: 1
asvs_level: 1
verified: 2026-12-11
---

# Synthetic record - one open threat, no accepted risk

The claims step must refuse this record by name: `threats_open: 1` with no `accepted_risk:` line is
an unclosed risk, and a record may not assert a silent zero.
