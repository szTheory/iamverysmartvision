# Phase 54: Audit diagnostic coverage and independent oracles - Research

**Researched:** 2026-12-06  
**Domain:** Repository evidence census, deterministic data joins, diagnostic oracle lineage  
**Confidence:** HIGH

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

### Implementation Decisions

#### Audit boundary
- Inventory every open or partial discrepancy and every compatibility claim against current fixtures, scenarios, goldens, and assertion-bearing test IDs. Keep resolved discrepancy rows visible as context, not candidate gaps. Do not infer that an `open` discrepancy is untested merely from its status.
- Deep-screen only candidate behaviors. For each, record why current coverage does not exercise the target failure mode, the independent source or derivation and its lineage, exact profile/schedule assumptions, expected observation, minimal reproduction, execution bound, liveness condition, and same-judge negative that removes the target result while unrelated activity remains live.
- If no candidate meets every gate, produce a bounded no-go naming the missing source/oracle and exact evidence needed to reopen. Do not add a test to increase counts or encode the implementation's current behavior as its own oracle.
- Keep the map and its citations phase-local and reviewable. Do not run the emulator or tests merely to make a candidate look supported; this phase's result is a source and coverage audit.

#### Decided autonomously
- [Audit boundary] Q: "How broad should the discrepancy and claim inventory be before ruling a behavior uncovered?" → Selected: "Map all open/partial discrepancy rows and all claims to the current diagnostic inventories, with resolved rows retained as context; deep-screen only candidate gaps." — The read-only crosswalk can be expanded or corrected before planning without changing code, public contracts, rights, or compatibility claims.

### the agent's Discretion
Choose a concise phase-local artifact layout and organize the crosswalk so each row can be traced to the exact fixture, scenario, golden, expected test ID, and oracle lineage. Candidate acceptance gates and the conditional Phase 55 drop rule are fixed by the milestone records.

### Deferred Ideas (OUT OF SCOPE)
- Phase 55 remains conditional and is dropped before planning on a no-go. Owner-facing smoke is optional and supplemental only for a specific subjective question. Commercial titles, third-party ROMs, external emulator builds, a menu/UI phase, physical qualification, owner-held EXEC/GROM, and any release or compatibility claim remain out of scope under the frozen milestone context.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| DIAG-01 | “Establish a defensible diagnostic target or bounded no-go. Audit open compatibility discrepancies and claims against project-owned fixtures, scenarios, goldens, and expected test inventories. Select a behavior only if it is genuinely uncovered, its expected result can be independently derived from permitted technical evidence, and a bounded minimal case can be rejected by a live same-judge negative control. Exit with a reviewable coverage map and a frozen case contract, or a bounded no-go naming the missing source/oracle and exact evidence needed to reopen. This requirement does not itself authorize title media, owner images, an external emulator, physical testing, or a compatibility claim.” | The ledger shapes, manifest/scenario/golden/test inventory join points, and oracle-lineage rules below support a complete row-level crosswalk and candidate screen. [VERIFIED: .planning/REQUIREMENTS.md:10-19] |
</phase_requirements>

## Summary

Phase 54 is a read-only repository audit. It should join the source ledgers to current fixture manifests, IVSS scenarios, expected-output records, test ID inventories, and the code that actually asserts those IDs. No new package or runtime path is needed. The source ledgers are JSON objects containing `discrepancies` and `claims`; a read-only `jq` summary in this session counted 110 discrepancy rows (`"status": "open"` 101, `"status": "partial"` 7, `"status": "resolved-primary"` 2) and 29 claim rows. These are current-tree counts, not results from the earlier targeted audit. [VERIFIED: data/discrepancies.json:1-13, 96-103, 166-173, 576-583; data/claims.json:1-23]

Keep two judgments separate in the crosswalk: how directly an existing test exercises the target behavior, and what lineage supports its expected result. A named test, a matching topic, a golden digest, or an `open` status alone does not establish independent coverage. The earlier v0.15 audit is explicitly targeted rather than exhaustive, so use it to seed candidate screening only after the complete census. [VERIFIED: .planning/phases/54-audit-diagnostic-coverage-and-independent-oracles/54-CONTEXT.md:18-22, 52-55; .planning/research/v0.15.0-coverage-to-oracle-audit.md:3-4, 22, 32-36]

**Primary recommendation:** Build the census from exact IDs and repository-relative paths, preserve the two resolved rows as context, and classify coverage depth independently from oracle lineage. Deep-screen only candidates whose failure mode, permitted evidence, profile/schedule, observable, bound, liveness, and same-judge negative can all be named; otherwise write the bounded no-go and drop conditional Phase 55 before planning it. [REC; VERIFIED: .planning/phases/54-audit-diagnostic-coverage-and-independent-oracles/54-CONTEXT.md:18-28; .planning/ops/GUARDRAILS-v0.15.md:9-29, 31-44]

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Ledger and inventory census | Database / Storage | — | The authoritative inputs are committed JSON, manifests, scenario files, goldens, and ID inventories; the output is a review artifact. No deployed runtime tier changes. [VERIFIED: .planning/phases/54-audit-diagnostic-coverage-and-independent-oracles/54-CONTEXT.md:35-48] |
| Assertion and runner linkage | API / Backend | Database / Storage | The runner/test harness owns scenario execution and assertions; persisted scenario and expected-ID files supply its inputs. Phase 54 only traces these existing boundaries. [VERIFIED: docs/runner.md:1-12; data/expected/runner-scenarios.ids:1-16; tests/runner-process-tap.sh:3-16] |
| Oracle-lineage decision | Database / Storage | API / Backend | The audit compares recorded expected values and their source lineage with current assertions; it does not change machine behavior or host presentation. [VERIFIED: docs/evidence-tiers.md:34-53; .planning/phases/54-audit-diagnostic-coverage-and-independent-oracles/54-CONTEXT.md:9-11] |

## Project Constraints (from AGENTS.md)

- Keep the inventory exact and recompute row counts from committed files. Do not treat `open` as synonymous with untested; make missing evidence visible. [VERIFIED: AGENTS.md:14-24, 58-60; .planning/ops/GUARDRAILS-v0.15.md:17-20]
- Label source observations, historical reports, executed results, inference, recommendation, and unknowns separately. Code presence and old reports are not fresh test results. [VERIFIED: AGENTS.md:88-90; .planning/research/v0.15.0-coverage-to-oracle-audit.md:3-6, 32-36]
- Keep machine progress, logical input, raw video, raw audio, and host presentation as separate observations. Repeated hashes and shared-core agreement establish repeatability, not accuracy. [VERIFIED: AGENTS.md:74-81]
- Use project-authored sources and existing manifest/IVSC/IVSS contracts. Do not use third-party or commercial content, EXEC/GROM, external emulator builds, owner-held media, hardware measurements, or raw captures under this scope; preserve rights, D10/D11, P2, and package-readiness boundaries. [VERIFIED: .planning/phases/54-audit-diagnostic-coverage-and-independent-oracles/54-CONTEXT.md:9-11, 59-63; .planning/ops/GUARDRAILS-v0.15.md:24-29, 48-62, 74-76]
- Do not add a dependency, fixture, implementation, claim, compatibility label, CI check, package change, software version, tag, or release in Phase 54. Keep runner code and the recurring gate unchanged. [VERIFIED: .planning/phases/54-audit-diagnostic-coverage-and-independent-oracles/54-CONTEXT.md:9-11, 45-48; .planning/REQUIREMENTS.md:33-45]
- Keep verification local and cheap; add recurring CI only for a distinct failure at measured useful cost. Clean up task-owned temp trees, processes, and connections before handoff. [VERIFIED: AGENTS.md:19-35; .planning/ops/GUARDRAILS-v0.15.md:64-73; .agents/skills/ops-hygiene/SKILL.md:62-67]
- Reserve human handoff for a specific subjective procedure tools cannot judge, record it with `evidence: none`, and do not ask again in a later milestone. Manual smoke is not an accuracy, timing, D10, or D11 result. [VERIFIED: AGENTS.md:14-24; .planning/ops/GUARDRAILS-v0.15.md:59-62]

## Standard Stack

### Core

| Library / input | Version | Purpose | Why Standard |
|---|---|---|---|
| `data/discrepancies.json`, `data/claims.json` | `"schema_version": 1` | Authoritative row sets for the audit. | Phase context identifies these as the source ledgers; their top-level arrays and record keys are present in the files. [VERIFIED: .planning/phases/54-audit-diagnostic-coverage-and-independent-oracles/54-CONTEXT.md:35-38; data/discrepancies.json:1-13; data/claims.json:1-13] |
| Existing fixture/scenario/golden/test inventories | Current committed tree | Join targets and assertion evidence. | These are the frozen inventory surfaces in the phase boundary; no replacement or new dependency is authorized. [VERIFIED: .planning/phases/54-audit-diagnostic-coverage-and-independent-oracles/54-CONTEXT.md:35-48] |

### Supporting

| Tool | Version observed | Purpose | When to Use |
|---|---|---|---|
| `jq` | `jq-1.7.1-apple` | Parse JSON and derive stable row/count summaries. | Read the ledgers and validate exact ID sets; no custom JSON parser is needed. [VERIFIED: terminal `jq --version`] |
| `rg` | `16.0.0` | Find exact IDs and source locations. | Trace an expected ID into test source, then inspect the assertion and judge. [VERIFIED: terminal `rg --version`] |
| Git | `2.41.0` | Identify the audited tree and inspect repository-relative files. | Record the source commit in the artifact; do not infer a clean tree or fresh test result from it. [VERIFIED: terminal `git --version`; AGENTS.md:88-90] |

**Installation:** None. No package or dependency should be added for this phase. [VERIFIED: .planning/phases/54-audit-diagnostic-coverage-and-independent-oracles/54-CONTEXT.md:9-11]

## Architecture Patterns

### System Architecture Diagram

```mermaid
flowchart LR
  L[Discrepancy and claim ledgers] --> N[Normalize row IDs and profile dependencies]
  M[Fixture manifests] --> J[Exact-path and exact-ID joins]
  S[IVSS scenarios and schedules] --> J
  G[Expected records and goldens] --> J
  T[Expected test ID inventories] --> A[Inspect actual assertion and judge]
  J --> A
  N --> A
  A --> C[Coverage depth plus oracle lineage]
  C --> D{Every candidate gate passes?}
  D -->|yes| K[Freeze exact case contract]
  D -->|no| X[Bounded no-go and reopening evidence]
```

The diagram describes a read-only evidence flow; generated guest images and traces are not inputs to the Phase 54 audit. [VERIFIED: .planning/ops/GUARDRAILS-v0.15.md:24-29; .planning/phases/54-audit-diagnostic-coverage-and-independent-oracles/54-CONTEXT.md:20-22]

### Recommended Project Structure

Keep the audit output in the active Phase 54 directory. Use one row-level crosswalk and a clearly separated candidate case-contract or bounded no-go section; avoid editing source ledgers, fixtures, scenarios, tests, or runner code. [REC; VERIFIED: .planning/phases/54-audit-diagnostic-coverage-and-independent-oracles/54-CONTEXT.md:20-22, 45-48]

### Pattern 1: Exact-ID census and joins

**What:** Extract every eligible discrepancy and claim row, preserve its source ID, and join to inventories by exact repository-relative path or exact registered test ID. Confirm a test ID in both the expected inventory and the source that executes the assertion. The runner scenario inventory maps each scenario ID to `data/scenarios/<id>.ivss`; the runner-process test inventory documents `runner-process.scenario.<id>` as one case for each scenario row. [VERIFIED: data/expected/runner-scenarios.ids:1-16; data/expected/tests/runner-process.ids:1-4; tests/runner-process-tap.sh:5-16; tests/CMakeLists.txt:758-765]

**When to use:** For the complete census and any candidate gap. Do not use substring matches or topic similarity as evidence of a direct join. [REC; VERIFIED: .planning/phases/54-audit-diagnostic-coverage-and-independent-oracles/54-CONTEXT.md:18-20, 52-55]

### Pattern 2: Separate coverage depth from oracle lineage

**Coverage depth (recommended audit labels):** `direct` means the assertion exercises the target behavior under the relevant profile/schedule and observes the discriminating output; `partial` means only an adjacent branch, subset, or mismatched profile/observation is exercised; `none` means no assertion-bearing test ID for the target failure mode was located. These are audit labels, not existing project enum values. [REC; VERIFIED: .planning/phases/54-audit-diagnostic-coverage-and-independent-oracles/54-CONTEXT.md:18-20, 52-55]

**Oracle lineage (separate column):** Record the actual source/derivation and whether it is independent, derived from a cited source, a selected profile policy, repeatability-only, or unknown. Trace author/source/chronology where available; an `independent-derivation` label alone does not eliminate shared-source or shared-author risk. The project defines: “`deterministic-repeatability` means repeated executions give identical output, which establishes repeatability and not accuracy.” Shared-core agreement is not independent evidence. [VERIFIED: docs/evidence-tiers.md:34-53, 91-97; data/golden/diag-stic2-collision-pass.expect:1-23]

**Important:** Keep “current implementation/test result” separate from “permitted evidence for the expected result” and “unknown.” A same-judge live negative must remove the target result while unrelated guest progress remains live; a frame count, elapsed time, or nonempty output alone is not a liveness oracle. [VERIFIED: .planning/phases/54-audit-diagnostic-coverage-and-independent-oracles/54-CONTEXT.md:20-22; .planning/ops/GUARDRAILS-v0.15.md:33-41]

### Anti-Patterns to Avoid

- **Status-based gap inference:** The ledger status `open` does not mean untested; compare the row’s target condition with actual assertions. [VERIFIED: .planning/ops/GUARDRAILS-v0.15.md:17-20; data/discrepancies.json:6-13]
- **Golden equals independent oracle:** A generated digest or same-core comparison demonstrates repeatability. For an expected-value file, trace the derivation source and chronology; the collision expectation explicitly records both its derivation and shared-author/source limitations. [VERIFIED: docs/evidence-tiers.md:39-50, 91-97; data/golden/diag-stic2-collision-pass.expect:17-23]
- **ID mention equals assertion:** Ledger prose can contain historical test IDs. Require an exact current inventory match and inspect the test source’s behavior and judge; the collision suite demonstrates a named assertion and a corruption self-control in source. [VERIFIED: data/discrepancies.json:12-13; tests/video/video_collision.c:122-153, 1060-1097]
- **Coverage and confidence collapsed into one grade:** A direct test may still depend on a policy-selected or repeatability-only expected value; report both axes. [VERIFIED: docs/evidence-tiers.md:34-50, 91-97]
- **Candidate without live non-vacuity:** A judge that can pass with the target result removed is not a useful acceptance predicate; preserve unrelated guest progress in the negative control. [VERIFIED: .planning/ops/GUARDRAILS-v0.15.md:37-41]

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---|---|---|---|
| Parse JSON ledgers | Regex or a new parser | Existing `jq` | JSON escaping and nested `depends_on`/source fields make line grep lossy; `jq` is already available in the current environment. [VERIFIED: data/discrepancies.json:1-13; data/claims.json:1-13; terminal `jq --version`] |
| Determine fixture rights | Hash-only or filename heuristic | Existing `fixtures/*/manifest.json` provenance and `allowed_use` records | The manifest contract states a hash proves identity, not rights, and records source, recipe, notices, and allowed use. [VERIFIED: docs/fixture-manifest.md:3-6, 14-39] |
| Establish hardware truth | Emulator output, repeated digest, or shared-core agreement | Permitted primary technical source or independently traceable derivation; otherwise record unknown/no-go | Project policy and evidence tiers explicitly separate repeatability from accuracy. [VERIFIED: AGENTS.md:78-87; docs/evidence-tiers.md:39-50, 91-97] |

**Key insight:** An inventory match answers “is there an assertion?”; provenance answers “why should this expected result be trusted?” Neither answers the other. [REC; VERIFIED: .planning/phases/54-audit-diagnostic-coverage-and-independent-oracles/54-CONTEXT.md:18-22, 52-55]

## Common Pitfalls

### Pitfall 1: Treating ledger status as coverage
**What goes wrong:** An `open` row is declared uncovered without checking existing tests.  
**Why it happens:** Status tracks unresolved compatibility evidence, not test inventory membership.  
**How to avoid:** Audit each eligible row against exact assertions and retain resolved rows as context.  
**Warning signs:** A gap list copied from status values or a candidate explained only by “open.” [VERIFIED: .planning/ops/GUARDRAILS-v0.15.md:17-20; data/discrepancies.json:3, 6-13]

### Pitfall 2: Mistaking broad or adjacent tests for direct coverage
**What goes wrong:** A test family or nearby feature is counted as exercising a specific edge condition.  
**Why it happens:** Topic names and wildcard test-family references hide input, profile, schedule, and observation differences.  
**How to avoid:** Record the exact test ID, stimulus/setup, profile, assertion, and relevant branch; label partial when the discriminating condition is absent. [REC; VERIFIED: .planning/phases/54-audit-diagnostic-coverage-and-independent-oracles/54-CONTEXT.md:20, 52-55; data/expected/tests/video.ids:146-151]

### Pitfall 3: Calling a repeatability record independent
**What goes wrong:** A golden generated from the implementation is treated as an external expected result.  
**Why it happens:** Hash stability looks precise but says only that the same producer repeats.  
**How to avoid:** Trace the golden’s oracle marker, derivation document, cited source, chronology, and shared authorship. Use “repeatability” or “unknown” unless independent support is actually established. [VERIFIED: docs/runner.md:32; docs/evidence-tiers.md:39-50, 91-97]

### Pitfall 4: Trusting a named test ID without inspecting its judge
**What goes wrong:** A registry row is treated as proof even though its implementation may not assert the intended output or may have a vacuous control.  
**Why it happens:** Inventories enumerate names; test source contains the actual predicate and negative control.  
**How to avoid:** Trace expected ID → registration/inventory → source function → compared value → same-judge stand-in. The existing collision suite documents this chain and its table-corruption self-control. [VERIFIED: data/expected/tests/runner-process.ids:1-4; tests/video/video_collision.c:1060-1097]

### Pitfall 5: Turning the targeted memo into the census
**What goes wrong:** The earlier candidate review is treated as proof that every gap is known.  
**Why it happens:** It reviewed selected CPU/video rows, not every ledger row.  
**How to avoid:** Recompute census sets from current files and use the memo only as candidate context. [VERIFIED: .planning/research/v0.15.0-coverage-to-oracle-audit.md:3-4, 22, 32-36]

## Code Examples

Read-only ledger extraction patterns; they do not run tests or the emulator. Field names are taken from the opened source records. [VERIFIED: data/discrepancies.json:5-13; data/claims.json:5-13]

```sh
# Stable discrepancy export: [id, status, topic, resolver, evidence]
jq -r '.discrepancies[] | [.id, .status, .topic, .resolver, .evidence] | @tsv' data/discrepancies.json

# Claim dependencies and artifact lineage stay visible as separate columns.
jq -r '.claims[] | [.id, .profile, .tier, .artifact, (.depends_on | join(",")), .standing] | @tsv' data/claims.json

# For each candidate test ID, find exact occurrences and inspect the source rather than accepting a text match.
rg -n -F -- "$test_id" data/expected/tests tests
```

For scenario evidence, follow the exact scenario ID from `data/expected/runner-scenarios.ids` to the `.ivss` file, then to its expected record and registered `runner-process.scenario.<id>` row. Inspect the runner process judge before calling it assertion-bearing. [VERIFIED: data/expected/runner-scenarios.ids:1-16; data/expected/tests/runner-process.ids:1-4; tests/runner-process-tap.sh:5-16]

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|---|---|---|---|
| Treat matching hashes or shared-core output as accuracy evidence. | Keep deterministic repeatability separate from source expectation, independent implementation, hardware measurement, and playable guest progress. | Current project policy; no migration date asserted. | A candidate with only repeatability evidence cannot pass the independent-oracle gate. [VERIFIED: AGENTS.md:78-81; docs/evidence-tiers.md:34-53, 91-97] |
| Treat a discrepancy status or related test family as a coverage conclusion. | Require exact target-condition assertions and record direct/partial/none separately from oracle lineage. | Frozen for Phase 54. | Avoids both false gaps and overclaimed coverage. [REC; VERIFIED: .planning/phases/54-audit-diagnostic-coverage-and-independent-oracles/54-CONTEXT.md:18-22, 52-55] |

**Deprecated/outdated:** Inferring “untested” from `open`, or “accurate” from repeated digest/shared-core agreement, is explicitly disallowed by the current project and phase policy. [VERIFIED: .planning/ops/GUARDRAILS-v0.15.md:17-20; docs/evidence-tiers.md:91-97]

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|

No research claims are tagged `[ASSUMED]`; recommendations are labeled as recommendations and the ASVS mapping is cited separately.

## Open Questions (RESOLVED)

No planning questions remain. Whether any candidate qualifies is the execution outcome required by DIAG-01.

## Phase 54 Execution Outcome

The earlier review examined selected candidates and found no qualifying behavior among them. Phase 54 will complete the row-by-row census and screen plausible candidates against the independent-source, exact profile and schedule, bound, liveness, and same-judge control gates. Record a frozen case contract for a qualifying target and retain Phase 54 verification as the Phase 55 activation gate. If none qualifies, record the missing evidence and exact reopening condition in a bounded no-go and drop Phase 55 before planning. [VERIFIED: .planning/research/v0.15.0-coverage-to-oracle-audit.md:14-22, 32-36; .planning/REQUIREMENTS.md:10-19, 31; .planning/ops/GUARDRAILS-v0.15.md:9-13, 33-44]

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| `jq` | Read-only ledger parsing and counts | ✓ | `jq-1.7.1-apple` | No package needed; use another already-installed structured JSON reader only if unavailable. [VERIFIED: terminal `jq --version`] |
| `rg` | Exact ID/source search | ✓ | `16.0.0` | Existing shell tools; inspect full matching source before classifying. [VERIFIED: terminal `rg --version`] |
| Git | Pin the reviewed tree and read tracked files | ✓ | `2.41.0` | — [VERIFIED: terminal `git --version`] |

**Missing dependencies with no fallback:** None identified. No external service, emulator, media, build, or test dependency is authorized or needed for this source audit. [VERIFIED: .planning/phases/54-audit-diagnostic-coverage-and-independent-oracles/54-CONTEXT.md:9-11, 20-22]

## Validation Architecture

### Test Framework

| Property | Value |
|----------|-------|
| Framework | Existing project CMake/CTest suites plus line-based test ID inventories; not an execution path for this read-only audit. [VERIFIED: tests/CMakeLists.txt:725-765; data/expected/tests/runner-process.ids:1-4] |
| Config file | `tests/CMakeLists.txt` [VERIFIED: tests/CMakeLists.txt:758-765] |
| Quick run command | No test command in Phase 54. Use read-only count, uniqueness, and exact-join checks over the generated crosswalk; do not run CTest, build fixtures, or invoke the emulator. [VERIFIED: .planning/phases/54-audit-diagnostic-coverage-and-independent-oracles/54-CONTEXT.md:20-22] |
| Full suite command | Not applicable to the audit output; running project tests/emulator is outside the frozen phase boundary. [VERIFIED: .planning/phases/54-audit-diagnostic-coverage-and-independent-oracles/54-CONTEXT.md:9-11, 20-22] |

### Phase Requirements → Validation Map

| Req ID | Behavior | Validation Type | Automated / review check | File Exists? |
|--------|----------|-----------------|--------------------------|-------------|
| DIAG-01 | Every in-scope ledger row appears exactly once; joins point to current fixture/scenario/golden/test sources; direct/partial/none coverage and oracle lineage are separate; candidate or no-go meets the frozen gates. | Artifact consistency plus source review | Recompute counts/ID sets with `jq`; check unique row IDs, dangling paths/IDs, exact source assertions, and candidate/no-go fields. Keep any helper temporary and phase-owned. | Crosswalk and verifier are phase deliverables; no dedicated verifier exists. |

### Sampling Rate

- **Per task:** Run cheap read-only JSON/ID/path consistency checks before broader source review.
- **Phase gate:** Review all required rows, candidate contract or bounded no-go, and conditional Phase 55 traceability. No emulator/test execution in Phase 54. [VERIFIED: .planning/ops/GUARDRAILS-v0.15.md:9-20, 42-44]

### Wave 0 Gaps

- No project code test gap applies to this source-audit phase. The phase plan should include checks for duplicate/missing crosswalk rows and unresolved exact joins; a temporary checker is sufficient and must not become CI by default. [REC; VERIFIED: AGENTS.md:19-24; .planning/ops/GUARDRAILS-v0.15.md:64-73]

## Security Domain

The phase changes no application, runner, network service, or authentication flow. OWASP ASVS 5.0.0 says chapters may be selected or omitted based on relevance, so use only the controls that match local structured-data and file-path handling; this is not an ASVS compliance claim. [CITED: https://asvs.owasp.org/; https://github.com/OWASP/ASVS/blob/master/5.0/en/0x03-What-is-the-ASVS.md]

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V1 Encoding and Sanitization | Yes, narrowly | Treat parsed repository text as data; use structured parsing and avoid interpreting ledger or Markdown content as executable instructions. ASVS 5.0.0 identifies V1 as Encoding and Sanitization and includes safe-deserialization controls. [CITED: https://github.com/OWASP/ASVS/blob/master/5.0/docs_en/OWASP_Application_Security_Verification_Standard_5.0.0_en.json] |
| V2 Validation and Business Logic | Yes, narrowly | Check row shape, required keys, ID uniqueness, exact profile dependency paths, and exact cross-file joins before drawing conclusions. [CITED: https://github.com/OWASP/ASVS/blob/master/5.0/docs_en/OWASP_Application_Security_Verification_Standard_5.0.0_en.json] |
| V5 File Handling | Partial | Read only the repository-rooted sources and write only the phase-local artifact or task-owned temp data; avoid untrusted path expansion and keep file sizes bounded. The ASVS file-path requirement is in V5.3.2. [CITED: https://github.com/OWASP/ASVS/blob/master/5.0/en/0x14-V5-File-Handling.md] |
| Web frontend, API, authentication, session, token, OAuth, cryptography, and WebRTC controls | No | Phase 54 does not add or change those surfaces; the ASVS relevance guidance supports omitting irrelevant chapters. [CITED: https://github.com/OWASP/ASVS/blob/master/5.0/en/0x03-What-is-the-ASVS.md] |

### Known Threat Patterns for this audit

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| Missing, duplicate, or malformed ledger rows create a false gap or false pass. | Tampering | Validate JSON shape, unique IDs, row-set totals, and both directions of every exact join. |
| Path text escapes the repository or writes over unrelated files. | Tampering / Information Disclosure | Keep source paths repository-relative; use the fixed phase directory and a unique task temp directory for scratch. [VERIFIED: docs/fixture-manifest.md:36-39; .planning/ops/GUARDRAILS-v0.15.md:70-73] |
| Repeated output or same-core comparison is presented as an independent oracle. | Spoofing | Record producer, source lineage, and evidence category separately; preserve repeatability as repeatability only. [VERIFIED: docs/evidence-tiers.md:39-50, 91-97] |
| Instruction-like text in files is mistaken for workflow instructions. | Elevation of Privilege | Treat repository and fetched content as data; follow only task and project instructions. [VERIFIED: .planning/phases/54-audit-diagnostic-coverage-and-independent-oracles/54-CONTEXT.md:20-22; AGENTS.md:88-90] |

## Sources

### Primary (HIGH confidence)

- `.planning/phases/54-audit-diagnostic-coverage-and-independent-oracles/54-CONTEXT.md` — locked scope, census boundary, artifact discretion, and candidate gates.
- `.planning/REQUIREMENTS.md` — DIAG-01 exit contract and DIAG-02 activation/drop rule.
- `.planning/ops/GUARDRAILS-v0.15.md` — exact inventories, source requirements, liveness and no-go invariants.
- `data/discrepancies.json`, `data/claims.json`, `docs/evidence-tiers.md` — source ledger fields, status/tier vocabulary, and limits on repeatability.
- `docs/fixture-manifest.md`, `docs/runner.md`, `data/expected/runner-scenarios.ids`, `data/expected/tests/runner-process.ids`, `tests/CMakeLists.txt`, `tests/runner-process-tap.sh` — manifest/scenario/test registration and assertion join points.
- `data/scenarios/diag-stic2-collision-pass.ivss`, `data/golden/diag-stic2-collision-pass.expect`, `tests/video/video_collision.c` — inspected example of profile/schedule/observation, explicit oracle caveat, registered assertions, and judge self-control.
- `AGENTS.md` and `.agents/skills/ops-hygiene/SKILL.md` — project evidence, dependency, verification, and cleanup constraints.

### Secondary (MEDIUM confidence)

- [OWASP ASVS 5.0.0 overview](https://asvs.owasp.org/) — version and chapter-tailoring guidance.
- [ASVS 5.0.0 machine-readable requirements](https://github.com/OWASP/ASVS/blob/master/5.0/docs_en/OWASP_Application_Security_Verification_Standard_5.0.0_en.json) — V1 and V2 category/control names.
- [ASVS V5 File Handling](https://github.com/OWASP/ASVS/blob/master/5.0/en/0x14-V5-File-Handling.md) — bounded local path/file handling relevance.
- `.planning/research/v0.15.0-coverage-to-oracle-audit.md` — historical targeted review only; not fresh runtime evidence or an exhaustive census.

### Tertiary (LOW confidence)

- None.

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — only existing local data and verified installed CLI tools are recommended.
- Architecture: HIGH — phase context and current source files directly define the audit inputs and joins.
- Pitfalls: HIGH — based on frozen project guardrails, evidence-tier definitions, and inspected assertion/negative-control examples.
- Security mapping: MEDIUM — scoped from official ASVS 5.0.0 sources; the phase is not a web-application security review.

**Research date:** 2026-12-06  
**Valid until:** 30 days for workflow guidance; recompute every inventory count and exact join from the tree at Phase 54 execution.
