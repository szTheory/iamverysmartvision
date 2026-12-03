---
phase: "40"
slug: "play-one-objective"
status: verified
threats_open: 0
asvs_level: 1
created: "2026-12-02"
---

# Phase 40 — Security

> Per-phase security contract: threat register, accepted risks, and audit trail.

## Trust Boundaries

| Boundary | Description | Data Crossing |
|-----------|-------------|---------------|
| Authored fixture and IVSS schedule to the runner | The runner interprets project-authored bytes under frozen tick, wall-time, frame, input, and capture bounds. | Assembly-built image, logical input schedule, machine state, video, PSG writes, raw samples |
| Frozen predicates to observed results | A stale image or expectation fitted to output can misstate playability; process reports and real variants must reach the same judge. | Scenario assertions, TAP verdicts, report fields, same-judge negative controls |
| Build and variant scratch to tracked and installed paths | Generated content and per-variant reports remain local and disposable. | Build-only IVSC image, temporary content, runner reports |
| Existing toolchain dependencies | The phase uses existing assembler, packer, runner, CTest, and gate targets. | Source and build products |

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|-----------|----------|-----------|----------|-------------|------------|--------|
| T-40-01 | Denial of service | IVSS guest run and capture | medium | mitigate | The canonical scenario stops at 520,000 master ticks, declares a 10-second wall limit, and stays under existing runner capture limits. | closed |
| T-40-02 | Tampering | Scenario expectations and built image | medium | mitigate | Source/listing regeneration and fixture digests bind the built image to tracked source; independent state, input, video, PSG, and audio predicates check the bounded run. Review found the disabled-tone false positive and the correction adds a phase-derived waveform transition plus a tone-disabled negative control. | closed |
| T-40-03 | Information disclosure | Content and output staging | medium | mitigate | The fixture and schedule are project-authored, rights are separately attested in their manifests, the IVSC image is build-only, per-variant output is isolated, and task scratch was removed. | closed |
| T-40-SC | Tampering | Dependency supply | high | mitigate | Existing assembler, packer, runner, CTest, and gate targets were reused; no package installation or dependency was added. | closed |
| T-40-04 | Denial of service | Process variants | medium | mitigate | Real source variants run under the existing process watchdog with the canonical finite schedule and capture bounds. | closed |
| T-40-05 | Tampering | Process report and stand-ins | medium | mitigate | Report variants and real source/IVSS variants use the same judge; expected failure sets are checked, visual counterparts reach the same checkpoint, and the tone-disabled control fails only the new transition assertion. | closed |
| T-40-06 | Information disclosure | Scratch content and output staging | medium | mitigate | Each variant uses fresh content/report paths and existing cleanup; full gates confirm generated binaries remain outside tracked and installed paths. | closed |

## Accepted Risks Log

No accepted risks.

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-12-02 | 7 | 7 | 0 | GSD security auditor, post-fix audit |

## Sign-Off

- [x] All threats have a disposition (mitigate / accept / transfer)
- [x] Accepted risks documented in Accepted Risks Log
- [x] `threats_open: 0` confirmed
- [x] `status: verified` set in frontmatter

**Approval:** verified 2026-12-02

## Security Audit 2026-12-02

| Metric | Count |
|---|---|
| Threats found | 7 |
| Closed | 7 |
| Open | 0 |

The post-fix audit confirmed the canonical channel C samples at ticks 320,000 and 320,256, and the tone-disabled stand-in failed only the transition assertion. Both presets and both gate shells passed with zero missing test IDs.
