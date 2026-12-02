---
phase: "34"
slug: the-control-transfer
status: verified
threats_open: 0
asvs_level: 1
created: 2026-12-02
---

# Phase 34 security verification

| Threat | Disposition | Verified mitigation |
|---|---|---|
| T-34-01, operator image disclosure | Closed | The added gate cases assemble their own test program into a temporary directory, load the project stub and zero graphics image, and build the sibling from the same source. Native and Ubuntu tree hygiene passed. The local operator record contains scalar execution observations. |
| T-34-02, misleading or unbounded runner judgment | Closed | Both tests use the existing watchdog and a fixed guest budget. The started sibling reaches the RAM instruction and returns to its caller. Its marker fails by the exact expected value. The positive case observes the target fetch and marker. |
| T-34-SC, tool substitution | Closed | CTest passes the compiled assembler target path explicitly. Missing tools fail the cases. No dependency install was added. |

## Security audit

All planned mitigations were checked against the implementation and gate
results. Open threats at or above the configured threshold: 0.
