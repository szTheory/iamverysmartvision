---
phase: "41"
slug: "compare-and-close-the-loop"
status: verified
threats_open: 0
asvs_level: 1
created: "2026-12-03"
---

# Phase 41 — Security

> Per-phase security contract: threat register, accepted risks, and audit trail.

---

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| Local executable lookup and public MAME references → feasibility report | The report combines executed local availability checks with separately labeled source observations and unknown runtime behavior. | Command results, public source links, no emulator or firmware bytes |
| Project-authored fixture and schedule → possible future reference candidate | Phase 41 did not execute a candidate; any later run is gated by a pre-existing pinned executable and a rights-clean deterministic route. | `beacon-catch.asm` and IVSS schedule only |
| Phase report → requirements and milestone records | The report records the no-go and points to close evidence without changing claims or handoff evidence. | Repo-relative evidence pointers and derived inventory checks |

---

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|-----------|----------|-----------|----------|-------------|------------|--------|
| T-41-01 | Spoofing | Candidate and evidence identity | medium | mitigate | `41-REFERENCE.md` records the exact PATH checks, repository search scope, source/runtime distinction, and local limit; no comparison is claimed. | closed |
| T-41-02 | Tampering | Claims and evidence ledger | medium | mitigate | `41-01-SUMMARY.md` records protected-path comparison, claims and handoff checks, important-gates reconciliation, and the EV-12 mutation guard. | closed |
| T-41-03 | Information disclosure | Feasibility report and captures | medium | mitigate | The report uses repo-relative fixture paths and public source links; no captures or emulator payloads were created; the files check reports no listed binaries. | closed |
| T-41-SC | Tampering | Emulator or firmware supply | high | mitigate | The check used availability lookups only. No emulator or firmware was installed, downloaded, built, vendored, or run; reopening requires separately verified executable provenance. | closed |

*Status: open · closed · open — below high threshold (non-blocking)*  
*Severity: critical > high > medium > low — only open threats at or above workflow.security_block_on count toward threats_open*  
*Disposition: mitigate (implementation required) · accept (documented risk) · transfer (third-party)*

---

## Accepted Risks Log

No accepted risks.

---

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-12-03 | 4 | 4 | 0 | Codex orchestrator, ASVS L1 |

---

## Sign-Off

- [x] All threats have a disposition (mitigate / accept / transfer)
- [x] Accepted risks documented in Accepted Risks Log
- [x] `threats_open: 0` confirmed
- [x] `status: verified` set in frontmatter

**Approval:** verified 2026-12-03
