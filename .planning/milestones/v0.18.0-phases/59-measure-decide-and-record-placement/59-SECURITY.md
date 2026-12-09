---
phase: 59-measure-decide-and-record-placement
status: secured
threats_total: 7
threats_closed: 7
threats_open: 0
asvs_level: 1
verified: 2026-12-09
---

# Phase 59 — Security Verification

Threat register authored at plan time across `59-01-PLAN.md` and `59-02-PLAN.md`. All 7 threats
verified closed against the implementation at HEAD. ASVS L1.

## Threat verification

| Threat ID | Category | Severity | Disposition | Evidence |
|-----------|----------|----------|-------------|----------|
| T-59-01 | Tampering | high | mitigate | `git diff --exit-code -- host/libretro/ivs_libretro.c` exits 0; the sampling line is the unmutated original; the mutation appears only in the committed diff record with its restore proof. |
| T-59-02 | Integrity | high | mitigate | 14 alternating pairs (7 dev, 7 release), every row 11 fields, every arm `suite=runner-process executed=200 skipped=3 failed=0`; recomputed deltas match to 2 dp. |
| T-59-03 | Integrity | high | mitigate | Independent recomputation reproduces every derived median, the pooled max, the hosted window, the threshold and the projections; the D59-01 `figures:` clause matches all derived tokens. |
| T-59-04 | Integrity | high | mitigate | Nothing registered (no inventory row, token, provenance file or registry row); the exclusion row records the declared-not-run reason; the wrapper and ids are byte-identical to the phase base. |
| T-59-05 | Integrity | medium | mitigate | Hosted medians are command-derived from the last five `ci-runs.tsv` rows; the supersession of the CONTEXT illustrative figures is recorded. |
| T-59-06 | Integrity | medium | mitigate | Full gate re-run at HEAD: `gate: PASS`, `gates=175 lines=517`, `tests-missing=0`; COV-05 exclusion row present and Complete. |
| T-59-SC | Supply chain | low | mitigate | The phase diff contains only planning documents and the exclusion row; no dependency, source or generated artifact. |

## Unregistered flags

None. Neither summary declares a new unmapped attack surface.

## Notes

The `declared-not-run` outcome is a records-only decision; no implementation code was added. All
seven declared mitigations are present and independently reproduced. Gate confirmed green at HEAD.
