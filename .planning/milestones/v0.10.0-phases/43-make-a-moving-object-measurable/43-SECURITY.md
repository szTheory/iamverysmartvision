---
phase: "43"
slug: "make-a-moving-object-measurable"
status: verified
# threats_open = count of OPEN threats at or above workflow.security_block_on severity (the blocking gate)
threats_open: 0
asvs_level: 1
created: "2026-12-04"
---

# Phase 43 — Security

> Per-phase security contract: threat register, accepted risks, and audit trail.

---

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| Authored artifacts to release source | The source archive consumes manifest-joined, reviewed tracked bytes. | Assembly source, IVSS scenario, manifest paths, sizes, and digests |
| IVSS and cartridge to runner process | Scheduled guest execution can allocate capture memory or overrun a bounded process. | Scenario checkpoints, cartridge bytes, frame captures, process time |
| Guest and renderer to process judge | The judge consumes independent actionable evidence for each predicate. | Guest state, input events, MOB coordinates, raw pixels, collision, score |
| Requirement and mechanism to registry | The checker resolves a Complete requirement to an existing gate mechanism. | Requirement records, gate IDs, test inventory rows |
| Good fixture to control overlay | Control runs compare overlaid registries to committed baselines. | Registry rows, expected findings, independently counted pins |
| Committed witness to requirement status | Completion is derived from fresh process evidence and a known judge. | Test reports, registry rows, requirement status, commit identity |

---

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|-----------|----------|-----------|----------|-------------|------------|--------|
| T-43-01 | Tampering | Fixture provenance | high | mitigate | Effective-yes author-attested manifests match tracked paths, sizes, and digests; manifests preflight checks release permission. `fixtures/FX-mob-collision-objective-1/manifest.json`, `fixtures/FX-mob-collision-scenario-1/manifest.json`, `tools/check/manifests.cmake` | closed |
| T-43-02 | Denial of service | IVSS capture and run loop | high | mitigate | Three checkpoints, four captured frames, existing 60-second watchdog, and isolated scratch for variants. `data/scenarios/mob-collision-objective.ivss`, `tests/runner-process-tap.sh` | closed |
| T-43-03 | Repudiation | Scenario and judge report | medium | mitigate | Judge checks unique report fields and complete assertion-status sets; both presets record the positive run and three named negative controls. `tests/runner-process-tap.sh`, `build/gate/dev/runner-process.txt`, `build/gate/release/runner-process.txt` | closed |
| T-43-04 | Tampering | Bad-requirement overlay records | medium | mitigate | Phase 5 and 6 overlays preserve exact append-only deltas and original refusal tokens. `tools/check/controls/important-gates-bad-req-phase5/EXPECT`, `tools/check/controls/important-gates-bad-req-phase6/EXPECT` | closed |
| T-43-05 | Repudiation | Uncovered-requirement observations | medium | mitigate | Original refusal tokens remain and independent overlay counts match local pins. `tools/check/controls/important-gates-req-uncovered-phase5/overlay/data/expected/important-gates-count.ids`, `tools/check/controls/important-gates-req-uncovered-phase6/overlay/data/expected/important-gates-count.ids` | closed |
| T-43-06 | Tampering | Overlay mechanism identities and coverage | medium | mitigate | Control runner enforces declared overlay deltas and expected findings. `tools/check/run-controls.sh` | closed |
| T-43-07 | Repudiation | Independent local count pins | medium | mitigate | Four local counts match their registries; controls exercise the good tree and negative overlays. `tools/check/run-controls.sh` | closed |
| T-43-08 | Repudiation | Real completion record | high | mitigate | PLAY-03 resolves to the registered judge; fresh dev and release reports show the judge and all three controls passed. `.planning/REQUIREMENTS.md`, `data/expected/important-gates.ids`, `tools/check/steps/important-gates.sh` | closed |
| T-43-09 | Tampering | Stale count control | medium | mitigate | The stale overlay remains one row short, inherits the good-tree pin, and preserves its original expected finding. `tools/check/controls/important-gates-count-stale/EXPECT`, `tools/check/controls/_good/tree/data/expected/important-gates-count.ids` | closed |
| T-43-10 | Repudiation | Committed-tree gate result | medium | mitigate | Ten controls are registered; the gate propagates runner failures and the full-gate record pins the passing result to one implementation commit. `tools/gate.sh`, `data/expected/controls/important-gates.ids`, `43-05-SUMMARY.md` | closed |
| T-43-11 | Repudiation | Phase 7 uncovered-requirement observation | medium | mitigate | The original SCN-01 refusal remains and the local pin matches the independently counted overlay. `tools/check/controls/important-gates-req-uncovered-phase7/EXPECT`, `tools/check/controls/important-gates-req-uncovered-phase7/overlay/data/expected/important-gates-count.ids` | closed |
| T-43-SC (43-01) | Tampering | Package supply chain | low | accept | Existing project tools and build targets only; no dependency or install step is added. | closed — accepted risk |
| T-43-SC (43-02) | Tampering | Package supply chain | low | accept | Existing shell checkers only; no install step is added. | closed — accepted risk |
| T-43-SC (43-03) | Tampering | Package supply chain | low | accept | Existing shell checkers only; no install step is added. | closed — accepted risk |
| T-43-SC (43-04) | Tampering | Package supply chain | low | accept | Existing shell checkers only; no install step is added. | closed — accepted risk |
| T-43-SC (43-05) | Tampering | Package supply chain | low | accept | Existing project scripts only; no install step is added. | closed — accepted risk |

*Status: open · closed · open — below high threshold (non-blocking)*
*Severity: critical > high > medium > low — only open threats at or above workflow.security_block_on count toward threats_open*
*Disposition: mitigate (implementation required) · accept (documented risk) · transfer (third-party)*

---

## Accepted Risks Log

| Risk ID | Threat Ref | Rationale | Accepted By | Date |
|---------|------------|-----------|-------------|------|
| R-43-SC | T-43-SC in plans 43-01 through 43-05 | Low-severity residual package supply-chain exposure; this phase adds no dependency or install step and uses the existing project tools. | Owner-authorized Phase 43 plan disposition | 2026-12-04 |

---

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-12-04 | 16 plan registrations | 16 | 0 | gsd-security-auditor; orchestrator documented the accepted plan risk |

---

## Sign-Off

- [x] All threats have a disposition (mitigate / accept / transfer)
- [x] Accepted risks documented in Accepted Risks Log
- [x] `threats_open: 0` confirmed
- [x] `status: verified` set in frontmatter

**Approval:** verified 2026-12-04
