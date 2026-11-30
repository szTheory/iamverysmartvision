---
phase: 27-the-measured-set
reviewed: 2026-11-30T12:00:00Z
depth: deep
files_reviewed: 16
files_reviewed_list:
  - cmake/IvsProfileVariant.cmake
  - tests/profile/profile_variant.cmake
  - tests/profile/profile_variant_probe.c
  - tests/profile/profile_variant_members.h
  - tests/CMakeLists.txt
  - core/src/memmap/memsys.c
  - core/src/memmap/memsys.h
  - tools/check/steps/profile.sh
  - data/expected/profile-variant-canary.ids
  - data/expected/profile-live.ids
  - data/expected/profile-live-count.ids
  - data/expected/profile-deviations.ids
  - data/expected/profile-measurements-open.ids
  - data/expected/profile-selftests.ids
  - data/expected/important-gates.ids
  - data/expected/important-gates-count.ids
findings:
  high: 3
  medium: 6
  low: 6
  total: 15
status: findings
---

# Phase 27: Code Review Report

**Reviewed:** 2026-11-30
**Depth:** deep
**Files Reviewed:** 16 primary, plus 29 `data/profiles/measurements/*.json`, 29
`data/expected/profile-measurement-logs/*.log`, the eleven toy `important-gates*.ids` mirrors and
`_good`'s four new `profile-*` pins (all read, counted or executed)
**Status:** findings

## Summary

The variant mechanism is real work and most of it holds up. `data/profiles/` gained exactly
`measurements/` and no profile file (I12 held: `git diff --name-only 923aab39..HEAD -- data/profiles/`
shows only `data/profiles/measurements/`), no tag, digest, snapshot literal or golden moved, the 29
measurement rows are byte-reproducible from the 29 committed logs (I re-derived every
`field`→`observed` pair from the log whose `variant=` names that field's own variant and got zero
mismatches), the 29 `profile-live.ids` rows reproduce from those same logs' `live=1` rows
(field *and* member columns identical), the `truncated=4` claim is arithmetically true (the prefix is
33 bytes, the cap 30, and exactly four slugs overrun it), `gates=167`/`lines=462`/`controls=420`
recompute from the tree, and the toy mirrors move by exactly +1 gate name and +1 line each with the
`important-gates-count-stale` EXPECT literal moving both sides so its difference stays 1. The step
passes on the real tree, on `_good`, and on a scratch copy; every new shell and C reader I probed
stats before it opens (W21) except the one generator script noted in M-2.

What does not hold up is concentrated in the three places where a figure is claimed to have two
sources, or a refusal is claimed to be proved:

* `live` is documented in three files as an AND of two independent substrates. For the seven
  `ivs_profiles.inc` rows the first substrate is a **constant 1**, so those rows are single-substrate.
  I proved it by generating a root with two variants, neither of which touches the memory map, and
  showing the collected pieces differ anyway (H-1).
* Sixteen new refusal tokens ship with no committed stand-in and no recorded accepted gap, and the
  registry row that claims the deviation pin is proved "in BOTH directions" is exercised in one
  direction only — the case was deliberately edited to avoid the other (H-2).
* In the `run` state a probe row with no `live=` token at all is read as **agreement**. I ran the step
  with the canary flipped to `run` and a stand-in probe whose row omits `live=`: it printed
  `-- profile pass ... live=29 ... canary=run` at rc 0 with nothing compared (H-3).

Everything below is read-only review output; nothing was fixed and no source file was modified. The
tree is clean (`git status --porcelain` empty) and every scratch tree this review made was removed.

---

## High

### H-1: `live`'s "second substrate" is a constant for the seven `ivs_profiles.inc` rows, so the documented two-substrate verdict is one substrate there

**File:** `tests/profile/profile_variant_probe.c:508-511`, `data/expected/profile-live.ids:24-26`,
`tests/profile/profile_variant_members.h:35-40`, `.planning/phases/27-the-measured-set/27-04-SUMMARY.md:120-123`

**Issue.** The verdict is

```c
int pieces_differ = (strcmp(vpieces, bpieces) != 0) ? 1 : 0;
int tokens_differ = (strcmp(vt, bt) != 0) ? 1 : 0;
int live = (pieces_differ != 0 && tokens_differ != 0) ? 1 : 0;
```

and `pv_collect_pieces` gathers every brace-balanced line carrying `/* <id> */`. In
`ivs_profiles.inc` the only marked pieces are the `ivs_mm_devices` row and the four
`ivs_mm_rd_region` / `ivs_mm_wr_region` / `ivs_mm_hook_rd` / `ivs_mm_hook_wr` blocks. Those blocks
encode a **root-global region index** per granule (`cmake/IvsMemmapTable.cmake:601,715` emit
`{ /* <pid> */` over `ivs_mm_regions` that is `14 × profile_index` long), so any two profiles in the
same root necessarily have different indices.

The comment at `profile_variant_probe.c:170-178` says the same-include rule was chosen *because* the
region counter makes a cross-file comparison differ "for a reason that has nothing to do with the
mutation". Staying inside one include does not fix it: the two profiles are at different indices in
that one include.

**Measured.** I generated two variant roots with `cmake/IvsProfileVariant.cmake` and replayed
`pv_collect_pieces` exactly:

```
root with cpu.interrupt_accept_clears_intff + stic.bus.count (neither touches the memory map):
  variant1 (cpu.intff)      vs base : DIFFER
  variant2 (stic.bus.count) vs base : DIFFER
  variant1                  vs variant2 : DIFFER
```

and the diff is only the marker id and the region indices (`12u → 26u`, `8u → 22u`, `7u → 21u`,
`6u → 20u`, `13u → 27u` — exactly `+14`, one profile's worth of regions).

**Consequence.** For `cpu.interrupt_accept_clears_intff`, `memmap.cart_span`, `memmap.undriven_read`
and the four `memmap.device.*` rows — 7 of the 29 — `live ≡ tokens_differ`. The claim "1 only when
BOTH substrates moved" in `data/expected/profile-live.ids:24-26`, in
`tests/profile/profile_variant_members.h` and in `27-04-SUMMARY.md` ("`live=1` only when BOTH
substrates moved") is false for those rows, and W20's independent liveness witness does not exist
there. The verdict itself is still sound (a dropped mutation makes `tokens_differ` 0), so this is not
a false pass — it is a false *mechanism claim* plus a substrate that can never fail.

**Fix.** Either drop the claim, or make the piece comparison honest. Cheapest sound form: compare the
pieces with the region-index numbers normalised (the variant's and the base's region base subtracted),
or restrict `pv_collect_pieces` to the piece a row's field can actually move (the device row for the
four fills, the registry row — which needs a marker from `cmake/IvsMemmapTable.cmake` — for
`registry_row.*`/`span_row.*`/`device_row.fill`). Then re-derive `live` for those seven rows and
recompute `profile-live-count.ids` in the same commit (A10).

---

### H-2: sixteen new refusal tokens have no stand-in, and the registry row that claims to prove `profile-deviations-stale` in both directions proves one

**File:** `tools/check/steps/profile.sh:340-660`, `data/expected/profile-selftests.ids:84-102`,
`data/expected/important-gates.ids:1036-1040`

**Issue.** The phase ships these new refusal branches and nothing exercises any of them — no
`profile-selftests.ids` case, no `tools/check/controls/` directory, and no recorded accepted gap:

| token | proven by |
|---|---|
| `profile-variant-canary: (missing)` / `(not a regular file)` / `<n> fields` / `<line>` | nothing |
| `profile-variant-canary-reason: <field> (absent)` | nothing |
| `profile-variant-canary-base: <variant-id>` | nothing |
| `profile-variant-not-live: <variant-id> (probe absent)` | nothing |
| `profile-live-inventory-missing: <path>` | nothing |
| `profile-live-count-stale: <token>` | nothing |
| `profile-deviations-stale: no pin` | nothing |
| `profile-deviations-stale: differed` | nothing (see below) |
| `profile-measured-directory` / `-entry` / `-exceeds` | nothing |
| `profile-variant-canary-state: <field>/<token>` | nothing (I confirmed it fires) |
| `profile-variant-covered-include: <path>` | nothing (I confirmed it fires) |

Only `profile-variant-covered: <n>/4`, `profile-variant-not-live: <vid>/<member>` and
`profile-variant-member-absent` have a committed stand-in.

Worse, the one case that *could* prove `profile-deviations-stale: differed` was edited to avoid it.
`predictions-differ-one` produces `differed=1`; the base fixture declares `rows 0`; the pair therefore
refuses. The case now writes `rows 1` first (`profile.sh:1393-1398`) precisely so it passes, and
`important-gates.ids:1027-1032` then claims of that row:

> THE DEVIATION PIN's stand-in (W19/A10): a difference that is RECORDED is legal and one that is not is
> refused, in BOTH directions.

Only the legal direction is exercised. I verified the refusal is reachable and correctly ordered — set
`data/profiles/measurements/stic.bus.count.json`'s `observed` to `bus_count=99`, leave `rows 0`, and
the step prints exactly `-- FAIL profile-deviations-stale: differed (printed 1, expected 0)` as the
only failure — so a stand-in costs one case, not a mechanism.

This is the phase's own bar, not an outside one: GUARDRAILS §4.1 ("every new check has its three
artifacts"), I7 (every stand-in committed), W19 ("the falsifier's stand-in is a pair") and lesson 20
("a check that cannot fail proves nothing"). Phase 25 handled the same situation by recording five
branches as ACCEPTED gaps; nothing here is recorded.

**Fix.** Add `variant-deviation-unrecorded` (a `predictions-differ-one` clone that leaves
`profile-deviations.ids` at `rows 0` and expects `profile-deviations-stale: differed`), plus cases for
`profile-live-count-stale`, `profile-live-inventory-missing` and `profile-variant-canary-state:
<field>/(blank)` — all four are cheap clones of existing fixtures — and either add cases or an
explicit `ACCEPTED-DEBT` row for the remaining canary-shape and measured-limb tokens. Then correct
`important-gates.ids:1027-1032` to say what the row actually proves.

---

### H-3: a probe row with no `live=` token is read as agreement — `canary=run live=29` prints green with nothing compared

**File:** `tools/check/steps/profile.sh:485-492`

**Issue.**

```sh
elif [ -n "$pv_probe_live" ] && [ "$pv_probe_live" != "$pv_pinlive" ]; then
  printf -- '-- FAIL profile-variant-not-live: %s/%s\n' "$pv_canary_vid" "$pv_member"
```

`pv_probe_live` is empty when the probe's row for the pinned field carries no `live=` token. The
`[ -n ]` then short-circuits the refusal and the run continues with
`pv_canary_live=${pv_probe_live:-not-asserted}`. A blank is read as agreement, which is exactly what
W23 forbids.

**Measured.** On a scratch copy with the canary flipped to `run` and a stand-in probe at
`build/dev/tests/ivs_pv_probe_canary` whose matching row omits `live=`:

```
-- profile-variant covered=4/4 live=1 canary-live=not-asserted canary=intv-2609-ntsc-family-p1-variant-video-mob-line-sample
-- profile pass ... profile-selftest=27/27 covered=4/4 live=29 measured=29 differed=0 unmeasured=0 canary=run ...
rc=0
```

Nothing was compared, and the pass line says `canary=run` beside `live=29`. The comparison that
`profile-variant-not-live` exists for never ran.

**Fix.** Require the token, the way `covered=` is required four lines above:

```sh
elif [ -z "$pv_probe_live" ]; then
  printf -- '-- FAIL profile-variant-not-live: %s/%s (no live token)\n' "$pv_canary_vid" "$pv_member"
  rc=1
elif [ "$pv_probe_live" != "$pv_pinlive" ]; then
```

---

## Medium

### M-1: the measured limb reads the measurement `field` with a line-anchored `sed`, so `measured` depends on formatting and can count a different field than the falsifier did

**File:** `tools/check/steps/profile.sh:625-633`

**Issue.** The falsifier parses the same directory with `string(JSON ... GET field)`
(`tools/check/profile-predictions.cmake:434-440`). The step parses it with

```sh
x_field=$(sed -n 's/^[[:blank:]]*"field":[[:blank:]]*"\([^"]*\)".*/\1/p' "$x_mf" | sed -n 1p)
```

which requires `"field"` to begin a line. Two divergences follow:

1. **False refusal.** A syntactically identical file written on one line is refused. Measured with
   `{"field": "stic.bus.count", "rows": [{"id": "-", "observed": "bus_count=12"}]}`:
   `-- FAIL profile-measured-entry: data/profiles/measurements/stic.bus.count.json (no field)` — while
   the falsifier accepted the same file and reported `compared=31 differed=0`.
2. **Silent wrong count.** `sed -n 1p` takes the *first* matching line anywhere in the file. A
   measurement whose `rows` array is written before a top-level `field` and whose rows carry their own
   `"field"` key would be attributed to the row's field, not the document's — `measured` then counts a
   field the falsifier did not measure, and the two figures on the same pass line disagree with nothing
   refusing.

**Fix.** Parse with the same tool the falsifier uses:

```sh
x_field=$(cmake -DJSON="$x_mf" -P "$CHECK_DIR/json-field.cmake" 2>/dev/null)
```

or, minimally, take the `field` of the JSON document via `string(JSON)` in a one-liner, and refuse by
name when it is absent rather than re-deriving it with `sed`. Add the one-line-JSON file as the
stand-in (it is also a cheap case for H-2).

---

### M-2: `cmake/IvsProfileVariant.cmake` opens the base profile and each prediction after an `EXISTS` test only, so a FIFO at either path hangs the generator

**File:** `cmake/IvsProfileVariant.cmake:86-92,181-186`

**Issue.** W21 requires a directory reader to stat before it opens and refuse a non-regular file by
name. The step (`profile.sh:349-356`) and the probe (`profile_variant_probe.c:113-124`) both do it
correctly. The generator script does not:

```cmake
if(NOT EXISTS "${pv_base_profile}")
  message(FATAL_ERROR "...base profile is missing")
endif()
file(READ "${pv_base_profile}" pv_base_doc)
```

`EXISTS` is true for a FIFO, and CMake's `file(READ)` opens with an `ifstream`, which blocks on a FIFO
with no writer — the exact failure W21's stand-in describes (`timeout 15` returning 124 with no
output). The same shape appears at the prediction read (`:181-186`) and, less certainly,
`file(COPY "${ROOT}/data/expected" ...)` at `:96`.

**Fix.**

```cmake
foreach(pv_path IN ITEMS "${pv_base_profile}" "${pv_prediction}")
  if(NOT EXISTS "${pv_path}")
    message(FATAL_ERROR "IvsProfileVariant: ${pv_path}: missing")
  endif()
  if(IS_DIRECTORY "${pv_path}")
    message(FATAL_ERROR "IvsProfileVariant: ${pv_path}: is a directory")
  endif()
  file(SIZE "${pv_path}" pv_sz)
  ...
endforeach()
```

CMake has no `IS_REGULAR`, so the reliable form is `file(SIZE)` plus `file(STRINGS ... LENGTH_MINIMUM 0)`
or a `-D`-driven `cmake -E` probe; the point is that a FIFO must produce a named refusal, not a hang.
`file(SIZE)` on a FIFO already returns 0, so refusing `pv_sz EQUAL 0` by name closes the base-profile
and prediction cases.

---

### M-3: `file(REMOVE_RECURSE "${OUT}")` runs before anything checks that `OUT` is a scratch root, and the script writes variant profiles under `${OUT}/data/profiles`

**File:** `cmake/IvsProfileVariant.cmake:94-97`

**Issue.** The script's own header states the rule it is the only writer of — "A variant profile never
enters `data/profiles/` (I12/W20.1/R10): every write is under OUT" — and it then removes `OUT`
recursively before validating it, and writes `${OUT}/data/profiles/*.json` into it. Nothing refuses
`-DOUT=<repo>/data/profiles`, `-DOUT=<repo>`, or `-DOUT=/`. A mistyped invocation deletes the target
tree, and the guardrail that is supposed to catch a variant in `data/profiles/` is a *printed*
`git diff --name-only` in a verify block, i.e. it runs after the damage.

The two in-tree callers pass `CMAKE_BINARY_DIR/...`, so this is not reachable from the committed
build; it is reachable from every hand invocation, and the census is a hand invocation.

**Fix.** Refuse by name before the removal:

```cmake
get_filename_component(pv_out_real "${OUT}" ABSOLUTE)
if(pv_out_real MATCHES "/data/profiles(/|$)" OR pv_out_real STREQUAL "${ROOT}" OR pv_out_real STREQUAL "/")
  message(FATAL_ERROR "IvsProfileVariant: OUT=${OUT} is not a scratch root")
endif()
```

and ideally require `OUT` to be under `${ROOT}/build` or under `$ENV{TMPDIR}`.

---

### M-4: `not-asserted` means two different things in the `run` state, and the pass line prints the pin's `live=29` beside `canary=run`

**File:** `tools/check/steps/profile.sh:66-68,500-501,600-604`

**Issue.** `canary-live=not-asserted` is printed both when the probe was never run (the `not-run`
state) and when the probe *did* run but its row carried no `live=` token (H-3's case). A reader cannot
tell the two apart, and the second case is a defect rather than a declaration.

Separately, in the `run` state the pass line prints `live=` from the **pin** (`x_live=$pv_live`, limb
(d)) while `canary=` says `run`. The header documents the split, but the pass line is the one line a
reader quotes, and `canary=run live=29` reads as "the canary ran and 29 rows are live" when the only
thing the run proved about the canary is on the *previous* line, as `canary-live=`.

**Fix.** Once H-3 is closed, `canary-live=not-asserted` in the `run` state becomes unreachable, which
is the cleanest resolution. For the pass line, print the probe's own figure when the state is `run`
(e.g. `live=<pin>` becomes `live=<pin>/<probe>`), or rename the token so the pass line cannot be
quoted as a canary measurement.

---

### M-5: the probe and its members header are compiled by no gate step, so a `-Werror` or API break in the 765 lines of reader expressions is invisible

**File:** `tests/profile/profile_variant.cmake:60-130,180-216`, `tests/CMakeLists.txt:678-682`

**Issue.** `ivs_pv_probe_canary`, `ivs_pv_probe_census_a` and `ivs_pv_probe_census_b` are
`EXCLUDE_FROM_ALL` end to end, and the generator target is deliberately outside `ALL`. Nothing under
`tools/` or `.github/` names any of them (`grep -rn 'ivs_pv_probe' tools/ .github/` returns only the
`profile.sh` prose). The probe did compile at plan 27-03's census, so there is no `-Werror` hazard
*today* — but `profile_variant_members.h` is 29 compiled expressions against
`ivs_stic_params`/`ivs_psg_params`/`ivs_profile_desc`/`ivs_mm_devices`, and the presets carry
`-Werror -Wconversion -Wsign-conversion -Wpedantic`. A renamed struct member, a narrowed type or a new
`-Wconversion` warning makes the probe unbuildable and no gate run notices; the census is a throwaway
local act that may never be repeated, and D-75's declared debt covers "the gate reads no generated
variant table", not "the probe is never compiled".

**Fix.** Add a zero-generation compile target — the probe's own TU plus `profile_variant_members.h`
compiled against the **base** generated directory (`-c` only, `EXCLUDE_FROM_ALL` off, in `ALL`). It
costs one compile and no generator run, keeps every reader expression type-checked under `-Werror`, and
does not re-open W20.1 (no variant root is generated, so `canary` stays `not-run`).

---

### M-6: two refusals in the measured limb cannot fire, and a third is pre-empted by the falsifier

**File:** `tools/check/steps/profile.sh:611-651`

**Issue.**

* `profile-measured-directory` (`:613-615`, "measurements is not a directory") — the falsifier's
  `file(GLOB cands "${ROOT}/data/profiles/measurements/*")` is empty for a regular file, `meas_rows` is
  `29`, so `ncmp=0` → `profile-dependents-compared-zero` sets `rc=1` and `[ "$rc" -eq 0 ] || exit 1`
  at `:317` ends the run before the measured limb. Measured: replacing the directory with a regular
  file prints only `-- FAIL profile-dependents-compared-zero: 0`.
* `profile-measured-entry: ... (not a regular file)` (`:619-622`) — same pre-emption: the falsifier
  refuses the directory entry itself first. Measured: a `subdir` under `measurements/` prints only
  `-- FAIL profile-predictions-measured: subdir (not a regular file)`.
* `profile-measured-exceeds` (`:645-648`) — `x_measured` is a subset of `x_msize` by construction
  (`grep -qxF` against `measurable.ids`, then `sort -u`), so the branch is arithmetic that cannot
  happen.

None of these is harmful, but each is a refusal a reader will take as a check, and lesson 20's rule
cuts the same way in reverse: an unreachable refusal is a refusal that proves nothing.

**Fix.** Either delete the three branches (the falsifier already owns those conditions and refuses them
first), or make the measured limb reachable by moving it above the `[ "$rc" -eq 0 ] || exit 1` gate —
the second is wrong, since it would print a figure derived from a directory the falsifier has already
rejected. Deleting is the honest fix; if they are kept for defence in depth, say so in the header and
do not count them as checks.

---

## Low

### L-1: three guards on the exit tokens can never be false

**File:** `tools/check/steps/profile.sh:592-596`

**Issue.** `x_covered=$pv_covered`, `x_live=$pv_live`, `x_canary=$pv_state` are each followed by
`[ -n "$x_..." ] || rc=1`. All three sources are initialised to non-empty literals at `:336-339`
(`not-asserted`, `not-asserted`, `none`) and every assignment site keeps them non-empty, so the three
guards are dead. They read as a shape check that is not one.

**Fix.** Drop them, or make them check the shape (`case $x_live in not-asserted|[0-9]*) ;; *) rc=1;; esac`).

### L-2: the post-truncation length refusal is unreachable

**File:** `cmake/IvsProfileVariant.cmake:167-170`

**Issue.** `if(pv_vid_len GREATER 63)` runs after the slug has been truncated to `63 - prefix_len`,
so the id is at most 63 by construction. The refusal can never fire; the *pre*-truncation check at
`:150-157` is the one that does the work.

**Fix.** Delete `:167-170`; the truncation plus the regex check above it already bound the length.

### L-3: a profile id longer than 155 characters silently becomes "no pieces" instead of a refusal

**File:** `tests/profile/profile_variant_probe.c:167-170`

**Issue.** `char marker[160]; snprintf(marker, sizeof marker, "/* %s */", id);` truncates silently, so
a longer id matches nothing, both piece buffers stay empty, `strcmp` reports them equal and `live`
becomes 0. The generator caps ids at 63 today, so this is not reachable — but it converts a future
widening of `IVS_MEMSYS_PROFILE_ID_CAP` into a silent `live=0` rather than a named refusal.

**Fix.** `if (mlen >= sizeof marker) pv_refuse("profile-variant-marker", id);` before the `snprintf`.

### L-4: the toy count mirror's own prose still quotes the pre-change figures

**File:** `tools/check/controls/_good/tree/data/expected/important-gates-count.ids:2`

**Issue.** The line reads "The toy registry holds 59 rows over 55 distinct gate names"; the two pins
immediately below it are now `gates 57` / `lines 61`, and the registry measures 61 rows over 57
distinct gate names. The sentence was already stale before this phase (it said 59/55 against pins of
56/60); this phase moved the pins and left the sentence describing them. AGENTS.md: "A quoted figure
that disagrees with the file is a defect to correct, not a fact to reuse."

**Fix.** Replace with `# The toy registry holds 61 rows over 57 distinct gate names; the real tree's
file states its own.`

### L-5: `not-asserted/4` is a token no grammar documents

**File:** `tools/check/steps/profile.sh:500`

**Issue.** `pv_covered="${pv_probe_covered:-not-asserted}/4"` can produce `not-asserted/4`, which
neither the header's two documented shapes nor any reader anticipates. It is only reachable on a path
that already sets `rc=1`, so it is cosmetic — but it is printed on the `-- profile-variant` line
before the failure is reported.

**Fix.** Keep the refusal and set `pv_covered=not-asserted` (no `/4`) when the figure is absent.

### L-6: the census manifests are `DEPENDS` of an unconditional custom command but live only in `build/`

**File:** `tests/profile/profile_variant.cmake:190-216`

**Issue.** `ivs_pv_add_census_chain` is called at configure time for both roots and registers
`DEPENDS "${manifest}"` on `build/dev/profile-variant/fields-a.ids`, which nothing in the tree creates
— it is a throwaway artifact of plan 27-03's record. A fresh dev configure therefore exposes two
targets whose only possible outcome is a build-system error ("no rule to make target"), with no
pointer to the record that explains it.

**Fix.** Guard the two calls with `if(EXISTS "${CMAKE_BINARY_DIR}/profile-variant/fields-a.ids")`, or
have the custom command generate the manifest itself from the sorted prediction stems, or state the
missing-manifest error in the `COMMENT` so the message names the record.

---

## What I verified as working

* **I12 held.** `git diff --name-only 923aab39..HEAD -- data/profiles/` is exactly
  `data/profiles/measurements/`. No profile file, no tag, no digest, no snapshot literal, no golden
  moved; `profile-fields.ids` is untouched at 155.
* **The 29 measurements reproduce from their logs.** For every `data/profiles/measurements/<field>.json`
  I re-derived the id from the variant id (prefix `intv-2609-ntsc-family-p1-variant-`, 63-byte cap,
  slug rule), found the log whose `variant=` matches, and compared the log's `observed=` token against
  the file's `observed`: 29/29 identical, 0 mismatches.
* **`profile-live.ids` reproduces from the same logs.** Its 29 `(field, member)` pairs equal the 29
  logs' own `live=1` rows, column for column.
* **`truncated=4` is arithmetic, not a claim.** Prefix length 33, cap 30, and exactly four slugs
  (`cpu.interrupt_accept_clears_intff`, `stic.bus.fetch_offset_cpu_cycles`,
  `stic.bus.first_start_cpu_cycles`, `stic.display_latch_cleared_each_frame`) overrun it.
* **The counts recompute.** `gates=167`, `lines=462`, `controls=420` (421 directories including
  `_good`), `profile-selftest=27/27`, toy `gates 57` / `lines 61`, and the eleven mirrors move by
  exactly +1 name and +1 line with `important-gates-count-stale`'s EXPECT moving both sides.
* **The step is green on the real tree, on `_good`, and on a scratch copy**, and the pass line's token
  order matches the header. The `-- profile-measured` I14 line is on its own line immediately before
  the pass line, so `run-controls.sh`'s "pass line is last" rule still holds.
* **W21 holds in the step and the probe.** Every new reader stats first (`-e`/`-f` in the shell,
  `stat` + `S_ISREG` in `pv_read_file` and `pv_count_json`) and refuses a non-regular entry by name;
  the `data/profiles/measurements` glob refuses a directory entry rather than counting it.
* **The two-substrate `covered` figure can fail** in the `not-run` state: removing one base include
  prints `-- FAIL profile-variant-covered-include: ... (missing)` and the figure drops to `3/4`.
* **The variant script cannot escape the scratch root through an id.** `pv_vid` is proved equal to the
  derived slug, then regex-checked against `^[a-z0-9][a-z0-9-]*$` and length-capped, before
  `file(WRITE "${OUT}/data/profiles/${pv_vid}.json")`; two manifest lines deriving one id are refused
  by name.
* **The `-Werror` surface is clean today.** The census compiled all five probe objects and linked under
  the presets' `-Werror -Wconversion -Wsign-conversion -Wpedantic`; the eight `static const` tables
  are named in the `(void)` line so `-Wunused-const-variable` cannot fire, and every narrowing return
  in the reader macros is an explicit cast. (M-5 is about that staying true, not about it being false.)

---

_Reviewed: 2026-11-30_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: deep_
