---
phase: resolve-fixture-release-use
slug: resolve-fixture-release-use
status: verified
threats_open: 0
asvs_level: 1
created: "2026-12-03"
---

# Phase 42 — Security

> Per-phase security contract: threat register, accepted risks, and audit trail.

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| Repository file lists to manifests | The tracked source archive selection is joined to committed manifest ownership and permissions. | Tracked paths, manifest outputs, rights fields |
| Authorship evidence to release permissions | Existing authorship records must cover each output before release permission is added. | Authorship scope, output paths, allowed-use fields |
| Requirements and registries to controls | Completion claims depend on registry rows, independently recomputed counts, and live negative controls. | Requirement IDs, gate rows, count pins |

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|-----------|----------|-----------|----------|-------------|------------|--------|
| T-42-01 | Tampering | Source path and rights join | high | mitigate | Separate tracked source selection, literal own-directory output anchoring (including dotted-ID mismatch), exact output ownership, effective-rights checks, nonempty selection, and live malformed-path refusals; verified by the full gate. | closed |
| T-42-02 | Tampering | Source archive and cold route | high | mitigate | Full tracked-file archive membership and fresh extraction/build were checked on the exact implementation commit; 124/124 golden comparisons passed. | closed |
| T-42-03 | Tampering | Fixture manifests and rights evidence | high | mitigate | Exact per-output authorship scope was reviewed before adding prospective release permission; no output bytes, paths, recipes, or historical release artifacts changed. | closed |
| T-42-04 | Repudiation | Requirement, registry, and stale-count control | medium | mitigate | PKG-07 is linked to its existing release-posture control; the one-row stale-count negative remains live. | closed |
| T-42-05 | Tampering | Plan 42-04 toy registry overlays | medium | mitigate | Overlay registry rows and count pins were independently recomputed while preserving existing control mutations; the full control suite passed. | closed |
| T-42-06 | Tampering | Plan 42-05 toy registry overlays | medium | mitigate | Overlay registry rows and count pins were independently recomputed while preserving existing control mutations; the full control suite passed. | closed |
| T-42-SC | Tampering | Package supply chain | low | accept | The phase adds no package or dependency and uses installed Git, CMake, and shell tools. The same low-risk rationale appears in the five plan threat models. | closed |

*Status: open · closed · open — below high threshold (non-blocking)*
*Severity: critical > high > medium > low — only open threats at or above the configured high threshold count toward `threats_open`.*
*Disposition: mitigate (implementation required) · accept (documented risk) · transfer (third-party).*

## Accepted Risks Log

| Risk ID | Threat Ref | Rationale | Accepted By | Date |
|---------|------------|-----------|-------------|------|
| AR-42-01 | T-42-SC | No new package or dependency is introduced; the remaining installed-tool supply-chain exposure is low and unchanged. | Project plan under owner-delegated autonomous operation | 2026-12-03 |

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-12-03 | 7 | 7 | 0 | GSD orchestrator, ASVS L1; plan-authored threat register and Phase 42 verification evidence |
| 2026-12-04 | 7 | 7 | 0 | Orchestrator; CR-02 output-anchor fix, targeted regression control, and final shell gates |

## Sign-Off

- [x] All threats have a disposition (mitigate / accept / transfer)
- [x] Accepted risks documented in Accepted Risks Log
- [x] `threats_open: 0` confirmed
- [x] `status: verified` set in frontmatter

**Approval:** verified 2026-12-03
