# Guardrails for milestone v0.5.0

**Status:** current, frozen 2026-11-27 by the milestone ritual
(`.planning/ops/MILESTONE-RITUAL.md` step 4). Supersedes
`.planning/ops/GUARDRAILS-v0.4.md`, which stays byte-identical except for one
appended supersession line; its rows **W1 to W10 carry forward and bind where cited
by number**, with W1's last two clauses superseded **for the display-path fields
only** by W1′ below (D-60). The reasoning is in
`.planning/research/v0.5.0-scoping-5-guardrails-autonomy.md`.

Cite rows as `GUARDRAILS-v0.5 W<n>` (retarget) and `GUARDRAILS-v0.5 §<n>` (rules).

## 1. The retarget table

What must move **in the same commit** as what. A commit that changes the left column
and not the right one is a stop, not a re-bless.

### 1.1 W1′ — a display-path field decided by a document (supersedes W1's last two clauses)

| | |
|---|---|
| **Causing change** | a display-path field decided from a document the engine did not produce (VID-09 Exit A) |
| **Must move with it** | the profile field with its tag at the document's tier and its cite; `data/expected/profile-fields.ids`; the parameter digest in `data/expected/ivsn-literals.ids` and **every** snapshot literal in that file; a memmap literal if a map row moves; the moved ids in the `stic` test and fault inventories; the C-row `evidence` line in `data/discrepancies.json` (and `discrepancies.ids` iff a C id is minted); the two pin-both-settings ids; a `PROJECT.md` decision row; an appended note in `docs/stic/reference-notes.md`; the claims table in `CHANGELOG.md` and `data/expected/claims.ids` if a claim is minted; the pre-committed enumeration (W13) |

**W1′.1** The tag moves **only** on a `capture: hashed` source with a `sha256`, a
committed paraphrase carrying a `SRC-` id and a pdf page, and a blind second read
that agrees. An unobtainable or `reference-only` source may not carry a tag.

**W1′.2** At most **one** `source-expectation` claim cites the moved field, and its
`depends_on` names only that field. Its standing is computed by D-50: `established`
only if every dependency is `tier1-primary-doc`; `provisional` otherwise.

**W1′.3** A tag move changes **no value**: no digest, no snapshot literal and no
golden moves on a tag-only decision. If a value moves, that is a value decision and
W1's full chain applies with its own enumeration.

**W1′.4** `GUARDRAILS-v0.4` W1's sentence "the field stays `unknown-default-chosen`;
zero claims move" does **not** apply to a field decided under this row. It still
applies to every field decided by a project observation (Phase 19's Exit B), which is
why the two are separate rows.

### 1.2 W1–W10 carry forward verbatim

| # | Carries forward | Triggered in v0.5.0? |
|---|---|---|
| **W1** | a display-path rule decided by an observation: the profile field with tag and cite, `profile-fields.ids`, the parameter digest and every snapshot literal, a memmap literal if a row moves, the moved `stic` test and fault ids, the C-row `evidence`, the pin-both-settings ids, a `PROJECT.md` row, an appended `reference-notes` note; the field stays `unknown-default-chosen`; zero claims move | **Only its file chain**, via W1′. No observation decides a value this milestone |
| **W2** | a test id, control or registry row: the pending line deleted, the ten toy registries extended, the orphan site failing. Zero new faults, zero new goldens | **Yes, every phase** |
| **W3** | a trace or disassembly artifact: rights row, `rights.ids`, `RIGHTS.md`, `binary-ext.txt` with token **and** scope, `.gitignore`, the `files` id, one `files-unlisted-*` control, the page. Never tracked, never a golden/fixture/CI/claim artifact | **Template for W17** |
| **W4** | `tools/inspect/*`: the `c-build` module line, the sources-list writer, the toy source lists and unlisted-source control, the packaging "not installed" line, `pkg-install-files.ids` unchanged at 11 plus one selftest, one `release-assets` case | **Template for W17**; Phase 23 pays exactly this set |
| **W5** | a page frozen before any code; ancestry via `git merge-base --is-ancestor`; prose that differs becomes a recorded deviation | **Yes — and the shape of W13** |
| **W6** | a handoff row: `handoffs.ids`, a `docs/handoffs.md` section, the procedure anchor, never an exit criterion, no claim cites it | **Yes.** `D10-VID-08` stays the only recorded resolver on Exit B; **no new row is added** (`handoffs` stays 9) |
| **W7** | a requirement: `REQUIREMENTS.md`, the `PROJECT.md` current milestone, `STATE.md`, the `ROADMAP.md` near horizon, archived at the close | **Yes** |
| **W8** | a count gate: the plan names **the file it counts and the plan's own start commit sha in one sentence**; mechanism is a `mutant` row over an existing selftest plus lesson 32 | **Yes — this milestone's count gates are its risk surface** |
| **W9** | a refusal token or a format sentence: `flat-refusals.ids` append-only, a `docs/formats/ivsc-v1.md` section, the one id guarding the flatwrap-to-shim join, a changed token re-opens every case citing it | **Yes — the shape of the new refusal vocabularies** |
| **W10** | version, changelog or release text: `pkg-install-files.ids`, `docs/packaging.md`, `RELEASE-OPS.md`, `release-assets` | **Yes.** A minted claim on Exit A moves the release-notes claims table; Phase 23 taken moves the release line to (i.4) |

### 1.3 W11 — the closed source ledger

| | |
|---|---|
| **Causing change** | a candidate added to, a disposition written into, or a resolver retired from the closed source ledger (Phase 21) |
| **Must move with it** | `data/expected/source-candidates.ids` (closed at the form commit, one line per candidate); the ledger record; `data/expected/source-ledger-freeze.ids` (path + sha256); the `data/sources.json` row with `authority_tier`, `accessed`, `capture`, `sha256`, `pages`, `rights`, `local_path` under `refs/`; `data/expected/sources.ids` (**add-only**); one appended section in `docs/stic/reference-notes.md`; one `important-gates.ids` row for the ledger's count-and-append-only check; the W12 rights row; and, on a retirement, the appended pointer in `data/discrepancies.json` plus `discrepancies.ids` |

**W11.1** The candidate list is **closed at the freeze commit** and its size is a
count gate naming the file and the plan's own start commit sha (W8, D-56).

**W11.2** Append-only in both directions: a row added after the freeze and a row
deleted after the freeze are both failures, each with a committed stand-in. A
disposition change is a new appended row, never an edit (lesson 21).

**W11.3** A disposition is one of a closed vocabulary — `not-held`, `held-unread`,
`read-partial`, `read-decides`, `refused-tier`, `refused-project-own`,
`refused-rights` — and `read-partial` is **never** upgraded without a second dated
commit. A wiki page, an emulator tree or another implementation submitted as deciding
is `refused-tier` by the tag rules, not by preference.

**W11.4** The ledger's refusal vocabulary is a W9 surface: append-only, and a changed
token re-opens every case citing it.

### 1.4 W12 — rights before bytes, extended to documents

| | |
|---|---|
| **Causing change** | **any read of any page of any candidate source**, and any disposition that names one |
| **Must move in the same commit as the read** | `data/rights/<slug>.json` with `disposition`, a `SRC-` id or `null`, a "what was taken" cell and the spellings it must never appear as; `data/expected/rights.ids`; the `docs/RIGHTS.md` row; a `rights-pinned.ids` pair only if a refused spelling must legitimately appear in a named file (a stale pin is a failure); and the W11 ledger row naming the read date and the pdf page |

**W12.1** The rights row lands **before the first page is opened**, and its `taken`
cell says what the read will produce before it produces it. `cleared` means the
document's facts may be named and requires a `SRC-` id; `owner-local-only` means it
may be read from a local copy under `refs/` and nothing from it may be named;
`refused` means it is not read at all.

**W12.2** A read may produce a **verdict line and a short paraphrase** with a `SRC-`
id and a pdf page (D-24's shape). Never: page text, a page image, a scan, a figure
reproduction, a long quotation, or an absolute local path. **No quotation at all this
milestone.** The page lives only in the ignored `refs/` cache.

**W12.3** The read is bounded and named: one closed list, one disposition per
candidate, one pass, ending at the freeze. Re-opening the list is a next milestone's
row.

**W12.4** `rights-pinned.ids` stays at **4 pairs** unless a page that must spell a
rights token becomes a priced pin; a fifth pair is a decision with its own row.

### 1.5 W13 — enumeration before the read

| | |
|---|---|
| **Causing change** | an Exit A deciding commit (Phase 22), and any commit that retargets a display-path field |
| **Must move with it** | the **retarget enumeration** — the complete file list the deciding commit will contain — written into the phase record and committed **before** the deciding commit, proved an ancestor by `git merge-base --is-ancestor`; the deciding commit's own file list **equal to the enumeration in both directions**; and the W1′ chain, W11 row, W12 rights row, W14 claim row and W10 release text, each enumerated by path |

**W13.1** Both directions are stops. A file in the commit the enumeration does not
name is a stop; a file in the enumeration the commit does not carry is a stop,
recorded as an appended deviation with its own commit — never silently shrunk, and
never replaced by "an equivalent form run by hand".

**W13.2** The enumeration exists **before the read**: a retarget list written after
the document is read can be fitted to it, and a fitted retarget is D-54's failure mode
wearing a source's clothes.

**W13.3** The enumeration names the **two possible exits' file sets** while the phase
can still take either, and the record says which exit the tree is in. A plan that
writes one file set for both exits is the G-01 shape.

### 1.6 W14 — the claims-conditional invariant

| | |
|---|---|
| **Causing change** | any minting of a claim, and any phase record that prints `claims` or `provisional` |
| **Must move with it** | `data/claims.json` (a row with `tier: source-expectation`, a dependency on the moved field); `data/expected/claims.ids`; `data/expected/claims-exit.ids`; the release-notes claim table and `CHANGELOG.md` (W10); and the phase record's exit statement |

**W14.1** The frozen wording for this milestone is:

```
claims ∈ {29,30}  provisional ∈ {28,29}   # 29/28 on Exit B; 30/29 only on Exit A
```

A record that prints `claims=29 provisional=28` as an **unconditional** invariant is
the G-01 defect: it makes this milestone's own success a gate failure. v0.4.0's "this
milestone mints no claim at all" does **not** carry forward as written; it carries
forward as *Exit B mints no claim, and Exit A mints at most one*.

**W14.2** Every phase record states which exit the tree is in, in one of two literal
forms: `exit B — the list is closed, nothing was decided` or
`exit A — <deciding commit sha> decided <field> from <SRC-id>`. No third form, no
blank.

**W14.3** The plan predicts **both possible token strings** before execution and says
which exit produces which. A plan that predicts one string for both exits is rejected
at plan review.

**W14.4** The ceiling is a mechanism, not a sentence: nothing reaches
`measured-hardware`; `CL-0002` stays the only `established` claim and D-50's check is
what permits it; the one new claim, if any, rests on a document the engine did not
produce — the first time the project can mint a display-path claim on something other
than its own agreement.

### 1.7 W15 — the special-path clean-state limb

| | |
|---|---|
| **Causing change** | the clean-state check, `tools/hygiene.sh --tree`, or **any recursive reader over the repository root** |
| **Must move with it** | the three named root special paths removed (`fifo.in`, `fifo.out`, `two.bin`); the limb that names paths from an ids file; a bounded-read guard; a committed stand-in that plants a FIFO and shows the limb fail; and the close record's §2 |

**W15.1** The defect is measured, not supposed: `git status --porcelain`,
`git ls-files --others` and `git check-ignore` all report nothing for `fifo.in` and
`fifo.out`, `two.bin` is hidden by `*.bin`, and a recursive reader over the root
blocks forever (`grep -r` on a named pipe returns 124). The v0.4.0 close's three
limbs are blind to all three.

**W15.2** The limb lists the repository root's entries and refuses any entry that is
neither a regular file nor a directory (FIFO, socket, device node, dangling symlink),
printing the name. It reads with a **bounded** primitive (`find -type f`/`-type p`,
`git ls-files`), never a recursive content reader: a blocking FIFO without a bounded
wait is not a check, it is a hang (lesson 10).

**W15.3** The stand-in is mandatory: a FIFO created at a scratch path, the limb shown
refusing it by name, and the FIFO removed.

**W15.4** `*.bin` stays in `.gitignore` — it is a rights refusal surface, and removing
it to make `two.bin` visible would delete a refusal (D-46's reason). The limb sees
what `git status` cannot; it does not weaken the ignore.

### 1.8 W16 — the container gate as a phase exit

| | |
|---|---|
| **Causing change** | any phase exit or plan verify block that claims `tools/gate-linux.sh` passed |
| **Must move with it** | the docker-answers probe at the phase's start commit; the run; `build/gate-linux.log` copied **before anything else runs**; the `ivs-gate-linux` image, container and volume removed; and, when docker does not answer, a visible `not run` line with the reason |

**W16.1** Docker answers on this host (`docker info` rc 0), so v0.5.0 restores the
limb v0.4.0 could not run. It runs at every phase boundary as a verify-block step and
its **copied log is Phase 24's exit**. The reason is on the record: v0.4.0's hosted
run caught three `-Werror=format-truncation` errors in `tools/inspect/inspect.c` that
AppleClang accepts and GCC does not.

**W16.2** The verify line is exactly `sh tools/gate-linux.sh >/dev/null 2>&1 ; grep -q
'^gate: PASS' build/gate-linux.log` (lesson 6). One container gate at a time; copy
the log first (lesson 18).

**W16.3** Cleanup is part of the exit (`AUTONOMY.md` §4): image, container and volume
named `ivs-gate-linux` and removed when the run ends, including a failed or
interrupted run.

**W16.4** If docker stops answering, the line is `not run: <reason>` in the SUMMARY
and the close record — **never a pass** (lesson 24). A milestone that records
`not run` for all four phases has an accepted debt row, not a green limb.

### 1.9 W17 — the present limb (Phase 23)

| | |
|---|---|
| **Causing change** | any code that writes frames or audio for an operator-local run, and any change to the owner-content output refusals |
| **Must move with it** | `data/rights/presented-owner-art.json` (`owner-local-only`, `source: null`, `taken: "nothing"`, tokens `presented-art`/`presented-frame`); `rights.ids`; `docs/RIGHTS.md`; `docs/presenting.md` (frozen before code); the `docs/runner.md` sentence change; the test id asserting the new refusal boundary beside its positive; the `pkg-install` selftest that the limb is absent from the prefix with `pkg-install-files.ids` **unchanged at 11**; one `release-assets` case; and a new `PROJECT.md` decision row (D-62) that records the Phase 7 `D-31` refusal as unchanged |

**W17.1** `wav`, `ppm` and `vraw` are **already** in `binary-ext.txt` and
`.gitignore`. This row does not re-add them: a second listing of one extension is the
second registration plan 13-04 refused. What the limb adds is a rights row, a page, a
refusal boundary with a positive, and a build-only proof.

**W17.2** The boundary is D-53's shape: output inside the work tree refused **by
name** except under ignored `refs/`, an existing file refused, and nothing the limb
writes is ever tracked, a golden, a fixture, a CI artifact or a claim artifact.

**W17.3** The Phase 7 `D-31` refusal ("derived art of rights-bearing content") is
**not amended by editing it** (lesson 21). The new `PROJECT.md` row cites it as *the
Phase 7 D-31 / T-07-29 refusal*, states that the runner's six refusals stay
byte-identical, and writes its reversal evidence (an owner decision).

**W17.4** **Phase 23 is pre-authorized droppable.** If the limb cannot be built
without linking `ivs_runner_lib`, it is dropped, not shipped; relaxing the library
guard is a rights regression, not a trade. The close record says it was dropped and
that the see/hear stage stays closed by policy.

### 1.10 The atomic commit shapes (what may not be split)

| Shape | Commit contents | Phase |
|---|---|---|
| **A1 the ledger freeze** | `source-candidates.ids` at its closed size + the ledger + `sources.json` rows + `sources.ids` + the `important-gates` row + the count/append-only stand-in + the appended `reference-notes` section + the `PROJECT.md` decision row | 21 |
| **A2 the read** | one `data/rights/<slug>.json` + `rights.ids` + `RIGHTS.md` + the ledger row naming the read date and page + the verdict line + its short paraphrase. **The rights row is an ancestor of the read, not a sibling of it** | 21/22 |
| **A3 the deciding commit (Exit A)** | the W13 enumeration is an **ancestor**; the commit carries the whole W1′ chain + the W11 disposition + the W12 rights row + the W14 claim row + the W10 release text, file list equal to the enumeration in both directions | 22 |
| **A4 the negative exit (Exit B)** | only the closed dispositions, the six appended resolver pointers, the appended `reference-notes` note and the phase record's exit statement. **`claims=29`, `provisional=28`, `profile-fields.ids`, the parameter digest and every snapshot literal unmoved** | 22 |
| **A5 the present limb** | the W17 set in one commit | 23 |
| **A6 route, witness, clean state** | the container evidence (W16), the special-path limb with its stand-in and the three paths removed (W15), the packet and ledger updates (W6), the recomputed release line (W10) | 24 |

## 2. Milestone-level rules

### 2.1 Invariants (a phase that moves one is a stop)

- **I1 — no new gate step, fault or golden.** `steps=38`, `faults=238`, `goldens=29`.
- **I2 — `prefix-files=11`**, with the build-only limbs proved absent from the prefix.
- **I3 — cost is `cpu_s`, priced locally and monitored hosted** (D-55, D-58). `r`
  stays retired.
- **I4 — no phase is priced before the opening recomputation.** Phase 21's first
  deliverable is the window recomputed at its own start commit, printed before its
  first pricing sentence, with exactly one checkpoint word.
- **I5 — the checkpoint rule** at every boundary and at the close: recompute the
  last-five medians from `.planning/ci-runs.tsv`, charge the priced addition, write
  one line, reprice a >25 percent overrun before the next plan.
- **I6 — rights before bytes, now including documents** (W12).
- **I7 — every new check ships three things in one commit:** a must-fail mechanism
  registered under its requirement, a liveness guard, and a committed scratch stand-in
  showing the **guard** fail. No case asserts only `exit 0`.
- **I8 — nothing is dropped to save time:** not a control, fault, judge, oracle,
  golden or pinned-default test. No cache, `continue-on-error`, matrix or path filter.
- **I9 — archives are append-only.** A correction to a frozen oracle, an archived
  record or a v0.4.0 row is an appended note with its own commit.
- **I10 — the count-gate contract** (D-56, lesson 32): every count names its file;
  every baseline names the plan's own start commit sha; no outcome by a pipeline tail.
  **This milestone's count gates are its principal risk.**
- **I11 — `rights-pinned=4/4` and `handoffs=9`** are invariants for this milestone.

### 2.2 Conditional (a plan must name its branch before it starts)

- **C1 — the exit is conditional and named.** Phase 22 takes Exit A or Exit B and
  every record says which. Both are success. Exit B is not a fallback and Exit A is
  not a target.
- **C2 — Phase 23 is droppable, pre-authorized.** Dropping it costs no requirement
  coverage and leaves the see/hear stage closed by policy; the close records it.
- **C3 — the container gate is conditional on docker answering**, measured at each
  phase's start commit, not assumed from the last one.
- **C4 — the acquisition entry gate is conditional on `admissible ≥ 1`**, and the
  count is the reason either way.

### 2.3 Refused (a plan proposing one is rejected at review)

- **R1 — a default decided by fit.** The display default moves only by
  discrimination or an independent oracle, never because a frame appeared (D-54).
- **R2 — a claim above `provisional`**, and no claim at all on Exit B. Nothing
  reaches `measured-hardware`.
- **R3 — any byte, digest, frame, audio artifact, page image or page text of
  third-party or owner content in any tracked path** — including a phase record, a
  SUMMARY, a commit message or a control fixture.
- **R4 — a bank-mode, `.cfg` or container-v2 task.** `data/rights/bank-modes.json`
  reads `refused`; an owner rights reversal is now a precondition of the roadmap row.
- **R5 — a new refusal token without its W9 surface**, and a token edited rather than
  appended.
- **R6 — a shipped host** (D-49 reversal), a persistence story (OQ8), or a second
  frontend (D13).
- **R7 — re-opening the closed source list** after the freeze, or Exit B after it is
  recorded.
- **R8 — re-asking the owner anything `INDEX.md`, `AUTONOMY.md`, `MILESTONE-RITUAL.md`
  or this file already answers.**

## 3. Tier ceilings (written before the work, not after)

| Phase | Ceiling |
|---|---|
| 21 | **No claim.** A ledger row and a rights row are not evidence |
| 22 | **Exit B: no claim.** **Exit A: at most one claim**, `source-expectation`, standing computed by D-50 from the dependency tier, `claims=30`. The field's tag moves (W1′). Nothing reaches `measured-hardware` |
| 23 | **No claim.** Build-only, operator-local output; a person's look is a handoff row |
| 24 | **No claim.** The packet is a handoff row and the dispositions are records |

`CL-0002` stays the only `established` claim unless Exit A's source is
`tier1-primary-doc`, in which case D-50 may permit a second.

## 4. Definition of done (copy into every plan's verify block)

```
# 1. Both shells, sequentially, compared — never concurrently (lesson 33)
sh  tools/gate.sh >/tmp/g.out 2>&1 ; dash tools/gate.sh >/tmp/d.out 2>&1
tail -1 /tmp/g.out ; tail -1 /tmp/d.out    # both equal the plan's predicted token string, byte for byte

# 2. The container gate (W16, lessons 6, 18, 24)
docker info >/dev/null 2>&1 ; echo "docker rc=$?"
sh  tools/gate-linux.sh >/dev/null 2>&1 ; grep -q '^gate: PASS' build/gate-linux.log
cp  build/gate-linux.log /tmp/gate-linux.<plan>.log   # BEFORE anything else runs
docker ps -a --filter name=ivs-gate-linux ; docker images --filter reference='ivs-*'
#   both empty after the run; if docker does not answer, write `not run: <reason>`, never a pass

# 3. Hygiene and the special-path limb (W15)
sh  tools/hygiene.sh --tree                 # silent
test ! -e fifo.in ; test ! -e fifo.out ; test ! -e two.bin
find . -maxdepth 1 -mindepth 1 ! -type f ! -type d -print   # empty

# 4. Rights and the tree
git ls-files | grep -E '\.(ivsc|bin|rom|so|dylib|cfg|ivsn|ivst|wav|ppm|vraw)$'   # empty
git status --porcelain                      # empty, except orchestrator state the executor must not stage
git log --oneline -1                        # the counts moved in THIS commit

# 5. The invariants, each from its own named file (I1, I2, W8)
ls tools/check/steps/*.sh | wc -l                                        # 38
cat data/expected/faults/*.ids | grep -v '^#' | awk 'NF' | wc -l         # 238
ls data/golden/ | wc -l                                                  # 29
grep -v '^#' data/expected/pkg-install-files.ids | awk 'NF' | wc -l      # 11

# 6. The exit and the claims pair (W14) — one of two literal forms, never blank
#    exit B — the list is closed, nothing was decided            -> claims=29 provisional=28
#    exit A — <deciding commit sha> decided <field> from <SRC-id> -> claims=30 provisional=29
```

- The predicted `tests-expected` and `controls` delta is stated before execution,
  and so are **both** possible token strings with the exit that produces each.
- Every new mechanism is shown failing on its committed stand-in, and the **liveness
  guard** — not the comparison — is shown doing the work (lesson 20).
- Every predicate is run against a constructed correct example and a constructed
  wrong one before the plan is committed (lesson 34).
- Every count gate names its file and the plan's own start commit sha; every baseline
  is measured there; no verify block decides an outcome by a pipeline tail.
- One container gate at a time; copy the log first; clean up every container, image,
  volume, background job, temp tree and open connection before handoff
  (`AUTONOMY.md` §4).

## 5. Discuss-phase boilerplate

Every discuss answers, in writing, before planning:

1. **Which exit is this phase in?** A, B, or "either, and here are both file sets".
2. **Which W rows and which `data/rights/` rows does this phase touch, by number and
   path?** Including W11–W17 and which of W1–W10 it triggers.
3. **What is the closed candidate list, and what is each candidate's disposition
   *before* anything is read?** Phase 21 freezes it; Phase 22 consumes it.
4. **What is the retarget enumeration, and what commit carries it?**
5. **The exact count delta** (`steps`, `controls`, `faults`, `tests-expected`,
   `tests-skipped`, `gates`, `lines`, `goldens`, `claims`, `provisional`, `handoffs`,
   install list, ledger rows) **and its priced hosted `cpu_s`** against the allowance
   recomputed at the plan's own start commit.
6. **The oracle, its freeze commit, its liveness guard, and the stand-in that proves
   the guard can fail.** For this milestone the oracle is a *document*, so also: which
   disposition the document must earn to decide anything, and what happens on
   `read-partial`.
7. **The rights posture in one line:** which row records it, what may be written down,
   and what may never be named.
8. **What is deferred, and where the deferral is recorded with its reversal
   condition?**
9. **Which evidence tier this can reach, and which it cannot.** 21, 23 and 24: none.
   22: `source-expectation` on Exit A, none on Exit B.

## 6. Verify-work boilerplate

1. Re-run the gate on the final tree; never read an older SUMMARY. Both shells,
   sequentially, compared.
2. Compare the summary line token by token, and the claim tokens against the exit the
   tree is actually in (W14).
3. Prove each new mechanism can fail on a scratch stand-in, and that its **liveness
   guard** does the work.
4. Prove the frozen page is unchanged by comparing the frozen sections, and prove the
   freeze's ancestry with `git merge-base --is-ancestor` (W5, W13).
5. Prove the ledger is append-only in both directions.
6. Prove the deciding commit's file list equals the enumeration in both directions,
   and that the enumeration is an ancestor of the commit.
7. Prove the six `no` verdicts cannot be submitted as `prints-rule`, that the
   project's own records cannot be the deciding source, and that an emulator or wiki
   source is refused by tier — each with its stand-in.
8. Prove the container gate actually ran: the docker probe, the `gate: PASS` line, the
   copied log, an empty `docker ps -a`/`images` filtered on `ivs-*`.
9. Prove the special-path limb fails on a planted FIFO, then remove it and show the
   tree clean.
10. Prove the build-only limb is absent from the prefix and from both archives, and
    that no frame, audio, trace or disassembly artifact is tracked.
11. Run the hygiene, `binary-ext`, `git ls-files` and rights-ledger checks.
12. State in the VERIFICATION record: what was automated, thrown away, handed off and
    why, and what could not be judged by a tool. Every handoff id mentioned has a row
    in `handoffs.ids`, and no claim cites it.

## 7. Close-state reconciliation (run in this order)

1. **Gather the container evidence first.** Copy `build/gate-linux.log`, confirm the
   `gate: PASS` line, confirm the `ivs-*` image, container and volume are removed.
2. **The push run**, recorded as an `event=push` row in `.planning/ci-runs.tsv`;
   recompute the last-five medians; write one checkpoint line per phase and the
   milestone's total charge.
3. **Tree, worktrees, stashes, special paths.** `git status --porcelain` empty on
   `main`; one worktree; no stashes; no unmerged phase branches; the W15 limb run —
   the three named paths gone and no FIFO, socket or device at the root.
4. **One read:** open PRs = 0, open issues = 0, both rulesets = id or "not applied"
   with a reason (`28169379`, `28169381`).
5. **Records reconciled**, with the four dispositions this milestone owes: which exit
   Phase 22 took (with the ledger's closed size and, on Exit A, the deciding commit
   sha, the `SRC-` id and the claim id); whether Phase 23 was dropped and why; the six
   resolver rows (still `open`, with an appended pointer on Exit B — never marked
   resolved); and the statement that no new handoff row was added and no claim cites
   one.
6. **Stale-text sweep** over every recorded fact the milestone changed — in particular
   `docs/handoffs.md`'s "SKIPPED (D11)" line, the roadmap's bank-modes gate, and any
   `claims`/`provisional` figure quoted unconditionally.
7. **The release decision as one line**, checks recomputed: the `RELEASE-OPS.md`
   (i.2) line, plus (i.4) if Phase 23 shipped, and the claim table regenerated on
   Exit A.
8. **The close rows go in one records PR**; its merge push row is **v0.6.0's opening
   row, deferred by exactly one commit and named** (lesson 30).

The close record's sections: (1) the hosted row and the window; (2) tree, worktrees,
stashes, special paths; (3) one read: PRs, issues, rulesets; (4) the four
dispositions; (5) stale-text sweep; (6) release decision, one line; (7) the close rows
and the next opening row; (8) debt carried out; (9) release published or
`READY, NOT PUBLISHED: blocked by P<n>`. A dirty tree, an unrecorded run, a FIFO at
the root, or a `claims` figure quoted without its condition is a close blocker.
