---
phase: 27-the-measured-set
plan: 03
subsystem: evidence/profile-census
tags: [tool-11, w19, w19.1, w20.1, c6, d-75, w9, w11, w14-prime, w15, w16, w21, i12, i14, a10, r9, r10, r11, r12, r15, r16, census, throwaway-act, profile-id-cap, json-string-write, o1, o2]

requires:
  - phase: 27-the-measured-set
    plan: 02
    provides: "the 29-row compiled name-to-read mapping, the renderer with its render=3/3 self-check, the two-substrate `live` verdict, the whole canary chain EXCLUDE_FROM_ALL (D-75), the canary's declared `not-run` state, the `live` inventory (1 row) and both count pins, and the deviation pin (rows 0)"
  - phase: 27-the-measured-set
    plan: 01
    provides: "cmake/IvsProfileVariant.cmake (the scratch-root writer and its 17-field cap), and the measured 4.12 hosted canary that D-75 acted on"
  - phase: 26-classify-and-freeze
    plan: 03
    provides: "the 29 frozen predictions with variant_value / observable / observable_expected / dependents, the A9 freeze at 12918557, and the falsifier's compared/differed line"

provides:
  - "data/expected/profile-measurement-logs/<variant-id>.log x29: one process's full stdout per variant, the evidence every row was copied from"
  - "data/profiles/measurements/<field>.json x29 in the pre-registered shape (31 keys: 19 `-` sentinels + 8 one-row + 2 two-row fields)"
  - "data/expected/profile-measurements-open.ids flipped to `rows 29` with `until` kept, so the falsifier is ARMED and compared=0 became a refusal"
  - "data/expected/profile-live.ids grown to 29 rows, all live 1; data/expected/profile-live-count.ids recomputed to rows 29 / live 29"
  - "tests/profile/profile_variant.cmake: one parameterized census chain builder plus ivs_pv_probe_census_a / _b, every part EXCLUDE_FROM_ALL inside the dev guard"
  - ".planning/phases/27-the-measured-set/27-CENSUS.md: the field split, the two targets, the commands with their load-bearing --target, the measured local cost correcting the 19.79 projection, the roots' removal, O1/O2 with their reversals, the D-75 sentence, the branch taken and the deviation pin's two directions"
affects: [plan 27-04 (the exit tokens `measured=`/`live=`, the three profile-variant registry rows, the TOOL-11 flip), phase 29's deferred list, the phase cost checkpoint]

actuals:
  tokens: 69307   # chars/4 over `git diff b7df6897..HEAD` (277,229 chars) at SUMMARY write
  tasks: 2
  commits: 3      # MEASURED: git rev-list --count b7df6897..HEAD = 3
  plan_head_before: b7df689728e9d39f80f45d1f13e31bc9e6c5610d
  plan_head_after: 408e6e0048c6833716e6487e832cc2227cd4eace
  estimate_tokens: 130000

tech-stack:
  added: []
  patterns:
    - "the census is a THROWAWAY LOCAL act: two build-tree roots of 18 and 13 profiles, built only by `--target`, removed after the commit -- so the gate reads no generated variant table at all (D-75) and this act's gate-time addition is 0.00"
    - "every row is copied from a committed raw log, and the check is field-exact (`$1==\"field=<id>\" && $2==\"variant=<vid>\"`, then the `observed=`-prefixed field), because `base=` sits between `observed=` and `live=` and a suffix strip yields the composite `label=1 base=label=0`"
    - "the profile-id cell is 63 bytes (docs/formats/ivsn-v1.md:52), so a derived `<base>-variant-<slug>` id is cut to 30 slug characters by one deterministic rule, refused on collision, and printed as truncated=<n>"
    - "`string(JSON ... SET)` parses its value as JSON, so a STRING value must be written with its quotes; the merge branch and the scalar branch both quote, and a value carrying a quote or backslash is refused by name"
    - "a pin flip keeps its history: `rows 0` stays as the Phase 26 declaration and the armed `rows 29` is appended with the reader's precedence stated, because this reader takes the LAST `rows` token"
    - "the deviation pin's two directions are proved on a throwaway tree (a differing row against `rows 0`, the row restored against `rows 1`) and both probes are discarded"

key-files:
  created:
    - data/profiles/measurements/ (29 files)
    - data/expected/profile-measurement-logs/ (29 files)
    - .planning/phases/27-the-measured-set/27-CENSUS.md
    - .planning/phases/27-the-measured-set/27-03-SUMMARY.md
  modified:
    - tests/profile/profile_variant.cmake
    - cmake/IvsProfileVariant.cmake
    - data/expected/profile-measurements-open.ids
    - data/expected/profile-live.ids
    - data/expected/profile-live-count.ids
    - .planning/phases/27-the-measured-set/27-03-PLAN.md
    - .planning/ROADMAP.md
    - .planning/STATE.md

key-decisions:
  - "the plan's variant-id limb was UNSATISFIABLE for four of its 29 fields and was REVISED rather than worked around (PLAN-LESSONS 34): `<base>-variant-<slug>` is 70, 66, 65 and 64 characters for stic.display_latch_cleared_each_frame, cpu.interrupt_accept_clears_intff, stic.bus.fetch_offset_cpu_cycles and stic.bus.first_start_cpu_cycles, and the profile-id cell is 63 bytes by FORMAT (docs/formats/ivsn-v1.md:52). The slug is cut to 30 characters (`cut -c1-30`, a no-op on 25 of 29), the script refuses two lines deriving one id, and the plan's two verify limbs now carry the same rule as the generator"
  - "two defects in cmake/IvsProfileVariant.cmake were fixed before any measurement (Rule 1): `string(JSON ... SET)` needs a JSON-quoted value, so the 12 string-valued variant members and memmap.undriven_read's scalar string failed to write at all; and the 63-byte cap needed the truncation rule above"
  - "O1 taken as recommended: measured=29 unmeasured=0, the four device fills read from the probe's committed compiled ivs_mm_devices table, with the 25/4 reversal printed beside the figure"
  - "O2 taken as recommended: memmap.undriven_read measured through the registry row's undriven_fill (memsys.h:152), with the strict-reading reversal recorded"
  - "the deviation branch is ZERO: all 29 observed tokens are byte-equal to their frozen observable_expected, so profile-deviations.ids stays rows 0 and no deviation file exists; zero spelling-only and zero integer mismatches means T-27-16's classification never had to be made"
  - "19.79 local was the projection for the WHOLE census and measured 21.44 local user cpu-s (21.68 real), 8.3 percent low; the record corrects the figure rather than restating it, and charges the act to nothing"

metrics:
  duration: "about 80 minutes (two tasks, three commits, the two shells, the container gate, two throwaway probes)"
  completed: 2026-11-30
  gate: "sh and dash both `gate: PASS steps=38/38 controls=420/420 gates=166 lines=459 fields=155 unknown-fields=48 profile-selftest=27/27` (identical after normalising the measured step-time and gate-time lines); container gate PASS under Ubuntu 24.04 / gcc; hygiene pass mode=tree hygiene-files=3276"
status: complete
---

# Phase 27 Plan 03: The 29-Variant Census — Rows, Logs, Both Pins, One Record Summary

Every frozen prediction has been run against the machine once, and the row and the process output it
was copied from are committed together. 29 logs, 29 measurement rows, 31 compared keys, **zero**
differences: the falsifier prints `compared=31 differed=0` and the deviation pin stays `rows 0`. Both
pins moved in the same commit, the prediction freeze is proved an ancestor, the two throwaway roots are
gone, and the census's commands and measured cost are recorded so a stranger can re-run the act the
gate deliberately does not perform at all (D-75).

## The window at this plan's start commit (I4/I5, R15)

```sh
$ git rev-parse HEAD
b7df689728e9d39f80f45d1f13e31bc9e6c5610d
$ tail -5 .planning/ci-runs.tsv | cut -f8,10,13
36	140	424
42	167	529
36	144	432
36	134	428
41	159	519
$ for c in 8 10 13; do printf 'col%s median: ' "$c"; tail -5 .planning/ci-runs.tsv | cut -f"$c" | sort -n | sed -n 3p; done
col8 median: 36
col10 median: 144
col13 median: 432
```

Every figure below is read from its own file at this plan's commits; nothing is quoted from the plan.

## The two field lists and the two roots

`git ls-files data/profiles/predictions | sed 's|.*/||; s|[.]json$||' | LC_ALL=C sort` = 29 ids;
`head -17` to root A, `tail -12` to root B. Root A = base + 17 = **18 profiles** (the memmap
generator's cap exactly: 14 regions x 18 = 252 of 253), root B = base + 12 = **13 profiles**.

```
-- variants=17 root=<repo>/build/dev/profile-variant/census-a truncated=4
-- variants=12 root=<repo>/build/dev/profile-variant/census-b truncated=0
```

The `truncated=` token is the revision's visible half (see Deviations 1): four derived ids overrun the
63-byte profile-id cell, so the slug is cut to 30 characters. The full field→id→log mapping is in
`27-CENSUS.md`; it is reproduced here with each row's observed token.

## The 29 logs and the 29 rows

Each log is one process's full stdout for one variant: `machine=ok profile-index=<n>`, 29 `field=`
lines, then `covered=4/4 render=3/3 rows=29`. Every log carries **exactly one `live=1`** line (its own
field) and 28 `live=0` lines. The token below is read from the log line
`field=<id> variant=<vid> member=<label> observed=<token> base=<token> live=<0|1> table=<inc>` by field
equality, never by suffix-stripping (`base=` sits between `observed=` and `live=`).

| field | executed variant id (= log filename stem) | observed token |
|---|---|---|
| `bus.line_sample_lag_cpu_cycles` | `intv-2609-ntsc-family-p1-variant-bus-line-sample-lag-cpu-cycles` | `line_sample_lag_cycles=2` |
| `cpu.interrupt_accept_clears_intff` | `intv-2609-ntsc-family-p1-variant-cpu-interrupt-accept-clears-in` | `registry_row.intff=0` |
| `memmap.cart_span` | `intv-2609-ntsc-family-p1-variant-memmap-cart-span` | `span_row.lo=$4100` |
| `memmap.device.psg8` | `intv-2609-ntsc-family-p1-variant-memmap-device-psg8` | `psg8_record.fill=$00FF` |
| `memmap.device.ram8` | `intv-2609-ntsc-family-p1-variant-memmap-device-ram8` | `ram8_record.fill=$00FF` |
| `memmap.device.stic14` | `intv-2609-ntsc-family-p1-variant-memmap-device-stic14` | `stic14_record.fill=$0000` |
| `memmap.device.stub` | `intv-2609-ntsc-family-p1-variant-memmap-device-stub` | `stub_record.fill=$0000` |
| `memmap.undriven_read` | `intv-2609-ntsc-family-p1-variant-memmap-undriven-read` | `device_row.fill=$0000` |
| `psg.mixer.port_dir_bits` | `intv-2609-ntsc-family-p1-variant-psg-mixer-port-dir-bits` | `port_dir_row.output=0` |
| `psg.noise.lfsr` | `intv-2609-ntsc-family-p1-variant-psg-noise-lfsr` | `noise_seed=$00002` |
| `psg.period_zero.noise` | `intv-2609-ntsc-family-p1-variant-psg-period-zero-noise` | `period_zero_noise=31` |
| `psg.write_strobe_ticks` | `intv-2609-ntsc-family-p1-variant-psg-write-strobe-ticks` | `write_strobe_ticks=1` |
| `stic.access_strobe_ticks` | `intv-2609-ntsc-family-p1-variant-stic-access-strobe-ticks` | `access_strobe_ticks=1` |
| `stic.bus.count` | `intv-2609-ntsc-family-p1-variant-stic-bus-count` | `bus_count=12` |
| `stic.bus.fetch_offset_cpu_cycles` | `intv-2609-ntsc-family-p1-variant-stic-bus-fetch-offset-cpu-cycl` | `bus_fetch_offset_cycles=58` |
| `stic.bus.first_start_cpu_cycles` | `intv-2609-ntsc-family-p1-variant-stic-bus-first-start-cpu-cycle` | `bus_first_start_cycles=3792` |
| `stic.display_latch_cleared_each_frame` | `intv-2609-ntsc-family-p1-variant-stic-display-latch-cleared-eac` | `display_latch_cleared_each_frame=0` |
| `stic.frame_phase_ticks` | `intv-2609-ntsc-family-p1-variant-stic-frame-phase-ticks` | `frame_phase_ticks=1` |
| `stic.power_on` | `intv-2609-ntsc-family-p1-variant-stic-power-on` | `power_on_display_latch=1` |
| `video.border_ext_strip` | `intv-2609-ntsc-family-p1-variant-video-border-ext-strip` | `video_border_ext_cols=9` |
| `video.border_follows_delay` | `intv-2609-ntsc-family-p1-variant-video-border-follows-delay` | `video_border_follows_delay=1` |
| `video.collision_border_bit` | `intv-2609-ntsc-family-p1-variant-video-collision-border-bit` | `video_collision_border_bit=0` |
| `video.collision_display_off` | `intv-2609-ntsc-family-p1-variant-video-collision-display-off` | `video_collision_display_off=1` |
| `video.collision_offscreen` | `intv-2609-ntsc-family-p1-variant-video-collision-offscreen` | `video_collision_offscreen=0` |
| `video.collision_x0_interacts` | `intv-2609-ntsc-family-p1-variant-video-collision-x0-interacts` | `video_collision_x0_interacts=1` |
| `video.delay_exposed_fill` | `intv-2609-ntsc-family-p1-variant-video-delay-exposed-fill` | `video_delay_exposed_fill=1` |
| `video.delay_mob_in_exposed` | `intv-2609-ntsc-family-p1-variant-video-delay-mob-in-exposed` | `video_delay_mob_in_exposed=1` |
| `video.mob_line_sample` | `intv-2609-ntsc-family-p1-variant-video-mob-line-sample` | `video_mob_line_sample=1` |
| `video.mob_prio_hides` | `intv-2609-ntsc-family-p1-variant-video-mob-prio-hides` | `video_mob_prio_hides=1` |

Log paths are `data/expected/profile-measurement-logs/<variant-id>.log`; rows are
`data/profiles/measurements/<field>.json`. The token-equality check, run before the commit:

```
ACCEPT every row's observed token is its log's token and its prediction's frozen token
ACCEPT every log covers 4/4, renders 3/3, prints 29 rows and exactly one live row
```

Row shapes, from the predictions' own `dependents`: 19 `none-predicted` → the single `-` sentinel,
8 one-element lists → one row with that id, 2 two-element lists (`video.delay_exposed_fill`,
`video.mob_line_sample`) → two rows with the same token. `19 + 8 + 2x2 = 31` keys.

## The comparison, printed from files (I14)

```
-- profile-dependents-prediction compared=31 differed=0
-- profile pass ... measurable=29 ... predicted=29 ... profile-selftest=27/27 ...
```

`compared` counts KEYS and `measured` counts FIELDS; the two figures count different things on purpose.

## Both pin flips, with their recomputed figures

```sh
$ awk '!/^#/ && NF' data/expected/profile-live.ids | wc -l                       # 29
$ awk '!/^#/ && NF && $4 == 1' data/expected/profile-live.ids | wc -l            # 29
$ awk '!/^#/ && NF {print $1, $2}' data/expected/profile-measurements-open.ids   # rows 29 (then until ...)
$ awk '!/^#/ && NF && $1 == "rows" {print $2}' data/expected/profile-deviations.ids   # 0
```

- `profile-measurements-open.ids`: `rows 0` → **`rows 29`**, `until phase-27-first-measurement` KEPT.
  The historical `rows 0` line is kept too, with the reader's precedence stated (`tools/check/profile-predictions.cmake`
  overwrites on every `rows` token, so the last one wins).
- `profile-live.ids`: 1 → **29 rows**, all `live 1`, the canary's row still first; column 2 is the
  dashed id the log was written under.
- `profile-live-count.ids`: `rows 1`/`live 1` → **`rows 29`/`live 29`**, recomputed from the file.
- `profile-deviations.ids`: **unchanged at `rows 0`** — zero differences.

## The ancestry the phase owes (W19.1)

```sh
$ F26=$(sed -n 's/^# freeze-commit=//p' data/expected/profile-predictions.ids); echo "$F26"
12918557124f519e22a941d7b5bee79aadccc642
$ git merge-base --is-ancestor "$F26" HEAD; echo "freeze-is-ancestor rc=$?"
freeze-is-ancestor rc=0
$ git show --name-only --format= HEAD | grep -F -f <(awk '!/^#/ && NF {print $1}' data/expected/profile-predictions.ids); echo "pinned-in-commit rc=$?"
pinned-in-commit rc=1
$ git diff --name-only b7df6897..HEAD -- data/profiles/ | grep -v '^data/profiles/measurements/'; echo "rc=$?"
rc=1
```

The freeze is an ancestor, the measurement commit names no pinned prediction path, and `data/profiles/`
gained only `measurements/` (I12/R10): no profile file, no second variant table.

## The census's measured local cost, and the charge

`/usr/bin/time -p`, three runs each, median (raw readings in `27-CENSUS.md`):

| limb | real s | user s |
|---|---|---|
| build root A (18 profiles: generator + 4 consumer objects + probe + link) | 12.09 | 12.03 |
| build root B (13 profiles: same chain) | 8.73 | 8.69 |
| 29 probe runs | 0.86 | 0.72 |
| **whole act** | **21.68** | **21.44** |

`19.79 local` was the projection for the whole census; the measurement is **21.44 user cpu-s**, 1.65
(8.3 percent) higher, and the record corrects it rather than restating it. It is this act, not the
canary: the canary is one variant and measured 4.12 hosted, which is why D-75 took C6's debt row.

**The plan's charge is `0.00` hosted, written as `0.00` and not as a silence**: under D-75 no gate step
runs a generator, compiles a consumer copy or starts a probe, so the census is the only place a variant
table is read, once, off the gate path. Phase 27 = `0.93` (the frozen non-canary part) + `0.13`
(27-02's declared-not-run limb) = **`1.06` hosted**; the milestone = `2.590 + 1.06 + 0.14 = 3.79`
against the **5.6** ceiling, leaving **1.81**. The lever is named: C6's debt row, D-75. Nothing is
averaged and no window is quoted (R15/I5).

## The gates

```sh
$ sh tools/gate.sh      # rc 0
gate: PASS steps=38/38 controls=420/420 ... gates=166 lines=459 ... measurable=29 ... profile-selftest=27/27 ... tags=10 tiers=8
$ dash tools/gate.sh    # rc 0, same line
$ cmp (normalised)      # silent: identical after removing the measured step-time and gate-time lines
$ sh tools/gate-linux.sh   # rc 0, container gate PASS under Ubuntu 24.04 / gcc
gate: PASS steps=38/38 controls=420/420 ... measurable=29 ... profile-selftest=27/27
$ sh tools/hygiene.sh --tree
-- hygiene pass mode=tree hygiene-files=3276 hygiene-selftest=3/3
```

Container gate log: `build/gate-linux.log`, copied first to
`/tmp/ivs-gate-linux-<epoch>.log` before anything else touched it; tail line
`gate: PASS steps=38/38 controls=420/420 ... measurable=29`. No `ivs-*` container, image or volume
remains (`docker ps -a --filter name=ivs-`, `docker images --filter reference='ivs-*'`,
`docker volume ls --filter name=ivs-` all empty). Both census roots and both census binaries are
removed; `ls -d build/dev/profile-variant/census-* | wc -l` = 0.

## The claims line, with its condition (W14')

```
claims=29 provisional=28   # no phase of v0.6.0 can mint: no tag moves, no source is read, no handoff resolves
```

A measurement row is an observation of this tree against itself: evidence tier **none**. No claim was
minted, no tag, value, digest, snapshot literal or golden moved (R12/W14'), and the 31 parked
records-debt rows stay parked (R16).

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] The plan's variant-id limb was unsatisfiable for 4 of 29 fields; the predicate was revised, not worked around**
- **Found during:** Task 1, the first `--target ivs_pv_probe_census_a` build
- **Issue:** `<base>-variant-<slug>` is 70, 66, 65 and 64 characters for
  `stic.display_latch_cleared_each_frame`, `cpu.interrupt_accept_clears_intff`,
  `stic.bus.fetch_offset_cpu_cycles` and `stic.bus.first_start_cpu_cycles`, and the profile-id cell is
  63 bytes by FORMAT (`docs/formats/ivsn-v1.md:52`; `cmake/IvsMemmapTable.cmake:241` refuses a longer
  id). The plan's two limbs — "the id is `<BASE>-variant-<slug>`" and "every log is named by that id" —
  could not both hold, so the only implementation that passed would have been a wrong one
  (PLAN-LESSONS 34).
- **Fix:** `cmake/IvsProfileVariant.cmake` cuts the derived slug to `63 - length("<BASE>-variant-") = 30`
  characters (a no-op on 25 of 29), refuses two manifest lines that derive one id by name, and prints
  `truncated=<n>` on its value line (I14). `27-03-PLAN.md` is revised in the same commit: the two
  `<automated>` limbs carry the same rule (`cut -c1-30`, `substr(s,1,30)`) as the generator, and a
  revision note records the collision. No count, row, pin figure or gate-time cost moved.
- **Files modified:** `cmake/IvsProfileVariant.cmake`, `.planning/phases/27-the-measured-set/27-03-PLAN.md`
- **Commit:** `df09b9eb`

**2. [Rule 1 - Bug] `cmake/IvsProfileVariant.cmake` could not write a JSON STRING value at all**
- **Found during:** Task 1, the second generator run (`string sub-command JSON failed parsing json
  string: $4100`)
- **Issue:** `string(JSON ... SET)` parses its value argument as JSON, so an unquoted `$4100` is a
  parse error. 27-01/27-02 only ever exercised the scalar-INTEGER path (the canary's
  `video.mob_line_sample`), so the merge branch and the string path were never run: the 29 predictions
  hold 12 string-valued members (`memmap.cart_span`'s `lo`, the four device `fill`s,
  `psg.noise.lfsr`'s `seed`, …) plus one scalar string (`memmap.undriven_read`'s `$0000`).
- **Fix:** both branches quote a STRING value; a value carrying a quote or a backslash is refused by
  name instead of written half-escaped. Verified by the 29 successful generator runs and by the 29 logs
  showing the variant's own value in every `observed=` column.
- **Files modified:** `cmake/IvsProfileVariant.cmake`
- **Commit:** `df09b9eb`

### Documented, not fixed (out of scope, recorded for the phase)

- The plan and 27-CONTEXT carry `19.79 local` as if it were a 17-field root; the cost research is right
  and the plan is loose: 19.79 is the WHOLE census projection. `27-CENSUS.md` states the correct
  reading and the measured 21.44 beside it. No artifact changes; a reader who quotes 19.79 for one root
  is quoting the plan, not the file.
- `cmake/IvsProfileVariant.cmake`'s value line gained a third token (`truncated=<n>`). 27-01's
  acceptance says the line is `variants=<n> root=<path>`; nothing parses it programmatically (grepped:
  no consumer), so the addition is additive, but it is a shape change to a 27-01 artifact and is
  recorded here rather than left implicit.

## Auth gates

None. No authentication was required and no `human-action` checkpoint was reached.

## Known Stubs

None. Every committed row carries a value read from a committed log; no placeholder, no empty array, no
"not available" text, and no component with an unwired data source. The one deliberately EMPTY thing is
`data/expected/profile-deviations.ids` at `rows 0` — and that is a measured zero, proved in both
directions, not a stub.

## Threat Flags

None beyond the plan's register. The census added no network endpoint, no auth path, no file-access
pattern at a trust boundary and no schema change: it added 29 JSON rows, 29 text logs, one markdown
record and one build fragment. T-27-14 (row as transcription) is mitigated by the committed log per
row; T-27-15 (prediction fitted) by the ancestry proof and the untouched pinned paths; T-27-16
(formatting artefact as finding) by the zero/zero spelling-vs-integer count; T-27-17 (root over the
memmap cap) by 18/13 profiles and the script's 17-field refusal; T-27-18 (root left on disk) by the
removal recorded above; T-27-19 (census entering the gate) by `EXCLUDE_FROM_ALL` end to end and the
`ninja: no work to do` demonstration.

## Self-Check: PASSED

Created files verified on disk:

```
FOUND: data/profiles/measurements/ (29 .json)
FOUND: data/expected/profile-measurement-logs/ (29 .log)
FOUND: .planning/phases/27-the-measured-set/27-CENSUS.md
FOUND: .planning/phases/27-the-measured-set/27-03-SUMMARY.md
```

Commits verified ancestors of HEAD:

```
FOUND: df09b9eb (the two script fixes + the plan revision)
FOUND: fea4e017 (A10: 29 logs, 29 rows, both pins, the record)
FOUND: 408e6e00 (Task 2: the branch taken, both pin directions, the removal)
```

## Appended 2026-11-30 (27-REVIEW-FIX, H-1): the `live` claim, corrected

The frozen frontmatter above calls the verdict "two-substrate". Corrected: the generated-piece half is
a real second substrate for the 22 parameter-table rows and a **constant 1** for the SEVEN
`ivs_profiles.inc` rows, whose region blocks encode a root-global region index that differs between any
two profiles in one root (27-REVIEW H-1, measured), so those seven are decided by the named member's
compiled value alone. Every census row and every count is unmoved. Full statement:
`data/expected/profile-live.ids`'s `live` column.
