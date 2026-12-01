---
phase: 30-the-owed-first-phase
fixed_at: 2026-11-30T00:00:00Z
review_path: .planning/phases/30-the-owed-first-phase/30-REVIEW.md
iteration: 1
findings_in_scope: 5
fixed: 5
skipped: 0
status: all_fixed
---

# Phase 30: Code Review Fix Report

**Fixed at:** 2026-11-30
**Source review:** `.planning/phases/30-the-owed-first-phase/30-REVIEW.md`
**Iteration:** 1
**Scope:** the five in-scope findings only (CR-01, WR-01..WR-04). The review's five Info items and five
Observations stay as recorded; none was touched.

**Summary:** 5 in scope, 5 fixed, 0 skipped.

| finding | disposition | commit | proof command |
|---|---|---|---|
| CR-01 | fixed | `0a9455ce` | `sh tools/release-readiness.sh --selftest` → `selftest 11/11`; `sh tools/hygiene.sh --history --since e7db6980` → `commits=4` and no finding |
| WR-01 | fixed | `e8cf0512` | `profile-selftest=68/68` with `sweep=29`; the new case fails on the unfixed script |
| WR-02 | fixed | `ff0c1f30` | same step; the two new cases fail on the unfixed script |
| WR-03 | fixed | `1306daa9` | `history-scan=full scanned=2 new=0` on a throwaway two-commit root, and the refusal when one substrate is perturbed |
| WR-04 | fixed | `a2361e93` | `grep -n '6,927.64' tools/release-readiness.sh` |

## CR-01 — `--history --since` was not a range scan (fixed)

**What changed.** `tools/hygiene.sh` builds ONE commit set in the `have_since` branch
(`rng="$since..HEAD"`, `rng=--all` in full mode) and every git read uses it. The identity read
(`git log --format='%ae%n%ce'`) and the binary-name read (`git log --name-only --format=`) no longer say
`--all`, so a finding can only come from a commit the reported `commits=` count includes. The `--since`
header block states the invariant explicitly; the `--history` block says `$rng` is the one commit set.

**The stand-in that would have caught it.** `history-scan-range-only`, appended to
`tools/release-readiness.sh --selftest`: a scratch repository whose HEAD carries a clean two-commit
range, with a non-noreply identity (`gsd@local`) and a `.env` committed on a **side branch** that no
commit of the range reaches. The run must print
`history-scan=incremental baseline=<c1> scanned=1 new=0` and exit 0.

*Proved it fails on the unfixed code:* with `git show HEAD:tools/hygiene.sh` restored (before the fix),
`sh tools/release-readiness.sh --selftest` printed
`selftest history-scan-range-only FAIL: exit 1, a finding outside the range was reported as the range`
and `selftest 10/11`. The same scratch shape run by hand through the unfixed script prints
`-- FAIL hygiene-identity: identity-not-noreply` and `-- FAIL hygiene-history-binary: .env` on a range
whose only identity is `noreply@github.com`; through the fixed script it prints
`-- hygiene pass mode=history commits=1 since=<c1>` with no finding. After the fix the selftest prints
`selftest 11/11`.

*Real tree:* `sh tools/hygiene.sh --history --since e7db6980` now prints
`-- hygiene pass mode=history commits=4 since=e7db6980` with no finding line — the range
`e7db6980..HEAD` is exactly `szTheory@users.noreply.github.com`, which `EMAIL_OK` allows.

**Documentation.** The `--since` header block and the `--history` block were corrected (above). The
`30-02-SUMMARY.md` misreading was corrected by an **appended** section, not an edit of the recorded
claim: the `hygiene-identity` row it called "the range's only finding" is repository-wide and came from
`git log --all`; the range has none, so the corrected run prints `history findings: 0 (accepted 0, new 0)`.
The appended note also records that "the scan's two repository-wide walks are O(all history)" holds for
full mode only, and that the stand-in count moved.

**Figure that moved:** `selftest 10/10` → `selftest 11/11`. The literal is asserted on BOTH sides
(`tools/release-readiness.sh`'s `/11` and `-eq 11`, `tools/check/steps/release-assets.sh`'s
`'selftest 11/11'`), and the one comment that quoted the old literal
(`data/expected/important-gates-excluded.ids`) moved in the same commit. No registry row, no toy mirror
and no `gates=`/`lines=` figure moves: `readiness-selftest` already covers every case inside the
readiness script.

## WR-01 — the generation path wrote before it checked for failures (fixed)

**What changed.** `tools/check/profile-sweep.cmake` checks the recorded failures **before**
`file(MAKE_DIRECTORY)` and both `file(WRITE)` calls, so a refusing `-DOUT` run writes nothing and does
not even create the destination. The `OUT` header block states why: the pair written first was
self-consistent (the pin was counted from the same truncated row list), which is the shape the
documented `-DOUT` recovery would then move in.

**Stand-in.** `sweep-generate-refused` (inventory case, `data/expected/profile-selftests.ids`): a
missing prediction, `-DOUT` into an empty directory, requiring exit 1, the refusal by name
(`profile-sweep-prediction: model (no prediction file)`), and an empty destination. It then restores the
prediction, regenerates the clean pair and requires the child run to **pass**, so a limb that refused
every `-DOUT` run fails the case instead of passing it.

*Proved it fails on the unfixed code:* with `git show HEAD:tools/check/profile-sweep.cmake` restored, the
profile step printed `-- FAIL profile-selftest-sweep-generate-refused: the refusing -DOUT run wrote a
file` and exited 1. With the fix, `profile-selftest=68/68` and `sweep=29`.

## WR-02 — "present but unreadable" collapsed into `missing` (fixed)

**What changed.** `sw_state` no longer asks CMake's `EXISTS` (a READ test) for presence. It asks
`test -e` (a stat, which needs only search permission on the directory) and `test -r` (an access check);
neither opens the file, so a FIFO still cannot block the probe. A symlink whose target does not resolve
is present and unreadable (`test -e` follows the link and fails, `IS_SYMLINK` sees the link). The new
shape has its own named refusal, `profile-sweep-unreadable: <path> (not readable)`, used at **both** call
sites (prediction and measurement) and documented as the eighth token in the cmake header and in the
profile step's token list. An unreadable measurement still emits its row (with `not-measured`), so the
reverse walk does not add a second, more misleading `(no measurable field)` finding; the named refusal is
the first line the reader meets.

**Stand-ins.** `sweep-unreadable-prediction` and `sweep-unreadable-measurement`, each a **dangling
symlink** rather than a mode-000 file: `test -e` follows the link and fails and `IS_SYMLINK` sees the
link, so the case fires for root as well as for an ordinary user (a mode-000 file is readable to root,
which would make the stand-in uid-dependent). The mode-000 shape was probed separately: for a non-root
process `EXISTS=no` and `test -r` returns 1, i.e. `test -e` true + `test -r` false, which is exactly the
new branch.

*Proved they fail on the unfixed code:* with the previous `profile-sweep.cmake` restored, the step
printed, for each case, `expected '-- FAIL profile-sweep-unreadable: <path> (not readable)' and it did
not appear`, and exited 1. With the fix, `profile-selftest=68/68`.

**Figure that moved:** `profile-selftest=65/65` → `68/68` (WR-01's one case + WR-02's two), with
`data/expected/profile-selftests-count.ids` recomputed from the inventory
(`awk '!/^#/ && NF' data/expected/profile-selftests.ids | wc -l` → `68`) in each fix's own commit
(`selftests 65` → `66` → `68`). The toy tree's inventory and pin (27) are untouched: the sweep limb prints
`not-asserted` there because the toy ledger is declared `rows 0`.

## WR-03 — `history-scan=full scanned=` was a printed figure nothing compared (fixed)

**What changed.** The full mode now makes the same two-substrate join the incremental limb makes:
`hfull_n` (`git rev-list --all | wc -l`) is compared with the scanner's own
`-- hygiene pass mode=history commits=<n>`, and a disagreement prints
`history-scan-refused: scanned (<n>, the scanner said <m>) (disagree)` and exits 1. It prints **no**
`history-scan=full` line on a disagreement — the range limb's shape, so a refusal never sits beside a
number that reads as arithmetic. The `--history` header block now documents the `history-scan=full`
shape, which was absent.

**Proof, and why no tree-shaped stand-in exists.** The join is a comparison of two substrates that both
come from `git rev-list --all`; a divergence between them is a **code** divergence, not a tree shape, so
the negative control perturbs one substrate. On a throwaway two-commit root carrying the tracked tree:

```
history-scan=full scanned=2 new=0                     # rc 0, both substrates say 2
```

with `hfull_n`'s command perturbed to `git rev-list --all --max-count=1` (a one-line temporary edit,
restored immediately):

```
history-scan-refused: scanned (1, the scanner said 2) (disagree)     # rc 1, and no full line
```

The `sed` expressions parse both the full and the range pass-line shapes (checked against synthetic
`commits=1067` and `commits=7 since=e7db6980` lines).

## WR-04 — the header quoted the superseded 5,114 cpu-s (fixed)

**What changed.** `tools/release-readiness.sh`'s `--history` header now says the full scan costs
**6,927.64** local cpu-s, measured over 1,063 commits at `e7db6980`, and names its carrier
(`data/expected/hygiene-history-pinned.ids`, where the `/usr/bin/time -p` command and the 796.47 s wall
are recorded). 5,114 is marked as the v0.6.0 close's measurement of a shorter history, superseded rather
than quoted. `GUARDRAILS-v0.7` W28 still cites 5,114 as a frozen citation and was not edited.

*Proof:* `grep -n '6,927.64' tools/release-readiness.sh` names the line; the figure itself recomputes
from the pin's block (`user 6,615.00 + sys 312.64 = 6,927.64`).

## Figures that moved, and figures that did not

| figure | before | after | recomputed from |
|---|---|---|---|
| `selftest N/N` (readiness) | `10/10` | `11/11` | `sh tools/release-readiness.sh --selftest` last line |
| `profile-selftest=` | `65/65` | `68/68` | the profile step's pass line |
| `data/expected/profile-selftests-count.ids` | `selftests 65` | `selftests 68` | `awk '!/^#/ && NF' data/expected/profile-selftests.ids \| wc -l` |
| `profile-sweep-count.ids` (`sweep`/`families`/`measured`/`differed`) | 29/3/29/0 | 29/3/29/0 | the four documented `awk` recipes; **unmoved** |
| `gates=` / `lines=` | 169 / 499 | 169 / 499 | `data/expected/important-gates-count.ids`; **unmoved** (no registry row added) |
| `steps=` / `faults=` / `goldens=` | 38 / 238 / 29 | 38 / 238 / 29 | the gate pass line; **unmoved** |

## Verification run

`sh tools/release-readiness.sh --selftest` → `selftest 11/11`, eleven `ok` lines, exit 0.
`sh tools/check/steps/profile.sh` (with a real FILELIST) → `profile-selftest=68/68`, `sweep=29`, no
`-- FAIL` line, exit 0.
`sh tools/hygiene.sh --history --since e7db6980` → `-- hygiene pass mode=history commits=4
since=e7db6980`, no finding, exit 0.
`sh -n` and `dash -n` clean on `tools/hygiene.sh`, `tools/release-readiness.sh`,
`tools/check/steps/profile.sh`, `tools/check/steps/release-assets.sh`.

Gates and the verbatim pass line follow in the appended section below.

## The gate

Both shells were run on the tree this report is committed to (`sh tools/gate.sh`, then
`dash tools/gate.sh`), each exit 0, and their pass lines are byte-identical. Verbatim:

```
gate: PASS steps=38/38 controls=420/420 api-calls=19 api-statuses=15 api-rows=61 pinned-defines=120 cc=AppleClang c-presets=2 fault-runs=238 core-imports=7 purity-selftest=7/7 ctest-runs=2 ci-runs=129 ci-uses=2 ci-workflows=2 ci-summary-selftest=11/11 claims=29 provisional=28 handoffs=9 cp1610-rows=74 patterns=1024 unclaimed=0 ambiguous=0 coincidences=1 agree=71 resolved=3 vectors=412 source=291 policy=121 rows-pending=0 policies-pending=0 bus-figure-pages=35 blind-files=12 second-read=12/12 scanned=857 waived=0 discrepancies=110 pending-resolvers=20 open=101 d10-items=47 exit-negative=6/6 exit-negative-derived=110/20/101 discrepancies-selftest=2/2 faults=238/238 tracked=3320 binaries-listed=0 rights-pinned=4/4 terms=9 doc-files=67 profile-keys=155 goldens=29 reports=31 host-dependent=3 release-only=2 mode=tree hygiene-files=3320 hygiene-selftest=3/3 history-commits=1 gates=169 lines=499 input-rows=31 input-policies=11 input-profile-fields=31 files=3320 listings=7 listing-words=1386 manifests=11 effective-yes=8 effective-no=3 rights=21 rights-cleared=1 literal-rows=80 views=2 dump-lines=160 prefix-files=11 archive=members public-symbols=19 defined=141 hdr-alone=10/10 consumer-lines=164 cxx-link=ok pkg-selftest=22/22 records=155 fields=155 unknown-fields=48 classified=48 inert-gated=5 inert-adjudicated=1 policy-refused=13 measurable=29 deferred=0 deferred-named=19 lookup-rows=48 predicted=29 partition=48/48 inert-keys=6 policy-rows=13/13 inert-reads=0 class-join=48/48 discharge-rows=21 discharge-resolved=11/11 debt-sources=2 debt-rows=7 profile-selftest=68/68 covered=4/4 live=29 measured=29 differed=0 unmeasured=0 canary=not-run class-vocab=5 deferral-vocab=4 applicable-vocab=3 discharge-vocab=3 denotation=3/3 sweep=29 psg-rules=21 psg-vectors=120 psg-policies=12 release-selftest=14/14 runner-files=18 cases=14 sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 source-verdict-rows=9 prints-rule=0 ledger-ids=9/9 verdict-second-read=8/8 verdict-ids=9/9 verdict-columns=9/9 ledger-freeze=9/9 ledger-columns=9/9 rights-joined=9 fifo-refused=0 classes-covered=5/6 ledger-vocab=7/7 corpus-no=6 forms=10 stic-read-rows=8 stic-read-agree=7 stic-read-resolved=1 sources-selftest=57/57 state-rows=88 state-cuts=18 tests-expected=5126 tests-executed=5120 tests-skipped=6 tests-missing=0 docs=68 claim-refs=27 stic-rules=67 stic-rows=64 video-frames=26 video-hash-ties=18 video-frame-pairs=9 tags=10 tiers=8
```

The three figures this report's fixes could have moved are unmoved: `steps=38/38`, `faults=238/238`,
`goldens=29`. `gates=169 lines=499` are unmoved too (no registry row was added; the new refusal is a
shape of the sweep limb, whose `profile-sweep` gate name already exists). The two figures that DID move
are the ones this report records: `profile-selftest=68/68` and `release-selftest=14/14` (the release
selftest's case count is its inventory's, unchanged; the readiness script it runs now prints `11/11`).

`sh` and `dash` pass lines are byte-identical (`cmp` clean), so no figure depends on the shell.

---

_Fixed: 2026-11-30_
_Fixer: Claude (gsd-code-fixer)_
_Iteration: 1_
