# Sibling Emulator Lessons — the durable second brain

**Status:** reference, not evidence. Written 2026-12-09 from a read-only
four-agent survey of the owner's sibling emulator projects. Every item is a
lead or a pattern to evaluate against our own evidence rules; none is a
compatibility claim or a hardware fact. Citations are `project/path` relative
to the owner's projects directory.

**How to use:** scan the section that matches the decision in front of you;
prefer the item's mechanism over its prose. When one of these becomes a rule,
turn it into a gate or a test — a lesson that stays prose will recur.

---

## 1. Determinism and timing

1. **Model one ordered event per tick/clock, including whether a write commits
   before or after a sample.** Explicit ordering (sample → device tick → CPU
   commit) is what keeps two hosts from producing different frames from the
   same input; label the observation point as policy where the documents are
   silent. — `twentysixhundo/docs/hardware-timing.md`

2. **Tier timing claims instead of calling a core "cycle accurate."** T0
   ordering only, T1 per-instruction-class cost with a versioned table, T2
   hazards; the tier and table version belong to profile identity, and results
   from different fixture groups are never merged. — `tendies64/docs/adr/0003-cpu-timing-tiers.md`

3. **Make the scheduler a single free-running driver with catch-up invariants
   and one monotone hold seam.** Components catch up only at named sync points;
   `catch_up(a); catch_up(b)` equals `catch_up(b)` for `a <= b`; a hold is the
   only time-only primitive through which a device can delay the CPU. This is
   the cleanest known shape for STIC BUSRQ/BUSAK/SR stalls. — `superfriendo/docs/adr/0003-scheduler-and-stall-seam.md`

4. **Treat bus arbitration as owned intervals, not just priority.** Test
   requests arriving inside another owner's priced interval in both directions
   and at equal-ready ties; a scheduler repair can make new pending states
   reachable at public returns. — `lynxplosion/.planning/LESSONS.md`

5. **Gate determinism on the compiled object, not source tokens alone.** Compile
   each core file and inspect symbols/sections for clock, file, environment,
   entropy, thread, float and host-state intrinsics; use a source scan only for
   hints, and ban intrinsics that compile to instructions (cycle counters). —
   `tendies64/docs/adr/0006-determinism-lint-mechanism.md`

6. **Classify a host wall-clock kill as a harness error, never as guest
   `timeout`.** Order outcomes so `timeout` means only that the guest-time bound
   was reached; a wall-clock kill is `harness-error/wall-backstop`. A hung core
   must not satisfy a spin-forever negative control. — `tendies64/docs/adr/0005-outcome-and-wall-clock-classification.md`

7. **Add a no-floating-point build and prove it at the ABI level.** A `nofp`
   preset compiles the core with `-mgeneral-regs-only` and runs a labelled ABI
   lane, so integer-only is a mechanical fact rather than a convention. —
   `nesturbator/CMakeLists.txt:32-53`, `nesturbator/CMakePresets.json:46-50`

8. **Keep serialized size constant regardless of configuration, and make load
   transactional.** Include fixed-size tables so `retro_serialize_size` does not
   vary; validate total/component lengths, reserved zero bytes and CRC before
   replacing any live state. — `schwaystation/docs/libretro.md`

## 2. Core / host / API boundary

9. **Write the narrow C boundary as numbered, testable obligations with a
   traceability index mapping each to a header declaration, example, profile
   rule and executable assertion.** Claims become falsifiable and greppable
   instead of prose. — `libfuturo/docs/contract.md`

10. **Make the source API explicitly experimental: opaque handle, `struct_size`
    on every struct, caller-owned buffers, defined refusal postconditions, no
    stable-ABI promise.** Hosts can integrate before profiles and tests are
    qualified. — `libfuturo/include/libfuturo/libfuturo.h`, `libfuturo/docs/contract.md`

11. **Separate a synthetic conformance profile from real hardware profiles and
    state that it does not qualify hardware accuracy.** It lets API, ownership,
    deterministic outputs and negative controls mature before rights-bearing
    images exist. — `libfuturo/docs/synthetic-profile.md`

12. **Let each profile own its exact limits, timing units, input mask, status
    mapping and output formats; the shared contract points to profiles, never
    restates them.** A single shared "frame" or "limit" blurs the boundary the
    project must keep explicit. — `libfuturo/docs/contract.md`

13. **Enforce core/host separation mechanically, not by directory convention.**
    Link-graph separation plus a grep guard on `#include` for host services
    (SDL, filesystem, chrono); a bare target names no core; host slot logic is
    SDL-free so it tests without a window. — `gabbaboy/CMakeLists.txt:82-131`,
    `earthbound-recomp/scripts/check-layer-boundaries.sh`

14. **Allow exactly one borrowed output pointer and document its invalidation.**
    A single named exception is easy to keep correct and easy for hosts to
    reason about. — `genewhip/docs/core.md:66-75`

15. **Make guest time explicit and bounded, with a documented no-progress and
    overshoot contract.** Report consumed ticks, overshoot and reserve headroom
    for the longest device stall; refuse a whole advance that would exhaust the
    budget rather than partially publishing. — `genewhip/docs/core.md:124-173`,
    `gamebloke/docs/core-api-v1.md:98-118`

16. **Declare optional cores default-off and prove a default-off installed
    consumer needs no core artifacts or link dependency.** Optional capability
    must not leak into the base SDK. — `libfuturo/README.md`,
    `libfuturo/docs/development.md`

## 3. Video, audio, input, snapshots

17. **Keep raw video as pixels plus per-line palette and blank flags; do not
    convert to RGB in the core.** If the core hands only finished RGB, the host
    cannot distinguish a palette bug from a renderer bug. — `lynxplosion/docs/video-input.md`

18. **Separate "no new frame" from "blank frame" in the public contract.** Copy
    output only on FRAME, leave buffers untouched on other stops, zero frame
    metadata so a payload cannot imply a frame, and flag interrupted rows as
    partial instead of filling them silently. — `lynxplosion/docs/video-input.md`

19. **Generate audio at a fixed integer rate with a phase accumulator and
    integer tables; leave device output and host-rate conversion to the host.**
    Preserve synthesis history when discarding samples. — `muhtari/docs/hardware/audio.md`

20. **Label synthetic audio cadence as policy, not hardware timing.** A tick
    count that merely coincides with a real clock ratio is not derived from it;
    say which it is. — `virtuasaturn/docs/audio-profile.md`

21. **Assume libretro callbacks can arrive after load; judge readiness at the
    first `retro_run`, and map every `.info` claim to a behavior test.** A
    successful load proves content attachment only. — `superfriendo/AGENTS.md`,
    `schwaystation/docs/testing.md`

22. **Treat libretro input as frame-scoped and unable to express "control
    absent."** A neutral zero cannot distinguish missing from released; unknown
    callbacks should unplug rather than silently map. Intellivision's disc and
    keypad matrix needs explicit logical states. — `superfriendo/AGENTS.md`,
    `schwaystation/docs/libretro.md`

23. **Encode snapshots as fixed-width little-endian fields with no C padding,
    pointers or presentation buffers; validate the complete candidate before
    applying any live state.** Exact version/extent pairs, profile/board/image
    extent/content SHA must match; malformed records refuse without changing
    state. — `twentysixhundo/docs/snapshot-format-v4.md`

24. **Keep persistent media outside save states and warn that a restore can
    roll back durable progress.** Choose save-state rollback semantics before
    battery/EEPROM-like storage exists. — `schwaystation/docs/saves.md`,
    `muhtari/docs/embedding.md`

## 4. Testing and oracles

25. **Enforce an exact test inventory with a post-run check, not by trusting
    the test list.** Compare the JUnit report to a committed inventory and fail
    on missing, extra, skipped, cancelled or failed cases; exact names alone are
    not enough. — `gamebloke/docs/verify.md:115-134`,
    `gabbaboy/.planning/context/LESSONS.md:63-71`

26. **Keep one key list / one visitor that writer, validator, fixtures and drift
    guard all read.** A digest inventory that drifts between producer and
    checker silently stops checking. — `nesturbator/.planning/RETROSPECTIVE.md:70-72`

27. **Use semantic guest assertions as the oracle and hashes only as
    repeatability evidence.** A self-consistent hash proves nothing about
    hardware. — `gamebloke/docs/verification.md:81-85`

28. **Give every gate a negative control, and classify surviving mutants rather
    than hiding them.** A test that has never failed is only evidence once a
    mutant has failed it; keep a clean unmutated control, label equivalent
    mutants, and never count a build error or timeout as detection. —
    `gamecubicle/.planning/LESSONS.md:132-153`

29. **Set fuzz non-vacuity gates before choosing sizes.** Uniformly random
    words can die on the first refused form; use a deterministic prologue and a
    safe/risky split, then size the campaign. — `gamecubicle/.planning/LESSONS.md:532-540`

30. **Put cheap selection/preflight checks in front of long suites.** Validate
    the exact CTest manifest, fixture graph and control ordering in seconds
    before spending the long run. — `gamebloke/docs/verification.md:7-40`,
    `gamecubicle/.planning/LESSONS.md:512-522`

31. **Hand-derive and commit expected values before writing the guest checked
    against them, and preserve mismatches instead of tuning the oracle.** A
    retained visible mismatch is stronger than a quietly adjusted expectation.
    — `twentysixhundo/.planning/LESSONS.md`, `lynxplosion/docs/timer-video-revisit.md`

32. **Make golden digests sensitive and non-vacuous.** Exclude build identity
    from cross-compiler goldens; add controls that a seed, content, tick budget
    or one state bit must change the digest; replace constant poison for
    unlisted reads with an address-hashed value. — `lynxplosion/.planning/LESSONS.md`

33. **Prove every negative control bites exactly once, and make the test
    inventory fail closed in both directions.** Mutate a private source copy,
    require the clean binary to pass before and after, and fail if the mutant
    crashes, times out or trips any other assertion. — `lynxplosion/docs/audio-faults.md`

34. **Do not let evidence machinery become the product.** Use a small fast gate,
    staged expensive lanes, and a stable required-check name; measure the
    critical path before adding caches or concurrency. — `console-ecosystem/research/methodology/project-dna.md`

## 5. Rights and provenance

35. **Make binary files default-deny, not extension-deny.** Fail any file git
    treats as binary unless a fixture manifest names it with a digest; text-shaped
    decle tables, listings and hex dumps evade extension blocklists. —
    `nesturbator/scripts/hygiene.sh`, `superfriendo/checks/check-rights.sh`

36. **Scan history, commit messages and identities, not just the working tree.**
    Walk every reachable commit, scan message bodies (squash merges copy PR
    text), detect binary blobs, and reject non-noreply author/committer
    addresses. — `nesturbator/scripts/hygiene.sh --history`

37. **Force the C locale and `core.quotePath=false` when scanning.** Under a
    UTF-8 locale `grep -I` can treat Latin-1/invalid UTF-8 as binary, and git
    C-quotes non-ASCII filenames so the scanned name matches no file. —
    `nesturbator/scripts/hygiene.sh`

38. **Print the rule and path, never the matched text.** Report
    `hygiene: <code>: <path>:<line>` so a real or planted secret never reaches
    CI logs; add credential-shape detectors. — `gamebloke/scripts/hygiene.sh`

39. **Record source rights and binary rights separately, per distribution
    channel.** `source_rights` and `binary_rights` plus `distribution`
    (`commit`/`artifact`/`build-only`/`local-only`) express what one boolean
    cannot. — `tendies64/docs/policy/rights-and-fixtures.md`

40. **Never commit digests of forbidden material.** A `forbidden` manifest entry
    carries a reason and no digest, so the manifest never becomes a list of
    protected-file hashes. — `tendies64/docs/policy/rights-and-fixtures.md`

41. **Draw the operative line as "content vs facts."** ROM bytes, extracted
    assets and text are never committed; hashes, addresses, table layouts and
    recipes are persistable. — `earthbound-recomp/ASSET_POLICY.md`

42. **Put the never-commit list in exactly one canonical file and share marker
    literals between policy and scanner.** Duplicated lists drift; state
    detection gaps honestly. — `earthbound-recomp/ASSET_POLICY.md`,
    `earthbound-recomp/tools/forbidden-content-scan/README.md`

43. **Give the rights scanner a negative control that plants the forbidden
    shape.** Build a temp repo, plant one ROM-shaped blob, require exactly one
    named finding; a scanner without a planted-fault test is untested. —
    `superfriendo/checks/check-rights.sh --control`

44. **Couple the legal set to the decision records by digest.** Hash the ADRs
    into one committed digest; changing an ADR without re-reviewing the legal
    files fails the build with the recomputed digest to record. —
    `earthbound-recomp/scripts/check-legal-consistency.sh`

45. **Write and date provenance policy at the moment it becomes load-bearing.**
    An after-the-fact policy cannot certify earlier history; record AI
    involvement and treat suspiciously specific assistant output as tainted
    until independently derived. — `earthbound-recomp/PROVENANCE.md`

46. **Keep a per-upstream permitted/forbidden table with license as found and
    the verification date.** A grant from a fork author cannot license an
    unlicensed base. — `earthbound-recomp/CONTRIBUTING.md` ("Per-Upstream Usage Table")

47. **Bind content rights with a derived `(path, SHA-256)` allowlist and a
    fixture ledger, not path exemptions.** Reject anything added or changed
    later; detect firmware hidden as hex/base64. — `superfriendo/docs/rights-guard.md`

48. **Enforce the working name's absence from code and paths.** Scan defined
    globals, the public header, package paths and tracked files for the
    working-name token, allowing it only in named doc/planning locations. Our
    name is not trademark-cleared. — `superfriendo/checks/check-names.sh`

## 6. CI, release, packaging

49. **Make one canonical workflow preset the local gate, not a pile of
    scripts.** `cmake --workflow --preset ci` as configure+build+test+inventory,
    with `asan`/`hygiene` workflows of the same shape. — `nesturbator/CMakePresets.json:147-223`

50. **Prove installed-consumer packaging by relocating the prefix and compiling
    from a separate build context; add a deliberately wrong-prefix failure.** An
    `install(EXPORT)` that works in-tree proves nothing. — `gabbaboy/CMakePresets.json:7`,
    `gamecubicle/.planning/LESSONS.md:3-6`

51. **Keep normal and sanitizer artifacts visibly distinct and refuse to install
    instrumented builds.** Shorten long runs under sanitizers; sanitizer value
    is path coverage, not re-proving golden bytes. — `nesturbator/CMakePresets.json:32-45`,
    `gamecubicle/.planning/LESSONS.md:13-14`

52. **Make the embeddable library immune to the project's own strict warnings.**
    Warnings live in a per-target function; `-Werror` only through `ci`/`asan`
    presets, never hardcoded, so a consumer does not inherit fatal warnings. —
    `nesturbator/CMakeLists.txt:16-28`

53. **Classify changes fail-closed and treat only planning paths as light.**
    Default `heavy=true` on empty/malformed/unmatched input; allow only
    `.planning/*` to skip heavy jobs; keep one required aggregate check that
    runs even on skip. — `muhtari/scripts/classify-changes.sh`,
    `gamebloke/.github/workflows/ci.yml:95-110`

54. **Annotate every timeout with measured samples, n and the run URL, and mark
    it provisional.** Guessed timeouts cancel healthy jobs; the project rule is
    to measure before changing limits. — `muhtari/.github/workflows/ci.yml`,
    `nesturbator/.planning/RETROSPECTIVE.md:107-124`

55. **Do not add caches, matrices or concurrency changes without measurement,
    and record "no-change" explicitly.** A single sample cannot justify an
    optimization; refuse PR timing whose identity the API no longer returns. —
    `genewhip/docs/ci-baseline.md:27-38`

56. **Run a separate cross-platform hash-equality job.** Download per-platform
    hash artifacts and compare them; make determinism a CI gate, not a claim. —
    `nesturbator/.github/workflows/ci.yml:279-300`

57. **Bind a release to one tag, one source SHA, one merged PR and one
    rehearsal.** Verify the tag resolves to the release SHA, exactly one merged
    PR at that SHA, its exact-head required checks all pass, and a rehearsal run
    bound to the same source. — `gabbaboy/.github/workflows/release.yml`

58. **Attest, then prove the attestation rejects tampering, before publishing.**
    Require an exact archive set, `SHA256SUMS`, a draft, per-asset verification,
    a flipped-byte copy that must fail verification, then publish and re-verify.
    — `nesturbator/.github/workflows/release.yml`

59. **Build the installed-consumer proof into a PR preview job.** Wait for the
    exact-head required run, install to a stage prefix, smoke the extracted
    archive and external consumers, and upload metadata with source SHA, package
    SHA and a plain-language capability-limits string. — `gabbaboy/.github/workflows/preview.yml`

60. **Write the release note as "what is NOT proven."** Record exact source/run,
    then explicitly state unsigned, unnotarized, no attestation, physical
    display/audio/latency/compatibility unknown. A checksum proves byte
    consistency, not trusted origin. — `genewhip/docs/delivery.md`

61. **Machine-check compatibility claims as data, not prose.** Parse fenced
    claim blocks, cross-check them against evidence-suite identity, and reject
    reserved words outside a scoped hardware-derived statement. — `tendies64/scripts/check-claims.sh`

## 7. Process, documentation, second brain

62. **Turn recurring lessons into gates, not prose.** The same lesson recurring
    across milestones is the signal that a written rule without an enforcement
    step will not hold. — `scoria/.planning/RETROSPECTIVE.md`

63. **Keep a cross-project lessons ledger with cause/evidence/remedy/
    applicability/verification and a uniqueness check.** Duplicate lesson IDs go
    unnoticed until a test is added. — `gabbaboy/.planning/context/LESSONS.md:31-54`

64. **Keep a durable Markdown second brain with provenance/status labels; update
    the owning canonical page instead of appending; run a pre-clear preflight
    before context resets.** — `console-ecosystem/research/methodology/conversation-capture.md`

65. **Keep private research and public artifacts separate from day one, and
    make cross-project handoffs self-contained with copy sentinels.** A
    receiving session cannot follow private links. — `console-ecosystem/AGENTS.md`

66. **Do not store private content in extra git refs.** Use ignored
    `private/`/`local-*/` directories with allowlist exceptions for named
    fixtures; the only history-heavy operation is a pre-push scan of unpublished
    commits. — `nesturbator/.githooks/pre-push`

67. **Forbid tracked ADRs from linking the untracked private planning tree,
    images/audio, or evidence-tier markers.** A public repo cannot depend on
    private notes; make it a hygiene gate. — `earthbound-recomp/scripts/check-adr-hygiene.sh`

## 8. Recorded footguns (cheap to prevent, expensive to debug)

68. **`! cmp` under `errexit` does not fail, and `set -e` is disabled inside a
    function called under `if !`.** Run the check bare or capture the status
    explicitly. — `lynxplosion/.planning/LESSONS.md`

69. **CTest `WILL_FAIL` passes on any failure**, and `--no-tests=error` does not
    prove each named test ran. Require exact exit code plus output regex. —
    `schwaystation/.planning/LESSONS.md`, `muhatari/docs/testing.md`

70. **A fixed temp-directory name invites a planted-symlink redirect.** Use
    `mktemp -d` and clean on EXIT and on signals; a signal trap that returns can
    let the script report clean after the temp dir is gone. — `gamebloke/scripts/hygiene.sh`

71. **Git line-ending conversion silently breaks fixture digests cross-host.**
    Add narrow `.gitattributes` LF/-text rules and fail closed with expected and
    observed hashes. — `gabbaboy/.planning/context/LESSONS.md:234-237`

72. **Byte comparisons must exclude C struct padding**, and generated text in
    cross-platform hashed fixtures needs `file(CONFIGURE ... NEWLINE_STYLE UNIX)`.
    — `dreamblast/docs/verification.md`, `schwaystation/.planning/LESSONS.md`

73. **File-scope `const` function-pointer tables land in `.data.rel.ro` under
    PIC; dispatch with a `switch` when that matters.** — `muhtari/.planning/LESSONS.md`

74. **New targets must join sanitizer compile/link lists and exact-set
    inventories in the same commit**, or the canonical lane is red by
    construction. — `gamecubicle/.planning/LESSONS.md:232-245`

75. **A "green" orchestration gate that silently runs `true` is not evidence.**
    Pin the real canonical command and verify it executes. —
    `gabbaboy/.planning/context/LESSONS.md:270-274`

76. **Verification fingerprints go stale when late phases touch shared files.**
    Budget a refresh or a documented override; read boundary facts from an
    immutable boundary commit, never live HEAD. — `gabbaboy/.planning/RETROSPECTIVE.md:26,66-82`

77. **A build error, timeout or syntax-mutated probe is never a detection.**
    Re-run the unmutated control and label the failure correctly. —
    `gamecubicle/.planning/LESSONS.md:108-110`

78. **Never keep the only copy of a review-bound package in `/tmp`.** —
    `gabbaboy/AGENTS.md`

## 9. Adoption plan

**Adopt now (cheap, directly serves v0.19/v0.20):**
- Exact test inventories already exist; add the post-run JUnit/inventory
  cross-check that fails on missing, extra, skipped or failed (item 25).
- Add a determinism object-level lint (symbols/sections) alongside the source
  scan, and a no-FP ABI lane (items 5, 7).
- Add the binary default-deny + history/identity rights scan, with a planted
  negative control and rule/path-only output (items 35–38, 43).
- Add the installed-consumer relocation + wrong-prefix control to the PR lane
  when packaging becomes active (items 50, 59).
- Add the claim-wording gate for README/docs/CHANGELOG (item 61).
- Add the "no new frame vs blank frame" distinction to the libretro/video
  contract review (item 18).

**Adopt next (when the relevant surface exists):**
- Timing tiers in the profile (item 2), owned bus intervals (item 4), the
  single hold seam for STIC stalls (item 3).
- Snapshot validate-before-apply and fixed serialized size (items 8, 23).
- Release tag→SHA→PR→rehearsal binding and tamper-proof attestation (items 57–58).
- Cross-platform hash-equality CI job (item 56).
- Legal-set/ADR digest coupling (item 44) and per-channel rights records (item 39).

**Reject or defer:**
- Extra git refs for private content (item 66) — use ignored directories.
- Generic secret scanning as a required gate — keep the in-repo regex required,
  a scheduled gitleaks advisory (owner pattern).
- Any "cycle accurate" label without a timing tier and evidence (item 2).

## 10. 2026-12-09 owner-supplied cross-project review — verified against this repo

**Provenance:** dated owner-supplied input, distilled from a read-only review of
about 20 sibling emulator projects. On 2026-12-09 five read-only lenses checked
its claims against this repository's code, history and records. Verdicts below
are about *this* project; they are not hardware facts or compatibility claims.

### 10.1 Already satisfied

- **The claim limit is written down.** `docs/evidence-tiers.md:45,97` define
  `independent-implementation-comparison` and state that agreement between two
  parts of this project is not independent evidence; `docs/diagnostics.md:142`
  says the witness author also wrote the literals, rules and core, so a shared
  misreading is possible.
- **The witness was frozen before the run.** `docs/video/diag-gram-1-derivation.md:129`
  is hand-derived from card rules and the GI CP-1600 tables; commit order is
  freeze `a06c9559` → guest `6622f518` → scenario `f13ab2ad`.
- **Negative controls prove a cause.** `data/expected/diag-mutations-gram.ids:37-40`
  names four mutants and the expected first-failure value (`got …`), not just a
  nonzero exit.
- **The owner-local lane already exists.** `docs/owner-images.md` plus
  `tools/owner-run.sh` and the ignored `refs/` tree: never committed, cached,
  uploaded or loaded by CI.
- **libfuturo is correctly deferred.** D-79 (`PROJECT.md:820`) and
  `docs/time-base.md:99` are live; no adapter source exists.
- **No attempt quotas, no single-use harness rules, and no current phase over
  15 plans** (Phase 61 had 4).

### 10.2 Adopted

1. **A visible result is part of done (D-110).** The decisive measurement: all
   Phase 61 gates were green, but the core installed in RetroArch was
   `abd14afe…` from 14:01, while the post-fix release module `6dfad34d…` had
   existed since 21:24 and was never installed. The post-fix core was installed
   on 2026-12-09 and the owner re-run became the milestone's visible checkpoint.
2. **Name and time-box the owner-local lane.** `docs/owner-images.md` now labels
   it `evidence: none` and bounds it to a short run *before* witness authoring,
   not after a defect has already cost milestones.
3. **Measure process cost at close; do not import hard caps.** Measured
   2026-12-09: 1,029 of 1,455 commits in 30 days touch `.planning`/docs (70.7%);
   `STATE.md` is 1,488 lines; `tools/check` is 26,316 lines against `core/src`
   11,202 (2.35:1); the real-host harness is 5,490 lines. The imported "10% of
   source" and "300 lines" caps were rejected: here they would delete the
   claim, rights and determinism machinery the Core Value depends on. Adopted
   instead: report these figures at each milestone close, archive old STATE
   history, keep current-phase plans small, and never spawn a prerequisite plan
   for bookkeeping.
4. **Check shared constants (for Phase 62 planning).** Frame length `59736u` is
   duplicated at `tests/video/video_cases.h:193`, `tests/state/state_util.h:208`
   and `tests/host/ivs_host_harness.c:70` against `core/src/machine/machine.c:374`;
   opcode words at `tests/stic/stic_cases.h:134-139` mirror
   `core/src/cpu/cp1610_decode.c:46,93,106,108`; GRAM base `0x3800u` appears at
   `tests/video/video_cases.h:157` and `video_mob.c:169,923` while the mapping
   comes from the profile. One test should derive these from the profile/core,
   or record why a literal is deliberate.
5. **Record the external-oracle gap; do not fake one.** None of the 29 claims
   uses `public-vector`, `measured-hardware` or
   `independent-implementation-comparison`. The hand-derived witness is the
   strongest form available under current rights; a permitted public vector with
   a hardware-verified verdict remains the named next step. Never encode our own
   behavior as the oracle.
6. **Hygiene is part of the close.** On 2026-12-09: 24 unpushed commits were
   pushed, PR #91 merged, 19 merged local branches deleted, local `main` synced.
   Kept: one worktree, no stashes, the 876 MB `build/` the gate needs. Four
   unmerged branches remain for an owner decision (`backup-61-pre-rewrite`,
   two de-scoped phase branches, `gsd/release-v0.7.2`).
7. **A libfuturo adapter is the next integration step, not proof of play.**
   API 0.7.1 (`core/include/ivs/ivs.h:23-27`) already exposes run-one-frame,
   controller words, INDEX8 video, PSG levels and snapshots. A frame-granular
   host still needs RGB24/GRAY8 and S16 conversion outside the core. Prototype a
   thin adapter on a public fixture after the owner build; report contract gaps
   as extension requests; a shared-contract change stays D13 owner-only.

### 10.3 Stale or wrong for this machine

- "Plans 02-04 and Phase 62 are not done" — stale as of 2026-12-09: Phase 61 is
  complete (4/4, verifier 17/17) and merged as PR #91.
- "STATE.md 1,476 lines; `total_phases: 2`" — length is now 1,488; the counter
  was wrong and is corrected to 4 phases, 2 complete.
- "1,521 commits / 94.6k lines" — measured 1,455 commits in 30 days; line counts
  depend on scope (core/src 11,202; tests 82,848; tools 38,617). Treat as
  approximate.
- **Performance target** — OQ11/PRF-01 deliberately set none until a consumer
  states a frame-rate need, and the owner's report is glitches, not slowness.
  Do not import a target without that evidence; measure the real-time factor
  during the owner build instead.

---

*Last updated: 2026-12-09. Source surveys: four read-only agents over
gabbaboy, nesturbator, genewhip, gamebloke, gamecubicle, lynxplosion,
jaggywar, virtuasaturn, tendies64, twentysixhundo, dreamblast, superfriendo,
muhtari, schwaystation, libfuturo, chip8go, scoria, earthbound-recomp,
recomp-game, console-ecosystem. No sibling files were edited.*
