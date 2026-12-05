---
phase: "50"
slug: "gate-a-new-burgertime-witness"
status: verified
threats_open: 0
asvs_level: 1
created: "2026-12-05"
---

# Phase 50 — Security

> Per-phase security contract: threat register, accepted risks, and audit trail.

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| Owner-local data to tracked records | Private or rights-bearing material must not flow into phase evidence or shared files. | Potential cartridge/firmware bytes, private media, paths, captures, raw output, and derived hashes. |
| Reviewed sources to decision and traceability | Source observations must not be promoted into title evidence or broader permission claims. | Tracked rights disposition, historical authored-scene observations, inference, and unknowns. |

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|-----------|----------|-----------|----------|-------------|------------|--------|
| T-50-01 | Information disclosure | Result, verification, traceability, and summary | high | mitigate | Used tracked sources only; reviewed the exact five-path task allowlist; staged-content checks reported `phase50-staged-review: PASS`; tree hygiene passed 3/3. | closed |
| T-50-02 | Tampering | VIS-04 result and status | medium | mitigate | Linked the exact rights and Phase 47 records; reconciled all six witness prerequisites, traceability, and separate deferrals with `phase50-records: PASS`. | closed |
| T-50-SC | Tampering | Package supply chain | low | accept | No package-manager operation, dependency addition, package change, claim, or release file was made. | closed (accepted) |

*Status: open · closed · open — below high threshold (non-blocking)*
*Severity: critical > high > medium > low — only open threats at or above the configured `security_block_on` threshold count toward `threats_open`.*
*Disposition: mitigate · accept · transfer.*

## Accepted Risks Log

| Risk ID | Threat Ref | Rationale | Accepted By | Date |
|---------|------------|-----------|-------------|------|
| R-50-SC | T-50-SC | The phase adds no package or dependency surface; the low residual supply-chain exposure is unchanged. | Phase plan 50-01 | 2026-12-05 |

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-12-05 | 3 | 3 | 0 | GSD secure-phase (ASVS L1) |

## Sign-Off

- [x] All threats have a disposition (mitigate / accept / transfer)
- [x] Accepted risks documented in Accepted Risks Log
- [x] `threats_open: 0` confirmed
- [x] `status: verified` set in frontmatter

**Approval:** verified 2026-12-05
