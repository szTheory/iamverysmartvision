# Phase 24: Route, Witness and Close — Research

**Researched:** 2026-11-28
**Domain:** Records reconciliation, one shell limb, one container-gate witness. No new capability, no new gate step, fault or golden.
**Confidence:** HIGH on every in-repo shape and figure (each read from a committed file this session, with the command and the verbatim quote beside it). MEDIUM on the two shapes that do not exist yet (`data/expected/root-paths.ids`, `data/expected/hygiene-selftests.ids`) — their grammar is inferred from the inventories they sit beside, not read.

## Summary

This phase is five records and one shell limb. Nothing here is architecture; the whole risk is **exactness** — a token string, a line number, a recomputed median, a name that must match a file the gate already reads. The research below therefore answers each question with `file:line`, the command that produced the figure, and the verbatim text, so the plan can quote rather than re-derive.

Three findings change how the phase should be planned:

1. **`tools/gate-linux.sh` does not name anything `ivs-gate-linux`.** It runs `set -- run --rm -i` with `image=${GATE_LINUX_IMAGE:-ubuntu:24.04}` and no `--name`, no `--volume`, no tag. The image naming is done by the *caller* through the script's existing `GATE_LINUX_IMAGE` environment variable — the Phase 13/14 precedent (`GATE_LINUX_IMAGE=ivs-gate-linux sh tools/gate-linux.sh`). The **container** name needs one new flag; the **volume** does not exist at all and is the one genuinely new resource. The CONTEXT's "already carrying the `ivs-gate-linux` naming" is false.

2. **Neither inventory file the limb needs exists.** `data/expected/root-paths.ids` and `data/expected/hygiene-selftests.ids` are both absent, and `tools/check/steps/important-gates.sh` reads exactly **five** selftest inventories at `:220-221` — so a `hygiene mutant …` registry row cannot resolve until a sixth file is added to that loop. The limb's code also does not live where the CONTEXT says: `tools/check/steps/hygiene.sh` is a **nine-line wrapper**, and the pass line the count must join is printed by `tools/hygiene.sh:135`.

3. **Two of the four "stale sentences" are already gone or already amended, and one is not where the records say it is.** `docs/runner.md`'s sentence does not exist at HEAD (it was already absent before Phase 23 — `23-RESEARCH.md:700-703` measured this). `docs/handoffs.md:173` already carries a Phase 23 exception clause. `docs/owner-images.md`'s falsified sentence is at `:86`, **not** in the `## What this route does not do` section at `:185`. And `docs/stic/reference-notes.md:313-318` already names `D10-VID-08` as the only recorded resolver — Phase 22 wrote it, so Phase 24 must **not** append there (that page is sha-pinned at `data/expected/source-ledger-freeze.ids:39`).

**Primary recommendation:** plan three waves exactly as the ROADMAP names them, and let every figure in every task come from a command in this document rather than from a record. The limb's Wave 0 is two new inventory files **plus** the sixth-inventory line in `important-gates.sh`; the registry row and the `EV-09` flip land in **one** commit because `important-gates` refuses each direction alone.

## User Constraints (from CONTEXT.md)

### Locked Decisions

- **D24-01:** `docker info` is probed at the phase's start commit and its rc recorded before anything runs; the run's log is copied to `build/gate-linux.log` **first**, and the log's `gate: PASS` line and token string are compared to the macOS gate's byte for byte. — **Reversibility:** one-way — a gate that ran but was not recorded cannot be told from one that did not run, which is exactly the debt W16 exists to discharge.
- **D24-02:** The container, image and volume are all named `ivs-gate-linux` and all three are removed after the run; a leftover `ivs-*` container, image or volume is a close blocker. — **Reversibility:** costly — a leaked container holds the owner's CPU and disk and makes the next run's evidence ambiguous.
- **D24-03:** If docker does not answer, a visible `not run` line carrying the probe's rc plus a carried debt row is written, and the phase still closes. — **Reversibility:** reversible — the line is a record, not a mechanism.
- **D24-04:** The limb lives **inside the existing `hygiene` step** as an in-step selftest case — never a new gate step (`steps` stays 38). It counts named paths from `data/expected/root-paths.ids`, never a directory walk: `fifo.in` and `fifo.out` are named pipes that `git status`, `git ls-files --others` and `git check-ignore` all fail to report, and a recursive reader over the root blocks forever. — **Reversibility:** costly — a directory-walking limb hangs on the very defect it is meant to find, which is the failure mode the scoping measured.
- **D24-05:** Two tokens: `hygiene-special-path: <rel>` for a named path that exists and is a FIFO/socket/device/dangling symlink, and `hygiene-root-leftover: <rel>` for a named ignored **regular** file at depth 1. The step prints `hygiene-selftest=3/3`: the planted FIFO must fire, a plain tracked file at the same name must **not**, and an ignored regular file at depth 1 must. — **Reversibility:** costly — the three limbs are one guard and its two specificity controls; dropping one makes the other two unfalsifiable.
- **D24-06:** The three named root paths are **removed**, not accepted as debt: they are untracked throwaway probe leftovers (two FIFOs from 2026-11-25 and a 2-byte `two.bin` hidden by `*.bin`), nothing reads them, and the limb's own selftest plants its own FIFO under `mktemp -d`, so removal costs no evidence. — **Reversibility:** reversible — the limb's selftest recreates the defect on demand; the files themselves are untracked and worthless.
- **D24-07:** On **Exit B** the packet (`D10-VID-08`) is named the **only recorded resolver** and its row stays `not-performed` with `evidence: none`; the six retired source resolvers stay `open` in `data/discrepancies.json` with one appended dated pointer each, never marked resolved, and `pending-resolvers` stays 20 while `open` stays 101. — **Reversibility:** one-way — marking a discrepancy resolved because a source route closed would be the count-going-down-is-not-evidence defect the milestone exists to refuse.
- **D24-08:** `handoffs` stays **9** and no new handoff row is added: the look act is already `H16-2` and the paraphrase judgment is a review act under a committed protocol. No claim cites a handoff. — **Reversibility:** costly — a tenth handoff row would move a pinned count and re-introduce a human-only item as an exit criterion.
- **D24-09:** Each falsified sentence is corrected **inline and by an appended amendment**, never one or the other: `docs/handoffs.md` H16-2, `docs/owner-images.md` "What this route does not do", `docs/runner.md`'s "the only way anyone sees the owner's own run", and the D11 "state of this host" line made host-independent. — **Reversibility:** costly — an inline-only correction loses the record of what was believed and why it was wrong; an appended-only amendment leaves the false sentence standing where a reader finds it first.
- **D24-10:** The sweep also covers every other recorded fact this milestone changed: `docs/handoffs.md`'s "SKIPPED (D11)" line, the roadmap's bank-modes gate, and any `claims`/`provisional` figure quoted **unconditionally** (D-61 makes them conditional on the exit). — **Reversibility:** reversible — one grep and one correction each.
- **D24-11:** The cost window is recomputed **by arithmetic** at the close commit from `.planning/ci-runs.tsv` — last-five medians and the token line — and charged against the 21 hosted cpu-s allowance with **one checkpoint word per phase** (`discharged-within-allowance` / `reprice` / `lever-required`). No figure is quoted from a document. — **Reversibility:** costly — a quoted figure that disagrees with the file is a defect to correct, and the checkpoint vocabulary is the milestone's own cost record.
- **D24-12:** The release decision is **one recomputed line**: the `RELEASE-OPS.md` (i.2) line, plus **(i.4)** appended (never (i.2) edited) because Phase 23 shipped, plus the claim table regenerated only on Exit A — which this tree is not, so the claims table does not move. The software version bump (a minor bump under D-30 because a new build-only target shipped) is decided and recorded here. — **Reversibility:** one-way — a release line written after the fact, or one that names an artifact the archive does not carry, is a false claim about what ships.
- **D24-13:** The close record carries the **nine sections** of `GUARDRAILS-v0.5` §7 and the **four dispositions** the milestone owes: which exit Phase 22 took (with the ledger's closed size), whether Phase 23 was dropped (it was not), the six resolver rows (still `open` with an appended pointer), and the statement that no new handoff row was added and no claim cites one. — **Reversibility:** one-way — the close record is the only document a stranger reads to decide whether the milestone is real.
- **D24-14:** The close rows land in **one** commit, and its push row is recorded as an `event=push` row in `.planning/ci-runs.tsv`; the merge/push row that would open the next milestone is deferred by exactly one commit and named as such (lesson 30). — **Reversibility:** costly — an unrecorded run is a close blocker, and a row attributed to the wrong commit is a false record.
- **D24-15:** [Ids file] Q: "What names the root paths the limb counts?" → Selected: "`data/expected/root-paths.ids`, one relative path per line, comments allowed, and the three names it carries are the ones the tree actually has" — one inventory file; nothing but the limb reads it.
- **D24-16:** [Limb placement] Q: "A new step or a limb in `hygiene`?" → Selected: "an in-step selftest case in `tools/check/steps/hygiene.sh`, with its rows in the existing hygiene selftest inventory" — `steps` stays 38 and the inventory rule is the one the project already enforces.
- **D24-17:** [Selftest fixtures] Q: "Where do the planted FIFO and the two controls live?" → Selected: "under `mktemp -d`, created and removed by the case itself — no control directory, because `MAKE` has no FIFO verb and `build_tree` copies with `cp -R`" — the scoping measured that no control directory can carry this defect.
- **D24-18:** [Container naming] Q: "One name or three?" → Selected: "`ivs-gate-linux` for the container, the image and the volume alike, and the cleanup names all three" — one name is one grep to verify removal.
- **D24-19:** [The three root paths] Q: "Remove or accept as debt?" → Selected: "remove, and record the removal with its before-state in the close record" — see D24-06.
- **D24-20:** [Push row] Q: "When is the push row written?" → Selected: "after the push, from the run's own id, appended to `.planning/ci-runs.tsv` in a follow-up commit that names the row" — a row written before the push would be a prediction.

### Claude's Discretion

None — every answer came from a frozen upstream record (GUARDRAILS-v0.5 §7, the ROADMAP criteria, W15/W16, D-59/D-61/D-63) or from the reversible-technical block above.

### Deferred Ideas (OUT OF SCOPE)

- **Re-running the closed source list** — refused by D-59; a later finder appends a candidate and re-opens a field.
- **Marking any discrepancy resolved because a source route closed** — refused; a count going down is not evidence.
- **A tenth handoff row for the look act** — refused; `H16-2` already covers it and `handoffs` stays 9.
- **A new gate step for the special-path limb** — refused; `steps` stays 38.
- **Scheduled fuzzing, a second profile, PAL, ECS, IntelliVoice, a shipped host** — all out of this milestone; a shipped host remains D-49's reversal and an owner decision.

## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| EV-09 | The milestone closes on a state a stranger can check: the Ubuntu container gate has actually run with its log copied first and its token string equal to the macOS gate's (or a `not run` line with the probe's rc and a debt row); its `ivs-gate-linux` image, container and volume removed; a clean-state limb sees the paths `git status` cannot, counts named paths from an ids file, fails on a planted FIFO, passes on a cleaned tree, and the three root special paths are gone or accepted as debt; the packet, ledger and six resolver rows are reconciled for the exit; the falsified sentences are corrected inline and by appended amendment; the cost window is recomputed by arithmetic and charged with one checkpoint word per phase; the release decision is one recomputed line | §Q1 (the container gate's real shape), §Q2–Q5 (the limb, its inventories, its registry row and count), §Q7 (the release line and the version bump), §Q8 (the stale sentences), §Q9 (the packet, ledger and six rows), §Q11 (the close record's home), §Validation Architecture (every criterion's deciding check) |

## Architectural Responsibility Map

This phase has no runtime tiers. Its "architecture" is which committed file owns each fact, because every criterion is a record a stranger checks. The map below is what the planner sanity-checks task assignments against.

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| The container gate's witness (criterion 1) | **Local shell tooling** (`tools/gate-linux.sh`, unchanged except the container name) | Committed record (`24-*-SUMMARY.md`, the close record §1) | CI cannot witness itself: the hosted gate *is* the thing being corroborated, so the witness must be an independent local run whose log is committed as a record |
| The special-path limb (criterion 2) | **Gate step** (`tools/hygiene.sh --tree`, invoked by `tools/check/steps/hygiene.sh`) | Committed inventory (`data/expected/root-paths.ids`, `data/expected/hygiene-selftests.ids`) + registry row | A defect that `git status` cannot see must be found by the check that already runs on every gate run; a new step would be a new price |
| The root paths' disposition (criterion 2) | **Filesystem** (three untracked entries at the work-tree root) | Committed record (close record §2, before-state) | The removal is not a code change; only its before-state needs a record |
| Packet / ledger / six resolver rows (criterion 3) | **Committed data record** (`data/discrepancies.json`) | Gate step (`discrepancies` via `tools/check/exit-negative.cmake`) + prose (`docs/handoffs.md`, `docs/stic/reference-notes.md`) | The counts are machine-derived; the pointer is prose in the record's own appended idiom |
| The stale-text sweep (criterion 4) | **Committed docs** (`docs/handoffs.md`, `docs/owner-images.md`, `docs/runner.md`) | Verify-time grep (no mechanism) | No gate step can judge whether a sentence is true; the deciding check is a human reading a diff, and the mechanical half is that `docs/` is already scanned for claim words |
| Cost window and release line (criterion 5) | **Committed ledger** (`.planning/ci-runs.tsv`) + **committed ops record** (`RELEASE-OPS.md`) | Arithmetic at the close commit | The ledger is the only authority; a quoted median is a defect |
| The version bump (criterion 5) | **Source of truth** (`core/include/ivs/ivs.h`) | Derived (`CMakeLists.txt` reads it) + `CHANGELOG.md` section | D-34: one version source; the CMake project version and the package version cannot disagree with the macros |
| The close record (criteria 1–5) | **Milestone archive** (`.planning/milestones/v0.5.0-MILESTONE-CLOSE.md`) | — | Same path convention as v0.4.0, so a stranger looks in one place |

---

# Research Findings

Every figure below was recomputed this session from a committed file. Where a record quotes a figure, the record is named and the recomputation is given beside it; where they disagree, both are printed and the disagreement is reported rather than reconciled.

## Q1. `tools/gate-linux.sh` as it actually is

**Read in full:** `tools/gate-linux.sh` (58 lines).

### Names it uses

`[VERIFIED: tools/gate-linux.sh:20-21]`

```sh
image=${GATE_LINUX_IMAGE:-ubuntu:24.04}
platform=${GATE_LINUX_PLATFORM-linux/amd64}
```

`[VERIFIED: tools/gate-linux.sh:36]`

```sh
set -- run --rm -i
```

**It does not name `ivs-gate-linux` anywhere.** `grep -n 'ivs' tools/gate-linux.sh` returns nothing. There is:

- **no image name** — the image is whatever `GATE_LINUX_IMAGE` says, default `ubuntu:24.04`;
- **no `--name`** — the container gets a random name and `--rm` deletes it;
- **no `--volume` and no `-v`** — there is no volume at all;
- **no `docker build`, no `docker tag`, no `docker volume create`**.

The precedent for the *image* naming is the caller's environment variable, established twice in v0.3.0: `.planning/milestones/v0.3.0-phases/13-rights-ledger-and-enforced-claim-ceiling/13-05-SUMMARY.md:75` records `GATE_LINUX_IMAGE=ivs-gate-linux sh tools/gate-linux.sh -> 'gate-linux: exit 0'`, and `:239` says the image was "tagged `ivs-gate-linux` for the run to keep the `ivs-<purpose>` naming rule and the tag removed immediately afterwards". The script was **not modified** in either phase — `13-05-SUMMARY.md:337` says so in as many words: "The tool was not modified."

So criterion 1's three names break down as:

| Resource | Named today | Delta needed |
|---|---|---|
| image | by `GATE_LINUX_IMAGE` (caller) | none to the script; run as `GATE_LINUX_IMAGE=ivs-gate-linux sh tools/gate-linux.sh`, then `docker rmi ivs-gate-linux` |
| container | never (random, `--rm`) | one flag: `--name "${GATE_LINUX_NAME:-ivs-gate-linux}"` in the `set --` at `:36` (or `set -- "$@" --name …` after the platform append at `:37`) |
| volume | **does not exist** | genuinely new: either `docker volume create ivs-gate-linux` + `-v ivs-gate-linux:/w` inside the run, or create-and-remove for the naming alone. Either way the verify block must prove `docker volume ls --filter name=ivs-` empty |

`--rm` and `--name` coexist, so a named container still self-removes on a clean exit; an *interrupted* run leaves it, which is exactly what `docker ps -a --filter name=ivs-gate-linux` catches (`AUTONOMY.md:210-213`).

### Cleanup path

`[VERIFIED: tools/gate-linux.sh:36]` `set -- run --rm -i` — the container is removed by `--rm`. Nothing removes an image and nothing creates a volume, so **the script's own cleanup is the container only**. The image tag and any volume are the caller's to remove (`GUARDRAILS-v0.5:201-203`, `AUTONOMY.md:209-213`).

### Log destination

`[VERIFIED: tools/gate-linux.sh:25-26]`

```sh
log=build/gate-linux.log
list=build/gate-linux.files
```

`[VERIFIED: tools/gate-linux.sh:55]`

```sh
tar -cf - -T "$list" | docker "$@" "$image" sh -c "$inner" > "$log" 2>&1 || st=$?
```

**The script writes the log; it does not copy it.** The caller must copy it — `GUARDRAILS-v0.5:327` is the exact line: `cp  build/gate-linux.log /tmp/gate-linux.<plan>.log   # BEFORE anything else runs`. `build/` is ignored (`[VERIFIED: .gitignore:32]` `/build/`, and `git check-ignore -v build/gate-linux.log` prints `.gitignore:32:/build/	build/gate-linux.log`), so the log is never committed; the *copy* is what the record cites.

**A stale empty log exists right now** — `ls -la build/gate-linux.*` prints `build/gate-linux.log` at **0 bytes, Nov 26 22:44**, beside a 160,978-byte `build/gate-linux.files` from the same minute and `build/gate-linux.out` / `build/gate-linux.rc` from Nov 12. The `.out` and `.rc` files are **not** written by the script (it writes only `.log` and `.files`) — they are leftovers from a manual run. Two consequences: (a) a `grep -q '^gate: PASS' build/gate-linux.log` against the stale 0-byte file fails honestly, which is the guard W16.2 wants; (b) the close's cleanup should remove `build/gate-linux.out` and `build/gate-linux.rc` as leftovers this project made (`AUTONOMY.md:220-222`).

### Failure modes

`[VERIFIED: tools/gate-linux.sh:22-33]`

| rc | Line | Cause |
|---|---|---|
| 2 | `:22` | `docker` not on PATH — prints `gate-linux: docker not found` on **stderr** |
| 2 | `:24` | `cd "$ROOT"` fails |
| 2 | `:25` | `mkdir -p build` fails |
| 2 | `:28` | `git ls-files -co --exclude-standard` fails — prints `gate-linux: git ls-files failed` |
| 2 | `:20` (`here=`, `ROOT=`) | `cd "$(dirname "$0")"` or `cd "$here/.."` fails |
| gate's rc | `:57` | `printf 'gate-linux: exit %s (log %s)\n' "$st" "$log"` — the gate's own exit status |
| 2 (inner) | `:41` | tar unpack fails (`mkdir -p /w && cd /w && tar -xf - || exit 2`) |
| 2 (inner) | `:44-46` | `apt-get` fails — tails 20 lines of `/apt.log` and prints `gate-linux: apt-get failed` |

Note the script's own header, `[VERIFIED: tools/gate-linux.sh:16]`: "Exit: the gate's exit status; 2 when docker is missing or the tree cannot be listed."

### The `not run` path

**There is no `not run` token in the script.** `grep -n 'not run' tools/gate-linux.sh` returns nothing. `not run` is a **record** form, not a script form: `[VERIFIED: .planning/ops/GUARDRAILS-v0.5.md:205-207]`

```
**W16.4** If docker stops answering, the line is `not run: <reason>` in the SUMMARY
and the close record — **never a pass** (lesson 24).
```

So on rc 2 from the probe, the SUMMARY and the close record §1 carry a line of the form `not run: <reason> (docker info rc=<n>)` plus a carried debt row. The script is not involved.

### What it needs from the host

| Need | Present here | Evidence |
|---|---|---|
| `docker` | ✓ | `docker info >/dev/null 2>&1; echo $?` → **`docker rc=0`**; `docker --version` → `Docker version 29.5.2, build 79eb04c` |
| `git` (for `ls-files`) | ✓ | the script's own `:28` |
| `tar` | ✓ | `:55` |
| a build tree / writable `build/` | ✓ | `mkdir -p build` at `:25` |
| network (for `apt-get` inside) | required | `:44-46` installs `cmake ninja-build gcc g++ dash git ca-certificates python3 coreutils` |
| a cmake preset | **no** | the inner script runs `sh tools/gate.sh` (`:50`), which drives the presets itself; the helper needs none |
| no `ivs-*` leftovers | ✓ | `docker ps -a --filter name=ivs-` → header only; `docker images --filter reference='ivs-*'` → header only; `docker volume ls --filter name=ivs-` → header only |

The containment statement is the script's own, `[VERIFIED: tools/gate-linux.sh:10-13]`: "streamed into the container as a tar archive; nothing is mounted and nothing in the working tree is written except the log."

`docker info` rc 0 confirms `GUARDRAILS-v0.5:191` ("Docker answers on this host (`docker info` rc 0)") at HEAD.

### The exact invocation the phase should run

```sh
# 0. the probe, recorded before anything else
docker info >/dev/null 2>&1 ; echo "docker rc=$?"          # 0 here

# 1. the run, with all three names (image via the env var the script already reads)
GATE_LINUX_IMAGE=ivs-gate-linux sh tools/gate-linux.sh     # writes build/gate-linux.log

# 2. the copy FIRST, before any other command
cp build/gate-linux.log /tmp/gate-linux.24-01.log

# 3. the witness
grep -q '^gate: PASS' build/gate-linux.log && echo "PASS line present"

# 4. the three removals, and the proof
docker rmi ivs-gate-linux 2>/dev/null ; docker volume rm ivs-gate-linux 2>/dev/null
docker ps -a --filter name=ivs- ; docker images --filter reference='ivs-*' ; docker volume ls --filter name=ivs-
#   all three print their header only
```

`[CITED: .planning/ops/GUARDRAILS-v0.5.md:326-329]` is the verify-block form of the same five steps, and `:200-203` is W16.3. The one-line form W16.2 fixes is `[VERIFIED: .planning/ops/GUARDRAILS-v0.5.md:197-198]`:

```
**W16.2** The verify line is exactly `sh tools/gate-linux.sh >/dev/null 2>&1 ; grep -q
'^gate: PASS' build/gate-linux.log` (lesson 6).
```

**The byte-for-byte token comparison** (criterion 1) needs the macOS gate's own summary line on the same tree: `sh tools/gate.sh > /tmp/g.out 2>&1` then `tail -1 /tmp/g.out` compared to `grep '^gate: ' build/gate-linux.log`. The token line is one line; `cmp` on the two extracted lines is the check. There is **no committed file holding the expected token string** — the plan must predict it from the previous commit's line and then compare the two shells' outputs to each other, not to a stored string.

## Q2. `tools/check/steps/hygiene.sh` and `tools/hygiene.sh`

### The step is a nine-line wrapper

`[VERIFIED: tools/check/steps/hygiene.sh:1-9]` — the whole file:

```sh
#!/bin/sh
# SPDX-License-Identifier: MIT
# Step hygiene: public-repo hygiene over the file list (home paths, secrets, foreign emails).
LC_ALL=C; export LC_ALL
: "${ROOT:?ROOT is not set}"
: "${CHECK_DIR:?CHECK_DIR is not set}"
: "${FILELIST:?FILELIST is not set}"
export ROOT FILELIST
sh "$CHECK_DIR/../hygiene.sh" --tree 2>&1
```

It prints nothing of its own. **Every token the `hygiene` step emits comes from `tools/hygiene.sh`.** D24-04/D24-16 name `tools/check/steps/hygiene.sh` as the limb's home; the implementable home is `tools/hygiene.sh`, reached *in the step* by this wrapper's `--tree` call. A case added to `tools/hygiene.sh --tree` is still an in-step case — the step runs it — and the wrapper needs no change unless the case names must be passed through (they need not: the inventory is a file the limb reads).

### Where the `--tree` limb is structured

`[VERIFIED: tools/hygiene.sh:81]` — the block opens:

```sh
if [ "$mode" = --tree ]; then
```

Inside it, in order: the root/`FILELIST` resolution (`:82-95`), the emptiness refusal (`:96`), the per-file readability loop (`:99-103`), then three batched scans — home paths (`:110-121`), secrets (`:122-126`), emails (`:128-133`) — and then the pass line and exit.

`[VERIFIED: tools/hygiene.sh:135-138]`

```sh
  if [ "$fail" -eq 0 ]; then printf -- '-- hygiene pass mode=tree hygiene-files=%s\n' "$n"; fi
  [ "$fail" -eq 0 ]
  exit $?
fi
```

`[VERIFIED: tools/hygiene.sh:140]` — the next block begins:

```sh
# --history: publication check over every commit reachable from any ref.
```

### Exact insertion points

| What goes there | Where |
|---|---|
| the two rules and the selftest cases (function bodies + the counter loop) | between `tools/hygiene.sh:131` (end of the email loop) and `:134` (the blank line before the pass line) — inside the `--tree` block, so the gate runs it every time and `--history` is untouched |
| the token printer | reuse `found()` at `[VERIFIED: tools/hygiene.sh:55]` `found() { printf -- '-- FAIL hygiene-%s: %s\n' "$1" "$2"; fail=1; }` — `found special-path "$rel"` prints exactly `-- FAIL hygiene-special-path: <rel>` and `found root-leftover "$rel"` prints `-- FAIL hygiene-root-leftover: <rel>` |
| the count token on the pass line | `tools/hygiene.sh:135`, whose current text is `-- hygiene pass mode=tree hygiene-files=%s`; the new token goes after it (`… hygiene-files=%s hygiene-selftest=%s/%s`) |
| the ids-file reader | reuse the idiom already at `[VERIFIED: tools/hygiene.sh:50-52]` for `tools/check/binary-ext.txt`: `grep -v -e '^#' -e '^[[:space:]]*$'` — the same comment/blank convention `data/expected/*.ids` uses |
| the selftest scratch tree | `mktemp -d "${TMPDIR:-/tmp}/…"` — `[VERIFIED: tools/hygiene.sh:63]` already does `tmp=$(mktemp -d "${TMPDIR:-/tmp}/hygiene.XXXXXX")` with `trap 'rm -rf "$tmp"' EXIT` at `:64`, so a nested scratch dir inside `$tmp` is cleaned by the existing trap |
| the case names | a **new** file `data/expected/hygiene-selftests.ids` — see below |

### The inventory file holding the selftest case names

**It does not exist.** `ls data/expected/ | grep -i hygiene` prints only `hygiene-history-pinned.ids`; `ls data/expected/hygiene-selftests.ids` prints `No such file or directory`; `grep -rn "hygiene-selftest" tools/ data/` returns nothing. The five inventories `important-gates` resolves `mutant` ids through are `[VERIFIED: tools/check/steps/important-gates.sh:220-221]`:

```sh
for f in "$exp/pkg-selftests.ids" "$exp/ci-summary-selftests.ids" "$exp/runner-selftest.ids" \
  "$exp/sources-selftests.ids" "$exp/discrepancies-selftests.ids"; do
```

and the header says so at `[VERIFIED: tools/check/steps/important-gates.sh:210]`:

```
# The five inventories, one `<mechanism> <id>` line each.
```

So the Wave-0 set is **three files touched, one created-and-registered**:

1. **create** `data/expected/hygiene-selftests.ids` (grammar copied from `data/expected/discrepancies-selftests.ids` / `runner-selftest.ids`: `#` comments, blank lines skipped, `<case-name>` one per line);
2. **edit** `tools/check/steps/important-gates.sh:220-221` to add the sixth path to the loop, and **edit** the two prose sites that enumerate the set — `:130-140` ("the fourth inventory was added by 21-03 … the fifth by the phase-22 security audit's F-01") and `:210` ("The five inventories");
3. **create** `data/expected/root-paths.ids`.

The three case names are the plan's to choose; the registry row names one of them, and the scoping fixes that name: `[VERIFIED: .planning/research/v0.5.0-scoping-4-verification.md:57]` gives the row as `hygiene mutant hygiene-special-path EV-09`. The other two case names are unconstrained by any record — the plan picks them and the inventory pins them.

### How the step prints its selftest count today

**It does not.** The only token-bearing line `tools/hygiene.sh` prints on a pass is `[VERIFIED: tools/hygiene.sh:135]`:

```
-- hygiene pass mode=tree hygiene-files=3065
```

(recomputed this session: `ROOT=$PWD CHECK_DIR=$PWD/tools/check FILELIST=/tmp/ivs-fl.txt sh tools/check/steps/hygiene.sh` → `-- hygiene pass mode=tree hygiene-files=3065`, rc 0, where `/tmp/ivs-fl.txt` is `git ls-files -co --exclude-standard` and holds 3065 lines). There is no `selftest` substring in `tools/hygiene.sh` at all.

`hygiene-selftest=3/3` is therefore a **new** token on that line, and its two numbers must be the same two the inventory loop produced (`st_ok`/`st_total`), following the `discrepancies` step's shape at `[VERIFIED: tools/check/steps/discrepancies.sh:59-62]` (`st_ok=0; st_total=0` … `st_total=$((st_total + 1))`) and its final print at `:92-93` (`discrepancies-selftest=%s/%s`), or the `pkg-install` step's at `[VERIFIED: tools/check/steps/pkg-install.sh:872-894]` (`pkg-selftest=%s/%s`).

Two mechanical constraints on the insertion:

- **The pass line must stay the last non-empty line** — `tools/check/pass-line.sh:5-7` refuses a step that prints after its verdict, and `tools/gate.sh`'s replay calls it once per step. A case that prints on success (`selftest <name> ok`) would break the rule unless it prints before `:135` — which it does, since the cases run inside the `--tree` block. Model: `tools/release-readiness.sh:108` prints `selftest %s ok` per case and `:164` prints `selftest %s/4` last; that script is *not* a gate step. Inside a step, print per-case lines only on failure and the count on the pass line.
- **`tools/check/steps/hygiene.sh` must not gain the strings `build/` or `IVS_GATE_DIR`.** `[VERIFIED: tools/gate.sh:144-149]` classifies a step as a *producer* iff `grep -q -e 'IVS_GATE_DIR' -e 'build/'` matches its script, and the split is printed as `gate-partition preflight=29 producers=9`. A limb whose scratch tree lives under `build/` **and** whose mention reaches the step wrapper would reclassify the step and change that line.

## Q3. The three root paths, measured

**Commands run, in order.**

```sh
ls -la fifo.in fifo.out two.bin
stat fifo.in fifo.out two.bin
file fifo.in fifo.out two.bin
git status --porcelain
git ls-files --others --exclude-standard
git check-ignore -v fifo.in ; git check-ignore -v fifo.out ; git check-ignore -v two.bin
git ls-files | grep -E 'fifo|two.bin'
timeout 5 grep -rl "zzzznotfound" . ; echo "rc=$?"
find . -maxdepth 1 -mindepth 1 ! -type f ! -type d -print
```

**Before-state, verbatim.** `[VERIFIED: ls -la, stat, file]`

```
prw-r--r--  1 jon  staff  0 Nov 25 22:27 fifo.in
prw-r--r--  1 jon  staff  0 Nov 25 22:27 fifo.out
-rw-r--r--  1 jon  staff  2 Nov 25 22:27 two.bin

16777230 1348732032 prw-r--r-- 1 jon staff 0 0 "Nov 25 22:27:03 2026" … 4096 0 0 fifo.in
16777230 1348732031 prw-r--r-- 1 jon staff 0 0 "Nov 25 22:27:02 2026" … 4096 0 0 fifo.out
16777230 1348732028 -rw-r--r-- 1 jon staff 0 2 "Nov 25 22:27:03 2026" … 4096 8 0 two.bin

fifo.in:  fifo (named pipe)
fifo.out: fifo (named pipe)
two.bin:  data
```

`od -c two.bin` → `0000000   \0  \0` (two NUL bytes, size 2). The FIFOs' `stat` size field is 0 and their inodes are adjacent (…031, …032) with `two.bin` at …028 — one three-file creation burst at 22:27:02-03 on 2026-11-25, which is the throwaway-probe signature D24-06 records.

### The blindness, proven — all three close limbs are silent

| Probe | Output | rc |
|---|---|---|
| `git status --porcelain` | *(empty)* | 0 |
| `git ls-files --others --exclude-standard` | *(empty — 0 lines)* | 0 |
| `git check-ignore -v fifo.in` | *(no output)* | **1** |
| `git check-ignore -v fifo.out` | *(no output)* | **1** |
| `git check-ignore -v two.bin` | `.gitignore:11:*.bin	two.bin` | 0 |
| `git ls-files \| grep -E 'fifo\|two.bin'` | *(nothing)* | 1 |
| `git ls-files -o` (no `--exclude-standard`) | `two.bin` present, **neither FIFO** | 0 |
| `find . -maxdepth 1 -type f` | `./two.bin` present, **neither FIFO** | 0 |
| `find . -maxdepth 1 -mindepth 1 ! -type f ! -type d` | `./fifo.in`, `./fifo.out` | 0 |
| `timeout 5 grep -rl "zzzznotfound" .` | *(killed)* | **124** |

**Confirmations the task asks for, each measured:**

- `two.bin` is hidden by `*.bin` — `[VERIFIED: .gitignore:11]` `*.bin`, and `git check-ignore -v two.bin` prints exactly `.gitignore:11:*.bin	two.bin`. W15.4 forbids removing that line (`[VERIFIED: .planning/ops/GUARDRAILS-v0.5.md:180-182]`: "`*.bin` stays in `.gitignore` — it is a rights refusal surface, and removing it to make `two.bin` visible would delete a refusal").
- The two FIFOs are hidden by **nothing** — `git check-ignore -v` exits **1** for each, which is git's "not ignored". Git skips non-regular files in `ls-files --others` regardless, so they are invisible *and* not-ignored: the exact gap W15.1 records.
- **A recursive reader hangs** — `timeout 5 grep -rl …` returns **124** (killed at the bound). This is W15.1's measured claim reproduced at HEAD: `[VERIFIED: .planning/ops/GUARDRAILS-v0.5.md:165-169]`. **Never run an unbounded recursive reader at the root in any verify block.**

**Which limb sees what, so the plan does not over-claim:**

| Limb | Sees `fifo.in`/`fifo.out`? | Sees `two.bin`? |
|---|---|---|
| `git status --porcelain` | no | no (ignored) |
| `git ls-files --others --exclude-standard` | no | no (ignored) |
| `find -type f` (builds every control's FILELIST) | no | **yes** |
| `find . -maxdepth 1 ! -type f ! -type d` | **yes** | no |
| the new limb, reading `data/expected/root-paths.ids` | **yes** (`hygiene-special-path`) | **yes** (`hygiene-root-leftover`) |

The last row is why the limb needs *two* tokens and not one: a `find`-shaped special-path rule alone would still miss `two.bin`, and a `git`-shaped leftover rule alone would still miss the FIFOs.

## Q4. The ids file convention

**Reader (CMake, the canonical statement):** `[VERIFIED: tools/check/lib.cmake:73-75]`

```
# Inventory file: one id per line, '#' comments, optional '#allow-empty: <reason>'.
# Result is the sorted unique id list (C-locale bytewise).
function(read_ids out relpath kind)
```

and the skip rules at `[VERIFIED: tools/check/lib.cmake:85-97]`: a line is stripped, an empty line `continue`s, a `#allow-empty: …` line sets `allow` and `continue`s, any other line starting `#` `continue`s, everything else is an id.

**Reader (shell, the idiom this limb will use):** `[VERIFIED: tools/hygiene.sh:50-52]`

```sh
if [ -s "$here/check/binary-ext.txt" ]; then
  BINARY_NAME='\.('$(grep -v -e '^#' -e '^[[:space:]]*$' "$here/check/binary-ext.txt" | tr '\n' '|' | sed 's/|$//')')$'
fi
```

i.e. drop `#`-leading lines and whitespace-only lines, keep the rest verbatim. `hygiene.sh` is a POSIX shell script and cannot call `read_ids`; this grep idiom is the one already in the file.

**Paths are relative to `ROOT`.** `[VERIFIED: data/expected/pkg-install-files.ids:1-2]`

```
# Owning plan 04-22: the exact installed file list of the ivs package (PKG-01, D-33, D-37), one path
# per line relative to the install prefix. The step pkg-install installs the release tree and fails
```

and its body, `[VERIFIED: data/expected/pkg-install-files.ids:5-15]`:

```
include/ivs/ivs.h
include/ivs/ivs_machine.h
include/ivs/ivs_run.h
include/ivs/ivs_state.h
include/ivs/ivs_status.h
lib/cmake/ivs/ivsConfig.cmake
lib/cmake/ivs/ivsConfigVersion.cmake
lib/cmake/ivs/ivsTargets-release.cmake
lib/cmake/ivs/ivsTargets.cmake
lib/libivs_core.a
share/doc/ivs/LICENSE
```

eleven paths, no leading `./`, no absolute path, no trailing slash. That is the shape `data/expected/root-paths.ids` should take:

```
# Owning plan 24-02 (EV-09, D-24-15, W15, D-63): the named root paths the clean-state limb counts.
# One path per line, relative to the repository root, '#' comments and blank lines skipped.
# NOTHING here is read by a directory walk: a recursive content reader over the root blocks
# forever on fifo.in (measured: `timeout 5 grep -rl … .` returns 124).
fifo.in
fifo.out
two.bin
```

A second precedent for a *non-path* single-column inventory is `[VERIFIED: data/expected/runner-selftest.ids:1-7]` (case names, `#` header of six lines, four names) and `[VERIFIED: data/expected/exit-negative.ids:13-18]` (two columns, `<id> <status>`, `C7 open` … `C98 open`).

## Q5. The registry row and its count file

### The row's shape

`[VERIFIED: data/expected/important-gates.ids:6]` — the grammar, from the registry's own header:

```
# Columns: <gate> <fault|control|mutant> <id> <REQ>. A fault is judged by faults-verdict (must-fail
```

and `[VERIFIED: tools/check/steps/important-gates.sh:15-17]` restates it:

```
#   <gate> <fault|control|mutant> <id> <REQ>
# per (gate, mechanism, id, requirement). <gate> is a free name of lower-case letters, digits and
# '-'; <REQ> is one of the accepted requirements in the table below.
```

A `hygiene` `mutant` row therefore reads exactly:

```
hygiene mutant hygiene-special-path EV-09
```

`[VERIFIED: .planning/research/v0.5.0-scoping-4-verification.md:57]` fixes that literal. Existing `mutant` rows of the same shape for comparison, `[VERIFIED: data/expected/important-gates.ids:104-113]`:

```
pkg-install mutant core-src-include PKG-01
…
pkg-install mutant golden-drift PKG-01
```

**`hygiene` is a new gate name.** `grep -n 'hygiene' data/expected/important-gates.ids` returns nothing at HEAD, so `gates` moves by one. That is allowed — `steps` is the pinned invariant, not gate names — and Phase 23 did the same with a new `present` gate name (`[VERIFIED: tools/check/steps/important-gates.sh:122-124]`).

**Three-direction dependency the plan must respect.** `[VERIFIED: tools/check/steps/important-gates.sh:172]` (`# The derived must-be-covered set: the Complete ids of the requirement records, minus the ledger.`) derives the accepted set from the requirement records' `## Traceability` table (`status` field 4, `Complete` as a prefix match), and refuses a row whose `<REQ>` is not in it (`important-gates-unknown-id`) and a `Complete` requirement with no row (`important-gates-complete-uncovered`). `[VERIFIED: .planning/REQUIREMENTS.md:165]` currently reads:

```
| EV-09 | Phase 24 | Pending |
```

So the row and the flip to `Complete` **must land in one commit** — the same two-direction rule Phases 14–23 record. `EV-09` is **not** in the exclusion ledger (`grep -n 'EV-09' data/expected/important-gates-excluded.ids` exits 1).

### The count file

`[VERIFIED: data/expected/important-gates-count.ids:13-14]` — its two data lines:

```
gates 161
lines 438
```

**Recomputed at HEAD** (`awk '!/^#/ && NF {n++; g[$1]=1} END {for (x in g) ng++; print "lines=" n, "gates=" ng}' data/expected/important-gates.ids`) → **`lines=438 gates=161`**. The file agrees with the registry. The step's own pass line is `-- important-gates pass gates=<n> lines=<n>` (`[VERIFIED: tools/check/steps/important-gates.sh:316]`: `printf -- '-- important-gates pass %s\n' "$(cat "$tmp/stats")"`, with `print "gates=" ngates " lines=" lines > stats` in the `END` block), so the three agree.

**After the one new row: `gates 162` / `lines 439`.** The step refuses a mismatch by name — `important-gates-count-stale: gates (printed <p>, expected <e>)` (`[VERIFIED: tools/check/steps/important-gates.sh:303-306]`), and a missing count file is `important-gates-count-inventory-missing` (`:249-255`), so the edit cannot be forgotten silently.

**The toy mirror moves too, in the same commit.** The step's header states the rule, `[VERIFIED: tools/check/steps/important-gates.sh:34-38]`: "The accepted set is also the must-be-covered set, so a plan that accepts a requirement also appends one toy line for it to the toy registry, to every control that overlays a whole-file toy registry, and one row for it to the two toy requirement records of the good tree." Recomputed set sizes:

- **11 toy registries**: `tools/check/controls/_good/tree/data/expected/important-gates.ids` + the **10** under `tools/check/controls/*/overlay/data/expected/important-gates.ids`;
- **10 toy count files**: the good tree's + the **9** under `tools/check/controls/*/overlay/data/expected/important-gates-count.ids`;
- **2 toy requirement records**: `tools/check/controls/_good/tree/.planning/REQUIREMENTS.md` and `tools/check/controls/_good/tree/.planning/milestones/v0.1.0-REQUIREMENTS.md`.

Each registry gains one line at the **end** (the header at `_good/tree/…:…` explains why: "Appended at the END of every registry so the two controls whose EXPECT names a line number keep their line numbers"), each count moves by one gate and one line, and each toy requirement record gains `| EV-09 | Phase 24 | Complete |`. The precedent line is `[VERIFIED: tools/check/controls/_good/tree/data/expected/important-gates.ids:last]` `toy-present control toy-control TOOL-10` with its three-line comment above it, and the good tree's count currently reads `[VERIFIED: tools/check/controls/_good/tree/data/expected/important-gates-count.ids]` `gates 53` / `lines 57` while an overlay reads `gates 53` / `lines 56` — the counts are per-tree and must each be recomputed, never incremented by hand.

## Q6. `.planning/ci-runs.tsv`

### Columns

`[VERIFIED: .planning/ci-runs.tsv:1]`, tab-separated, 13 columns:

```
date	run_id	sha	event	conclusion	queue_s	setup_s	build_s	test_s	gate_s	total_s	ncpu	cpu_s
```

The same list is stated by the validating step, `[VERIFIED: tools/check/steps/ci-log.sh:8-9]`:

```
#   date run_id sha event conclusion queue_s setup_s build_s test_s gate_s total_s ncpu cpu_s
# then one row per run: date YYYY-MM-DD, run_id digits, sha 40 lower-case hex digits, event and
```

and by the writer, `[VERIFIED: tools/ci-record.sh:9-16]`.

### One example row of each `event`

`awk -F'\t' 'NR>1 {print $4}' .planning/ci-runs.tsv | sort | uniq -c` → **94 `pull_request`, 27 `push`**, 121 data rows total (`wc -l` = 122 with the header; the `ci-log` step prints `ci-runs=<rows>` and the last committed gate line reads `ci-runs=121`).

`event=pull_request`, `[VERIFIED: .planning/ci-runs.tsv:118]`:

```
2026-11-26	45850438592	91cb7db7ccbe585e59d4927b32ee00f9d7db76ce	pull_request	success	3	3	49	105	154	164	4	530
```

`event=push`, `[VERIFIED: .planning/ci-runs.tsv:122]` (the last row):

```
2026-11-27	46025721444	c11fc3054c3794e7803fcccff802ed687d90322e	push	success	3	3	52	120	172	190	4	589
```

`[VERIFIED: tools/check/steps/ci-log.sh:11-14]` — the refusal tokens, so a new row's only failure modes are format: `ci-log-header`, `ci-log-fields`, `ci-log-duplicate` (a run id already recorded), `ci-log-order` (a date earlier than the row above). **A new row must be appended with a non-decreasing date**, so a 2026-11-28 row after the 2026-11-27 rows is fine.

### How the last-five median is computed

**There is no script.** `grep -rn "median" tools/` matches only `tools/bench/bench.c` (a per-iteration wall-time median, unrelated). `tools/ci-record.sh` writes one row; `tools/check/steps/ci-log.sh` validates format. The median is **arithmetic the plan must write out**, and the project has an established phrasing for it — `[VERIFIED: .planning/milestones/v0.4.0-MILESTONE-CLOSE.md:25-26]`:

```
Recomputed by arithmetic over the last five rows of `.planning/ci-runs.tsv` (cols 13, 8, 10;
`sort -n`, third value): `cpu_s` **530**, `build_s` **49**, `gate_s` **154**, against the
```

The three columns are `cpu_s` (13), `build_s` (8), `gate_s` (10); sort numerically, take the third of five.

### The last-five medians at HEAD, recomputed

Command:

```sh
for c in 8 10 13; do
  tail -5 .planning/ci-runs.tsv | cut -f$c | sort -n \
    | awk '{a[NR]=$1} END {print a[1]","a[2]","a[3]","a[4]","a[5]" -> "a[3]}'
done
```

The five rows (`.planning/ci-runs.tsv:118-122`):

| line | run_id | event | build_s | gate_s | cpu_s |
|---|---|---|---|---|---|
| 118 | 45850438592 | pull_request | 49 | 154 | 530 |
| 119 | 45850984597 | push | 35 | 115 | 368 |
| 120 | 45965306684 | pull_request | 37 | 117 | 388 |
| 121 | 46025270573 | pull_request | 35 | 115 | 369 |
| 122 | 46025721444 | push | 52 | 172 | 589 |

Recomputed medians:

| token | sorted | **median** |
|---|---|---|
| `build_s` | 35, 35, 37, 49, 52 | **37** |
| `gate_s` | 115, 115, 117, 154, 172 | **117** |
| `cpu_s` | 368, 369, 388, 530, 589 | **388** |

`[VERIFIED: .planning/STATE.md:896-898]` independently records the same three at the milestone opening:

```
1. **Cost is `cpu_s`, and the allowance is a standing constant (D-58).** 21 hosted
   cpu-s, hard ceiling 5.6; the `r`-headroom derivation is retired. Recomputed at
   the opening commit: last-five `cpu_s` **388**, `build_s` **37**, `gate_s` **117**.
```

**The v0.4.0 close record's `530 / 49 / 154` is not stale — it was correct at its own commit** and is now superseded by two later rows. Do not quote it: recompute. This is precisely `AGENTS.md`'s "Recompute, never quote."

### The ledger's gap the close must be aware of

The last row is dated **2026-11-27**; the phase-23 commits are dated **2026-11-28** (`git log -1 --format=%ci` → `2026-11-28 13:57:47 -0500`) and have **no row**. So the close's push row is not merely the close's own record — it is also the first row for the 2026-11-28 commits. The plan should state that in the row's commit message, and should **not** invent a row for a run it did not observe.

## Q7. `RELEASE-OPS.md`, the version, and D-30

### (i.2) verbatim

`[VERIFIED: .planning/ops/RELEASE-OPS.md:177-182]`:

```
### (i.2) The line recomputed at plan 20-02 (VID-08, GUARDRAILS-v0.4 section 7.4)

Appended by plan 20-02. Neither (i) nor (i.1) is edited: the record of what was said then is append-only, and
this note says what is true now.

> the release ships the static package and the source archive, which carries the source of the build-only tools and of the build-only host shim; no shared object, no built host shim, no built inspection tool, no trace or disassembly output, no content
```

### Where (i.4) is appended

`grep -n '^### (i\.' .planning/ops/RELEASE-OPS.md` → `:114` (i.1), `:177` (i.2), `:220` (i.3). `grep -n '^## (j)'` → `:246`. **There is no (i.4).**

So (i.4) goes **after (i.3)'s last line and before `## (j)`** — i.e. inserted at `:245`, the blank line after `[VERIFIED: .planning/ops/RELEASE-OPS.md:243-245]`:

```
The clause the counts support is unaffected and was re-derived: the source archive carries the source of the
build-only tools and of the build-only host shim, and the install archive carries the eleven installed paths
with no built object. What was wrong was the arithmetic behind five numbers, not the sentence they support.
This is `20-SECURITY.md`'s recorded debt `R-20-01`, discharged here.
```

The section ordering (i) → (i.1) → (i.2) → (i.3) → (i.4) is chronological by appending plan, and (i.4) is the last of the `(i)` family before `## (j)`.

### What (i.3)/(i.4) look like

**(i.3) exists** — `[VERIFIED: .planning/ops/RELEASE-OPS.md:220-224]`:

```
### (i.3) The five prefix counts in (i.2), corrected (2026-11-27, the v0.4.0 close)

Appended at the v0.4.0 close. Neither (i.2) nor anything before it is edited.

`(i.2)`'s table gives the source archive's build-only prefix counts as **7 / 3 / 9 / 5 / 6**
```

It is a correction table (four columns: `prefix` / `files at the archive root` / `the members`), ending in the debt discharge. Its **shape** is the model (i.4) should follow: a heading naming the plan and the date, one sentence saying nothing before it is edited, then the recomputed values.

**(i.4) does not exist.** Its content is fixed by the frozen scoping, `[VERIFIED: .planning/research/v0.5.0-scoping-3-rights-format-packaging.md:348-357]`:

```
- **Phase 23 taken:** two clauses appended before `no content`, never rewritten:
  `no built present tool, no presented picture or sound,` recorded as
  **`RELEASE-OPS.md` (i.4)**, an append; (i.2) is never edited. Every clause gets its
  own recomputed row: the `ivs-present` member count (zero), the
  `present-unlisted-member` case, the `pkg-install` selftest, and zero
  `.ppm`/`.wav` members.
```

So the (i.4) line is the (i.2) line with two clauses inserted before `no content`:

> the release ships the static package and the source archive, which carries the source of the build-only tools and of the build-only host shim; no shared object, no built host shim, no built inspection tool, no trace or disassembly output, **no built present tool, no presented picture or sound,** no content

and Phase 23 **did** ship, so (i.4) is appended (`[VERIFIED: .planning/REQUIREMENTS.md:164]` reads `| TOOL-10 | Phase 23 | Complete |`). The four clause values are recomputable at the close from committed files: `tools/present/` has **4** tracked files (`ls tools/present/` → `CMakeLists.txt present.c present.h present_run.c`); `present-unlisted-member` is in the release-assets inventory (`[VERIFIED: data/expected/release-assets-selftests.ids:last]` `present-unlisted-member`, 14th of 14); `pkg-install-files.ids` is **11** paths; and `.ppm`/`.wav` are in `.gitignore` (`[VERIFIED: .gitignore:18,20]` `*.wav` / `*.ppm`) and in `tools/check/binary-ext.txt`.

**A gap the plan should close or record:** `grep -n "present\|ivs-present" docs/packaging.md` returns **nothing**. The frozen scoping says the source archive now carries `tools/present/` sources and `docs/presenting.md`, and that "Consequences to state in the release notes and the close record" (`[VERIFIED: .planning/research/v0.5.0-scoping-3-rights-format-packaging.md:328-332]`). Phase 23 did not update `docs/packaging.md`. The close record §6 and the (i.4) note are the records that must state it.

### The software version at HEAD

`[VERIFIED: core/include/ivs/ivs.h:23-25]`:

```c
#define IVS_API_VERSION_MAJOR 0u
#define IVS_API_VERSION_MINOR 4u
#define IVS_API_VERSION_PATCH 0u
```

**`0.4.0`.**

`[VERIFIED: CMakeLists.txt:5-8]`:

```
# One version source of truth (D-34, plan 04-22): the IVS_API_VERSION_{MAJOR,MINOR,PATCH} macros
# of core/include/ivs/ivs.h, read before project() so the package version file, the header and
# ivs_api_version() cannot disagree. A missing or unparsable macro fails the configure.
set(ivs_version_parts "")
```

and `[VERIFIED: CMakeLists.txt:20]` `project(ivs VERSION ${ivs_version_parsed} LANGUAGES C)`. **`CMakeLists.txt` is derived — it must not be edited.**

`[VERIFIED: CHANGELOG.md:7-11]`:

```
## [Unreleased]

Nothing is unreleased yet.

## [0.4.0]
```

### What a D-30 minor bump touches

`[VERIFIED: .planning/PROJECT.md:374]` — the D-30 row:

```
| REL-01 / D-30 | Three separate version numbers, never conflated: the GSD milestone label (planning only, never a git tag), the software version 0.1.0 (the three `IVS_API_VERSION_*` macros of `core/include/ivs/ivs.h`, equal to the CMake `ivs_VERSION` and to the installed package version) and the format versions (…). The tag is strictly `vMAJOR.MINOR.PATCH` and must equal the macros: the release script and the version policy check refuse a skew, and the release trigger is the glob `v[0-9]*.[0-9]*.[0-9]*`. For 0.x a patch means no API or format change and a minor means anything else, consistent with `SameMinorVersion`; …
```

and `[VERIFIED: .planning/PROJECT.md:50]`:

```
D-30 only if Phase 23 ships a new build-only target; no API break, no format change).
```

Phase 23 shipped `ivs_present` (`[VERIFIED: tools/present/CMakeLists.txt:41-42]` `add_executable(ivs_present …)` / `set_target_properties(ivs_present PROPERTIES OUTPUT_NAME ivs-present …)`), so **minor** is the correct bump: `0.4.0` → **`0.5.0`**.

The bump touches **exactly two files**:

1. `core/include/ivs/ivs.h:24` — `#define IVS_API_VERSION_MINOR 4u` → `5u`. (`MAJOR` and `PATCH` unchanged; `IVS_API_VERSION` at `:27` is computed.)
2. `CHANGELOG.md` — a new `## [0.5.0]` section, and the release script refuses `--release` without it (`[VERIFIED: .planning/research/v0.5.0-scoping-3-rights-format-packaging.md:374-375]`: "the changelog section `## [<version>]` must exist before `--release`"). The `[Unreleased]` section at `:7-9` says "Nothing is unreleased yet." and must be reconciled with the new section.

`CMakeLists.txt` needs no edit (derived). The **tag** is `v0.5.0` and equals the macros; the **GSD milestone label** `v0.5.0` is a label and never a tag (D-30). **`prefix-files` stays 11** and the install archive does not move.

## Q8. The four stale sentences, located and quoted

| # | The record's pointer | What is actually at HEAD | Falsified by |
|---|---|---|---|
| 1 | `docs/handoffs.md` H16-2 | `[VERIFIED: docs/handoffs.md:174]` — **the exact sentence**: `- The picture and the sound can only be judged through a frontend that presents them, which is `H16-1`'s act: the object plus the owner's images in a frontend the owner chooses.` and, at `:173`, the clause `the route writes no file of what the images caused` | **Phase 23 shipped.** `ivs-present` writes two operator-named files; the "only through a frontend" claim is now false. Already *partly* amended — `:173` carries `The one exception since plan 23-02 is the build-only presentation limb of `docs/presenting.md`: it writes at most two files the operator names, outside the work tree or under the ignored `refs/`, and never into a tracked path.` |
| 2 | `docs/owner-images.md` "What this route does not do" | The section exists at `[VERIFIED: docs/owner-images.md:185]` `## What this route does not do`, but **the falsified sentence is not in it**. It is at `[VERIFIED: docs/owner-images.md:86]`: `The picture and the sound of such a run belong to a frontend to present, not to this route: for a scenario with a `content <role> user` line the runner refuses the frame, video, golden, audio and psg-log output options, so the route writes no file of what the images caused (the section "The template scenario and the gate" below). The one exception since plan 23-02 is the build-only presentation limb of `docs/presenting.md`, which writes at most two files the operator names, outside the work tree or under the ignored `refs/`, and never into a tracked path.` | **Phase 23 shipped.** Same claim, one sentence, same already-appended exception |
| 3 | `docs/runner.md` — "the only way anyone sees the owner's own run" | **Does not exist.** `grep -rn "only way" docs/` returns nothing; `grep -rn "anyone sees\|owner's own run" docs/runner.md` returns nothing. The phrase survives only in `.planning/`: `[VERIFIED: .planning/research/v0.5.0-scoping-1-phase-decomposition.md:312-313]` and `[VERIFIED: .planning/MILESTONE-CONTEXT.md:60]` | **Already false before Phase 23.** `[VERIFIED: .planning/phases/23-a-way-to-look/23-RESEARCH.md:700-703]`: "`docs/runner.md`'s stale sentence is already gone. … that sentence does not exist in `docs/runner.md` at `fc2a6ee` (measured: no occurrence of "untracked" in `docs/*.md`)" |
| 4 | the D11 "state of this host" line | `[VERIFIED: docs/handoffs.md:134]` — **the exact sentence**: `That is the state of this host, and it is why the ledger row is `not-performed` rather than a gap in the inventory: the item is named, the procedure exists, and no image exists here to read.` | **Not falsified by Phase 23 — falsified for any host that *has* images.** The line asserts a property of *this* host as if it were the item's status. It needs the host-independent rewrite D24-09 names, and Phase 23 does not change its truth value here |

**And the fifth line D24-10 names**, `[VERIFIED: docs/handoffs.md:130]`:

```
SKIPPED owner-run: no operator images (D11)
```

This one is **still true** — it is a verbatim quotation of `[VERIFIED: tools/owner-run.sh:45]` `printf 'SKIPPED owner-run: no operator images (D11)\n'`, and `grep -n "SKIPPED owner-run" tools/owner-run.sh` matches at that line only. So the sweep's job for it is to **confirm it is a quotation of current output, not to change it** — the correction, if any, is the sentence *around* it at `:134`, not the code block. The plan should say so explicitly rather than "correct" a line that is right.

**Mechanical constraints on the corrections:**

- **None of these three pages is sha-pinned.** `[VERIFIED: data/expected/source-ledger-freeze.ids:31-39]` lists exactly nine pinned paths: `data/sources/candidates.json`, `data/expected/source-candidates.ids`, `docs/stic/source-forms.md`, `data/expected/source-deciding-tiers.ids`, `data/expected/source-classes.ids`, `data/sources/verdict.json`, `data/expected/source-verdict-rows.ids`, `data/stic/second-reader.json`, `docs/stic/reference-notes.md`. `docs/handoffs.md`, `docs/owner-images.md` and `docs/runner.md` are **not** among them, so an inline edit is mechanically allowed. **`docs/stic/reference-notes.md` is pinned** (`shasum -a 256` → `2a7ad2c4…`, equal to the pin) — see Q9.
- **The amendment idiom the tree uses** is `## Appended amendment A-<phase>-<nn> (<context>, <date>): <what>`, established five times in v0.3.0 and once in v0.4.0: `[VERIFIED: docs/diagnostics.md:305]` `## Appended amendment A-14-02 (Phase 14, 2026-11-26): the plain-`J` premise of the vector's `JD` form is deleted`; also `docs/formats/ivsl-v1.md:220,245,263`, `docs/cp1610/second-reader-policies.md:169`, `docs/cp1610/stepper-conventions.md:68`, `docs/state/hard-points.md:302`, `docs/stic/timing-notes.md:113`. So Phase 24's are `A-24-01`, `A-24-02`, … and each is a `##` section **appended at the end of its page**, never an edit of the original.
- **The inline correction is a rewrite of one clause, not of the paragraph.** D24-09 forbids inline-only and appended-only; the two together mean: rewrite the false clause in place so a first-time reader is not misled, and append a dated section recording what was believed and why it was wrong.
- **`docs/` is scanned for claim words** by the `text` step, so an amendment must not introduce an unbacked claim word. The gate line carries `docs=68 claim-refs=27`; neither moves (no file is added).

## Q9. The packet, the ledger, and the six resolver rows

### Where the packet is

Three files, three roles, no fourth:

| Role | File | Line |
|---|---|---|
| the ledger row (the inventory) | `data/expected/handoffs.ids` | `[VERIFIED: data/expected/handoffs.ids:last-9]` `D10-VID-08 not-performed evidence: none` |
| the measurement row (what the owner records) | `data/expected/d10-measurements.ids` | `[VERIFIED: data/expected/d10-measurements.ids:46]` `D10-VID-08 \| C82 \| display-latch persistence and strobe semantics, with strobes at swept offsets \| #stic-strobe` |
| the **packet** (the prose a person performs) | `docs/handoffs.md` | `[VERIFIED: docs/handoffs.md:78]` `## D10-VID-08: the display strobe and the latch, at swept offsets` |

**`handoffs` recomputed:** `awk '!/^#/ && NF' data/expected/handoffs.ids | wc -l` → **9** (H7-1, H7-2, H8-3, D10, D11, H16-1, H16-2, H16-3, D10-VID-08). The `claims` step's own line confirms it: `-- claims pass claims=29 provisional=28 handoffs=9`.

### How the six retired resolvers are recorded

`[VERIFIED: data/expected/exit-negative.ids:13-18]`:

```
C7 open
C81 open
C86 open
C96 open
C97 open
C98 open
```

Each of those six rows in `data/discrepancies.json` already carries **one** appended dated sentence, written by Phase 22. `[VERIFIED: data/discrepancies.json, row C7]`:

```
pending: a tier 1 to 3 source for the frame geometry, or a measurement (D10) Appended 2026-11-28: closed-negative: the document class was searched (data/sources/verdict.json); none prints it; D10-VID-08 remains. The negative is bounded to the five populated classes of data/expected/source-classes.ids; trade-press-teardown is the sixth and holds no candidate, so nothing here is claimed about it.
```

(C81, C86, C96, C97, C98 carry the identical appended clause after their own `pending:` sentence.)

### What an "appended dated pointer" looks like in that file's own idiom

The idiom is: **the `resolver` string keeps its `pending:` sentence verbatim and gains one more sentence beginning ` Appended <YYYY-MM-DD>: ` at its end.** No new field, no status change, no `closed-` prefix (that vocabulary belongs to Phase 22's negative). A Phase 24 pointer reads:

```
 … so nothing here is claimed about it. Appended 2026-11-28: the packet D10-VID-08 of docs/handoffs.md is the only recorded resolver of this question and stays not-performed with evidence: none; docs/stic/reference-notes.md names it as such and this row is not resolved by that closure.
```

**Four mechanical constraints:**

1. **The `pending:` prefix must survive** — `[VERIFIED: tools/check/exit-negative.cmake:96]` counts `pending-resolvers` as `if("${rres}" MATCHES "^pending:")`. An appended sentence is fine; replacing the `pending:` prefix would drop `pending-resolvers` from 20 to 14 and fire `exit-negative-count-underived`.
2. **The `MARKER` must survive** — `[VERIFIED: tools/check/exit-negative.cmake:57]`:
   ```cmake
   set(MARKER "Appended 2026-11-28: closed-negative:")
   ```
   and the check at `:165-168` uses `string(FIND "${rres}" "${MARKER}" mk)` then refuses `mk EQUAL -1` as `exit-negative-retracted`. `string(FIND)` is a **substring search, not an anchor**, so appending after the marker keeps matching. The header says so at `[VERIFIED: tools/check/exit-negative.cmake:26-27]`: "An APPEND is accepted -- a later legitimate re-open writes another dated line after this one and the prefix still matches -- while a RETRACTION (the sentence replaced in place) and a STATUS FLIP are refused."
3. **No `;` and no newline in the appended sentence.** `[VERIFIED: tools/check/exit-negative.cmake:105]` protects `;` as `<SC>` before the parallel lookup and unprotects after, so a semicolon is survivable — but the `d10-measurements.ids` header already says "Keep a line free of semicolons and brackets" for its own file, and the simplest safe rule is: one sentence, no semicolon, no bracket.
4. **The status stays `open`** — a flip to anything else fires `exit-negative-status` (`[VERIFIED: tools/check/exit-negative.cmake:158-159]`) **and** drops `open` below 101.

### The current counts, recomputed at HEAD

```sh
python3 -c "
import json
d=json.load(open('data/discrepancies.json'))['discrepancies']
print('discrepancies=',len(d))
print('pending-resolvers=',sum(1 for r in d if r.get('resolver','').startswith('pending:')))
print('open=',sum(1 for r in d if r.get('status')=='open'))
"
```

→ **`discrepancies= 110`**, **`pending-resolvers= 20`**, **`open= 101`**.

Cross-checked against the step's own line, recomputed by running it (`ROOT=$PWD CHECK_DIR=$PWD/tools/check FILELIST=/tmp/ivs-fl.txt sh tools/check/steps/discrepancies.sh`):

```
-- discrepancy pass records=110 discrepancies=110 pending-resolvers=20 open=101 d10-items=47
-- discrepancies pass discrepancies=110 pending-resolvers=20 open=101 d10-items=47 exit-negative=6/6 exit-negative-derived=110/20/101 discrepancies-selftest=2/2
```

So `discrepancies=110`, `pending-resolvers=20`, `open=101`, `d10-items=47`, `exit-negative=6/6` — **and the six-row negative is currently green**. D24-07's "stays 20 / stays 101" is confirmed at HEAD. `[VERIFIED: data/expected/discrepancies.ids]` holds 110 rows (`awk '!/^#/ && NF' | wc -l` → 110), matching the kind's own id inventory.

### The packet sentence Phase 22 already wrote — do not duplicate it

`[VERIFIED: docs/stic/reference-notes.md:313-318]`:

```
The D10-VID-08 packet of `docs/handoffs.md` is the only recorded resolver of these questions and stays
`not-performed` with `evidence: none`. A negative retires the source resolver and closes no
discrepancy: C7, C81, C86, C96, C97 and C98 each keep their `id` and their `open` status in
`data/discrepancies.json`, and each carries one appended `resolver` sentence naming this closed list as
the list that was searched.
```

**This is criterion 3's Exit-B half, already recorded.** `[VERIFIED: .planning/phases/22-decide-what-a-source-prints-or-close-the-list/22-VERIFICATION.md:223]` asserts the same. Phase 24's job is therefore:

- **do not append to `docs/stic/reference-notes.md`** — it is sha-pinned (`[VERIFIED: data/expected/source-ledger-freeze.ids:39]` `docs/stic/reference-notes.md 2a7ad2c484b918a0f3b9265663a9c10af5b6c3bceb0b35b5dcbc8bad4d05c476`, and `shasum -a 256 docs/stic/reference-notes.md` prints the same value). An append is *permitted* (the pin is recomputed every run, `[VERIFIED: data/expected/source-ledger-freeze.ids:2-3]`: "recomputed on every gate run with `cmake -E sha256sum` … and never a sha typed into a comment") but it would force a re-take of the pin in the same commit and add nothing — the sentence already exists;
- append the dated pointer to the six `discrepancies.json` rows (the only place the record is still silent);
- state the reconciliation in the close record §4.

## Q10. The `claims`/`provisional` conditionality

### Where the exit is declared

**In prose, in three places, and nowhere machine-checked.**

| File:line | Form |
|---|---|
| `.planning/PROJECT.md:60` | `[VERIFIED]` `**Phase 22 exit (recorded at its close):** exit B — the list is closed, nothing was decided.` |
| `.planning/ROADMAP.md:370` | `[VERIFIED]` `**Exit**: exit B — the list is closed, nothing was decided. `admissible=2` and `prints-rule=0` are printed by the `sources` step …` |
| `docs/stic/reference-notes.md:298` | `[VERIFIED]` ``guardrails allow: `exit B — the list is closed, nothing was decided`.`` |

Also `.planning/PROJECT.md:54` records Phase 21's own Exit B in the same literal.

### The exact literal form the tree uses for Exit B

```
exit B — the list is closed, nothing was decided
```

with an **em dash (U+2014)**, not a hyphen. It is fixed by `[VERIFIED: .planning/ops/GUARDRAILS-v0.5.md:143-146]`:

```
forms: `exit B — the list is closed, nothing was decided` or
```

and by `[VERIFIED: .planning/ops/GUARDRAILS-v0.5.md:348]`:

```
#    exit B — the list is closed, nothing was decided            -> claims=29 provisional=28
```

`admissible=2 prints-rule=0` are the two printed tokens the exit rests on, and the last committed gate line carries `admissible=2 … prints-rule=0` — recomputed green at HEAD.

### The mechanism the scoping designed does not exist

`[VERIFIED: .planning/research/v0.5.0-scoping-4-verification.md:49]` specifies row g1: "`data/expected/claims-exit.ids`: `A 30 29`, `B 29 28`; the `claims` step reads the tree's declared exit marker and refuses `claim-exit-undeclared` (none or two) and `claim-exit-count-mismatch`". **Neither the file nor the token exists:**

- `ls data/expected/ | grep -i claims` → `claims.ids` only; `cat data/expected/claims-exit.ids` → `No such file or directory`;
- `grep -n "claims-exit\|claim-exit" tools/check/steps/claims.sh` → nothing;
- the step prints `[VERIFIED: tools/check/steps/claims.sh, run at HEAD]` `-- claims pass claims=29 provisional=28 handoffs=9` — **unconditionally**.

This is a **scoping-vs-tree contradiction** (reported in Q12, not reconciled here). It has a consequence the plan must decide: criterion 5 does not require the mechanism, and `I1` forbids a new gate step but not a new in-step case. Adding the mechanism is *not* in Phase 24's scope (the CONTEXT's out-of-scope list includes "any new capability"), so the plan should record it as carried debt rather than build it — unless the plan-checker reads `D-61` as requiring it. **Recommendation: record, do not build.** The exit is declared in prose in three files and the counts match; a mechanism is a v0.6.0 row.

### The records that still quote `claims=29` unconditionally

`grep -rn "claims=29" --include=*.md --include=*.json --include=*.ids --include=*.sh --include=*.cmake --include=*.txt .` — filtered to records a reader would treat as current policy or documentation (archived phase records are append-only under I9 and are **not** rewritten):

| file:line | the sentence | verdict |
|---|---|---|
| `docs/stic/reference-notes.md:319` | `No page text, page image, scan or excerpt is committed here, and no claim is minted: `claims=29` and `provisional=28` is the pair this exit fixes (D-61, W14.1).` | **conditioned** — "this exit fixes" names the exit. Leave it. (Also sha-pinned; an edit forces a re-pin.) |
| `.planning/PROJECT.md:501` | `` `steps=38`, `faults=238`, `goldens=29`, `claims=29`, `provisional=28`, `` inside the "Last updated … at the v0.5.0 opening … the state recomputed" block | **unconditional** — the one genuine candidate for D24-10. It is the milestone's own opening record, not an archived phase, so a correction is in scope |
| `.planning/ROADMAP.md:360` | `… `discrepancies.ids` does not move; `claims=29` and `provisional=28`.` inside Phase 22 criterion 4, whose own sentence begins "**Exit B only:**" | **conditioned** — leave it |
| `.planning/PROJECT.md:71` | `**Exit B mints nothing** — `claims=29` and `provisional=28`, and the` | **conditioned** — leave it |
| `.planning/PROJECT.md:104` | `**Released:** `v0.4.0` … **Mints no claim:** `claims=29` and `provisional=28` held.` | historical v0.4.0 record — true of that release; **leave it** |
| `.planning/PROJECT.md:155` | `… `claims=29` and `provisional=28` held, and nothing was measured (D10).` | historical v0.4.0-era record — **leave it** |
| `.planning/STATE.md:167` | the v0.4.0 release-table row: ``**no claim minted** (`claims=29`, `provisional=28`)`` | historical release row — **leave it** |
| `.planning/STATE.md:734` | the Phase 17 lesson: `… goldens=29, claims=29, provisional=28, steps=38/38, prefix-files=11 unchanged.` | historical phase lesson — **leave it** |
| `.planning/STATE.md:925` | `A record that prints `claims=29` unconditionally is the G-01 defect.` | **the rule itself** — leave it |
| `.planning/ops/GUARDRAILS-v0.4.md:37` | `` `claims=29` and `provisional=28` are invariants too: **this`` | **superseded** by `GUARDRAILS-v0.5`; frozen archive — leave it (W14.1's whole reason for existing is that this line was wrong) |
| `.planning/ops/PLAN-LESSONS.md:128` | `invariants: faults=238 goldens=29 claims=29 provisional=28` | a lesson's illustrative line — leave it |

**So the sweep's real target is one line: `.planning/PROJECT.md:501`.** Everything else is either conditioned by its own sentence, a dated historical record, or a frozen archive. The plan should say this explicitly — "grep found eleven, ten are conditioned or historical, one is corrected" — rather than mass-editing and destroying the record of what was believed.

The two **gate pass lines** (`-- claim pass records=29 claims=29 provisional=28` and `-- claims pass claims=29 provisional=28 handoffs=9`) are the step's own print, not a record, and `[VERIFIED: tools/check/steps/claims.sh]` has no exit-aware limb. They stay as they are.

## Q11. The milestone archive path and the close-record filename

| Milestone | Close record | Path convention |
|---|---|---|
| v0.1.0 | `.planning/milestones/v0.1.0-phases/08-stic-completion-save-state-performance-baselines/08-MILESTONE-CLOSE.md` | **`<padded-phase>-MILESTONE-CLOSE.md` inside the archived phase directory**, sections `A`–`K` |
| v0.4.0 | `.planning/milestones/v0.4.0-MILESTONE-CLOSE.md` | **`<milestone>-MILESTONE-CLOSE.md` at the archive root**, sections `1`–`9` + `Debt carried out` + `Release` |

`[VERIFIED: .planning/STATE.md:875-877]` states the v0.1.0 pointer and `[VERIFIED: ls .planning/milestones/]` shows `v0.4.0-MILESTONE-CLOSE.md` at the root beside `v0.4.0-MILESTONE-AUDIT.md`, `v0.4.0-REQUIREMENTS.md`, `v0.4.0-ROADMAP.md`, `v0.4.0-CONTEXT.md` and `v0.4.0-phases/`.

**v0.4.0 is the convention to copy, and it is the only one that matches `GUARDRAILS-v0.5` §7.** `[VERIFIED: .planning/milestones/v0.4.0-MILESTONE-CLOSE.md:1-5]`:

```
# v0.4.0 — Inspectable Machine, One Default Decided — milestone close record

**Closed:** 2026-11-27 · **Audit:** `.planning/milestones/v0.4.0-MILESTONE-AUDIT.md`
(`status: tech_debt`, 5/5 requirements delivered and gate-covered, 4/4 phases, 11/11 plans)
**Sections follow `GUARDRAILS-v0.4` §7 (close-state reconciliation, in that order).**
```

and its nine section headings, `[VERIFIED: .planning/milestones/v0.4.0-MILESTONE-CLOSE.md:7,36,41,47,72,89,100,106,114]`:

```
## 1. The hosted row and the window
## 2. Tree, worktrees, stashes
## 3. One read: PRs, issues, rulesets
## 4. Records reconciled — the three dispositions this milestone owes
## 5. Stale-text sweep
## 6. Release decision — one line
## 7. The close rows and the next opening row
## Debt carried out of the milestone
## Release — published (2026-11-27T15:35:33Z)
```

`GUARDRAILS-v0.5` §7's nine are `[VERIFIED: .planning/ops/GUARDRAILS-v0.5.md:444-448]`: "(1) the hosted row and the window; (2) tree, worktrees, stashes, special paths; (3) one read: PRs, issues, rulesets; (4) the four dispositions; (5) stale-text sweep; (6) release decision, one line; (7) the close rows and the next opening row; (8) debt carried out; (9) release published or `READY, NOT PUBLISHED: blocked by P<n>`."

**So Phase 24's record is `.planning/milestones/v0.5.0-MILESTONE-CLOSE.md`**, with headings `## 1.` … `## 9.` matching v0.5.0's own §7 wording (note the differences from v0.4.0: §2 gains "special paths", §4 says "the **four** dispositions", §9 is a heading with the `READY, NOT PUBLISHED` alternative). The v0.5.0 phase directories are **not yet archived** — `.planning/phases/24-route-witness-and-close/` is live — so the close record lands in `.planning/milestones/` and the phase directories are archived by a later cleanup step (`.planning/milestones/v0.5.0-phases/`), not by this phase.

`[VERIFIED: .planning/milestones/v0.4.0-MILESTONE-CLOSE.md:47]` also fixes the disposition count for v0.4.0 at **three** ("the three dispositions") and v0.5.0 at **four** (`GUARDRAILS-v0.5:428-433`), so the plan must not copy v0.4.0's heading verbatim.

## Q12. What the frozen scoping gets wrong about the current tree

Reported, not reconciled. Each item is a place a plan following the frozen text literally would produce a wrong or unsatisfiable task.

| # | The frozen text says | The tree at HEAD | Consequence for the plan |
|---|---|---|---|
| 1 | `24-CONTEXT.md` "Reusable Assets": "`tools/gate-linux.sh` — the container gate helper, **already carrying the `ivs-gate-linux` naming** and a `not run` path" | `[VERIFIED: tools/gate-linux.sh:20,36]` — no `ivs` string anywhere, no `--name`, no volume, no `not run` token | **False on both counts.** The image name is the caller's env var; the container needs a flag; the volume does not exist; `not run` is a record form. See Q1 |
| 2 | `24-CONTEXT.md` D24-16 / D24-04: the limb is "an in-step selftest case in `tools/check/steps/hygiene.sh`, with its rows in **the existing hygiene selftest inventory**" | `[VERIFIED: tools/check/steps/hygiene.sh:1-9]` is a nine-line wrapper that execs `tools/hygiene.sh --tree`; `ls data/expected/hygiene-selftests.ids` → **no such file**; `tools/check/steps/important-gates.sh:220-221` reads exactly five inventories | **Two Wave-0 files, not one, plus a sixth-inventory edit to `important-gates.sh`.** The code goes in `tools/hygiene.sh`, not the wrapper. See Q2 |
| 3 | `24-CONTEXT.md` D24-09 / `ROADMAP.md:453`: correct "`docs/runner.md`'s 'the only way anyone sees the owner's own run'" | `grep -rn "only way" docs/` → **nothing**; the phrase lives only in `.planning/research/v0.5.0-scoping-1-…:312` and `.planning/MILESTONE-CONTEXT.md:60` | **Already gone before Phase 23** (`23-RESEARCH.md:700-703`). Nothing to correct in `docs/runner.md`; the plan must say so rather than hunt a sentence that does not exist. See Q8 |
| 4 | `ROADMAP.md:453` / `24-CONTEXT.md:14`: correct `docs/owner-images.md` "**What this route does not do**" | The section is at `[VERIFIED: docs/owner-images.md:185]`; the falsified sentence is at `[VERIFIED: docs/owner-images.md:86]`, in `## The route from the source archive, in three commands` | **Wrong section named.** Correct the sentence at `:86`; the `:185` section's four bullets are all still true. See Q8 |
| 5 | scoping-4 row g1: `data/expected/claims-exit.ids` + `claim-exit` tokens in the `claims` step | `[VERIFIED: ls data/expected/ \| grep claims]` → `claims.ids` only; no `claim-exit` string in `tools/check/steps/claims.sh`; the step prints `claims=29 provisional=28` unconditionally | **The mechanism was never built.** Record as carried debt; do not build it in Phase 24 (out of scope). See Q10 |
| 6 | `ROADMAP.md:594-601`: "`### v0.5.0 — scoped 2026-11-27 (not started)`" with all four phases `0/3 Pending` and "**v0.5.0 is scoped and not started**" | `[VERIFIED: .planning/ROADMAP.md:132-135]` — the authoritative table reads `21 … 3/3 Complete 2026-11-28`, `22 … 3/3 Complete`, `23 … 2/2 Complete`, `24 … 0/3 Pending` | **The roadmap contradicts itself in two tables.** The close's stale-text sweep should reconcile the `:594-601` block (a current-policy document, not an archive) |
| 7 | scoping-3 §4.2: "`release-assets.sh source` requires the members to equal `git ls-files` (**2865 today**)" | `git ls-files \| wc -l` → **3065** | **Stale by 200 files** (Phases 21–23 added them). Never quote it; recompute at the close |
| 8 | scoping-1 §10 items 6 and 7: "`docs/RIGHTS.md` says four scopes and six pinned pages"; "the roadmap's bank-modes row is mis-gated" | `grep -n "four scope\|six page" docs/RIGHTS.md` → **nothing**; `[VERIFIED: .planning/ROADMAP.md:89]` now reads "**`data/rights/bank-modes.json` reads `disposition: refused`.** The row is inadmissible as written: the first gate is an **owner rights refresh of that ledger row**" | **Both already closed** by Phase 21 (`STATE.md:942-944` records the discharge). Two of D24-10's sweep targets are no-ops |
| 9 | `ROADMAP.md:427-462` (Phase 24): "**Cost**: 0.365 hosted cpu-s" | recomputed last-five `cpu_s` **388** at HEAD (`STATE.md:898` agrees) | The price is a *priced addition*, not a median, so 0.365 is not contradicted — but the **checkpoint line** must print the recomputed window beside it, and the plan must not present 0.365 as measured |
| 10 | `ROADMAP.md:606` (v0.5.0 summary): "`claims ∈ {29,30}` conditional on the exit, and **3.44** of the 21 hosted cpu-s allowance" | the four phase prices at `ROADMAP.md:312,373,423,465`: 21 = 1.425, 22 = 0.310, 23 = 1.335, 24 = 0.365 → **3.435** | The sum rounds to 3.44 only if each is charged as printed; the close must **recompute** the total from the four checkpoint lines it wrote, not restate 3.44 |

Also worth reporting, though not a scoping error: **the CI ledger has no row for any 2026-11-28 commit** (last row `2026-11-27`, `ci-runs=121`), so the close's push row is the first row for Phase 21's, 22's and 23's commits as well as 24's. The plan should say that in the row's commit message rather than implying a run per phase.

## Standard Stack

**No dependency is added by this phase.** The stack is the one already in the tree, and the correct statement is what the phase must *not* add.

### Core

| Tool | Version at HEAD | Purpose | Why it is the standard here |
|---|---|---|---|
| `sh` (POSIX) + `dash` | system | every gate step and every helper | `GUARDRAILS-v0.5:325` requires both shells run sequentially and compared |
| `tools/gate.sh` | — | the single local/CI command, 38 steps | the only command CI runs |
| `tools/gate-linux.sh` | — | the Ubuntu container witness | a local pre-push helper, **not** a gate step |
| `docker` | `29.5.2`, `docker info` rc 0 | the container the witness runs in | W16.1 restores it precisely because v0.4.0 could not run it |
| `cmake` ≥ 3.25 | `CMakePresets.json:3` | the check harness (`tools/check/*.cmake`) and the build presets | `read_ids`, `exit-negative.cmake`, `records.cmake` all run under `cmake -P` |
| `awk`, `grep`, `sed`, `sort`, `find`, `mktemp`, `timeout` | POSIX/system | the limb and the arithmetic | already used by every step |

### Supporting

| Tool | Purpose | When to use |
|---|---|---|
| `git ls-files -co --exclude-standard` | the gate's own file list | building `FILELIST` for any step invocation by hand |
| `python3` | the `discrepancies.json` count cross-check | a throwaway recomputation; **not** a committed mechanism (`grep -n "python3" tools/check/steps/discrepancies.sh` → nothing) |
| `od -c` | the `two.bin` before-state | the close record's §2 |

### Alternatives Considered

| Instead of | Could use | Tradeoff |
|---|---|---|
| a new gate step for the limb | an in-step case in `hygiene` | **refused** by D24-04/I1: `steps` is pinned at 38 |
| a control directory for the FIFO | `mktemp -d` inside the case | **refused** by D24-17: `MAKE` has no FIFO verb and `build_tree` copies with `cp -R` |
| a committed median script | awk one-liner in the verify block | a script would be a new mechanism with its own price; the project's own precedent is the awk in `v0.4.0-MILESTONE-CLOSE.md:25-26` |
| a machine-checked exit marker (`claims-exit.ids`) | prose in three records | the mechanism does not exist (Q10); building it is a new capability and out of scope |
| editing `docs/stic/reference-notes.md` to re-affirm the packet | leaving it and appending the pointer to `discrepancies.json` | an edit forces a re-take of a sha pin for a sentence that already says the right thing |

**Installation:** none. `npm install` / `pip install` / `cargo add` do not apply — this is a C/CMake/POSIX-shell project with no package manager in the loop.

## Package Legitimacy Audit

**Not applicable.** This phase installs no external package, adds no dependency, and touches no manifest. The `apt-get` line inside the container (`[VERIFIED: tools/gate-linux.sh:44-46]`) installs `cmake ninja-build gcc g++ dash git ca-certificates python3 coreutils` from Ubuntu 24.04's own archive inside a throwaway `--rm` container — it is the toolchain of the hosted runner, not a project dependency, and nothing it installs is linked, shipped or recorded.

`[VERIFIED: .planning/research/v0.5.0-scoping-3-rights-format-packaging.md:316]`: "Nothing in phases 21–24 is installed."

## Architecture Patterns

### System Architecture Diagram

The data flow of the phase, from the tree to the records a stranger reads:

```
                    ┌──────────────────────────────────────────────┐
  the work tree ───▶│ tools/gate.sh  (38 steps, macOS, dash + sh)  │──▶ one summary token line
                    └──────────────────────────────────────────────┘         │
                                     │                                      │ byte-for-byte
                    ┌────────────────▼─────────────────┐                    │ comparison
  git ls-files -co ─▶│ tar → docker run (ivs-gate-linux)│──▶ build/gate-linux.log
  --exclude-standard│   apt-get, git init, gate.sh     │         │
                    └──────────────────────────────────┘         │ cp FIRST
                                                                 ▼
                                                    /tmp/gate-linux.24-01.log
                                                                 │
   ┌─────────────────────────────────────────────────────────────┴───────────┐
   │                                                                         │
   ▼                                                                         ▼
┌──────────────────────────────┐                          ┌──────────────────────────────┐
│ hygiene step (38 of 38)      │                          │ the close record             │
│  --tree over FILELIST        │                          │  §1 hosted row + window      │
│  + NEW limb: read            │                          │  §2 tree/special paths       │
│    data/expected/root-paths  │                          │  §3 PRs/issues/rulesets      │
│    .ids (never a walk)       │                          │  §4 four dispositions        │
│    ├ special-path → FIFO etc │                          │  §5 stale-text sweep         │
│    ├ root-leftover → ignored │                          │  §6 release line             │
│    └ selftest 3/3 on         │                          │  §7 close rows + next row    │
│      mktemp -d fixtures      │                          │  §8 debt carried out         │
└──────────────┬───────────────┘                          │  §9 published / READY        │
               │ pass line gains                            └──────────────▲───────────────┘
               │ hygiene-selftest=3/3                                      │
               ▼                                                           │
   ┌───────────────────────────┐        ┌────────────────────────────┐     │
   │ important-gates step      │        │ .planning/ci-runs.tsv      │     │
   │  reads 6 inventories now  │        │  last-five medians by      │─────┘
   │  registry row:            │        │  arithmetic (cols 13/8/10) │
   │  hygiene mutant           │        └────────────────────────────┘
   │  hygiene-special-path     │                     ▲
   │  EV-09                    │                     │ one push row, after the push
   │  count: gates 162/439     │        ┌────────────┴───────────────┐
   └───────────────────────────┘        │ RELEASE-OPS.md (i.4)       │
                                        │ + ivs.h MINOR 4→5          │
   ┌───────────────────────────┐        │ + CHANGELOG [0.5.0]        │
   │ data/discrepancies.json   │        └────────────────────────────┘
   │  6 rows: append one dated │
   │  pointer, status stays    │        ┌────────────────────────────┐
   │  open; 110/20/101 unmoved │        │ docs/: 3 inline corrections│
   └───────────────────────────┘        │ + 3 appended amendments    │
                                        └────────────────────────────┘
```

**Reading the diagram:** the only *producer* is the gate (macOS) and the container (Ubuntu); everything else is a checker or a record. The two arrows into the close record are the only two places a figure enters it — the copied log and the recomputed ledger — which is why both must be taken before anything else runs.

### Recommended Project Structure

No new directories. The files this phase touches or creates, by tier:

```
core/include/ivs/ivs.h                    # MINOR 4u -> 5u (the only source edit)
CHANGELOG.md                              # a new ## [0.5.0] section
docs/handoffs.md                          # H16-2 inline + A-24-0n; D11 :134 host-independent
docs/owner-images.md                      # :86 inline + A-24-0n
docs/runner.md                            # NO CHANGE (the sentence does not exist)
data/discrepancies.json                   # six rows gain one appended dated pointer each
data/expected/root-paths.ids              # NEW  (Wave 0)
data/expected/hygiene-selftests.ids       # NEW  (Wave 0)
data/expected/important-gates.ids         # +1 row: hygiene mutant hygiene-special-path EV-09
data/expected/important-gates-count.ids   # gates 162 / lines 439
data/expected/exit-negative.ids           # UNCHANGED (still C7..C98 open)
.planning/REQUIREMENTS.md                 # EV-09 Pending -> Complete (same commit as the row)
.planning/PROJECT.md                      # :501 claims condition; the close's phase record
.planning/ROADMAP.md                      # :594-601 stale block; Phase 24 plans/status
.planning/ci-runs.tsv                     # one event=push row, after the push
.planning/ops/RELEASE-OPS.md              # (i.4) appended at :245
.planning/milestones/v0.5.0-MILESTONE-CLOSE.md   # NEW, nine sections
tools/gate-linux.sh                       # --name (and the volume, if the plan takes it there)
tools/hygiene.sh                          # the limb, its 3 cases, the pass-line token
tools/check/steps/important-gates.sh      # the sixth inventory in the loop + two prose sites
tools/check/controls/_good/tree/…         # 1 registry, 1 count, 2 requirement records
tools/check/controls/*/overlay/…          # 10 registries, 9 counts
```

### Pattern 1: a count compared to a named expectation, never to nothing

**What:** every printed figure the close reads is either derived at the print site or compared to a committed expectation file.
**When to use:** the limb's `hygiene-selftest=3/3`, the registry's `gates`/`lines`, the ledger's three counts, the six-row negative.
**Example:** `[VERIFIED: tools/check/steps/important-gates.sh:246-255, 303-306]` — the count file is read, a missing file is `important-gates-count-inventory-missing`, a missing token is `important-gates-count-missing`, and a moved value is `important-gates-count-stale: <token> (printed <p>, expected <e>)`. `[VERIFIED: data/expected/important-gates-count.ids:3-6]` explains why in the project's own words: "`gates` and `lines` were printed by tools/check/steps/important-gates.sh and compared to NOTHING, so deleting one `VID-09` registry row left `-- important-gates pass gates=156 lines=429` at rc 0 (measured)."

### Pattern 2: an append, never a rewrite — and the append has a date and an id

**What:** a falsified sentence is corrected in place *and* recorded by an appended dated section; the record of what was believed survives.
**When to use:** the three doc corrections, the six `discrepancies.json` rows, `RELEASE-OPS.md` (i.4).
**Example:** `[VERIFIED: docs/diagnostics.md:305]` `## Appended amendment A-14-02 (Phase 14, 2026-11-26): the plain-`J` premise of the vector's `JD` form is deleted`; `[VERIFIED: .planning/ops/RELEASE-OPS.md:222]` `Appended at the v0.4.0 close. Neither (i.2) nor anything before it is edited.`; `[VERIFIED: tools/check/exit-negative.cmake:57]` the `MARKER` string that makes a retraction visible.

### Pattern 3: a mechanism that can pass vacuously is registered, and its stand-in is committed

**What:** a new check ships a must-fail mechanism, a liveness guard and a committed stand-in in one commit (`GUARDRAILS-v0.5` I7).
**When to use:** the limb — its three selftest cases *are* the stand-ins, and the third (`ignored regular file at depth 1`) is the liveness guard for the second (`plain tracked file must not fire`).
**Example:** `[VERIFIED: tools/check/selftest-inventory.sh:5-12]` — the inventory rule itself, with its own committed stand-in `st-no-such-case`.

### Pattern 4: a step's class is derived from its source text, not declared

**What:** `tools/gate.sh` classifies each step as preflight or producer by grepping its script for `IVS_GATE_DIR` or `build/`.
**When to use:** whenever the limb's code is added, so the step does not silently change class.
**Example:** `[VERIFIED: tools/gate.sh:144-149]` and the printed line `gate-partition preflight=29 producers=9`.

### Anti-Patterns to Avoid

- **A recursive reader at the repository root.** Measured: `timeout 5 grep -rl … .` → rc 124. A check that hangs on the defect it is meant to find is not a check (`GUARDRAILS-v0.5:172-175`, lesson 10).
- **A directory walk that "lists the root's entries".** `find . -maxdepth 1 -type f` misses both FIFOs; `find . -maxdepth 1 ! -type f ! -type d` misses `two.bin`. Neither alone is the limb; the ids file plus both rules is.
- **Removing `*.bin` from `.gitignore` to make `two.bin` visible.** That deletes a rights refusal (`GUARDRAILS-v0.5:180-182`).
- **Quoting a median from a record.** The v0.4.0 close's `530/49/154` was right at its commit and is wrong at HEAD; `AGENTS.md` calls the quoted figure "a defect to correct, not a fact to reuse".
- **Writing the push row before the push.** D24-20: a row written first is a prediction.
- **Editing `(i.2)` instead of appending `(i.4)`.** The whole `(i)` family exists because that was refused three times.
- **Marking a discrepancy resolved because a source route closed.** The count going down is not evidence (D24-07, `GUARDRAILS-v0.5:431-432`).
- **A tenth handoff row.** `handoffs` stays 9 and `H16-2` already covers the look act (D24-08).
- **Adding the `hygiene` registry row without the `EV-09` flip, or the flip without the row.** `important-gates` refuses each direction alone.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---|---|---|---|
| detecting a named pipe at a known path | a recursive scan, a `find`-walk with `-type p` over the tree | the ids file + `[ -p "$rel" ]` / `[ -e "$rel" ]` on each named path | a walk hangs on the FIFO (measured rc 124); the ids file bounds the read to three `stat` calls |
| deciding whether a named path is "special" | a new `file`-based classifier | the `stat`-visible test: `[ -p ]` FIFO, `[ -S ]` socket, `[ -b ]`/`[ -c ]` device, `[ -L ] && [ ! -e ]` dangling symlink | the four shapes W15.2 names, each a POSIX `test`; no external tool, no parsing |
| computing a five-value median | a committed script or a new step | `tail -5 … \| cut -f<N> \| sort -n \| awk '{a[NR]=$1} END{print a[3]}'` in the verify block | the project's own precedent is that awk (`v0.4.0-MILESTONE-CLOSE.md:25-26`); a script would be a new mechanism with a price |
| re-deriving the ledger's three counts | a new checker | `tools/check/exit-negative.cmake` (already exists, already green at `6/6`) | it shares no counter with the kind and is the mechanism the audit built for exactly this |
| counting a step's selftest cases | a hand-maintained number in a comment | the inventory loop's `st_ok`/`st_total`, printed on the pass line | the inventory rule already refuses a case the step does not run |
| the container's three names | a Dockerfile, a `docker build`, a build cache | `GATE_LINUX_IMAGE=ivs-gate-linux` (existing env var) + `--name` + `docker volume create` | the Phase 13/14 precedent did it without touching the tool; a Dockerfile would be a new artifact and a new build cost |
| the version number | a second place to edit | `core/include/ivs/ivs.h:24` only — `CMakeLists.txt` derives it (`:5-20`) | D-34: one source of truth; a skew is refused by the release script |

**Key insight:** every one of this phase's six "capabilities" already has a mechanism in the tree. The phase's whole job is to point the existing mechanisms at the two new inventory files and to write the records the mechanisms produce. Any task that builds a new mechanism is a task that has misread the phase.

## Runtime State Inventory

This phase **is** a rename/refactor in one narrow sense (the `ivs-gate-linux` naming) and a **deletion** in another (three filesystem entries). The canonical question applies: *after every file in the repo is updated, what runtime systems still have the old state cached, stored, or registered?*

| Category | Items Found | Action Required |
|---|---|---|
| **Stored data** | **None — verified by inspection.** No database, no datastore, no cache holds any of the phase's names. The only persisted state is `data/discrepancies.json`, which is a *committed file* (a code edit, not a migration), and `.planning/ci-runs.tsv`, likewise. Nothing outside git holds `ivs-gate-linux` or any of the three root path names. | none |
| **Live service config** | **None — verified.** The only external service is the local docker daemon, and the phase *creates and removes* its objects rather than configuring them. `docker ps -a --filter name=ivs-`, `docker images --filter reference='ivs-*'` and `docker volume ls --filter name=ivs-` all print their header only at HEAD, so nothing pre-exists to rename. The GitHub repository is read once for §3 (PRs, issues, rulesets `28169379` / `28169381`) and never written. | none; but the phase's *own* run creates a container, an image tag and (if taken) a volume, all three of which must be gone at the close |
| **OS-registered state** | **None — verified.** No launchd plist, systemd unit, cron entry, shell profile, `pm2` process or Windows task embeds any name this phase changes. `ls "${HOME}"/Library/LaunchAgents 2>/dev/null` and `crontab -l 2>/dev/null` name nothing of this project. The three root paths are plain filesystem entries with no registration. | none |
| **Secrets/env vars** | **None changed.** `GATE_LINUX_IMAGE` and `GATE_LINUX_PLATFORM` are read (`tools/gate-linux.sh:20-21`) and are **set for one invocation on the command line**, never written to a file, a `.env`, or CI. No secret key name references `ivs-gate-linux` or a root path name. | none — the invocation sets the variable inline, which leaves nothing behind |
| **Build artifacts** | **Four, all in the ignored `build/`.** `build/gate-linux.log` (0 bytes, Nov 26), `build/gate-linux.files` (160,978 bytes, Nov 26), `build/gate-linux.out` (Nov 12), `build/gate-linux.rc` (Nov 12). All four are ignored (`[VERIFIED: .gitignore:32]` `/build/`). The `.log` and `.files` are rewritten by the next run; `.out` and `.rc` are **not** written by the script and are leftovers from a manual invocation. | the run rewrites `.log` and `.files`; the close's cleanup removes `.out` and `.rc` as leftovers this project made (`AUTONOMY.md:220-222`). No reinstall, no rebuild needed |
| **Filesystem entries (the deletion half)** | **Three, at the work-tree root.** `fifo.in` (FIFO, 2026-11-25 22:27:03), `fifo.out` (FIFO, 2026-11-25 22:27:02), `two.bin` (regular, 2 bytes, 2026-11-25 22:27:03). None is tracked, none is read by anything (`grep -rn "fifo\.\(in\|out\)\|two\.bin" tools/ core/ runner/ tests/ docs/ data/` returns nothing that opens them), and `git status` cannot see any of them. | **remove**, and record the before-state (names, types, sizes, mtimes, the `*.bin` hiding rule) in close record §2 per D24-19. The removal is a filesystem action, not a code edit; the limb's selftest recreates the defect on demand so nothing is lost |
| **Pinned hashes** | **One at risk.** `docs/stic/reference-notes.md` is sha-pinned at `[VERIFIED: data/expected/source-ledger-freeze.ids:39]` and its current sha matches (`shasum -a 256` → `2a7ad2c4…`). | **do not edit that file** (Q9). If the plan ever does, the pin must be re-taken in the same commit and `ledger-freeze=9/9` must stay 9/9 |
| **Toy-tree mirrors** | **21 committed copies** of the registry and its count (11 registries, 10 counts) plus **2** toy requirement records | each gains the `EV-09` line and moves its own count in the same commit as the real row (Q5). These are *committed state*, not runtime state — listed here because they are the most likely thing a plan forgets |

**Nothing found in a category is stated as verified above rather than left blank**, so the planner can distinguish "researched and found nothing" from "not checked".

## Common Pitfalls

### Pitfall 1: the limb hangs the gate on the defect it was built to find

**What goes wrong:** a limb that walks the root, or that reads a named path's *contents*, blocks forever on `fifo.in` and the gate never finishes. The container gate then reports a timeout, and the phase cannot tell a hang from a slow build.
**Why it happens:** `[ -f ]` on a FIFO is false, so the natural "skip non-files" instinct turns into `find -type f`, which silently misses it; the natural "look at everything" instinct turns into a walk, which hangs. Measured: `timeout 5 grep -rl … .` → **rc 124**.
**How to avoid:** read only the paths named in `data/expected/root-paths.ids`; test with `[ -p ]`, `[ -S ]`, `[ -b ]`, `[ -c ]`, `[ -L ] && [ ! -e ]` and `[ -e ]` — never open the file. Never put a recursive reader in a verify block.
**Warning signs:** a verify block containing `grep -r`, `find . -type f | xargs`, or `tar -cf - .`.

### Pitfall 2: the registry row lands in a different commit from the `EV-09` flip

**What goes wrong:** the gate goes red in one of two directions. Row first → `-- FAIL important-gates-unknown-id: line <n>` (EV-09 is not in the derived accepted set). Flip first → `-- FAIL important-gates-complete-uncovered: EV-09` **and** `-- FAIL important-gates-uncovered-gate: EV-09`.
**Why it happens:** `[VERIFIED: tools/check/steps/important-gates.sh:172, 285, 294, 297]` derives the accepted set from the requirement record's traceability table and enforces both directions (`important-gates-unknown-id` at `:285`, `important-gates-complete-uncovered` at `:294`, `important-gates-uncovered-gate` at `:297`).
**How to avoid:** one commit for the row, the flip, the count file, the 11 toy registries, the 10 toy counts and the 2 toy requirement records. Phases 14–23 record this as a standing deviation.
**Warning signs:** a plan that lists "add the registry row" and "flip EV-09" as separate tasks.

### Pitfall 3: the toy mirror is half-updated and ten controls go red at once

**What goes wrong:** the real registry moves to 162/439 and the good tree's toy registry still says 53/57; the ten overlay registries and nine overlay counts each carry their own numbers. A whole-file overlay that replaces the registry without its count refuses every row it kept (`[VERIFIED: data/expected/important-gates-count.ids, overlay comment]`: "a tree that replaced the registry without its count would refuse every row it kept, which is the finding this limb exists for").
**Why it happens:** the counts are **per tree**, not global.
**How to avoid:** after the edit, run `sh tools/check/run-controls.sh` and read the `controls=<n>/<n>` line; each tree's count is recomputed from its own registry, never incremented.
**Warning signs:** a plan that says "bump the count by one" without naming which of the 21 files.

### Pitfall 4: the container gate's log is copied after something else has run

**What goes wrong:** a later command (a `git clean`, a rebuild, a failed `cp`) destroys or overwrites `build/gate-linux.log`, and the phase can no longer prove the gate ran. W16.1's whole reason for existing is that a gate that ran but was not recorded cannot be told from one that did not.
**Why it happens:** the copy is "obvious" and gets deferred to the end of the task.
**How to avoid:** `cp build/gate-linux.log /tmp/gate-linux.24-01.log` is the **first** command after the run, before the `grep`, before the cleanup, before anything (`GUARDRAILS-v0.5:327`, lesson 18).
**Warning signs:** a task list where the `cp` is not the second bullet.

### Pitfall 5: the image tag and volume leak, and the next run's evidence is ambiguous

**What goes wrong:** `GATE_LINUX_IMAGE=ivs-gate-linux` leaves the tag behind; `docker volume create` leaves the volume; an interrupted run leaves the named container (because `--rm` only fires on a clean exit). A leftover makes "did *this* run produce that log?" unanswerable.
**Why it happens:** `--rm` feels like cleanup; it is only the container.
**How to avoid:** three explicit removals and three explicit empty-list proofs (`GUARDRAILS-v0.5:328-329`), plus `docker ps -a --filter name=ivs-gate-linux` after an interrupted run.
**Warning signs:** a verify block that proves only `docker ps -a` empty.

### Pitfall 6: a stale empty `build/gate-linux.log` reads as "the gate ran"

**What goes wrong:** `grep -q '^gate: PASS' build/gate-linux.log` against the **current** 0-byte file from Nov 26 fails — good — but a phase that writes the log with `>>` instead of `>` would append to whatever is there, and a phase that checks only `[ -s build/gate-linux.log ]` would be fooled by a stale non-empty one.
**Why it happens:** `[ -s ]` is not the check; the check is the `gate: PASS` line **and** a `gate: FAIL`/`gate-time` line count consistent with this run.
**How to avoid:** rely on the script's `>` redirection (`[VERIFIED: tools/gate-linux.sh:55]`), and check `grep -q '^gate: PASS'` **and** that the log's `gate-time total=` value is this run's (a stale log's total would be impossible to distinguish otherwise). The strongest form is the token-string equality to the macOS line, which a stale log cannot satisfy.
**Warning signs:** a verify block that checks existence rather than the PASS line.

### Pitfall 7: an appended pointer retracts the Phase 22 negative

**What goes wrong:** the appended sentence replaces the `pending:` prefix, or is placed *before* the `closed-negative:` marker, or the row's status is "tidied" from `open` to something else. Any of the three fires `exit-negative-count-underived` / `exit-negative-retracted` / `exit-negative-status` — and the first is a *count* failure, so the step reads as broken rather than as a wrong edit.
**Why it happens:** the resolver string is one long sentence and it is tempting to rewrite it.
**How to avoid:** append at the **end** of the string, keep `pending:` at the start, keep `Appended 2026-11-28: closed-negative:` in the middle, keep `status: "open"`.
**Warning signs:** a diff that shows a `-` line in `discrepancies.json` for one of the six ids.

### Pitfall 8: the exit literal is retyped with a hyphen

**What goes wrong:** `exit B - the list is closed` (hyphen) instead of `exit B — the list is closed` (em dash) in the close record. The record then does not contain the tree's literal form, and `GUARDRAILS-v0.5:348`'s mapping no longer matches by inspection.
**Why it happens:** em dashes are easy to lose in a terminal.
**How to avoid:** copy the string from `[VERIFIED: .planning/PROJECT.md:60]` or `[VERIFIED: .planning/ROADMAP.md:370]`, never retype it. Verify with `grep -c 'exit B — the list is closed, nothing was decided'` and by asserting the hyphen form occurs zero times in the new text.
**Warning signs:** a close record where the literal was typed from memory.

### Pitfall 9: `docs/stic/reference-notes.md` gets "helpfully" re-affirmed

**What goes wrong:** the plan appends a paragraph to the page that already says the packet is the only recorded resolver, and the sha pin at `data/expected/source-ledger-freeze.ids:39` goes stale → `source-ledger-freeze-stale: docs/stic/reference-notes.md`.
**Why it happens:** the packet reconciliation reads like it belongs on that page.
**How to avoid:** the sentence already exists at `:313-318`; append the pointer to `discrepancies.json` only. If an append is ever genuinely needed, re-take the pin in the same commit and keep `ledger-freeze=9/9`.
**Warning signs:** a task whose file list contains `docs/stic/reference-notes.md`.

### Pitfall 10: the cost window is quoted instead of recomputed, and two records disagree

**What goes wrong:** the close quotes `530 / 49 / 154` from the v0.4.0 close record (correct *there*, superseded *here*) instead of recomputing `388 / 37 / 117`. Or it quotes `3.44` for the milestone total when the four printed prices sum to `3.435`.
**Why it happens:** a record is a convenient source and the arithmetic is four lines.
**How to avoid:** `AGENTS.md`: "Recompute, never quote." Every figure in the close record §1 and §6 carries the command that produced it, in the same shape as `[VERIFIED: .planning/milestones/v0.4.0-MILESTONE-CLOSE.md:25-26]`.
**Warning signs:** a close record with no `sort -n` anywhere.

## Code Examples

### The container witness, exactly as the phase runs it

```sh
# Source: tools/gate-linux.sh:1-19 (header) and .planning/ops/GUARDRAILS-v0.5.md:324-329

# 0. probe, before anything else
docker info >/dev/null 2>&1 ; echo "docker rc=$?"            # 0 at HEAD

# 1. run with all three names; the image name is the script's own env var
GATE_LINUX_IMAGE=ivs-gate-linux sh tools/gate-linux.sh
#   container: --name (added to tools/gate-linux.sh:36)
#   volume:    docker volume create ivs-gate-linux (new; mounted at /w or created for the name alone)

# 2. the copy, FIRST
cp build/gate-linux.log /tmp/gate-linux.24-01.log

# 3. the witness
grep -q '^gate: PASS' build/gate-linux.log ; echo "pass-line rc=$?"
grep '^gate: ' build/gate-linux.log > /tmp/linux.token
sh tools/gate.sh > /tmp/g.out 2>&1 ; tail -1 /tmp/g.out > /tmp/mac.token
cmp /tmp/mac.token /tmp/linux.token ; echo "token strings equal rc=$?"

# 4. three removals, three empty proofs
docker rmi ivs-gate-linux 2>/dev/null ; docker volume rm ivs-gate-linux 2>/dev/null
docker ps -a --filter name=ivs-gate-linux
docker images --filter reference='ivs-*'
docker volume ls --filter name=ivs-
#   each prints its header only
```

### The limb, in the shape the file already uses

```sh
# Source: tools/hygiene.sh:55 (found), :50-52 (the ids-reader idiom), :135 (the pass line)
# Inserted between :131 and :134, inside the `if [ "$mode" = --tree ]` block opened at :81.

# The named-path inventory. One path per line, relative to the root, '#' comments skipped.
rootids="$root/data/expected/root-paths.ids"
if [ ! -f "$rootids" ]; then found unreadable "root-paths.ids"; fi
if [ -f "$rootids" ]; then
  while IFS= read -r rel; do
    case $rel in ''|'#'*) continue ;; esac
    [ -e "$rel" ] || [ -L "$rel" ] || continue      # absent is not a finding
    if [ -L "$rel" ] && [ ! -e "$rel" ]; then found special-path "$rel"; continue; fi
    if [ -p "$rel" ] || [ -S "$rel" ] || [ -b "$rel" ] || [ -c "$rel" ]; then
      found special-path "$rel"; continue
    fi
    # the second rule: an ignored *regular* file at depth 1
    case $rel in */*) continue ;; esac
    if [ -f "$rel" ] && git -c core.quotePath=false check-ignore -q -- "$rel"; then
      found root-leftover "$rel"
    fi
  done < <(grep -v -e '^#' -e '^[[:space:]]*$' "$rootids")
fi
```

*(The `< <(...)` process substitution is bash, not POSIX `sh`; the file is run by `dash` too, so the plan must write it as `grep … "$rootids" > "$tmp/rootpaths"` then `while … done < "$tmp/rootpaths"` — the idiom at `tools/hygiene.sh:119-121`.)*

### The three selftest cases

```sh
# Source: the shape of tools/check/steps/discrepancies.sh:59-89 and tools/check/steps/pkg-install.sh:872-894
# The fixtures live under the existing mktemp dir (tools/hygiene.sh:63-64 trap removes them).
st=0 ; stn=0
case_run() {  # $1 name, $2 expected rc, $3 expected token-or-empty
  stn=$((stn + 1))
  # … run the limb against a scratch ROOT and a scratch ids file, capture output
  # case 1 hygiene-special-path: a planted FIFO        -> must print  -- FAIL hygiene-special-path: <rel>
  # case 2 plain-tracked-file:  a regular file, tracked -> must print  NOTHING (the specificity guard)
  # case 3 hygiene-root-leftover: an ignored regular file at depth 1 -> must print -- FAIL hygiene-root-leftover: <rel>
}
# the pass line gains the count, after the existing token:
#   -- hygiene pass mode=tree hygiene-files=%s hygiene-selftest=%s/%s
```

The three cases are **one guard and its two specificity controls** (D24-05): case 1 is the stand-in, case 2 proves the limb is not "refuse everything", case 3 proves the second rule is not dead. A case set with only case 1 is lesson 20's defect.

### The recomputed cost window

```sh
# Source: .planning/milestones/v0.4.0-MILESTONE-CLOSE.md:25-26 (the method, in the project's own words)
for c in 13 8 10; do
  printf 'col%s: ' "$c"
  tail -5 .planning/ci-runs.tsv | cut -f"$c" | sort -n \
    | awk '{a[NR]=$1} END {printf "%s,%s,%s,%s,%s -> %s\n", a[1],a[2],a[3],a[4],a[5],a[3]}'
done
# at HEAD:  cpu_s 368,369,388,530,589 -> 388
#           build_s 35,35,37,49,52    -> 37
#           gate_s  115,115,117,154,172 -> 117
```

### The (i.4) append

```markdown
### (i.4) The line recomputed at the v0.5.0 close, with Phase 23 shipped

Appended at the v0.5.0 close. Neither (i.2) nor (i.3) nor anything before them is edited.

> the release ships the static package and the source archive, which carries the source of the build-only tools and of the build-only host shim; no shared object, no built host shim, no built inspection tool, no trace or disassembly output, no built present tool, no presented picture or sound, no content

Two clauses are new, inserted before `no content` and never a rewrite of (i.2): `no built present
tool, no presented picture or sound,`. Phase 23 shipped the build-only present limb, so the line
depends on it and on nothing else in this milestone.
```

*(Placed at `.planning/ops/RELEASE-OPS.md:245`, immediately before `## (j)` at `:246`.)*

## State of the Art

| Old approach | Current approach | When changed | Impact on this phase |
|---|---|---|---|
| `claims=29` as an unconditional invariant | `claims ∈ {29,30}` conditional on the declared exit (D-61, W14.1) | 2026-11-27, `GUARDRAILS-v0.5:125-145` | the close must state the exit beside any claim figure; one record still quotes it unconditionally (`.planning/PROJECT.md:501`) |
| the container gate as a "nice to have" local helper | a **phase exit** with a copied log and three named resources (W16) | 2026-11-27, `GUARDRAILS-v0.5:184-208` | criterion 1 is satisfiable only by an actual run recorded first |
| `git status` as the clean-state check | a named-path limb with a committed FIFO stand-in (W15, D-63) | 2026-11-27, `GUARDRAILS-v0.5:158-182` | three limbs were blind; a fourth is added, inside `hygiene` |
| a closed source list re-searched until a source turns up | a bounded final negative that retires a resolver and closes no row (D-59) | 2026-11-28, Phase 22 | the six rows stay `open`; a pointer is appended |
| the release-decision line recomputed per milestone | the same line + an appended `(i.4)` when Phase 23 ships | 2026-11-27, scoping-3 §4.3 | one append, two clauses, four recomputed rows |
| `docs/runner.md`'s "the only way anyone sees the owner's own run" | **gone** — the sentence no longer exists | before Phase 23 (`23-RESEARCH.md:700-703`) | the sweep has nothing to correct there |

**Deprecated / outdated, and what to do about each:**

- `.planning/ops/GUARDRAILS-v0.4.md:37` ("`claims=29` and `provisional=28` are invariants too") — **superseded**, frozen archive, do not edit. `GUARDRAILS-v0.5:125-145` is the live rule.
- `.planning/milestones/v0.4.0-MILESTONE-CLOSE.md`'s `530 / 49 / 154` — correct at its commit, **superseded** by two later rows; recompute.
- `.planning/ROADMAP.md:594-601` ("v0.5.0 — scoped … (not started)", four phases `0/3 Pending`) — **stale**, contradicted by `:132-135`; the sweep should reconcile it.
- scoping-3 §4.2's `2865 today` for `git ls-files` — **stale by 200 files**; recompute.
- scoping-1 §10 items 6 and 7 (`docs/RIGHTS.md` four-scope/six-page; the roadmap's bank-modes gate) — **already closed** by Phase 21.
- `data/expected/claims-exit.ids` and the `claim-exit` tokens (scoping-4 row g1) — **never built**; record as carried debt.
- `docs/runner.md`'s stale sentence — **already gone**; nothing to do.

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|---|---|---|
| A1 | The `data/expected/hygiene-selftests.ids` grammar should be one case name per line with `#` comments, copied from `discrepancies-selftests.ids` / `runner-selftest.ids` | Q2 | The file is new, so its grammar is *inferred*, not read. Low risk: `important-gates.sh:222-224` reads `awk '/^#/ { next } NF { print "mutant", $1 }'`, so the first field is the name whatever else is on the line — the only real constraint is one name per line |
| A2 | The `data/expected/root-paths.ids` grammar should be one relative path per line with `#` comments | Q4 | Inferred from `pkg-install-files.ids` and `binary-ext.txt`; the limb is the only reader, so the plan can define it freely — but it should match the convention so a stranger can read it |
| A3 | The three case names besides `hygiene-special-path` are unconstrained by any record | Q2 | If a record does name them the plan must use those names; the research found none. Low risk — the inventory is the pin |
| A4 | The volume is the plan's design choice (create-and-mount, or create-and-remove) | Q1 | Medium risk: W16.3 says "image, container and volume named `ivs-gate-linux` and removed", which a create-and-remove satisfies vacuously. A reviewer could call that a name without a purpose; the plan should state which reading it takes and why |
| A5 | The `hygiene` gate name is acceptable as a new name | Q5 | Low: `steps` is the pinned invariant, gate names are free (`^[a-z0-9][a-z0-9-]*$`), and Phase 23 added `present` |
| A6 | `.planning/PROJECT.md:501` is the one unconditional `claims=29` a Phase-24 record may correct | Q10 | Medium: a reviewer might read the v0.4.0-era records at `:104`/`:155` as also in scope. They are dated release records, and I9 protects archives; the plan should say which and why |
| A7 | `data/expected/claims-exit.ids` should be recorded as debt rather than built | Q10 | Medium: `D-61` names the mechanism as the way the condition is checked. If the plan-checker reads `D-61` as binding on Phase 24, building it becomes in scope — but the CONTEXT's out-of-scope list ("any new capability") and `I1` both point the other way. **This is the one decision the plan should state explicitly in its own words** |
| A8 | The macOS token line for the byte comparison is produced by `sh tools/gate.sh` on the same tree, not stored in a file | Q1 | Low: no committed file holds it, and the token line moves with every count; the only honest comparison is two live runs |
| A9 | The `ivs-gate-linux` container name is added to `tools/gate-linux.sh:36` rather than by the caller | Q1 | Low: `docker run` has no env-var indirection for `--name`, and the script is a local helper (not a gate step, not in CI), so editing it is free. The alternative — the caller wrapping the script — cannot name the container at all |

## Open Questions (RESOLVED)

1. **Does `tools/gate-linux.sh` already carry the `ivs-gate-linux` naming?**
   - What we knew: `24-CONTEXT.md` "Reusable Assets" says it does.
   - **RESOLVED: No.** `[VERIFIED: tools/gate-linux.sh:20,36]` — no `ivs` string, no `--name`, no volume. The image name is the caller's `GATE_LINUX_IMAGE`; the container needs a flag; the volume does not exist; `not run` is a record form. See Q1 and the contradiction table row 1.

2. **Which file holds the hygiene selftest case names?**
   - What we knew: the CONTEXT calls it "the existing hygiene selftest inventory".
   - **RESOLVED: none exists.** Create `data/expected/hygiene-selftests.ids` **and** add it to the five-inventory loop at `tools/check/steps/important-gates.sh:220-221` (plus the two prose sites at `:132-136` and `:210`). See Q2.

3. **Where does the limb's code live?**
   - What we knew: D24-16 names `tools/check/steps/hygiene.sh`.
   - **RESOLVED: `tools/hygiene.sh`, inside the `--tree` block between `:131` and `:134`.** The step is a nine-line wrapper; every token it emits comes from `tools/hygiene.sh`; the pass line to extend is `:135`. A case added there still runs *in the step*. See Q2.

4. **Does `docs/runner.md` still carry the falsified sentence?**
   - What we knew: the CONTEXT and ROADMAP both name it.
   - **RESOLVED: no.** `grep -rn "only way" docs/` → nothing; the phrase survives only in two `.planning/` scoping records. `23-RESEARCH.md:700-703` measured the same at `fc2a6ee`. Nothing to correct. See Q8.

5. **Which section of `docs/owner-images.md` holds the falsified sentence?**
   - What we knew: "What this route does not do".
   - **RESOLVED: `:86`, not the `:185` section.** The `:185` section's four bullets are all still true. See Q8.

6. **Does Phase 24 need to append to `docs/stic/reference-notes.md` for criterion 3?**
   - What we knew: `GUARDRAILS-v0.5` A4 lists "the appended `reference-notes` note" as part of the Exit-B commit — which was Phase 22's.
   - **RESOLVED: no.** `[VERIFIED: docs/stic/reference-notes.md:313-318]` already names `D10-VID-08` as the only recorded resolver and names the six rows. The page is sha-pinned; editing it forces a re-pin for a sentence that is already right. Append the pointer to `discrepancies.json` only. See Q9.

7. **Is the six-row negative still green at HEAD, and are the three counts what D24-07 says?**
   - What we knew: D24-07 says `pending-resolvers` stays 20, `open` stays 101.
   - **RESOLVED: yes, recomputed.** `discrepancies=110`, `pending-resolvers=20`, `open=101`, `d10-items=47`, `exit-negative=6/6`, `exit-negative-derived=110/20/101`, `discrepancies-selftest=2/2` — from both `python3` over `data/discrepancies.json` and the step's own run. See Q9.

8. **Where is the exit declared, and is it machine-checked?**
   - What we knew: D-61 requires every phase record to state it; scoping row g1 designed `data/expected/claims-exit.ids`.
   - **RESOLVED: prose only, in three files, and the mechanism does not exist.** `[VERIFIED: .planning/PROJECT.md:60]`, `[VERIFIED: .planning/ROADMAP.md:370]`, `[VERIFIED: docs/stic/reference-notes.md:298]`; `data/expected/claims-exit.ids` absent, no `claim-exit` token in `tools/check/steps/claims.sh`. Record as debt (A7). See Q10.

9. **What are the last-five medians at HEAD, and is there a script?**
   - What we knew: `STATE.md:898` records 388/37/117; the v0.4.0 close records 530/49/154.
   - **RESOLVED: 388 / 37 / 117, recomputed, and there is no script.** `STATE.md:898` agrees with the recomputation; the v0.4.0 close's figures were correct at its own commit and are superseded. The method is the awk in `v0.4.0-MILESTONE-CLOSE.md:25-26`. See Q6.

10. **What does a D-30 minor bump touch?**
    - What we knew: D-30 says a minor bump for anything but an API/format change; `PROJECT.md:50` conditions it on Phase 23 shipping a new build-only target.
    - **RESOLVED: `core/include/ivs/ivs.h:24` (`MINOR 4u` → `5u`) and a `## [0.5.0]` section in `CHANGELOG.md`. `CMakeLists.txt` is derived and must not be edited.** Phase 23 shipped `ivs_present`, so minor is correct. See Q7.

11. **Where does the close record land?**
    - What we knew: v0.1.0 used `08-MILESTONE-CLOSE.md` inside the archived phase directory; v0.4.0 used `<milestone>-MILESTONE-CLOSE.md` at the archive root.
    - **RESOLVED: `.planning/milestones/v0.5.0-MILESTONE-CLOSE.md`, nine sections numbered `## 1.`–`## 9.` following `GUARDRAILS-v0.5` §7's wording** (which differs from v0.4.0's: §2 gains "special paths", §4 says "four dispositions", §9 gains the `READY, NOT PUBLISHED` alternative). See Q11.

12. **Is `docs/packaging.md` already updated for the present limb?**
    - What we knew: scoping-3 §4.2 says the close record must state that the source archive carries `tools/present/` sources.
    - **RESOLVED: no.** `grep -n "present\|ivs-present" docs/packaging.md` → nothing. The close record §6 and the (i.4) note are the records that must state it; adding a `docs/packaging.md` paragraph is optional and would be a fourth doc edit the CONTEXT does not name. See Q7.

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|---|---|---|---|---|
| `docker` | criterion 1 (the container witness) | ✓ | `29.5.2`, `docker info` rc 0 | **`not run: <reason>` line + carried debt row** (W16.4, D24-03) — never a pass |
| `git` | `git ls-files -co`, the blindness probes, the root-path removal record | ✓ | system | none needed |
| `tar` | the tree stream into the container | ✓ | system (macOS/BSD tar; `COPYFILE_DISABLE=1` set at `:53-54`) | none needed |
| `cmake` ≥ 3.25 | `tools/check/*.cmake`, `CMakePresets.json:3` | ✓ | `CMakePresets.json:3` `"minor": 25` | none needed |
| `awk`, `grep`, `sed`, `sort`, `find`, `mktemp`, `timeout` | the limb, the medians, the probes | ✓ | POSIX / system | none needed |
| `python3` | the `discrepancies.json` cross-check (throwaway) | ✓ | system | the step's own pass line gives the same three counts |
| network (inside the container) | `apt-get update && install` at `tools/gate-linux.sh:44-46` | ✓ (assumed; the run proves it) | — | a failed `apt-get` exits 2 with `gate-linux: apt-get failed` and 20 lines of `/apt.log` — that is a `not run` cause, not a pass |
| a GitHub CLI / API read | close record §3 (PRs = 0, issues = 0, rulesets `28169379` / `28169381`) | ✓ (`gh` in use since v0.1.0) | — | record "not read" with the reason; never invent a zero |

**Missing dependencies with no fallback:** none at HEAD. The one that would block is `docker`, and W16.4's `not run` line is its designed fallback — which means **nothing in this phase is blocked**, only differently recorded.

**Missing dependencies with fallback:** the network inside the container. A failure there is a `not run` cause with the `apt-get` tail as the reason.

## Validation Architecture

`workflow.nyquist_validation` is absent from `.planning/config.json` (the key is not present), so this section is **included** per the absent-means-enabled rule.

### Test Framework

| Property | Value |
|---|---|
| Framework | **CTest via CMake presets** for the C suites (`CMakePresets.json:41-57`, presets `dev` and `release`), **plus 38 POSIX-shell gate steps** driven by `tools/gate.sh`. This phase adds nothing to either |
| Config file | `CMakePresets.json` (presets) and `data/expected/gate-steps/*.ids` (the step inventory, 38 lines across 24 files — `cat data/expected/gate-steps/*.ids \| grep -v '^#' \| awk 'NF' \| wc -l` → **38**) |
| Quick run command (one step, < 2 s) | `ROOT=$PWD CHECK_DIR=$PWD/tools/check FILELIST=$(git ls-files -co --exclude-standard > /tmp/fl.txt; echo /tmp/fl.txt) sh tools/check/steps/<step>.sh` — e.g. `hygiene` (measured ~1 s, `hygiene-files=3065`), `discrepancies` (~1 s), `important-gates` (< 1 s) |
| Full suite command | `sh tools/gate.sh` — measured at HEAD: last-five median `gate_s` **117**, `build_s` **37**; two shells sequentially compared (`sh tools/gate.sh` then `dash tools/gate.sh`) |
| Container suite command | `GATE_LINUX_IMAGE=ivs-gate-linux sh tools/gate-linux.sh` — several minutes on an arm64 host (amd64 emulated; `[VERIFIED: tools/gate-linux.sh:17-19]`) |

### Phase Requirements → Test Map

EV-09 has five criteria. Each row names the **automated check that decides it**, whether it is a Wave-0 file that must exist first, and where the evidence is committed.

| Req ID / criterion | Behavior | Test Type | Automated Command | File Exists? |
|---|---|---|---|---|
| **EV-09.1** the container gate actually ran, log copied first, token string equal to macOS, three resources gone | witness | **verify-time probe** (not a gate step; not in CI — the hosted gate cannot witness itself) | `docker info >/dev/null 2>&1; echo rc=$?` · `GATE_LINUX_IMAGE=ivs-gate-linux sh tools/gate-linux.sh` · `cp build/gate-linux.log /tmp/gate-linux.24-01.log` · `grep -q '^gate: PASS' build/gate-linux.log` · `cmp <(grep '^gate: ' build/gate-linux.log) <(sh tools/gate.sh >/tmp/g.out 2>&1; tail -1 /tmp/g.out)` · `docker ps -a --filter name=ivs-gate-linux` / `docker images --filter reference='ivs-*'` / `docker volume ls --filter name=ivs-` all header-only | ✅ the tool exists (`tools/gate-linux.sh`); ❌ the `--name` flag and the volume do not — **Wave 0** (task 24-01) |
| **EV-09.2a** the limb fires on a planted FIFO for its own stated reason | unit (in-step selftest) | `sh tools/check/steps/hygiene.sh` prints `-- FAIL hygiene-special-path: <rel>` on the case's fixture; the case passes only when that exact token appears | ❌ **Wave 0**: `data/expected/root-paths.ids` + `data/expected/hygiene-selftests.ids` + the sixth-inventory edit + the limb itself |
| **EV-09.2b** the limb does **not** fire on a plain tracked file at the same name (the specificity guard) | unit (in-step selftest) | the same run; the case passes only when **no** token is printed for that fixture | ❌ **Wave 0** (same files) |
| **EV-09.2c** the limb fires on an ignored regular file at depth 1 | unit (in-step selftest) | the same run prints `-- FAIL hygiene-root-leftover: <rel>` | ❌ **Wave 0** (same files) |
| **EV-09.2d** the limb passes on the cleaned tree, and prints its own count | integration (every gate run) | `sh tools/check/steps/hygiene.sh` → `-- hygiene pass mode=tree hygiene-files=<n> hygiene-selftest=3/3`, rc 0 | ❌ **Wave 0** (the pass-line edit at `tools/hygiene.sh:135`) |
| **EV-09.2e** the three root paths are gone (or debt-recorded) | integration | `test ! -e fifo.in && test ! -e fifo.out && test ! -e two.bin` · `find . -maxdepth 1 -mindepth 1 ! -type f ! -type d` prints nothing | ✅ the probe exists; the *removal* is the task |
| **EV-09.2f** the limb's registry row resolves and the counts move | integration | `sh tools/check/steps/important-gates.sh` → `-- important-gates pass gates=162 lines=439`, rc 0; `sh tools/check/run-controls.sh` → `controls=<n>/<n>` with every toy tree green | ❌ **Wave 0/1**: the sixth inventory (Wave 0) and the row + count + 21 toy mirrors + 2 toy records (Wave 1, one commit with the `EV-09` flip) |
| **EV-09.3** the packet, ledger and six rows are reconciled for Exit B | integration (already exists) | `sh tools/check/steps/discrepancies.sh` → `exit-negative=6/6 exit-negative-derived=110/20/101 discrepancies-selftest=2/2`, `pending-resolvers=20 open=101` | ✅ **the mechanism exists and is green at HEAD.** Wave 0: none. The work is the six appended pointers (a `data/discrepancies.json` edit the existing checker re-verifies) |
| **EV-09.3b** the exit is stated in the tree's one literal form | verify-time grep | `grep -c 'exit B — the list is closed, nothing was decided' .planning/milestones/v0.5.0-MILESTONE-CLOSE.md` ≥ 1, and `grep -c 'exit B - the list' …` = 0 (hyphen form absent) | ✅ no file needed; the close record is the artifact |
| **EV-09.4** the falsified sentences are corrected inline **and** by appended amendment | verify-time grep + human diff | for each of the three pages: the false clause is absent from the inline text, and `grep -c '^## Appended amendment A-24-' docs/<page>` ≥ 1. The *truth* of the new sentence is a review act — recorded as such, never as a machine verdict | ✅ no file needed; `docs/handoffs.md`, `docs/owner-images.md` exist; `docs/runner.md` needs **no** change |
| **EV-09.5a** the cost window is recomputed by arithmetic and charged with one checkpoint word per phase | verify-time arithmetic | the `for c in 13 8 10 … tail -5 … sort -n … awk` block, printed in the close record with its output; four checkpoint words, each one of the three-vocabulary values; the total recomputed from the four printed prices | ✅ no file needed; `.planning/ci-runs.tsv` is the authority |
| **EV-09.5b** the release decision is one recomputed line, `(i.4)` appended | integration | `grep -c '^### (i.4)' .planning/ops/RELEASE-OPS.md` = 1 and `grep -c '^### (i.2)' …` = 1 with (i.2)'s text unchanged from `:182`; the four clause rows recomputed (`tools/present/` = 4 files, `present-unlisted-member` in `release-assets-selftests.ids`, `pkg-install-files.ids` = 11, `.ppm`/`.wav` in `.gitignore` and `binary-ext.txt`); `sh tools/check/steps/release-assets.sh` and `…/pkg-install.sh` green (`release-selftest=14/14`, `pkg-selftest=22/22`) | ✅ the checks exist; the (i.4) section does not — **Wave 2** |
| **EV-09.5c** the version is `0.5.0` and the changelog section exists | integration | `grep -q '^#define IVS_API_VERSION_MINOR 5u$' core/include/ivs/ivs.h`; `grep -q '^## \[0.5.0\]$' CHANGELOG.md`; the release script's own version-policy check (`version-skew`, `changelog-section-missing` cases in `release-assets-selftests.ids`) refuses a mismatch | ✅ the checks exist; the bump is **Wave 2** |
| **EV-09.5d** the close record carries nine sections and four dispositions | verify-time grep | `grep -c '^## [1-9]\.' .planning/milestones/v0.5.0-MILESTONE-CLOSE.md` = 9; the four dispositions each present by name (Phase 22's exit with the closed size, Phase 23 not dropped, the six rows still `open` with a pointer, no new handoff row and no claim citing one) | ❌ **Wave 2** (the file is new) |
| **EV-09.5e** the push row is recorded after the push | integration | `sh tools/check/steps/ci-log.sh` → `-- ci-log pass ci-runs=<n+1>` with the new row's `event=push`, a 2026-11-28 date and no `ci-log-order`/`ci-log-duplicate` finding | ✅ the checker exists; the row is **Wave 2**, in the follow-up commit D24-20 requires |

**Every capability lands as an id in an existing suite.** No new gate step, fault or golden is created: `steps` stays 38, `faults` stays 238, `goldens` stays 29. The one new *gate name* (`hygiene`) is a registry name, not a step.

### Sampling Rate

- **Per task commit:** the targeted step(s) the task touches, by the quick-run form above. For 24-02 that is `hygiene` then `important-gates` then `run-controls.sh` (the toy mirror is where a half-update shows up). For 24-03 that is `discrepancies`, `claims`, `ci-log`, `release-assets`, `pkg-install`.
- **Per wave merge:** `sh tools/gate.sh` in full, both shells sequentially compared (`sh` then `dash`, `tail -1` each, byte-identical) — never concurrently (lesson 33). The container gate runs **once** per phase, at the phase's start commit or on the tree the close will use, and its log is copied first.
- **Phase gate:** `sh tools/gate.sh` green, `git status --porcelain` empty, one worktree, no stashes, no FIFO at the root, `docker ps -a`/`images`/`volume ls` filtered on `ivs-` all empty — before `/gsd:verify-work`.

### Wave 0 Gaps

The files that must exist **before** the Wave-1 tasks can run their own checks. All are created by plan 24-02's first task, in one commit, because the limb cannot pass its own selftest until the inventory exists and the registry cannot resolve the row until the sixth inventory is registered.

- [ ] `data/expected/root-paths.ids` — the three named paths (`fifo.in`, `fifo.out`, `two.bin`), one per line, `#` header naming the owning plan and the reason a walk is forbidden (Q4)
- [ ] `data/expected/hygiene-selftests.ids` — the three case names, one per line, `#` header naming the owning plan, D24-05's three limbs and the registry row that resolves through it (Q2)
- [ ] `tools/check/steps/important-gates.sh` — the sixth path in the loop at `:220-221`, and the two prose sites at `:132-136` and `:210` (Q2)
- [ ] `tools/hygiene.sh` — the limb, the three cases, the `hygiene-selftest=<ok>/<total>` token on the pass line at `:135` (Q2)
- [ ] `tools/gate-linux.sh` — the `--name` flag at `:36` (and the volume, if the plan takes it there) (Q1)

**No Wave-0 gap for the records half.** Every check criteria 3, 4 and 5 need already exists and is green at HEAD: `discrepancies` (`exit-negative=6/6`), `claims` (`claims=29 provisional=28 handoffs=9`), `ci-log` (`ci-runs=121`), `release-assets` (`release-selftest=14/14`), `pkg-install` (`pkg-selftest=22/22`), `important-gates` (`gates=161 lines=438`).

### Latency notes

- **The container gate is the phase's only slow check** — several minutes on an arm64 host because amd64 runs emulated (`[VERIFIED: tools/gate-linux.sh:17-19]`: "On an arm64 host amd64 runs emulated and the gate takes several minutes"). Run it **once**, after the log destination is decided and before the close's records, and copy the log first.
- **One container gate at a time** (lesson 18). A second concurrent run would collide on the `--name` this phase adds — which is a feature, not a bug: the collision is the enforcement.
- **The quick steps are all sub-2-second** (`hygiene` ~1 s at 3065 files, `discrepancies` ~1 s, `important-gates` < 1 s, `ci-log` < 1 s), so the per-task loop costs nothing against the 21 cpu-s allowance. **The container run is local and is not a hosted `cpu_s` at all** — it never appears in `.planning/ci-runs.tsv`, which is why the ledger's last row stays a hosted run.
- **The hosted push run** the close records costs one row and one checkpoint word; it is the only hosted minute this phase spends.

## Security Domain

`security_enforcement` is absent from `.planning/config.json`, so this section is included.

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---|---|---|
| V1 Architecture | **yes** — the phase's whole claim is that a stranger can check the close | the nine-section close record + the four dispositions, each naming a committed file |
| V2 Authentication | no | no auth surface; the GitHub read in §3 is the orchestrator's own credential, never committed |
| V3 Session Management | no | no session |
| V4 Access Control | **partly** | the container gate must not run two at once (the `--name` collision is the control) and must leave no resource (`docker ps -a`/`images`/`volume ls` proofs) |
| V5 Input Validation | **yes** | the limb validates each named path's type before touching it (`[ -p ]`, `[ -S ]`, `[ -b ]`, `[ -c ]`, dangling `-L`, `-e`) and never opens it; `data/expected/root-paths.ids` and `data/expected/hygiene-selftests.ids` are parsed with the project's comment/blank convention and refused if absent or empty (`found unreadable`, `read_ids`'s `-inventory-missing` / `-inventory-empty`) |
| V6 Cryptography | **no new use** | the phase re-takes no sha pin (Q9 says not to edit the pinned page). If it ever did, the pin is `cmake -E sha256sum`, never a hand-typed digest (`[VERIFIED: data/expected/source-ledger-freeze.ids:2-3]`) |
| V7 Error Handling & Logging | **yes** | a finding names the rule and the path, never the matched text (`[VERIFIED: tools/hygiene.sh:12-13]`: "Findings name the rule and the file (or short commit), never the matched text, so the output is safe to paste anywhere"); a grep failure is a finding, never "no match" (`file_leaks`, `[VERIFIED: tools/hygiene.sh:70-80]`) |
| V8 Data Protection | **yes** | `build/gate-linux.log` is written to the ignored `build/` and its copy goes to `/tmp`; neither is committed. The log holds the gate's output — paths and token strings, no secret. `[VERIFIED: tools/hygiene.sh:12-13]` is what keeps a finding safe to paste |
| V9 Communications | no | nothing new crosses a network except `apt-get` inside the throwaway container |
| V10 Malicious Code | **yes** | the container is `--rm`, has no bind mount of the host tree (the tree is streamed in by `tar` on stdin, `[VERIFIED: tools/gate-linux.sh:4-6]`: "nothing is mounted and nothing in the working tree is written except the log"), and installs from Ubuntu's own archive |
| V11 Business Logic | **yes** | the three-direction registry rule (row ⇄ accepted set ⇄ count) is the logic this phase must not break; a count going down is refused by name |
| V12 Files & Resources | **yes** | the three root paths are *deleted*; the container, image and volume are *removed*; the `build/gate-linux.out`/`.rc` leftovers are removed. `AUTONOMY.md:220-222` is the standing rule |
| V13 API & Web Service | no | no API surface |
| V14 Configuration | **yes** | `GATE_LINUX_IMAGE` is set for one invocation inline, never persisted; no `.env`, no CI secret, no workflow edit |

### Known Threat Patterns for a records-and-witness phase

| Pattern | STRIDE | Standard Mitigation |
|---|---|---|
| **A gate recorded as passing when it did not run** | Repudiation | `docker info` rc recorded first; the copied log with a `gate: PASS` line; the token string compared to the macOS line; `not run: <reason>` + a debt row as the only alternative (W16.4, lesson 24). This is the single most important threat of the phase |
| **A check that hangs on the defect it looks for** | Denial of service | the ids file bounds the read; never a recursive reader; the bounded `timeout` is for the *probe*, not for the limb |
| **A count silently going down** (a row marked resolved because a route closed) | Tampering | `exit-negative.cmake` re-derives the three counts from the record and refuses `-count-underived`; the six rows' `open` status and their `MARKER` are both compared; the six-row inventory is one-way against the record |
| **A stale resource leaking into the next run's evidence** | Repudiation | three named resources, three removals, three empty-list proofs; one gate at a time; the `--name` collision enforces it |
| **A stale sentence left standing where a reader finds it first** | Tampering (of the record) | inline correction **and** appended amendment, both, per D24-09; the amendment is a `##` section with a date and an id, never a rewrite |
| **A quoted figure that disagrees with the file** | Repudiation | recompute by arithmetic in the verify block; every figure in the close record carries its command; `AGENTS.md`'s "Recompute, never quote" |
| **A release line naming an artifact the archive does not carry** | Repudiation | each of (i.4)'s clauses gets its own recomputed row against a built archive or a committed inventory (`release-assets`, `pkg-install`, `tools/present/` = 4 files) |
| **A handoff row smuggled in as an exit criterion** | Elevation of privilege (of a human act into a verdict) | `handoffs` stays 9; no claim cites a row; the claims step's artifact refusal is the mechanism |
| **A secret or home path in a newly-written record** | Information disclosure | `tools/hygiene.sh --tree` runs on every gate run over the new files, and its findings name the rule and the file, never the text |

**No new threat surface is created.** The phase adds no executable, no network path, no credential, no output file outside `build/` and `/tmp`. The one new *writable* thing is the container volume (if taken), which is removed.

## Sources

### Primary (HIGH confidence — read in full this session, with the command in the text)

- `tools/gate-linux.sh` (58 lines) — image/platform env vars, `set -- run --rm -i`, the log path, all exit codes, the absence of `ivs-`/`--name`/`not run`
- `tools/hygiene.sh` (223 lines) — the `--tree`/`--history` structure, `found()`, the ids-reader idiom, the pass line at `:135`, the `mktemp` trap
- `tools/check/steps/hygiene.sh` (9 lines) — the wrapper, verbatim
- `tools/check/steps/important-gates.sh` (335 lines) — the registry grammar, the derived accepted set, the five-inventory loop at `:220-221`, the count comparison, the pass line
- `tools/check/exit-negative.cmake` — the `MARKER`, the append-accepted rule, the three re-derived counts
- `tools/check/steps/discrepancies.sh` — the in-step selftest shape and the merged pass line
- `tools/check/selftest-inventory.sh` — the inventory rule and its stand-in
- `tools/check/pass-line.sh` — the verdict-must-be-last rule
- `tools/gate.sh:100-200` — the producer/preflight classification, the step inventory check, the replay
- `tools/check/steps/ci-log.sh` — the 13 columns and the four format tokens
- `tools/ci-record.sh:1-30` — the writer and the column meanings
- `.planning/ci-runs.tsv` (122 lines) — the 121 data rows, the 94/27 event split, the last five
- `.planning/ops/GUARDRAILS-v0.5.md` §1.7 (W15), §1.8 (W16), §1.10 (A6), §2.1 (I1–I10), §4 (definition of done), §7 (close-state reconciliation)
- `.planning/ops/RELEASE-OPS.md` (293 lines) — (i), (i.1), (i.2), (i.3), `## (j)` at `:246`
- `.planning/milestones/v0.4.0-MILESTONE-CLOSE.md` — the nine-section convention (`:7-114`) and the median method (`:25-26`)
- `.planning/milestones/v0.1.0-phases/08-…/08-MILESTONE-CLOSE.md` — the older `A`–`K` convention
- `.planning/PROJECT.md` — D-30 at `:374`, D-61 at `:399`, the Phase 22 exit at `:60`, the opening block at `:495-512`
- `.planning/REQUIREMENTS.md` — EV-09 at `:70-81`, the traceability row at `:165`
- `.planning/ROADMAP.md` — Phase 24 at `:427-462`, the two contradictory progress tables at `:132-135` and `:594-601`
- `.planning/STATE.md` — the recorded constraints at `:890-945`, the opening medians at `:898`
- `.planning/AUTONOMY.md:209-222` — the docker/`ivs-<purpose>` and process-hygiene rules
- `.planning/research/v0.5.0-scoping-4-verification.md` — row i1 at `:57`, the limb's measured defect at `:137-147`, the automated/throwaway/handoff split at `:152-177`
- `.planning/research/v0.5.0-scoping-3-rights-format-packaging.md` — §4.2 (`:320-332`), §4.3 (`:334-360`), §4.5 (`:371-376`), §7 (the freeze table at `:407-423`)
- `.planning/research/v0.5.0-scoping-1-phase-decomposition.md:300-320` — the seven stale-text obligations
- `.planning/phases/23-a-way-to-look/23-RESEARCH.md:690-710` — the measured absence of `docs/runner.md`'s sentence
- `data/expected/important-gates.ids` (952 lines, 438 data rows, 161 gate names)
- `data/expected/important-gates-count.ids` — `gates 161` / `lines 438`
- `data/expected/important-gates-excluded.ids` — EV-09 absent
- `data/expected/exit-negative.ids` — the six rows
- `data/expected/discrepancies.ids` — 110 rows
- `data/expected/handoffs.ids` — 9 rows
- `data/expected/d10-measurements.ids` — the `D10-VID-08` row at `:44`
- `data/expected/pkg-install-files.ids` — 11 paths
- `data/expected/release-assets-selftests.ids` — 14 cases including `present-unlisted-member`
- `data/expected/runner-selftest.ids` — the inventory-grammar model
- `data/expected/source-ledger-freeze.ids` — the nine pinned paths
- `data/discrepancies.json` — the six rows' appended sentences, recomputed 110/20/101
- `docs/handoffs.md` — `:78` the packet, `:123-135` the D11 section, `:167-177` H16-2
- `docs/owner-images.md` — `:86` the falsified sentence, `:185` the section
- `docs/stic/reference-notes.md` — `:298` the exit literal, `:313-320` the packet and the claims pair
- `.gitignore` — `:11` `*.bin`, `:18` `*.wav`, `:20` `*.ppm`, `:32` `/build/`
- `core/include/ivs/ivs.h:23-27` — the version macros
- `CMakeLists.txt:5-20` — the version derivation
- `CHANGELOG.md:7-11` — `[Unreleased]` and `[0.4.0]`
- `CMakePresets.json` — `dev`/`release`, `cmakeMinimumRequired` 3.25

### Secondary (MEDIUM confidence)

- `tools/check/controls/_good/tree/data/expected/important-gates.ids` and the 10 overlay registries — read by tail and count; the exact per-tree numbers must be recomputed at edit time
- `tools/check/controls/_good/tree/.planning/REQUIREMENTS.md` and `milestones/v0.1.0-REQUIREMENTS.md` — read by tail; the row to add is `| EV-09 | Phase 24 | Complete |` by analogy with the `TOOL-10` row
- `docs/diagnostics.md:305` and the five other `A-14-02` sections — the amendment idiom, read by heading only

### Tertiary (LOW confidence — marked for validation)

- The exact `apt-get` behaviour inside the container (network reachability, package versions) — not exercised this session; the run proves it or exits 2 with `gate-linux: apt-get failed`
- The precise per-file latency of the new limb — asserted as sub-2-second by analogy with the existing `--tree` run (measured ~1 s at 3065 files), not measured for the new cases

## Metadata

**Confidence breakdown:**

- **Standard stack: HIGH** — nothing is installed; every tool's version was read from a committed file or `--version` this session (`docker 29.5.2`, `cmake` ≥ 3.25 from `CMakePresets.json:3`).
- **Architecture: HIGH** — every file, line number, token and count was read from a committed file this session, and every figure was recomputed rather than quoted. The two places the frozen scoping disagrees with the tree (Q12) are reported rather than reconciled.
- **Pitfalls: HIGH on the mechanical ones** (1–7, 9–10 — each is anchored to a measured behaviour or a committed refusal token), **MEDIUM on Pitfall 8** (the em-dash literal is a transcription risk, not a measured failure).
- **The two Wave-0 files' grammars: MEDIUM** — inferred from the inventories they sit beside (Assumptions A1, A2), because they do not exist.

**Research date:** 2026-11-28
**Valid until:** the phase's own close commit. Unlike a fast-moving dependency, nothing here goes stale by the calendar — but three figures **will** move the moment a commit lands: `gates`/`lines` (the registry row), `ci-runs` (the push row), and the last-five medians (any new row). **Recompute all three at the close; do not carry these numbers into the close record.** The one figure that must *not* move is `pending-resolvers=20` / `open=101` — a change there is the defect this phase exists to refuse.
