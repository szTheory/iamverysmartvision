---
phase: 26-classify-and-freeze
plan: 02
subsystem: gate/classification
tags: [tool-13, a8-ledger-freeze, mutation-probe, policy-pointer-limb, inert-read-tripwire, aliases-adjudication, amendment-note, profile-dependents, important-gates]

requires:
  - phase: 26-classify-and-freeze
    plan: 01
    provides: the derived class, the partition over the PIN's rows, the class count pin with `classified` compared, the `reason` schema key, the inert-keys stat and the in-step selftest harness
  - phase: 25-the-applicability-vocabulary
    plan: 01
    provides: the profile-dependents kind, the `not-applicable: <reason>` grammar, the declared-open pin mechanism

provides:
  - "data/profile-dependents.json: 48 rows, one per unknown-default-chosen field id, every `applies` cell the measured outcome of a mutation probe"
  - "data/expected/profile-dependents.ids at 48 and data/expected/profile-dependents-open.ids flipped to `rows 48` in ONE commit (A8)"
  - "data/expected/profile-classes-count.ids carrying the measured 48 / 5 / 1 / 13 / 29 / 0 / 0 / 12"
  - "the profile-dependents-policy limb: one token, five shapes, guarded so a missing file or line refuses by name instead of FATAL-ing; policy-rows=<ok>/<rows> beside inert-keys"
  - "the inert-read tripwire: the four generators read once and cached (their absence too), each inert field id searched literally, inert-reads=<n> beside inert-keys=<k>, with the prefix-branch residual stated"
  - "two in-step cases (profile-selftest=17/17) and two mutant registry rows under the existing profile-dependents name; gates=165 lines=454"
  - "the appended TOOL-13 amendment note in .planning/REQUIREMENTS.md (minted text unedited) and the aliases adjudication's dated line"
affects: [plan 26-03 (A9: the 29 predictions, the predicted comparison and the pin's live flip), phases 27/29 (every row that cites a class word)]

actuals:
  tokens: 11224   # git diff 21ee7d96..HEAD | awk '/^[+-][^+-]/{n+=length($0)+1}END{print n}' = 44,897 chars / 4
  tasks: 3
  commits: 3      # MEASURED: git rev-list --count 21ee7d96..HEAD = 3 at SUMMARY write
  plan_head_before: 21ee7d963c53660e70cce4f641909689eb58d0c0
  plan_head_after: 112d9d8d   # measured at SUMMARY write; the final HEAD is the commit carrying this SUMMARY
  estimate_tokens: 112000

tech-stack:
  added: []
  patterns:
    - "a class is decided by a MUTATION, not a grep: one legal alternate per field, the four generators re-run against a one-profile scratch root, outputs diffed; the probe is throwaway and never a gate limb"
    - "one refusal token with N shapes, the source-ledger-freeze-stale precedent: profile-dependents-policy carries (shape) (no such file) (no such line) (no refusal call) (value <token>)"
    - "guard a read BEFORE it can FATAL: an unguarded file(READ) on an absent generator and an out-of-range list(GET) are both CMake FATAL_ERRORs, so a stand-in would die instead of refusing and would prove nothing (measured)"
    - "print a limb's own denominator BESIDE the figure it guards: policy-rows=<ok>/<rows> beside inert-keys, inert-reads=<n> beside inert-keys=<k>"
    - "a tripwire is not the proof: the scan is cheap and says so in its header, names its residual (a prefix-branch read leaves no literal occurrence), and the probe is why the class is still right"
    - "a frozen oracle takes a correction as an APPENDED note with its own commit; the minted token is never edited (W9/I9)"

key-files:
  created:
    - data/profile-dependents.json
    - .planning/phases/26-classify-and-freeze/26-02-SUMMARY.md
  modified:
    - data/expected/profile-dependents.ids
    - data/expected/profile-dependents-open.ids
    - data/expected/profile-classes-count.ids
    - tools/check/kinds/profile-dependents.cmake
    - tools/check/steps/profile.sh
    - data/expected/profile-selftests.ids
    - tools/check/controls/_good/tree/data/expected/profile-selftests.ids
    - data/expected/important-gates.ids
    - data/expected/important-gates-count.ids
    - .planning/REQUIREMENTS.md
    - .planning/ROADMAP.md
    - .planning/STATE.md

key-decisions:
  - "the probe's alternate for each field had to be LEGAL under every range and relation the generator enforces (P3): a +-1 probe produces 27 refusals of which only 13 are closed-set refusals, so the alternates were chosen per field from the generator's own ranges"
  - "two generated member names contain the word `frame`, and W18.1's owner-observable refusal is LIVE on that word (its boundary class makes `_` and `-` separators): for `stic.frame_phase_ticks` and `stic.display_latch_cleared_each_frame` the `observable` cell states the observation in words and the literal member name is carried in `evidence`, where the rule does not reach and where it is still checkable. Weakening the refusal was not an option."
  - "the frozen `8/1/4` is wrong on NINE fields, not eight: only 4 rows were called policy-refused and 13 are, so exactly nine rows changed class into it (3 out of inert-gated, 6 out of measurable). The arithmetic is stated in the appended note and the ROADMAP's plan-26-01 `eight` is left as recorded."
  - "`aliases` is `inert-adjudicated` with `discharge=review`; the 14 hits are enumerated in two families by two commands in the row's own note, and the dated adjudication line lives in this SUMMARY (W22's review -> a committed record plus a dated line)"
  - "the policy limb fires INSIDE hook_record right after the derivation, so the class and the check can never disagree about which rows owe a pointer; the inert list is collected in the same place, so the tripwire scans exactly the rows the hook classified inert"
  - "the four generator stand-ins go in the BASE scratch tree, not in one case's tree: both new limbs read all four, and the tripwire refuses an absent one by name, so a case that planted only the file it mutates would go red for a reason it did not mean to test"

metrics:
  duration: "about 45 minutes (three tasks, three commits)"
  completed: 2026-11-30
  gate: "step-level green: steps=38 controls=420/420 gates=165 lines=454 profile-selftest=17/17; the full gate and the container gate are the orchestrator's phase-exit run"
status: complete
---

# Phase 26 Plan 02: The 48 Measured Rows and the A8 Freeze Summary

The ledger's 48 rows are now a **measurement** rather than a search: one legal alternate value per
field, the four `-P` generators re-run against a one-profile scratch root, outputs diffed against a
base run, and the outcome transcribed. The measured split is **13 policy-refused / 5 inert-gated /
1 inert-adjudicated / 29 measurable / 0 deferred**, and `13 + 5 + 1 + 29 + 0 = 48`. Both declared-state
pins flipped in the same commit as the rows (A8), and the two limbs that make the cells checkable
landed with their stand-ins: `policy-rows=13/13` beside `inert-keys=6` and `inert-reads=0`.

## The window at this plan's start commit

```sh
$ git rev-parse HEAD
21ee7d963c53660e70cce4f641909689eb58d0c0
$ for c in 13 8 10 9 11; do printf 'col%s: ' "$c"; tail -5 .planning/ci-runs.tsv | cut -f"$c" | sort -n \
    | awk '{a[NR]=$1} END {printf "%s,%s,%s,%s,%s -> %s\n", a[1],a[2],a[3],a[4],a[5],a[3]}'; done
col13: 424,428,432,519,529 -> 432
col8: 36,36,36,41,42 -> 36
col10: 134,140,144,159,167 -> 144
col9: 98,104,108,118,125 -> 108
col11: 147,153,156,173,176 -> 156
$ awk '!/^#/ && NF { n++; if (NF==4 && $1 ~ /^[a-z0-9][a-z0-9-]*$/ && ($2=="fault"||$2=="control"||$2=="mutant")) g[$1]=1 }
       END { ng=0; for (x in g) ng++; print "gates=" ng, "lines=" n }' data/expected/important-gates.ids
gates=165 lines=452
$ awk '!/^#/ && NF' data/expected/profile-selftests.ids | wc -l
      15
$ python3 -c 'import json;f=json.load(open("data/profiles/intv-2609-ntsc-family-p1.json"))["fields"];print(len(f),sum(1 for v in f.values() if v.get("tag")=="unknown-default-chosen"))'
155 48
```

`cpu_s` **432**, `build_s` **36**, `gate_s` **144**, `test_s` **108**, `total_s` **156** — the last-five
medians, unchanged from `0f75bde2`. The plan priced **0.11** against the 1.18 line from this window.
The plan's own text said `total_s` **159**; the file's current median is **156** and the tree's figure
was preferred, as 26-01 did.

## The probe: one throwaway run, recorded so a stranger can repeat it

Never a gate limb. Measured cost: the four generators run in **0.94 s** on a clean one-profile root
(0.24 + 0.09 + 0.51 + 0.17 s), so 48 fields is about **75 s** local including the per-field tree copy —
a gate-time version would be ~**59x** this phase's hosted line (P14). The scratch root was deleted in
the same run and its absence is proved below.

```sh
T=$(mktemp -d "$TMPDIR/ivs-probe.XXXXXX"); mkdir -p "$T/tree"; cp -R data "$T/tree/"
for g in Memmap Psg Stic Ctrl; do
  cmake -DROOT="$T/tree" -DOUT="$T/base.$g.inc" -P cmake/Ivs${g}Table.cmake || exit 1; done
# per field: cp -R "$T/tree" "$T/m"; rewrite ONLY that field's `value` in
#   "$T/m/data/profiles/intv-2609-ntsc-family-p1.json" (a one-line python3 rewrite of the throwaway
#   tree -- python3 is used here and nowhere else, and never inside a gate step);
#   for g in Memmap Psg Stic Ctrl; do cmake -DROOT="$T/m" -DOUT="$T/m.$g.inc" -P cmake/Ivs${g}Table.cmake
#     || { refused; break; }; cmp "$T/base.$g.inc" "$T/m.$g.inc" || moved; done
rm -rf "$T"
$ ls -d "$TMPDIR"/ivs-* 2>/dev/null | wc -l
       0
```

`refused` = a generator exits non-zero and its message names the closed set; `identical` = all four
`cmp`-clean; `moved` = the differing lines, filtered to designated-initializer members. The body-digest
row differs in every `moved` case as well, which is why the member list below is the *initializer*
members and not "the lines that differ".

```
PROBE-FIELDS=48
PROBE-TOTAL identical=6 moved=29 refused=13
```

### The 48-line outcome table (verbatim from the probe's own output, shortened only in the detail column)

| field | outcome | detail |
|---|---|---|
| `aliases` | identical | accepted; all four includes byte-identical |
| `board_revision` | identical | accepted; all four includes byte-identical |
| `bus.line_sample_lag_cpu_cycles` | moved | accepted; moves `.line_sample_lag_cycles = 2u, .line_sample_lag_ticks = 8u,` |
| `cartridge.slots` | identical | accepted; all four includes byte-identical |
| `cpu.ebci_default` | identical | accepted; all four includes byte-identical |
| `cpu.interrupt_accept_clears_intff` | moved | accepted; moves the registry row's intff word (the row `{"intv-2609-ntsc-family-p1", 0x1000u, 0x1004u, 0xFFFFu, 0x4000u, 0xFFFFu, 4u, 1u, 0u, 2u,`) |
| `input.port_output_read` | refused | refused at `cmake/IvsPsgTable.cmake:239` |
| `memmap.cart_span` | moved | accepted; moves `_Static_assert(48896u <= IVS_MEMSYS_CART_WORDS, ...)` and the span row |
| `memmap.device.psg8` | moved | accepted; moves the psg8 device record |
| `memmap.device.ram8` | moved | accepted; moves the ram8 device record |
| `memmap.device.stic14` | moved | accepted; moves the stic14 device record |
| `memmap.device.stub` | moved | accepted; moves the stub device record |
| `memmap.undriven_read` | moved | accepted; moves the device row and the granule tables |
| `power_on_fill.gram` | refused | refused at `cmake/IvsMemmapTable.cmake:287` |
| `power_on_fill.psg` | refused | refused at `cmake/IvsMemmapTable.cmake:287` |
| `power_on_fill.ram` | refused | refused at `cmake/IvsMemmapTable.cmake:287` |
| `power_on_fill.stic` | refused | refused at `cmake/IvsMemmapTable.cmake:287` |
| `psg.clock_phase_ticks` | refused | refused at `cmake/IvsPsgTable.cmake:481` |
| `psg.counter_model` | refused | refused at `cmake/IvsPsgTable.cmake:294` |
| `psg.mirrors` | refused | refused at `cmake/IvsPsgTable.cmake:221` |
| `psg.mixer.port_dir_bits` | moved | accepted; moves the output word of the port-dir row (`0xFFu, 1u, {6u, 7u}, 0u,`) |
| `psg.noise.lfsr` | moved | accepted; moves `.noise_galois_mask = 73728u, .noise_seed = 2u,` |
| `psg.period_zero.noise` | moved | accepted; moves `.period_zero_noise = 31u, .noise_steps_per_np = 2u,` |
| `psg.reset` | refused | refused at `cmake/IvsPsgTable.cmake:406` |
| `psg.write_strobe_ticks` | moved | accepted; moves `.write_strobe_ticks = 1u, .max_unit_ticks = 468u,` |
| `reset.flags` | identical | accepted; all four includes byte-identical |
| `reset.registers_other` | identical | accepted; all four includes byte-identical |
| `stic.access_gating_when_off` | refused | refused at `cmake/IvsSticTable.cmake:375` |
| `stic.access_strobe_ticks` | moved | accepted; moves `.access_strobe_ticks = 1u,` |
| `stic.bus.count` | moved | accepted; moves `.bus_count = 12u, .bus_rows = 12u,` |
| `stic.bus.fetch_offset_cpu_cycles` | moved | accepted; moves `.bus_fetch_offset_cycles = 58u, .bus_fetch_offset_ticks = 232u,` |
| `stic.bus.first_start_cpu_cycles` | moved | accepted; moves `.bus_first_start_cycles = 3792u, .bus_first_start_ticks = 15168u,` |
| `stic.display_latch_cleared_each_frame` | moved | accepted; moves `.display_latch_cleared_each_frame = 0u,` |
| `stic.frame_phase_ticks` | moved | accepted; moves `.frame_phase_ticks = 1u,` |
| `stic.late_grant` | refused | refused at `cmake/IvsSticTable.cmake:374` |
| `stic.power_on` | moved | accepted; moves `.power_on_display_latch = 1u,` |
| `video.border_ext_strip` | moved | accepted; moves `.video_border_ext_cols = 9u,` |
| `video.border_follows_delay` | moved | accepted; moves `.video_border_follows_delay = 1u,` |
| `video.collision_border_bit` | moved | accepted; moves `.video_collision_border_bit = 0u,` |
| `video.collision_display_off` | moved | accepted; moves `.video_collision_display_off = 1u,` |
| `video.collision_offscreen` | moved | accepted; moves `.video_collision_offscreen = 0u,` |
| `video.collision_x0_interacts` | moved | accepted; moves `.video_collision_x0_interacts = 1u,` |
| `video.delay_exposed_fill` | moved | accepted; moves `.video_delay_exposed_fill = 1u,` |
| `video.delay_mob_in_exposed` | moved | accepted; moves `.video_delay_mob_in_exposed = 1u,` |
| `video.display_off_fill` | refused | refused at `cmake/IvsSticTable.cmake:384` |
| `video.last_card_column_drop` | refused | refused at `cmake/IvsSticTable.cmake:385` |
| `video.mob_line_sample` | moved | accepted; moves `.video_mob_line_sample = 1u,` |
| `video.mob_prio_hides` | moved | accepted; moves `.video_mob_prio_hides = 1u,` |

**The refusal messages, from the cited lines themselves** (the token the gate requires is on each):
`power-on fill 'ones' is not zero (only zero is implemented)` (x4) / `value 'even' is not 'none' (only
an undecoded repeat is implemented, C74)` / `value 'zero' is not 'latch' (only the latch read of an
output port is implemented, C65)` / `value 'up-count' is not 'down-reload' (the only counter model
implemented, C12)` / `envelope 'free' is not 'held-0' (the envelope holds level 0 until the first shape
write)` / `value 1 is not 0 (only phase 0 is implemented, C76)` / `no waiting-for-grant policy is
implemented` / `no other access-gating policy is implemented` / `no other display-off fill is
implemented` / `no left clip of the 20th card column is implemented`.

**`psg.reset`'s pointer note:** the mutated member is `envelope`; the same generator compares six
members — `:390` (lfsr), `:394` (envelope), `:398`/`:402` (the `registers`/`tone_output` pair) and
`:406` — and the row cites the one whose call performs the refusal it names.

### The three near-misses the probe reproduces

```
ACCEPT base run: four generators, rc=0
NEAR-MISS1 closed-set refusal reproduced     power_on_fill.ram -> ones:
  CMake Error at cmake/IvsMemmapTable.cmake:287: power-on fill 'ones' is not zero (only zero is implemented)
NEAR-MISS2 byte-identical acceptance reproduced   board_revision -> revision-other: 4/4 cmp-silent
NEAR-MISS3 moved member reproduced            stic.bus.count -> 12: .bus_count = 12u, .bus_rows = 12u,
NEAR-MISS4 partition 47/48                    one row removed, pin left at rows 48:
  -- FAIL profile-classes-count-stale: classified (printed 47, expected 48)
  -- FAIL profile-classes-count-stale: measurable (printed 28, expected 29)
  -- FAIL profile-dependents-partition: 47/48
```

## Task 1 — the 48 rows and both pin flips, in one commit (A8)

Commit **`16230a22`**. Four files, one commit: the 48 rows, the 48-id inventory, the `-open.ids` flip
to `rows 48` with the `until` line removed, and the real class count pin. They cannot be split: a
zero-row collection cannot pass `records.cmake`, so the pin is what makes a zero-row state a
*declaration* instead of a refusal (P5).

```
$ ROOT=$PWD CHECK_DIR=$PWD/tools/check FILELIST=$FL sh tools/check/steps/profile.sh | tail -1
-- profile pass records=155 fields=155 unknown-fields=48 classified=48 inert-gated=5
   inert-adjudicated=1 policy-refused=13 measurable=29 deferred=0 predicted=0 partition=48/48
   inert-keys=6 class-join=48/48 discharge-rows=21 discharge-resolved=11/11 debt-sources=2
   debt-rows=7 profile-selftest=15/15 class-vocab=5 deferral-vocab=4 applicable-vocab=3
   discharge-vocab=3 denotation=3/3
$ ... | grep -c '^-- field='
      48
```

`inert-keys=6` and `class-join=48/48` are on the pass line (26-01's splice), `inert-reads=0` and
`policy-rows=13/13` join them in Task 2. `classified 48` is **compared** to its pin like the other
five; `predicted 0` stays **carried and not compared** until 26-03, and the pin file's header says so.

### The `measurable-floor` derivation, with both numbers

```
$ awk '!/^#/ && NF' data/expected/tests/video.ids | grep -c 'default-pinned'
      13
```

**12** of those 13 ids name a field of the 48 in their own comment or body
(`video.hdelay.default-pinned.range` says in its own comment that there is no field for it), and those
12 ids name **10 distinct fields** of the 48 (two ids pin `video.mob_line_sample`). The floor is
pinned at the **id** count, **12** — the smaller of the two figures that can be defended as a lower
bound on `measurable` — and the pin's header states both numbers so a reader is not misled about the
units.

## Task 2 — the two limbs and their stand-ins

Commit **`3c885dea`**. Six files.

**The policy pointer limb** (`profile-dependents-policy`, ONE token with FIVE shapes): fires inside
`hook_record` after the class is derived, so the class and the check cannot disagree about which rows
owe a pointer. It parses `evidence` as `<path>:<line> value=<token>`, **guards both reads before either
can FATAL** (`(no such file)`, `(no such line)` — an unguarded `file(READ)` and an out-of-range
`list(GET)` are both CMake FATAL_ERRORs, so a stand-in would die instead of refusing and would prove
nothing), then requires a refusal call (`mm_fail|pt_fail|st_fail|ct_fail|st_policy`) on the line and the
row's value token literally on it. It prints `policy-rows=<ok>/<rows>` beside `inert-keys`.

**The inert-read tripwire** (`profile-dependents-inert-read`): reads each of the four generators once,
caches the text **and the absence** in GLOBAL properties, and searches each inert row's field id
literally, computing the 1-based line number. `inert-reads=<n>` prints beside `inert-keys=<k>` so a
scanner that read no file cannot read as zero reads. Its header states plainly that it is a
**tripwire, not the proof** — the proof is the probe the gate cannot afford — and names the residual: a
generator that reads an inert field through a **prefix branch** (`elseif(k MATCHES "^<prefix>[.]")`, the
`power_on_fill` shape at `cmake/IvsMemmapTable.cmake:280-289`) reads it while no literal occurrence
exists, so the tripwire would stay silent. That shape is exactly why the class comes from the probe.

| case | token it prints |
|---|---|
| `classes-policy` | `profile-dependents-policy: model/cmake/IvsPsgTable.cmake:9999 (no such line)` |
| `classes-inert-read` | `profile-dependents-inert-read: model/IvsMemmapTable.cmake:4` |

The four generator stand-ins are planted in the **base** scratch tree (three comment lines, no field
id), not in one case's tree: both limbs read all four, and the tripwire refuses an absent one by name
(`profile-dependents-inert-source: <basename> (missing)`, cached so it fires once per file), so a case
that planted only the file it mutates would go red for a reason it did not mean to test. The 26-01
writers were **extended, not duplicated**: `_pd_ledger` gained optional `<evidence>` and `<applies>`,
`_pd_classpin` gained optional `<policy-refused>`.

```
$ ROOT=$PWD CHECK_DIR=$PWD/tools/check FILELIST=$FL sh tools/check/steps/profile.sh | tail -1
-- profile pass ... partition=48/48 inert-keys=6 policy-rows=13/13 inert-reads=0 class-join=48/48
   ... profile-selftest=17/17 class-vocab=5 deferral-vocab=4 applicable-vocab=3 discharge-vocab=3 denotation=3/3
$ ROOT=$PWD ... dash tools/check/steps/profile.sh | tail -1
   (byte-identical to the sh line above)
$ awk '...' data/expected/important-gates.ids
gates=165 lines=454
$ ROOT=$PWD ... sh tools/check/steps/important-gates.sh | tail -1
-- important-gates pass gates=165 lines=454
```

Both new cases are in **both** inventories (`data/expected/profile-selftests.ids` and
`tools/check/controls/_good/tree/data/expected/profile-selftests.ids`): `15 -> 17`. Two `mutant` rows
land at the END of the registry under the **existing** `profile-dependents` name, so `gates` stays 165
and only `lines` moves `452 -> 454`; no toy registry and no toy count file moves (the toy row already
covers TOOL-13, and the toy trees carry no `cmake/Ivs*Table.cmake` for the tripwire to scan).

The two profile controls, run filtered (the filtered run's `control-inventory-orphan` lines are the
artifact of supplying three directories, not a finding):

```
control ok   _good/profile
control ok   profile-dependents-rights
control ok   profile-vocab-discharge
controls=2/2
```

## Task 3 — the amendment note, the adjudication line, the container gate

Commit **`112d9d8d`**. `.planning/REQUIREMENTS.md` only. The minted TOOL-13 text is **not edited**:
the correction is an **appended note** (W9/I9, lesson 21) carrying the probe's command sequence, the
arithmetic, the nine-field enumeration with each refusal line named, the statement that no mechanism
changes, the authority (`.planning/AUTONOMY.md` §1) and the three disagreeing greps (literal key 39/9,
leaf name 43/5, read-macro scan 22, the third figure's direction ambiguous).

**Adjudication, 2026-11-29 (Phase 26):** `aliases` is **inert-adjudicated** — the probe accepted a
fourth alias entry and left all four generated includes byte-identical, so no generator reads the
field, and no mechanism can decide whether the alias list is right. Its 14 hits at HEAD are enumerated
in two named families, each produced by its own command: **`stic-alias` x12** by
`grep -rn 'stic\.alias' data/expected/` (1 field id in `profile-fields.ids`, 2 fault prefixes in
`faults/stic.ids`, 8 test ids in `tests/stic.ids` plus the plan-06-06 comment line that names the
family) and **`cp1610-opcode-aliases` x2** by `grep -n 'aliases' tools/check/schema/cp1610-row.txt`
(the `keys` line and the `req aliases ARRAY` line). A single-pattern grep cannot produce 14: the STIC
ids are spelled `stic.alias...` and the schema keys are spelled `aliases`, so no one pattern matches
both. This dated line is what the row's `review` discharge points at (W22).

**The container gate: `not run: <reason>`.** This dispatch's budget excludes it — the full gate and the
Ubuntu container gate are the orchestrator's phase-exit run — so it is recorded here as a debt row and
**never** as a pass. `docker` was not queried and no `ivs-` container, image or volume was created.

## The plan's exit block, in GUARDRAILS §4.2's order

| limb | result |
|---|---|
| both shells, sequentially | `sh tools/check/steps/profile.sh` and `dash …` print byte-identical pass lines; both green |
| the container gate (W16) | **not run: the dispatch budget excludes it** (orchestrator's phase exit) |
| `sh tools/hygiene.sh --tree` | `-- hygiene pass mode=tree hygiene-files=3156 hygiene-selftest=3/3` |
| `git diff --name-only <start>..HEAD -- data/profiles/` | **empty** (I12: this plan adds no file there; 26-03 adds only `predictions/`) |
| `steps` / `controls` | **38** / **420** — unmoved |
| `faults` / `goldens` / `fields` / `unknown-fields` | **238** / **29** / **155** / **48** — unmoved |
| `gates` / `lines` | **165** / **454** (from `data/expected/important-gates.ids`) |
| `profile-selftest` | **17/17** |
| non-ASCII under `data/` or `tools/` | **none** (`LC_ALL=C grep -P '[^\x00-\x7F]'` over every touched file: no output) |
| temp trees | **none** (`ls -d "$TMPDIR"/ivs-*` -> 0); the two control/tree scratch dirs were removed in their own commands |
| claims | `claims=29 provisional=28   # no phase of v0.6.0 can mint: no tag moves, no source is read, no handoff resolves` |

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 2 — the live W18.1 refusal collides with two planned `observable` cells]**
- **Found during:** Task 1, first run of the step (measured: `profile-dependents-owner-observable:
  stic.display_latch_cleared_each_frame` and `…: stic.frame_phase_ticks`).
- **Issue:** the plan's table says `observable` = the member name, but two generated member names
  contain the word `frame`, and W18.1's owner-observable refusal fires on that word (its boundary class
  makes `_` and `-` separators, so `each_frame` and `frame_phase_ticks` both match). The refusal is
  correct and live; weakening it was not an option.
- **Fix:** for those two rows the `observable` cell states the observation in words ("the phase offset,
  in ticks, of the STIC timing record"; "the latch-cleared-each-refresh word of the STIC state record")
  and the literal member name is carried in `evidence`, where the rule does not reach and where it is
  still checkable.
- **Files modified:** `data/profile-dependents.json`. **Commit:** `16230a22`.

**2. [Rule 1 — a shell quoting bug in the extended writer]**
- **Found during:** Task 2, first `sh -n` of the extended `steps/profile.sh`.
- **Issue:** `_pd_ev=${2:-the selftest row states this tree's state}` — the apostrophe in the default
  word opened a single quote inside `${…}` and made the whole step unparseable (measured).
- **Fix:** the default is double-quoted: `${2:-"the selftest row states this tree's state"}`.
- **Files modified:** `tools/check/steps/profile.sh`. **Commit:** `3c885dea`.

### Recorded departures

- **The frozen figure is wrong on nine fields, not eight.** The plan (and ROADMAP's plan-26-01 note)
  says eight. Arithmetic from committed files: only 4 rows were called `policy-refused` and 13 are, so
  exactly nine rows changed class into it — three out of `inert-gated` (the three `power_on_fill`
  fills) and six out of `measurable` (`power_on_fill.stic`, `psg.clock_phase_ticks`, `stic.late_grant`,
  `stic.access_gating_when_off`, `video.display_off_fill`, `video.last_card_column_drop`). The appended
  note states nine with that arithmetic and the ROADMAP note is left as recorded (append-only).
- **`aliases`' family split is 12 / 2, and the 12 includes one comment line.** `grep -rn 'stic\.alias'
  data/expected/` returns 12 hits: 1 field id, 2 fault prefixes, 8 test ids and the plan-06-06 comment
  line that names the family. The plan called the last group "9 test ids"; the command's own output is
  8 ids plus 1 comment, and the row's note states exactly what the command prints. The total (14) and
  the two family names are unchanged.
- **`inert-keys` and `policy-rows`/`inert-reads` are on the pass line, not beside it.** The plan's §5
  comment shows them as separate STATUS lines; 26-01's splice already puts `inert-keys` on the pass
  line, and the two new `gate_stat` figures join it in the same suffix. They also print as STATUS twins
  so a FAILING run still carries them (LO-05).
- **The container gate is a visible `not run`**, per this dispatch's budget, not a pass.

## Known Stubs

None. Every cell of all 48 rows is a measurement of this tree at this commit; `predicted 0` is the
honest state until 26-03 writes the prediction files, and the pin's header says so.

## Open Items

1. `predicted 0` is **carried and not compared** — 26-03 adds the comparison in the same commit as the
   prediction files it counts.
2. `deferred=0` is the honest measured outcome: three of the four deferral words are committed with no
   row citing them. Phase 29's close repeats this rather than implying the deferral vocabulary was used.
3. The inert tripwire's **residual** (a prefix-branch read evades a literal scan) is stated in the
   kind's header and above; the probe is why the class is right, and the tripwire is a tripwire.
4. `profile-dependents-inert-source` (an absent generator) has no in-step case: it is proved by
   inspection only (the guard is `if(EXISTS …)` before the `file(READ)`, and the absence is cached so
   it fires once per file). Adding a case would need a fourth registry row this plan did not budget.
5. The full gate (`sh tools/gate.sh` and `dash tools/gate.sh`) and the Ubuntu container gate are the
   orchestrator's phase-exit run, not this plan's.
6. The 31 parked records-debt rows keep their rows and owners (R16, D-74); the consulted-count refusal
   stays an accepted debt row (D1) with its reversal.

## Self-Check: PASSED

```
FOUND: data/profile-dependents.json                       (48 rows)
FOUND: data/expected/profile-dependents.ids               (48 ids)
FOUND: data/expected/profile-dependents-open.ids          (rows 48, no until line)
FOUND: data/expected/profile-classes-count.ids            (the nine measured figures)
FOUND: 16230a22  16230a22 feat(26-02): the 48 measured ledger rows and the A8 freeze
FOUND: 3c885dea  3c885dea feat(26-02): the policy pointer limb and the inert-read tripwire
FOUND: 112d9d8d  112d9d8d docs(26-02): append the TOOL-13 amendment note
```
