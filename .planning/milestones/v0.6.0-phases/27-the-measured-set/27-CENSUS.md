# 27-CENSUS — the 29-variant census, run once, off the gate path

TOOL-11's whole variant evidence, produced by plan 27-03 as a THROWAWAY LOCAL act. This record is what
a stranger re-runs: the field split, the two targets, the exact commands, the measured cost, the two
roots' removal, and the branch this tree took where a branch existed. Nothing here is a gate act.

## D-75: the census is the only place a variant table is read, once, off the gate path

With D-75 in force the canary's manifest (`data/expected/profile-variant-canary.ids`) declares
`not-run`, so the gate reads no generated variant table at all: the step prints
`-- profile-variant not-asserted canary=<id> (not run: <reason>) covered=4/4` and refuses nothing about
it. **The census is the only place a variant table is read, once, off the gate path**, and the 29 rows
and 29 logs committed beside this record are the tree's WHOLE variant evidence. The reversal that would
put a read back on the gate path is D-75's: a measured canary build delta at or below the 1.94 hosted
cpu-s the 5.6 ceiling leaves, or an owner decision to raise the 5.6 ceiling. Either is recorded by an
appended note, never by an edit of the frozen reason line.

**Charged to nothing.** This act adds `0.00` hosted cpu-s to the gate, written as `0.00` and not as a
silence: no step runs a generator, compiles a consumer copy or starts a probe. Phase 27 =
`0.93 + 0.13 = 1.06` hosted; the milestone = `2.590 + 1.06 + 0.14 = 3.79` against 5.6, leaving 1.81.

## The window at this plan's start commit (I4/I5)

```sh
$ git rev-parse HEAD
b7df689728e9d39f80f45d1f13e31bc9e6c5610d
$ awk '!/^#/ && NF { n++; if (NF==4 && $1 ~ /^[a-z0-9][a-z0-9-]*$/ && ($2=="fault"||$2=="control"||$2=="mutant")) g[$1]=1 }
       END { ng=0; for (x in g) ng++; print "gates=" ng, "lines=" n }' data/expected/important-gates.ids
gates=166 lines=459
$ git ls-files data/profiles/predictions | wc -l
29
$ grep -c '^[^#].* 1$' data/expected/profile-live.ids
1
```

## The field split: 17 to root A, 12 to root B

`git ls-files data/profiles/predictions | sed 's|.*/||; s|[.]json$||' | LC_ALL=C sort`, then
`head -17` and `tail -12`. The memmap generator caps a root at 18 profiles (14 regions x 18 = 252 of
its 253-region budget, `cmake/IvsMemmapTable.cmake:555-557`), so root A is base + 17 = **18 profiles**
(the cap exactly) and root B is base + 12 = **13 profiles**.

The variant id is `<base>-variant-<slug>` with every character of the field id outside `[a-z0-9]`
written as `-`, then TRUNCATED to 30 characters. The truncation is not a choice: the profile-id cell is
64 bytes with at most 63 before the first NUL (`docs/formats/ivsn-v1.md:52`) and
`cmake/IvsMemmapTable.cmake:241` refuses a longer id, while `<base>-variant-<slug>` overruns it for
FOUR of these 29 fields (`stic.display_latch_cleared_each_frame` 70, `cpu.interrupt_accept_clears_intff`
66, `stic.bus.fetch_offset_cpu_cycles` 65, `stic.bus.first_start_cpu_cycles` 64). So
`cmake/IvsProfileVariant.cmake` cuts the slug to `63 - length("intv-2609-ntsc-family-p1-variant-") = 30`
characters, refuses two manifest lines that derive one id by name, and prints `truncated=<n>` on its
value line; the rule is one rule for the whole manifest, and `cut -c1-30` reproduces it outside CMake.
Nothing joins on the id's spelling: the field id is manifest column 1, every log carries both `field=`
and `variant=`, and the `live` pin's second column is free of consequence.

### Root A — 17 fields, manifest `build/dev/profile-variant/fields-a.ids`

| field | executed variant id | member | log bytes |
|---|---|---|---|
| `bus.line_sample_lag_cpu_cycles` | `intv-2609-ntsc-family-p1-variant-bus-line-sample-lag-cpu-cycles` | `.line_sample_lag_cycles` | 6607 |
| `cpu.interrupt_accept_clears_intff` | `intv-2609-ntsc-family-p1-variant-cpu-interrupt-accept-clears-in` | `registry_row.intff` | 6607 |
| `memmap.cart_span` | `intv-2609-ntsc-family-p1-variant-memmap-cart-span` | `span_row.lo` | 6201 |
| `memmap.device.psg8` | `intv-2609-ntsc-family-p1-variant-memmap-device-psg8` | `psg8_record.fill` | 6259 |
| `memmap.device.ram8` | `intv-2609-ntsc-family-p1-variant-memmap-device-ram8` | `ram8_record.fill` | 6259 |
| `memmap.device.stic14` | `intv-2609-ntsc-family-p1-variant-memmap-device-stic14` | `stic14_record.fill` | 6317 |
| `memmap.device.stub` | `intv-2609-ntsc-family-p1-variant-memmap-device-stub` | `stub_record.fill` | 6259 |
| `memmap.undriven_read` | `intv-2609-ntsc-family-p1-variant-memmap-undriven-read` | `device_row.fill` | 6317 |
| `psg.mixer.port_dir_bits` | `intv-2609-ntsc-family-p1-variant-psg-mixer-port-dir-bits` | `port_dir_row.output` | 6404 |
| `psg.noise.lfsr` | `intv-2609-ntsc-family-p1-variant-psg-noise-lfsr` | `.noise_seed` | 6143 |
| `psg.period_zero.noise` | `intv-2609-ntsc-family-p1-variant-psg-period-zero-noise` | `.period_zero_noise` | 6347 |
| `psg.write_strobe_ticks` | `intv-2609-ntsc-family-p1-variant-psg-write-strobe-ticks` | `.write_strobe_ticks` | 6376 |
| `stic.access_strobe_ticks` | `intv-2609-ntsc-family-p1-variant-stic-access-strobe-ticks` | `.access_strobe_ticks` | 6434 |
| `stic.bus.count` | `intv-2609-ntsc-family-p1-variant-stic-bus-count` | `.bus_count` | 6144 |
| `stic.bus.fetch_offset_cpu_cycles` | `intv-2609-ntsc-family-p1-variant-stic-bus-fetch-offset-cpu-cycl` | `.bus_fetch_offset_cycles` | 6608 |
| `stic.bus.first_start_cpu_cycles` | `intv-2609-ntsc-family-p1-variant-stic-bus-first-start-cpu-cycle` | `.bus_first_start_cycles` | 6608 |
| `stic.display_latch_cleared_each_frame` | `intv-2609-ntsc-family-p1-variant-stic-display-latch-cleared-eac` | `.display_latch_cleared_each_frame` | 6608 |

### Root B — 12 fields, manifest `build/dev/profile-variant/fields-b.ids`

| field | executed variant id | member | log bytes |
|---|---|---|---|
| `stic.frame_phase_ticks` | `intv-2609-ntsc-family-p1-variant-stic-frame-phase-ticks` | `.frame_phase_ticks` | 6375 |
| `stic.power_on` | `intv-2609-ntsc-family-p1-variant-stic-power-on` | `.power_on_display_latch` | 6114 |
| `video.border_ext_strip` | `intv-2609-ntsc-family-p1-variant-video-border-ext-strip` | `.video_border_ext_cols` | 6375 |
| `video.border_follows_delay` | `intv-2609-ntsc-family-p1-variant-video-border-follows-delay` | `.video_border_follows_delay` | 6491 |
| `video.collision_border_bit` | `intv-2609-ntsc-family-p1-variant-video-collision-border-bit` | `.video_collision_border_bit` | 6491 |
| `video.collision_display_off` | `intv-2609-ntsc-family-p1-variant-video-collision-display-off` | `.video_collision_display_off` | 6520 |
| `video.collision_offscreen` | `intv-2609-ntsc-family-p1-variant-video-collision-offscreen` | `.video_collision_offscreen` | 6462 |
| `video.collision_x0_interacts` | `intv-2609-ntsc-family-p1-variant-video-collision-x0-interacts` | `.video_collision_x0_interacts` | 6549 |
| `video.delay_exposed_fill` | `intv-2609-ntsc-family-p1-variant-video-delay-exposed-fill` | `.video_delay_exposed_fill` | 6433 |
| `video.delay_mob_in_exposed` | `intv-2609-ntsc-family-p1-variant-video-delay-mob-in-exposed` | `.video_delay_mob_in_exposed` | 6491 |
| `video.mob_line_sample` | `intv-2609-ntsc-family-p1-variant-video-mob-line-sample` | `.video_mob_line_sample` | 6347 |
| `video.mob_prio_hides` | `intv-2609-ntsc-family-p1-variant-video-mob-prio-hides` | `.video_mob_prio_hides` | 6318 |

Both manifests are BUILD-TREE input, regenerated by the commands above; they are deliberately not
committed, because the rows and logs they produce are the evidence and a second copy of the input would
be a second thing to keep in step.

## The two targets, and why `--target` is load-bearing

`tests/profile/profile_variant.cmake` gains one parameterized chain builder and two calls:

- `ivs_pv_probe_census_a` -> root `build/dev/profile-variant/census-a`, manifest `fields-a.ids`
- `ivs_pv_probe_census_b` -> root `build/dev/profile-variant/census-b`, manifest `fields-b.ids`

EVERY part of each chain is `EXCLUDE_FROM_ALL` -- the generator custom target (by not being in ALL,
which is a custom target's only exclusion form), the four consumer object libraries and the executable
-- for the canary's measured reason (D-75) and one more: a 17-field root is tens of cpu-seconds, and
`cmake --build --preset dev` must pay none of it. So a bare `cmake --build --preset dev` builds neither
root and produces neither binary, and a command that omitted `--target` would silently measure nothing
(the run below would fail on a missing binary).

```sh
# the field lists (root A = the first 17 sorted field ids, root B = the remaining 12)
git ls-files data/profiles/predictions | sed 's|.*/||; s|[.]json$||' | LC_ALL=C sort | head -17
git ls-files data/profiles/predictions | sed 's|.*/||; s|[.]json$||' | LC_ALL=C sort | tail -12
# each manifest line, exactly as written (a no-op `cut` on the 25 slugs of 30 characters or fewer)
#   <field> intv-2609-ntsc-family-p1-variant-$(printf '%s' <slug> | cut -c1-30)

cmake --build --preset dev --target ivs_pv_probe_census_a
cmake --build --preset dev --target ivs_pv_probe_census_b

# one run per variant, its own batch's binary, full stdout into the committed log
build/dev/tests/ivs_pv_probe_census_a <variant-id> intv-2609-ntsc-family-p1 \
  build/dev/profile-variant/census-a build/dev/core/gen > data/expected/profile-measurement-logs/<variant-id>.log
build/dev/tests/ivs_pv_probe_census_b <variant-id> intv-2609-ntsc-family-p1 \
  build/dev/profile-variant/census-b build/dev/core/gen > data/expected/profile-measurement-logs/<variant-id>.log
```

Both builds print their value line with the shortening visible:

```
-- variants=17 root=<repo>/build/dev/profile-variant/census-a truncated=4
-- variants=12 root=<repo>/build/dev/profile-variant/census-b truncated=0
```

Every one of the 29 logs holds one process's full stdout: `machine=ok profile-index=<n>`, 29 `field=`
lines, and the summary line `covered=4/4 render=3/3 rows=29`. Each log carries exactly ONE `live=1`
line -- the variant's own field -- and 28 `live=0` lines, which is what makes a dropped mutation a
readable outcome instead of a green line.

## The measured local cost

`/usr/bin/time -p` around each limb, three runs each, median reported (the three raw readings are
beside each figure; nothing is averaged).

| limb | real s (median) | user s (median) | raw real | raw user |
|---|---|---|---|---|
| build root A (18 profiles: generator + 4 consumer objects + probe + link) | 12.09 | 12.03 | 12.09 / 12.09 / 12.09 | 12.01 / 12.03 / 12.05 |
| build root B (13 profiles: same chain) | 8.73 | 8.69 | 8.82 / 8.73 / 8.67 | 8.78 / 8.69 / 8.64 |
| 29 probe runs | 0.86 | 0.72 | 0.86 / 0.86 / 0.85 | 0.72 / 0.72 / 0.71 |
| **whole act** | **21.68** | **21.44** | | |

The three limbs are additive because each was timed alone against a clean chain: the objects, the
binary and the root were removed before each build reading, and the runs were timed as one loop of 29
invocations over the built roots.

**The correction this record owes (recompute, never quote).** `27-CONTEXT` and the cost research carry
`19.79 local` as the projection for the WHOLE 29-variant census, and 27-01 pointed that figure here.
Measured: **21.44 local user cpu-s** (21.68 real) for the whole act -- the projection was 1.65 cpu-s
low, 8.3 percent, and is corrected by this line rather than restated. It is 19.79 local that is THIS
act and not the canary: the canary is one variant and measured 4.12 hosted end to end, which is why
D-75 took C6's debt row and left this act off the gate path entirely. Nothing here is charged to the
gate: this plan's gate-time addition is `0.00`.

## The two roots' removal

The roots are throwaway by construction (`cmake/IvsProfileVariant.cmake` removes OUT before writing it,
and every write is under OUT), so they are removed once the rows and logs are committed, and the
removal is recorded here and re-measured at the plan's exit:

```sh
rm -rf build/dev/profile-variant/census-a build/dev/profile-variant/census-b
ls -d build/dev/profile-variant/census-* 2>/dev/null | wc -l     # 0
```

The two manifests stay (they are cheap build-tree input and the build re-reads them), and so do the two
binaries until the next `cmake --build --preset dev --target clean`; neither is a root and neither holds
a generated table.

## The ancestry the phase owes (W19.1)

The prediction freeze must be an ancestor of the measurement commit, and the measurement commit must
touch no pinned prediction file:

```sh
F26=$(sed -n 's/^# freeze-commit=//p' data/expected/profile-predictions.ids)
git merge-base --is-ancestor "$F26" HEAD          # rc 0
git show --name-only --format= HEAD | grep -F -f <(awk '!/^#/ && NF {print $1}' data/expected/profile-predictions.ids)   # no output
```

## O1's branch, taken: the four `memmap.device.*.fill` fields are MEASURED

`measured=29 unmeasured=0`. The four device `fill` fields are measured through the probe's committed
compiled table read of `ivs_mm_devices[i][IVS_MEMSYS_DEVICE_*].fill`, which is
`tests/profile/profile_variant_members.h`'s `IVS_PV_DEVICE_READER` row for each of `psg8`, `ram8`,
`stic14` and `stub`. The reversal, printed with the figure: **`ivs_mm_devices` has no public accessor;
the observed value is the probe's committed table read of the device row's `fill` slot. A reviewer who
holds that only a public accessor or a behavioural bus read counts makes these four `unmeasured`:
`measured=25 unmeasured=4`, and the milestone's title is not earned (K2).** The branch taken is the
recommended one, recorded in 27-01's O1 and honoured here.

## O2's branch, taken: `memmap.undriven_read` is measured through the registry row

`memmap.undriven_read`'s `device_row.fill` denotes the registry row's `undriven_fill`
(`core/src/memmap/memsys.h:152` carries the field id as the trailing annotation on that slot), so the
row is a measurement of that member and `live=1`. The reversal: the strict reading -- that the label
names a DEVICE row's fill, which is O1's member and not the registry's -- would make this field the
`probe-member-absent` stand-in's real subject and `unmeasured`, at the cost of one field and the
milestone's title. The frozen prediction is never edited either way (W19).

## The branch taken (plan 27-03 Task 2)

### The falsifier's own line, quoted

```
-- profile-dependents-prediction compared=31 differed=0
-- profile pass records=155 fields=155 unknown-fields=48 classified=48 inert-gated=5 inert-adjudicated=1 policy-refused=13 measurable=29 deferred=0 predicted=29 partition=48/48 inert-keys=6 policy-rows=13/13 inert-reads=0 class-join=48/48 discharge-rows=21 discharge-resolved=11/11 debt-sources=2 debt-rows=7 profile-selftest=27/27 class-vocab=5 deferral-vocab=4 applicable-vocab=3 discharge-vocab=3 denotation=3/3
```

`compared=31` is 19 fields with the `-` sentinel + 8 with one dependent + 2 with two = 31 KEYS, while
`measured` is 29 FIELDS: the two figures count different things on purpose and neither is a miscount.

### The deviation branch: taken as ZERO, and the pin is unchanged

`differed=0`, so `data/expected/profile-deviations.ids` stays `rows 0` and
`.planning/phases/27-the-measured-set/27-DEVIATIONS/` does not exist -- there is nothing to append, and
a phantom record would be a lie the pin's other direction refuses.

All 29 `observed` tokens were compared to their predictions' `observable_expected` BEFORE anything was
committed (T-27-16): **zero spelling differences and zero integer differences**, so the classification
this plan owes never had to be made. Had a token differed in SPELLING with equal integers, that would
have been a renderer defect fixed in `tests/profile/profile_variant_probe.c` and the census re-run --
never a deviation; only a difference in the INTEGERS would have become an appended deviation with its
own commit. No formatting artefact is recorded as a finding.

### The pin's two directions, proved on a throwaway tree (both probes discarded)

The deviation pin is only worth a figure if BOTH of its refusals fire. A scratch copy of the tree
(`/tmp`, since removed) was run twice through `tools/check/steps/profile.sh`:

```
# probe A -- a measurement row edited to bus_count=99, the pin left at `rows 0`
-- profile-dependents-prediction compared=31 differed=1
-- FAIL profile-deviations-stale: differed (printed 1, expected 0)

# probe B -- the row restored, the pin set to `rows 1`
-- profile-dependents-prediction compared=31 differed=0
-- FAIL profile-deviations-stale: differed (printed 0, expected 1)
```

So an unrecorded difference cannot ship and a recorded one cannot be a phantom, and the real tree
prints neither line -- which is the liveness guard for both.

### O1's branch, with its figure and its reversal

**`measured=29 unmeasured=0`.** The four `memmap.device.*.fill` fields are measured through the probe's
committed compiled table read of `ivs_mm_devices[i][IVS_MEMSYS_DEVICE_*].fill` (the
`IVS_PV_DEVICE_READER` rows in `tests/profile/profile_variant_members.h`), and each of the four logs
carries its own `live=1`. The reversal, in the words it must be read with: **`ivs_mm_devices` has no
public accessor; the observed value is the probe's committed table read of the device row's `fill` slot.
A reviewer who holds that only a public accessor or a behavioural bus read counts makes these four
`unmeasured`: `measured=25 unmeasured=4`, and the milestone's title is not earned (K2).**

### O2's branch, with its reversal

`memmap.undriven_read` is measured through the registry row's `undriven_fill`
(`core/src/memmap/memsys.h:152`), so its row is a measurement of that member and `live=1`. The
reversal: the strict reading -- that `device_row.fill` names a DEVICE row's fill, which is O1's member
and not the registry's -- would make the field `unmeasured` at the cost of one field and the title.

### I14: the rows were TAKEN ONCE AND PINNED

The 29 rows and 29 logs are a single observation of this tree against itself, and the measurement is
printed, never implied: `data/expected/profile-measurements-open.ids` arms the comparison, the
`live` pin holds one row per field, and the falsifier prints `compared=`/`differed=` on every run. The
honest half of that: **the rows were taken once and pinned**, so a later generator or profile change can
invalidate a row without the gate noticing -- the gate compares the row to the frozen prediction, not to
a fresh run. Re-running the act is this record's commands; nothing here re-runs it for you.

## The roots' removal, measured at this plan's exit

```sh
$ rm -rf build/dev/profile-variant/census-a build/dev/profile-variant/census-b
$ ls -d build/dev/profile-variant/census-* 2>/dev/null | wc -l
0
$ rm -f build/dev/tests/ivs_pv_probe_census_a build/dev/tests/ivs_pv_probe_census_b
$ cmake --build --preset dev
ninja: no work to do.
$ ls -d build/dev/profile-variant/census-* 2>/dev/null | wc -l ; ls build/dev/tests/ivs_pv_probe_census_* 2>/dev/null | wc -l
0
0
```

That last pair is T-27-19's live demonstration and not a claim: with both binaries deleted, a bare
`cmake --build --preset dev` reported no work and produced neither a binary nor a root, so neither
census chain is reachable from the default dev build. The two manifests (`fields-a.ids`, `fields-b.ids`)
stay as cheap build-tree input; neither is a root and neither holds a generated table.
