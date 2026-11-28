# Requirements Archive: v0.5.0 The Source Verdict and the Way to Look

**Archived:** 2026-11-28
**Status:** SHIPPED

No milestone is open. This file is kept in place as the v0.5.0 record; the archive holds
the copy taken at the close in `.planning/milestones/v0.5.0-REQUIREMENTS.md` (the two
`Scope record` pointers below were re-pointed at that copy after it was taken), and
`/gsd-new-milestone` replaces this file wholesale when the next milestone (v0.6.0) is
defined.

---

# Requirements: iamverysmartvision

**Milestone:** v0.5.0 The Source Verdict and the Way to Look
**Defined:** 2026-11-27
**Core Value:** A deterministic, observable machine core whose every compatibility claim is bound to an exactly named profile and independent evidence — never an unqualified "it runs Intellivision games" label.
**Scope record:** `.planning/milestones/v0.5.0-CONTEXT.md`. **Guardrails:** `.planning/ops/GUARDRAILS-v0.5.md`.

The v0.4.0 set (5 requirements, all Complete) is archived in
`.planning/milestones/v0.4.0-REQUIREMENTS.md`; v0.3.0 (9 Complete), v0.2.0 (8
Complete, 2 Deferred) and v0.1.0 (50 Complete) in their own archives. Numbering
continues from them per category; new categories start at 01.

**This milestone's claim count is conditional on its exit.** `claims ∈ {29,30}` and
`provisional ∈ {28,29}`: Exit B mints no claim (29/28), Exit A mints at most one
`source-expectation` claim (30/29) whose standing D-50 computes from its dependency
tier. Every phase record states which exit the tree is in. Nothing reaches
`measured-hardware`, and `CL-0002` remains the only `established` claim unless Exit
A's source is `tier1-primary-doc`.

## v0.5.0 Requirements

### Evidence and the oracle

- [x] **ORACLE-01**: The milestone's search for a document the engine did not
  produce is a **closed, rights-first object committed before any page is opened**:
  one candidate list frozen at the form commit (`data/expected/source-candidates.ids`,
  one line per candidate with its `SRC-` id and admissibility), one disposition per
  candidate in a closed vocabulary, one `data/rights/` row per document class
  committed **before** the first read, one pre-registered extraction form per
  question with its accept/reject shape written down, the existing second-read
  protocol registered as a mechanism, and the six committed `no` page-reading
  verdicts of `docs/stic/reference-notes.md` as the must-fail corpus. The gate prints
  `sources-candidates=<n> admissible=<k>` from the ledger file; a row added after the
  freeze and a row deleted after the freeze each fail for their own stated reason;
  and a candidate submitted as `prints-rule` while its committed page reading says
  `no` is refused.

- [x] **VID-09**: The four rival display-path rules are either decided from a
  document the engine did not produce, or the document class is closed — and the
  tree is in exactly one of two named exits, decided by printed counts. **Exit A:**
  a `capture: hashed` tier 1–3 source prints the rule; the pre-committed retarget
  enumeration is an ancestor of one deciding commit whose file list equals it in both
  directions; the field's tag moves to the document's tier, both settings are pinned
  by one id each building the alternate parameter row explicitly, the parameter digest
  and every snapshot literal move in that commit, and at most one
  `source-expectation` claim cites the field. **Exit B:** nothing moves; C7, C81,
  C86, C96, C97 and C98 each gain an appended dated resolver line naming the closed
  list; the D10-VID-08 packet is named the only recorded resolver; `claims=29` and
  `provisional=28`. In either exit the field is never decided by fit, the six rival
  candidates stay separable, and a `prints-partial` is never upgraded to a rule
  without a second dated commit.

### Tooling and the owner route

- [ ] **TOOL-10** *(droppable, pre-authorized)*: A person can see and hear their own
  content's run through one documented, build-only, operator-local command. The limb
  writes at most two files, each named by the operator; it refuses an output whose
  physical parent is inside the work tree except under the ignored `refs/` (whatever
  the spelling), refuses an existing path without touching it, and refuses any
  extension but `.ppm` and `.wav`. It is never installed and never a release member
  (`pkg-install-files.ids` stays 11, with a selftest and a `release-assets` case that
  prove the absence); it links no runner code, so the runner's six derived-art
  refusals for owner content stay byte-identical and `git diff -- runner/` is empty
  across the phase; its output is a rights-bearing operator-local artifact with its
  own `data/rights/` row, never a golden, fixture, CI artifact or claim artifact; and
  a person's look or listen remains a handoff row, never evidence.

### Records and the close

- [ ] **EV-09**: The milestone closes on a state a stranger can check. The Ubuntu
  container gate has **actually run** on this tree, with its log copied before
  anything else runs and its summary token string equal to the macOS gate's — or a
  visible `not run` line with the docker probe's rc and a carried debt row, never a
  pass — and its `ivs-gate-linux` image, container and volume are removed. A
  clean-state limb can see the paths `git status` cannot: it counts named paths from
  an ids file, fails on a planted FIFO, passes on a cleaned tree, and the three named
  root special paths (`fifo.in`, `fifo.out`, `two.bin`) are gone or accepted as debt
  with the reason. The packet, the ledger and the six resolver rows are reconciled for
  the exit the tree is in; the sentences the milestone falsified are corrected inline
  and by appended amendment; the cost window is recomputed by arithmetic at the close
  and charged against the 21 hosted cpu-s allowance with one checkpoint word per
  phase; and the release decision is one recomputed line.

## v2 Requirements

Deferred. Tracked, not in this roadmap. Each becomes its own slice with its own
research and evidence.

### Tooling and integration

- **TOOL-03**: LibFuturo adapter, after a real consumer exists and fit is proven
  (owner gate D13).
- **TOOL-04 (remainder)**: A window, an audio device, physical controller mapping and
  the packaging story that makes a prebuilt host obtainable. The build-only host
  surface exists; a shipped binary is D-49, a separate owner decision. The owner-local
  present limb (TOOL-10) closes the "a person can see their own run" gap without
  shipping one.
- **TOOL-05**: Scheduled fuzzing and extended sanitizer jobs, once a failure class
  justifies them that no gate step catches.
- **TOOL-06**: Hardware-measured timing evidence for STIC windows, BUSRQ and the
  controller matrix (owner gate D10).
- **TOOL-11** *(new, the leading v0.6.0 candidate if VID-09 takes Exit B)*: **Every
  Unknown Measured** — a test-only variant record per parameter, an in-process sweep
  per device family, a measured dependents list that replaces W1's predicted retarget
  set, and a judge that fails when a field declared observable moves nothing. Mints
  nothing; its falsifier is a measured list that differs from the Phase 19
  predictions.

### Content formats

- **FMT-01** *(narrowed, deferred from v0.2.0)*: Bank-mode behaviour as profile data
  with a typed refusal for every mode the profile does not name. **Blocked by an owner
  rights reversal**: `data/rights/bank-modes.json` reads `refused`. Reversal: that row
  is cleared by the owner, then a re-derived registry baseline and a cleared cost
  reading.
- **FMT-02**: Intellicart / CC3 / JLP / LTO Flash formats and their persistence.
- **FMT-03**: Hash-keyed content database for configuration identity.
- **FMT-04** *(deferred from v0.2.0)*: The `.bin`/`.cfg` importer. Reversal: a
  permissively-described primary source or an independent `.cfg` description, plus a
  per-mode rights review with a source id per row. The flat-image route accepts an
  operator-stated address and refuses `.cfg` by name.

### Variant profiles

- **VAR-01**: Intellivision II profile (EXEC2 identity, extra decles at `$0400`,
  lockout behaviour).
- **VAR-02**: Sears Super Video Arcade profile (alias vs distinct profile decided by
  image comparison).
- **VAR-03**: Tandyvision One / GTE Sylvania aliases after dump comparison.
- **VAR-04**: PAL timing profile (every PAL value is currently unknown).

### Peripherals

- **PER-01**: ECS (second PSG, banked ROM, extra controllers, keyboard).
- **PER-02**: IntelliVoice (SP0256 speech, separate audio stream, user-supplied voice
  ROM).

## Out of Scope

Explicitly excluded from v0.5.0, with the reason. The reasons are load-bearing.

| Feature | Reason |
|---------|--------|
| A default chosen because it makes a frame appear | D-54: that is a probe result, not a decision. The whole milestone exists because a fitted default is worse than an unresolved one |
| A shipped host, window or prebuilt binary | D-49: the package stays static and eleven files. The present limb is build-only and its output is operator-local |
| Committing a page, a page image, a scan, a quotation, a trace, a frame or any content byte | D-24 and D-53: rights-bearing and operator-local. Facts and short paraphrases with a `SRC-` id and a pdf page are the only written form |
| Re-opening the closed source list after the freeze, or Exit B after it is recorded | The negative is final; a later finder appends a candidate and re-opens a field, never re-runs the search |
| A bank-mode, `.cfg` or container-v2 task | `data/rights/bank-modes.json` is `refused`; the first gate is an owner rights reversal |
| A discrepancy burn-down target | 110 rows and 101 open is a count; a count going down is not evidence. Exit B retires a source resolver, it does not close a row |
| Any new gate step, fault, golden or claim above the conditional one | 38 steps, 238 faults and 29 goldens stay; the allowance is 21 hosted cpu-s and the milestone prices 3.44 |
| A second profile, PAL, ECS, IntelliVoice, persistence or a content database | Each needs a rights review or an evidence source the project does not hold |
| "Intellivision" in a package, product or repository name | Third-party trademark |

## Traceability

Which phase covers which requirement. Filled at roadmap creation and verified
against the `.planning/ROADMAP.md` Phase Details on the same date: every requirement
appears in exactly one phase.

| Requirement | Phase | Status |
|-------------|-------|--------|
| ORACLE-01 | Phase 21 | Complete |
| VID-09 | Phase 22 | Complete |
| TOOL-10 | Phase 23 | Complete |
| EV-09 | Phase 24 | Complete |

**Coverage:**
- v0.5.0 requirements: 4 total
- Mapped to phases: 4
- Unmapped: 0

**Droppable, and what it costs the coverage:** Phase 23 (TOOL-10) may be dropped
without touching another requirement's status; it is recorded `Dropped` with its
reversal condition ("an operator wants to see their own run through project tooling")
and its rights row and page are not written. If VID-09 takes Exit B **and** TOOL-10 is
dropped, kill condition K2 fires: the records land and the milestone is re-scoped to
the variant matrix rather than released. VID-09's Exit B **is** `Complete` on its own
stated terms — a bounded, final negative is a result.

---
*Requirements defined: 2026-11-27*
*Last updated: 2026-11-27 at the v0.5.0 opening, from the frozen upstream set
(`.planning/milestones/v0.5.0-CONTEXT.md` and the five `v0.5.0-scoping-*.md` records).*
