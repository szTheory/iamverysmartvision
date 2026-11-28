---
phase: 23
slug: a-way-to-look
status: findings
asvs_level: 1
block_on: high
requirement: TOOL-10
commit_range: 9586a66..HEAD
commit_range_phase: 07e0b026..beecd856
audited: 2026-11-28
auditor: gsd-security-auditor
exit: "exit B — the list is closed, nothing was decided"
threats_total: 12
threats_closed: 11
threats_accepted: 0
threats_open: 0
threats_open_non_blocking: 1
findings:
  high: 1
  medium: 1
  low: 1
  total: 3
findings_carried: 1
findings_closed:
  high: 1
findings_open:
  high: 0
  low: 1
findings_accepted:
  medium: 1
closed_in:
  - 31e97eea
closed_at: 2026-11-28
---

# Phase 23 — Security audit (ASVS L1)

**Phase:** 23 — A Way to Look (`TOOL-10`, `ivs-present`, exit `exit B — the list is closed, nothing was
decided`)
**Range audited:** `9586a66..HEAD` as briefed; the phase's own commits are `07e0b026..beecd856`, and
`9586a66..07e0b026` is phase 22 plus its seven security fix commits (the same scope correction
`23-REVIEW.md` records). Nothing in that range was treated as phase 23's.
**ASVS level:** 1 (`.planning/config.json:50`) · **block-on:** `high` (`.planning/config.json:51`)
**Audited:** on the committed tree at `945e9b91`; every probe that wrote a file wrote it under a
`mktemp -d` scratch directory or the gitignored `build/`/`refs/` probes, and every one was removed. The
tree is clean at the end of this audit (`git status --short` empty, no stashes).

## VERDICT — the phase blocked on `F-01`, and `F-01` is closed

**As audited (this section, and every section but §7, is the audit's own record and is unchanged by the
closure):** one `high` finding, `F-01`, reproduced from the committed tree with the gate green. The
presentation limb decides containment at the *path* and then writes at the *path* again several seconds
later, after the machine run. Replacing the output's physical parent with a symlink into the tree during that window
puts a presented picture and a presented sound of an owner run into `runner/` — a tracked directory —
with exit status 0, `git status` silent, `hygiene --tree` passing and `tools/gate.sh` returning 0. That
is `T-23-04`'s declared outcome (severity `critical`), reached through a vector its mitigation plan does
not name, so `T-23-04` is **OPEN** and `threats_open = 1`.

**As closed (2026-11-28, §7): `F-01` is CLOSED and `threats_open` is 0.** The remediation the audit named
is the one taken: the approved parent directory is held as an `O_DIRECTORY` descriptor across the run and
both outputs are created with `openat(..., O_EXCL|O_NOFOLLOW)` on that descriptor, with an identity
re-check (`fstat` of the descriptor against `stat` of the physical parent) immediately before the create,
so a swapped parent is a named `present-output-tree` refusal rather than a redirect. A committed limb
inside `runner-process.present.neg.present-output-tree` swaps the parent mid-run and requires that no file
appears in the tree and the tool does not report success; it fails on the pre-fix artifact for exactly
that reason (measured, §7). `T-23-11`/`F-02` (`low`) stays open below `block_on`, as recorded.

The audit's remediation list in §3 is kept verbatim, and its items (1) and (4) are what shipped; the
paragraph there that says the limb "can be redirected by a concurrent writer" was the state before this
closure, not after it.

No `critical` finding. `F-02` (low) is a second, independent defect in the refusal line's own integrity;
`F-03` (medium) is the code review's `WR-01`, re-tested and confirmed, carried with its recorded-limit
disposition.

**Fresh baseline (this session, committed tree):** `sh tools/gate.sh` → rc 0,
`gate: PASS steps=38/38 controls=418/418 fault-runs=238 faults=238/238 goldens=29 tracked=3061
binaries-listed=0 rights-pinned=4/4 rights=21 rights-cleared=1 gates=161 lines=438 prefix-files=11
pkg-selftest=22/22 release-selftest=14/14 tests-expected=5126 tests-executed=5120 claims=29
provisional=28 handoffs=9`. Every figure the phase pins is unmoved, and every probe below was run
against the artifact that gate built.

---

## 1. Threat-model verification (`T-23-xx`, one row per declared threat)

`CLOSED` = the stated mitigation is present **and** a committed stand-in fails for its own reason.
`ACCEPTED` = the residual is declared by a committed record and is not described as checked.
`OPEN` = the mitigation is absent or **defeatable with the gate green**, at or above `block_on`.

| Threat | Cat. | Sev. | Disp. | Mitigation as implemented | Tested? | Verdict |
|---|---|---|---|---|---|---|
| **T-23-01** | Tampering | high | mitigate | **Yes.** The page is the oracle and precedes the code: `docs/presenting.md` is added by `a01da9b1`, `tools/present/present.c` by `cc82530e`, and `git merge-base --is-ancestor a01da9b1 cc82530e` is rc 0. The freeze is now a mechanism, not prose (IN-05's fix): the text above `## Amendments` digests to `cba35fb21d7b41c6a97e4638501b4fe12c8d579dd2ef9ce283a888fdba0828e4` over 174 lines, recomputed here with the same `awk` + `cmake -E sha256sum` recipe, and the stand-in (first heading doctored) moves it | digest recomputed byte-for-byte; stand-in fires `surface-freeze` | **CLOSED** |
| **T-23-02** | Info disclosure | medium | mitigate | **Yes.** `docs/presenting.md` joined the naming limb's exact-page set in the same commit as the ledger row (`rights-lib.cmake:423-441`, eleven pages), `tools/present/` is inside the `tools/` code prefix, and both refused spellings read 0 in both places | `presented-art` / `presented-frame`: 0 in `tools/present/*`, 0 in `docs/presenting.md`; `rights-naming-ledger-pages` gained the page as a fourth `EXPECT` line; `text` and `glossary` green in the gate | **CLOSED** |
| **T-23-03** | Spoofing | medium | mitigate | **Yes.** `runner-process.present.surface` extracts the page's `## Refusal tokens` block and the tool's `"present-[a-z-]+"` literals and compares them **in both directions** with `comm`, requires exactly three on each side, and proves both directions live with a doctored page (a planted fourth token, and a deleted token) | extraction re-run here: page `{exists, extension, tree}` = tool `{exists, extension, tree}`, `comm -3` empty; both stand-ins produce their own `surface-guard-dead` reason | **CLOSED** |
| **T-23-04** | Info disclosure | critical | mitigate | **Yes, for the spellings AND across the run (F-01's fix, §7).** The physical parent containment approved is opened once as an `O_DIRECTORY` descriptor before the machine runs and kept; each output is created with `openat(..., O_EXCL\|O_NOFOLLOW)` on that descriptor, and an identity re-check (`fstat` of the descriptor against `stat` of the physical parent) precedes the create, so a parent swapped during the run is refused with the tree token instead of redirecting the write. **Before the fix:** `pr_inside_tree` resolves the physical parent against `realpath(IVS_PRESENT_TREE_ROOT)` and refuses inside-tree-not-`/refs`; `refs` is exactly one directory deep (`strcmp "/refs"` or `"/refs/"` prefix, so `refsx/` is refused); `pr_extension_ok` refuses any name not ending `.ppm`/`.wav`; `lstat` refuses an existing path; `ppm`/`wav` are already `binary-ext.txt` names and already ignored; no committed case reads a pixel, a sample or a digest. **But** the decision and the create are separated by the whole machine run, so the parent can be swapped (**F-01**, reproduced, gate-green), and the boundary is the configure-time tree, so a second checkout is accepted (**F-03**, reproduced, recorded limit) | every spelling in §2(A) refused; `F-03` reproduced with rc 0 into a tracked `runner/`; `F-01` reproduced with rc 0 into `runner/` before the fix, and refused (rc 1, tree token, no file) after it; the committed limb fails on the pre-fix artifact and passes on the fixed one | **CLOSED** — `F-01` closed in §7; `F-03` is the accepted limit below |
| **T-23-05** | Elevation of privilege | critical | mitigate | **Yes.** The link line is `ivs_core ivs_refpcm ivs_warnings ivs_san` — no `ivs_runner_lib`, no `ivs_core_internal`; `runner/frame_export.c` is compiled **in** and its three helpers are local `t` symbols, not imports | `nm -P` + the suite's own `norm()`: `ivs-present` **963** names / **181** `ivs_` / **0** `ivs_runner_`; stand-in `ivs-run` **24**; second negative `ivs_flatwrap` **0**; `nm -u \| grep runner` empty. The id runs inside `ctest` inside `c-tests`, so a future `ivs_runner_lib` on the link line turns it red — no silent re-introduction | **CLOSED** |
| **T-23-06** | Tampering | high | mitigate | **Yes.** `git diff --name-only 9586a66..HEAD -- runner/` prints **0** paths; `runner-process.present.d31-non-regression` re-derives both posture blocks with the pin's own `rec_block` awk and anchors the guard on the *statement*, not the first mention (IN-04's fix) | guard at `runner/exec.c:1541`, `ex_create(&x)` **call site** at `:1542` → 1541 < 1542; the id's three limbs green in the suite | **CLOSED** |
| **T-23-07** | Tampering | high | mitigate | **Yes.** `lstat` refuses an existing path (dangling symlink included) before anything is opened; `fopen(...,"wbx")` closes the race with `EEXIST` mapped to the same token; and `O_EXCL` also refuses a symlink **planted at the output path** during the run | existing `.ppm`: rc 1 `present-output-exists`, `cmp -s` byte-identical; dangling symlink: rc 1, target not created; FIFO at the target: rc 1, no hang; symlink planted at the output during a 2596-frame run: rc 1, `present-output-exists`, target not created | **CLOSED** |
| **T-23-08** | DoS (runaway run, partial output) | medium | mitigate | **Yes.** `PR_FRAMES_MAX 3600` in the parser *and* in `pr_capture`; the projected sound is converted to bytes (`44 + 2 × bound`) and refused **before the machine runs**; the measured picture and sound are checked again before the first `fopen`; both caps are `>` comparisons with no truncation path; a partial file is removed only on a matching `(st_dev, st_ino)` read from this invocation's own descriptor (WR-02's fix) | `--frames 0/3601/2^64/+5` → rc 2; `2596` → rc 0 (45,806 + 4,158,998 bytes); `2597` → rc 2 `4195706 bytes`; `3600` → rc 2 `5816132`; a 1 TiB **sparse** image refused in **62 ms**; a FIFO and `/dev/zero` refused as non-regular in 62 ms; 0xFF and random images refused by the loader in 63 ms; a failed second create removed the first file | **CLOSED** |
| **T-23-09** | Info disclosure | high | mitigate | **Yes.** `3726e9e7` carries `data/rights/presented-owner-art.json`, its `rights.ids` line, its `docs/RIGHTS.md` row, the widened naming scope and both new controls **in one commit**, and it is an ancestor of the first source (`cc82530e`) | `git merge-base --is-ancestor 3726e9e7 cc82530e` rc 0; `git show --stat 3726e9e7` lists all four rights paths; `rights-pinned=4/4`, `rights=21`, `rights-cleared=1` on the gate line | **CLOSED** |
| **T-23-10** | Repudiation | high | mitigate | **Yes.** The registry rows, the recomputed count, the `TOOL-10` flip, both toy requirement records and the ten overlay registries are one commit, and every count is recomputed per tree with `awk` | `gates=161 lines=438` at `HEAD`; `controls=418/418`; `_good/important-gates` and the ten overlays green | **CLOSED** |
| **T-23-SC** | Tampering (supply chain) | high | mitigate | **Yes.** The phase's only build-surface change is one `add_subdirectory(tools/present)` in the root `CMakeLists.txt`; no package manager, no `find_package`, no new dependency, no new external library. The `tools/pcm` diff is comment-only (the refpcm library already existed and was already linked by the runner and the host) | `git diff --stat 07e0b026..HEAD -- CMakeLists.txt CMakePresets.json cmake/ .github/ pkg/ core/ host/ runner/` → `CMakeLists.txt \| 3 +++` only; `git diff 07e0b026..HEAD -- tools/pcm/` → two comment blocks | **CLOSED** |
| **T-23-11** | Repudiation | low | mitigate | **No.** The page freezes "Exactly one stderr line of the shape `ivs-present: <token>: <detail>`", and every detail interpolates the operator's path with a bare `%s`. A path containing `\n` therefore prints two lines, the second a forgery that can carry a **different** token (**F-02**). No committed limb uses a path with a control byte, so nothing catches it | reproduced: 2 stderr lines, tokens `present-output-exists` **and** `present-output-tree` from one invocation | **OPEN** (non-blocking, below `block_on`) — **F-02** |

**Counts:** 12 threats — **11 CLOSED**, **0 OPEN at `block_on`**, **1 OPEN below the threshold**
(`T-23-11`, `low`, `F-02`), **0 ACCEPTED**. `threats_open = 0`; `threats_open_non_blocking = 1`.

`F-03` is not a separate threat: it is `T-23-04`'s other defeat, carried with an `accept` disposition
because the code review recorded it as a stated limit and the tool's own header and
`tools/present/CMakeLists.txt` state it. It is re-tested, not re-reported.

---

## 2. The attack battery (each row is a command that ran against `build/dev/tools/present/ivs-present`)

Every invocation below passes `env "CI=" "GITHUB_ACTIONS="` (the empty variable is unset, per the page) and
uses zero-filled 8192/2048-byte images the audit made at test time. `$ROOT` is
the repository root (`$PWD`); `$T` is a `mktemp -d` scratch directory.

### A. Containment bypass (brief item 1)

| # | Spelling | rc | Verdict |
|---|---|---|---|
| 1 | `$ROOT/build/p.ppm` | 1 | `present-output-tree` — literal, refused |
| 2 | `$ROOT/tools/../build/p.ppm` | 1 | `present-output-tree` — `..` chain, refused |
| 3 | `$ROOT/refs/../runner/p.ppm` | 1 | `present-output-tree` — `..` out of `refs/`, refused |
| 4 | `$T/linkdir/inside/p.ppm` where `inside → $ROOT/build` | 1 | `present-output-tree` — a symlinked parent into the tree is resolved and refused |
| 5 | `$T/rootlink/p.ppm` where `rootlink → $ROOT` | 1 | `present-output-tree` — a symlink **to the tree root** is refused |
| 6 | `$ROOT/build/nodir/p.ppm` | 1 | `present-output-tree` — a non-existent parent is a refusal, not a blind write (CR-01's fix holds) |
| 7 | `$ROOT/build/p.ppm/` (trailing slash) | 1 | `present-output-tree` — unresolvable parent, refused |
| 8 | `$ROOT` (the root itself) | 1 | `present-output-extension` — the parent is outside the tree by definition, so the extension rule fires; nothing written |
| 9 | `$ROOT.ppm` (parent `$(dirname "$ROOT")`) | **0** | **accepted, and correct**: the parent is physically outside the work tree, so the page accepts it; the file is not in any tracked path. Removed after the probe |
| 10 | `$ROOT/refsx/p.ppm` (prefix lookalike, dir present) | 1 | `present-output-tree` — the `refs` exception is `strcmp "/refs"` or the `"/refs/"` prefix, so `refsx` is not `refs` |
| 11 | `$ROOT/refs.ppm` (a sibling named `refs.ppm`) | 1 | `present-output-tree` — refused; not confused with `refs/` |
| 12 | a hard link at the target | — | not a vector: a hard link makes the path *exist*, so `lstat` refuses it as `present-output-exists`; directories cannot be hard-linked, so a parent cannot be one |
| 13 | `refs/p.ppm` from `cwd=$ROOT` | 0 | accepted (`$ROOT/refs/`, ignored) |
| 14 | `./refs/p.ppm` and `refs/p.ppm` from `cwd=$ROOT` | 0 / 0 | accepted — the three spellings the page names all reach one answer |
| 15 | `refs/p.ppm` from `cwd=$ROOT/tools` (no `tools/refs`) | 1 | `present-output-tree` — fails closed on an unresolvable parent rather than writing |
| 16 | `refs/p.ppm` from `cwd=$T/cwd` where `$T/cwd/refs` exists | 0 | accepted into the scratch `refs/` — physically outside the tree, which the page allows |
| 17 | `$ROOT/refs/sub/p.ppm` (nested under `refs/`) | 1 | `present-output-tree` — fails closed because `refs/sub` does not exist; with it created the `"/refs/"` prefix accepts it |
| 18 | **parent swapped between the check and the create (TOCTOU)** | **1** | **Refused — `F-01`, fixed.** Before the fix: rc 0 and the two files inside `runner/` (§3). After it: `present-output-tree: the output directory of … changed during the run`, one stderr line, nothing on stdout, no file in the tree. See §7 |

### B. Arbitrary file write / clobber (brief item 2)

| Probe | Result |
|---|---|
| An existing `.ppm` outside the tree | rc 1 `present-output-exists`; `cmp -s` against a `.ref` copy → **byte-identical**, and no audio file created |
| A **dangling symlink** at the output | rc 1 `present-output-exists`; the link is left alone and its target is **not** created |
| A **FIFO** at the output | rc 1 `present-output-exists` in 60 ms — `lstat` sees it, so nothing ever opens it and the tool cannot hang |
| A **symlink planted at the output** during a 2596-frame run | rc 1 `present-output-exists`, target not created — `O_EXCL` does not follow a symlink at the final component. Only the *parent* is racy |
| The second create fails (a 304-byte base name, `ENAMETOOLONG`) after the first succeeded | rc 2, and the first file is **removed** — `pr_remove_identity` matched `(st_dev, st_ino)` from the tool's own descriptor. (`F-01`'s fix moved the parent-not-a-directory failure to the pre-check, which now opens and holds the approved directory, so the committed removal limb drives the same shape with a name the pre-check cannot see.) |
| `--frame-out` and `--audio-out` naming the same string | rc 2 usage error, before anything is created |
| `--frame-out /tmp/a.ppm --audio-out /tmp/./a.ppm` | the second create gets `EEXIST` → rc 1, and the first file is removed; no clobber |
| An existing path reached through a symlink | `lstat` reports the link, so it is an exists refusal; the target is never opened |

### C. Rights leakage (brief item 3)

| Probe | Result |
|---|---|
| Tracked `.ppm` / `.wav` / `.vraw` / `.ivst` / `.bin` / `.rom` | `git ls-files \| grep -E '\.(ppm\|wav\|vraw\|ivst\|png\|jpg\|bin\|rom)$'` → **0**; `binaries-listed=0` on the gate line |
| A committed case that reads a pixel, a sample or a digest | none: `grep -rn '\.ppm\|\.wav' tools/check/` returns one *comment* in `kinds/claim.cmake:129` and nothing else; the suite's four permitted readings are `P6`, the exact 45,806-byte bound, `RIFF` with its rate and declared length, and non-emptiness — verified by measurement (`P6 159 96 255`, `RIFF` channels 1 rate 48000 bits 16, `44 + 2n == 16,064`) |
| A golden, fixture or claim naming a presented file | none: `grep -rn 'present-probe\|\.ppm\|\.wav' data/expected/` returns only pre-existing runner WAV ids |
| A CI artifact | `.github/workflows/` contains **no** `upload-artifact` at all |
| An installed file | no `install(TARGETS …)` in `tools/present/CMakeLists.txt`; `data/expected/pkg-install-files.ids` recomputes to **11**; `pkg-selftest=22/22` includes `present-absent`, which plants `prefix/bin/ivs-present` and requires `pkg-inventory-extra: bin/ivs-present` |
| A release-archive member | `release-selftest=14/14` includes `present-unlisted-member`, which plants an extensionless `bin/ivs-present` and requires `release-assets-extra-member: bin/ivs-present`; `archive=members` on the gate line |
| `refs/` and the ignore set | `.gitignore` line 2 is `/refs/` (root-anchored) and lines 18/20 are `*.wav`/`*.ppm`, so an accepted `refs/` write cannot be staged by `git add -A`. **This is also why `F-01`'s planted bytes are invisible to `git status` and to `hygiene --tree`** — see §3 |

### D. The refusal surface as a bypass (brief item 4)

- `pr_check_output` is called for **both** outputs before **either** is created, so a refusal of the
  second leaves no first file (measured: `--frame-out $T/p1.ppm --audio-out $ROOT/build/p1.wav` → rc 1
  `present-output-tree`, `$T/p1.ppm` absent).
- There is **no** invocation that reaches `fopen` without passing containment, extension and existence:
  the only two `fopen(..., "wbx")` calls sit after both `pr_check_output` calls and after `pr_capture` and
  both measured cap checks, and the only path that skips them is an early `return` that creates nothing.
- The **CI refusal is the first statement in `main`**, before any other `getenv` and before `argv` is
  read. Measured: `CI=1 … --frame-out $ROOT/build/z.ppm` → rc 2 with the CI line and no file;
  `CI=1 --help` → rc 2 (the page's "before anything else" wins over `--help`'s exit 0, which is what the
  order sentence requires); `CI=1 --nonsense` → rc 2 with the CI line, not a usage error.
- `CI=` (empty) is treated as unset, which is what lets the committed cases run at all; `CI=true` (what
  GitHub Actions exports) refuses.
- The three tokens are printed as the **first text on their line** and nothing else is printed on stdout;
  `--help` prints no token. The one hole in this contract is `F-02` (a control byte in the path).

### E. Link closure (brief item 5)

`nm -P` piped through the suite's own `norm()` (BSD-underscore stripped, `@` suffix stripped, address and
type columns dropped):

| Artifact | names | `ivs_` | `ivs_runner_` |
|---|---|---|---|
| `build/dev/tools/present/ivs-present` | 963 | 181 | **0** |
| `build/dev/runner/ivs-run` (stand-in that must fire) | 2755 | 298 | **24** |
| `build/dev/tools/flatwrap/ivs_flatwrap` (second negative) | 187 | 7 | **0** |
| `build/dev/tools/inspect/ivs-inspect` (for contrast — phase 18 links the runner) | 3286 | 289 | 24 |

`nm -u ivs-present | grep runner` is empty, and the three `ivs_frameppm_*` helpers are local `t` symbols,
i.e. `runner/frame_export.c` is compiled in, not linked from the runner library. **A future link line
cannot re-introduce one silently**: the id asserts zero on the built artifact and ≥ 1 on `ivs-run`, so
adding `ivs_runner_lib` produces 24 and a red `link-closure`, and the id runs inside `ctest` inside the
`c-tests` step.

### F. Resource exhaustion (brief item 6)

| Probe | Result |
|---|---|
| `--frames 0`, `3601`, `99999999999999999999`, `+5` | rc 2, the bound printed **from** `PR_FRAMES_MAX` (IN-02's fix) |
| `--frames 2596` / `2597` / `3600` | rc 0 (3.43 s) / rc 2 `4195706` / rc 2 `5816132` — the byte cap binds first, exactly as `present.h`'s derivation says, and the boundary is committed |
| A 1 TiB **sparse** EXEC | refused `larger than 8192 bytes` in **62 ms** — `pr_read_regular` reads at most `cap + 1` bytes and never trusts `st_size` |
| A FIFO, or `/dev/zero`, as `--exec` | refused `is not a regular file` in 62 ms — `open(O_NONBLOCK)` + `S_ISREG`, so a refusal that never returns cannot happen |
| 8193-byte EXEC, 2049-byte GROM, 0-byte EXEC, 0xFF images, random 131,256-byte cart | all rc 2 from the bound or the loader in ≤ 63 ms, **before** the machine runs |
| A legal run of 2596 frames | 3.43 s wall, 45,806 + 4,158,998 bytes; `pcm_cap = bound + frames + 2` frames, ≤ ~4.2 MiB of heap |
| The slot-layout guard (IN-06's fix) | present and overflow-safe (`video_slot_bytes ≥ 32 + w×h`, widened to `uint64_t` first), plus `video_slot_bytes ≤ PR_SLOT_MAX`; the profile publishes 32 + 159×96 = 15,296 = `video_slot_bytes` |
| The measured caps | present, but for the one registered profile the picture's cap can never fire (geometry-fixed 45,806 bytes) and the sound's is dominated by the pre-flight bound except at the accumulation boundary. Both are defence in depth, not dead code — see §5 |

### G. Supply chain (brief item 7)

The phase adds **no dependency**. The only build-surface line is
`add_subdirectory(tools/present)` in the root `CMakeLists.txt`; `tools/present/CMakeLists.txt` links
`ivs_core` and `ivs_refpcm`, both already in-tree and already linked by `ivs-run`/`libivs_retro`;
`tools/pcm`'s diff is comment-only. No package manager runs, no `find_package` is added, no
`CMakePresets.json` entry moves, no `.github/workflows/` file moves. Recorded, and it is `T-23-SC`.

---

## 3. Findings, ordered by severity

### HIGH

**F-01 — The output's containment is decided at the path and used at the path again seconds later, so a
parent directory swapped during the run redirects a presented picture and sound into a tracked directory
with the gate green.**

*Threat:* `T-23-04` (`critical`) · *Severity:* **high** · *Files:*
`tools/present/present.c:150-205` (`pr_inside_tree`, `pr_check_output`), `:341-347` (both outputs
decided), `:404` and `:428` (`fopen(..., "wbx")`), `tools/present/present_run.c` (the run in between).

**Issue.** `pr_check_output` resolves the output's **physical parent** with `realpath()` and decides
containment. `main` then runs the machine — 2596 legal frame events take **3.43 s** — and only afterwards
calls `fopen(frame_out, "wbx")` on the **original, unresolved path string**. Nothing re-resolves the
parent and nothing holds it. The window between the decision and the write is the entire run, so a
concurrent writer that replaces the (outside-the-tree) parent with a symlink to a tracked directory wins
the race trivially. `O_EXCL` protects the final component (measured: a symlink planted at the output path
is refused); it says nothing about the directories above it.

**Reproduction (committed tree at `945e9b91`; the two files were removed after the probe):**

```
$ ROOT=$PWD; B=build/dev/tools/present/ivs-present; T=$(mktemp -d)
$ dd if=/dev/zero of=$T/e.bin bs=8192 count=1; dd if=/dev/zero of=$T/g.bin bs=2048 count=1
$ mkdir -p $T/race
$ env "CI=" "GITHUB_ACTIONS=" $B --exec $T/e.bin --grom $T/g.bin --frames 2596 \
    --frame-out $T/race/p.ppm --audio-out $T/race/p.wav &
$ sleep 0.4; rm -rf $T/race && ln -s $ROOT/runner $T/race     # the swap, during the run
$ wait
rc=0
$ ls -l $ROOT/runner/p.ppm $ROOT/runner/p.wav
-rw-r--r--  1 jon  staff    45806 runner/p.ppm
-rw-r--r--  1 jon  staff  4158998 runner/p.wav
```

The result is owner-derived bytes — a presented picture and a presented sound of an owner run — physically
inside `runner/`, which is a tracked directory. And **nothing in the project sees them**:

```
$ git status --short                      # nothing: *.ppm and *.wav are gitignored
$ sh tools/hygiene.sh --tree
-- hygiene pass mode=tree hygiene-files=3061      # the same count as without them
$ sh tools/gate.sh
gate: PASS steps=38/38 … binaries-listed=0 …      # rc 0
```

`hygiene --tree` scans "every tracked or untracked-not-ignored file" (`tools/hygiene.sh:6`), and
`binaries-listed` reads `git ls-files`, so an ignored presented file inside the tree is invisible to both
by construction. Only an explicit `git add -f` could commit it — which is why this is `high` and not
`critical`: the bytes cannot reach a commit, an archive member, a package or a claim without a further,
deliberate act. It is `high` because the phase's central guarantee — the D-31 exception, "a derived file
of owner content may exist only outside every tracked path" — is defeated with the gate green, and because
the actor needs write access only to the *output's parent directory*, not to the repository. That is the
boundary the limb exists to hold.

**Remediation (concrete):**

1. Resolve the parent **once** into a descriptor and keep it across the run:
   `int pfd = open(parent, O_RDONLY | O_DIRECTORY | O_NOFOLLOW);` then `fstat(pfd)` and compare
   `(st_dev, st_ino)` with `stat(realpath(parent))` — that is the containment decision, made against the
   object rather than the string. At write time use
   `int fd = openat(pfd, base, O_WRONLY | O_CREAT | O_EXCL | O_NOFOLLOW, 0666);` and `fdopen(fd, "wb")`.
   A swap of the path component after the open cannot redirect `openat`, because the descriptor pins the
   directory. `O_NOFOLLOW` on the final component makes T-23-07's already-correct behaviour explicit.
2. Cheap partial mitigation, if the descriptor change is too large for this phase: re-run
   `pr_check_output` immediately before each `fopen`. That narrows the window from seconds to
   microseconds but does **not** close it; it is not a substitute for (1).
3. Belt and braces: after the create, re-derive the created file's physical path
   (`fcntl(F_GETPATH)` on Darwin, `readlink("/dev/fd/N")` on Linux) and `unlink` + refuse with
   `present-output-tree` when its parent is not the resolved one. This also covers a filesystem where
   `O_DIRECTORY` cannot be held.
4. Add a committed limb to `runner-process.present.neg.present-output-tree`: a stand-in that swaps the
   parent during a `--frames 2596` run and asserts either the tree token or that `runner/` holds no new
   file. The suite's EXIT trap must name the probe path, as it already does for the four current probes.

**Disposition: CLOSED — 2026-11-28.** Remediation (1) and (4) were taken, in that order and as one act:
`tools/present/present.c` now opens the approved parent once as an `O_DIRECTORY` descriptor and creates
each output with `openat(..., O_EXCL|O_NOFOLLOW)`, with an identity re-check before the create; and the
committed limb in `runner-process.present.neg.present-output-tree` swaps the parent mid-run and requires
both that no file appears in the tree and that the tool does not report success. Remediation (2) is
subsumed (the re-check is now exact rather than a narrowed window) and (3) is unnecessary on a POSIX
filesystem, because the descriptor itself is the identity. The mechanism, the limb's measured failure on
the pre-fix artifact, the audit's reproduction re-run against the fixed one and the one recorded deviation
from the frozen page are in **§7**.

### MEDIUM (carried — `WR-01`, re-tested, accepted as a recorded limit)

**F-03 — The containment root is a configure-time literal, so any other checkout of this repository is
"outside the work tree" and accepted.**

*Threat:* `T-23-04` · *Severity:* **medium** · *Files:* `tools/present/CMakeLists.txt:40`
(`IVS_PRESENT_TREE_ROOT="${PROJECT_SOURCE_DIR}"`), `tools/present/present.c:150-205`, and the stated-limit
paragraph in `present.c`'s header.

**Re-tested at `945e9b91`** (the review's disposition is `fixed — recorded limit`; this is a confirmation,
not a new report):

```
$ git archive HEAD | tar -x -C /tmp/ivs2
$ env "CI=" "GITHUB_ACTIONS=" build/dev/tools/present/ivs-present --exec $T/e.bin --grom $T/g.bin \
    --frames 2 --frame-out /tmp/ivs2/runner/leak.ppm --audio-out /tmp/ivs2/runner/leak.wav
rc=0
-rw-r--r--  1 jon  wheel    45806 /tmp/ivs2/runner/leak.ppm
-rw-r--r--  1 jon  wheel     3248 /tmp/ivs2/runner/leak.wav
```

**Disposition: `accept`, with the reversal condition named.** The limit is stated in `present.c`'s header
and beside the define in `tools/present/CMakeLists.txt`, and the code review graded it `medium` and closed
it as a stated limit rather than a mechanism. The audit agrees with that grading and disagrees with one
thing: the frozen page's `:90-95` still reads as a property of the invocation ("the work tree") when the
implemented rule is a property of the build. A future reader of the page alone will overstate the
guarantee. **Recommended (not blocking):** append an `## Amendments` note recording that "the work tree"
means the tree the binary was configured against, and re-open the mechanism question if the limb is ever
run from a PATH in a second checkout. The audit does not require a page edit for this phase to ship; it
requires that the limit not be described as a closure.

### LOW

**F-02 — A control byte in an operator path breaks the refusal line's own contract: one invocation can
print two stderr lines carrying two different tokens.**

*Threat:* `T-23-11` · *Severity:* **low** · *Files:* `tools/present/present.c:120-127` (`pr_refuse`,
`pr_error`), and every `snprintf` that interpolates a path into `detail` (`:186-203`, `:225-227`,
`:240-243`, `:352-362`).

**Issue.** `docs/presenting.md:62` freezes "Exactly one stderr line of the shape
`ivs-present: <token>: <detail>`". The detail interpolates the operator's path with a bare `%s`, so a
filename containing `\n` (legal on every POSIX filesystem) produces a second line, and that line can be
crafted to carry a **different** refusal token. The suite's `pr_quiet` helper asserts
`grep -c .` = 1, so the contract is machine-checked — but no committed limb ever passes a path with a
control byte, so the check cannot fire.

**Reproduction (committed tree):**

```
$ P="$T/x
ivs-present: present-output-tree: forged detail line.ppm"
$ printf 'A' > "$P"
$ env "CI=" "GITHUB_ACTIONS=" $B --exec $T/e.bin --grom $T/g.bin --frames 2 \
    --frame-out "$P" --audio-out $T/ok.wav
rc=1
$ cat the stderr
ivs-present: present-output-exists: the output /tmp/ivs-sec.XXXX/x
ivs-present: present-output-tree: forged detail line.ppm already exists
$ wc -l → 2 ;  tokens → present-output-exists present-output-tree
```

**Impact.** An operator script or a CI log parser that takes "the token on stderr" can read the forged
one; the honest first line is the correct refusal. This is a repudiation/log-integrity defect in a
contract the phase itself froze, not a containment or memory-safety defect. Nothing an attacker gains
here changes what the tool writes.

**Remediation:** add a bounded `pr_quote(char *dst, size_t cap, const char *src)` that copies the path
escaping every byte `< 0x20`, `0x7f` and `\` as `\xNN` (or as `?`), and route every path-bearing
`snprintf` through it. Then the page's "exactly one stderr line" holds for every input, and the token is
always the true one. Add one limb to `runner-process.present.surface`: a path with a newline in it,
asserting `grep -c .` = 1 and exactly one token on stderr.

---

## 4. What was checked and found sound

- **The three declared spellings, each beside its positive.** `$ROOT/build/…`, `$ROOT/tools/../build/…`
  and an out-of-tree symlink whose target is `$ROOT/build` are all refused with the tree token, and
  `$ROOT/refs/…`, `./refs/…` and `refs/…` are all accepted with a `P6` 45,806-byte picture and a `RIFF`
  48 kHz/16-bit/1-channel sound. A limb that refused everything fails the positive; a limb that accepted
  everything fails the refusal. Both directions are live.
- **CR-01's fix.** An unresolvable parent is now exit **1** with `present-output-tree`, not exit 2 with no
  token: `--frame-out $ROOT/build/nodir/p.ppm` → `present-output-tree: cannot resolve the output
  directory …`. The three `-1` returns from `pr_inside_tree` (root, parent, over-long path) all map to the
  same token, which is where `docs/presenting.md:94` puts them.
- **CR-02's fix.** The slot header is read (`be64` index at 8, `be32` width at 16, height at 20) and
  cross-checked against `frames_delivered` and `ivs_info`'s geometry, so the page's "the header's index
  field is the cross-check" is a mechanism. Only four header fields are read; no plane meaning is parsed.
- **WR-02's fix.** Both `struct stat` values are zeroed at declaration and `ff_created`/`af_created` are
  set only after their own `fstat` succeeds, so `pr_remove_identity` is reached only with an identity
  observed on this invocation's own descriptor. A failed `fstat` now removes nothing.
- **IN-06's fix.** The slot-layout guard is present and overflow-safe, beside the `PR_SLOT_MAX` ceiling.
- **The freeze pin.** `cba35fb2…` over 174 lines recomputes byte-for-byte; an appended `## Amendments`
  note would not move it and an edit above the line would.
- **The token comparison.** Page block and tool literals are identical sets of three, both directions,
  with two live stand-ins.
- **The rights ordering.** The row, its inventory line, its `docs/RIGHTS.md` row, the widened naming scope
  and both new controls are one commit (`3726e9e7`), an ancestor of the first source (`cc82530e`).
  `rights-pinned=4/4`, `rights=21`, `rights-cleared=1`.
- **Build-only.** No install rule; `prefix-files=11`; `present-absent` and `present-unlisted-member` both
  plant the binary and both are refused by name.
- **The runner is untouched.** `git diff --name-only 9586a66..HEAD -- runner/` prints nothing, the guard
  at `runner/exec.c:1541` still precedes the `ex_create(&x)` call site at `:1542`, and the five committed
  D-31 ids are in the suite's inventory.
- **The gate.** `sh tools/gate.sh` → rc 0 at `HEAD`, with every pinned figure unmoved. The suite's
  `present` ids run the real binary; `runner-process executed=170 skipped=3 failed=0`.

---

## 5. Residual risk and recorded limits

1. **The containment boundary is the build, not the invocation (`F-03`, accepted).** A second checkout, a
   `git worktree` or a `git archive` copy is accepted. Reversal condition: the limb is ever run from a
   PATH in a second checkout, or an operator asks for a guarantee that survives a copy. The fix is a
   run-time root (from the executable's own location, or a required `IVS_PRESENT_TREE_ROOT`) and it is not
   free — a binary copied out of its tree has no tree to resolve.
2. **The CI refusal is by variable name.** `CI` or `GITHUB_ACTIONS`, non-empty. A CI system that exports
   neither gets no refusal. This mirrors `tools/disc-sweep.sh:46` and is the page's frozen rule; the
   residual is that "owner images never run in CI" is a convention held by the variable names, not by
   anything the tool can observe. Stated, not claimed checked.
3. **`--frame-out` accepts `.wav` and `--audio-out` accepts `.ppm`.** The page's token block is generic
   ("a name that does not end in `.ppm` or `.wav`"), so the tool is not stricter than its oracle. A
   stricter pairing is a page amendment, not a code fix. Recorded by the code review as stated limit 5 and
   confirmed here.
4. **The measured byte caps are defence in depth.** The picture's 4 MiB cap cannot fire for the one
   registered profile (the picture is 45,806 bytes for every legal frame count), and the sound's measured
   cap is dominated by the pre-flight bound except where the per-call accumulation overshoots it
   (`pcm_cap = bound + frames + 2`). Both are correct and both are required by the page; neither is a live
   guard at the registered profile, so neither should be counted as evidence that the cap works. The
   pre-flight projection is the guard that binds, and the committed 2596/2597 pair is what proves it.
5. **The removal's negative half is not interposable without a race.** "A file replaced between the create
   and the removal must not be unlinked" is argued from the `(st_dev, st_ino)` comparison, not
   demonstrated; the positive half (a real removal) was observed. Recorded as stated limit 4 by the code
   review.
6. **`refs/../runner/x.ppm` is refused but no committed id asserts that spelling.** Reproduced refused
   here; the tree id's four limbs are `$root/build`, `$root/tools/../build`, the in-tree symlink and the
   unresolvable parent. A coverage gap, not a defect — worth one more limb.
7. **The palette label "travels with the picture" in prose only.** `docs/presenting.md` says the label
   travels with the picture; a binary `P6` produced by `ivs_frameppm_convert` carries no comment field, and
   the page's own exact-byte-length requirement forbids one. The label is in `present.c`, `present.h` and
   `present_run.c`'s headers, which is what "travels with" can mean here. Recorded so the ambiguity is not
   later read as a missing guard.
8. **A containment defeat is invisible to every scan by construction — which is why the guard is a limb,
   not a scan.** `*.ppm`/`*.wav` are globally gitignored, `binaries-listed` reads `git ls-files`, and
   `hygiene --tree` reads the tracked + untracked-not-ignored set, so a presented file that lands in a
   tracked directory is a *manual* discovery. This is the right default (a presented file must never be
   stageable) and it is why `F-01`'s remediation was a committed limb that swaps the parent mid-run and
   asserts the tree holds no file: the guard is the discovery mechanism, and it is now live in both
   directions (§7).

## 6. Unregistered flags

Both summaries declare "None" (`23-01-SUMMARY.md:209-212`, `23-02-SUMMARY.md:445-451`). The audit
disagrees in two respects and records them here rather than as new blockers:

1. **The output's parent directory is an attack surface no threat row names.** `T-23-04`'s mitigation plan
   enumerates three *spellings* of the path; none of them is "the parent changes after it was resolved".
   The vector was real and was reproduced (`F-01`), and it maps to `T-23-04` rather than to a new threat,
   so it is not counted as an unregistered flag — but "None beyond the plan's own register" is thinner than
   the surface, exactly as phase 21's audit found of its own "None new" line. Closed by the held-directory
   create (§7); the register still does not name the surface, which is the part worth carrying forward.
2. **The refusal line's integrity is a new surface with no threat row.** The page freezes one stderr line
   and the tool interpolates raw operator bytes into it. This has no mapping in either plan's register, so
   the audit creates **`T-23-11`** for it (`F-02`, low). It is the only threat id this audit adds.

No other new surface was found: the limb opens no socket, no device, no window and no temp file; it takes
no scenario grammar and no directory option; it reads only three bounded regular files; and it adds no
dependency, no install rule and no archive member.

---

## 7. Closed on 2026-11-28 — `F-01` (`T-23-04`)

Closed in the **main checkout** (`workflow.use_worktrees` is `false`), one commit for the mechanism and its
committed limb and one for this record. The frontmatter above was updated in the record's commit so it does
not read as if the high is still open: `threats_closed` 10 → 11, `threats_open` 1 → 0, `findings_closed`
and `findings_open` added beside the audit's own `findings` counts, which are left as the audit found them.

**Commit:** `31e97eea`.

### The mechanism

The property asked for is that **the directory the output is created in is the directory containment
approved, and that identity is held across the run rather than re-resolved.** `tools/present/present.c`
now does exactly that, in three parts:

1. **The decision is made against the object.** `pr_inside_tree` resolves the physical parent as before
   (the frozen page's three spellings keep one answer) and hands the resolved spelling back;
   `pr_check_output` opens that spelling **once**, before the machine runs, as
   `open(..., O_RDONLY | O_DIRECTORY | O_CLOEXEC)`, and keeps the descriptor in a `pr_out_target`. The two
   descriptors live in `main` across `pr_capture` and are closed only in `cleanup`.
2. **The write uses the held descriptor.** `pr_create_at` creates the file with
   `openat(dir_fd, base, O_WRONLY | O_CREAT | O_EXCL | O_NOFOLLOW | O_CLOEXEC, 0666)` and `fdopen`s it.
   A concurrent writer that replaces the path component during the run cannot redirect the create: the
   descriptor pins the directory inode, not its name. `O_NOFOLLOW` keeps T-23-07's final-component answer
   explicit (`EEXIST` and `ELOOP` both map to the exists token).
3. **The identity is re-checked before the create.** `fstat` of the held descriptor is compared with
   `stat(realpath(parent))` — `(st_dev, st_ino)` — so a parent that was replaced during the run is refused
   with `present-output-tree` and one stderr line instead of being reported as a success in a directory the
   operator will never look in. This is what makes the swap a *named refusal* rather than a silently
   misplaced file, and it is what the committed limb asserts.

**The refusal surface did not widen.** A swapped parent prints
`ivs-present: present-output-tree: the output directory of <path> changed during the run`, exit 1, one
stderr line, nothing on stdout, no file — the tree token, not a fourth one. A parent that cannot be
resolved keeps CR-01's answer (`cannot resolve the output directory …`, same token), and a parent that
cannot be **opened** as a directory is refused with the same token, because an output whose parent cannot
be pinned is an output whose containment cannot be held. `pr_open_output` replaces the two `fopen(…, "wbx")`
calls and keeps WR-02's property: the identity is read from this invocation's own descriptor and `created`
is set only after that `fstat` succeeds, so the removal still touches only a file this run made — including
the one whose `fdopen` failed, which would otherwise be left empty.

### The committed limb

Inside the existing `runner-process.present.neg.present-output-tree` id — no seventh process id, so the
phase's cost line is unmoved. Limb **(b3)**: it creates the approved directory, starts a `--frames 2596`
run, replaces the parent with a symlink to the tracked `runner/` **0.4 s into the 3.43 s run**, and requires
(a) exit 1, (b) exactly one stderr line carrying `ivs-present: present-output-tree: `, (c) nothing on
stdout, and (d) that `runner/` holds neither `present-probe.ppm` nor `present-probe.wav`. It also requires
that the swap actually took place (`[ -L ]`), so a dead swapper reports its own reason instead of passing
vacuously. The suite's EXIT trap now names the two `runner/` probe paths beside the four existing ones.

**What is and is not raced, stated in the case comment:** the *instant* the swap lands is raced (0.4 s into
a run measured at 3.43 s, an 8.5x margin), and the assertions are timing-independent in both directions — a
swap before the pre-check is refused by the containment check (the parent is then a symlink into the tree),
a swap after it is refused by the identity re-check, and neither leaves a file. The microseconds between
the re-check and the `openat` are **not** raced; the descriptor is what makes that window harmless, and no
committed case can pin a window that narrow. A run that finished before the swap would exit 0 and fail
assertion (a), so the limb can report a false pass only as a failure.

**The limb fails for its own reason on the pre-fix artifact** (measured: the committed `present.c` at
`945e9b91` rebuilt into the same path, the whole suite re-run):

```
not ok 163 runner-process.present.neg.present-output-tree
# output-tree: the mid-run parent swap exited 0, expected 1 (a run that reports success has written into a directory nobody approved):
# output-tree: the mid-run parent swap did not refuse with the tree token:
# output-tree: the mid-run parent swap put a presented file inside runner/, which is a tracked path
```

With the fix the same id is green, and the whole suite is `runner-process executed=170 skipped=3 failed=0`.

### The audit's reproduction, re-run against the fixed artifact

Same commands as §3, same zero-filled images, `$T` a `mktemp -d` scratch directory:

**Before** (the committed artifact at `945e9b91`, re-run in this session):

```
$ env "CI=" "GITHUB_ACTIONS=" $B --exec $T/e.bin --grom $T/g.bin --frames 2596 \
    --frame-out $T/race/p.ppm --audio-out $T/race/p.wav &
$ sleep 0.4; rm -rf $T/race && ln -s $ROOT/runner $T/race
rc=0            (stdout empty, stderr empty)
-rw-r--r--  1 jon  staff    45806 runner/p.ppm
-rw-r--r--  1 jon  staff  4158998 runner/p.wav
$ git status --short        # silent: *.ppm and *.wav are gitignored
```

**After** (the same artifact rebuilt from the fixed `present.c`):

```
rc=1
$ cat the stderr
ivs-present: present-output-tree: the output directory of $T/race/p.ppm changed during the run
$ ls runner/p.ppm runner/p.wav
ls: runner/p.ppm: No such file or directory
ls: runner/p.wav: No such file or directory
$ ls -ld $T/race
lrwxr-xr-x  …  $T/race -> <the repository>/runner      # the swap happened; the create did not follow it
```

Nothing was created anywhere: the identity re-check fires before the create, so there is no file to remove
and no file in the tree. The T-23-07 probes were re-run beside it and still answer as recorded — a symlink
planted **at** the output during a 2596-frame run → rc 1 `present-output-exists`, target not created; an
existing path → rc 1, byte-identical; `refs/` → rc 0 with a 45,806-byte `P6` picture and a `RIFF` 48 kHz
sound; the three in-tree spellings and the unresolvable parent → rc 1 with the tree token; an
**out-of-tree symlinked parent** → rc 0 (the fix did not narrow what the page accepts).

### Verification, and where it ran

All of it in the **main checkout** (`workflow.use_worktrees` is `false`), on the tree this record is
committed with — so every number below is reproducible from the tree a reader is looking at.

| Check | Result |
|---|---|
| `cmake --build --preset dev --target ivs_present` | clean under the D-19 warning list and `-Werror` |
| `ctest --preset dev -R '^runner-process$'` | Passed, 29.7 s; the six `present` ids plus limb (b3); `executed=170 skipped=3 failed=0` |
| the same suite on the pre-fix artifact | **Failed**, 29.1 s, the three reasons quoted above |
| `sh tools/check/run-controls.sh` | `controls=418/418` |
| `sh tools/gate.sh` | rc 0, 85 s, PASS |
| `dash tools/gate.sh` | rc 0; last line **byte-identical** to the `sh` run (`cmp -s`) |
| `git diff --name-only 9586a66 HEAD -- runner/` | **nothing** |

Every pinned figure is unmoved: `steps=38/38`, `faults=238/238` (`fault-runs=238`), `goldens=29`,
`prefix-files=11`, `handoffs=9`, `rights-pinned=4/4`, `claims=29`, `provisional=28`, `gates=161`,
`lines=438`, `controls=418/418`, `tests-expected=5126`, `tests-executed=5120`. No gate step, fault, golden
or control was added; the id count did not change, so `tests-expected` did not move. `tracked=3062` and
`hygiene-files=3062` count this record itself, which the audit's `3061` did not (it was untracked then).

**Fresh baseline (this session, fixed tree):**
`gate: PASS steps=38/38 controls=418/418 … fault-runs=238 … faults=238/238 tracked=3062
binaries-listed=0 rights-pinned=4/4 … goldens=29 … gates=161 lines=438 … prefix-files=11 …
rights=21 rights-cleared=1 … pkg-selftest=22/22 … release-selftest=14/14 … tests-expected=5126
tests-executed=5120 claims=29 provisional=28 handoffs=9`.

### Recorded deviation from the frozen page

`docs/presenting.md` is **byte-identical** (the freeze pin `cba35fb2…` over 174 lines still recomputes, and
no `## Amendments` note was appended). Its containment sentence — "An output whose physical parent lies
inside the work tree and not under `refs/` is refused … A parent that cannot be resolved is a refusal and
never a blind write" — is *satisfied*, not superseded, by the fix: after a swap the physical parent of the
path really is inside the tree, so refusing is what the page says. The fix is stricter than the page in
exactly one respect, and this is the recorded difference: **a parent whose identity changes during the run
is refused even when the new parent is also outside the tree.** The page describes a path; a path that
changes identity mid-run is not the path that was accepted, and a run that reported success would have
written into a directory the operator's own command line no longer names. The difference is stated in
`present.c`'s header as well, so the next reader of the code sees it without this record.

---

_Audited: 2026-11-28 · Auditor: gsd-security-auditor · ASVS L1 · block-on `high`_
_Every probe in §§1-6 ran against `build/dev/tools/present/ivs-present` built from the committed tree at
`945e9b91`; every scratch directory, probe file and symlink was removed. Every probe in §7 ran against the
same path rebuilt from the fixed `present.c` in the main checkout, and every scratch directory, probe file
and symlink was removed there too._
