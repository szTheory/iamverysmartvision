---
phase: "31"
slug: "a-conforming-core-and-its-metadata"
status: verified
threats_open: 0
asvs_level: 1
created: "2026-12-01"
---

# Phase 31 — Security

> All three plans authored a `<threat_model>` at plan time, so this audit **verifies that each
> mitigation exists** rather than scanning for new threats (ASVS L1, `security_block_on: high`).

---

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| the frontend ↔ the module | the frontend resolves 25 entry points by name and fills structs from its own header; the module states the layout and answers callbacks | pointers, ints, an environment command stream |
| the module ↔ the filesystem | exactly one frontend-named content path, plus the system directory the frontend names | a path string, file bytes |
| the module ↔ the core | the module is a build target over the same static objects; no seam enters `core/` | the core's existing public API only |
| the pins ↔ the artifact | three ids files read by the linker, by `host-symbols.sh` and by the shape/input checkers | symbol names, sizes, offsets, enum values |
| the records ↔ the gate | the rights row, the registry rows and their eleven toy mirrors | json, ids lines |

---

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|-----------|----------|-----------|----------|-------------|------------|--------|
| T-31-01 | Tampering | `data/expected/libretro-symbols.ids` | high | mitigate | one file read by the linker and by `host-symbols.sh` in both directions; both directions proved live on this ids file (`host-symbols-missing` / `-extra` stand-ins) | closed |
| T-31-02 | Tampering | `data/expected/libretro-abi-shape.ids` | high | mitigate | cell-by-cell both directions plus a whole-file sha last; the `libretro-abi-shape-stale` stand-in swaps two fields and is refused | closed |
| T-31-03 | Elevation of privilege | the adapter's file access | high | mitigate | `libretro-imports.ids` is the whole filesystem surface and is only ever subtracted; WR-06's fix added a deny set refused even when listed (`allowed=15 outside=0`) | closed |
| T-31-04 | Denial of service | a blocking open at the content path | medium | mitigate (**upgraded from `accept`**) | the plan accepted this as Phase 32's, on the ground that W21's stat-before-open belongs to the system-directory reader. The code review demonstrated a FIFO at the content path blocking `fopen` forever and found the recorded acceptance resting on the suite's watchdog, which a frontend does not have. Fixed in `2479cc37`: the path is stat-ed first and a non-regular file is a named refusal in 0.074 s | closed |
| T-31-05 | Information disclosure | the committed ids files, the log lines, every refusal token | medium | mitigate | the files hold names and numbers only; no absolute or home path in any token; `hygiene --tree` clean at `bc2c71d9` and again after the fixes | closed |
| T-31-06 | Repudiation | `retro_get_system_info`'s version string | medium | mitigate | the version is a `target_compile_definitions` value derived from the build, not a literal in the source | closed |
| T-31-07 | Tampering | `data/expected/libretro-input.ids` | high | mitigate | compared to `input-bits.ids` in both directions; the adapter's mapping is generated from the same file; WR-04/WR-05's fixes refuse a row the artifact can never act on and a duplicate row; the behavioural case `libretro-input-bindings rows=31 probes=39 ok=39` now exists (CR-01's fix) | closed |
| T-31-08 | Tampering | the seven stand-in fixtures under `$tmp` | high | mitigate | every fixture under one `mktemp -d` with the suite's own EXIT trap | closed |
| T-31-09 | Repudiation | the four token lines | high | mitigate | every figure counted in the case from a named file or from the artifact itself | closed |
| T-31-10 | Spoofing | the eleventh argument | medium | mitigate | the module path is `$<TARGET_FILE:ivs_retro_libretro>` from the build system, never a hand-typed path | closed |
| T-31-11 | Denial of service | a blocking or slow artifact read in the one-frame case | low | mitigate (**upgraded from `accept`**) | the suite's watchdog remains the bound, and WR-07's fix makes the case read the pixels so a slow no-op cannot pass | closed |
| T-31-12 | Information disclosure | the fixtures, the token lines, the case comments | low | mitigate | no absolute path, home path or user name in any of them | closed |
| T-31-13 | Tampering | `data/expected/important-gates.ids` and its eleven toy mirrors | high | mitigate | one commit carries the rows, the mirrors and the toy counts; `gates=171 lines=502` recomputed and every toy count compared to its own registry | closed |
| T-31-14 | Repudiation | `FE-01`'s `Complete` status | high | mitigate | the status and its rows are one commit and both refusal directions are proved live | closed |
| T-31-15 | Information disclosure | `data/rights/libretro-core-info.json`, its page row, every record this plan writes | medium | mitigate | the row names strings and a licence, no owner image, digest, name or size; `rights=22 rights-cleared=2` recomputed | closed |
| T-31-16 | Tampering | the exit line assembled from `build/gate/<preset>/runner-process.txt` | high | mitigate | the line is read from the gate's own TAP files, and the gate is re-run by the verifier rather than quoted | closed |
| T-31-17 | Elevation of privilege | the container gate | medium | mitigate | `tools/gate-linux.sh` is the recorded local replay of the Ubuntu leg; it ran, found a real defect (`1b994667` added the crt's profiling stub to the import allowlist), and passed | closed |
| T-31-SC | Tampering | npm/pip/cargo installs | high | mitigate | no package manager is invoked and no dependency is added; the module links only the project's own objects | closed |

*Severity: critical > high > medium > low — only open threats at or above `security_block_on` count toward `threats_open`*

---

## Accepted Risks Log

| Risk ID | Threat Ref | Rationale | Accepted By | Date |
|---------|------------|-----------|-------------|------|

*No accepted risks. Two plan-time acceptances (T-31-04, T-31-11) were closed by the code review's fixes rather than carried.*

---

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-12-01 | 16 | 16 | 0 | orchestrator (ASVS L1 mitigation-existence audit; auditor not spawned — the workflow's short-circuit applies at `threats_open: 0`, `register_authored_at_plan_time: true`, `asvs_level: 1`) |

---

## Sign-Off

- [x] All threats have a disposition (mitigate / accept / transfer)
- [x] Accepted risks documented in Accepted Risks Log
- [x] `threats_open: 0` confirmed
- [x] `status: verified` set in frontmatter

**Approval:** verified 2026-12-01
