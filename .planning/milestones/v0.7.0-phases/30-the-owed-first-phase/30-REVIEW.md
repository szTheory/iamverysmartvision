---
phase: 30-the-owed-first-phase
reviewed: 2026-11-30T12:10:00Z
depth: standard
files_reviewed: 9
files_reviewed_list:
  - tools/check/profile-sweep.cmake
  - tools/check/steps/profile.sh
  - tools/hygiene.sh
  - tools/release-readiness.sh
  - tools/check/steps/release-assets.sh
  - data/expected/profile-sweep.ids
  - data/expected/profile-sweep-count.ids
  - data/expected/hygiene-history-pinned.ids
  - data/expected/important-gates-excluded.ids
findings:
  critical: 1
  warning: 4
  info: 5
  total: 10
status: issues_found
---

# Phase 30: Code Review Report

**Reviewed:** 2026-11-30
**Depth:** standard
**Files Reviewed:** 9
**Status:** issues_found

## Summary

Both limbs work on the real tree: `tools/check/profile-sweep.cmake` accepts the committed census
(`-- profile-sweep families=3 measured=29 differed=0`, `sweep=29`) and refuses every mutation I
constructed (short table, extra row, changed cell, blanked cell, removed member column, changed member
token, absent table, absent/stale/partial count pin, FIFO and directory at every pinned path — each a
named refusal in under a second, no hang). `sh tools/release-readiness.sh --history-incremental`
returns `history-scan=incremental baseline=e7db698000 scanned=4 new=0` in 3.2 s, and
`--selftest` prints `selftest 10/10`. All four shell files are `sh -n` **and** `dash -n` clean. Every
figure the two SUMMARYs claim recomputes: `gates=169 lines=499`, `profile-selftest=65/65`,
`selftests 65`, the 22 toy mirrors (`_good` 59/63, `bad-req-*` 59/64, `req-uncovered-*` 59/62, 58/62,
`count-stale` `(printed 62, expected 63)`), `important-gates-excluded.ids` = 14 rows (the comment says
fourteen), the pin's 26 pairs down from 28 with both retired shas absent from the object database, and
the four documented `profile-sweep-count.ids` recompute commands all reproduce the pin exactly.

One defect is a BLOCKER and it is in the phase's headline mechanism: `hygiene.sh --history --since`
does **not** scope two of its five rules to the range, so the "incremental" limb reports findings from
commits it never counted, and the phase record misreads its own output as a result. Four warnings and
five info items follow; two of the warnings are the write-before-validate ordering in the sweep's one
generation path and a refusal that names the wrong condition.

## Critical Issues

### CR-01: `--history --since` is not a range scan — the identity and binary-name rules still read every ref

**File:** `tools/hygiene.sh:385`, `tools/hygiene.sh:391` (range selected at `:336`, `:338`)

**Issue:** `--since` narrows exactly one thing: `$tmp/commits` (`git rev-list "$since..HEAD"`). The two
post-loop rules ignore it and keep their full-history form:

```sh
git log --all --format='%ae%n%ce' > "$tmp/idents.raw"      # line 385 — every ref
git log --all --name-only --format= > "$tmp/names.raw"     # line 391 — every ref
```

So `--since` mode scans `<baseline>..HEAD` for three rules (home path, secret, message) and **all refs**
for two (identity, binary-name). W28's rule text — "a later scan covers only `<baseline>..HEAD`, so
every commit is scanned exactly once" — is therefore false for this mode, and
`history-scan=incremental ... scanned=<n> new=<k>` mixes a range commit count with an all-refs finding
set.

*Exploit / failure it enables (demonstrated on a scratch repository):* an orphan-branch commit outside
the range and not an ancestor of HEAD, carrying a non-noreply author and a `.env` file, makes a
boundary run on a **two-commit clean range** print

```
NEW FINDING: hygiene-identity identity-not-noreply
NEW FINDING: hygiene-history-binary .env
history findings: 2 (accepted 0, new 2)
history-scan=incremental baseline=be6d1d3f80 scanned=2 new=2
```

and exit 1. The range holds no such commit (`git rev-list --count "$C1..HEAD"` = 2, both clean), so the
limb fails a clean boundary and attributes another ref's leak to the range. The reverse also holds: the
identity/binary rules re-read 1,067 commits on every boundary run, which is why the "cheap" limb still
costs 28 s of user CPU for a 4-commit range.

*The real tree shows the same thing, and the phase record misreads it.* `git log e7db6980..HEAD
--format='%ae%n%ce'` is exactly `szTheory@users.noreply.github.com` (allowed by `EMAIL_OK`), i.e. the
range has **no** identity finding; the `gsd@local` identity that `--since` reports exists only outside
the range. `30-02-SUMMARY.md` reads the run as "the range's only finding is the repository-wide
`hygiene-identity` row" — the row is not the range's, and it is the leak that put it there.

**Fix:** scope both rules to the same commit set the rest of the scan uses. In the `have_since` branch
(`tools/hygiene.sh:336`) set a range argument once and use it for all four git reads:

```sh
if [ "$have_since" -eq 1 ]; then rng="$since..HEAD"; else rng=--all; fi
...
git log $rng --format='%ae%n%ce' > "$tmp/idents.raw"
git log $rng --name-only --format= > "$tmp/names.raw"
```

(an unquoted `$rng` is safe here: both values are literals the script itself builds). Then add one
stand-in to `--selftest`'s six: a scratch repo with a planted identity/`.env` commit on a **side
branch** and a clean range, asserting `new=0` — the case that would have caught this.

## Warnings

### WR-01: the one generation path writes the table and its count pin *before* it checks for failures

**File:** `tools/check/profile-sweep.cmake:441-447`

**Issue:** `file(WRITE)` of both generated files happens first; only afterwards is
`GATE_FAILURES` counted and `FATAL_ERROR` raised. A run that has already recorded refusals therefore
still produces artifacts, and the pair it produces is **self-consistent** (the count pin is computed
from the same truncated row list as the table). That is precisely the hazard the file's own header says
the separate `-DOUT` invocation exists to prevent — "Writing and comparing in one invocation would let a
wrong regeneration bless itself (T-30-02)" — re-created one level down, at the file.

*Failure it enables (demonstrated):* with `data/profiles/predictions/memmap.cart_span.json` moved away,

```
-- FAIL profile-sweep-prediction: memmap.cart_span (no prediction file)
sweep=28 families=3 measured=28 differed=0
CMake Error ... profile-sweep: 1 failure(s)      (exit 1)
$ ls $OUT   -> profile-sweep.ids (28 rows), profile-sweep-count.ids (`sweep 28`)
```

The documented recovery ("regenerate with the `-DOUT` path and move the file in") then moves in a
28-row table whose own pin says 28 — a short table that agrees with itself, which is exactly the shape
`sweep-stale-missing` exists to make reachable.

**Fix:** move the failure check above the writes (and above `file(MAKE_DIRECTORY)`), so a refusing run
writes nothing:

```cmake
get_property(gen_failures GLOBAL PROPERTY GATE_FAILURES)
list(LENGTH gen_failures gen_nf)
if(gen_nf GREATER 0)
  message(FATAL_ERROR "profile-sweep: ${gen_nf} failure(s); nothing written")
endif()
file(MAKE_DIRECTORY "${OUT}")
file(WRITE "${OUT}/profile-sweep.ids" "${sw_text}")
...
```

### WR-02: a present-but-unreadable file is refused as "no prediction file", and reads as `not-measured`

**File:** `tools/check/profile-sweep.cmake:141-157` (`sw_state`), used at `:226-232` and `:295`

**Issue:** CMake's `EXISTS` returns **false** for a path the process cannot read (`cmake -P` probe:
`EXISTS=no` for a `chmod 000` file; `file(SIZE)` on it is a fatal "requested of path that is not
readable", so `EXISTS` is the only thing keeping that abort away). `sw_state` therefore collapses
"absent" and "present but unreadable" into `missing`, and the header documents only two non-regular
shapes (`missing`, `not a regular file`) — while the project's W21 wording, and
`tools/release-readiness.sh:120-123`'s own comment, name three ("absent, **unreadable** or not a
regular file").

*Failure it enables (demonstrated):* `chmod 000 data/profiles/predictions/memmap.cart_span.json` prints
`-- FAIL profile-sweep-prediction: memmap.cart_span (no prediction file)` — a false statement about the
tree, which sends a reader looking for a deleted file instead of a permissions/ACL problem. The same
collapse on the measurement side (`chmod 000` on a measurement) makes the field's cell read
`not-measured` and produces `memmap.cart_span/3 (printed not-measured, expected measured)` — a
diagnosis of a stale table for what is an unreadable file; combined with WR-01 it writes a table
claiming `not-measured`.

**Fix:** probe readability explicitly before `file(READ)`, so the shape has its own name:

```cmake
execute_process(COMMAND test -r "${ROOT}/${rel}" RESULT_VARIABLE unr)
if(NOT unr EQUAL 0)
  set(${out} "unreadable" PARENT_SCOPE)   # -> "<field> (not readable)" refusal
  return()
endif()
```

and add `unreadable` to the header's shape list plus one selftest case.

### WR-03: `history-scan=full scanned=` is a printed figure nothing compares

**File:** `tools/release-readiness.sh:681-688`

**Issue:** the full-scan path computes `hfull_n=$(git rev-list --all | wc -l)` and prints it as
`scanned=`, but never compares it to what the scanner says it read — the scanner prints its own
`-- hygiene pass mode=history commits=<n>`, and the incremental limb *does* assert that equality
(`:194-197`, the T-30-13 join). Two runs of the same arithmetic exist, one joined and one not.

*Failure it enables:* if the scanner's commit selection and `git rev-list --all` ever diverge (a ref
excluded, a replace ref, a shallow boundary, or a later change to hygiene's own selection), the full
line still prints a plausible `scanned=<n>` beside a `new=<k>` counted from a different set, and the
release check reads as arithmetic when it is two numbers side by side. This is the F-05 shape the
phase's own `profile-sweep-count.ids` header calls out ("a printed figure nothing compares").

**Fix:** reuse the incremental limb's join:

```sh
hfull_hc=$(sed -n 's/^-- hygiene pass mode=history commits=\([0-9][0-9]*\).*$/\1/p' "$tmp/hist.out")
if [ -n "$hfull_hc" ] && [ "$hfull_hc" != "$hfull_n" ]; then
  printf 'history-scan-refused: scanned (%s, the scanner said %s) (disagree)\n' "$hfull_n" "$hfull_hc"
  rc=1
fi
```

and document the `history-scan=full` shape in the `--history` header block (it is absent there; only
`incremental`/`empty` are documented, at `:31-34`).

### WR-04: the stale 5,114 cpu-s figure is quoted in the same commit that recomputes 6,927.64

**File:** `tools/release-readiness.sh:38`

**Issue:** "the full scan costs 5,114 local cpu-s and the container is history-blind". The same commit
records, in `data/expected/hygiene-history-pinned.ids:79-82`, that the scan it actually ran cost
**6,927.64 s cpu** (796.47 s wall, user 6,615.00 + sys 312.64) over 1,063 commits, and says so
explicitly: "the guardrail's quoted 5,114 local cpu-s is the v0.6.0 close's measurement of a shorter
history; the figure that holds here is the one above, recomputed rather than quoted."

*Failure it enables:* a reader who takes the tool's own header as current under-prices the next full
scan by 26%, in a milestone whose guardrails say "Recompute every figure; never quote one". The figure
is a bare number with no version attached, so nothing marks it as superseded. (`GUARDRAILS-v0.7.md`
W28 still cites 5,114, but that row is a frozen citation; the header is live text.)

**Fix:** replace with the recomputed figure and name its carrier, e.g. "the full scan costs 6,927.64
local cpu-s (measured, `data/expected/hygiene-history-pinned.ids`) and the container is history-blind",
or drop the number from the header entirely.

## Info

### IN-01: the header says `scanned=` and `new=` are "asserted equal" — no such comparison exists

**File:** `tools/release-readiness.sh:31-34` and `:113-116`

**Issue:** both blocks read "`scanned=` is the range's own commit count and `new=` is the figure the
`history findings:` prose line carries, asserted equal before either is printed (T-30-13)". No
comparison of those two values exists anywhere in the script — and none should: they are different
quantities (commits read vs new findings). What *is* asserted equal (`:194-197`) is the scanner's
`commits=` against the limb's `rev-list --count`. Read literally, the sentence describes a check whose
implementation would be a bug, in a file whose whole idiom is that a claim names its mechanism.

**Fix:** "…`new=` is the figure the prose line carries, and `scanned=` is asserted equal to the
scanner's own `commits=` before either is printed (T-30-13)".

### IN-02: the comment says the pin-shape refusals fire first; the dirty-tree refusal fires first

**File:** `tools/release-readiness.sh:518-527`

**Issue:** the comment states "the limb's own pin-shape refusals are pure file tests and must fire
first (they are what a boundary check reports)", but the dirty-tree refusal at `:525` runs before
`history_incremental` is ever called.

*Demonstrated:* a repository with one dirty tracked file **and** a blank `scanned-through=` line prints
`release-readiness: refused: tracked files differ from HEAD ...` (exit 2) instead of
`history-scan-refused: scanned-through (blank)` (exit 1); with `--allow-dirty` the pin refusal appears.
Both refuse, so this is a diagnosis defect, not a hole.

**Fix:** either move the dirty check below the pin-shape proof, or reword the comment to say the dirty
check is a courtesy that precedes the pin proof.

### IN-03: two mechanisms in the range limb have no committed stand-in

**File:** `tools/release-readiness.sh:194-197` (`scanned (...) (disagree)`), `:169-178` (scanner
`since=`)

**Issue:** the `disagree` refusal is reachable only if the scanner and the limb read different commit
sets; none of the six history-range cases constructs that, so it has never been shown able to fail. And
`hygiene.sh` now prints `since=<10-hex>` (`tools/hygiene.sh:420`), a free second substrate the limb
never compares — a scan of the wrong baseline would pass both proofs and the count join.

**Fix:** one case that points `--since` at a different baseline than the pin (e.g. a pin naming the
parent of the sha the range actually starts at) and asserts the refusal; plus compare
`since=` to `_hi_short`.

### IN-04: the `sweep=` emptiness guard cannot fire

**File:** `tools/check/steps/profile.sh:486-487`

**Issue:** `sw=$(awk ... 2> /dev/null | wc -l | tr -d ' ')` always yields a digit string, so
`[ -n "$sw" ] || { sw=not-asserted; rc=1; }` is dead: `wc -l` prints `0` for an absent file and
`2> /dev/null` discards awk's diagnostic. The comment presents the guard as the reason `sweep=` is
"exit 1 rather than an empty comparison", which it does not provide. The visible consequence is nil
today — `[ "$rc" -eq 0 ] || exit 1` at `:2781` precedes the pass line, so a missing table (already
refused by the cmake limb as `profile-sweep-inventory-missing`) never reaches the line — but the guard
is a refusal that cannot be reached.

**Fix:** replace with a real file test:

```sh
if [ -f "$ROOT/data/expected/profile-sweep.ids" ]; then
  sw=$(awk '!/^#/ && NF' "$ROOT/data/expected/profile-sweep.ids" | wc -l | tr -d ' ')
else
  sw=not-asserted; rc=1
fi
```

### IN-05: the anti-deletion comment names the wrong failing line

**File:** `tools/check/steps/release-assets.sh:47`

**Issue:** "a deleted case makes the tail 9/9 and the step refuses". The denominator is the literal in
`printf 'selftest %s/10\n'` (`tools/release-readiness.sh:450`), so a deleted case prints `selftest
9/10`; the step's whole-string assertion still refuses, so the guard holds — only the mechanism
described is wrong, in a comment that exists to explain why the literal is on both sides.

**Fix:** "a deleted case makes the tail `9/10` (the denominator is a literal, not a count) and the step
refuses".

## Observations (not findings — nothing to fix unless a later phase wants to)

- **OBS-1** Every boundary run prints 25 `NOTE: pinned pair not found in this run` lines: the range's
  finding set is compared with a full-history pin by the shared `history_compare`. `30-02-SUMMARY.md`
  records this as unchanged behaviour by design. It is noise on a green run, not a defect.
- **OBS-2** `measured=` now carries two substrates under one spelling: the sweep line/table column
  (a reading of the committed table) and the pass line's Phase 27 figure (`$tmp/measurable.ids` plus
  the measurements directory). They are numerically equal (29) and computed differently, which is the
  good direction, but the header argues the `moved`-vs-`differed` case and not this one.
- **OBS-3** `hygiene-history-pinned.ids:80` states 1,063 commits at `e7db6980`; `git rev-list --all` is
  1,067 now, consistent with the four commits landed since. The historical figure itself cannot be
  re-derived from the current object database, so it stands as recorded, not verified.
- **OBS-4** A *relative* `IVS_READINESS_ROOT` is resolved after `cd "$root"`, so `$_hi_root` is then
  relative to itself and the pin is reported `(not a regular file)`. Test-hook-only; it fails closed
  with a misleading name.
- **OBS-5** The sweep's `-DOUT` has no refusal for a destination inside `data/profiles/` or the tree
  root (the variant generator has one, R10/M-3). Not exploitable here: it writes only the two fixed
  names, and the gate never passes `OUT`.

## Verified (evidence produced during this review)

| claim | how it was checked | result |
|---|---|---|
| sweep accepts the real census | `cmake -DCLASSES=<kind's own 48-row derivation> -P profile-sweep.cmake` | `families=3 measured=29 differed=0`, rc 0 |
| every refusal fires | nine constructed wrong trees (short table, extra row, changed cell, blanked cell, 4-cell row, changed member, absent table, absent/partial/stale pin, changed family) | each named refusal printed, rc 1 |
| W21 stat-before-open | FIFO and directory at the table, the count pin, a prediction, `CLASSES` | named refusal, ≤ 0.02 s, no hang |
| count pin recomputes | the four documented `awk` recipes in `profile-sweep-count.ids` | 29 / 3 / 29 / 0 = the pin |
| registry and mirrors | `awk` over the real registry and the five sampled toy overlays | 169 / 499; 59/63, 59/64, 59/62, 58/62, `(printed 62, expected 63)` |
| `selftest 10/10` | `sh tools/release-readiness.sh --selftest` | ten `ok`, `selftest 10/10`, 1.0 s |
| the limb on the real tree | `sh tools/release-readiness.sh --history-incremental` | `scanned=4 new=0`, exit 0, 3.2 s |
| pin integrity | pair count, retired shas, `scanned-through` shape | 26 pairs (28 before), both shas absent, one single-field line |
| shell cleanliness | `sh -n` and `dash -n` on all four scripts | clean |

---

_Reviewed: 2026-11-30_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: standard_
