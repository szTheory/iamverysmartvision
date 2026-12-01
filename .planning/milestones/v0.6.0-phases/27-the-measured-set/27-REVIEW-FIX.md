# Phase 27 — the code review and its fix record

**Review:** `27-REVIEW.md` (`status: findings`, 3 high, 6 medium, 6 low), run after plans 27-01..27-04
completed.
**Fix commits:** `e57aa34d`, `3d2a5d7a`, `bebed820`, `44a167f8`, `48e2b30c`, `7dd913ee`, `16cafeef`,
`0196907f` — eight atomic commits, one per finding group, each carrying its own measured evidence in
the commit message.
**Measured outcome of the fix (recomputed from the files at `0196907f`, not quoted):**

| figure | before the review | after the fix | where |
|---|---|---|---|
| `profile-selftest` | 27/27 | **42/42** | `data/expected/profile-selftests.ids` + the `_good` toy mirror |
| `lines` | 462 | **476** | `data/expected/important-gates.ids` (14 new refusal rows, no new gate name) |
| `gates` | 167 | **167** | unchanged: the new rows sit under existing names |
| `controls` | 420 | **420** | no control directory added |
| `steps` | 38 | **38** | the two new limbs ride inside the existing `profile` step |
| `covered / live / measured / differed / unmeasured / canary` | `4/4 29 29 0 0 not-run` | **unchanged** | the fix moved no measurement, no row and no pin value |

**Gate at `0196907f`:** `sh tools/gate.sh` and `dash tools/gate.sh` both `gate: PASS steps=38/38
controls=420/420 … gates=167 lines=476 … profile-selftest=42/42 covered=4/4 live=29 measured=29
differed=0 unmeasured=0 canary=not-run`, `cmp`-silent after normalising the timing lines. Container
gate (`sh tools/gate-linux.sh`, Ubuntu 24.04, gcc 13.3, dash) `gate: PASS`, `gate-linux: exit 0`, log
copied to `/tmp/ivs-gate-linux-<utc>.log` before anything else touched the tree; the only two
`-- FAIL` lines in it are the two `runner-selftest` **proof** lines that name what a control observed.

## Disposition, finding by finding

### High

- **H-1 — `live`'s two-substrate claim was false for seven rows. Fixed by correcting the claim, not
  the mechanism** (`7dd913ee`). The `ivs_profiles.inc` rows' generated-piece half is a constant 1,
  because that include's four region blocks encode a root-global region index (`14 × profile index`),
  so any two profiles in one root differ there whether or not the mutation touches the memory map.
  Those seven rows are now documented as **single-substrate** (`live` reduces to the member's compiled
  value); the other 22 keep both halves; a dropped mutation still reads `live=0`, so the verdict is
  unchanged. Corrected in place in the pin's live column, the probe's header and loop comment, the
  members header and `STATE.md`; **appended** as a dated note to the three SUMMARY files whose frozen
  lines carry the claim (never edited).
- **H-2 — sixteen refusal tokens with no stand-in, and a registry row claiming both directions while
  one was exercised.** Fixed (`3d2a5d7a`, `0196907f`). Every **reachable** refusal of the variant and
  measured limbs now has a committed stand-in: `variant-deviation-unrecorded` (the deviation pin's
  refusing direction — an unrecorded difference is refused by name), `live-count-stale`,
  `live-inventory-missing`, `canary-state-blank`, `canary-missing`, `canary-not-regular`,
  `canary-fields-two`, `canary-shape`, `canary-reason-absent`, `covered-include-missing`,
  `deviations-no-pin`, `probe-absent`, `canary-base`, `variant-live-token-absent`. Each is one line
  beyond a shared base fixture. `predictions-differ-one`'s registry prose now says what it proves.
- **H-3 — a blank read as agreement (W23).** Fixed (`e57aa34d`). The run path's comparison was
  guarded by `[ -n "$pv_probe_live" ]`, so a probe row carrying no `live=` token skipped the very
  comparison `profile-variant-not-live` exists for and the run printed `-- profile pass … canary=run
  live=29` at rc 0 with nothing compared. The token is now required and refused by name, and the
  stand-in `variant-live-token-absent` plants a well-formed run tree whose probe row omits only the
  verdict.

### Medium

- **M-1 (two parsers for one question).** Fixed (`bebed820`): one cmake start now reads every
  measurement entry with `string(JSON)` — the falsifier's own parser — and stats before opening.
  Stand-in `measured-field-one-line` is a **passing** case: a one-line document whose `rows` come
  first and carry their own `field` key must count as the document's, which a reader regressed to
  `sed` refuses.
- **M-2 (`EXISTS` then `file(READ)`; W21).** Fixed (`44a167f8`): `pv_require_regular` stats first
  (CMake has no `IS_REGULAR`, so `file(SIZE)`: a FIFO and a directory both measure 0) and refuses by
  name. Measured before: the old script returned 124 with no output under `timeout`.
- **M-3 (`file(REMOVE_RECURSE "${OUT}")` before any scratch-root check).** Fixed (`44a167f8`): `OUT`
  is refused by name when it is `/`, the tree, an ancestor of the tree, or inside `data/profiles/`.
  Because neither script is run by the gate (C6/D-75), the `profile` step gains a
  `-- profile-variant-generator` limb that runs the **real** script on scratch inputs, asserts both
  refusals and a liveness guard (a real profile must pass the W21 probe and fail at the next
  refusal). Depth-0 only, three cmake starts, no selftest case, no registry count moved.
- **M-4/M-5/M-6.** M-6's three unreachable refusals are named as defence in depth and **not counted
  as checks**; `profile-measured-exceeds` is deleted because the membership grep already forces the
  subset (`bebed820`). M-5's stale claims and the two dead guards are fixed in `48e2b30c`.
- **M-2/M-3 (the generator's location).** Fixed (`16cafeef`): the script is looked up under `ROOT`, so
  a tree with no `cmake/` prints a declared `not-asserted` row with its reason, while a tree that has
  a `cmake/` and has lost the committed script is still refused by name. Measured before: the
  `runner-selftest`'s `checkcopy` fixture took the whole step down
  (`steps=37/38, runner-selftest-missing: control-pass-line-not-last`).

### Low

All six fixed (`48e2b30c`): the three exit-token guards became shape checks (a dead guard is not a
check); the post-truncation length refusal was deleted (the pre-truncation check does the work); the
piece marker's `snprintf` truncation was replaced by a buffer sized from `IVS_MEMSYS_PROFILE_ID_CAP`
with a `_Static_assert` (no new runtime refusal); the toy count mirror's prose now agrees with its own
`57/61` pins; `not-asserted/4` became `not-asserted`; and the two census chains are guarded on their
manifest so a fresh dev configure exposes no target whose only outcome is a build error.

## Accepted debt (recorded, with reason and reversal)

| row | reason | reversal |
|---|---|---|
| the measured limb's three **unreachable-by-construction** guards (named in the step, not counted as checks) | each is defence in depth against a shape the preceding limb already refuses; a stand-in would have to manufacture an impossible state | a state that reaches one (then it is reachable and earns a stand-in) |
| the probe TU (557 lines) is compiled by **no gate step** — only by `--target ivs_pv_probe_canary`, on demand | D-75: the canary is not run in the gate, and compiling it there is the 4.12 hosted cpu-s the ceiling cannot afford | a measured canary build delta ≤ 1.94 hosted, or an owner decision to raise the 5.6 ceiling (D-75's own reversal) |
| `live` is single-substrate for the 7 `ivs_profiles.inc` rows | the memmap blocks encode a root-global region index, so the block-diff half cannot discriminate there | a per-profile-stable memmap piece (then the second substrate is restored for those rows) |

Nothing in this fix moved a tag, digest, snapshot literal, golden, claim or profile file; `I12` held
(`data/profiles/` gained only `measurements/`); no `ivs-` container, image, volume, temp tree or
background job was left behind.

---

## Appended note (2026-11-30) — a count moved after the Nyquist remediation

`27-VALIDATION.md` (the retroactive Nyquist audit) found the 29 raw probe logs read by no gate step
and closed it with one limb inside the existing `profile` step (`005a46bd`, `58f81223`). Two figures
quoted above moved, so they are recomputed here from the files and stated rather than left to drift:

| figure | in this record | now | why |
|---|---|---|---|
| `profile-selftest` | 42/42 | **47/47** | five stand-ins for the log limb's four refusal shapes and the generator limb's one |
| `lines` | 476 | **481** | five `mutant` rows under the EXISTING `profile-variant` gate name |

`gates` stays 167, `controls` stays 420, `steps` stays 38, and `covered / live / measured / differed /
unmeasured / canary` stay `4/4 29 29 0 0 not-run` — the remediation adds a guard and repairs no
value. Every disposition, including the five gaps that remain as declared debt with their reason and
reversal, is in `27-VALIDATION.md` §9. Nothing in the tables above is edited: they are the review
fix's own measurement at `0196907f`, and this note is what moved.
