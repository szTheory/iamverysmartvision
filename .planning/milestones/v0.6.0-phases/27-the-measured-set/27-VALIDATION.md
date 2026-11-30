---
phase: 27-the-measured-set
audited: 2026-11-30
auditor: gsd-nyquist-auditor (retroactive)
tree: 2860d7c7
phase_base: f8393a20
plan_start: 923aab39
freeze_commit: acaf86c8
measurement_commit: fea4e017
status: remediated
# Not `true`: four gaps are closed (V-1, V-2, V-3, V-4) and five are DECLARED debt with a reason and
# a reversal (V-5 medium, V-6/V-7 low, V-8/V-9 info). The machine half is still D-75's declared gap.
nyquist_compliant: false
checks_audited: 35
checks_guarded: 30
checks_accepted: 3
checks_with_gaps: 2
gaps_high: 0
gaps_medium: 1
gaps_low: 2
gaps_info: 2
plan_time_verifies: 10
full_gate_rerun: false
container_gate_rerun: false
remediated: 2026-11-30
remediation_commits: 005a46bd 58f81223
gaps_closed: 4
---

> **REMEDIATED 2026-11-30 — read §9 before acting on §6 or §7.** The four blocking/`MEDIUM` gaps are
> closed by two commits (`005a46bd`, `58f81223`) and proved by five new in-step stand-ins plus seven
> negative controls re-run against a pristine `git archive` of the fixed tree. What is left is five
> declared gaps, each with its reason and its reversal in §9. The audit body below is FROZEN as the
> auditor wrote it: it is the record of what the tree verified at `2860d7c7`, not a description of the
> tree today. `full_gate_rerun` / `container_gate_rerun` stay `false` for the AUDIT (that is what the
> auditor did); the fix's own gate runs are recorded in §9.4.

# Phase 27 — The Measured Set: retroactive Nyquist validation

**Scope.** This record audits the *checks*, not the truths. `27-VERIFICATION.md`'s 48/48 stands: every
must-have was discharged once, by a command the verifier ran. What that report cannot answer is
whether each of those checks still runs on every future gate run and would still fail if the thing it
guards were broken. That is the question here.

**Time discipline (what was and was not re-run).** The full gate and the container gate are **not**
re-run: they are recorded green at `be537e8b` under both shells and in the container
(`27-VERIFICATION.md`, `27-REVIEW-FIX.md`, `27-SECURITY.md`). Instead:

- the phase's own step was run whole on the real tree —
  `ROOT=$PWD CHECK_DIR=$PWD/tools/check FILELIST=<3280 paths> sh tools/check/steps/profile.sh`
  → exit **0**, 8.1 s wall / 3.4 s user, `profile-selftest=42/42 covered=4/4 live=29 measured=29
  differed=0 unmeasured=0 canary=not-run`, 0 `-- FAIL` lines (measured this session);
- eight **negative controls** were built by mutation in a throwaway copy of the tree
  (`/tmp/ivs-nyq.*`, `cp -R data cmake docs tools`, four planted base includes; removed at the end,
  the real worktree untouched — `git status --porcelain` byte-identical before and after);
- every "is this read by the gate?" question was answered by opening the code, not by trusting a
  record.

**No implementation file was modified.** The scratch trees were copies; the mutations lived and died
there. Nothing was fixed — the gaps below are reported, with the fix named.

---

## 1. What every gate run actually verifies now

Read from `tools/check/steps/profile.sh` at `2860d7c7`, one limb at a time. The whole phase's gate
surface is that one step (no new step: `steps=38` unchanged; the 17 registry rows sit under one new
gate **name**, `gates` 166 → 167).

| # | On every run the gate verifies | How |
|---|---|---|
| 1 | 29 committed measurement rows agree token-for-token with 29 frozen predictions | the falsifier: `compared=31 differed=0`, `predictions=29/29` |
| 2 | 29 `live` claims are internally consistent (rows = 29, live = 29) | `awk` recompute of `profile-live.ids` against its own count pin |
| 3 | 29 measurement files exist, each naming a field in the measurable set, parsed with the falsifier's own JSON parser | the measured limb's one cmake reader (`string(JSON)`) |
| 4 | the four **base** includes declare the base root's profile count | `covered=4/4`, macro vs glob, both read from `build/dev/core/gen` + `data/profiles/*.json` |
| 5 | the canary's declared state is a legal word, with a reason line, from a one-row manifest | the variant limb's manifest read + shape checks |
| 6 | the deviation pin's `rows` equals the falsifier's `differed`, both directions | limb (e) |
| 7 | the generator refuses a FIFO base and an in-tree `OUT`, and a real profile passes the W21 probe | `-- profile-variant-generator refused=2/2 guard=1` (real script, scratch inputs) |
| 8 | 17 registry rows resolve to committed cases; `gates=167 lines=476`; 11 toy registries and 10 toy counts agree | `important-gates` + the toy mirrors |
| 9 | `data/profiles/` still holds `profile-fields.ids` at 155 and one base profile | `profile-duplicate-id`, the 155-id pin |

## 2. What every gate run no longer verifies — the D-75 consequence, plainly

D-75 moved the entire canary chain (`ivs_pv_probe_canary`, its four consumer object libraries, the
generation custom target, both census targets) to `EXCLUDE_FROM_ALL` and committed the manifest as
`not-run`. Measured this session on the existing dev tree: `ninja -t graph all | grep -c ivs_pv` = **0**.
So on every run from now on, the gate does not compile the probe TU, does not generate a variant
table, and does not execute the probe.

Taken together with the fact that **no gate step reads the 29 raw probe logs either**
(`grep -rn profile-measurement-logs tools/` finds only the probe-binary paths and the selftest
stand-ins, never the log directory), the honest statement is:

> Every gate run proves that the 29 committed measurement rows **agree with the 29 frozen
> predictions**. It proves nothing about whether the machine still produces those values, and nothing
> about whether the rows were ever produced by the machine at all.

The phase already says the first half of this out loud, on every run, in the I14 line's second half
(`rows-taken-once-and-pinned no-generated-variant-table-reread`) — that is I14 doing exactly what it
was written for, and it is the reason the machine half is a *declared* gap and not a silent one. The
second half is **not** declared anywhere on the run, and is the subject of gap V-1/V-2 below.

**What would restore the machine half:** D-75's own reversal — a measured canary build delta
≤ 1.94 hosted cpu-s, or an owner decision to raise the 5.6 ceiling — recorded as an appended note.
Nothing cheaper exists: the probe creates the machine by variant id, so the variant must be in the
memmap registry, which means two generators before any compile (2.50 hosted; lever order L1–L6
exhausted, measured).

**What would restore the evidence half, today, for ~0.02 s:** gap V-1's limb. That half does not need
a variant and was not priced by D-75.

---

## 3. Check-level audit

Legend for **Stand-in**: `case` = an in-step selftest case that plants the failing shape and asserts
the refusal token; `+` = additionally proven by a mutation run **in this session** (the scratch-tree
experiment named in §4); `—` = no negative control. **Reachable** = the branch can fire on a tree a
user could actually produce, and the check is not vacuous on the real tree.

### 3.1 The variant limb — manifest and declared state (shipped `not-run`)

| # | Check | Failure it would catch | Stand-in | Reachable | Gap |
|---|---|---|---|---|---|
| 1 | `profile-variant-canary: <p> (missing)` | the manifest deleted | `canary-missing` | yes | — |
| 2 | `… (not a regular file)` | a FIFO/dir at the manifest path (W21) | `canary-not-regular` | yes | — |
| 3 | `… <n> fields (the canary is one)` | a second canary variant (W20.1) | `canary-fields-two` | yes | — |
| 4 | `… <line> (not '<field> <vid> <run\|not-run>')` | a malformed manifest line | `canary-shape` | yes | — |
| 5 | `-canary-state: <field>/(blank)` and unknown token | a blank third column read as agreement (W23) | `canary-state-blank` | yes | — |
| 6 | `-canary-reason: <field> (absent)` | a `not-run` debt row with no reason (C6) | `canary-reason-absent` | yes | — |
| 7 | `-covered-include: <p> (missing)` | a stale/absent base include | `covered-include-missing` + **my run**: a scratch tree with no `build/` prints 4 such lines, rc=1 | yes | — |
| 8 | `-covered: <n>/4` | a short table (two substrates disagree) | `variant-not-live` (plants `covered=3/4`) | yes, but see V-6 | V-6 |

### 3.2 The variant limb — run-path branch guards (unreachable on the shipped tree)

| # | Check | Failure it would catch | Stand-in | Reachable | Gap |
|---|---|---|---|---|---|
| 9 | `-variant-not-live: <vid>/<member>` | a dropped mutation: generator `rc=0`, member equal to base | `variant-not-live`, which also asserts `live=0` is **printed** | run path only — both cases plant their own `run` manifest + stand-in probe | stated (D-75); mechanism sound |
| 10 | `-variant-not-live: <vid>/<member> (no live token)` | a probe row with no verdict read as agreement (W23) | `variant-live-token-absent` (`_forbid` the pass line) | run path only | — |
| 11 | `-variant-not-live: <vid> (probe absent)` | the probe binary missing under a `run` manifest | `probe-absent` | run path only | — |
| 12 | `-variant-member-absent: <f>/<member>` | the variant table lacks the pinned member | `probe-member-absent` | run path only | — |
| 13 | `-canary-base: <vid>` | a dotted variant id, so `${vid%%-variant-*}` never splits | `canary-base` | run path only | — |

### 3.3 The pins

| # | Check | Failure it would catch | Stand-in | Reachable | Gap |
|---|---|---|---|---|---|
| 14 | `-live-inventory-missing: <p>` (three sites) | an absent pin read as zero (W21/W23) | `live-inventory-missing` | yes | — |
| 15 | `-live-count-stale: rows/live (printed p, expected e)` | a pin whose row count disagrees with its own count file | `live-count-stale` | yes | — |
| 16 | `profile-selftest-count-stale` / `-inventory-missing` | a deleted selftest case shrinking its own denominator | 26's `classes-count-stale`, `classes-count-inventory-missing` | yes | — |
| 17 | **pin column join** (col 2 `variant-id`, col 3 `member`, col 4 `live` = the logs) | a pin row whose id/member/live disagrees with the log it was copied from | **none at gate time** | — | **V-1/V-2/V-3** |

### 3.4 The deviation limb (W19/A10)

| # | Check | Failure it would catch | Stand-in | Reachable | Gap |
|---|---|---|---|---|---|
| 18 | `-deviations-stale: no pin` | no deviation pin at all | `deviations-no-pin` | yes | — |
| 19 | `-deviations-stale: differed (printed 1, expected 0)` | an **unrecorded** difference | `variant-deviation-unrecorded` (+ **my run**: an edited token and a dropped key each printed `differed=1`, rc=1) | yes | — |
| 20 | the legal direction: a recorded `rows 1` passes | a falsifier that can only refuse | `predictions-differ-one`, beside `predictions-differ-zero` (the W19 pair) | yes | — |

### 3.5 The measured limb

| # | Check | Failure it would catch | Stand-in | Reachable | Gap |
|---|---|---|---|---|---|
| 21 | the `field` reader (`string(JSON)`, one cmake start) | a second parser diverging from the falsifier's | `measured-field-one-line` is a **passing** case a regressed `sed` reader refuses | yes | — |
| 22 | `-measured-extra: <field> (not in the measurable set)` | an orphan row | none for the token itself, but **my run**: an orphan row prints the line **and** the falsifier refuses (`compared=32 differed=1`, rc=1) | yes | V-8 (informational token) |
| 23 | `-measured-directory` / `-measured-entry` | a non-directory / non-regular measurement entry | **none, and none possible** — the falsifier refuses first | unreachable by construction | accepted debt, named (M-6) |

### 3.6 The exit assembly

| # | Check | Failure it would catch | Stand-in | Reachable | Gap |
|---|---|---|---|---|---|
| 24 | six tokens shape-checked (`covered`, `live`, `canary`), `measured`/`unmeasured` from a set intersection, `differed` spliced | a malformed or missing splice | none (all sources internal and non-empty) | shape check only — the presence guards were dead (L-1) and were replaced, not stood in | accepted, declared |
| 25 | the I14 line | the phase's own honesty clause disappearing | **none** — nothing at gate time compares the line's text | — | **V-7** |
| 26 | `profile-selftest=42/42` count + inventory | a deleted case | the count pin + the registry's `mutant` resolution | yes | — |

### 3.7 The generator limb (M-2/M-3, added by the review fix)

| # | Check | Failure it would catch | Stand-in | Reachable | Gap |
|---|---|---|---|---|---|
| 27 | `-- profile-variant-generator refused=2/2 guard=1` | (a) a FIFO base opened instead of refused, (b) `file(REMOVE_RECURSE)` on an in-tree `OUT`, (c) a probe that refuses everything | the two refusals **are** planted live each run, and the third run is a real liveness guard | yes (runs the real script on scratch inputs) | **V-4** |

### 3.8 Relied-on, inherited

| # | Check | Failure it would catch | Stand-in | Reachable | Gap |
|---|---|---|---|---|---|
| 28 | the falsifier's value line | a measured row that stops matching its prediction | the `predictions-differ-zero`/`-one` pair | yes | — |
| 29 | `profile-duplicate-id` + the 155-id pin (I12) | a profile file added under `data/profiles/` | the existing control | yes | — |
| 30 | the 17 `profile-variant` registry rows + 11 toy registries + 10 toy counts | a registry row naming a case that no longer exists | `important-gates-unknown-id` resolves each `mutant` through `profile-selftests.ids` | yes | — |

### 3.9 The evidence substrate (new to this phase, and absent from the gate)

| # | Check | Failure it would catch | Stand-in | Reachable | Gap |
|---|---|---|---|---|---|
| 31 | **log set present** (29 files) | the phase's only proof a row came from a process, deleted | **none** | — | **V-1 (high)** |
| 32 | **log identity** (a digest pin over the 29 logs) | a log edited or replaced to match an edited row | **none** | — | **V-1** |
| 33 | **row ↔ log token join** | a row retyped without a measurement | **none at gate time** (plan verify only) | — | **V-1** |
| 34 | `render=3/3` | a renderer regression turning a hex field into a permanent `differ=1` | **none reachable** — the self-check lives inside the never-compiled probe | — | **V-5 (medium)** |
| 35 | the machine re-read (`live` as a real table diff) | any generator/profile change invalidating a `live=1` row | gone with D-75 | — | accepted debt, declared every run |

**Totals: 35 checks audited — 25 guarded (one with reduced scope, V-6; five run-path-only by D-75,
stated), 3 accepted-and-declared (rows 23, 24, 35), 7 carrying a gap (rows 17, 25, 27, 31, 32, 33,
34 → gap ids V-1 ×3, V-2, V-3, V-4, V-5, V-7).**

---

## 4. The negative controls I built (evidence for the gaps)

All in a throwaway copy (`/tmp/ivs-nyq.*`); the real tree was never written. Baseline in that copy:
exit **0**, `measured=29 differed=0 unmeasured=0 canary=not-run` — the same line as the real tree, so
every mutation below is read against a green tree.

| Test | Mutation | Expected if guarded | Measured | Reading |
|---|---|---|---|---|
| T1 | **delete all 29 logs** | refuse (missing evidence) | **rc=0**, all six tokens unchanged, 0 `-- FAIL` | **V-1: proven invisible** |
| T2 | corrupt pin col 3 (`member`) on one row | refuse | **rc=0**, `live=29 measured=29 differed=0` | **V-3** |
| T3 | corrupt pin col 2 (`variant-id`) on one row | refuse | **rc=0** | **V-3** |
| T4 | corrupt the manifest's `variant-id` | refuse | **rc=0**, `canary=not-run` | V-3 (same class) |
| T5 | delete one measurement row | refuse | **rc=1**, `-deviations-stale: differed (printed 1, expected 0)` | guarded |
| T6 | edit one row's `observed` token | refuse | **rc=1**, same token | guarded |
| T9 | drop one of two keys from a 2-row measurement file | refuse | **rc=1**, `compared=30 differed=1` | guarded (`compared` needs no pin: the join is two-way) |
| T11 | set one pin `live` cell to 0 **and** the count pin to `live 28` | refuse | **rc=0**, prints `live=28` | **V-2: the W20 figure is a self-consistent pair** |
| T8 | plant an orphan measurement row | refuse | **rc=1** via the falsifier (`compared=32 differed=1`), plus the informational `-measured-extra` | guarded |

The proposed remediation was also pre-checked, read-only, on the real tree: joining all 29 pin rows to
their logs resolves **29/29** file names, and agrees on `member` (29/29) and on `live` (29/29), with
**0 disagreements**. So the fix below lands green on the evidence as committed — it adds a guard, it
does not repair a value.

---

## 5. The plan-time verifies: what survived

The four plans carry ten `<automated>` blocks. They are strong — every one has an accept limb, a
refuse limb and (in eight of ten) an explicit liveness guard — but **a plan verify is a one-shot act**:
it runs once, in the executor's tree, at execution time. Nothing re-runs it. Classified:

| Task | Re-runnable today | Would fail if the property broke tomorrow |
|---|---|---|
| 27-01-T1 (probe builds, `profile-index=0`, negative id) | needs the canary root + a probe build (4.12 hosted) | no |
| 27-01-T2 (cost note's arithmetic, no absolute path) | yes, cheap (text) | yes (text only — no mechanism in it) |
| 27-02-T1 (`covered/render/rows`, 29/29 field set, one live row) | needs the probe | no |
| 27-02-T2 (pins, manifest, four scratch states, `covered=3/4`) | the step part yes; the four scratch states were one-shot | partly |
| 27-02-T3 (two cases, counts, child guard, `steps`/`controls`) | **yes** — it runs the step | **yes** |
| 27-03-T1 (29 rows ↔ 29 logs ↔ 29 predictions, ancestry, I12 diff) | **no** — anchored on `$START..HEAD` and a one-time commit | **no** ← this is V-1's root |
| 27-03-T2 (deviation append, branch record) | partly (anchored on a commit range) | no |
| 27-04-T1 (six tokens, I14 line, `measured=28` scratch run) | the step part yes; the `measured=28` run was one-shot | partly |
| 27-04-T2 (registry 167/476, toys, `EXPECT`) | **yes** | **yes** |
| 27-04-T3 (both shells, container, invariants, hygiene) | the invariant part yes; the shell/container part is the recorded gate | **yes** (the gate itself) |

So the phase's checks are **sound but not durable** in exactly one place: the 27-03-T1 join. That join
is the phase's own definition of evidence — "the row was copied from the probe" — and it is the one
thing `27-CENSUS.md`, `27-SECURITY.md` T-27-14 and `27-VERIFICATION.md` truth #29 all lean on. Each of
those three records says, correctly, *this was verified*; none of them says *this is checked on every
run*, and the difference is V-1.

---

## 6. Gaps, severity, remediation

### V-1 — **HIGH** — the 29 raw probe logs are read by no gate step

*Failure not caught:* a log deleted, edited or replaced — i.e. the only substrate that distinguishes a
measurement from a transcription of the prediction. Proven by T1: deleting all 29 leaves the gate
green with every token unchanged. Combined with the measured fact that all 29 rows' `observed` tokens
equal their predictions' `observable_expected` (29/29), a tree of 29 hand-typed rows and no logs is
indistinguishable, at gate time, from the phase's deliverable.

*Remediation (one limb, ~0.02 s local, no new step, no new control directory):* add to the
`profile` step a log limb that reads `data/expected/profile-measurement-logs/` and refuses by name:
`profile-logs: <p> (missing)`, `-logs-count: 29 (printed n)`, `-logs-digest: (printed <hex>, expected
<hex>)` from a one-line pin `data/expected/profile-measurement-log-digest.ids`, and
`-row-not-from-log: <field>` from the join. Measured cost: whole-set digest **0.014 s** wall, the join
**0.005 s** (`cat … | shasum -a 256`; `awk` over the 29 logs) → ≈ 0.03 hosted cpu-s against the
**1.81** still under the ceiling. Lands green today (29/29, 0 disagreements).
*Negative control (mandatory):* one selftest case `logs-missing` (delete the directory in a scratch
tree → `profile-logs: … (missing)`) registered as `profile-variant mutant logs-missing TOOL-11`;
`profile-selftests 42 → 43` (+1 to both inventories and the toy mirror).
*If declined:* an accepted-debt row with its reason and its reversal, booked in `STATE.md` Deferred
Items with an id — not a sentence in a fix record.

### V-2 — **HIGH** — `live=29` is a self-consistent pair, not a measurement

*Failure not caught:* a pin cell edited from `live 1` to `live 0` together with the count pin
(`live 29` → `live 28`). Proven by T11: green, prints `live=28`. W20's `live=<n>` is the milestone's
headline liveness figure; after D-75 nothing else on the tree can contradict it. (The mechanism is
not vacuous — `variant-not-live` proves a scratch tree can print `live=0` — but the shipped figure is
unprotected.)

*Remediation:* the same limb as V-1 — join pin column 4 to each log's `field=<f> … live=` token in
both directions, refusing `profile-live-log-disagree: <field> (pin 1, log 0)`. Zero extra cost (the
`awk` pass is the one already counted). Negative control: T11 becomes the case
`live-pin-log-disagree`, one line beyond the V-1 fixture.

### V-3 — **MEDIUM** — the pin's id/member columns and the manifest's id are never joined

*Failure not caught:* pin columns 2–3 and the manifest's `variant-id` corrupted — T2, T3, T4 all green.
`member` **is** joined on the run path, so this is specifically a D-75 consequence: the shipped
`not-run` state lost the only join that read it. The 27-03 executor revision's whole subject — "one
spelling in the four places at once (argv, log filename, log's `variant=` column, pin column 2)" — is
now verified by a reader only.

*Remediation:* free, inside V-1's loop — resolve each pin row's column 2 to `…logs/<vid>.log` (a
missing file is `-logs-row: <field>/<vid>`), and compare column 3 to the log's `member=` and the
log's own `variant=` to column 2. All three comparisons are green today (0 disagreements, measured).

### V-4 — **MEDIUM** — the generator limb is registered nowhere

*Failure not caught:* the whole `-- profile-variant-generator` block deleted, or its refusals silently
stopped firing. The limb prints a figure that **no** pass line carries, has **no** count pin, **no**
registry row (measured: `grep -c profile-variant-generator data/expected/important-gates.ids` = 0) and
**no** control reference (`grep -rl … tools/check/controls/` = 0). The two planted refusals and the
liveness guard are genuine, but the limb is the one gate-time check in this phase with no
anti-deletion guard.

*Remediation:* one `profile-variant mutant variant-generator-refusals TOOL-11` row (`gates` stays 167,
`lines` 476 → 477, both count pins and the 11 toy mirrors move in the same commit) **plus** one
selftest case that plants an empty `cmake/` in a scratch tree and asserts
`-- FAIL profile-variant-generator: cmake/IvsProfileVariant.cmake (missing)`. The alternative — a
`data/expected/profile-variant-generator-count.ids` pin in the `important-gates-count` shape — is one
file and one read, if the registry is preferred untouched.

### V-5 — **MEDIUM** — `render=3/3` is unreachable at gate time

*Failure not caught:* a change to the renderer (`profile_variant_probe.c`'s token spelling/zero-pad
logic) that would turn a hex field into a permanent `differ=1` on the next census. The self-check runs
only inside the probe, which no gate step compiles under D-75. The *historical* logs carry
`render=3/3` (29/29, measured), so V-1's digest pin at least fixes the record; the live contract is not
checked until the census is re-run.

*Remediation:* accept as debt with D-75's own reversal (a canary build delta ≤ 1.94 hosted, or a
higher ceiling) **or** — cheaper and in the project's idiom — keep the 29 logs' `render=3/3` line under
V-1's digest and add one sentence to the I14 line naming the render contract as un-reread. Book the
row with an id; do not leave it only in `27-REVIEW-FIX.md`.

### V-6 — **LOW** — `covered=4/4` in the `not-run` state is a 1-vs-1 comparison

*What it does and does not catch:* four macros, each `1u`, against a glob of one `*.json`. It catches a
stale or absent include (proven live: my no-`build/` scratch tree refused four times) — it cannot
catch a dropped **member** inside a profile, which is the failure the variant read existed for. This is
honest and declared (`27-CONTEXT.md`'s D-75 note, `profile.sh:411`), and the figure can still fail
(`variant-not-live` plants `3/4`). **No action**; recorded so a reader does not over-read `covered=4/4`
as table coverage.

### V-7 — **LOW** — the I14 line's own text is unasserted

*Failure not caught:* the `-- profile-measured … rows-taken-once-and-pinned
no-generated-variant-table-reread` line deleted. Nothing in the step or the registry compares it; the
27-04 verify greps for it once. It is a review discharge (I14's honest half), so the cost of losing it
is a records cost, not an evidence cost.

*Remediation:* one line inside the step that `grep -q` its own printed line (self-assert, ~0 cost), or
register the line's second half as a token and pin it. Optional.

### V-8 — **INFO** — `profile-measured-extra` prints without refusing

The orphan-row token is informational by design; the *refusal* comes from the falsifier (`differed=1`),
which I confirmed fires (T8). Two mechanisms, one refuses — correct, but the printed line alone reads
like a finding that does not fail. No action; the comment already says so.

### V-9 — **INFO (records)** — the three accepted-debt rows have no id

`27-REVIEW-FIX.md`'s accepted-debt table states reason and reversal for (a) the unbuilt probe,
(b) `live` single-substrate for 7 rows, (c) the measured limb's three unreachable guards — but no row
id, and no entry in `STATE.md`'s Deferred Items (measured: 0 rows naming `T-27`, the canary or D-75 in
that table). W22 asks a `none` discharge to name "the debt row id **and** a reversal condition"; §6.3's
close then dispositions "every deferral". **Remediation:** book the three (plus V-5's) with ids at the
close, in one commit. This is bookkeeping, and it is the mechanism that keeps a declared gap from
drifting into a pass.

---

## 7. Coverage verdict

**PARTIAL.**

- **The check set is sound.** 25 of 35 audited checks have both a negative control that asserts the
  exact refusal token and a reachable branch; the W19 stand-in **pair** exists in both directions; the
  W23 "a blank is not agreement" rule was re-proven live by my T5/T6/T9 mutations; the generator limb
  carries a real liveness guard; every `mutant` row resolves through its inventory, so the 17 registry
  rows cannot be deleted silently.
- **Its durability is not complete.** Three of the phase's own evidentiary claims — "the row came from
  a probe", "`live` counts mutations found in the generated table 29 times", "the id spelling is one
  string in four places" — are **verify-time only**. No gate run can contradict them today. That is
  one missing limb, not a broken check: it lands green on the evidence as committed (29/29, 0
  disagreements) for ~0.02 s local / ≈0.03 hosted cpu-s, well inside the 1.81 of remaining room.
- **The machine half is a declared gap, not a defect.** D-75 priced the canary honestly, took C6's debt
  row rather than a pass, and prints `no-generated-variant-table-reread` on every run. The milestone
  should not be read as claiming more than that — and after V-1 it would at least be able to claim
  that the evidence it *did* take is the evidence that is still there.
- **Not a Nyquist failure of the phase's execution.** All ten plan verifies ran and were strong; the
  gate's own 42 cases are real. What is missing is the promotion of one plan verify into a check —
  the promotion W20's and I14's own text asks for ("`live=<n>` counts variants whose mutation was
  found in the generated table"; "the measurement is printed, never implied").

**Blocking before the milestone close:** V-1 and V-2 (one limb). **Should not ship past the close
unbooked:** V-3, V-4, V-5, V-9. **Recorded, no action:** V-6, V-7, V-8.

`claims=29 provisional=28   # no phase of v0.6.0 can mint: no tag moves, no source is read, no handoff resolves`
— this audit mints nothing, moves no tag, reads no source and resolves no handoff. It adds one file.

---

## 8. Files this audit wrote

- `.planning/phases/27-the-measured-set/27-VALIDATION.md` (this record)

No test file was added and no implementation file was modified: every gap here is a *missing* check,
and adding one is a code change that belongs to a plan with a cost line and a registry delta, not to a
validation record. The throwaway trees (`/tmp/ivs-nyq.*`) and every temp file were removed; no
container, image, volume, process or background job was left behind.

## 9. Dispositions (2026-11-30, the remediation)

Four gaps closed, five remain as declared debt. Nothing in §1–§8 was edited: those sections are the
auditor's measurement at `2860d7c7`. This section is the state of the tree after the fix.

### 9.1 What closed, and the evidence that each new check can fail

One limb, inside the existing `profile` step — `steps=38` holds, `controls=420` holds, no new control
directory. It prints its own line on every run, in the variant limb's shape and for the same reason
(I14: a measured figure is printed, never implied):

```
-- profile-logs files=29 rows=31 live=29
```

| gap | commit | what the gate now checks | its stand-in (in-step case) | negative control measured on the FIXED tree |
|---|---|---|---|---|
| **V-1** (a) | `005a46bd` | 29 pinned logs stat-ed before open (W21), each read and digest-pinned against the new `data/expected/profile-measurement-logs.ids`; a missing log is `profile-logs: <p> (missing)`, an edited one `profile-logs-stale: <p> (printed <hex>, expected <hex>)`, an unnamed one `profile-logs-extra: <p>` | `logs-missing`, `logs-stale`, `logs-inventory-missing` | **T1 re-run: delete all 29 logs → rc=1, 29 named `(missing)` lines + 29 `-logs-row` + 29 `-live-log-disagree` (119 refusals total). At `2860d7c7` the same mutation was rc=0 with every token unchanged.** An edited log token → `-logs-stale` + `-row-not-from-log`. An extra log → `-logs-extra`. |
| **V-1** (b) | `005a46bd` | the row↔log join: each of the 31 measurement rows' `observed` token against the log line of the field's own pinned variant (`profile-row-not-from-log`), exempting only the keys the falsifier counts in `differed` — a recorded deviation under W19/A10 is not expected to equal any single log | `logs-stale` (the `-row-not-from-log` half) | an edited `observed=` token in a log refuses by name with both tokens printed |
| **V-2** | `005a46bd` | the `live` inventory recomputed from the logs' own `live=1` rows and compared to `data/expected/profile-live.ids` in BOTH directions (`profile-live-log-disagree: <field> (pin <p>, log <l>)`) | `live-pin-log-disagree` | **T11 re-run: one pin cell `live 1`→`0` AND the count pin `live 29`→`28` → rc=1, `profile-live-log-disagree: video.mob_line_sample (pin 0, log 1)`. At `2860d7c7` the same pair printed `live=28` at rc=0.** The `pin 1, log 0` direction fires on the deleted log (T1). |
| **V-3** | `005a46bd` | pin columns 2–3 and the manifest's variant id joined to the logs (`profile-logs-row`, `-logs-variant`, `-logs-member`), so 27-03's "one spelling in four places" is a gate check | `logs-stale` (variant + member halves), `logs-missing` (row half) | **T2 re-run: pin col 3 corrupted → `profile-logs-member: memmap.cart_span (pin span_row.hi, log span_row.lo)`. T3 re-run: pin col 2 corrupted → `profile-row-not-from-log` (the wrong variant's log carries a different observed). T4 re-run: the manifest's variant id corrupted → `profile-logs-row: … (the manifest names no pinned log)`. All three were rc=0 at `2860d7c7`.** |
| **V-4** | `58f81223` | the generator limb registered: five `mutant` rows under the existing `profile-variant` gate name (`lines` 476 → 481, `gates` holds at 167), each naming a case in `profile-selftests.ids`; the limb's `(missing)` branch gets its own case via a depth-0 opt-in (`PROFILE_SELFTEST_GENERATOR=1`) so it pays no cmake start | `variant-generator-refusals` | **making the limb unreachable → rc=1, `profile-selftest-variant-generator-refusals: the mutated tree still passed (rc=0)`; the registry row then names a case that fails** |

Counts recomputed from the files, never incremented by hand:

| figure | at the audit | after the fix | where |
|---|---|---|---|
| `profile-selftest` | 42/42 | **47/47** | `data/expected/profile-selftests.ids` + its count pin |
| `lines` | 476 | **481** | `data/expected/important-gates.ids` (5 `mutant` rows, no new gate name) |
| `gates` | 167 | **167** | unchanged |
| `steps` / `controls` | 38 / 420 | **38 / 420** | unchanged: one limb inside the `profile` step, no new control directory |
| `covered live measured differed unmeasured canary` | `4/4 29 29 0 0 not-run` | **unchanged** | the fix adds a guard, it repairs no value |
| tracked files | — | **+1** | `data/expected/profile-measurement-logs.ids` (the new pin) |

The toy tree moves nothing: its `profile-selftests.ids` is a different inventory (27 cases) with its
own pin, and its `profile-live.ids` pins no row — so the limb prints its declared line there
(`-- profile-logs not-asserted (this tree pins no live row and carries no measurement)`) and refuses
nothing. No toy registry and no toy count file moves; `important-gates-count-stale`'s EXPECT literal
stays at `(printed 60, expected 61)` and its difference stays 1.

### 9.2 What remains: five declared gaps, each with its reason and its reversal

| gap | severity | what it still does not catch | why it is accepted now | reversal |
|---|---|---|---|---|
| **V-5** | medium | `render=3/3` is unreachable at gate time: a renderer regression would turn a hex field into a permanent `differ=1` on the next census, and no gate run would notice | the self-check lives inside the probe TU, which D-75 moved to `EXCLUDE_FROM_ALL`; the 29 logs' `render=3/3` line is now under V-1's digest pin, so the RECORD is fixed, but the live contract is only re-checked by a census | D-75's own reversal (a measured canary build delta ≤ 1.94 hosted cpu-s, or an owner decision to raise the 5.6 ceiling) |
| **V-6** | low | `covered=4/4` in the `not-run` state is a 1-vs-1 comparison (four macros against a glob of one `*.json`); it cannot catch a dropped member inside a profile | it still catches a stale or absent include (proven live), it is declared in the step, and the variant read exists but is not run under D-75 | D-75's reversal, which restores the probe's variant root and with it the real table read |
| **V-7** | low | the I14 line's own text is unasserted: deleting `rows-taken-once-and-pinned no-generated-variant-table-reread` would cost a records cost, not an evidence cost | it is a review discharge (I14's honest half), re-read by every human and by the phase's verify; a self-grep would be a check that only proves a string was typed | one line inside the step that `grep -q`s its own printed line (optional, ~0 cost) |
| **V-8** | info | `profile-measured-extra` prints without refusing | the REFUSAL comes from the falsifier (`differed=1`), which is measured to fire; the printed line is the visibility half, and the step's comment says so | nothing to reverse: two mechanisms, one refuses, and the printed one is deliberate |
| **V-9** | info (records) | the accepted-debt rows still carry no `STATE.md` Deferred Items id | booking them is a close-time act (W22's `none` discharge wants a debt id and a reversal), and the close — not this fix — owns the Deferred Items table; §9.2 is this record's own booking, with reason and reversal per row | the v0.6.0 close appends four rows with ids to `STATE.md`'s Deferred Items and dispositions every deferral |

The machine half (§2, §3.9 row 35) is unchanged and still declared on every run by the I14 line's
second half. That is D-75's outcome, not a defect this fix could reach: the probe creates the machine
by variant id, so the variant must be in the memmap registry, which is two generators before any
compile.

### 9.3 How this fix was verified

- the whole `profile` step on the real tree: exit **0**, `profile-selftest=47/47 covered=4/4 live=29
  measured=29 differed=0 unmeasured=0 canary=not-run`, `-- profile-logs files=29 rows=31 live=29`, no
  `-- FAIL` line;
- the five new stand-ins each assert their exact token on a mutated scratch tree, so a limb that stops
  refusing turns its case red (measured: `logs-missing`, `logs-stale`, `live-pin-log-disagree`,
  `logs-inventory-missing`, `variant-generator-refusals`);
- seven negative controls re-run against a **pristine `git archive` of the fixed tree** (never the
  worktree): T1, T11, T2, T3, T4, an edited log token and an extra log — each refuses by name, and the
  scratch tree's clean baseline prints the same six exit tokens as the real tree, so every mutation is
  read against a green tree. The scratch trees were removed; the worktree was never written by them;
- cost, measured: hasher 0.007 s + log read 0.009 s + join 0.005 s = **0.021 s** of work, and the
  step's depth-1 wall time moved 0.94 s → 1.00 s over five alternating runs (that also carries the
  measured limb's new per-row reads, one parser, one cmake start). Against the 1.81 hosted cpu-s of
  room D-75 left, and against the audit's own 0.02 s estimate.

### 9.4 The fix's own gate runs

See the appended section at the end of this file (a commit cannot name its own tree state, so the
measured line is appended by the follow-up commit that records it — the `2860d7c7` precedent).

### 9.5 Files this remediation wrote or moved

- `tools/check/steps/profile.sh` — the log limb, the measured limb's per-row read (one parser), the
  generator limb's depth-0 opt-in, the fixture's one pinned log, five cases;
- `data/expected/profile-measurement-logs.ids` — **new**: the 29 logs' `<path> <sha256>` pin;
- `data/expected/profile-selftests.ids` + `profile-selftests-count.ids` — 42 → 47, recomputed;
- `data/expected/important-gates.ids` + `important-gates-count.ids` — `lines` 476 → 481, recomputed;
- `.planning/phases/27-the-measured-set/27-VALIDATION.md` (this section), `27-REVIEW-FIX.md` (a dated
  count note), `27-VERIFICATION.md` (one hygiene fix: its `git worktree list` row carried an absolute
  home path, which `hygiene` refuses — measured at `2860d7c7`, red in both shells).

No tag, digest, snapshot literal or golden moved; `data/profiles/` gained no profile file (I12 holds);
no measurement row, pin value or exit token changed.

## VALIDATION COMPLETE (the audit, 2026-11-30) — remediated, see §9
