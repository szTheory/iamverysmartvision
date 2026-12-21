#!/bin/sh
# SPDX-License-Identifier: MIT
# Suite runner-process (D-20, D-21, D-23, plan 04-20): the real ivs-run executable, judged at the
# process level by its exit code and report text.
# Scenario cases: per line `<id> <exit> <outcome> <class> <skip> <operator-args>` of
# data/expected/runner-scenarios.ids, run
#   ivs-run --content-dir <content> <operator-args split on ,> <root>/data/scenarios/<id>.ivss
# where <content> is this run's temp copy of the build-tree images dir; id
# runner-process.scenario.<id>. The judge requires the inventory's exit code; a report whose first
# line is `ivsr 4` and whose last is `report.end <n>` (n = the lines before it, LF-terminated);
# exactly one `outcome` and one `exit.code` line equal to the inventory's; and `outcome.detail`
# equal to the scenario's `# expect-detail: <text>` comment line (`-` without one). A scenario
# with a `# expect-stderr: <text>` comment line must instead print no report and exactly the line
# `ivs-run: <text>` on stderr (a parse refusal). A run still alive after IVS_RUNNER_PROCESS_TIMEOUT
# seconds (default 60) is stopped by a watchdog and judged `hung` (no sleeps synchronise a test;
# the watchdog only bounds a broken runner). Class (column 4) is `deterministic` or
# `host-dependent` (wall time, signals; the golden step of plan 04-21 excludes those from the dev
# versus release comparison). Skip (column 5) `skip-ok` marks a scenario that needs operator content
# the gate never has: it is judged like any other, and only a passing judgement is reported as a
# visible `# SKIP`.
# Outcome and exit.code must also be a pair of data/expected/runner-outcomes.ids.
# Mutant cases (D-32): per line `<ID> <addr> <word> <clause>` of data/expected/diag-mutations.ids
# the diagnostic is rebuilt here with `ivs_pack --ivsc ... --patch <addr>=<word>` and
# diag-boot-pass run against it must end guest-fail (exit 10) with the detail naming <clause>; id
# runner-process.mutant.<ID>. Since plan 05-11 (D-24, V-10) a second inventory,
# data/expected/diag-mutations-ctrl-psg.ids, lists `<ID> <addr> <from> <to> <clause> <outcome> <exit>`
# for the second diagnostic (diag-ctrl-psg-pass): the <from> word is explicit and must equal the word
# at <addr> of the unpatched listing (ivs_pack --dump-words) before the patch, and the stated outcome
# (guest-fail 10, timeout 11 or pass 0) is judged; both inventories share one runner (run_mutant).
# Determinism (D-23, Pitfall 11): runner-process.repeat.<id> (a second run),
# runner-process.slices.<id> (--slice-ticks 1 and 7) for diag-boot-pass, diag-input-pass and (plan 05-11,
# cost cap V-16) diag-ctrl-psg-pass, and runner-process.cwd (diag-boot-pass from another working
# directory) and runner-process.cwd.diag-ctrl-psg-pass must equal the scenario case's report byte for
# byte apart from the host.calls line.
# Since plan 06-13 runner-process.repeat.diag-stic-fgbg-pass, runner-process.repeat.diag-stic-cstack-pass (the third diagnostic, one
# more run each) and runner-process.slices.diag-stic-fgbg-pass (--slice-ticks 1 and 7, that scenario only) are judged the same way. Its
# program mutations (data/expected/diag-mutations-stic.ids, ids runner-process.mutant.STIC-*) have a scenario column and comma-joined
# address, from and to lists, judged by the same run_mutant.
# Since plan 07-08 (D-25, D-10, D-13, A-03, A-14, A-17, W4b) the Lamp Tone mutants of data/expected/diag-mutations-scn.ids (ids
# runner-process.mutant.SCN-*) are judged by the same run_mutant, with three additions. Every mutant directory also holds
# boot-stub-2.exec (the Lamp Tone scenarios enter through the boot stub contract 2). A row whose addresses all lie in the stub window
# 1000-101F patches that image instead of the cartridge: it is rebuilt with `ivs_pack --exec <stub-2 listing> <out> --patch ADDR=HEX`
# after the same explicit from check against `ivs_pack --dump-words` of the stub listing, and the cartridge stays the unpatched copy
# (a row with addresses in both places is an inventory finding). An optional last column `fails=<k.j,...>` states the complete set of
# failing asserts: the `step.<k>.assert.<j> fail` lines of the report, in report order, must equal the list exactly (finding fails-set),
# besides the first-clause judgement of outcome.detail. A clause that ends in ` got <value>` pins the value, a clause that starts with
# `stop ` is the detail of a stop mismatch (the halt mutant).
# Since plan 07-07 (D-23, D-06, A-16, W4a) the four scenarios demo-lamp-tone-{pass,idle,shift,swap} are scenario cases like the others, and:
# runner-process.pair.<idA>.<idB>: the metamorphic judge, one case per line `<idA> <idB> differ=<keys> equal=<keys>` of
# data/expected/scenario-pairs.ids (either list may be `-`, keys are report keys such as digest.video). It reads the two reports this
# run just made (no expected value, no golden): every `differ` key has two different values, every `equal` key two equal values, and
# for each scenario of the pair `input.consumed == input.events` when it has input and `output.audio.changes 0` when it has none
# (the idle run is silent). A pair line without both reports, a missing key, a vacuous line (`-` and `-`) or an unknown scenario id
# is a finding. runner-process.repeat.demo-lamp-tone-pass, runner-process.slices.demo-lamp-tone-pass (--slice-ticks 1 and 7) and
# runner-process.cwd.demo-lamp-tone-pass repeat the pass scenario only (cost cap). Three judge self-controls with fake report pairs,
# runner-process.judge.pair-video-equal, runner-process.judge.input-not-consumed and runner-process.judge.idle-audible, pass only when
# the pair judge rejects the fake for its stated token (pair-not-different, input-not-consumed, idle-audible).
# Since plan 07-11 (D-31, T-07-26 to T-07-29): runner-process.refuse-user.audio-raw, .psg-log-out and .audio-wav (each option refused for a
# scenario with a `content ... user` line: exit 14, the one line `ivs-run: <option> refused: content user`, no report, no file) and the nine
# runner-process.owner-run.* cases of the owner-local helper tools/owner-run.sh (refusal, skip and identity cases on a copy of the helper in a
# scratch root outside the work tree, project-made zero-filled files only; see the comment above them), with the judge self-control
# runner-process.judge.owner-run-refusal (a fake helper that exits 0 where it must refuse is rejected).
# Since plan 14-03 (SCN-03, D-47): the cartridge role. runner-process.cart-user.refuse-derived: a scratch scenario naming all three user
# roles (`content exec user`, `content grom user`, `content cart user`) is refused for each of the six derived-output options (exit 14, one
# exact stderr line, no report, no file), the three audio options together name the first of their fixed order, and the snapshot rule is
# proved to be the ABSENCE of a seventh refusal: `--roundtrip-at-ticks` is accepted, writes no file and leaves the report equal to the plain
# run apart from host.calls, with at least one cut. runner-process.judge.flatwrap-roundtrip: a container the project's own wrap tool wrote
# loads as `content cart user` with slot.cart.sha256 equal to the digest the tool printed, and the equality is proved live by flipping one
# byte of the tool's input, which moves both digests. runner-process.judge.owner-run-cart-pass: the helper's `--cart` option runs the pass
# path on project-made files with `exec: -`, and a one-byte EXEC mutation after --record is refused at load (IVS_E_DIGEST_MISMATCH, exit 14),
# so the pass direction is proved able to fail. The optional sixth argument is the build-only wrap tool ivs_flatwrap: without it those three
# cases report `not ok` with that reason, never a skip, so a configuration in which the tool is missing cannot pass.
# Judge self-controls (runner-process.judge.<slug>): the same checks run against four fake
# runners (shell scripts in the temp dir replaying this run's reports with one defect: exit 0 for
# a guest-fail, no report.end, outcome pass with exit.code 10, a changed digest line); each passes
# only when the check fails for its intended finding. runner-process.judge.outcome-uncovered (plan
# 04-24, D-46) runs the outcomes-covered check with the first outcome's scenarios removed and
# passes only when it fails with outcome-uncovered.
# runner-process.watchdog (watchdog self-control): watchdogs stopped at once stay silent, a quick run
# is not hung and a run past a 1-second limit is (see wd_start), and a watchdog that dies before it arms
# or never arms ends the arming wait as a bounded failure, not a hang (review WR-03).
# runner-process.outcomes-consistent: `ivs-run --help`, the outcome table of docs/runner.md and
# data/expected/runner-outcomes.ids list the same pairs; runner-process.outcomes-covered: every
# pair has a running scenario and every scenario line names a pair.
# Reports: when IVS_TEST_OUT_DIR is set, every scenario case that printed a report leaves it in
# <dir>/runner/<id>.report (the golden step compares dev with release there). Since plan 05-11 the case
# runner-process.refpcm.<id> of each line of data/expected/refpcm-scenarios.ids also leaves the report of its
# --audio-wav run in <dir>/runner/<id>.refpcm.report (the golden step compares the .refpcm golden with it).
# Output: the harness TAP shape (header with IVS_TEST_NONCE or none, plan, one result per case
# with the findings as `#` lines after a failure, trailer) on stdout and, when IVS_TEST_OUT_DIR is
# set, in <dir>/runner-process.txt.
# Since plan 08-07 (D-10, D-37, D-40): runner-process.mutant.STIC2-*, one case per row of data/expected/diag-mutations-stic2.ids (six one-word
# mutants of the program ivs-diag-stic-2, the same row grammar as the SCN rows, a `fails=` set on every row), in a sibling loop of the SCN loop.
# The optional fifth argument is the build configuration (`$<CONFIG>` of tests/CMakeLists.txt). With `Release` each row builds the patched
# cartridge, runs its scenario and judges outcome, first clause and fails set like the SCN rows. With any other value (the sanitized Debug
# preset) or none, each row performs its static checks only (the word at every address of the unpatched listing equals its `from`, the three
# lists have one length, the patch changes the image, the scenario file exists, `fails=` is well formed) and is reported ok without running the
# scenario: the ids are the same in both presets, no id is skip-ok and tests-skipped does not move (D-40).
# Since plan 08-lever2 (cost lever 2 of the Phase 8 stop rule, checkpoint A-08): the same rule holds for EVERY mutant inventory of this script
# (diag-mutations.ids, -ctrl-psg.ids, -stic.ids, -scn.ids and -stic2.ids, 35 ids): the one function mutant_case decides between the full run
# (Release: run_mutant, outcome, first clause and fails set judged as before) and the static judgement (any other configuration, the sanitized
# Debug preset, or none). The static judgement is the static half of the full one and every part of it can fail: the checks of the loop of the
# row (inventory form, the word at each address of the unpatched listing equals its from, list lengths, fails= form, outcome vocabulary) and,
# in mutant_case, the scenario file exists, the stated outcome and exit code are a pair of runner-outcomes.ids, the assert that the first
# clause names exists as a line `assert <text>` of the scenario, and the patch builds and changes the image (the boot stub image for a row in
# the stub window). The ids and their number are the same in both presets, no id is skip-ok, `tests-skipped` does not move. What the static
# judgement cannot see (a patched program that no longer fails its scenario) is judged by the Release run of the same gate. A comment line
# `# mutants: configuration=<c> full=<n> static=<m> variants=<v> variant-static=<s>` before the trailer makes the mode of every run visible. A judgement
# that needs the sanitized build to be meaningful would stay a full run on both presets; none of the 35 does (every one is judged by exit code and report).
# Since plan 09-01 (D-09, A-03, A-04): the two demo-lamp-tone variants are column-5 `release-only`, so on the sanitized preset they are judged by the
# derivation equality of docs/video/demo-lamp-tone-1-derivation.md and on Release they run; `variants=` and `variant-static=` count those rows in each
# mode (they sum to the number of such rows), so the counts make the mode of every run visible instead of leaving it to be inferred.
# Since plan 15-01 (TOOL-08, D-48, D-35): the host shim. The seventh argument is the built build-only shared object
# libivs_retro and the eighth is the fake frontend ivs_host_harness that dlopens it; both are `$<TARGET_FILE:...>` paths
# CMake provides, never an environment variable (T-15-01). runner-process.host.digests drives the project's own
# lamp-tone.ivsc with the pass scenario's six events, one call per frame boundary and then exactly 806568, and requires
# the nine `digest.` lines the frontend printed to equal data/golden/demo-lamp-tone-pass.digests byte for byte under
# exactly the two comparisons check_one_golden makes (the sorted line set and the observed domain set), with a positive
# frame count required before anything is compared (a vacuous judge cannot pass). Missing either argument, the case is
# `not ok` with that reason, never a skip.
# Since plan 18-02 (TOOL-02, TOOL-09): the ninth argument is the build-only inspection instrument ivs-inspect,
# also a `$<TARGET_FILE:...>` path CMake provides. The inspection cases drive it as a script does - one run
# of `trace` on the pass scenario, and the output policy's three in-tree spellings, its `refs/` positive and
# its existing-path refusal - and every one of them asserts a domain (a record count, a tick domain, a
# witness pair between two documents), never a bare exit status. Missing the argument, each case is `not ok`
# with that reason, never a skip: the same rule the sixth, seventh and eighth arguments follow.
# Since plan 23-02 (TOOL-10): the tenth argument is the build-only presentation limb ivs-present, also a
# `$<TARGET_FILE:...>` path CMake provides. The presentation cases drive it as an operator does - the CI
# refusal, the three in-tree spellings of one output, the `refs/` write beside them, both caps with their
# removal, and the command surface - and every one of them asserts the four readings the frozen page
# permits of either file (the `.ppm`'s `P6` magic and its exact bound, the `.wav`'s `RIFF` magic with its
# rate and its declared length, and non-emptiness), never a pixel, a sample or a digest. Missing the
# argument, each case is `not ok` with that reason, never a skip.
# Since plan 31-02 (FE-01, W24, I17, I15): the eleventh argument is the build-only MODULE
# ivs_retro_libretro, also a `$<TARGET_FILE:...>` path CMake provides, and it is resolved as a REGULAR FILE
# rather than as an executable - a MODULE is dlopened, never run, which is the rule the seventh argument
# already follows. The libretro cases pin the module's contract from four directions and print each exit token
# as ONE `# -- <token>` TAP comment line, immediately after the case's own result line: `tests-inventory`
# skips `^#` (its parser's first rule), so the line is invisible to the inventory and readable by a stranger
# out of build/gate/<preset>/runner-process.txt. Every figure on those lines is counted in the case from a
# named committed file or from the artifact in the same run, never typed (W11, T-31-09), so the exit line is a
# printed comparison and not an assertion. Each of the four pin cases carries a committed stand-in under the
# same suite (the three `runner-process.judge.libretro-*` ids, plus the two live directions inside the exports
# case) that shows the comparison can fail; the shape stand-in is the one genuinely new one this phase owes,
# because the export set cannot see a layout change (v0.7.0-scoping-frontends.md section 4.2). A names-only pin
# is NOT an ABI conformance check: the names pin is the linker's, the shape pin is this suite's case, and
# neither is a compatibility claim.
# The twelfth and thirteenth arguments are the two probes 31-01 registered, both `$<TARGET_FILE:...>` paths CMake
# provides and both EXECUTABLES: ivs_libretro_shape (the ABI shape rows, printed from the declaration) and
# ivs_libretro_probe (dlopen plus one frame). They are arguments and not paths derived from the module's
# directory, because a target path is a contract and a sibling-directory guess is a guess (T-31-10). Missing
# either, the case that needs it is `not ok` with that reason, never a skip.
# The sixteenth argument is the build-only assembler ivs_asm. The transfer witness builds two original cartridges
# from the same source with one stored JR instruction changed; a missing assembler is a finding in those cases.
# Usage: sh runner-process-tap.sh <source root> <ivs-run> <ivs_pack> <images dir> [<build configuration>] [<ivs_flatwrap>] [<libivs_retro>] [<ivs_host_harness>] [<ivs_inspect>] [<ivs_present>] [<ivs_retro_libretro>] [<ivs_libretro_shape>] [<ivs_libretro_probe>] [<ivs_libretro_input>] [<ivs_libretro_refusals>] [<ivs_asm>]
# Exit: 0 pass, 1 fail, 77 every case skipped.
# Env: IVS_TEST_NONCE, IVS_TEST_OUT_DIR, IVS_RUNNER_PROCESS_TIMEOUT.
LC_ALL=C; export LC_ALL
usage='usage: sh runner-process-tap.sh <source root> <ivs-run> <ivs_pack> <images dir> [<build configuration>] [<ivs_flatwrap>] [<libivs_retro>] [<ivs_host_harness>] [<ivs_inspect>] [<ivs_present>] [<ivs_retro_libretro>] [<ivs_libretro_shape>] [<ivs_libretro_probe>] [<ivs_libretro_input>] [<ivs_libretro_refusals>] [<ivs_asm>]'
[ "$#" -ge 4 ] && [ "$#" -le 17 ] || { printf '%s\n' "$usage" >&2; exit 1; }
config=${5:-}
flatwrap_arg=${6:-}
shim_arg=${7:-}
harness_arg=${8:-}
inspect_arg=${9:-}
present_arg=${10:-}
module_arg=${11:-}
shape_arg=${12:-}
frame_arg=${13:-}
bind_arg=${14:-}
refusals_arg=${15:-}
asm_arg=${16:-}
blank_arg=${17:-}
# Absolute paths: the cwd case runs from another directory.
abs_dir() { (cd "$1" 2> /dev/null && pwd -P); }
abs_file() { _d=$(abs_dir "$(dirname "$1")") && printf '%s/%s\n' "$_d" "$(basename "$1")"; }
root=$(abs_dir "$1") || { printf 'runner-process-tap: no dir %s\n' "$1" >&2; exit 1; }
ivs_run=$(abs_file "$2") || { printf 'runner-process-tap: no %s\n' "$2" >&2; exit 1; }
pack=$(abs_file "$3") || { printf 'runner-process-tap: no %s\n' "$3" >&2; exit 1; }
images=$(abs_dir "$4") || { printf 'runner-process-tap: no dir %s\n' "$4" >&2; exit 1; }
# The wrap tool (plan 14-03): absent, the three cartridge cases report a finding rather than a skip.
flatwrap=
if [ -n "$flatwrap_arg" ]; then
  flatwrap=$(abs_file "$flatwrap_arg") || { printf 'runner-process-tap: no %s\n' "$flatwrap_arg" >&2; exit 1; }
fi
# The build-only shared object and the fake frontend (plan 15-01, TOOL-08): a shared object is a regular file, not an
# executable, so it is required to exist rather than to carry the execute bit. Absent, the host case reports a finding.
shim=
if [ -n "$shim_arg" ]; then
  shim=$(abs_file "$shim_arg") || { printf 'runner-process-tap: no %s\n' "$shim_arg" >&2; exit 1; }
fi
inspect=
if [ -n "$inspect_arg" ]; then
  inspect=$(abs_file "$inspect_arg") || { printf 'runner-process-tap: no %s\n' "$inspect_arg" >&2; exit 1; }
  [ -x "$inspect" ] || { printf 'runner-process-tap: %s is not executable\n' "$inspect" >&2; exit 1; }
fi
present=
if [ -n "$present_arg" ]; then
  present=$(abs_file "$present_arg") || { printf 'runner-process-tap: no %s\n' "$present_arg" >&2; exit 1; }
  [ -x "$present" ] || { printf 'runner-process-tap: %s is not executable\n' "$present" >&2; exit 1; }
fi
harness=
if [ -n "$harness_arg" ]; then
  harness=$(abs_file "$harness_arg") || { printf 'runner-process-tap: no %s\n' "$harness_arg" >&2; exit 1; }
fi
# The build-only MODULE (plan 31-02, FE-01): a MODULE is dlopened, never executed, so it is required to be a
# regular file and not to carry the execute bit - the shim's rule, copied. Absent, each libretro case reports a
# finding rather than a skip.
module=
if [ -n "$module_arg" ]; then
  module=$(abs_file "$module_arg") || { printf 'runner-process-tap: no %s\n' "$module_arg" >&2; exit 1; }
fi
# The two libretro probes (plan 31-02): executables, so the rule is the execute bit, the same one the ninth and
# tenth arguments follow. Absent, the case that drives one reports a finding rather than a skip.
shape_probe=
if [ -n "$shape_arg" ]; then
  shape_probe=$(abs_file "$shape_arg") || { printf 'runner-process-tap: no %s\n' "$shape_arg" >&2; exit 1; }
  [ -x "$shape_probe" ] || { printf 'runner-process-tap: %s is not executable\n' "$shape_probe" >&2; exit 1; }
fi
frame_probe=
if [ -n "$frame_arg" ]; then
  frame_probe=$(abs_file "$frame_arg") || { printf 'runner-process-tap: no %s\n' "$frame_arg" >&2; exit 1; }
  [ -x "$frame_probe" ] || { printf 'runner-process-tap: %s is not executable\n' "$frame_probe" >&2; exit 1; }
fi
# The 31-binding input case (Phase 31 code review CR-01, WR-01): an executable, so the execute bit, the same
# rule the two probes follow. Absent, the case that drives it reports a finding rather than a skip.
bind_probe=
if [ -n "$bind_arg" ]; then
  bind_probe=$(abs_file "$bind_arg") || { printf 'runner-process-tap: no %s\n' "$bind_arg" >&2; exit 1; }
  [ -x "$bind_probe" ] || { printf 'runner-process-tap: %s is not executable\n' "$bind_probe" >&2; exit 1; }
fi
# The named refusal matrix (plan 32-01, FE-02, W25): an executable, so the execute bit, the same rule the two probes
# and the input case follow. It needs no module argument - it INCLUDES the adapter's translation unit and never
# dlopens anything - so it is handed only a system directory and a scratch directory. Absent, the case that drives it
# reports a finding rather than a skip.
refusals_probe=
if [ -n "$refusals_arg" ]; then
  refusals_probe=$(abs_file "$refusals_arg") || { printf 'runner-process-tap: no %s\n' "$refusals_arg" >&2; exit 1; }
  [ -x "$refusals_probe" ] || { printf 'runner-process-tap: %s is not executable\n' "$refusals_probe" >&2; exit 1; }
fi
# The build-only assembler (plan 34-01): it is a target path from CMake, never a PATH search or sibling guess.
# Leave an absent path for the new cases to report as a visible finding instead of skipping the transfer proof.
asm=
if [ -n "$asm_arg" ]; then
  asm=$(abs_file "$asm_arg") || asm=
fi
# The counting probe (FLK-06): a target path like the assembler; absent, its case reports a finding rather than a skip.
blank=
if [ -n "$blank_arg" ]; then
  blank=$(abs_file "$blank_arg") || blank=
fi
inv="$root/data/expected/runner-scenarios.ids"
outcomes="$root/data/expected/runner-outcomes.ids"
scen="$root/data/scenarios"
for f in "$inv" "$outcomes"; do
  [ -f "$f" ] || { printf 'runner-process-tap: no %s\n' "$f" >&2; exit 1; }
done
[ -x "$ivs_run" ] || { printf 'runner-process-tap: %s is not executable\n' "$ivs_run" >&2; exit 1; }
[ -x "$pack" ] || { printf 'runner-process-tap: %s is not executable\n' "$pack" >&2; exit 1; }
[ -z "$flatwrap" ] || [ -x "$flatwrap" ] || { printf 'runner-process-tap: %s is not executable\n' "$flatwrap" >&2; exit 1; }
[ -z "$shim" ] || [ -f "$shim" ] || { printf 'runner-process-tap: %s is not a file\n' "$shim" >&2; exit 1; }
[ -z "$harness" ] || [ -x "$harness" ] || { printf 'runner-process-tap: %s is not executable\n' "$harness" >&2; exit 1; }
[ -z "$module" ] || [ -f "$module" ] || { printf 'runner-process-tap: %s is not a file\n' "$module" >&2; exit 1; }
limit=${IVS_RUNNER_PROCESS_TIMEOUT:-60}
case $limit in '' | *[!0-9]* | 0) printf 'runner-process-tap: IVS_RUNNER_PROCESS_TIMEOUT=%s\n' "$limit" >&2; exit 1 ;; esac
tmp=$(mktemp -d "${TMPDIR:-/tmp}/runner-process-tap.XXXXXX") || exit 1
# Dev and release CTest run at the same time against one source tree. Give ignored work-tree probes a
# process-unique basename so the suites cannot clear or mistake each other's files.
inspect_probe="inspect-probe-$$"
present_probe="present-probe-$$"
# The EXIT trap covers every rights-bearing or ignored probe this suite may leave in the work tree. The
# HUP/INT/TERM trap below exits, and the exit runs this one, so every trappable signal is covered; a
# SIGKILL cannot be trapped, which is why each limb also clears its probe before it writes it.
trap 'rm -rf "$tmp" "$root/build/$present_probe-nodir"; rm -f "$root/build/$inspect_probe.ivst" "$root/refs/$inspect_probe.ivst" "$root/build/$present_probe.ppm" "$root/build/$present_probe.wav" "$root/refs/$present_probe.ppm" "$root/refs/$present_probe.wav" "$root/runner/$present_probe.ppm" "$root/runner/$present_probe.wav"' EXIT
trap 'exit 1' HUP INT TERM

ifs0=$IFS
# The <outcome> <exit> pairs (D-20), one per line.
awk '!/^#/ && NF { print $1, $2 }' "$outcomes" > "$tmp/pairs" || exit 1
suite=runner-process
nonce=${IVS_TEST_NONCE:-none}
rep_dir=
if [ -n "${IVS_TEST_OUT_DIR:-}" ]; then
  rep_dir="$IVS_TEST_OUT_DIR/runner"
  mkdir -p "$rep_dir" || { printf '# cannot create %s\n' "$rep_dir" >&2; exit 1; }
fi

# The content dir: copies of the build-tree images (boot stub, since plan 07-05 boot-stub-2, diag-cpu-1, since plan 05-11 diag-ctrl-psg-1, since plan 06-13 diag-stic-1, since plan 07-06 lamp-tone, and since plan 08-07 diag-stic-2; the four demo-lamp-tone scenarios of plan 07-07 use lamp-tone and boot-stub-2, the six diag-stic2 scenarios of plan 08-07 use diag-stic-2 and boot-stub-2, and plan 43-01's objective uses its source-built IVSC and boot-stub-2),
# plus diag-cpu-1-truncated.ivsc, the diagnostic
# container built here by ivs_pack and cut before its 32-byte trailer (POSIX dd).
listing="$root/fixtures/FX-diag-cpu-1/diag-cpu-1.listing.txt"
content="$tmp/content"
mkdir "$content" "$tmp/runs" "$tmp/build" || exit 1
for f in boot-stub.exec boot-stub-2.exec diag-cpu-1.ivsc diag-ctrl-psg-1.ivsc diag-stic-1.ivsc lamp-tone.ivsc diag-stic-2.ivsc beacon-catch.ivsc mob-collision-objective.ivsc diag-gram-1.ivsc diag-gram-1-twin.ivsc flicker-vbl.ivsc flicker-edge.ivsc; do
  cp "$images/$f" "$content/$f" || { printf 'runner-process-tap: no image %s/%s\n' "$images" "$f" >&2; exit 1; }
done
"$pack" --ivsc "$listing" "$tmp/build/full.ivsc" 2> "$tmp/build/pack.err" \
  || { cat "$tmp/build/pack.err" >&2; printf 'runner-process-tap: ivs_pack --ivsc failed\n' >&2; exit 1; }
size=$(wc -c < "$tmp/build/full.ivsc" | tr -d ' ')
[ "$size" -gt 32 ] || { printf 'runner-process-tap: container of %s bytes\n' "$size" >&2; exit 1; }
dd if="$tmp/build/full.ivsc" of="$content/diag-cpu-1-truncated.ivsc" bs=1 count=$((size - 32)) 2> /dev/null || exit 1

# wd_child <pid> <mark>: the watchdog, run by wd_start in a background subshell: it sets its TERM trap,
# starts its sleep, and only then creates <mark>.armed (the arming signal); after $limit seconds it writes
# <mark> and sends <pid> TERM. A function, so the self-control below can replace it by a watchdog that
# never arms.
wd_child() {
  _s=
  trap 'if [ -n "$_s" ]; then kill "$_s" 2> /dev/null; fi; exit 0' TERM
  sleep "$limit" &
  _s=$!
  : > "$2.armed"
  wait "$_s"
  : > "$2"
  kill -TERM "$1" 2> /dev/null
}
# wd_start <pid> <mark>: starts the watchdog of process <pid> (a background subshell, its pid in _wd).
# Returns 0 only once the watchdog is armed (its TERM trap set and its sleep started), reported by the
# file <mark>.armed, so wd_stop never signals it earlier. Without that handshake a stop that follows at
# once (a run that ends in milliseconds) can reach the fresh subshell while it still has this script's
# inherited `exit 1` TERM handler: dash (/bin/sh on Linux) records the signal, resets that handler and
# then drops the signal, so the watchdog ran to its limit and judged a finished run `hung` (hosted run
# 43148343848, runner-process.scenario.dead-after-refusal). The wait is a bounded poll (review WR-03): at
# once, then every 0.01 s, for at most wd_polls polls (500, about 5 s) and never past the death of the
# watchdog; then it returns 1 (not armed), which is a finding and never a hang. An earlier form read a
# FIFO that the parent itself held open read-write, so a watchdog that died before it wrote left the read
# blocked forever, and its retry counter counted only failed reads.
# wd_stop: stops the watchdog started last (its sleep too) and waits for it.
wd_polls=500
wd_start() {
  _wp=$1; _wm=$2
  rm -f "$_wm" "$_wm.armed"
  ( wd_child "$_wp" "$_wm" ) > /dev/null 2>&1 < /dev/null &
  _wd=$!
  _wa=1
  _n=0
  while [ ! -e "$_wm.armed" ]; do
    if [ "$_n" -ge "$wd_polls" ] || ! kill -0 "$_wd" 2> /dev/null; then
      # A watchdog that armed and ended in the last instant still counts as armed.
      [ -e "$_wm.armed" ] || _wa=0
      break
    fi
    _n=$((_n + 1))
    sleep 0.01
  done
  rm -f "$_wm.armed"
  [ "$_wa" -eq 1 ]
}
wd_stop() {
  kill -TERM "$_wd" 2> /dev/null
  wait "$_wd" 2> /dev/null
}

# run_one <cwd> <name> <command...>: runs the command in <cwd> with stdin /dev/null, stdout in
# $tmp/runs/<name>.out and stderr in $tmp/runs/<name>.err; sets rc to its exit status and hung to
# 1 when the watchdog stopped it after $limit seconds. A command ending in .sh is run with sh.
run_one() {
  _cwd=$1; _name=$2; shift 2
  case $1 in *.sh) set -- sh "$@" ;; esac
  _mark="$tmp/runs/$_name.hung"
  (cd "$_cwd" && exec "$@") > "$tmp/runs/$_name.out" 2> "$tmp/runs/$_name.err" < /dev/null &
  _pid=$!
  wdbad=0
  if ! wd_start "$_pid" "$_mark"; then
    # No armed watchdog: the run is stopped so nothing can hang, and judge reports the finding.
    wdbad=1
    kill -TERM "$_pid" 2> /dev/null
  fi
  wait "$_pid"
  rc=$?
  wd_stop
  hung=0
  if [ -f "$_mark" ]; then hung=1; fi
}


# why <token> <text>: records one finding in $tmp/why and sets found=1.
found=0
# why <token> <detail>: appends a finding to $whytarget (default $tmp/why). The indirection exists for the
# in-case negative half of the derivation judgement (plan 09-01, A-03), which runs in a subshell with its own
# target so it cannot set the case's own verdict.
why() { printf '%s: %s\n' "$1" "$2" >> "${whytarget:-$tmp/why}"; found=1; }

# judge <name> <exit> <outcome> <detail pattern> <stderr line>: judges run <name> (rc, hung and
# $tmp/runs/<name>.{out,err}) against the expectation; <detail pattern> is a shell pattern for the
# outcome.detail value; a non-empty <stderr line> expects no report and exactly `ivs-run: <line>`
# on stderr. The outcome and exit.code lines must also form a pair of
# data/expected/runner-outcomes.ids. Appends findings to $tmp/why; returns 0 when it adds none.
judge() {
  _o="$tmp/runs/$1.out"; _e="$tmp/runs/$1.err"; _x=$2; _oc=$3; _dp=$4; _sl=$5
  found=0
  if [ "$wdbad" -eq 1 ]; then why watchdog-unarmed "the watchdog did not arm; the run was stopped"; fi
  if [ "$hung" -eq 1 ]; then why hung "still running after ${limit}s, stopped by the watchdog"; fi
  [ "$rc" = "$_x" ] || why exit-code "exit $rc, expected $_x"
  if [ -n "$_sl" ]; then
    [ ! -s "$_o" ] || why unexpected-report "a report on stdout where the scenario expects none"
    printf 'ivs-run: %s\n' "$_sl" > "$tmp/want.err"
    cmp -s "$_e" "$tmp/want.err" || why stderr "stderr is not exactly: ivs-run: $_sl"
  elif [ ! -s "$_o" ]; then
    why no-report "empty stdout"
  else
    _first=$(sed -n '1p' "$_o")
    [ "$_first" = "ivsr 4" ] || why header "first line '$_first', expected 'ivsr 4'"
    _nr=$(awk 'END { print NR }' "$_o")
    _nl=$(wc -l < "$_o" | tr -d ' ')
    _last=$(sed -n '$p' "$_o")
    if [ "$_nr" != "$_nl" ]; then
      why report-end "the report does not end with LF"
    elif [ "$_last" != "report.end $((_nr - 1))" ]; then
      why report-end "last line '$_last', expected 'report.end $((_nr - 1))'"
    fi
    _n=$(grep -c '^outcome ' "$_o")
    _v=$(sed -n 's/^outcome //p' "$_o")
    if [ "$_n" -ne 1 ]; then
      why outcome "$_n outcome lines"
    elif [ "$_v" != "$_oc" ]; then
      why outcome "outcome '$_v', expected '$_oc'"
    fi
    _m=$(grep -c '^exit\.code ' "$_o")
    _c=$(sed -n 's/^exit\.code //p' "$_o")
    if [ "$_m" -ne 1 ]; then
      why exit-line "$_m exit.code lines"
    elif [ "$_c" != "$_x" ]; then
      why exit-line "exit.code '$_c', expected '$_x'"
    fi
    if [ "$_n" -eq 1 ] && [ "$_m" -eq 1 ] && ! grep -q -x -F -e "$_v $_c" "$tmp/pairs"; then
      why outcome-exit-disagree "outcome '$_v' with exit.code '$_c' is no pair of runner-outcomes.ids"
    fi
    _n=$(grep -c '^outcome\.detail ' "$_o")
    _d=$(sed -n 's/^outcome\.detail //p' "$_o")
    if [ "$_n" -ne 1 ]; then
      why detail "$_n outcome.detail lines"
    else
      # shellcheck disable=SC2254
      case $_d in
        $_dp) ;;
        *) why detail "outcome.detail '$_d', expected '$_dp'" ;;
      esac
    fi
  fi
  [ "$found" -eq 0 ]
}

# check_scenario <runner> <name> <id> <exit> <outcome> <operator-args>: runs <runner> as run
# <name> on data/scenarios/<id>.ivss with the content dir and the operator arguments (split on
# `,`; `-` for none) and judges it, the expected detail or stderr line taken from the scenario's
# `# expect-detail:` or `# expect-stderr:` comment.
check_scenario() {
  _r=$1; _nm=$2; _f="$scen/$3.ivss"; _ex=$4; _eo=$5; _args=$6
  _edp=$(sed -n 's/^# expect-detail: //p' "$_f")
  _esl=$(sed -n 's/^# expect-stderr: //p' "$_f")
  [ -n "$_edp" ] || _edp=-
  if [ "$_args" = - ]; then
    run_one "$tmp" "$_nm" "$_r" --content-dir "$content" "$_f"
  else
    # Operator arguments are words without blanks joined by `,`.
    # shellcheck disable=SC2086
    set -f; IFS=,; set -- $_args; IFS=$ifs0; set +f
    run_one "$tmp" "$_nm" "$_r" --content-dir "$content" "$@" "$_f"
  fi
  judge "$_nm" "$_ex" "$_eo" "$_edp" "$_esl"
}

# body <report> <out>: the report without its host.calls line (the one host-dependent key).
body() { grep -v '^host\.calls ' "$1" > "$2"; }
# same_body <name> <reference report>: run <name>'s report equals the reference apart from
# host.calls; records a body-differs finding otherwise.
same_body() {
  if [ ! -s "$2" ]; then
    why body-differs "no reference report"
    return 1
  fi
  body "$tmp/runs/$1.out" "$tmp/a.body"
  body "$2" "$tmp/b.body"
  if ! cmp -s "$tmp/a.body" "$tmp/b.body"; then
    why body-differs "run $1 differs from the reference report (< run, > reference):"
    diff "$tmp/a.body" "$tmp/b.body" | sed -n '1,12p' >> "$tmp/why"
    return 1
  fi
  return 0
}

# check_repeat <cwd> <runner> <name> <id> <reference> [<operator arguments>...]: one more run of
# the pass scenario <id> from <cwd>; it must pass the judge and equal <reference> apart from
# host.calls.
check_repeat() {
  _cw=$1; _r=$2; _nm=$3; _id=$4; _ref=$5; shift 5
  run_one "$_cw" "$_nm" "$_r" --content-dir "$content" "$@" "$scen/$_id.ivss"
  judge "$_nm" 0 pass - ""
  _j=$?
  same_body "$_nm" "$_ref" || _j=1
  return "$_j"
}

# rkey <report> <key>: the value of the first line `<key> <value>` of a report ('' when the key is absent).
rkey() { awk -v k="$2" '$1 == k { print $2; exit }' "$1"; }

# check_roundtrip <runner> <id> <ticks> <min cuts> (plan 08-16, D-18): one more run of the pass scenario <id> with `--roundtrip-at-ticks <ticks>`:
# it must pass the judge and equal the scenario case's report apart from host.calls (check_repeat, finding body-differs), and the hook must
# have cut: every cut is one more slice and the runner makes one cancel check and one clock check per slice, so host.calls of the hook run
# exceeds the plain run's by at least twice <min cuts> (finding roundtrip-no-cut). Without that second condition a hook that never cut would
# pass the first one. <ticks> is derived by arithmetic from the scenario's run length (its golden's last step.<k>.now_ticks), see the cases below.
check_roundtrip() {
  _rr=$1; _rid=$2; _rtk=$3; _rmc=$4
  _rref="$tmp/runs/scen-$_rid.out"
  check_repeat "$tmp" "$_rr" "rt-$_rid" "$_rid" "$_rref" --roundtrip-at-ticks "$_rtk"
  _rj=$?
  _rhc=$(rkey "$tmp/runs/rt-$_rid.out" host.calls)
  _rpc=$(rkey "$_rref" host.calls)
  case $_rhc$_rpc in
    '' | *[!0-9]*) why roundtrip-no-cut "host.calls is not a number in a report of $_rid"; return 1 ;;
  esac
  if [ -z "$_rhc" ] || [ -z "$_rpc" ] || [ $((_rhc - _rpc)) -lt $((2 * _rmc)) ]; then
    why roundtrip-no-cut "host.calls $_rhc against the plain run's $_rpc: fewer than $_rmc cuts (two host calls each)"
    _rj=1
  fi
  return "$_rj"
}

# check_pair <idA> <idB> <reportA> <reportB> <differ list> <equal list> (plan 07-07, D-23, A-16): the metamorphic judge of one line of
# data/expected/scenario-pairs.ids on two reports of this run. Every key of the comma-joined differ list has two different values
# (pair-not-different), every key of the equal list two equal values (pair-not-equal), a key absent from a report is pair-missing-key and
# a missing or empty report is pair-no-report; for each scenario of the pair, input.consumed must equal input.events when there is input
# (input-not-consumed) and a scenario with no input must deliver output.audio.changes 0 (idle-audible). Appends findings to $tmp/why;
# returns 0 when it adds none.
check_pair() {
  _pa=$1; _pb=$2; _ra=$3; _rb=$4; _pd=$5; _pe=$6
  found=0
  if [ ! -s "$_ra" ] || [ ! -s "$_rb" ]; then
    why pair-no-report "no report for $_pa or $_pb"
    return 1
  fi
  for _kind in differ equal; do
    if [ "$_kind" = differ ]; then _kl=$_pd; else _kl=$_pe; fi
    [ "$_kl" != - ] || continue
    set -f; IFS=,; set -- $_kl; IFS=$ifs0; set +f
    for _k in "$@"; do
      _va=$(rkey "$_ra" "$_k")
      _vb=$(rkey "$_rb" "$_k")
      if [ -z "$_va" ] || [ -z "$_vb" ]; then
        why pair-missing-key "$_k is absent from the report of $_pa or $_pb"
      elif [ "$_kind" = differ ] && [ "$_va" = "$_vb" ]; then
        why pair-not-different "$_k is equal in $_pa and $_pb ($_va)"
      elif [ "$_kind" = equal ] && [ "$_va" != "$_vb" ]; then
        why pair-not-equal "$_k differs between $_pa and $_pb"
      fi
    done
  done
  for _sp in "$_pa:$_ra" "$_pb:$_rb"; do
    _sid=${_sp%%:*}; _sr=${_sp#*:}
    _ev=$(rkey "$_sr" input.events)
    _co=$(rkey "$_sr" input.consumed)
    _ch=$(rkey "$_sr" output.audio.changes)
    if [ -z "$_ev" ] || [ -z "$_co" ] || [ -z "$_ch" ]; then
      why pair-missing-key "input.events, input.consumed or output.audio.changes is absent from the report of $_sid"
    elif [ "$_ev" != 0 ] && [ "$_co" != "$_ev" ]; then
      why input-not-consumed "$_sid: input.consumed $_co, input.events $_ev"
    elif [ "$_ev" = 0 ] && [ "$_ch" != 0 ]; then
      why idle-audible "$_sid has no input but output.audio.changes is $_ch"
    fi
  done
  [ "$found" -eq 0 ]
}

# The frozen derivation of the Lamp Tone program: the oracle of the four demo-lamp-tone scenarios, read and never
# written (plan 09-01, D-09, A-03; GUARDRAILS 2.10, archives and oracles are append-only).
derivation="$root/docs/video/demo-lamp-tone-1-derivation.md"

# derivation_block <id> <out>: the lines strictly between `<!-- asserts-begin <id> -->` and
# `<!-- asserts-end <id> -->` of the derivation, minus its fence lines and minus its LEADING `#` lines (the frame
# literals above the scenario lines; a `#` line further down is a scenario line and is kept).
derivation_block() {
  awk -v id="$1" '/<!-- asserts-begin / { b = ($3 == id); next } /<!-- asserts-end / { if (b) b = 0; next } b' "$derivation" \
    | grep -v '^```' \
    | awk 'BEGIN { s = 1 } s && /^#/ { next } { s = 0; print }' > "$2"
}

# scenario_body <scenario file> <out>: every line after the `ivss 1` line minus the id, profile, content and
# capture lines, which is exactly what a derivation block holds (the input, run-to and assert lines).
scenario_body() {
  awk '/^ivss 1$/ { h = 1; next } h' "$1" | grep -v -E '^(id|profile|content|capture) ' > "$2"
}

# input_ticks <scenario file> <out>: the at_tick value of every input line, one per line.
input_ticks() { sed -n 's/^input at_tick=\([0-9][0-9]*\) .*$/\1/p' "$1" > "$2"; }

# derivation_equal <id> <scenario file> (plan 09-01, D-09, A-03, A-04): the preserving condition of lever (3), the
# fold of demo-lamp-tone-shift and demo-lamp-tone-swap into static repeat variants of demo-lamp-tone-pass. Without
# it the fold would be a coverage deletion. It is file-only and runs on BOTH presets, so a variant that still runs
# is judged by the frozen oracle too. In order: the scenario file exists and the derivation block of <id> is not
# empty (variant-derivation-empty, the liveness guard of the whole judgement); the assert count equals the
# derivation's `Counts:` line at docs/video/demo-lamp-tone-1-derivation.md:316 (variant-assert-count); the `ivss`,
# `profile` and `content` lines equal demo-lamp-tone-pass's and the `id` line is `id <id>` (variant-header-differs;
# amendment A-04: the frozen sentence's "id equal to the pass scenario's" is unsatisfiable, so the variant carries
# its own id); the input lines are the pass inputs transformed as the derivation documents, every tick +2,000 for
# shift (:436) and c0 and c1 exchanged for swap (:514) (variant-input-transform); and the scenario body equals the
# block line for line and in order (variant-derivation-differs). The four judgements run cheapest-and-narrowest
# first and the whole-body equality last on purpose (plan 09-01 deviation, PLAN-LESSONS 20): a token placed behind
# the full equality is masked by it and cannot fire for the reason it claims. Appends findings to $whytarget
# (default $tmp/why) and returns 1 when it adds any.
derivation_equal() {
  _di=$1; _df=$2
  if [ ! -f "$_df" ]; then
    why variant-derivation-differs "$_di: no scenario file $_df"
    return 1
  fi
  derivation_block "$_di" "$tmp/de-$_di.der"
  scenario_body "$_df" "$tmp/de-$_di.scn"
  if [ ! -s "$tmp/de-$_di.der" ]; then
    why variant-derivation-empty "$_di: the derivation block of $_di in docs/video/demo-lamp-tone-1-derivation.md is empty"
    return 1
  fi
  _dan=$(grep -c '^assert ' "$tmp/de-$_di.scn")
  _dk=${_di#demo-lamp-tone-}
  _daw=$(sed -n 's/^Counts: //p' "$derivation" | tr ',' '\n' \
    | awk -v k="$_dk" '{ gsub(/`/, "", $1); if ($1 == k) { v = $2; sub(/[^0-9].*$/, "", v); print v; exit } }')
  if [ -z "$_daw" ]; then
    why variant-assert-count "$_di: the derivation has no Counts: entry for '$_dk'"
    return 1
  fi
  if [ "$_dan" -ne "$_daw" ]; then
    why variant-assert-count "$_di: $_dan assert lines, the derivation counts $_daw"
    return 1
  fi
  _dp="$scen/demo-lamp-tone-pass.ivss"
  for _dl in ivss profile content; do
    grep "^$_dl " "$_dp" > "$tmp/de-$_di.h1"
    grep "^$_dl " "$_df" > "$tmp/de-$_di.h2"
    if [ ! -s "$tmp/de-$_di.h1" ] || ! cmp -s "$tmp/de-$_di.h1" "$tmp/de-$_di.h2"; then
      why variant-header-differs "$_di: the '$_dl' lines differ from demo-lamp-tone-pass (or are absent)"
      return 1
    fi
  done
  printf 'id %s\n' "$_di" > "$tmp/de-$_di.h1"
  grep '^id ' "$_df" > "$tmp/de-$_di.h2"
  if ! cmp -s "$tmp/de-$_di.h1" "$tmp/de-$_di.h2"; then
    why variant-header-differs "$_di: the id line is not 'id $_di'"
    return 1
  fi
  case $_di in
    demo-lamp-tone-shift)
      input_ticks "$_dp" "$tmp/de-$_di.t1"
      input_ticks "$_df" "$tmp/de-$_di.t2"
      if [ ! -s "$tmp/de-$_di.t1" ] || ! awk 'NR == FNR { p[FNR] = $1; n = FNR; next }
        { k = FNR; if (k > n || $1 + 0 != p[k] + 2000) bad = 1 }
        END { if (k != n) bad = 1; exit bad }' "$tmp/de-$_di.t1" "$tmp/de-$_di.t2"; then
        why variant-input-transform "$_di: an input tick is not the pass tick + 2,000 (docs/video/demo-lamp-tone-1-derivation.md:436)"
        return 1
      fi ;;
    demo-lamp-tone-swap)
      awk '$1 == "input" { a = $3; b = $4; sub(/^c0=/, "", a); sub(/^c1=/, "", b); print $1, $2, "c0=" b, "c1=" a }' \
        "$_dp" > "$tmp/de-$_di.t1"
      awk '$1 == "input" { print $1, $2, $3, $4 }' "$_df" > "$tmp/de-$_di.t2"
      if [ ! -s "$tmp/de-$_di.t1" ] || ! cmp -s "$tmp/de-$_di.t1" "$tmp/de-$_di.t2"; then
        why variant-input-transform "$_di: an input line is not the pass line with c0 and c1 exchanged (docs/video/demo-lamp-tone-1-derivation.md:514)"
        return 1
      fi ;;
  esac
  if ! cmp -s "$tmp/de-$_di.der" "$tmp/de-$_di.scn"; then
    why variant-derivation-differs "$_di: the scenario body differs from the derivation block (< derivation, > scenario):"
    diff "$tmp/de-$_di.der" "$tmp/de-$_di.scn" | sed -n '1,12p' >> "${whytarget:-$tmp/why}"
    return 1
  fi
  return 0
}

# variant_negative <id> <scenario file> (plan 09-01, A-03): the in-case negative half of derivation_equal, run on
# every run of the static judgement so the guard is shown able to fail every time rather than once in a scratch
# session. A copy of the scenario with one assert value changed (`assert mem 02F1 == 0003` to `== 0004`, a line
# both folded variants carry) is judged in a subshell with its own why target, so the negative half cannot set this
# case's own verdict, and it must be rejected for variant-derivation-differs. A copy the sed did not change, or one
# the judgement accepts, is judge-vacuous: the stand-in would prove nothing. It adds no test id (A-03, GUARDRAILS
# 2.2) and it writes only inside the suite's own $tmp, never into the work tree.
variant_negative() {
  _ni=$1; _nf=$2
  sed 's/^assert mem 02F1 == 0003$/assert mem 02F1 == 0004/' "$_nf" > "$tmp/neg-$_ni.ivss"
  if cmp -s "$_nf" "$tmp/neg-$_ni.ivss"; then
    why judge-vacuous "$_ni: the one-value stand-in changed nothing (no 'assert mem 02F1 == 0003' line)"
    return 1
  fi
  if ( whytarget="$tmp/neg-$_ni.why"; : > "$whytarget"; derivation_equal "$_ni" "$tmp/neg-$_ni.ivss" ); then
    why judge-vacuous "$_ni: the judgement accepted a variant body with one assert value changed"
    return 1
  fi
  if ! grep -q -e '^variant-derivation-differs: ' "$tmp/neg-$_ni.why"; then
    why judge-wrong-reason "$_ni: the one-value stand-in was rejected, but without variant-derivation-differs:"
    sed 's/^/# /' "$tmp/neg-$_ni.why" >> "${whytarget:-$tmp/why}"
    return 1
  fi
  return 0
}

# static_scenario <id> (plan 09-01, D-09, A-03): the judgement of a column-5 `release-only` scenario on a preset that
# does not run it, the static half of the fold and the same shape as mutant_case's (plan 08-lever2, D-40). It runs
# nothing and judges, in order: the scenario file exists, the derivation equality above (which refuses an empty
# derivation block), and the in-case one-value stand-in that shows the judgement can fail. It never passes on the
# strength of "nothing ran": every branch can fail. The case keeps its ordinary `ok` line, never a `# SKIP` (a skip
# would move tests-skipped 4 to 8).
static_scenario() {
  _sci=$1
  if [ ! -f "$scen/$_sci.ivss" ]; then
    why inventory "no scenario file data/scenarios/$_sci.ivss"
    return 1
  fi
  derivation_equal "$_sci" "$scen/$_sci.ivss" || return 1
  variant_negative "$_sci" "$scen/$_sci.ivss" || return 1
  return 0
}

: > "$tmp/results"
n=0
executed=0
skipped=0
failed=0
# The two counters of the diagnostic line before the trailer (plan 09-01, D-09): the column-5 `release-only`
# scenario cases that ran on this preset and those judged statically. They sum to the number of such rows, so the
# mode of every run is visible in the output.
scen_full=0
scen_static=0
# result <id> [<skip reason>]: appends the result of the next case from $ok and $tmp/why; with a
# skip reason a passing case is reported as a visible skip.
result() {
  n=$((n + 1))
  if [ "$ok" -ne 1 ]; then
    printf 'not ok %s %s\n' "$n" "$1" >> "$tmp/results"
    sed 's/^/# /' "$tmp/why" >> "$tmp/results"
    executed=$((executed + 1))
    failed=$((failed + 1))
  elif [ -n "${2:-}" ]; then
    printf 'ok %s %s # SKIP %s\n' "$n" "$1" "$2" >> "$tmp/results"
    skipped=$((skipped + 1))
  else
    printf 'ok %s %s\n' "$n" "$1" >> "$tmp/results"
    executed=$((executed + 1))
  fi
}

# check_fails <name> <list> (plan 07-08, D-25): the asserts that run <name> reported `fail`, as the comma-joined <step>.<assert> of
# the lines `step.<k>.assert.<j> fail ...` of its report in report order, equal <list> exactly. Appends a fails-set finding and returns
# 1 otherwise (also for a report that is missing or has no failing assert).
check_fails() {
  _fg=$(awk '$1 ~ /^step[.][0-9]+[.]assert[.][0-9]+$/ && $2 == "fail" { split($1, P, "."); printf "%s%s.%s", (n++ ? "," : ""), P[2], P[4] }' "$tmp/runs/$1.out" 2> /dev/null)
  if [ "$_fg" != "$2" ]; then
    why fails-set "the failing asserts are '$_fg', expected '$2'"
    return 1
  fi
  return 0
}

# The Beacon Catch acceptance and all same-judge stand-ins stay inside the one inventory row below.
# Every real variant runs under run_one's existing 60-second watchdog, is judged by judge, and lives
# under this suite's EXIT-cleaned scratch directory.
beacon_issue() { why "$1" "$2"; _beacon_case_ok=0; }

beacon_input_fields() {
  _bi_report=$1; _bi_expected=$2; found=0
  _bi_n=$(awk '$1 == "input.events" { n++ } END { print n + 0 }' "$_bi_report")
  if [ "$_bi_n" -ne 1 ]; then
    why input-events-missing "input.events occurs $_bi_n times in $_bi_report"
    return 1
  fi
  _bi_events=$(rkey "$_bi_report" input.events)
  case $_bi_events in '' | *[!0-9]*) why input-events-invalid "input.events is '$_bi_events'"; return 1 ;; esac
  [ "$_bi_events" -gt 0 ] || { why input-events-not-positive 'input.events is zero'; return 1; }
  [ "$_bi_events" -eq "$_bi_expected" ] || { why input-events-count "input.events is $_bi_events, expected $_bi_expected"; return 1; }
  _bi_n=$(awk '$1 == "input.consumed" { n++ } END { print n + 0 }' "$_bi_report")
  if [ "$_bi_n" -ne 1 ]; then
    why input-consumed-mismatch "input.consumed occurs $_bi_n times in $_bi_report"
    return 1
  fi
  _bi_consumed=$(rkey "$_bi_report" input.consumed)
  case $_bi_consumed in '' | *[!0-9]*) why input-consumed-mismatch "input.consumed is '$_bi_consumed'"; return 1 ;; esac
  [ "$_bi_consumed" -eq "$_bi_events" ] || { why input-consumed-mismatch "input.consumed $_bi_consumed, input.events $_bi_events"; return 1; }
  return 0
}

beacon_audio_samples() {
  _ba_report=$1; found=0
  _ba_n=$(awk '$1 == "output.audio.samples" { n++ } END { print n + 0 }' "$_ba_report")
  _ba_samples=$(rkey "$_ba_report" output.audio.samples)
  case $_ba_samples in '' | *[!0-9]*) why audio-samples-not-positive "output.audio.samples is '$_ba_samples'"; return 1 ;; esac
  [ "$_ba_n" -eq 1 ] && [ "$_ba_samples" -gt 0 ] || { why audio-samples-not-positive "output.audio.samples occurs $_ba_n times and has value $_ba_samples"; return 1; }
  return 0
}

beacon_report_pass() {
  _bp_name=$1; _bp_fn=$2; _bp_report=$3; shift 3
  _bp_why="$tmp/beacon-$_bp_name.why"
  if ( whytarget="$_bp_why"; : > "$whytarget"; found=0; "$_bp_fn" "$_bp_report" "$@" ); then
    [ ! -s "$_bp_why" ] || { cat "$_bp_why" >> "$tmp/why"; _beacon_case_ok=0; }
  else
    if [ -s "$_bp_why" ]; then cat "$_bp_why" >> "$tmp/why"; else why beacon-report-predicate "$_bp_name rejected without a finding"; fi
    _beacon_case_ok=0
  fi
}

beacon_report_reject() {
  _br_name=$1; _br_token=$2; _br_fn=$3; _br_report=$4; shift 4
  _br_why="$tmp/beacon-$_br_name.why"
  if ( whytarget="$_br_why"; : > "$whytarget"; found=0; "$_br_fn" "$_br_report" "$@" ); then
    why judge-vacuous "$_br_name: the report predicate accepted its stand-in"
    _beacon_case_ok=0
  else
    _br_n=$(wc -l < "$_br_why" | tr -d ' ')
    _br_got=$(sed -n '1s/:.*//p' "$_br_why")
    if [ "$_br_n" -ne 1 ] || [ "$_br_got" != "$_br_token" ]; then
      why judge-wrong-reason "$_br_name: expected only $_br_token, got $(tr '\n' ' ' < "$_br_why")"
      _beacon_case_ok=0
    fi
  fi
  printf '# -- beacon-stand-in %s: expected=%s observed=%s\n' "$_br_name" "$_br_token" "$(sed -n '1p' "$_br_why")" >> "$tmp/beacon-comments"
}

beacon_reframe_report() {
  [ "$(grep -c '^report\.end ' "$1")" -eq 1 ] || return 1
  awk '$1 == "report.end" { next } { print; n++ } END { print "report.end " n }' "$1" > "$2" || return 1
  [ "$(sed -n '1p' "$2")" = 'ivsr 4' ] || return 1
  _bf_lines=$(wc -l < "$2" | tr -d ' ')
  [ "$(sed -n '$p' "$2")" = "report.end $((_bf_lines - 1))" ]
}

beacon_seed_variant() {
  _bs_name=$1; _bs_dir="$tmp/beacon-$_bs_name"
  mkdir -p "$_bs_dir/content" || return 1
  cp -R "$content/." "$_bs_dir/content/" || return 1
  printf '%s\n' "$_bs_dir"
}

beacon_edit_after_label() {
  _el_file=$1; _el_label=$2; _el_old=$3; _el_new=$4
  _el_labels=$(grep -Fxc "$_el_label" "$_el_file" || true)
  [ "$_el_labels" -eq 1 ] || return 1
  awk -v label="$_el_label" -v old="$_el_old" -v repl="$_el_new" '
    pending && !handled { pending = 0; handled = 1; if ($0 == old) { changed++; print repl; next } bad = 1 }
    $0 == label { labels++; pending = 1; handled = 0; print; next }
    { print }
    END { if (labels != 1 || changed != 1 || bad || pending) exit 1 }
  ' "$_el_file" > "$_el_file.new" || { rm -f "$_el_file.new"; return 1; }
  mv "$_el_file.new" "$_el_file" || return 1
  awk -v label="$_el_label" -v repl="$_el_new" '$0 == label { if (getline following > 0 && following == repl) found++ } END { exit found != 1 }' "$_el_file"
}

beacon_edit_after_line() {
  _al_file=$1; _al_anchor=$2; _al_old=$3; _al_new=$4
  [ "$(grep -Fxc "$_al_anchor" "$_al_file" || true)" -eq 1 ] || return 1
  awk -v anchor="$_al_anchor" -v old="$_al_old" -v repl="$_al_new" '
    pending && !handled { pending = 0; handled = 1; if ($0 == old) { changed++; print repl; next } bad = 1 }
    $0 == anchor { anchors++; pending = 1; handled = 0; print; next }
    { print }
    END { if (anchors != 1 || changed != 1 || bad || pending) exit 1 }
  ' "$_al_file" > "$_al_file.new" || { rm -f "$_al_file.new"; return 1; }
  mv "$_al_file.new" "$_al_file" || return 1
  awk -v anchor="$_al_anchor" -v repl="$_al_new" '$0 == anchor { if (getline following > 0 && following == repl) found++ } END { exit found != 1 }' "$_al_file"
}

beacon_edit_exact_line() {
  _ee_file=$1; _ee_old=$2; _ee_new=$3
  [ "$(grep -Fxc "$_ee_old" "$_ee_file" || true)" -eq 1 ] || return 1
  awk -v old="$_ee_old" -v repl="$_ee_new" '$0 == old { n++; print repl; next } { print } END { if (n != 1) exit 1 }' \
    "$_ee_file" > "$_ee_file.new" || { rm -f "$_ee_file.new"; return 1; }
  mv "$_ee_file.new" "$_ee_file" || return 1
  [ "$(grep -Fxc "$_ee_new" "$_ee_file" || true)" -eq 1 ]
}

beacon_edit_strobe() {
  _es_file=$1; _es_old='display_strobe: MVO   R0, STROBE'
  [ "$(grep -Fxc "$_es_old" "$_es_file" || true)" -eq 1 ] || return 1
  awk -v old="$_es_old" '$0 == old { n++; print "display_strobe: MVI   V_PROGRESS, R0"; print "        CMPI  #5, R0"; print "        BZE   beacon_skip_strobe"; print "        MVO   R0, STROBE"; print "beacon_skip_strobe:"; next } { print } END { if (n != 1) exit 1 }' \
    "$_es_file" > "$_es_file.new" || { rm -f "$_es_file.new"; return 1; }
  mv "$_es_file.new" "$_es_file" || return 1
  [ "$(grep -Fxc '        CMPI  #5, R0' "$_es_file" || true)" -eq 1 ] &&
    [ "$(grep -Fxc '        BZE   beacon_skip_strobe' "$_es_file" || true)" -eq 1 ] &&
    [ "$(grep -Fxc 'beacon_skip_strobe:' "$_es_file" || true)" -eq 1 ]
}

beacon_build_source_variant() {
  _bv_name=$1; _bv_dir="$tmp/beacon-$_bv_name"
  if [ -z "$asm" ] || [ ! -x "$asm" ]; then
    beacon_issue beacon-assembler-missing 'the existing ivs_asm target path is unavailable'
    return 1
  fi
  if ! (cd "$_bv_dir" && "$asm" beacon-catch.asm beacon-catch.listing) 2> "$_bv_dir/asm.err"; then
    beacon_issue beacon-variant-assembly "$_bv_name: $(sed -n '1p' "$_bv_dir/asm.err")"
    return 1
  fi
  if ! "$pack" --ivsc "$_bv_dir/beacon-catch.listing" "$_bv_dir/content/beacon-catch.ivsc" 2> "$_bv_dir/pack.err"; then
    beacon_issue beacon-variant-pack "$_bv_name: $(sed -n '1p' "$_bv_dir/pack.err")"
    return 1
  fi
  if cmp -s "$_bv_dir/content/beacon-catch.ivsc" "$content/beacon-catch.ivsc"; then
    beacon_issue beacon-variant-unchanged "$_bv_name: the packed image bytes match the canonical image"
    return 1
  fi
  return 0
}

beacon_make_source_variant() {
  _bm_name=$1; _bm_kind=$2
  _bm_dir=$(beacon_seed_variant "$_bm_name") || { beacon_issue beacon-variant-content "$_bm_name: could not seed isolated content"; return 1; }
  cp "$root/fixtures/FX-beacon-catch-1/beacon-catch.asm" "$_bm_dir/beacon-catch.asm" || { beacon_issue beacon-variant-source "$_bm_name: could not copy the authored source"; return 1; }
  case $_bm_kind in
    input-ignore)
      beacon_edit_after_label "$_bm_dir/beacon-catch.asm" 'set_lane1:' '        MVII  #1, R2' '        CLRR  R2' || { beacon_issue beacon-variant-edit "$_bm_name: set_lane1 selector was not unique or did not change"; return 1; } ;;
    progress-freeze)
      beacon_edit_exact_line "$_bm_dir/beacon-catch.asm" 'progress_step: INCR  R0' 'progress_step: TSTR  R0' || { beacon_issue beacon-variant-edit "$_bm_name: progress_step selector was not unique or did not change"; return 1; } ;;
    beacon-freeze)
      beacon_edit_after_label "$_bm_dir/beacon-catch.asm" 'beacon_to_bottom:' '        MVII  #1, R2' '        CLRR  R2' || { beacon_issue beacon-variant-edit "$_bm_name: beacon_to_bottom selector was not unique or did not change"; return 1; } ;;
    strobe)
      beacon_edit_strobe "$_bm_dir/beacon-catch.asm" || { beacon_issue beacon-variant-edit "$_bm_name: display_strobe selector was not unique or did not change"; return 1; } ;;
    psg-missing)
      beacon_edit_exact_line "$_bm_dir/beacon-catch.asm" '        MVO   R2, PSG_AMP_C' '        B     input_saved' || { beacon_issue beacon-variant-edit "$_bm_name: score PSG write selector was not unique or did not change"; return 1; } ;;
    audio-silent)
      beacon_edit_after_label "$_bm_dir/beacon-catch.asm" 'score_tone_on:' '        MVII  #15, R2' '        CLRR  R2' || { beacon_issue beacon-variant-edit "$_bm_name: score_tone_on selector was not unique or did not change"; return 1; } ;;
    tone-disabled)
      beacon_edit_exact_line "$_bm_dir/beacon-catch.asm" '        MVII  #$0038, R0' '        MVII  #$003C, R0' || { beacon_issue beacon-variant-edit "$_bm_name: mixer selector was not unique or did not change"; return 1; } ;;
    *) beacon_issue beacon-variant-kind "unknown source variant $_bm_kind"; return 1 ;;
  esac
  beacon_build_source_variant "$_bm_name"
}

beacon_scenario_edit() {
  _be_name=$1; _be_old=$2; _be_new=$3; _be_dir="$tmp/beacon-$_be_name"
  [ "$(grep -Fxc "$_be_old" "$_be_dir/beacon-catch-objective.ivss" || true)" -eq 1 ] || return 1
  awk -v old="$_be_old" -v repl="$_be_new" '$0 == old { n++; print repl; next } { print } END { if (n != 1) exit 1 }' \
    "$_be_dir/beacon-catch-objective.ivss" > "$_be_dir/scenario.new" || return 1
  mv "$_be_dir/scenario.new" "$_be_dir/beacon-catch-objective.ivss" || return 1
  [ "$(grep -Fxc "$_be_new" "$_be_dir/beacon-catch-objective.ivss" || true)" -eq 1 ]
}

beacon_scenario_seed() {
  _bss_name=$1; _bss_dir=$(beacon_seed_variant "$_bss_name") || return 1
  cp "$scen/beacon-catch-objective.ivss" "$_bss_dir/beacon-catch-objective.ivss" || return 1
  printf '%s\n' "$_bss_dir"
}

beacon_assert_detail() {
  awk -v want="$2" '$1 == "assert" { n++; if (n == want) { body = $0; sub(/^assert /, "", body); printf "%d|%s\n", FNR, body; exit } }' "$1"
}

beacon_check_assertions() {
  _bc_name=$1; _bc_scenario=$2; _bc_target=$3; _bc_failids=$4
  _bc_expected="$tmp/beacon-$_bc_name.assertions"
  awk -v target="$_bc_target" -v fails="$_bc_failids" '
    BEGIN { nfail = split(fails, F, ","); for (i = 1; i <= nfail; i++) bad[F[i]] = 1 }
    $1 == "run-to" { step++; next }
    $1 == "assert" { n++; if (step <= target) print "step." step ".assert." n, (n in bad ? "fail" : "pass") }
  ' "$_bc_scenario" > "$_bc_expected"
  while read -r _bc_id _bc_want; do
    [ -n "$_bc_id" ] || continue
    _bc_key=$_bc_id
    _bc_count=$(awk -v k="$_bc_key" '$1 == k { n++ } END { print n + 0 }' "$tmp/runs/$_bc_name.out")
    _bc_got=$(awk -v k="$_bc_key" '$1 == k { print $2; exit }' "$tmp/runs/$_bc_name.out")
    if [ "$_bc_count" -ne 1 ] || [ "$_bc_got" != "$_bc_want" ]; then
      why assertion-reach "$_bc_name: $_bc_key occurs $_bc_count times with status '${_bc_got:-missing}', expected $_bc_want"
      return 1
    fi
  done < "$_bc_expected"
  return 0
}

beacon_run_variant() {
  _brv_name=$1; _brv_scenario=$2; _brv_content=$3; _brv_step=$4; _brv_failids=$5; _brv_detailid=$6
  _brv_spec=$(beacon_assert_detail "$_brv_scenario" "$_brv_detailid")
  _brv_line=${_brv_spec%%|*}; _brv_body=${_brv_spec#*|}
  if [ -z "$_brv_spec" ] || [ "$_brv_line" = "$_brv_spec" ]; then
    beacon_issue beacon-variant-assertion "$_brv_name: assertion $_brv_detailid is absent from its scenario"
    return 1
  fi
  _brv_pattern="assert=$_brv_detailid line=$_brv_line $_brv_body got *"
  run_one "$tmp" "beacon-$_brv_name" "$ivs_run" --content-dir "$_brv_content" "$_brv_scenario"
  _brv_result=0
  judge "beacon-$_brv_name" 10 guest-fail "$_brv_pattern" "" || _brv_result=1
  _brv_fullfails=
  _brv_oldifs=$IFS; IFS=,; set -f; set -- $_brv_failids; IFS=$_brv_oldifs; set +f
  for _brv_id do
    [ -n "$_brv_fullfails" ] && _brv_fullfails="$_brv_fullfails,"
    _brv_fullfails="$_brv_fullfails$_brv_step.$_brv_id"
  done
  check_fails "beacon-$_brv_name" "$_brv_fullfails" || _brv_result=1
  beacon_check_assertions "beacon-$_brv_name" "$_brv_scenario" "$_brv_step" "$_brv_failids" || _brv_result=1
  _brv_actual=$(awk '$1 ~ /^step[.][0-9]+[.]assert[.][0-9]+$/ && $2 == "fail" { split($1, P, "."); printf "%s%s.%s", (n++ ? "," : ""), P[2], P[4] }' "$tmp/runs/beacon-$_brv_name.out")
  printf '# -- beacon-stand-in %s: exit=%s outcome=%s detail=%s failures=%s\n' \
    "$_brv_name" "$rc" "$(rkey "$tmp/runs/beacon-$_brv_name.out" outcome)" \
    "$(rkey "$tmp/runs/beacon-$_brv_name.out" outcome.detail)" "${_brv_actual:-none}" >> "$tmp/beacon-comments"
  [ "$_brv_result" -eq 0 ]
}

beacon_case() {
  _beacon_case_ok=1
  : > "$tmp/beacon-comments"
  _bc_report="$tmp/runs/scen-beacon-catch-objective.out"
  _bc_events=$(awk '$1 == "input" { n++ } END { print n + 0 }' "$scen/beacon-catch-objective.ivss")
  [ "$_bc_events" -eq 4 ] || beacon_issue input-schedule-count "the frozen scenario has $_bc_events input rows, expected 4"
  beacon_report_pass positive-input beacon_input_fields "$_bc_report" "$_bc_events"
  beacon_report_pass positive-audio beacon_audio_samples "$_bc_report"
  printf '# -- beacon-observed input.events=%s input.consumed=%s output.audio.samples=%s\n' \
    "$(rkey "$_bc_report" input.events)" "$(rkey "$_bc_report" input.consumed)" "$(rkey "$_bc_report" output.audio.samples)" >> "$tmp/beacon-comments"

  _bc_dir=$(beacon_scenario_seed report-no-events) || { beacon_issue beacon-report-variant 'could not seed the missing-events report variant'; _beacon_case_ok=0; }
  if [ -n "$_bc_dir" ]; then
    awk '$1 != "input.events" { print }' "$_bc_report" > "$_bc_dir/report.raw"
    if beacon_reframe_report "$_bc_dir/report.raw" "$_bc_dir/report" && [ "$(grep -c '^input\.events ' "$_bc_dir/report" || true)" -eq 0 ]; then
      beacon_report_reject report-no-events input-events-missing beacon_input_fields "$_bc_dir/report" "$_bc_events"
    else
      beacon_issue beacon-report-variant 'the missing-input.events report edit was not uniquely applied and reframed'
    fi
  fi
  _bc_dir=$(beacon_scenario_seed report-consumed-three) || { beacon_issue beacon-report-variant 'could not seed the reduced-consumption report variant'; _beacon_case_ok=0; }
  if [ -n "$_bc_dir" ]; then
    awk '$1 == "input.consumed" { n++; print "input.consumed 3"; next } { print } END { if (n != 1) exit 1 }' \
      "$_bc_report" > "$_bc_dir/report.raw"
    if beacon_reframe_report "$_bc_dir/report.raw" "$_bc_dir/report" && [ "$(grep -c '^input\.consumed 3$' "$_bc_dir/report")" -eq 1 ]; then
      beacon_report_reject report-consumed-three input-consumed-mismatch beacon_input_fields "$_bc_dir/report" "$_bc_events"
    else
      beacon_issue beacon-report-variant 'the input.consumed=3 report edit was not uniquely applied and reframed'
    fi
  fi
  _bc_dir=$(beacon_scenario_seed report-zero-samples) || { beacon_issue beacon-report-variant 'could not seed the zero-samples report variant'; _beacon_case_ok=0; }
  if [ -n "$_bc_dir" ]; then
    awk '$1 == "output.audio.samples" { n++; print "output.audio.samples 0"; next } { print } END { if (n != 1) exit 1 }' \
      "$_bc_report" > "$_bc_dir/report.raw"
    if beacon_reframe_report "$_bc_dir/report.raw" "$_bc_dir/report" && [ "$(grep -c '^output\.audio\.samples 0$' "$_bc_dir/report")" -eq 1 ]; then
      beacon_report_reject report-zero-samples audio-samples-not-positive beacon_audio_samples "$_bc_dir/report"
    else
      beacon_issue beacon-report-variant 'the output.audio.samples=0 report edit was not uniquely applied and reframed'
    fi
  fi

  if beacon_make_source_variant input-ignored input-ignore; then
    beacon_run_variant input-ignored "$scen/beacon-catch-objective.ivss" "$tmp/beacon-input-ignored/content" 2 14 14 || beacon_issue beacon-variant "input-ignored did not fail only assertion 14 for the frozen lane-response reason"
  fi
  if beacon_make_source_variant progress-frozen progress-freeze; then
    beacon_run_variant progress-frozen "$scen/beacon-catch-objective.ivss" "$tmp/beacon-progress-frozen/content" 2 12 12 || beacon_issue beacon-variant "progress-frozen did not fail only assertion 12 at the first progress checkpoint"
  fi
  if beacon_make_source_variant beacon-frozen beacon-freeze; then
    beacon_run_variant beacon-frozen "$scen/beacon-catch-objective.ivss" "$tmp/beacon-beacon-frozen/content" 4 '27,28,30,31,32,33,35' 27 || beacon_issue beacon-variant 'beacon-frozen failure set differed from the frozen beacon/state/pixel/audio assertions'
  fi

  _bc_dir=$(beacon_scenario_seed title-wrong-color) || { beacon_issue beacon-scenario-variant 'could not seed the title IVSS variant'; _beacon_case_ok=0; }
  if [ -n "$_bc_dir" ]; then
    if beacon_scenario_edit title-wrong-color 'assert frame 7 pixel 120 16 == 3' 'assert frame 7 pixel 120 16 == 0'; then
      beacon_run_variant title-wrong-color "$tmp/beacon-title-wrong-color/beacon-catch-objective.ivss" "$tmp/beacon-title-wrong-color/content" 5 58 58 || beacon_issue beacon-variant 'title variant did not fail assertion 58 alone while score assertion 59 passed'
    else beacon_issue beacon-scenario-edit 'title assertion edit was not unique'; fi
  fi
  _bc_dir=$(beacon_scenario_seed score-wrong-color) || { beacon_issue beacon-scenario-variant 'could not seed the visible-score IVSS variant'; _beacon_case_ok=0; }
  if [ -n "$_bc_dir" ]; then
    if beacon_scenario_edit score-wrong-color 'assert frame 7 pixel 123 48 == 6' 'assert frame 7 pixel 123 48 == 0'; then
      beacon_run_variant score-wrong-color "$tmp/beacon-score-wrong-color/beacon-catch-objective.ivss" "$tmp/beacon-score-wrong-color/content" 5 59 59 || beacon_issue beacon-variant 'score variant did not fail assertion 59 alone while title assertion 58 passed'
    else beacon_issue beacon-scenario-edit 'score assertion edit was not unique'; fi
  fi

  if beacon_make_source_variant strobe-suppressed strobe; then
    beacon_run_variant strobe-suppressed "$scen/beacon-catch-objective.ivss" "$tmp/beacon-strobe-suppressed/content" 5 '54,55' 54 || beacon_issue beacon-variant 'strobe variant did not reject frame 6 display and marker while frame count passed'
  fi

  _bc_dir=$(beacon_scenario_seed mistimed-action) || { beacon_issue beacon-scenario-variant 'could not seed the mistimed-action IVSS variant'; _beacon_case_ok=0; }
  if [ -n "$_bc_dir" ]; then
    if beacon_scenario_edit mistimed-action 'input at_tick=160000 c0=0x0 c1=0x0' 'input at_tick=160000 c0=KEY_3+KEY_9 c1=0x0' &&
      beacon_edit_after_line "$_bc_dir/beacon-catch-objective.ivss" 'assert mem 02F1 == 0003' 'assert mem 02F2 == 00FF' 'assert mem 02F2 == 00DA' &&
      beacon_edit_after_line "$_bc_dir/beacon-catch-objective.ivss" 'assert mem 02F2 == 00DA' 'assert mem 02F9 == 0000' 'assert mem 02F9 == 0001'; then
      # Scratch state expectations track the derived combined key and guest-polled action count at S3.
      beacon_run_variant mistimed-action "$tmp/beacon-mistimed-action/beacon-catch-objective.ivss" "$tmp/beacon-mistimed-action/content" 4 '30,31,32,33' 30 || beacon_issue beacon-variant 'mistimed action did not preserve input consumption and fail only the score/audio assertions'
    else beacon_issue beacon-scenario-edit 'mistimed input event was not unique'; fi
  fi

  if beacon_make_source_variant psg-write-suppressed psg-missing; then
    beacon_run_variant psg-write-suppressed "$scen/beacon-catch-objective.ivss" "$tmp/beacon-psg-write-suppressed/content" 4 '31,32,33' 31 || beacon_issue beacon-variant 'PSG-write variant failed outside the frozen record/count/audio assertions'
  fi
  if beacon_make_source_variant silent-tone audio-silent; then
    beacon_run_variant silent-tone "$scen/beacon-catch-objective.ivss" "$tmp/beacon-silent-tone/content" 4 '32,33' 32 || beacon_issue beacon-variant 'silent-tone variant failed outside the frozen raw-level assertions'
  fi
  if beacon_make_source_variant tone-disabled tone-disabled; then
    _bc_dir=$(beacon_scenario_seed tone-disabled-expected-mixer) || { beacon_issue beacon-scenario-variant 'could not seed the tone-disabled IVSS expectation'; _beacon_case_ok=0; }
    if [ -n "$_bc_dir" ]; then
      if beacon_scenario_edit tone-disabled-expected-mixer 'assert psglog 0 addr=8 value=0038 source=cpu-write' 'assert psglog 0 addr=8 value=003C source=cpu-write'; then
        beacon_run_variant tone-disabled "$tmp/beacon-tone-disabled-expected-mixer/beacon-catch-objective.ivss" "$tmp/beacon-tone-disabled/content" 5 60 60 || beacon_issue beacon-variant 'tone-disabled variant did not fail only the final transition sample while preserving the amplitude pulse'
      else beacon_issue beacon-scenario-edit 'tone-disabled mixer-log expectation was not unique'; fi
    fi
  fi
  [ "$_beacon_case_ok" -eq 1 ]
}

# The Phase 43 objective shares the scenario loop's real positive report. Three source-only stand-ins then
# suppress response, rendered movement, or collision-to-score independently. All work is inside $tmp, and
# every run uses run_one's existing watchdog and judge's outcome/report contract.
mob_collision_issue() { printf '%s: %s\n' "$1" "$2" >> "$tmp/mob-findings"; _mob_case_ok=0; }

mob_collision_value() {
  _mc_report=$1; _mc_key=$2; _mc_want=$3
  _mc_count=$(awk -v k="$_mc_key" '$1 == k { n++ } END { print n + 0 }' "$_mc_report")
  _mc_got=$(rkey "$_mc_report" "$_mc_key")
  if [ "$_mc_count" -ne 1 ] || [ "$_mc_got" != "$_mc_want" ]; then
    mob_collision_issue report-value "$_mc_key occurs $_mc_count times with value '${_mc_got:-missing}', expected $_mc_want"
    return 1
  fi
}

mob_collision_statuses() {
  _ms_report=$1; _ms_scenario=$2; _ms_fail=${3:-}; _ms_fail_step=${4:-0}
  awk -v fail="$_ms_fail" -v fail_step="$_ms_fail_step" '
    $1 == "run-to" { step++; next }
    $1 == "assert" {
      assertion_index++
      key = "step." step ".assert." assertion_index
      if (fail == step "." assertion_index) status = "fail"
      else if (step > fail_step && fail != "") status = "not-run"
      else status = "pass"
      print key, status
    }
  ' "$_ms_scenario" | LC_ALL=C sort > "$tmp/mob-status-want"
  awk '
    $1 ~ /^step[.][0-9]+[.]assert[.][0-9]+$/ { if (seen[$1]++) duplicate=1; print $1, $2; n++ }
    END { if (duplicate || n == 0) exit 1 }
  ' "$_ms_report" | LC_ALL=C sort > "$tmp/mob-status-got" || {
    mob_collision_issue assertion-status "missing or duplicate assertion status in $_ms_report"
    return 1
  }
  if ! cmp -s "$tmp/mob-status-want" "$tmp/mob-status-got"; then
    mob_collision_issue assertion-status "assertion statuses differ from the complete expected set in $_ms_report"
    diff "$tmp/mob-status-want" "$tmp/mob-status-got" | sed -n '1,12p' >> "$tmp/mob-findings"
    _mob_case_ok=0
    return 1
  fi
}

mob_collision_schedule_matches() {
  _mcsm_file=${1:-$scen/mob-collision-objective.ivss}
  [ -f "$_mcsm_file" ] || return 1
  printf '%s\n' \
    'profile intv-2609-ntsc-family-p1' \
    'capture video 1 4' \
    'input at_tick=160000 c0=KEY_3 c1=0x0' \
    'input at_tick=220000 c0=0x0 c1=0x0' > "$tmp/mob-schedule-want"
  awk '$1 == "profile" || $1 == "capture" || $1 == "input" { print }' \
    "$_mcsm_file" > "$tmp/mob-schedule-got"
  cmp -s "$tmp/mob-schedule-want" "$tmp/mob-schedule-got"
}

mob_collision_schedule_mutation() {
  _mcsm_name=$1; _mcsm_old=$2; _mcsm_new=$3
  _mcsm_file="$tmp/mob-schedule-$_mcsm_name.ivss"
  cp "$scen/mob-collision-objective.ivss" "$_mcsm_file" || {
    mob_collision_issue schedule-control-copy "could not seed $_mcsm_name schedule mutation"; return 1; }
  mob_collision_edit_exact "$_mcsm_file" "$_mcsm_old" "$_mcsm_new" || {
    mob_collision_issue schedule-control-edit "$_mcsm_name schedule directive was not unique"; return 1; }
  if mob_collision_schedule_matches "$_mcsm_file"; then
    mob_collision_issue schedule-control "schedule predicate accepted the changed $_mcsm_name directive"
    return 1
  fi
}

mob_collision_schedule_controls() {
  _mcsc_ok=1
  if ! mob_collision_schedule_matches "$scen/mob-collision-objective.ivss"; then
    mob_collision_issue schedule-control-baseline 'canonical scenario schedule does not satisfy its own predicate'
    return 1
  fi
  mob_collision_schedule_mutation profile \
    'profile intv-2609-ntsc-family-p1' 'profile intv-2609-ntsc-family-p2' || _mcsc_ok=0
  mob_collision_schedule_mutation capture \
    'capture video 1 4' 'capture video 1 5' || _mcsc_ok=0
  mob_collision_schedule_mutation key-event \
    'input at_tick=160000 c0=KEY_3 c1=0x0' 'input at_tick=160001 c0=KEY_3 c1=0x0' || _mcsc_ok=0
  mob_collision_schedule_mutation neutral-event \
    'input at_tick=220000 c0=0x0 c1=0x0' 'input at_tick=220001 c0=0x0 c1=0x0' || _mcsc_ok=0
  [ "$_mcsc_ok" -eq 1 ]
}

mob_collision_positive_source() {
  printf '%s\n' \
    'mem 02F1 == 0002' 'mem 02F2 == 0000' 'mem 02F3 == 003C' 'mem 02F4 == 0000' 'mem 02F5 == 0000' \
    'frame 1 displayed == yes' 'frame 1 pixel 58 80 == 5' \
    'mem 02F1 == 0004' 'mem 02F2 == 0001' 'mem 02F3 == 002C' 'mem 02F4 == 0002' \
    'frame 3 displayed == yes' 'frame 3 pixel 42 80 == 5' 'frame 3 pixel 58 80 == 1' 'video count == 4' \
    'mem 02F1 == 0005' 'mem 02F2 == 0001' 'mem 02F3 == 002C' 'mem 02F4 == 0002' 'mem 02F5 == 0001' \
    'frame 4 displayed == yes' > "$tmp/mob-assertions-want"
  awk '$1 == "assert" { sub(/^assert /, ""); print }' "$scen/mob-collision-objective.ivss" > "$tmp/mob-assertions-got"
  if ! mob_collision_schedule_matches "$scen/mob-collision-objective.ivss"; then
    mob_collision_issue scenario-schedule 'profile, capture range, or exact input events differ from the frozen schedule'
    return 1
  fi
  if ! cmp -s "$tmp/mob-assertions-want" "$tmp/mob-assertions-got"; then
    mob_collision_issue scenario-predicates 'the 21 frozen objective assertions differ from the planned checkpoints'
    return 1
  fi
}

mob_collision_seed() {
  _mcs_name=$1; _mcs_dir="$tmp/mob-$_mcs_name"
  mkdir -p "$_mcs_dir/content" || return 1
  cp "$content/boot-stub-2.exec" "$_mcs_dir/content/boot-stub-2.exec" || return 1
  cp "$root/fixtures/FX-mob-collision-objective-1/mob-collision-objective.asm" "$_mcs_dir/mob-collision-objective.asm" || return 1
  printf '%s\n' "$_mcs_dir"
}

mob_collision_edit_exact() {
  _mce_file=$1; _mce_old=$2; _mce_new=$3
  [ "$(grep -Fxc "$_mce_old" "$_mce_file" || true)" -eq 1 ] || return 1
  awk -v old="$_mce_old" -v repl="$_mce_new" '$0 == old { n++; print repl; next } { print } END { if (n != 1) exit 1 }' \
    "$_mce_file" > "$_mce_file.new" || { rm -f "$_mce_file.new"; return 1; }
  mv "$_mce_file.new" "$_mce_file" || return 1
  [ "$(grep -Fxc "$_mce_new" "$_mce_file" || true)" -eq 1 ]
}

mob_collision_build_variant() {
  _mcb_name=$1; _mcb_kind=$2; _mcb_dir="$tmp/mob-$_mcb_name"
  _mcb_src="$_mcb_dir/mob-collision-objective.asm"
  if [ -z "$asm" ] || [ ! -x "$asm" ]; then
    mob_collision_issue assembler-missing 'the existing ivs_asm target path is unavailable'
    return 1
  fi
  case $_mcb_kind in
    response)
      mob_collision_edit_exact "$_mcb_src" 'store_input_response: MVO   R2, V_INPUT' 'store_input_response: MVO   R2, V_SCRATCH' || {
        mob_collision_issue stand-in-edit 'store_input_response anchor was absent, duplicated, or unchanged'; return 1; } ;;
    rendering)
      [ "$(grep -Fxc 'render_mob1_move: SDBD' "$_mcb_src" || true)" -eq 1 ] &&
        mob_collision_edit_exact "$_mcb_src" '        MVII  #$032C, R0' '        MVII  #$012C, R0' || {
          mob_collision_issue stand-in-edit 'render_mob1_move X-word anchor was absent, duplicated, or unchanged'; return 1; } ;;
    score)
      mob_collision_edit_exact "$_mcb_src" 'collision_to_score: B score_transition' 'collision_to_score: B clear_collision' || {
        mob_collision_issue stand-in-edit 'collision_to_score branch anchor was absent, duplicated, or unchanged'; return 1; } ;;
    *) mob_collision_issue stand-in-kind "unknown source stand-in $_mcb_kind"; return 1 ;;
  esac
  if ! (cd "$_mcb_dir" && "$asm" mob-collision-objective.asm mob-collision-objective.listing.txt) 2> "$_mcb_dir/asm.err"; then
    mob_collision_issue stand-in-assembly "$_mcb_name: $(sed -n '1p' "$_mcb_dir/asm.err")"
    return 1
  fi
  if ! "$pack" --ivsc "$_mcb_dir/mob-collision-objective.listing.txt" "$_mcb_dir/content/mob-collision-objective.ivsc" 2> "$_mcb_dir/pack.err"; then
    mob_collision_issue stand-in-pack "$_mcb_name: $(sed -n '1p' "$_mcb_dir/pack.err")"
    return 1
  fi
  if cmp -s "$_mcb_dir/content/mob-collision-objective.ivsc" "$content/mob-collision-objective.ivsc"; then
    mob_collision_issue stand-in-unchanged "$_mcb_name produced unchanged IVSC bytes"
    return 1
  fi
}

mob_collision_run_variant() {
  _mrv_name=$1; _mrv_step=$2; _mrv_assert=$3; _mrv_expected_body=$4; _mrv_got=$5; _mrv_frames=$6
  _mrv_spec=$(awk -v want="$_mrv_assert" '$1 == "assert" { n++; if (n == want) { body=$0; sub(/^assert /, "", body); printf "%d|%s\n", FNR, body; exit } }' "$scen/mob-collision-objective.ivss")
  _mrv_line=${_mrv_spec%%|*}; _mrv_body=${_mrv_spec#*|}
  if [ -z "$_mrv_spec" ] || [ "$_mrv_line" = "$_mrv_spec" ] || [ "$_mrv_body" != "$_mrv_expected_body" ]; then
    mob_collision_issue stand-in-assertion "$_mrv_name does not target its frozen assertion $_mrv_step.$_mrv_assert"
    return 1
  fi
  _mrv_report="$tmp/runs/mob-$_mrv_name.out"
  run_one "$tmp" "mob-$_mrv_name" "$ivs_run" --content-dir "$tmp/mob-$_mrv_name/content" "$scen/mob-collision-objective.ivss"
  : > "$tmp/why"
  if ! judge "mob-$_mrv_name" 10 guest-fail "assert=$_mrv_assert line=$_mrv_line $_mrv_body got $_mrv_got" ""; then
    cat "$tmp/why" >> "$tmp/mob-findings"
    _mob_case_ok=0
  fi
  : > "$tmp/why"
  if ! check_fails "mob-$_mrv_name" "$_mrv_step.$_mrv_assert"; then
    cat "$tmp/why" >> "$tmp/mob-findings"
    _mob_case_ok=0
  fi
  [ -s "$_mrv_report" ] || { mob_collision_issue stand-in-report "$_mrv_name produced no report"; return 1; }
  mob_collision_statuses "$_mrv_report" "$scen/mob-collision-objective.ivss" "$_mrv_step.$_mrv_assert" "$_mrv_step" || true
  mob_collision_value "$_mrv_report" outcome guest-fail || true
  mob_collision_value "$_mrv_report" exit.code 10 || true
  mob_collision_value "$_mrv_report" input.events 2 || true
  mob_collision_value "$_mrv_report" input.consumed 2 || true
  mob_collision_value "$_mrv_report" output.video.frames "$_mrv_frames" || true
  if [ "$_mrv_step" -eq 2 ]; then
    mob_collision_value "$_mrv_report" step.2.target_ticks 260000 || true
  else
    mob_collision_value "$_mrv_report" step.3.target_ticks 320000 || true
  fi
  _mrv_detail=$(rkey "$_mrv_report" outcome.detail)
  printf '# -- mob-collision %s fail=%s.%s got=%s frames=%s detail=%s\n' \
    "$_mrv_name" "$_mrv_step" "$_mrv_assert" "$_mrv_got" "$_mrv_frames" "$_mrv_detail" >> "$tmp/mob-comments"
}

mob_collision_case() {
  _mob_case_ok=1
  : > "$tmp/mob-findings"
  : > "$tmp/mob-comments"
  _mcc_report="$tmp/runs/scen-mob-collision-objective.out"
  [ -s "$_mcc_report" ] || mob_collision_issue positive-report 'normal scenario loop did not retain its positive run'
  mob_collision_schedule_controls || true
  mob_collision_positive_source || true
  mob_collision_statuses "$_mcc_report" "$scen/mob-collision-objective.ivss" || true
  mob_collision_value "$_mcc_report" outcome pass || true
  mob_collision_value "$_mcc_report" exit.code 0 || true
  mob_collision_value "$_mcc_report" input.events 2 || true
  mob_collision_value "$_mcc_report" input.consumed 2 || true
  mob_collision_value "$_mcc_report" output.video.frames 5 || true
  mob_collision_value "$_mcc_report" step.1.target_ticks 150000 || true
  mob_collision_value "$_mcc_report" step.2.target_ticks 260000 || true
  mob_collision_value "$_mcc_report" step.3.target_ticks 320000 || true
  mob_collision_value "$_mcc_report" step.1.assert.1 pass || true
  mob_collision_value "$_mcc_report" step.1.assert.2 pass || true
  mob_collision_value "$_mcc_report" step.1.assert.3 pass || true
  mob_collision_value "$_mcc_report" step.1.assert.4 pass || true
  mob_collision_value "$_mcc_report" step.1.assert.5 pass || true
  mob_collision_value "$_mcc_report" step.1.assert.6 pass || true
  mob_collision_value "$_mcc_report" step.1.assert.7 pass || true
  mob_collision_value "$_mcc_report" step.2.assert.8 pass || true
  mob_collision_value "$_mcc_report" step.2.assert.9 pass || true
  mob_collision_value "$_mcc_report" step.2.assert.10 pass || true
  mob_collision_value "$_mcc_report" step.2.assert.11 pass || true
  mob_collision_value "$_mcc_report" step.2.assert.12 pass || true
  mob_collision_value "$_mcc_report" step.2.assert.13 pass || true
  mob_collision_value "$_mcc_report" step.2.assert.14 pass || true
  mob_collision_value "$_mcc_report" step.2.assert.15 pass || true
  mob_collision_value "$_mcc_report" step.3.assert.16 pass || true
  mob_collision_value "$_mcc_report" step.3.assert.17 pass || true
  mob_collision_value "$_mcc_report" step.3.assert.18 pass || true
  mob_collision_value "$_mcc_report" step.3.assert.19 pass || true
  mob_collision_value "$_mcc_report" step.3.assert.20 pass || true
  mob_collision_value "$_mcc_report" step.3.assert.21 pass || true
  printf '# -- mob-collision input.events=%s input.consumed=%s V_INPUT@150000=0 V_INPUT@260000=1\n' \
    "$(rkey "$_mcc_report" input.events)" "$(rkey "$_mcc_report" input.consumed)" >> "$tmp/mob-comments"
  printf '# -- mob-collision V_MOB1_X@150000=60 V_MOB1_X@260000=44 frame.1.pixel.58.80=5 frame.3.pixel.42.80=5 frame.3.pixel.58.80=1 video.frames=%s\n' \
    "$(rkey "$_mcc_report" output.video.frames)" >> "$tmp/mob-comments"
  printf '# -- mob-collision checkpoints V_COLLISION@150000=0 V_COLLISION@260000=2 V_SCORE@150000=0 V_SCORE@320000=1\n' >> "$tmp/mob-comments"

  for _mcc_name in response-suppressed rendering-suppressed score-suppressed; do
    case $_mcc_name in
      response-suppressed) _mcc_kind=response; _mcc_step=2; _mcc_assert=9; _mcc_body='mem 02F2 == 0001'; _mcc_got=0000; _mcc_frames=4 ;;
      rendering-suppressed) _mcc_kind=rendering; _mcc_step=2; _mcc_assert=13; _mcc_body='frame 3 pixel 42 80 == 5'; _mcc_got=1; _mcc_frames=4 ;;
      score-suppressed) _mcc_kind=score; _mcc_step=3; _mcc_assert=20; _mcc_body='mem 02F5 == 0001'; _mcc_got=0000; _mcc_frames=5 ;;
    esac
    _mcc_dir=$(mob_collision_seed "$_mcc_name") || { mob_collision_issue stand-in-content "could not seed $_mcc_name"; continue; }
    if mob_collision_build_variant "$_mcc_name" "$_mcc_kind"; then
      mob_collision_run_variant "$_mcc_name" "$_mcc_step" "$_mcc_assert" "$_mcc_body" "$_mcc_got" "$_mcc_frames" || true
    fi
  done
  [ ! -s "$tmp/mob-findings" ] || cat "$tmp/mob-findings" >> "$tmp/why"
  [ "$_mob_case_ok" -eq 1 ]
}

# Scenario cases.
while read -r id x oc class skip args rest; do
  case $id in '' | '#'*) continue ;; esac
  ok=1
  : > "$tmp/why"
  if [ -n "$rest" ] || [ -z "$args" ]; then
    ok=0; why inventory "not six columns"
  fi
  case $class in deterministic | host-dependent) ;; *) ok=0; why inventory "class '$class'" ;; esac
  case $skip in run | skip-ok | release-only) ;; *) ok=0; why inventory "skip '$skip'" ;; esac
  [ -f "$scen/$id.ivss" ] || { ok=0; why inventory "no scenario file data/scenarios/$id.ivss"; }
  # The two-mode switch (plan 09-01, D-09, A-03), the shape of mutant_case (plan 08-lever2, D-40): a column-5
  # `release-only` scenario runs on the Release preset and is judged statically on any other, with the same id and
  # an ordinary ok line on both. Every demo-lamp-tone scenario is additionally held to the frozen derivation
  # whether it runs or not, so the oracle is enforced on the Release preset too.
  if [ "$ok" -eq 1 ]; then
    scen_static_now=0
    if [ "$skip" = release-only ]; then
      if [ "$config" = Release ]; then
        scen_full=$((scen_full + 1))
      else
        scen_static=$((scen_static + 1))
        scen_static_now=1
      fi
    fi
    if [ "$scen_static_now" -eq 1 ]; then
      static_scenario "$id" || ok=0
    else
      check_scenario "$ivs_run" "scen-$id" "$id" "$x" "$oc" "$args" || ok=0
      if [ "$id" = beacon-catch-objective ]; then beacon_case || ok=0; fi
      case $id in
        demo-lamp-tone-*) derivation_equal "$id" "$scen/$id.ivss" || ok=0 ;;
      esac
      if [ -n "$rep_dir" ] && [ -s "$tmp/runs/scen-$id.out" ]; then
        cp "$tmp/runs/scen-$id.out" "$rep_dir/$id.report" || { printf '# cannot write %s\n' "$rep_dir/$id.report" >&2; exit 1; }
      fi
    fi
  fi
  if [ "$skip" = skip-ok ]; then
    result "runner-process.scenario.$id" "$id: needs operator content (ended $oc, exit $x, as expected)"
  else
    result "runner-process.scenario.$id"
  fi
  if [ "$id" = beacon-catch-objective ]; then cat "$tmp/beacon-comments" >> "$tmp/results"; fi
done < "$inv"

# The objective-specific judge runs once after the ordinary scenario loop so it can inspect that loop's positive report.
ok=1
: > "$tmp/why"
mob_collision_case || ok=0
result "runner-process.judge.mob-collision-objective"
cat "$tmp/mob-comments" >> "$tmp/results"

# patch_args <addr list> <word list>: one `--patch ADDR=HEX` per element of the two comma-joined lists (a single word is a list of
# one; tokens hold only hex digits, so the unquoted use of the output in run_mutant splits it safely).
patch_args() {
  awk -v a="$1" -v w="$2" 'BEGIN { n = split(a, A, ","); split(w, W, ","); for (i = 1; i <= n; i++) printf "--patch %s=%s ", A[i], W[i] }'
}

# run_mutant <id> <listing> <cart file name> <scenario id> <addr> <to> <exit> <outcome> <detail pattern> [stub]:
# rebuilds the cartridge from <listing> in a fresh directory with the words patched, runs the
# scenario against it and judges the stated exit code, outcome and detail. Sets $ok and $ran (1 once
# the scenario was run), adds to $tmp/why. With a tenth argument `stub` <listing> is the listing of the
# boot stub contract 2 and the patched image is boot-stub-2.exec, rebuilt with `ivs_pack --exec` (plan
# 07-08, A-14, A-17), while the cartridge <cart file name> stays the unpatched copy; otherwise the
# cartridge is rebuilt and boot-stub-2.exec is the unpatched copy (the directory always holds both stubs).
run_mutant() {
  _mid=$1; _ml=$2; _mc=$3; _ms=$4; _ma=$5; _mw=$6; _mx=$7; _mo=$8; _mp=$9
  ran=0
  if [ "${10:-cart}" = stub ]; then
    _mimg=boot-stub-2.exec; _mflag=--exec; _mkeep=$_mc
  else
    _mimg=$_mc; _mflag=--ivsc; _mkeep=boot-stub-2.exec
  fi
  md="$tmp/mut-$_mid"
  if ! mkdir "$md" || ! cp "$content/boot-stub.exec" "$md/boot-stub.exec" || ! cp "$content/$_mkeep" "$md/$_mkeep"; then
    ok=0; why temp "cannot prepare $md"
  elif ! "$pack" "$_mflag" "$_ml" "$md/$_mimg" $(patch_args "$_ma" "$_mw") > "$tmp/why.pack" 2>&1; then
    ok=0; why pack "ivs_pack --patch $_ma=$_mw failed: $(cat "$tmp/why.pack")"
  elif cmp -s "$md/$_mimg" "$content/$_mimg"; then
    ok=0; why pack "the patch $_ma=$_mw leaves the image unchanged"
  else
    run_one "$tmp" "mut-$_mid" "$ivs_run" --content-dir "$md" "$scen/$_ms.ivss"
    ran=1
    judge "mut-$_mid" "$_mx" "$_mo" "$_mp" "" || ok=0
  fi
}

# patch_changes_image <id> <listing> <image file name> <addr list> <word list> [stub]: the static half of run_mutant (plan 08-07, moved here
# and generalised by plan 08-lever2): builds the patched image in a fresh directory, with `ivs_pack --ivsc` or, with a sixth argument `stub`,
# `ivs_pack --exec`, and requires it to differ from the unpatched copy in the content dir; nothing is run. Sets $ok, adds to $tmp/why.
patch_changes_image() {
  _pd="$tmp/mutstat-$1"
  if [ "${6:-cart}" = stub ]; then _pf=--exec; else _pf=--ivsc; fi
  if ! mkdir "$_pd"; then
    ok=0; why temp "cannot prepare $_pd"
  elif ! "$pack" "$_pf" "$2" "$_pd/$3" $(patch_args "$4" "$5") > "$tmp/why.pack" 2>&1; then
    ok=0; why pack "ivs_pack --patch $4=$5 failed: $(cat "$tmp/why.pack")"
  elif cmp -s "$_pd/$3" "$content/$3"; then
    ok=0; why pack "the patch $4=$5 leaves the image unchanged"
  fi
}

# mutant_case <id> <listing> <cart file name> <scenario id> <addr list> <to list> <exit> <outcome> <detail pattern> [stub] (plan 08-lever2, D-40):
# the arguments of run_mutant, and the one place that decides what a row of any mutant inventory costs. With the build configuration Release
# (the fifth argument of this script) it is run_mutant: the full run and the judgement of outcome, exit code and detail. In any other
# configuration (the sanitized Debug preset) it is the static judgement, which runs nothing: the scenario file exists, the stated outcome
# and exit code are a pair of runner-outcomes.ids, the assert that the first clause names (the detail pattern of a guest-fail row, cut to
# `assert <text>` without its ` got <value>`) is a line of the scenario file, and the patch builds and changes the image. The caller has
# already judged the inventory form, the from words and the list lengths. Sets $ok, $ran (1 only after a run) and the counters of the
# diagnostic line at the end of the output.
mut_full=0
mut_static=0
mutant_case() {
  if [ "$config" = Release ]; then
    mut_full=$((mut_full + 1))
    run_mutant "$@"
    return 0
  fi
  mut_static=$((mut_static + 1))
  ran=0
  _cmi=$1; _cml=$2; _cmc=$3; _cms=$4; _cma=$5; _cmw=$6; _cmx=$7; _cmo=$8; _cmp=$9
  if [ "${10:-cart}" = stub ]; then _cmimg=boot-stub-2.exec; _cmk=stub; else _cmimg=$_cmc; _cmk=cart; fi
  if [ ! -f "$scen/$_cms.ivss" ]; then
    ok=0; why inventory "no scenario file data/scenarios/$_cms.ivss"
  elif ! grep -q -x -F -e "$_cmo $_cmx" "$tmp/pairs"; then
    ok=0; why inventory "outcome '$_cmo' with exit '$_cmx' is no pair of runner-outcomes.ids"
  else
    case $_cmp in
      'assert=* line=* '*)
        _cmt=${_cmp#'assert=* line=* '}
        _cmt=${_cmt% got *}
        if ! grep -q -x -F -e "assert $_cmt" "$scen/$_cms.ivss"; then
          ok=0; why clause "the scenario $_cms has no line 'assert $_cmt'"
        fi ;;
    esac
    if [ "$ok" -eq 1 ]; then patch_changes_image "$_cmi" "$_cml" "$_cmimg" "$_cma" "$_cmw" "$_cmk"; fi
  fi
}

# Program mutations (D-32): per line `<ID> <addr> <word> <clause>` of
# data/expected/diag-mutations.ids, the diagnostic patched at <addr> (whose listing row must be
# the <from> of <from>-<to>) must end guest-fail naming <clause>.
muts="$root/data/expected/diag-mutations.ids"
while read -r mid addr word clause; do
  case $mid in '' | '#'*) continue ;; esac
  ok=1
  : > "$tmp/why"
  from=${mid%%-*}
  # The ROW field follows the HEX4 word and the BITS groups (10 binary digits in total).
  row=$(awk -v a="$addr" '!/^#/ && $1 == a { d = 0; i = 3; while (d < 10 && i <= NF) { d += length($i); i++ } print $i; exit }' "$listing")
  if [ -z "$clause" ]; then
    ok=0; why inventory "not <ID> <addr> <word> <clause>"
  elif [ "$row" != "$from" ]; then
    ok=0; why listing "row at $addr is '$row', expected '$from'"
  else
    mutant_case "$mid" "$listing" diag-cpu-1.ivsc diag-boot-pass "$addr" "$word" 10 guest-fail "assert=* line=* $clause got *"
  fi
  result "runner-process.mutant.$mid"
done < "$muts"

# Program mutations of the second diagnostic (plan 05-11, D-24, V-10): per line
# `<ID> <addr> <from> <to> <clause> <outcome> <exit>` of data/expected/diag-mutations-ctrl-psg.ids; the
# word at <addr> of the unpatched listing (ivs_pack --dump-words, `ADDR WORD` lines) must be <from>.
listing2="$root/fixtures/FX-diag-ctrl-psg-1/diag-ctrl-psg-1.listing.txt"
muts2="$root/data/expected/diag-mutations-ctrl-psg.ids"
"$pack" --dump-words "$listing2" > "$tmp/words2" 2> /dev/null || : > "$tmp/words2"
while read -r mid addr from to rest; do
  case $mid in '' | '#'*) continue ;; esac
  ok=1
  : > "$tmp/why"
  # The last two fields are the outcome and the exit code; the clause is what lies between.
  mx=${rest##* }
  rest=${rest% *}
  mo=${rest##* }
  clause=${rest% *}
  have=$(awk -v a="$addr" '$1 == a { print $2; exit }' "$tmp/words2")
  if [ -z "$mx" ] || [ -z "$mo" ] || [ -z "$clause" ] || [ "$clause" = "$rest" ]; then
    ok=0; why inventory "not <ID> <addr> <from> <to> <clause> <outcome> <exit>"
  elif [ "$have" != "$from" ]; then
    ok=0; why listing "the word at $addr is '$have', expected from '$from'"
  else
    case $mo in
      guest-fail) mp="assert=* line=* $clause got *" ;;
      timeout) mp="budget step=* line=* expected=halted got=target" ;;
      pass) mp=- ;;
      *) mp=; ok=0; why inventory "outcome '$mo' is not guest-fail, timeout or pass" ;;
    esac
    [ "$ok" -eq 1 ] && mutant_case "$mid" "$listing2" diag-ctrl-psg-1.ivsc diag-ctrl-psg-pass "$addr" "$to" "$mx" "$mo" "$mp"
  fi
  result "runner-process.mutant.$mid"
done < "$muts2"

# Program mutations of the third diagnostic (plan 06-13, D-20, V6-9, V6-12): per line
# `<ID> <scenario> <addr list> <from list> <to list> <clause> <outcome> <exit>` of data/expected/diag-mutations-stic.ids (the lists are
# comma-joined); the word at each <addr> of the unpatched listing (ivs_pack --dump-words) must be its <from>, and the stated outcome
# (guest-fail 10, timeout 11 or pass 0) of the named scenario is judged.
listing3="$root/fixtures/FX-diag-stic-1/diag-stic-1.listing.txt"
muts3="$root/data/expected/diag-mutations-stic.ids"
"$pack" --dump-words "$listing3" > "$tmp/words3" 2> /dev/null || : > "$tmp/words3"
while read -r mid scn addrs froms tos rest; do
  case $mid in '' | '#'*) continue ;; esac
  ok=1
  : > "$tmp/why"
  mx=${rest##* }
  rest=${rest% *}
  mo=${rest##* }
  clause=${rest% *}
  # each address word of the unpatched listing equals its from word, and the three lists have one length
  bad=$(awk -v a="$addrs" -v f="$froms" -v t="$tos" '
    NR == FNR { w[$1] = $2; next }
    END {
      na = split(a, A, ","); nf = split(f, F, ","); nt = split(t, T, ",")
      if (na != nf || na != nt) { print "lists of different lengths"; exit }
      for (i = 1; i <= na; i++) if (w[A[i]] != F[i]) print "the word at " A[i] " is " w[A[i]] ", expected from " F[i]
    }' "$tmp/words3" /dev/null)
  if [ -z "$mx" ] || [ -z "$mo" ] || [ -z "$clause" ] || [ "$clause" = "$rest" ]; then
    ok=0; why inventory "not <ID> <scenario> <addr list> <from list> <to list> <clause> <outcome> <exit>"
  elif [ ! -f "$scen/$scn.ivss" ]; then
    ok=0; why inventory "no scenario file data/scenarios/$scn.ivss"
  elif [ -n "$bad" ]; then
    ok=0; why listing "$bad"
  else
    case $mo in
      guest-fail) mp="assert=* line=* $clause got *" ;;
      timeout) mp="budget step=* line=* expected=halted got=target" ;;
      pass) mp=- ;;
      *) mp=; ok=0; why inventory "outcome '$mo' is not guest-fail, timeout or pass" ;;
    esac
    [ "$ok" -eq 1 ] && mutant_case "$mid" "$listing3" diag-stic-1.ivsc "$scn" "$addrs" "$tos" "$mx" "$mo" "$mp"
  fi
  result "runner-process.mutant.$mid"
done < "$muts3"

# Program mutations of the display-off GRAM witness (plan 60-02, GRAM-02, D60-03, T-60-04): per line
# `<ID> <scenario> <addr list> <from list> <to list> <clause> <outcome> <exit>` of data/expected/diag-mutations-gram.ids (the lists are
# comma-joined); the word at each <addr> of the unpatched listing (ivs_pack --dump-words) must be its <from>, and the stated outcome
# (guest-fail 10, timeout 11 or pass 0) of the named scenario is judged. All three rows are keyed to the 60-01 Exit A determination: the
# split-gate drop dominates the store/backing layer, so each first fails `mem 38D0 == 0080`; on Exit B (a landing core after the Phase 61
# fix) they discriminate `mem 38D0 == 0080`, `frame 1 displayed == yes` and `frame 1 pixel 0 0 == 1` (GRAM-05).
listing5="$root/fixtures/FX-diag-gram-1/diag-gram-1.listing.txt"
muts5="$root/data/expected/diag-mutations-gram.ids"
"$pack" --dump-words "$listing5" > "$tmp/words5" 2> /dev/null || : > "$tmp/words5"
while read -r mid scn addrs froms tos rest; do
  case $mid in '' | '#'*) continue ;; esac
  ok=1
  : > "$tmp/why"
  mx=${rest##* }
  rest=${rest% *}
  mo=${rest##* }
  clause=${rest% *}
  # each address word of the unpatched listing equals its from word, and the three lists have one length
  bad=$(awk -v a="$addrs" -v f="$froms" -v t="$tos" '
    NR == FNR { w[$1] = $2; next }
    END {
      na = split(a, A, ","); nf = split(f, F, ","); nt = split(t, T, ",")
      if (na != nf || na != nt) { print "lists of different lengths"; exit }
      for (i = 1; i <= na; i++) if (w[A[i]] != F[i]) print "the word at " A[i] " is " w[A[i]] ", expected from " F[i]
    }' "$tmp/words5" /dev/null)
  if [ -z "$mx" ] || [ -z "$mo" ] || [ -z "$clause" ] || [ "$clause" = "$rest" ]; then
    ok=0; why inventory "not <ID> <scenario> <addr list> <from list> <to list> <clause> <outcome> <exit>"
  elif [ ! -f "$scen/$scn.ivss" ]; then
    ok=0; why inventory "no scenario file data/scenarios/$scn.ivss"
  elif [ -n "$bad" ]; then
    ok=0; why listing "$bad"
  else
    case $mo in
      guest-fail) mp="assert=* line=* $clause got *" ;;
      timeout) mp="budget step=* line=* expected=halted got=target" ;;
      pass) mp=- ;;
      *) mp=; ok=0; why inventory "outcome '$mo' is not guest-fail, timeout or pass" ;;
    esac
    [ "$ok" -eq 1 ] && mutant_case "$mid" "$listing5" diag-gram-1.ivsc "$scn" "$addrs" "$tos" "$mx" "$mo" "$mp"
  fi
  result "runner-process.mutant.$mid"
done < "$muts5"

# Program mutations of the first original program (plan 07-08, D-25, D-10, D-13, A-14, A-17): per line
# `<ID> <scenario> <addr list> <from list> <to list> <clause> <outcome> <exit> [fails=<k.j,...>]` of data/expected/diag-mutations-scn.ids
# (the lists are comma-joined). The word at each <addr> of the unpatched listing (ivs_pack --dump-words) must be its <from>: of the Lamp Tone
# listing for a program address, of the boot stub contract 2 listing when every address lies in the stub window 1000-101F (a row with
# addresses in both is an inventory finding). The stated outcome (guest-fail 10, timeout 11 or pass 0) of the named scenario is judged
# against outcome.detail; with `fails=` the complete set of failing asserts is judged too (check_fails).
listing4="$root/fixtures/FX-demo-lamp-tone-1/lamp-tone.listing.txt"
listing4s="$root/fixtures/FX-boot-stub-2/boot-stub-2.listing.txt"
muts4="$root/data/expected/diag-mutations-scn.ids"
"$pack" --dump-words "$listing4" > "$tmp/words4" 2> /dev/null || : > "$tmp/words4"
"$pack" --dump-words "$listing4s" > "$tmp/words4s" 2> /dev/null || : > "$tmp/words4s"
while read -r mid scn addrs froms tos rest; do
  case $mid in '' | '#'*) continue ;; esac
  ok=1
  ran=0
  : > "$tmp/why"
  fails=
  case ${rest##* } in
    fails=*) fails=${rest##* }; rest=${rest% *}; fails=${fails#fails=} ;;
  esac
  mx=${rest##* }
  rest=${rest% *}
  mo=${rest##* }
  clause=${rest% *}
  # the image the row patches: stub when every address lies in 1000-101F, cart when none does, mixed otherwise
  win=$(awk -v a="$addrs" 'BEGIN { n = split(a, A, ","); s = 0; c = 0
    for (i = 1; i <= n; i++) { if (A[i] >= "1000" && A[i] <= "101F") s++; else c++ }
    print (s > 0 && c > 0) ? "mixed" : ((s > 0) ? "stub" : "cart") }')
  if [ "$win" = stub ]; then wfile="$tmp/words4s"; else wfile="$tmp/words4"; fi
  # each address word of the unpatched listing equals its from word, and the three lists have one length
  bad=$(awk -v a="$addrs" -v f="$froms" -v t="$tos" '
    NR == FNR { w[$1] = $2; next }
    END {
      na = split(a, A, ","); nf = split(f, F, ","); nt = split(t, T, ",")
      if (na != nf || na != nt) { print "lists of different lengths"; exit }
      for (i = 1; i <= na; i++) if (w[A[i]] != F[i]) print "the word at " A[i] " is " w[A[i]] ", expected from " F[i]
    }' "$wfile" /dev/null)
  fbad=$(printf '%s\n' "$fails" | awk 'NF && $0 !~ /^[0-9]+[.][0-9]+(,[0-9]+[.][0-9]+)*$/ { print "bad" }')
  if [ -z "$mx" ] || [ -z "$mo" ] || [ -z "$clause" ] || [ "$clause" = "$rest" ]; then
    ok=0; why inventory "not <ID> <scenario> <addr list> <from list> <to list> <clause> <outcome> <exit> [fails=<k.j,...>]"
  elif [ ! -f "$scen/$scn.ivss" ]; then
    ok=0; why inventory "no scenario file data/scenarios/$scn.ivss"
  elif [ -n "$fbad" ]; then
    ok=0; why inventory "fails=$fails is not a comma-joined list of <step>.<assert>"
  elif [ -n "$fails" ] && [ "$mo" != guest-fail ]; then
    ok=0; why inventory "fails= needs the outcome guest-fail"
  elif [ "$win" = mixed ]; then
    ok=0; why inventory "addresses $addrs lie in both the boot stub window 1000-101F and the program"
  elif [ -n "$bad" ]; then
    ok=0; why listing "$bad"
  else
    case $mo in
      guest-fail)
        case $clause in
          'stop '*) mp=$clause ;;
          *' got '*) mp="assert=* line=* $clause" ;;
          *) mp="assert=* line=* $clause got *" ;;
        esac ;;
      timeout) mp="budget step=* line=* expected=halted got=target" ;;
      pass) mp=- ;;
      *) mp=; ok=0; why inventory "outcome '$mo' is not guest-fail, timeout or pass" ;;
    esac
    if [ "$ok" -eq 1 ]; then
      if [ "$win" = stub ]; then
        mutant_case "$mid" "$listing4s" lamp-tone.ivsc "$scn" "$addrs" "$tos" "$mx" "$mo" "$mp" stub
      else
        mutant_case "$mid" "$listing4" lamp-tone.ivsc "$scn" "$addrs" "$tos" "$mx" "$mo" "$mp"
      fi
      if [ "$ran" -eq 1 ] && [ -n "$fails" ]; then check_fails "mut-$mid" "$fails" || ok=0; fi
    fi
  fi
  result "runner-process.mutant.$mid"
done < "$muts4"

# Program mutations of the second original program (plan 08-07, D-10, D-37, D-40): per line
# `<ID> <scenario> <addr list> <from list> <to list> <clause> <outcome> <exit> [fails=<k.j,...>]` of data/expected/diag-mutations-stic2.ids, the
# grammar of the scn inventory above (a sibling loop of it). The word at each <addr> of the unpatched listing of ivs-diag-stic-2
# (ivs_pack --dump-words) must be its <from>. When the fifth argument of this script, the build configuration, is Release the row is run and
# judged like a scn row (outcome and exit code of the named scenario against outcome.detail, then with `fails=` the complete set of failing
# asserts, check_fails). In any other configuration the row is judged statically by mutant_case (the checks above plus patch_changes_image)
# and reported ok without running the scenario; the ids and their number are the same in both presets, and none is skip-ok. Since plan
# 08-lever2 the choice between the two lives in mutant_case, shared with the four loops above.
listing5="$root/fixtures/FX-diag-stic-2/diag-stic-2.listing.txt"
muts5="$root/data/expected/diag-mutations-stic2.ids"
"$pack" --dump-words "$listing5" > "$tmp/words5" 2> /dev/null || : > "$tmp/words5"
while read -r mid scn addrs froms tos rest; do
  case $mid in '' | '#'*) continue ;; esac
  ok=1
  ran=0
  : > "$tmp/why"
  fails=
  case ${rest##* } in
    fails=*) fails=${rest##* }; rest=${rest% *}; fails=${fails#fails=} ;;
  esac
  mx=${rest##* }
  rest=${rest% *}
  mo=${rest##* }
  clause=${rest% *}
  # each address word of the unpatched listing equals its from word, and the three lists have one length
  bad=$(awk -v a="$addrs" -v f="$froms" -v t="$tos" '
    NR == FNR { w[$1] = $2; next }
    END {
      na = split(a, A, ","); nf = split(f, F, ","); nt = split(t, T, ",")
      if (na != nf || na != nt) { print "lists of different lengths"; exit }
      for (i = 1; i <= na; i++) if (w[A[i]] != F[i]) print "the word at " A[i] " is " w[A[i]] ", expected from " F[i]
    }' "$tmp/words5" /dev/null)
  fbad=$(printf '%s\n' "$fails" | awk 'NF && $0 !~ /^[0-9]+[.][0-9]+(,[0-9]+[.][0-9]+)*$/ { print "bad" }')
  if [ -z "$mx" ] || [ -z "$mo" ] || [ -z "$clause" ] || [ "$clause" = "$rest" ]; then
    ok=0; why inventory "not <ID> <scenario> <addr list> <from list> <to list> <clause> <outcome> <exit> [fails=<k.j,...>]"
  elif [ ! -f "$scen/$scn.ivss" ]; then
    ok=0; why inventory "no scenario file data/scenarios/$scn.ivss"
  elif [ -n "$fbad" ]; then
    ok=0; why inventory "fails=$fails is not a comma-joined list of <step>.<assert>"
  elif [ -n "$fails" ] && [ "$mo" != guest-fail ]; then
    ok=0; why inventory "fails= needs the outcome guest-fail"
  elif [ -n "$bad" ]; then
    ok=0; why listing "$bad"
  else
    case $mo in
      guest-fail)
        case $clause in
          'stop '*) mp=$clause ;;
          *' got '*) mp="assert=* line=* $clause" ;;
          *) mp="assert=* line=* $clause got *" ;;
        esac ;;
      timeout) mp="budget step=* line=* expected=halted got=target" ;;
      pass) mp=- ;;
      *) mp=; ok=0; why inventory "outcome '$mo' is not guest-fail, timeout or pass" ;;
    esac
    if [ "$ok" -eq 1 ]; then
      mutant_case "$mid" "$listing5" diag-stic-2.ivsc "$scn" "$addrs" "$tos" "$mx" "$mo" "$mp"
      if [ "$ran" -eq 1 ] && [ -n "$fails" ]; then check_fails "mut-$mid" "$fails" || ok=0; fi
    fi
  fi
  result "runner-process.mutant.$mid"
done < "$muts5"

# Determinism (D-23, Pitfall 11): a second run, slice sizes 1 and 7, and a run from another
# working directory all equal the scenario case's report apart from host.calls.
for id in diag-boot-pass diag-input-pass diag-ctrl-psg-pass; do
  ref="$tmp/runs/scen-$id.out"
  : > "$tmp/why"
  ok=1
  check_repeat "$tmp" "$ivs_run" "rep-$id" "$id" "$ref" || ok=0
  result "runner-process.repeat.$id"
  : > "$tmp/why"
  ok=1
  for s in 1 7; do
    check_repeat "$tmp" "$ivs_run" "sl$s-$id" "$id" "$ref" --slice-ticks "$s" || ok=0
  done
  result "runner-process.slices.$id"
done
# The third diagnostic (plan 06-13, cost cap V6-12): a second run of each of its two pass scenarios, and the slice replays
# (--slice-ticks 1 and 7) of the Foreground/Background scenario ONLY (about 4,100 slices at 1 tick, at most 150,000 ticks).
for id in diag-stic-fgbg-pass diag-stic-cstack-pass; do
  ref="$tmp/runs/scen-$id.out"
  : > "$tmp/why"
  ok=1
  check_repeat "$tmp" "$ivs_run" "rep-$id" "$id" "$ref" || ok=0
  result "runner-process.repeat.$id"
done
: > "$tmp/why"
ok=1
for s in 1 7; do
  check_repeat "$tmp" "$ivs_run" "sl$s-diag-stic-fgbg-pass" diag-stic-fgbg-pass "$tmp/runs/scen-diag-stic-fgbg-pass.out" --slice-ticks "$s" || ok=0
done
result runner-process.slices.diag-stic-fgbg-pass
mkdir "$tmp/elsewhere" || exit 1
: > "$tmp/why"
ok=1
check_repeat "$tmp/elsewhere" "$ivs_run" cwd diag-boot-pass "$tmp/runs/scen-diag-boot-pass.out" || ok=0
result runner-process.cwd
: > "$tmp/why"
ok=1
check_repeat "$tmp/elsewhere" "$ivs_run" cwd2 diag-ctrl-psg-pass "$tmp/runs/scen-diag-ctrl-psg-pass.out" || ok=0
result runner-process.cwd.diag-ctrl-psg-pass

# The Lamp Tone pass scenario (plan 07-07, D-23, cost cap: that scenario only): a second run, the slice replays (--slice-ticks 1 and 7)
# and a run from another working directory equal the scenario case's report apart from host.calls.
id=demo-lamp-tone-pass
ref="$tmp/runs/scen-$id.out"
: > "$tmp/why"
ok=1
check_repeat "$tmp" "$ivs_run" "rep-$id" "$id" "$ref" || ok=0
result "runner-process.repeat.$id"
: > "$tmp/why"
ok=1
for s in 1 7; do
  check_repeat "$tmp" "$ivs_run" "sl$s-$id" "$id" "$ref" --slice-ticks "$s" || ok=0
done
result "runner-process.slices.$id"
: > "$tmp/why"
ok=1
check_repeat "$tmp/elsewhere" "$ivs_run" "cwd3" "$id" "$ref" || ok=0
result "runner-process.cwd.$id"

# The round-trip hook (plan 08-16, D-18): a run with --roundtrip-at-ticks saves, resets and restores the machine at every multiple of the value,
# and must still give the scenario's plain report apart from host.calls, with at least the stated number of cuts (check_roundtrip). Each value
# is derived by arithmetic from the run length of the scenario's golden (the last step.<k>.now_ticks, or the run-to bound of a scenario that never
# halts); the frame is 59,736 master ticks and no value is a multiple of it, so no cut sits on a frame boundary by accident. A cut is made at the
# first unit boundary at or after a multiple, never at the end of a run-to, and a multiple that is a step bound or an input tick is avoided.
#   diag-boot-pass       halts at tick 2,084 (data/golden/diag-cpu-1.digests step.1.now_ticks): 600 cuts after 600, 1,200 and 1,800 (three; 2,400 lies
#                        past the halt), the fewest that gives two inside the run. No display.
#   diag-ctrl-psg-pass   halts at tick 16,752 with seven input events at ticks 4,000 to 8,800: 5,000 cuts after 5,000, 10,000 and 15,000 (three), the first
#                        between the second and the third event (two applied, a pull-down in force), the other two after the last event (8,800). No display
#                        (the run ends inside frame 0, which ends at 59,736).
#   diag-stic-fgbg-pass  halts at tick 88,476, the display on from frame 0 (the golden delivers one frame, ending at 59,736): 20,000 cuts after 20,000, 40,000,
#                        60,000 and 80,000 (four): two inside the displayed frame 0 (at 20,000 and 40,000), one 264 ticks into frame 1 (66 CPU cycles, inside
#                        the interrupt service of the frame end, not on the boundary) and one 20,264 ticks into frame 1.
#   demo-lamp-tone-pass  the four run-to bounds 200,000, 440,000, 640,000 and 806,568 (step.4.now_ticks 806,568), six input events at ticks 100,000 to 700,000:
#                        90,000 cuts after 90,000 (frame 1, 30,264 ticks in, the first displayed frame), 180,000 (frame 3, 792 ticks in: inside the routine
#                        of the frame), 270,000, 360,000 (frame 6, 1,584 in), 450,000, 540,000, 630,000 and 720,000 (eight; 810,000 lies past the end). No multiple is a step
#                        bound (the cut at the end of a run-to is never made) or an input tick.
#   diag-stic2-collision-pass  the one run-to bound 640,000 (step.1.now_ticks 640,004), the program never halts, the display on from frame 1: 150,000 cuts after
#                        150,000 (frame 2, which spans 119,472 to 179,207: 30,528 ticks in, so in the frame whose collision registers C0 to C7 are 0002 0001 0008
#                        0004 0000 0000 0100 0000, set at the end of frame 1, and whose scene 8 MOB words the routine of frame 2 wrote), 300,000 (frame 5, 1,320 in: inside
#                        its routine), 450,000 (frame 7, 31,848 in) and 600,000 (frame 10, 2,640 in) (four). The scenario's own asserts judge what the cut in
#                        frame 2 carried: the guest reads C0 to C7 in the routine of frame 3 and stores them at 0300 to 0307, and the asserts mem 0300 == 0002,
#                        0301 == 0001, 0302 == 0008, 0303 == 0004, 0306 == 0100 (and 0304, 0305, 0307 == 0000) hold in the report of the hook run only if the
#                        restore brought the collision bits and the registers back; the frame 5 pixel asserts and video count judge the MOB scenes after the cuts.
: > "$tmp/why"
ok=1
check_roundtrip "$ivs_run" diag-boot-pass 600 2 || ok=0
result runner-process.roundtrip.diag-boot-pass
: > "$tmp/why"
ok=1
check_roundtrip "$ivs_run" diag-ctrl-psg-pass 5000 2 || ok=0
result runner-process.roundtrip.diag-ctrl-psg-pass
: > "$tmp/why"
ok=1
check_roundtrip "$ivs_run" diag-stic-fgbg-pass 20000 2 || ok=0
result runner-process.roundtrip.diag-stic-fgbg-pass
: > "$tmp/why"
ok=1
check_roundtrip "$ivs_run" demo-lamp-tone-pass 90000 2 || ok=0
result runner-process.roundtrip.demo-lamp-tone-pass
: > "$tmp/why"
ok=1
check_roundtrip "$ivs_run" diag-stic2-collision-pass 150000 2 || ok=0
result runner-process.roundtrip.diag-stic2-collision-pass
# The refusals of the option (plan 08-16, D-18; trimmed by plan 09-01, D-09, trim (a)): a zero, one above IVS_RUN_TARGET_MAX (9223372036854775808) as
# decimal digits, a missing value (the option last on the line) and the option twice are each a usage error: exit 14, no report on stdout, and on stderr the
# one message line of every usage error followed by the usage text (the usage block names the option).
# The `zero` launch is the ONE live launch and stays live: it alone proves exit 14, the empty report, the first stderr line and the usage text together, and
# its four judgements are unchanged. `above-max`, `no-value` and `twice` are judged statically, against the parser's own guard sites, which are all in
# runner/main.c and nowhere else (there is no option table in this tree: the parser is a strcmp chain at runner/main.c:588-624, and runner/exec.c holds
# neither the option name nor either refusal message - recorded deviation D-09-02). Each static judgement can fail for the reason it names, and the id keeps
# its single result call, so tests-executed does not move.
: > "$tmp/why"
ok=1
# hex_plus_one <0x...>: the decimal string of that value plus one, computed with decimal-string arithmetic so no shell or awk
# integer width is involved (POSIX awk has no strtonum, and $((0x8000000000000000)) is negative in a signed 64-bit shell).
hex_plus_one() {
  printf '%s\n' "$1" | sed 's/^0[xX]//' | awk '
    {
      h = tolower($0)
      nd = 1; D[1] = 0
      for (i = 1; i <= length(h); i++) {
        v = index("0123456789abcdef", substr(h, i, 1)) - 1
        if (v < 0) { exit 1 }
        c = v
        for (j = 1; j <= nd; j++) { t = D[j] * 16 + c; D[j] = t % 10; c = int(t / 10) }
        while (c > 0) { nd++; D[nd] = c % 10; c = int(c / 10) }
      }
      c = 1
      for (j = 1; j <= nd && c; j++) { t = D[j] + c; D[j] = t % 10; c = int(t / 10) }
      if (c) { nd++; D[nd] = c }
      s = ""
      for (j = nd; j >= 1; j--) s = s D[j]
      print s
    }'
}
# rt_arm <out>: the `--roundtrip-at-ticks` arm of the parser (runner/main.c:589-592), from its strcmp line to the next arm.
rt_arm() {
  awk '/strcmp\(a, "--roundtrip-at-ticks"\) == 0/ { p = 1; print; next } p && /^    } else if/ { exit } p { print }' \
    "$root/runner/main.c" > "$1"
}
# rt_usage <out>: the usage block of the runner (runner/main.c:76 names the option).
rt_usage() { grep -F -e '--roundtrip-at-ticks <n>' "$root/runner/main.c" > "$1"; }
rt_refuse() {
  _rn=$1; _rm=$2; shift 2
  run_one "$tmp" "rt-refuse-$_rn" "$ivs_run" --content-dir "$content" "$@"
  [ "$rc" -eq 14 ] && [ "$hung" -eq 0 ] && [ ! -s "$tmp/runs/rt-refuse-$_rn.out" ] || { ok=0; why roundtrip-refuse "$_rn: exit $rc, hung $hung or a report"; }
  [ "$(sed -n 1p "$tmp/runs/rt-refuse-$_rn.err")" = "ivs-run: $_rm" ] || { ok=0; why roundtrip-refuse "$_rn: the first stderr line is not 'ivs-run: $_rm'"; }
  [ "$(sed -n 2p "$tmp/runs/rt-refuse-$_rn.err")" = 'usage: ivs-run [options] <scenario.ivss>' ] || { ok=0; why roundtrip-refuse "$_rn: the usage text does not follow"; }
  grep -q -F -e '--roundtrip-at-ticks <n>' "$tmp/runs/rt-refuse-$_rn.err" || { ok=0; why roundtrip-refuse "$_rn: the usage text does not name the option"; }
}
rt_refuse zero 'option value out of range' --roundtrip-at-ticks 0 "$scen/diag-boot-pass.ivss"
# above-max, statically: the literal is one above IVS_RUN_TARGET_MAX, the arm binds that macro as its high limit and leaves `slot` NULL, and the range check
# (runner/main.c:623-624) refuses a value above it. A changed macro, a changed literal or an arm that stops binding the bound fails here.
rt_max_dec=9223372036854775809
rt_arm "$tmp/rt-arm"
_rtm=$(sed -n 's/^#define IVS_RUN_TARGET_MAX \(0x[0-9a-fA-F][0-9a-fA-F]*\)u*$/\1/p' "$root/core/include/ivs/ivs_run.h")
_rtd=$(hex_plus_one "$_rtm" 2> /dev/null)
if [ -z "$_rtm" ]; then
  ok=0; why rt-static "above-max: no '#define IVS_RUN_TARGET_MAX 0x...' in core/include/ivs/ivs_run.h"
elif [ -z "$_rtd" ] || [ "$_rtd" != "$rt_max_dec" ]; then
  ok=0; why rt-static "above-max: IVS_RUN_TARGET_MAX $_rtm is not one below the judged literal $rt_max_dec"
elif ! grep -q -F -e 'Largest accepted target: 2^63' "$root/core/include/ivs/ivs_run.h"; then
  ok=0; why rt-static "above-max: the header comment no longer names the 2^63 bound"
elif ! grep -q -F -e 'seen = &have_roundtrip' "$tmp/rt-arm" || ! grep -q -F -e 'hi = IVS_RUN_TARGET_MAX' "$tmp/rt-arm"; then
  ok=0; why rt-static "above-max: the --roundtrip-at-ticks arm (runner/main.c:589-592) does not bind seen and hi = IVS_RUN_TARGET_MAX"
elif grep -q -F -e 'slot =' "$tmp/rt-arm"; then
  ok=0; why rt-static "above-max: the --roundtrip-at-ticks arm binds a slot, so it is no longer the seen arm this judgement reads"
elif ! grep -q -F -e 'if (!main_number(argv[i], lo, hi, &v)) {' "$root/runner/main.c" \
  || ! grep -q -F -e 'return main_usage_error("option value out of range");' "$root/runner/main.c"; then
  ok=0; why rt-static "above-max: the range check at runner/main.c:623-624 is gone"
fi
# no-value, statically: the arm binds `seen` (not `slot`) and consumes no value of its own, so a missing value reaches the refusal at runner/main.c:609-610;
# the usage text names the option, which the live `zero` launch proves is printed. An arm that starts consuming its own value, or that becomes a slot arm, fails.
rt_usage "$tmp/rt-usage"
if ! grep -q -F -e 'seen = &have_roundtrip' "$tmp/rt-arm"; then
  ok=0; why rt-static "no-value: the --roundtrip-at-ticks arm (runner/main.c:589-592) does not bind seen, so a missing value has no refusal"
elif grep -q -F -e 'slot =' "$tmp/rt-arm" || grep -q -F -e 'continue' "$tmp/rt-arm"; then
  ok=0; why rt-static "no-value: the --roundtrip-at-ticks arm consumes its own value or leaves the value tail, so runner/main.c:609-610 is unreachable for it"
elif ! grep -q -F -e "if (i + 1 >= argc || argv[i + 1][0] == '\\0') {" "$root/runner/main.c" \
  || ! grep -q -F -e 'return main_usage_error("option without a value");' "$root/runner/main.c"; then
  ok=0; why rt-static "no-value: the missing-value refusal at runner/main.c:609-610 is gone"
elif [ ! -s "$tmp/rt-usage" ]; then
  ok=0; why rt-static "no-value: the usage block (runner/main.c:76) no longer names --roundtrip-at-ticks <n>"
fi
# twice, statically: the same `seen` binding routes a second occurrence to the `*seen` branch at runner/main.c:620-621 (`slot` is NULL for this option,
# so the slot branch at :613-618 is not the one that fires). An arm that becomes repeatable by design, or that stops binding seen, fails.
if ! grep -q -F -e 'seen = &have_roundtrip' "$tmp/rt-arm"; then
  ok=0; why rt-static "twice: the --roundtrip-at-ticks arm (runner/main.c:589-592) does not bind seen, so a repeat has no refusal"
elif grep -q -F -e 'slot =' "$tmp/rt-arm"; then
  ok=0; why rt-static "twice: the --roundtrip-at-ticks arm is a slot arm, so the slot branch at runner/main.c:613-618 is the one that would fire"
elif ! grep -q -F -e 'if (*seen) {' "$root/runner/main.c" \
  || ! grep -q -F -e 'return main_usage_error("option given twice");' "$root/runner/main.c"; then
  ok=0; why rt-static "twice: the seen branch at runner/main.c:620-621 is gone"
elif [ ! -s "$tmp/rt-usage" ]; then
  ok=0; why rt-static "twice: the usage block (runner/main.c:76) no longer names --roundtrip-at-ticks <n>"
fi
result runner-process.roundtrip.refuse-range

# The input log at the process boundary (plan 11-04, TOOL-01, D-15, A-11-01, A-11-03): the phase's only process case, and the
# only place a produced log is a file at all. It is one id with every assertion below, because they share the same four runs
# and the milestone allows zero new gate steps.
#   Record      `demo-lamp-tone-pass` with `--record-input` into a mktemp directory: a 319-byte log whose four header lines
#               are the scenario's own and whose six `at_tick` lines carry the scenario's own six ticks in order, with the
#               report saying input.events 6 and input.consumed 6. The event list is checked against the scenario, not
#               against itself, so a log that listed its own events would be caught.
#   Exclusive   the same command on the same path: exit 14, one stderr line, no report, and `cmp` equality with a saved copy,
#               so the file was neither overwritten nor truncated (T-11-13).
#   Stripped    `sed '/^input /d'` makes a copy with 0 `input` lines that keeps its `id` and its four `run-to` lines. This is
#               A-11-03: with the scenario's own `input` lines present, a `--replay-input` that parsed the file and ignored it
#               would produce a byte-identical report and every assertion below would still pass.
#   Replay      the stripped copy with `--replay-input`: the recorded report byte for byte, `host.calls` included, all nine
#               `digest.*` lines present, non-`-` and equal, the four live counts nonzero, and `digest.input` equal to the
#               committed golden's value on both runs. That last comparison is the frozen oracle, not the recorded run alone.
#               Nine domains are observable here and only here: the in-process fake host carries two images and produces no
#               video, no audio and no PSG write (A-11-01).
#   No log      the same stripped copy with no `--replay-input`: a different report with input.events 0. Without this the
#               equality above would not be shown to depend on the log at the process boundary.
#   Rights      the real 319-byte file, with the `scenario` and `profile` values masked and their shape pinned, carries zero
#               runs of 32 or more hex digits; the same masked text with the golden's `digest.input` line appended carries at
#               least one, so the check is shown able to fail (A-11-05, lesson 20).
#   Header-only `diag-boot-pass` has no `input` line: it is recordable, its report says input.events 0, and its log is exactly
#               the four header lines, so a run that applied no event is not refused for having nothing to write (O-3).
#   Refusals    a missing, an oversize (4,200 bytes), a malformed log and the two options together: exit 14, no report, and for
#               the mutual exclusion no file created either - the observable form of the ordering that makes "no state change"
#               a property (T-11-15). The usage text names both options.
#   Posture     the two `content ... user` refusal blocks of runner/main.c name exactly the five derived-art options and no log
#               option, so the log's exemption cannot drift by someone adding a line (T-11-17, D15).
mkdir "$tmp/rec" || exit 1
# hex32_runs: the number of runs of 32 or more hex digits in the text on stdin, one run counted once however long it is.
hex32_runs() {
  awk '{
    s = $0
    while (length(s) > 0) {
      if (match(s, /[0-9A-Fa-f]+/)) {
        if (RLENGTH >= 32) { total++ }
        s = substr(s, RSTART + RLENGTH)
      } else { break }
    }
  } END { print total + 0 }'
}
# rec_refuse <name> <expected first stderr line> <args...>: exit 14, no report and exactly that one line on stderr.
rec_refuse() {
  _rn=$1; _rm=$2; shift 2
  run_one "$tmp" "rec-refuse-$_rn" "$ivs_run" --content-dir "$content" "$@"
  [ "$rc" -eq 14 ] && [ "$hung" -eq 0 ] && [ ! -s "$tmp/runs/rec-refuse-$_rn.out" ] || { ok=0; why record-refuse "$_rn: exit $rc, hung $hung or a report"; }
  [ "$(sed -n 1p "$tmp/runs/rec-refuse-$_rn.err")" = "ivs-run: $_rm" ] || { ok=0; why record-refuse "$_rn: the first stderr line is not 'ivs-run: $_rm'"; }
  [ "$(wc -l < "$tmp/runs/rec-refuse-$_rn.err" | tr -d ' ')" -eq 1 ] || { ok=0; why record-refuse "$_rn: stderr is not exactly one line"; }
}
: > "$tmp/why"
ok=1
# Record.
run_one "$tmp" rec-record "$ivs_run" --content-dir "$content" --record-input "$tmp/rec/pass.ivsl" \
  --video-raw "$tmp/rec/pass.vraw" --frame-ppm "$tmp/rec/pass.ppm" "$scen/demo-lamp-tone-pass.ivss"
judge rec-record 0 pass - "" || ok=0
rec_log="$tmp/rec/pass.ivsl"
[ "$(wc -c < "$rec_log" | tr -d ' ')" -eq 319 ] || { ok=0; why record-log "the log is $(wc -c < "$rec_log" | tr -d ' ') bytes, expected 319"; }
for _h in 'ivsl 1' 'scenario demo-lamp-tone-pass' 'profile intv-2609-ntsc-family-p1' 'content project'; do
  grep -q -x -F -e "$_h" "$rec_log" || { ok=0; why record-log "the header line '$_h' is absent"; }
done
[ "$(sed -n 1p "$rec_log")" = 'ivsl 1' ] || { ok=0; why record-log "the first line is not 'ivsl 1'"; }
[ "$(sed -n 2p "$rec_log")" = 'scenario demo-lamp-tone-pass' ] || { ok=0; why record-log "the second line is not the scenario's"; }
[ "$(sed -n 3p "$rec_log")" = 'profile intv-2609-ntsc-family-p1' ] || { ok=0; why record-log "the third line is not the profile's"; }
[ "$(sed -n 4p "$rec_log")" = 'content project' ] || { ok=0; why record-log "the fourth line is not 'content project'"; }
[ "$(grep -c -E '^at_tick [0-9]+ c0=[0-9A-F]{8} c1=[0-9A-F]{8}$' "$rec_log")" -eq 6 ] || { ok=0; why record-log "the log does not carry six well-formed event lines"; }
_ticks=$(sed -n 's/^at_tick \([0-9][0-9]*\) .*$/\1/p' "$rec_log" | tr '\n' ' ')
[ "$_ticks" = '100000 220000 340000 460000 580000 700000 ' ] || { ok=0; why record-log "the event ticks are '$_ticks', not the scenario's six"; }
[ "$(rkey "$tmp/runs/rec-record.out" input.events)" = 6 ] || { ok=0; why record-log "input.events is '$(rkey "$tmp/runs/rec-record.out" input.events)', expected 6"; }
[ "$(rkey "$tmp/runs/rec-record.out" input.consumed)" = 6 ] || { ok=0; why record-log "input.consumed is '$(rkey "$tmp/runs/rec-record.out" input.consumed)', expected 6"; }
# Exclusive create: the same path again is refused and the file is untouched.
cp "$rec_log" "$tmp/rec/first"
run_one "$tmp" rec-exists "$ivs_run" --content-dir "$content" --record-input "$rec_log" "$scen/demo-lamp-tone-pass.ivss"
[ "$rc" -eq 14 ] && [ "$hung" -eq 0 ] && [ ! -s "$tmp/runs/rec-exists.out" ] || { ok=0; why record-exists "exit $rc, hung $hung or a report"; }
[ "$(sed -n 1p "$tmp/runs/rec-exists.err")" = 'ivs-run: --record-input: output file exists, refusing to overwrite it' ] || { ok=0; why record-exists "the first stderr line is not the exclusive-create refusal"; }
[ "$(wc -l < "$tmp/runs/rec-exists.err" | tr -d ' ')" -eq 1 ] || { ok=0; why record-exists "stderr is not exactly one line"; }
cmp -s "$tmp/rec/first" "$rec_log" || { ok=0; why record-exists "the refused run changed the file"; }
# The stripped copy (A-11-03).
sed '/^input /d' "$scen/demo-lamp-tone-pass.ivss" > "$tmp/rec/pass-noinput.ivss"
[ "$(grep -c '^input ' "$tmp/rec/pass-noinput.ivss")" -eq 0 ] || { ok=0; why record-strip "the copy still carries input lines"; }
grep -q -x -F -e 'id demo-lamp-tone-pass' "$tmp/rec/pass-noinput.ivss" || { ok=0; why record-strip "the copy lost its id line"; }
[ "$(grep -c '^run-to ' "$tmp/rec/pass-noinput.ivss")" -eq 4 ] || { ok=0; why record-strip "the copy does not keep the four run-to lines"; }
# Replay into the stripped copy.
run_one "$tmp" rec-replay "$ivs_run" --content-dir "$content" --replay-input "$rec_log" "$tmp/rec/pass-noinput.ivss"
judge rec-replay 0 pass - "" || ok=0
cmp -s "$tmp/runs/rec-record.out" "$tmp/runs/rec-replay.out" || {
  ok=0; why record-replay "the replayed report differs from the recorded one (< recorded, > replayed):"
  diff "$tmp/runs/rec-record.out" "$tmp/runs/rec-replay.out" | sed -n '1,12p' >> "$tmp/why"
}
[ "$(rkey "$tmp/runs/rec-replay.out" input.events)" = 6 ] || { ok=0; why record-replay "the replay's input.events is not 6"; }
[ "$(rkey "$tmp/runs/rec-replay.out" input.consumed)" = 6 ] || { ok=0; why record-replay "the replay's input.consumed is not 6"; }
for _k in digest.cpu digest.mem digest.images digest.instance digest.composite digest.video digest.audio digest.input digest.psglog; do
  _va=$(rkey "$tmp/runs/rec-record.out" "$_k")
  _vb=$(rkey "$tmp/runs/rec-replay.out" "$_k")
  [ -n "$_va" ] && [ "$_va" != - ] || { ok=0; why record-digest "$_k is absent or - in the recorded report"; }
  [ -n "$_vb" ] && [ "$_vb" != - ] || { ok=0; why record-digest "$_k is absent or - in the replayed report"; }
  [ "$_va" = "$_vb" ] || { ok=0; why record-digest "$_k differs between the recorded and the replayed report"; }
done
for _k in output.video.bytes output.audio.bytes output.psglog.records input.events; do
  for _r in rec-record rec-replay; do
    _v=$(rkey "$tmp/runs/$_r.out" "$_k")
    case $_v in '' | 0 | *[!0-9]*) ok=0; why record-live "$_k is '$_v' in $_r, expected a nonzero count" ;; esac
  done
done
_goldin=$(sed -n 's/^digest\.input //p' "$root/data/golden/demo-lamp-tone-pass.digests")
[ "$_goldin" = '832906ce775d32a98ae607386ce4bbcdd4d08017e3b914b6089e50a5364c7761' ] || { ok=0; why record-golden "the golden's digest.input is '$_goldin'"; }
for _r in rec-record rec-replay; do
  [ "$(rkey "$tmp/runs/$_r.out" digest.input)" = "$_goldin" ] || { ok=0; why record-golden "digest.input of $_r is not the committed golden's value"; }
done
# The no-log witness: the same stripped copy without the option must differ.
run_one "$tmp" rec-nolog "$ivs_run" --content-dir "$content" "$tmp/rec/pass-noinput.ivss"
judge rec-nolog 10 guest-fail 'assert=4 line=27 mem 02F2 == 007E got 00FF' "" || ok=0
cmp -s "$tmp/runs/rec-record.out" "$tmp/runs/rec-nolog.out" && { ok=0; why record-nolog "the run with no --replay-input gave the recorded report: the equality does not depend on the log"; }
[ "$(rkey "$tmp/runs/rec-nolog.out" input.events)" = 0 ] || { ok=0; why record-nolog "the run with no --replay-input says input.events $(rkey "$tmp/runs/rec-nolog.out" input.events)"; }
# The rights check on the file the runner actually wrote (A-11-05): mask the two name fields, pin their shape.
sed -e 's/^scenario .*/scenario x/' -e 's/^profile .*/profile x/' "$rec_log" > "$tmp/rec/masked.ivsl"
[ "$(hex32_runs < "$tmp/rec/masked.ivsl")" -eq 0 ] || { ok=0; why record-rights "the produced log carries $(hex32_runs < "$tmp/rec/masked.ivsl") runs of 32 or more hex digits, expected 0"; }
printf 'digest.input %s\n' "$_goldin" > "$tmp/rec/standin.ivsl"
cat "$tmp/rec/masked.ivsl" "$tmp/rec/standin.ivsl" > "$tmp/rec/withdigest.ivsl"
[ "$(hex32_runs < "$tmp/rec/withdigest.ivsl")" -ge 1 ] || { ok=0; why record-rights "the stand-in carries no 32-hex run: the check cannot fail"; }
_slug=$(sed -n 's/^scenario //p' "$rec_log")
_prof=$(sed -n 's/^profile //p' "$rec_log")
case $_slug in '' | *[!a-z0-9-]*) ok=0; why record-rights "the masked scenario value '$_slug' is outside [a-z0-9-]" ;; esac
[ "${#_slug}" -ge 1 ] && [ "${#_slug}" -le 48 ] || { ok=0; why record-rights "the masked scenario value is ${#_slug} bytes, outside 1..48"; }
case $_prof in '' | *[!a-z0-9-]*) ok=0; why record-rights "the masked profile value '$_prof' is outside [a-z0-9-]" ;; esac
[ "${#_prof}" -ge 1 ] && [ "${#_prof}" -le 64 ] || { ok=0; why record-rights "the masked profile value is ${#_prof} bytes, outside 1..64"; }
# A header-only log is valid (research O-3).
run_one "$tmp" rec-headonly "$ivs_run" --content-dir "$content" --record-input "$tmp/rec/head.ivsl" "$scen/diag-boot-pass.ivss"
judge rec-headonly 0 pass - "" || ok=0
[ "$(rkey "$tmp/runs/rec-headonly.out" input.events)" = 0 ] || { ok=0; why record-headonly "input.events is not 0"; }
[ "$(wc -l < "$tmp/rec/head.ivsl" | tr -d ' ')" -eq 4 ] || { ok=0; why record-headonly "the log is not four lines"; }
[ "$(grep -c '^at_tick ' "$tmp/rec/head.ivsl")" -eq 0 ] || { ok=0; why record-headonly "a log of a scenario with no input carries an event line"; }
_hl=0
while IFS= read -r _ln; do _hl=$((_hl + ${#_ln} + 1)); done < "$tmp/rec/head.ivsl"
[ "$_hl" -eq 80 ] && [ "$(wc -c < "$tmp/rec/head.ivsl" | tr -d ' ')" -eq "$_hl" ] || {
  ok=0; why record-headonly "the header-only log is $(wc -c < "$tmp/rec/head.ivsl" | tr -d ' ') bytes, its four lines give $_hl, expected 80"
}
# A run that never reached the executor names its empty log (review WR-01): `needs-user-exec` is a designed
# missing-fixture outcome (exit 13), so the file created at the exclusive create stays empty and the tool says so on one
# stderr line. The file is left in place, the same choice `--frame-ppm` and `--video-raw` make for a run that delivered
# nothing, rather than removed: an empty .ivsl is describable and a silent removal of a path the operator named would be
# the only such place. The report is unchanged.
run_one "$tmp" rec-mf "$ivs_run" --content-dir "$content" --record-input "$tmp/rec/mf.ivsl" "$scen/needs-user-exec.ivss"
[ "$rc" -eq 13 ] && [ "$hung" -eq 0 ] || { ok=0; why record-empty "exit $rc, hung $hung, expected 13"; }
[ "$(rkey "$tmp/runs/rec-mf.out" outcome)" = 'missing-fixture' ] || { ok=0; why record-empty "the report's outcome is not missing-fixture"; }
[ "$(sed -n 1p "$tmp/runs/rec-mf.err")" = 'ivs-run: --record-input: no event log was written, the file is empty' ] || {
  ok=0; why record-empty "the empty log is not named on stderr: '$(sed -n 1p "$tmp/runs/rec-mf.err")'"
}
[ "$(wc -l < "$tmp/runs/rec-mf.err" | tr -d ' ')" -eq 1 ] || { ok=0; why record-empty "stderr is not exactly one line"; }
[ -f "$tmp/rec/mf.ivsl" ] || { ok=0; why record-empty "the created log file is gone"; }
[ -f "$tmp/rec/mf.ivsl" ] && [ "$(wc -c < "$tmp/rec/mf.ivsl" | tr -d ' ')" -eq 0 ] || { ok=0; why record-empty "the log file is not empty"; }
# The refusals.
rec_refuse missing 'log not readable: missing' --replay-input "$tmp/rec/nope.ivsl" "$scen/demo-lamp-tone-pass.ivss"
head -c 4200 /dev/zero | tr '\0' 'a' > "$tmp/rec/big.ivsl"
rec_refuse oversize 'log not readable: too large' --replay-input "$tmp/rec/big.ivsl" "$scen/demo-lamp-tone-pass.ivss"
printf 'digest.input %s\n' "$_goldin" > "$tmp/rec/bad.ivsl"
rec_refuse malformed '--replay-input: line 1 reason unknown-directive' --replay-input "$tmp/rec/bad.ivsl" "$scen/demo-lamp-tone-pass.ivss"
rec_refuse directory 'log not readable: not a regular file' --replay-input "$tmp/rec" "$scen/demo-lamp-tone-pass.ivss"
run_one "$tmp" rec-refuse-both "$ivs_run" --content-dir "$content" --record-input "$tmp/rec/both.ivsl" --replay-input "$rec_log" "$scen/demo-lamp-tone-pass.ivss"
[ "$rc" -eq 14 ] && [ "$hung" -eq 0 ] && [ ! -s "$tmp/runs/rec-refuse-both.out" ] || { ok=0; why record-refuse "both: exit $rc, hung $hung or a report"; }
[ "$(sed -n 1p "$tmp/runs/rec-refuse-both.err")" = 'ivs-run: --record-input and --replay-input are exclusive' ] || { ok=0; why record-refuse "both: the first stderr line is not the exclusion message"; }
[ "$(sed -n 2p "$tmp/runs/rec-refuse-both.err")" = 'usage: ivs-run [options] <scenario.ivss>' ] || { ok=0; why record-refuse "both: the usage text does not follow"; }
[ ! -e "$tmp/rec/both.ivsl" ] || { ok=0; why record-refuse "both: the refusal created a file"; }
# The usage text names both options, in --help and in a refusal's stderr.
run_one "$tmp" rec-help "$ivs_run" --help
[ "$rc" -eq 0 ] || { ok=0; why record-usage "--help exited $rc"; }
for _o in '--record-input <file>' '--replay-input <file>'; do
  grep -q -F -e "$_o" "$tmp/runs/rec-help.out" || { ok=0; why record-usage "--help does not name '$_o'"; }
  grep -q -F -e "$_o" "$tmp/runs/rec-refuse-both.err" || { ok=0; why record-usage "the refusal's usage text does not name '$_o'"; }
done
# The rights posture is a checked property (T-11-17, D15): the two `content ... user` blocks name exactly the five
# derived-art options and no log option.
rec_block() {
  awk -v start="$2" 'NR < start { next } NR == start { p = 1 } p { print } p && NR > start && /^  }$/ { exit }' \
    "$root/runner/main.c" > "$1"
}
_b1=$(grep -n -F -e 'if (frame_ppm_path != NULL || video_raw_path != NULL) {' "$root/runner/main.c" | sed -n 's/:.*//p')
_b2=$(grep -n -F -e 'if (audio_raw_path != NULL || psg_log_path != NULL || audio_wav_path != NULL) {' "$root/runner/main.c" | sed -n 's/:.*//p')
if [ -z "$_b1" ] || [ -z "$_b2" ]; then
  ok=0; why record-posture "a content-user refusal block of runner/main.c is gone"
else
  rec_block "$tmp/rec/block1" "$_b1"
  rec_block "$tmp/rec/block2" "$_b2"
  _o1=$(grep -o -E -- '--[a-z][a-z-]*' "$tmp/rec/block1" | sort -u | tr '\n' ' ')
  _o2=$(grep -o -E -- '--[a-z][a-z-]*' "$tmp/rec/block2" | sort -u | tr '\n' ' ')
  [ "$_o1" = '--frame-ppm --video-raw ' ] || { ok=0; why record-posture "the frame refusal block names '$_o1', expected '--frame-ppm --video-raw '"; }
  [ "$_o2" = '--audio-raw --audio-wav --psg-log-out ' ] || { ok=0; why record-posture "the audio refusal block names '$_o2', expected '--audio-raw --audio-wav --psg-log-out '"; }
  for _o in --record-input --replay-input; do
    grep -q -F -e "$_o" "$tmp/rec/block1" && { ok=0; why record-posture "the frame refusal block names $_o"; }
    grep -q -F -e "$_o" "$tmp/rec/block2" && { ok=0; why record-posture "the audio refusal block names $_o"; }
  done
fi
result runner-process.record.command-line

# Both invocations request a new artifact. The supported replay makes the
# absence of the refused replay's artifact an observable boundary.
replay_version_live() {
  judge "$1" 0 pass - "" &&
    [ "$(rkey "$tmp/runs/$1.out" input.consumed)" = 6 ] &&
    [ -s "$2" ]
}
replay_version_refused() {
  judge "$1" 14 - - '--replay-input: line 1 reason version' &&
    [ ! -e "$2" ] && [ ! -L "$2" ]
}
: > "$tmp/why"
ok=1
_live_raw="$tmp/rec/version-live.vraw"
_refused_raw="$tmp/rec/version-refused.vraw"
sed '1s/^ivsl 1$/ivsl 2/' "$rec_log" > "$tmp/rec/version-unsupported.ivsl"
run_one "$tmp" rec-version-live "$ivs_run" --content-dir "$content" --replay-input "$rec_log" \
  --video-raw "$_live_raw" "$tmp/rec/pass-noinput.ivss"
replay_version_live rec-version-live "$_live_raw" || {
  ok=0; why replay-version-live "supported replay did not consume six events and create an artifact"
}
# Keep a valid-looking pass report and a real artifact, and remove only the
# observation that establishes that replay consumed input.
sed '/^input\.consumed /s/ 6$/ 0/' "$tmp/runs/rec-version-live.out" > "$tmp/runs/rec-version-skipped.out"
cp "$tmp/runs/rec-version-live.err" "$tmp/runs/rec-version-skipped.err"
if (whytarget="$tmp/rec/version-controls"; replay_version_live rec-version-skipped "$_live_raw"); then
  ok=0; why replay-version-control "accepted a run that consumed no replay events"
fi

run_one "$tmp" rec-version-refused "$ivs_run" --content-dir "$content" \
  --replay-input "$tmp/rec/version-unsupported.ivsl" --video-raw "$_refused_raw" "$tmp/rec/pass-noinput.ivss"
replay_version_refused rec-version-refused "$_refused_raw" || {
  ok=0; why replay-version-refusal "unsupported replay did not refuse before creating the requested artifact"
}
cp "$tmp/runs/rec-version-refused.out" "$tmp/runs/rec-version-wrong.out"
printf '%s\n' 'ivs-run: --replay-input: line 1 reason arity' > "$tmp/runs/rec-version-wrong.err"
: > "$tmp/rec/version-created.vraw"
if (whytarget="$tmp/rec/version-controls"; rc=0; replay_version_refused rec-version-refused "$_refused_raw"); then
  ok=0; why replay-version-control "accepted a successful exit instead of a refusal"
fi
if (whytarget="$tmp/rec/version-controls"; replay_version_refused rec-version-wrong "$_refused_raw"); then
  ok=0; why replay-version-control "accepted the wrong refusal reason"
fi
if (whytarget="$tmp/rec/version-controls"; replay_version_refused rec-version-refused "$tmp/rec/version-created.vraw"); then
  ok=0; why replay-version-control "accepted a refusal that created the requested output"
fi
result runner-process.judge.replay-version-refusal

# The metamorphic judge (plan 07-07, D-23, D-06, A-16): per line `<idA> <idB> differ=<keys> equal=<keys>` of
# data/expected/scenario-pairs.ids, the reports of the two scenario cases above are related to each other (no expected value).
pairs="$root/data/expected/scenario-pairs.ids"
while read -r pa pb pdiff peq prest; do
  case $pa in '' | '#'*) continue ;; esac
  ok=1
  : > "$tmp/why"
  pdl=; pel=
  case $pdiff in differ=*) pdl=${pdiff#differ=} ;; *) ok=0; why inventory "third column is not differ=<keys>" ;; esac
  case $peq in equal=*) pel=${peq#equal=} ;; *) ok=0; why inventory "fourth column is not equal=<keys>" ;; esac
  [ -z "$prest" ] || { ok=0; why inventory "more than four columns"; }
  for _l in "$pdl" "$pel"; do
    case $_l in
      -) ;;
      '' | *[!a-z0-9.,]* | ,* | *, | *,,*) ok=0; why inventory "key list '$_l' is not - or comma-joined report keys" ;;
    esac
  done
  [ "$pdl$pel" != "--" ] || { ok=0; why inventory "differ=- equal=- judges nothing"; }
  for _i in "$pa" "$pb"; do
    awk -v i="$_i" '$1 == i && $4 == "deterministic" { f = 1 } END { exit !f }' "$inv" \
      || { ok=0; why inventory "scenario $_i is not a deterministic line of data/expected/runner-scenarios.ids"; }
  done
  [ "$pa" != "$pb" ] || { ok=0; why inventory "a pair of one scenario"; }
  # The pair takes the same two-mode switch as its scenarios (plan 09-01, D-09, A-03): a column-5 `release-only`
  # member has no report on the sanitized preset, so there the line is judged by its inventory form alone (the four
  # columns, both ids deterministic lines of $inv, neither key list vacuous, differ=- equal=- refused) and
  # check_pair runs on the Release preset only. data/expected/scenario-pairs.ids keeps its four columns: a fifth
  # column there would break nine pair lines at once.
  pstat=0
  if [ "$config" != Release ]; then
    for _pi in "$pa" "$pb"; do
      awk -v i="$_pi" '$1 == i && $5 == "release-only" { f = 1 } END { exit !f }' "$inv" && pstat=1
    done
  fi
  if [ "$ok" -eq 1 ] && [ "$pstat" -eq 0 ]; then
    check_pair "$pa" "$pb" "$tmp/runs/scen-$pa.out" "$tmp/runs/scen-$pb.out" "$pdl" "$pel" || ok=0
  fi
  result "runner-process.pair.$pa.$pb"
done < "$pairs"

# Operator-only raw outputs (plan 05-09, D-20, T-05-23): a project-authored EXEC stand-in (nine words
# at $1000: mixer R7 = $3F, then amplitude A = $0F, $00, $07, then a branch to itself; encodings as
# in tests/runner/runner_exec.c) run to tick 3000 under --audio-raw and --psg-log-out into a mktemp
# directory (never the repository). By hand: four PSG writes at ticks 76, 152, 228 and 304, so the
# log is `0 76 8 63 1` and three more lines; a sample at tick 16 k sees the writes stamped below it,
# so sample 10 (byte offset 36, tick 160) is level A = 15: bytes 0f 00 00 00, and sample 1 is silent.
# Each case runs once per preset (no slicing variants); the files are created exclusively.
opc="$tmp/opcontent"
opo="$tmp/opout"
mkdir "$opc" "$opo" || exit 1
# runner-process.boot-transfer and its live negative control (plan 34-01, BOOT-01). The cartridge is original
# test data: the build-only assembler encodes JR R3 in ROM, the cartridge reads that word and stores it in RAM,
# then calls the RAM address. The sibling changes only that stored instruction to JR R5, which returns to the
# caller's HLT. Both runs use boot-stub-2 and a fixed guest tick budget; inspect records must show the fetched
# RAM instruction and its immediate next fetch (the target for the positive, the caller return PC for the sibling).
# The negative assertion pins the untouched destination marker, so a run that never starts or never executes RAM
# cannot satisfy the control. The trace judge stops at that next-fetch boundary because inspect continues sampling
# through padding after HLT.
bt_ready=1
bt_build_reason=
bt_source="$tmp/boot-transfer-pass.asm"
bt_sibling_source="$tmp/boot-transfer-missed.asm"
bt_write_scenario() {
  _path=$1; _id=$2; _cart=$3; _entry_assert=$4; _return_pc=$5
  {
    printf 'ivss 1\nid %s\nprofile intv-2609-ntsc-family-p1\n' "$_id"
    printf 'content exec boot-stub-2\ncontent grom zero-grom\ncontent cart %s\n' "$_cart"
    printf 'run-to 120000 ticks stop halted\nassert halted == yes\nassert mem 02F2 == 03C5\n'
    [ "$_entry_assert" = yes ] && printf 'assert mem 02F3 == 03C6\n'
    printf 'assert reg R5 == %s\n' "$_return_pc"
  } > "$_path"
}
bt_next_fetch() {
  awk -v ram=02D0 '$2 == "kind=fetch" { addr = $3; sub(/^addr=/, "", addr); if (seen_ram) { print addr; exit } if (addr == ram) seen_ram = 1 }' "$1"
}
cat > "$bt_source" <<'ASM'
# id: boot-transfer
# kind: cart
# profile: intv-2609-ntsc-family-p1
# window: 5000-5059
# label: build-time synthetic RAM transfer witness
# entry: 5004
# stack: 0340
START_MARK EQU $02F2
TARGET_MARK EQU $02F3
RAM_CODE EQU $02D0
        ORG $5000
        EIS
wait:   B wait
        ORG $5004
        MVII #$03C5, R0
        MVO R0, START_MARK
        SDBD
        MVII #$5054, R3
        SDBD
        MVII #TRANSFER, R2
        MVI@ R2, R0
        MVO R0, RAM_CODE
        JSR R5, RAM_CODE
after_call:
        HLT
        ORG $5054
        MVII #$03C6, R0
        MVO R0, TARGET_MARK
        HLT
TRANSFER:
        JR R3
ASM
if [ -z "$asm" ] || [ ! -x "$asm" ]; then
  bt_ready=0
  bt_build_reason='the sixteenth argument (ivs_asm) is missing or not executable'
else
  sed 's/^        JR R3$/        JR R5/' "$bt_source" > "$bt_sibling_source" \
    || { bt_ready=0; bt_build_reason='could not create the JR R5 sibling source'; }
  if [ "$bt_ready" -eq 1 ]; then
    if ! (cd "$tmp" && "$asm" boot-transfer-pass.asm boot-transfer-pass.listing) \
        2> "$tmp/boot-transfer-pass.asm.err"; then
      bt_ready=0
      bt_build_reason="ivs_asm failed on the positive source: $(sed -n '1p' "$tmp/boot-transfer-pass.asm.err")"
    elif ! (cd "$tmp" && "$asm" boot-transfer-missed.asm boot-transfer-missed.listing) \
        2> "$tmp/boot-transfer-missed.asm.err"; then
      bt_ready=0
      bt_build_reason="ivs_asm failed on the sibling source: $(sed -n '1p' "$tmp/boot-transfer-missed.asm.err")"
    elif ! "$pack" --ivsc "$tmp/boot-transfer-pass.listing" "$content/boot-transfer-pass.ivsc" \
        2> "$tmp/boot-transfer-pass.pack.err"; then
      bt_ready=0
      bt_build_reason="ivs_pack failed on the positive source: $(sed -n '1p' "$tmp/boot-transfer-pass.pack.err")"
    elif ! "$pack" --ivsc "$tmp/boot-transfer-missed.listing" "$content/boot-transfer-missed.ivsc" \
        2> "$tmp/boot-transfer-missed.pack.err"; then
      bt_ready=0
      bt_build_reason="ivs_pack failed on the sibling source: $(sed -n '1p' "$tmp/boot-transfer-missed.pack.err")"
    elif ! "$pack" --dump-words "$tmp/boot-transfer-pass.listing" > "$tmp/boot-transfer-pass.words" \
        2> "$tmp/boot-transfer-pass.dump.err"; then
      bt_ready=0
      bt_build_reason='ivs_pack --dump-words failed on the positive source'
    elif ! "$pack" --dump-words "$tmp/boot-transfer-missed.listing" > "$tmp/boot-transfer-missed.words" \
        2> "$tmp/boot-transfer-missed.dump.err"; then
      bt_ready=0
      bt_build_reason='ivs_pack --dump-words failed on the sibling source'
    elif ! awk 'FNR == NR { words[$1] = $2; next }
        { seen[$1] = 1; if (!($1 in words) || ($1 == "5059" ? $2 == words[$1] : $2 != words[$1])) bad = 1 }
        END { for (addr in words) if (!(addr in seen)) bad = 1; if (!seen["5059"] || words["5059"] == "") bad = 1; exit bad }' \
        "$tmp/boot-transfer-pass.words" "$tmp/boot-transfer-missed.words"; then
      bt_ready=0
      bt_build_reason='the source word lists differ outside the single stored JR instruction at 5059'
    fi
  fi
fi
mkdir -p "$tmp/ix" || exit 1
bt_return_pc=$(sed -n 's/^# sym: after_call \([0-9A-F][0-9A-F][0-9A-F][0-9A-F]\)$/\1/p' "$tmp/boot-transfer-pass.listing")
if [ -z "$bt_return_pc" ]; then
  bt_ready=0
  bt_build_reason='the assembled source has no after_call address for the JSR return assertion'
fi
bt_write_scenario "$tmp/boot-transfer-pass.ivss" boot-transfer-pass boot-transfer-pass.ivsc yes "$bt_return_pc"
bt_write_scenario "$tmp/boot-transfer-missed.ivss" boot-transfer-missed boot-transfer-missed.ivsc yes "$bt_return_pc"
bt_write_scenario "$tmp/boot-transfer-missed-observe.ivss" boot-transfer-missed-observe boot-transfer-missed.ivsc no "$bt_return_pc"

: > "$tmp/why"
ok=1
if [ "$bt_ready" -ne 1 ]; then
  ok=0; why assembler "$bt_build_reason"
elif [ -z "$inspect" ]; then
  ok=0; why inspect-missing 'the ninth argument (ivs_inspect) is missing: transfer execution cannot be observed'
else
  run_one "$tmp" bt-pass "$ivs_run" --content-dir "$content" "$tmp/boot-transfer-pass.ivss"
  [ "$hung" -eq 0 ] || { ok=0; why watchdog 'the positive transfer run was stopped by the watchdog'; }
  [ "$rc" -eq 0 ] || { ok=0; why guest-start "the positive transfer run exited $rc: $(sed -n '1p' "$tmp/runs/bt-pass.err")"; }
  judge bt-pass 0 pass '*' '' || ok=0
  grep -q -E '^step[.]1[.]assert[.]2 pass mem 02F2 == 03C5 got 03C5$' "$tmp/runs/bt-pass.out" \
    || { ok=0; why start-marker 'the passing run did not report the exact start-marker assertion'; }
  grep -q -E '^step[.]1[.]assert[.]3 pass mem 02F3 == 03C6 got 03C6$' "$tmp/runs/bt-pass.out" \
    || { ok=0; why entry-marker 'the passing run did not report the exact destination-marker assertion'; }
  run_one "$tmp" bt-pass-trace "$inspect" trace "$tmp/boot-transfer-pass.ivss" --content-dir "$content" --out "$tmp/ix/boot-transfer-pass.ivst"
  [ "$hung" -eq 0 ] || { ok=0; why trace-watchdog 'the positive inspect trace was stopped by the watchdog'; }
  [ "$rc" -eq 0 ] || { ok=0; why trace-exit "the positive inspect trace exited $rc: $(sed -n '1p' "$tmp/runs/bt-pass-trace.err")"; }
  grep -q -E '^tick=[0-9]+ kind=fetch addr=02D0 value=[0-9A-F]{4} ' "$tmp/ix/boot-transfer-pass.ivst" \
    || { ok=0; why ram-fetch 'the positive trace has no fetch at the RAM instruction address 02D0'; }
  _bt_next=$(bt_next_fetch "$tmp/ix/boot-transfer-pass.ivst")
  [ "$_bt_next" = 5054 ] || { ok=0; why entry-fetch "the first fetch after the RAM instruction is $_bt_next, expected target 5054"; }
  grep -q '^end tick=.*records=[1-9][0-9]* ' "$tmp/ix/boot-transfer-pass.ivst" \
    || { ok=0; why trace-empty 'the positive inspect trace has no bounded, non-empty end record'; }
fi
result runner-process.boot-transfer
if [ "$ok" -eq 1 ]; then
  printf '# -- boot-transfer target=5054\n' >> "$tmp/results"
fi

: > "$tmp/why"
ok=1
if [ "$bt_ready" -ne 1 ]; then
  ok=0; why assembler "$bt_build_reason"
elif [ -z "$inspect" ]; then
  ok=0; why inspect-missing 'the ninth argument (ivs_inspect) is missing: the missed-target control cannot be observed'
else
  run_one "$tmp" bt-missed "$ivs_run" --content-dir "$content" "$tmp/boot-transfer-missed.ivss"
  [ "$hung" -eq 0 ] || { ok=0; why watchdog 'the missed-target guest was stopped by the watchdog'; }
  [ "$rc" -eq 10 ] || { ok=0; why guest-fail "the missed-target guest exited $rc, expected assertion failure 10"; }
  judge bt-missed 10 guest-fail 'assert=3 line=* mem 02F3 == 03C6 got 0000' '' || ok=0
  [ "$(grep -c -E '^step[.]1[.]assert[.][0-9]+ fail ' "$tmp/runs/bt-missed.out" || true)" -eq 1 ] \
    || { ok=0; why fail-count 'the sibling did not fail exactly one assertion'; }
  grep -q -E '^step[.]1[.]assert[.]3 fail mem 02F3 == 03C6 got 0000$' "$tmp/runs/bt-missed.out" \
    || { ok=0; why marker-untouched 'the sibling did not report the exact untouched destination marker value 0000'; }
  run_one "$tmp" bt-missed-trace "$inspect" trace "$tmp/boot-transfer-missed-observe.ivss" \
    --content-dir "$content" --out "$tmp/ix/boot-transfer-missed.ivst"
  [ "$hung" -eq 0 ] || { ok=0; why trace-watchdog 'the sibling inspect trace was stopped by the watchdog'; }
  [ "$rc" -eq 0 ] || { ok=0; why trace-exit "the sibling inspect trace exited $rc: $(sed -n '1p' "$tmp/runs/bt-missed-trace.err")"; }
  grep -q -E '^tick=[0-9]+ kind=fetch addr=02D0 value=[0-9A-F]{4} ' "$tmp/ix/boot-transfer-missed.ivst" \
    || { ok=0; why ram-fetch 'the sibling trace has no fetch at the RAM instruction address 02D0'; }
  _bt_next=$(bt_next_fetch "$tmp/ix/boot-transfer-missed.ivst")
  [ "$_bt_next" = "$bt_return_pc" ] \
    || { ok=0; why return-fetch "the first fetch after the RAM instruction is $_bt_next, expected caller return PC $bt_return_pc"; }
  grep -q '^end tick=.*records=[1-9][0-9]* ' "$tmp/ix/boot-transfer-missed.ivst" \
    || { ok=0; why trace-empty 'the sibling inspect trace has no bounded, non-empty end record'; }
fi
result runner-process.judge.boot-transfer-missed

{
  printf '\002\270\000\077\002\100\001\370\002\270\000\017\002\100\001\373'
  printf '\002\270\000\000\002\100\001\373\002\270\000\007\002\100\001\373\002\040\000\001'
  dd if=/dev/zero bs=8156 count=1 2> /dev/null
} > "$opc/psg-prog.exec"
printf 'ivss 1\nid operator-psg\nprofile intv-2609-ntsc-family-p1\ncontent exec psg-prog.exec\ncontent grom zero-grom\nrun-to 3000 ticks\n' > "$opc/operator-psg.ivss"
opscn="$opc/operator-psg.ivss"
# op_value <name> <key>: the value of a report line of run <name>.
op_value() { sed -n "s/^$2 //p" "$tmp/runs/$1.out"; }
: > "$tmp/why"
ok=1
run_one "$tmp" op-audio "$ivs_run" --content-dir "$opc" --audio-raw "$opo/audio.raw" "$opscn"
judge op-audio 0 pass - "" || ok=0
sz=$(wc -c < "$opo/audio.raw" 2> /dev/null | tr -d ' ')
[ -n "$sz" ] && [ "$sz" = "$(op_value op-audio output.audio.bytes)" ] && [ "$sz" -gt 40 ] \
  || { ok=0; why operator-audio "file size '$sz', output.audio.bytes '$(op_value op-audio output.audio.bytes)'"; }
[ "$(od -An -tx1 -N4 "$opo/audio.raw" | tr -d ' \n')" = 00000000 ] \
  || { ok=0; why operator-audio "the first sample is not silent"; }
[ "$(od -An -tx1 -j36 -N4 "$opo/audio.raw" | tr -d ' \n')" = 0f000000 ] \
  || { ok=0; why operator-audio "sample 10 (offset 36) is not 0f000000"; }
result runner-process.operator.audio-raw
: > "$tmp/why"
ok=1
run_one "$tmp" op-log "$ivs_run" --content-dir "$opc" --psg-log-out "$opo/log.txt" "$opscn"
judge op-log 0 pass - "" || ok=0
lines=$(wc -l < "$opo/log.txt" 2> /dev/null | tr -d ' ')
[ -n "$lines" ] && [ "$lines" = "$(op_value op-log output.psglog.records)" ] && [ "$lines" = 4 ] \
  || { ok=0; why operator-log "log lines '$lines', output.psglog.records '$(op_value op-log output.psglog.records)'"; }
[ "$(sed -n '1p' "$opo/log.txt")" = "0 76 8 63 1" ] || { ok=0; why operator-log "first line is not '0 76 8 63 1'"; }
[ "$(sed -n '4p' "$opo/log.txt")" = "3 304 11 7 1" ] || { ok=0; why operator-log "fourth line is not '3 304 11 7 1'"; }
result runner-process.operator.psg-log
# A second run with the same path is refused (exit 14, one stderr line, no report) and leaves the
# file byte-identical: no overwrite, no truncation.
: > "$tmp/why"
ok=1
cp "$opo/log.txt" "$opo/log.before" || exit 1
run_one "$tmp" op-excl "$ivs_run" --content-dir "$opc" --psg-log-out "$opo/log.txt" "$opscn"
[ "$rc" -eq 14 ] || { ok=0; why operator-exclusive "exit $rc, expected 14"; }
[ ! -s "$tmp/runs/op-excl.out" ] || { ok=0; why operator-exclusive "a report was printed"; }
printf 'ivs-run: --psg-log-out: output file exists, refusing to overwrite it\n' > "$tmp/want.err"
cmp -s "$tmp/runs/op-excl.err" "$tmp/want.err" || { ok=0; why operator-exclusive "stderr is not the one refusal line"; }
cmp -s "$opo/log.txt" "$opo/log.before" || { ok=0; why operator-exclusive "the existing file changed"; }
result runner-process.operator.exclusive
# The byte bound is a harness failure, not a truncation.
: > "$tmp/why"
ok=1
run_one "$tmp" op-max "$ivs_run" --content-dir "$opc" --audio-raw "$opo/small.raw" --audio-out-max-bytes 100 "$opscn"
judge op-max 14 harness-fail audio-out-max-bytes "" || ok=0
result runner-process.operator.max-bytes
# Every option once, numbers decimal digits only: a usage error is exit 14 with no report.
: > "$tmp/why"
ok=1
run_one "$tmp" op-twice "$ivs_run" --content-dir "$opc" --audio-raw "$opo/t1.raw" --audio-raw "$opo/t2.raw" "$opscn"
[ "$rc" -eq 14 ] && [ ! -s "$tmp/runs/op-twice.out" ] || { ok=0; why operator-options "--audio-raw twice: exit $rc"; }
run_one "$tmp" op-digits "$ivs_run" --content-dir "$opc" --audio-out-max-bytes 12x "$opscn"
[ "$rc" -eq 14 ] && [ ! -s "$tmp/runs/op-digits.out" ] || { ok=0; why operator-options "non-digit bound: exit $rc"; }
run_one "$tmp" op-zero "$ivs_run" --content-dir "$opc" --audio-out-max-bytes 0 "$opscn"
[ "$rc" -eq 14 ] && [ ! -s "$tmp/runs/op-zero.out" ] || { ok=0; why operator-options "zero bound: exit $rc"; }
[ ! -e "$opo/t1.raw" ] || { ok=0; why operator-options "a usage error created a file"; }
result runner-process.operator.options
# A run that ends harness-fail (exit 14) leaves no operator output file behind (review WR-01): a bound hit on
# each of the three files, and all three at once, remove the files this run created, so a retry with the same
# path is not blocked by "output file exists", and the report states no WAV (refpcm.frames and refpcm.sha256
# are `-`). The retry without the bound then succeeds into the same path. Every other outcome keeps its
# files: a budget timeout (exit 11, 252 bytes of audio by hand under --max-ticks 1000) leaves a complete file.
: > "$tmp/why"
ok=1
run_one "$tmp" op-f-raw "$ivs_run" --content-dir "$opc" --audio-raw "$opo/f.raw" --audio-out-max-bytes 100 "$opscn"
judge op-f-raw 14 harness-fail audio-out-max-bytes "" || ok=0
[ ! -e "$opo/f.raw" ] || { ok=0; why operator-failed "--audio-raw: the failed run left $opo/f.raw"; }
run_one "$tmp" op-f-log "$ivs_run" --content-dir "$opc" --psg-log-out "$opo/f.log" --audio-out-max-bytes 10 "$opscn"
judge op-f-log 14 harness-fail psg-log-out-max-bytes "" || ok=0
[ ! -e "$opo/f.log" ] || { ok=0; why operator-failed "--psg-log-out: the failed run left $opo/f.log"; }
run_one "$tmp" op-f-wav "$ivs_run" --content-dir "$opc" --audio-wav "$opo/f.wav" --audio-out-max-bytes 100 "$opscn"
judge op-f-wav 14 harness-fail wav-out-max-bytes "" || ok=0
[ ! -e "$opo/f.wav" ] || { ok=0; why operator-failed "--audio-wav: the failed run left $opo/f.wav"; }
[ "$(op_value op-f-wav refpcm.frames)" = - ] && [ "$(op_value op-f-wav refpcm.sha256)" = - ] \
  || { ok=0; why operator-failed "the report of the failed WAV run states refpcm.frames '$(op_value op-f-wav refpcm.frames)'"; }
run_one "$tmp" op-f-all "$ivs_run" --content-dir "$opc" --audio-raw "$opo/g.raw" --psg-log-out "$opo/g.log" \
  --audio-wav "$opo/g.wav" --audio-out-max-bytes 100 "$opscn"
[ "$rc" -eq 14 ] || { ok=0; why operator-failed "three files: exit $rc, expected 14"; }
for f in g.raw g.log g.wav; do
  [ ! -e "$opo/$f" ] || { ok=0; why operator-failed "three files: the failed run left $opo/$f"; }
done
run_one "$tmp" op-f-retry "$ivs_run" --content-dir "$opc" --audio-raw "$opo/f.raw" "$opscn"
judge op-f-retry 0 pass - "" || ok=0
sz=$(wc -c < "$opo/f.raw" 2> /dev/null | tr -d ' ')
[ -n "$sz" ] && [ "$sz" = "$(op_value op-f-retry output.audio.bytes)" ] \
  || { ok=0; why operator-failed "the retry file size '$sz', output.audio.bytes '$(op_value op-f-retry output.audio.bytes)'"; }
run_one "$tmp" op-f-keep "$ivs_run" --content-dir "$opc" --audio-raw "$opo/k.raw" --max-ticks 1000 "$opscn"
[ "$rc" -eq 11 ] || { ok=0; why operator-failed "budget timeout: exit $rc, expected 11"; }
sz=$(wc -c < "$opo/k.raw" 2> /dev/null | tr -d ' ')
[ "$sz" = 252 ] && [ "$sz" = "$(op_value op-f-keep output.audio.bytes)" ] \
  || { ok=0; why operator-failed "budget timeout: file size '$sz', expected 252 and output.audio.bytes"; }
result runner-process.operator.failed-run
# --update-golden never names an operator output file (review WR-02): the same string, or the same file under
# another spelling (`./g.raw`), is refused (exit 14, one stderr line, no report), and the run's own output files
# are not left behind; a distinct golden path works and leaves the raw file intact.
: > "$tmp/why"
ok=1
mkdir "$tmp/gold" || exit 1
printf 'ivs-run: --update-golden must not name an operator output file\n' > "$tmp/want.err"
for opt in --audio-raw --psg-log-out --audio-wav; do
  run_one "$tmp/gold" op-g-same "$ivs_run" --content-dir "$opc" "$opt" x.out --update-golden x.out "$opscn"
  [ "$rc" -eq 14 ] && [ ! -s "$tmp/runs/op-g-same.out" ] \
    || { ok=0; why operator-golden "$opt with the same string: exit $rc or a report"; }
  cmp -s "$tmp/runs/op-g-same.err" "$tmp/want.err" || { ok=0; why operator-golden "$opt: stderr is not the one refusal line"; }
  [ ! -e "$tmp/gold/x.out" ] || { ok=0; why operator-golden "$opt with the same string: left x.out"; }
  run_one "$tmp/gold" op-g-alias "$ivs_run" --content-dir "$opc" "$opt" x.out --update-golden ./x.out "$opscn"
  [ "$rc" -eq 14 ] && [ ! -s "$tmp/runs/op-g-alias.out" ] \
    || { ok=0; why operator-golden "$opt with ./x.out: exit $rc or a report"; }
  cmp -s "$tmp/runs/op-g-alias.err" "$tmp/want.err" || { ok=0; why operator-golden "$opt: alias stderr is not the one refusal line"; }
  [ ! -e "$tmp/gold/x.out" ] || { ok=0; why operator-golden "$opt with ./x.out: left x.out"; }
done
run_one "$tmp/gold" op-g-ok "$ivs_run" --content-dir "$opc" --audio-raw g.raw --update-golden g.digests "$opscn"
judge op-g-ok 0 pass - "" || ok=0
sz=$(wc -c < "$tmp/gold/g.raw" 2> /dev/null | tr -d ' ')
[ -n "$sz" ] && [ "$sz" = "$(op_value op-g-ok output.audio.bytes)" ] \
  || { ok=0; why operator-golden "a distinct golden path: raw file size '$sz'"; }
[ "$(sed -n '1p' "$tmp/gold/g.digests" 2> /dev/null)" = "# tier: deterministic-repeatability" ] \
  || { ok=0; why operator-golden "a distinct golden path: no golden written"; }
result runner-process.operator.golden-distinct

# Operator-only video outputs (plan 06-12, D-17, T-06-16, T-06-17): the same project-authored looping stand-in, run to tick
# 130000 (two frame ends, at 59736 and 119472), under --video-raw and --frame-ppm into the mktemp directory. By hand: two slots
# of 32 + 159 x 192 = 30560 bytes, so the raw file is 61120 bytes and equals output.video.bytes, the first slot's index field
# (bytes 8 to 15) is 0 and the second slot's (offset 30560 + 8) ends in 01; the PPM starts `P6`, `159 192`, `255` (15 bytes)
# and holds 3 x 30528 pixel bytes (91599 in all); both files are created mode 0600 (ls -l shows -rw-------).
opvid="$opc/operator-vid.ivss"
printf 'ivss 1\nid operator-vid\nprofile intv-2609-ntsc-family-p1\ncontent exec psg-prog.exec\ncontent grom zero-grom\nrun-to 130000 ticks\n' > "$opvid"
mode_of() { ls -l "$1" 2> /dev/null | cut -c1-10; }
: > "$tmp/why"
ok=1
run_one "$tmp" op-v "$ivs_run" --content-dir "$opc" --video-raw "$opo/v.vraw" --frame-ppm "$opo/v.ppm" "$opvid"
judge op-v 0 pass - "" || ok=0
sz=$(wc -c < "$opo/v.vraw" 2> /dev/null | tr -d ' ')
[ "$sz" = 61120 ] && [ "$sz" = "$(op_value op-v output.video.bytes)" ] \
  || { ok=0; why operator-video "raw file size '$sz', output.video.bytes '$(op_value op-v output.video.bytes)'"; }
[ "$(od -An -tx1 -j8 -N8 "$opo/v.vraw" | tr -d ' \n')" = 0000000000000000 ] \
  || { ok=0; why operator-video "the first slot's index field is not 0"; }
[ "$(od -An -tx1 -j30568 -N8 "$opo/v.vraw" | tr -d ' \n')" = 0000000000000001 ] \
  || { ok=0; why operator-video "the second slot's index field is not 1"; }
[ "$(mode_of "$opo/v.vraw")" = "-rw-------" ] || { ok=0; why operator-video "--video-raw mode '$(mode_of "$opo/v.vraw")', expected -rw-------"; }
psz=$(wc -c < "$opo/v.ppm" 2> /dev/null | tr -d ' ')
[ "$psz" = 91599 ] || { ok=0; why operator-video "ppm size '$psz', expected 91599"; }
[ "$(head -c 15 "$opo/v.ppm" | od -An -tx1 | tr -d ' \n')" = 50360a313539203139320a3235350a ] \
  || { ok=0; why operator-video "the ppm header is not P6, 159 192, 255"; }
[ "$(mode_of "$opo/v.ppm")" = "-rw-------" ] || { ok=0; why operator-video "--frame-ppm mode '$(mode_of "$opo/v.ppm")', expected -rw-------"; }
result runner-process.operator.video-raw

# BOOT-04: use the existing Lamp Tone and unstrobed runs. Both PPMs must be complete before the colour test.
picture_colours() {
  [ -f "$1" ] && [ "$(wc -c < "$1" | tr -d ' ')" = 91599 ] &&
    [ "$(od -An -tx1 -N15 "$1" | tr -d ' \n')" = 50360a313539203139320a3235350a ] || {
    printf '%s\n' ppm-shape
    return 2
  }
  _picture_colours=$(od -An -v -tu1 -j15 "$1" | awk '
    {
      for (i = 1; i <= NF; i++) {
        byte++
        if (byte % 3 == 1) red = $i
        if (byte % 3 == 2) green = $i
        if (byte % 3 == 0) seen[red SUBSEP green SUBSEP $i] = 1
      }
    }
    END {
      if (byte != 91584) exit 2
      for (rgb in seen) count++
      print count
    }') || return 2
  if [ "$_picture_colours" = 1 ]; then
    printf '%s\n' one-colour
    return 1
  fi
  printf '%s\n' "$_picture_colours"
}

: > "$tmp/why"
ok=1
judge rec-record 0 pass - "" || ok=0
_picture_raw="$tmp/rec/pass.vraw"
_picture_bytes=$(wc -c < "$_picture_raw" | tr -d ' ')
[ "$_picture_bytes" = 397280 ] && [ "$_picture_bytes" = "$(op_value rec-record output.video.bytes)" ] &&
  [ "$(op_value rec-record output.video.frames)" = 13 ] && [ "$(op_value rec-record video.chain.check)" = pass ] || {
  ok=0; why picture-liveness "Lamp Tone did not produce 13 whole, checked slots"
}
# Last header: frame 12, 159 by 192, with the display-enabled flag set.
[ "$(od -An -tx1 -j366728 -N20 "$_picture_raw" | tr -d ' \n')" = 000000000000000c0000009f000000c000000001 ] || {
  ok=0; why picture-last-slot "Lamp Tone did not export the expected last frame"
}
if _picture_count=$(picture_colours "$tmp/rec/pass.ppm"); then
  printf '# frame=12 distinct-colours=%s\n' "$_picture_count" >> "$tmp/results"
else
  ok=0; why picture-colours "Lamp Tone: $_picture_count"
fi
_picture_blank_rc=0
_picture_blank=$(picture_colours "$opo/v.ppm") || _picture_blank_rc=$?
if [ "$_picture_blank_rc" = 1 ] && [ "$_picture_blank" = one-colour ]; then
  printf '# picture-blank-stand-in=one-colour\n' >> "$tmp/results"
else
  ok=0; why picture-colours "unstrobed frame: expected one-colour refusal, got $_picture_blank_rc $_picture_blank"
fi
result runner-process.judge.picture-nonblank
# A scenario that delivers no frame (tick 3000) leaves an empty file, still mode 0600, and nothing else is created.
: > "$tmp/why"
ok=1
mkdir "$tmp/vempty" || exit 1
run_one "$tmp" op-v-empty "$ivs_run" --content-dir "$opc" --video-raw "$tmp/vempty/e.vraw" "$opscn"
judge op-v-empty 0 pass - "" || ok=0
[ -f "$tmp/vempty/e.vraw" ] && [ ! -s "$tmp/vempty/e.vraw" ] || { ok=0; why operator-video-empty "the file is missing or not empty"; }
[ "$(mode_of "$tmp/vempty/e.vraw")" = "-rw-------" ] || { ok=0; why operator-video-empty "mode '$(mode_of "$tmp/vempty/e.vraw")'"; }
[ "$(ls "$tmp/vempty" | wc -l | tr -d ' ')" = 1 ] || { ok=0; why operator-video-empty "other files were created"; }
# The empty file is said aloud (Phase 6 review IN-01): one stderr line, the exit code and the report unchanged; the same for --frame-ppm
# (the PPM case of the security residual); a run that delivers frames prints no such line.
printf 'ivs-run: --video-raw: no frame was delivered, the file is empty\n' > "$tmp/want.err"
cmp -s "$tmp/runs/op-v-empty.err" "$tmp/want.err" || { ok=0; why operator-video-empty "--video-raw: stderr is not the one no-frame line"; }
run_one "$tmp" op-v-empty-ppm "$ivs_run" --content-dir "$opc" --frame-ppm "$tmp/vempty/e.ppm" "$opscn"
judge op-v-empty-ppm 0 pass - "" || ok=0
[ -f "$tmp/vempty/e.ppm" ] && [ ! -s "$tmp/vempty/e.ppm" ] || { ok=0; why operator-video-empty "--frame-ppm: the file is missing or not empty"; }
[ "$(mode_of "$tmp/vempty/e.ppm")" = "-rw-------" ] || { ok=0; why operator-video-empty "--frame-ppm: mode '$(mode_of "$tmp/vempty/e.ppm")'"; }
printf 'ivs-run: --frame-ppm: no frame was delivered, the file is empty\n' > "$tmp/want.err"
cmp -s "$tmp/runs/op-v-empty-ppm.err" "$tmp/want.err" || { ok=0; why operator-video-empty "--frame-ppm: stderr is not the one no-frame line"; }
[ ! -s "$tmp/runs/op-v.err" ] || { ok=0; why operator-video-empty "a run that delivered frames wrote to stderr"; }
result runner-process.operator.video-raw-empty-run
# A run that ends harness-fail leaves no video output file (the Phase 5 rule, review WR-01): the byte bound on the raw file and on the
# PPM (a bound below its 91599 bytes), and an existing path is refused without touching it (exclusive create); the retry without
# the bound then succeeds into the same path.
: > "$tmp/why"
ok=1
run_one "$tmp" op-vf-raw "$ivs_run" --content-dir "$opc" --video-raw "$opo/f.vraw" --video-out-max-bytes 100 "$opvid"
judge op-vf-raw 14 harness-fail video-out-max-bytes "" || ok=0
[ ! -e "$opo/f.vraw" ] || { ok=0; why operator-video-failed "--video-raw: the failed run left f.vraw"; }
run_one "$tmp" op-vf-ppm "$ivs_run" --content-dir "$opc" --frame-ppm "$opo/f.ppm" --video-out-max-bytes 1000 "$opvid"
judge op-vf-ppm 14 harness-fail frame-ppm-out-max-bytes "" || ok=0
[ ! -e "$opo/f.ppm" ] || { ok=0; why operator-video-failed "--frame-ppm: the failed run left f.ppm"; }
run_one "$tmp" op-vf-retry "$ivs_run" --content-dir "$opc" --video-raw "$opo/f.vraw" "$opvid"
judge op-vf-retry 0 pass - "" || ok=0
cp "$opo/f.vraw" "$opo/f.before" || exit 1
run_one "$tmp" op-vf-excl "$ivs_run" --content-dir "$opc" --video-raw "$opo/f.vraw" "$opvid"
[ "$rc" -eq 14 ] && [ ! -s "$tmp/runs/op-vf-excl.out" ] || { ok=0; why operator-video-failed "an existing path: exit $rc or a report"; }
printf 'ivs-run: --video-raw: output file exists, refusing to overwrite it\n' > "$tmp/want.err"
cmp -s "$tmp/runs/op-vf-excl.err" "$tmp/want.err" || { ok=0; why operator-video-failed "an existing path: stderr is not the one refusal line"; }
cmp -s "$opo/f.vraw" "$opo/f.before" || { ok=0; why operator-video-failed "the existing file changed"; }
# Two outputs on one path (Phase 6 review IN-01/IN-05): refused before anything is created, with a message that names the clash and not
# an existing file (the path was free).
run_one "$tmp" op-vf-same "$ivs_run" --content-dir "$opc" --video-raw "$opo/same.out" --frame-ppm "$opo/same.out" "$opvid"
[ "$rc" -eq 14 ] && [ ! -s "$tmp/runs/op-vf-same.out" ] || { ok=0; why operator-video-failed "two outputs on one path: exit $rc or a report"; }
printf 'ivs-run: --frame-ppm: names the same path as --video-raw\n' > "$tmp/want.err"
cmp -s "$tmp/runs/op-vf-same.err" "$tmp/want.err" || { ok=0; why operator-video-failed "two outputs on one path: stderr is not the one clash line"; }
[ ! -e "$opo/same.out" ] || { ok=0; why operator-video-failed "two outputs on one path: a file was created"; }
# --update-golden follows the same rule (Phase 6 review WR-02): a run that ends harness-fail writes no golden and leaves an existing
# one byte-identical; no temporary file is left next to it; the retry without the bound writes the golden.
mkdir "$tmp/gfail" || exit 1
printf 'precious\n' > "$tmp/gfail/g.digests"
cp "$tmp/gfail/g.digests" "$tmp/gfail/g.before" || exit 1
run_one "$tmp/gfail" op-vf-gold "$ivs_run" --content-dir "$opc" --video-raw v.raw --video-out-max-bytes 100 --update-golden g.digests "$opvid"
judge op-vf-gold 14 harness-fail video-out-max-bytes "" || ok=0
cmp -s "$tmp/gfail/g.digests" "$tmp/gfail/g.before" || { ok=0; why operator-video-failed "a failed run changed the existing golden"; }
[ ! -e "$tmp/gfail/v.raw" ] || { ok=0; why operator-video-failed "the failed golden run left v.raw"; }
run_one "$tmp/gfail" op-vf-gold2 "$ivs_run" --content-dir "$opc" --video-raw v2.raw --video-out-max-bytes 100 --update-golden n.digests "$opvid"
judge op-vf-gold2 14 harness-fail video-out-max-bytes "" || ok=0
[ ! -e "$tmp/gfail/n.digests" ] || { ok=0; why operator-video-failed "a failed run wrote a new golden"; }
[ "$(ls "$tmp/gfail" | tr '\n' ' ')" = "g.before g.digests " ] || { ok=0; why operator-video-failed "files left next to the golden: $(ls "$tmp/gfail" | tr '\n' ' ')"; }
run_one "$tmp/gfail" op-vf-gold3 "$ivs_run" --content-dir "$opc" --update-golden g.digests "$opvid"
judge op-vf-gold3 0 pass - "" || ok=0
[ "$(sed -n '1p' "$tmp/gfail/g.digests" 2> /dev/null)" = "# tier: deterministic-repeatability" ] \
  || { ok=0; why operator-video-failed "the retry did not replace the golden"; }
[ "$(ls "$tmp/gfail" | tr '\n' ' ')" = "g.before g.digests " ] || { ok=0; why operator-video-failed "files left after the retry: $(ls "$tmp/gfail" | tr '\n' ' ')"; }
result runner-process.operator.video-raw-failed-run
# --update-golden never names a video output (review WR-02 copied): the same string or the same file under another spelling is
# refused (exit 14, one stderr line, no report) and the run's own output file is not left behind.
: > "$tmp/why"
ok=1
printf 'ivs-run: --update-golden must not name an operator output file\n' > "$tmp/want.err"
for opt in --video-raw --frame-ppm; do
  run_one "$tmp/gold" op-vg-same "$ivs_run" --content-dir "$opc" "$opt" v.out --update-golden v.out "$opvid"
  [ "$rc" -eq 14 ] && [ ! -s "$tmp/runs/op-vg-same.out" ] || { ok=0; why operator-video-golden "$opt with the same string: exit $rc or a report"; }
  cmp -s "$tmp/runs/op-vg-same.err" "$tmp/want.err" || { ok=0; why operator-video-golden "$opt: stderr is not the one refusal line"; }
  [ ! -e "$tmp/gold/v.out" ] || { ok=0; why operator-video-golden "$opt with the same string: left v.out"; }
  run_one "$tmp/gold" op-vg-alias "$ivs_run" --content-dir "$opc" "$opt" v.out --update-golden ./v.out "$opvid"
  [ "$rc" -eq 14 ] && [ ! -s "$tmp/runs/op-vg-alias.out" ] || { ok=0; why operator-video-golden "$opt with ./v.out: exit $rc or a report"; }
  cmp -s "$tmp/runs/op-vg-alias.err" "$tmp/want.err" || { ok=0; why operator-video-golden "$opt: alias stderr is not the one refusal line"; }
  [ ! -e "$tmp/gold/v.out" ] || { ok=0; why operator-video-golden "$opt with ./v.out: left v.out"; }
done
result runner-process.operator.video-raw-update-golden-refused
# A frame rendered from an owner image is derived art of rights-bearing content: --frame-ppm AND --video-raw (the same pixels as index
# bytes; Phase 6 review IN-01) are refused for a scenario that names `content exec user` (exit 14, one stderr line, no report, no file),
# before anything is created.
: > "$tmp/why"
ok=1
printf 'ivss 1\nid operator-user\nprofile intv-2609-ntsc-family-p1\ncontent exec user\ncontent grom zero-grom\nrun-to 1000 ticks\n' > "$opc/operator-user.ivss"
printf 'ivs-run: --frame-ppm refused: content user\n' > "$tmp/want.err"
run_one "$tmp" op-vu "$ivs_run" --content-dir "$opc" --frame-ppm "$opo/u.ppm" "$opc/operator-user.ivss"
[ "$rc" -eq 14 ] && [ ! -s "$tmp/runs/op-vu.out" ] || { ok=0; why operator-video-user "exit $rc or a report"; }
cmp -s "$tmp/runs/op-vu.err" "$tmp/want.err" || { ok=0; why operator-video-user "stderr is not the one refusal line"; }
[ ! -e "$opo/u.ppm" ] || { ok=0; why operator-video-user "a file was created"; }
printf 'ivs-run: --video-raw refused: content user\n' > "$tmp/want.err"
run_one "$tmp" op-vu-raw "$ivs_run" --content-dir "$opc" --video-raw "$opo/u.vraw" "$opc/operator-user.ivss"
[ "$rc" -eq 14 ] && [ ! -s "$tmp/runs/op-vu-raw.out" ] || { ok=0; why operator-video-user "--video-raw: exit $rc or a report"; }
cmp -s "$tmp/runs/op-vu-raw.err" "$tmp/want.err" || { ok=0; why operator-video-user "--video-raw: stderr is not the one refusal line"; }
[ ! -e "$opo/u.vraw" ] || { ok=0; why operator-video-user "--video-raw: a file was created"; }
result runner-process.operator.frame-ppm-refused-user-content
# The three derived audio outputs follow the same rule (plan 07-11, D-31, T-07-29): --audio-raw, --psg-log-out and --audio-wav are each
# refused for that scenario with exit 14, exactly one stderr line `ivs-run: <option> refused: content user`, no report and no file,
# before any output is created. refuse_user <slug> <option> <path> is the case runner-process.refuse-user.<slug>; the audio-raw case
# also gives all three options at once and requires the first of the fixed order (--audio-raw, --psg-log-out, --audio-wav) to be named
# and none of the three files to exist.
refuse_user() {
  : > "$tmp/why"
  ok=1
  printf 'ivs-run: %s refused: content user\n' "$2" > "$tmp/want.err"
  run_one "$tmp" "refuse-user-$1" "$ivs_run" --content-dir "$opc" "$2" "$3" "$opc/operator-user.ivss"
  [ "$rc" -eq 14 ] && [ "$hung" -eq 0 ] && [ ! -s "$tmp/runs/refuse-user-$1.out" ] || { ok=0; why refuse-user "$2: exit $rc, hung $hung or a report"; }
  cmp -s "$tmp/runs/refuse-user-$1.err" "$tmp/want.err" || { ok=0; why refuse-user "$2: stderr is not the one refusal line"; }
  [ ! -e "$3" ] || { ok=0; why refuse-user "$2: a file was created"; }
  if [ "$1" = audio-raw ]; then
    run_one "$tmp" refuse-user-all "$ivs_run" --content-dir "$opc" --audio-wav "$opo/ru-all.wav" --psg-log-out "$opo/ru-all.log" \
      --audio-raw "$opo/ru-all.raw" "$opc/operator-user.ivss"
    [ "$rc" -eq 14 ] && [ "$hung" -eq 0 ] && [ ! -s "$tmp/runs/refuse-user-all.out" ] || { ok=0; why refuse-user "all three: exit $rc, hung $hung or a report"; }
    cmp -s "$tmp/runs/refuse-user-all.err" "$tmp/want.err" || { ok=0; why refuse-user "all three: stderr is not the one --audio-raw line"; }
    [ ! -e "$opo/ru-all.wav" ] && [ ! -e "$opo/ru-all.log" ] && [ ! -e "$opo/ru-all.raw" ] || { ok=0; why refuse-user "all three: a file was created"; }
  fi
  result "runner-process.refuse-user.$1"
}
refuse_user audio-raw --audio-raw "$opo/ru.raw"
refuse_user psg-log-out --psg-log-out "$opo/ru.log"
refuse_user audio-wav --audio-wav "$opo/ru.wav"

# The cartridge role of the owner-local route (plan 14-03, SCN-03, criterion 4, D-47): a scenario that names all three user roles
# (`content exec user`, `content grom user`, `content cart user`) is refused for every one of the six derived-output options - exit 14,
# exactly one stderr line, no report on stdout and no file at the named path - and the snapshot rule is proved to be the ABSENCE of a
# seventh refusal: `--roundtrip-at-ticks` is accepted for the same scenario, writes nothing, and leaves the report equal to the plain
# run apart from host.calls. The runner's three refusal loops are already role-generic (runner/main.c: one loop over IVS_SCN_ROLES per
# output family), so this case is proof, not implementation. Project-made files only: zero-filled exec/grom images and a container the
# project's own wrap tool writes from a zero-filled flat file, all under this run's mktemp directory; the scenario is a scratch file, so
# no tracked scenario and no skip-ok row moves. The hook must have CUT: a run in which it made no cut would exercise nothing.
: > "$tmp/why"
ok=1
cuc="$tmp/cartuser"
mkdir "$cuc" || exit 1
cucscn="$cuc/cart-user.ivss"
cu_exec="$cuc/exec.bin"
cu_grom="$cuc/grom.bin"
cu_flat="$tmp/cartuser-flat.bin"
cu_cart="$tmp/cartuser-wrapped.ivsc"
dd if=/dev/zero of="$cu_exec" bs=8192 count=1 2> /dev/null || exit 1
dd if=/dev/zero of="$cu_grom" bs=2048 count=1 2> /dev/null || exit 1
dd if=/dev/zero of="$cu_flat" bs=8192 count=1 2> /dev/null || exit 1
printf 'ivss 1\nid cart-user\nprofile intv-2609-ntsc-family-p1\ncontent exec user\ncontent grom user\ncontent cart user\nrun-to 1000 ticks\n' \
  > "$cucscn"
cu_d1=
if [ -z "$flatwrap" ]; then
  ok=0; why cart-user-flatwrap 'the sixth argument (ivs_flatwrap) is missing: the case cannot build the container it loads'
else
  cu_d1=$("$flatwrap" "$cu_flat" 4000 "$cu_cart" 2> "$tmp/cu-wrap.err") \
    || { ok=0; why cart-user-flatwrap "ivs_flatwrap failed: $(sed -n '1p' "$tmp/cu-wrap.err")"; }
  [ "${#cu_d1}" -eq 64 ] || { ok=0; why cart-user-flatwrap "the printed digest is '$cu_d1'"; }
fi
# cu_refuse <slug> <option> <path> <stderr line>: one run per option; the refusal is the exit code, the one line, no report and no file.
cu_refuse() {
  printf 'ivs-run: %s\n' "$4" > "$tmp/cu.want.err"
  run_one "$tmp" "cu-$1" "$ivs_run" --content-dir "$cuc" --exec "$cu_exec" --grom "$cu_grom" --cart "$cu_cart" \
    "$2" "$3" "$cucscn"
  [ "$rc" -eq 14 ] && [ "$hung" -eq 0 ] && [ ! -s "$tmp/runs/cu-$1.out" ] \
    || { ok=0; why cart-user-refused "$2: exit $rc, hung $hung or a report on stdout"; }
  cmp -s "$tmp/runs/cu-$1.err" "$tmp/cu.want.err" \
    || { ok=0; why cart-user-refused "$2: stderr is not the one line 'ivs-run: $4'"; }
  [ ! -e "$3" ] || { ok=0; why cart-user-refused "$2: a file was created at $3"; }
}
cu_refuse frame-ppm --frame-ppm "$tmp/cu.ppm" '--frame-ppm refused: content user'
cu_refuse video-raw --video-raw "$tmp/cu.vraw" '--video-raw refused: content user'
cu_refuse audio-raw --audio-raw "$tmp/cu.raw" '--audio-raw refused: content user'
cu_refuse psg-log-out --psg-log-out "$tmp/cu.log" '--psg-log-out refused: content user'
cu_refuse audio-wav --audio-wav "$tmp/cu.wav" '--audio-wav refused: content user'
cu_refuse update-golden --update-golden "$tmp/cu.digests" 'golden refused: content user'
# The three audio options at once: the first of the fixed order (--audio-raw, --psg-log-out, --audio-wav) is the one named, and none of
# the three files exists afterwards.
run_one "$tmp" cu-all "$ivs_run" --content-dir "$cuc" --exec "$cu_exec" --grom "$cu_grom" --cart "$cu_cart" \
  --audio-wav "$tmp/cu-all.wav" --psg-log-out "$tmp/cu-all.log" --audio-raw "$tmp/cu-all.raw" "$cucscn"
[ "$rc" -eq 14 ] && [ "$hung" -eq 0 ] && [ ! -s "$tmp/runs/cu-all.out" ] \
  || { ok=0; why cart-user-refused "all three audio options: exit $rc, hung $hung or a report on stdout"; }
printf 'ivs-run: --audio-raw refused: content user\n' > "$tmp/cu.want.err"
cmp -s "$tmp/runs/cu-all.err" "$tmp/cu.want.err" \
  || { ok=0; why cart-user-refused 'all three audio options: stderr is not the one --audio-raw line'; }
for f in wav log raw; do
  [ ! -e "$tmp/cu-all.$f" ] || { ok=0; why cart-user-refused "all three audio options: a file was created ($tmp/cu-all.$f)"; }
done
# The snapshot rule (docs/owner-images.md): the save/restore hook fills a caller's buffer and chooses no file, so it is allowed for user
# content - the absence of a seventh refusal. The tick value is derived from the scenario's own `run-to` (half of it, so a 1000-tick run
# is cut once) rather than guessed, and a run that made no cut is a finding, not a pass.
if [ -z "$cu_d1" ]; then
  ok=0; why cart-user-snapshot 'no container was built: the snapshot limb cannot load a cartridge'
else
  run_one "$tmp" cu-plain "$ivs_run" --content-dir "$cuc" --exec "$cu_exec" --grom "$cu_grom" --cart "$cu_cart" "$cucscn"
  judge cu-plain 0 pass - "" || ok=0
  cu_to=$(sed -n 's/^run-to \([0-9][0-9]*\) ticks$/\1/p' "$cucscn")
  case $cu_to in '' | *[!0-9]*) ok=0; why cart-user-snapshot "the scenario's run-to is '$cu_to'"; cu_to=1000 ;; esac
  cu_rt=$((cu_to / 2))
  ls -A "$cuc" > "$tmp/cu.files.before" || exit 1
  run_one "$tmp" cu-rt "$ivs_run" --content-dir "$cuc" --exec "$cu_exec" --grom "$cu_grom" --cart "$cu_cart" \
    --roundtrip-at-ticks "$cu_rt" "$cucscn"
  judge cu-rt 0 pass - "" || ok=0
  same_body cu-rt "$tmp/runs/cu-plain.out" || ok=0
  cu_hc=$(rkey "$tmp/runs/cu-rt.out" host.calls)
  cu_pc=$(rkey "$tmp/runs/cu-plain.out" host.calls)
  case $cu_hc$cu_pc in
    '' | *[!0-9]*) ok=0; why cart-user-snapshot "host.calls is not a number (hook '$cu_hc', plain '$cu_pc')" ;;
    *) [ $((cu_hc - cu_pc)) -ge 2 ] \
         || { ok=0; why cart-user-snapshot "host.calls $cu_hc against the plain run's $cu_pc: the hook made no cut, so the snapshot rule was not exercised"; } ;;
  esac
  ls -A "$cuc" > "$tmp/cu.files.after" || exit 1
  cmp -s "$tmp/cu.files.before" "$tmp/cu.files.after" \
    || { ok=0; why cart-user-snapshot "the hook run changed the scratch tree: $(tr '\n' ' ' < "$tmp/cu.files.after")"; }
fi
result runner-process.cart-user.refuse-derived

# The wrap tool's container round-trips through the runner as `content cart user` (plan 14-03, SCN-03, criterion 3, D-47): the report's
# slot.cart.sha256 equals the digest the tool printed on stdout, slot.cart.length_bytes is the container's own size on disk, and the
# equality is proved live rather than vacuous - flipping ONE byte of the tool's input changes both the printed digest and the report's
# value, and the second half fails if the two digests are equal. The input byte is the first word's low half (00 -> 01, still at most
# $03FF, so the tool's word-range rule stays satisfied). The container, the flat file and both reports live under this run's mktemp
# directory; nothing is written into the tree. The `exec:` label stays `-`, so no line reads as a real-EXEC result.
: > "$tmp/why"
ok=1
if [ -z "$flatwrap" ]; then
  ok=0; why flatwrap-roundtrip 'the sixth argument (ivs_flatwrap) is missing: the round trip cannot be run'
else
  rt_flat="$tmp/rt-flat.bin"
  rt_a="$tmp/rt-a.ivsc"
  rt_b="$tmp/rt-b.ivsc"
  dd if=/dev/zero of="$rt_flat" bs=8192 count=1 2> /dev/null || exit 1
  rt_d1=$("$flatwrap" "$rt_flat" 4000 "$rt_a" 2> "$tmp/rt-wrap.err") \
    || { ok=0; why flatwrap-roundtrip "the first wrap failed: $(sed -n '1p' "$tmp/rt-wrap.err")"; }
  rt_size=$(wc -c < "$rt_a" 2> /dev/null | tr -d ' ')
  run_one "$tmp" rt-a "$ivs_run" --content-dir "$cuc" --exec "$cu_exec" --grom "$cu_grom" --cart "$rt_a" "$cucscn"
  judge rt-a 0 pass - "" || ok=0
  [ "$(op_value rt-a slot.cart.loaded)" = 1 ] \
    || { ok=0; why flatwrap-roundtrip "slot.cart.loaded '$(op_value rt-a slot.cart.loaded)'"; }
  [ "$(op_value rt-a slot.cart.status)" = ok ] \
    || { ok=0; why flatwrap-roundtrip "slot.cart.status '$(op_value rt-a slot.cart.status)'"; }
  [ -n "$rt_size" ] && [ "$(op_value rt-a slot.cart.length_bytes)" = "$rt_size" ] \
    || { ok=0; why flatwrap-roundtrip "slot.cart.length_bytes '$(op_value rt-a slot.cart.length_bytes)', the container is '$rt_size' bytes"; }
  [ -n "$rt_d1" ] && [ "$(op_value rt-a slot.cart.sha256)" = "$rt_d1" ] \
    || { ok=0; why flatwrap-roundtrip "slot.cart.sha256 '$(op_value rt-a slot.cart.sha256)', the tool printed '$rt_d1'"; }
  grep -q -x -F 'exec: -' "$tmp/runs/rt-a.out" || { ok=0; why flatwrap-roundtrip 'the report does not carry the `exec: -` label'; }
  # One byte of the tool's input moves: a judge that accepted the same digest twice would pass the equality above, so it is made to fail here.
  printf '\001' | dd of="$rt_flat" bs=1 seek=1 conv=notrunc 2> /dev/null || exit 1
  rt_d2=$("$flatwrap" "$rt_flat" 4000 "$rt_b" 2> "$tmp/rt-wrap2.err") \
    || { ok=0; why flatwrap-roundtrip "the second wrap failed: $(sed -n '1p' "$tmp/rt-wrap2.err")"; }
  if [ -z "$rt_d1" ] || [ -z "$rt_d2" ] || [ "$rt_d2" = "$rt_d1" ]; then
    ok=0; why flatwrap-roundtrip "the flipped input byte left the printed digest at '$rt_d1' (second '$rt_d2'): the equality is vacuous"
  fi
  run_one "$tmp" rt-b "$ivs_run" --content-dir "$cuc" --exec "$cu_exec" --grom "$cu_grom" --cart "$rt_b" "$cucscn"
  judge rt-b 0 pass - "" || ok=0
  [ -n "$rt_d2" ] && [ "$(op_value rt-b slot.cart.sha256)" = "$rt_d2" ] \
    || { ok=0; why flatwrap-roundtrip "the second run's slot.cart.sha256 '$(op_value rt-b slot.cart.sha256)', the tool printed '$rt_d2'"; }
fi
result runner-process.judge.flatwrap-roundtrip

# The wrap tool's container digested by the shim AND by the runner (plan 17-02, EV-08, criterion 3, W9). The join:
# both processes read the same container the wrap tool wrote, so the harness's `digest.images` for it must equal the
# runner's `digest.images` for it, and the runner's `slot.cart.sha256` must equal the digest the tool printed. The
# IMAGES domain serialises slot.cart.sha256 (core/src/machine/machine_digest.c), which is why no slot accessor is
# added: D-52 forbids one, and no new golden is needed for the join.
#
# Five limbs, each its own finding, and no digest value is typed: every limb is a relation between values observed
# in this case, so a changed container format is not a test edit.
#   (1) the harness accepted container A and its digest.images is compared at a positive frame count;
#   (2) the runner accepted container A, its digest.images equals the harness's, and its slot.cart.sha256 equals
#       the digest the tool printed;
#   (3) after ONE flipped input byte, both hold again for container B;
#   (4) both values MOVE between A and B (join-immobile), so an equality that ignored its input cannot pass;
#   (5) the committed stand-in built below is REFUSED by the same shim_join (join-images).
#
# The two content directories hold a copy of boot-stub-2.exec and the tool's container named lamp-tone.ivsc, because
# the harness reads those two literal names (tests/host/ivs_host_harness.c) and changing them would need new host
# surface. The scenario, the flat input, both content directories and every report live under this run's mktemp
# directory: nothing is written into the work tree, and the second wrap writes a NEW path because
# flatwrap-output-exists refuses an existing one. The `exec:` label names the project boot stub and says in words
# that it is not an EXEC, so no line can read as a real-EXEC result.
#
# One id, not two: plan 15's precedent for the same kind of join minted two extra committed ids (host-vacuous,
# host-digest-diff), and this phase's locked decision is one id at 0.10 cpu-s. The fifth limb reaches the same
# property - a stand-in that ignores its input, committed in the same commit, refused by the same check - at zero
# extra ids and zero extra process launches, and it is re-demonstrated on every gate run rather than once.
: > "$tmp/why"
ok=1
# shim_join <harness-out> <runner-out> <tool-digest> <token>: appends findings to the current why target, each
# prefixed by <token>, and returns non-zero when it appended one. The prefix is `join`, so the three findings are
# join-frames, join-images and join-cart-digest.
shim_join() {
  _sj_h=$1; _sj_r=$2; _sj_d=$3; _sj_t=$4
  _sj_rc=0
  _sj_f=$(sed -n 's/^frames //p' "$_sj_h" | head -n 1)
  case $_sj_f in
    '' | *[!0-9]*) why "$_sj_t-frames" "the harness reported no frame count ('$_sj_f'), so the drive cannot be judged"; _sj_rc=1 ;;
    *) [ "$_sj_f" -gt 0 ] || { why "$_sj_t-frames" "frames $_sj_f"; _sj_rc=1; } ;;
  esac
  _sj_hi=$(sed -n 's/^digest[.]images //p' "$_sj_h" | head -n 1)
  _sj_ri=$(sed -n 's/^digest[.]images //p' "$_sj_r" | head -n 1)
  if [ -z "$_sj_hi" ] || [ -z "$_sj_ri" ] || [ "$_sj_hi" != "$_sj_ri" ]; then
    why "$_sj_t-images" "the harness digested '${_sj_hi:-missing}' and the runner '${_sj_ri:-missing}': the two processes did not digest the same container"
    _sj_rc=1
  fi
  _sj_cs=$(sed -n 's/^slot[.]cart[.]sha256 //p' "$_sj_r" | head -n 1)
  if [ -z "$_sj_d" ] || [ "$_sj_cs" != "$_sj_d" ]; then
    why "$_sj_t-cart-digest" "slot.cart.sha256 '${_sj_cs:-missing}', the tool printed '${_sj_d:-missing}'"
    _sj_rc=1
  fi
  return "$_sj_rc"
}
if [ -z "$flatwrap" ]; then
  ok=0; why flatwrap-shim 'the sixth argument (ivs_flatwrap) is missing: the join cannot be run'
elif [ -z "$shim" ]; then
  ok=0; why flatwrap-shim 'the seventh argument (libivs_retro) is missing: the join cannot be run'
elif [ -z "$harness" ]; then
  ok=0; why flatwrap-shim 'the eighth argument (ivs_host_harness) is missing: the join cannot be run'
else
  fwshim="$tmp/fwshim"
  fwa="$fwshim/a"; fwb="$fwshim/b"; fwf="$fwshim/fakes"
  mkdir -p "$fwa" "$fwb" "$fwf" || exit 1
  fwflat="$tmp/fwshim-flat.bin"
  dd if=/dev/zero of="$fwflat" bs=8192 count=1 2> /dev/null || exit 1
  cp "$images/boot-stub-2.exec" "$fwa/boot-stub-2.exec" || exit 1
  cp "$images/boot-stub-2.exec" "$fwb/boot-stub-2.exec" || exit 1
  fwscn="$fwshim/flatwrap-shim.ivss"
  printf 'ivss 1\nid flatwrap-shim\nprofile intv-2609-ntsc-family-p1\ncontent exec boot-stub-2\ncontent grom zero-grom\ncontent cart lamp-tone.ivsc\nrun-to 1000 ticks\n' \
    > "$fwscn" || exit 1
  # (1) container A: the tool wraps 8192 zero bytes at base 4000, and the shim digests the result.
  fwd1=$("$flatwrap" "$fwflat" 4000 "$fwa/lamp-tone.ivsc" 2> "$tmp/fwshim-wrap1.err") \
    || { ok=0; why flatwrap-shim "the first wrap failed: $(sed -n '1p' "$tmp/fwshim-wrap1.err")"; }
  run_one "$tmp" fwshim-a-harness "$harness" "$shim" "$fwa"
  if [ "$hung" -eq 1 ] || [ "$rc" -ne 0 ]; then
    ok=0; why flatwrap-shim "the harness on container A exited $rc (hung $hung): $(sed -n 's/^fail //p' "$tmp/runs/fwshim-a-harness.out" | head -n 1)"
  fi
  # (2) the runner on the same container, judged as an ordinary pass run.
  run_one "$tmp" fwshim-a-run "$ivs_run" --content-dir "$fwa" "$fwscn"
  judge fwshim-a-run 0 pass - "" || ok=0
  if [ "$ok" -eq 1 ]; then
    shim_join "$tmp/runs/fwshim-a-harness.out" "$tmp/runs/fwshim-a-run.out" "$fwd1" join || ok=0
    grep -q -F -e 'exec: project boot stub contract 2, not an EXEC sha256=' "$tmp/runs/fwshim-a-run.out" \
      || { ok=0; why flatwrap-shim 'the report does not carry the boot-stub label on its exec: line, so a line could read as a real-EXEC result'; }
  fi
  # (3) ONE flipped input byte at offset 1 (the first word's high half, still at most 03FF so the tool's word-range
  # rule stays satisfied), wrapped into a NEW path and run the same way.
  printf '\001' | dd of="$fwflat" bs=1 seek=1 conv=notrunc 2> /dev/null || exit 1
  fwd2=$("$flatwrap" "$fwflat" 4000 "$fwb/lamp-tone.ivsc" 2> "$tmp/fwshim-wrap2.err") \
    || { ok=0; why flatwrap-shim "the second wrap failed: $(sed -n '1p' "$tmp/fwshim-wrap2.err")"; }
  run_one "$tmp" fwshim-b-harness "$harness" "$shim" "$fwb"
  if [ "$hung" -eq 1 ] || [ "$rc" -ne 0 ]; then
    ok=0; why flatwrap-shim "the harness on container B exited $rc (hung $hung): $(sed -n 's/^fail //p' "$tmp/runs/fwshim-b-harness.out" | head -n 1)"
  fi
  run_one "$tmp" fwshim-b-run "$ivs_run" --content-dir "$fwb" "$fwscn"
  judge fwshim-b-run 0 pass - "" || ok=0
  if [ "$ok" -eq 1 ]; then
    shim_join "$tmp/runs/fwshim-b-harness.out" "$tmp/runs/fwshim-b-run.out" "$fwd2" join || ok=0
  fi
  # (4) liveness: both values move with the input byte, so the equalities above are not satisfied by a stand-in that
  # ignores what it is given.
  if [ "$ok" -eq 1 ]; then
    fwi_a=$(sed -n 's/^digest[.]images //p' "$tmp/runs/fwshim-a-harness.out" | head -n 1)
    fwi_b=$(sed -n 's/^digest[.]images //p' "$tmp/runs/fwshim-b-harness.out" | head -n 1)
    if [ -z "$fwd1" ] || [ -z "$fwd2" ] || [ "$fwd1" = "$fwd2" ] \
        || [ -z "$fwi_a" ] || [ "$fwi_a" = "$fwi_b" ]; then
      ok=0; why join-immobile "the flipped input byte left the tool digest at '${fwd1:-missing}'/'${fwd2:-missing}' and digest.images at '${fwi_a:-missing}'/'${fwi_b:-missing}'"
    fi
  fi
  # (5) the committed stand-in: a harness report built here from the FIRST container's lines, judged against the
  # SECOND container's real runner report and the second container's tool digest. It must be refused with
  # join-images; an acceptance records judge-vacuous, because then the comparison proves nothing. The judgement runs
  # in a subshell with its own why target, so the stand-in's expected finding cannot set this case's verdict.
  if [ "$ok" -eq 1 ]; then
    # The guard must be able to fire (lesson 20): `grep ... || exit 1` would abort the whole suite on a report
    # with no matching line, so the judge-vacuous branch below could never run and the case would truncate the
    # TAP stream instead of naming the reason. A `!` test over the same grep makes the branch the only handler.
    if ! grep -E '^(frames|digest[.])' "$tmp/runs/fwshim-a-harness.out" > "$fwf/stand-in.out"; then
      ok=0; why judge-vacuous 'the stand-in was built from no lines of the first harness report'
    fi
  fi
  if [ "$ok" -eq 1 ]; then
    _fw_sj=0
    ( whytarget="$fwf/stand-in.why"; : > "$whytarget"; \
      shim_join "$fwf/stand-in.out" "$tmp/runs/fwshim-b-run.out" "$fwd2" join ) || _fw_sj=$?
    if [ "$_fw_sj" -eq 0 ]; then
      ok=0; why judge-vacuous 'shim_join accepted the stand-in that replays the first container against the second'
    elif ! grep -q -e '^join-images: ' "$fwf/stand-in.why"; then
      ok=0; why judge-wrong-reason "the stand-in was refused, but not with join-images: $(sed -n '1p' "$fwf/stand-in.why")"
    fi
  fi
fi
result runner-process.judge.flatwrap-shim

# Operator WAV (plan 05-10, D-20, D-21, T-05-26): the same stand-in under --audio-wav, into the mktemp directory.
# By hand: the report ends with refpcm.rate (48000), refpcm.frames and refpcm.sha256 right before report.end;
# the file is 44 + 2 x frames bytes (a mono 16-bit RIFF/WAVE file), begins with the four bytes RIFF and the
# header's data size field is 2 x frames; the key refpcm.sha256 is the SHA-256 of the file bytes (cmake -E
# sha256sum); a second run with the same path is refused (exit 14, one stderr line, no report) and leaves the
# file byte-identical; --wav-rate 8000 and a --wav-rate without --audio-wav are usage errors (exit 14, no report,
# no file). One run per preset, no slicing variants.
: > "$tmp/why"
ok=1
run_one "$tmp" op-wav "$ivs_run" --content-dir "$opc" --audio-wav "$opo/a.wav" "$opscn"
judge op-wav 0 pass - "" || ok=0
wframes=$(op_value op-wav refpcm.frames)
wsz=$(wc -c < "$opo/a.wav" 2> /dev/null | tr -d ' ')
wsha=$(cmake -E sha256sum "$opo/a.wav" 2> /dev/null | awk '{ print $1 }')
[ "$(op_value op-wav refpcm.rate)" = 48000 ] || { ok=0; why operator-wav "refpcm.rate '$(op_value op-wav refpcm.rate)'"; }
[ -n "$wframes" ] && [ "$wframes" -gt 0 ] && [ "$wsz" = "$((44 + 2 * wframes))" ] \
  || { ok=0; why operator-wav "file size '$wsz', refpcm.frames '$wframes'"; }
[ "$(od -An -tx1 -N4 "$opo/a.wav" | tr -d ' \n')" = 52494646 ] || { ok=0; why operator-wav "the first four bytes are not RIFF"; }
[ "$wsha" = "$(op_value op-wav refpcm.sha256)" ] && [ "${#wsha}" -eq 64 ] \
  || { ok=0; why operator-wav "sha256 of the file '$wsha', refpcm.sha256 '$(op_value op-wav refpcm.sha256)'"; }
[ "$(tail -n 5 "$tmp/runs/op-wav.out" | sed 's/ .*//' | tr '\n' ' ')" = "host.calls refpcm.rate refpcm.frames refpcm.sha256 report.end " ] \
  || { ok=0; why operator-wav "the refpcm keys are not right before report.end"; }
cp "$opo/a.wav" "$opo/a.before" || exit 1
run_one "$tmp" op-wav2 "$ivs_run" --content-dir "$opc" --audio-wav "$opo/a.wav" "$opscn"
[ "$rc" -eq 14 ] && [ ! -s "$tmp/runs/op-wav2.out" ] || { ok=0; why operator-wav "a second run with the same path: exit $rc"; }
printf 'ivs-run: --audio-wav: output file exists, refusing to overwrite it\n' > "$tmp/want.err"
cmp -s "$tmp/runs/op-wav2.err" "$tmp/want.err" || { ok=0; why operator-wav "stderr is not the one refusal line"; }
cmp -s "$opo/a.wav" "$opo/a.before" || { ok=0; why operator-wav "the existing file changed"; }
run_one "$tmp" op-wrate "$ivs_run" --content-dir "$opc" --audio-wav "$opo/r.wav" --wav-rate 8000 "$opscn"
[ "$rc" -eq 14 ] && [ ! -s "$tmp/runs/op-wrate.out" ] || { ok=0; why operator-wav "--wav-rate 8000: exit $rc"; }
run_one "$tmp" op-wlone "$ivs_run" --content-dir "$opc" --wav-rate 44100 "$opscn"
[ "$rc" -eq 14 ] && [ ! -s "$tmp/runs/op-wlone.out" ] || { ok=0; why operator-wav "--wav-rate without --audio-wav: exit $rc"; }
[ ! -e "$opo/r.wav" ] || { ok=0; why operator-wav "a usage error created a file"; }
result runner-process.refpcm.wav-written
# Reference PCM golden runs (plan 05-11, D-21, D7): per line `<scenario-id> <rate>` of
# data/expected/refpcm-scenarios.ids the scenario runs with `--audio-wav <file> --wav-rate <rate>` into a
# mktemp directory (never the repository); it must end exit 0 as the scenario inventory says, report the
# listed refpcm.rate and leave a WAV of 44 + 2 x refpcm.frames bytes. The report is kept in
# <IVS_TEST_OUT_DIR>/runner/<id>.refpcm.report so the golden step compares the .refpcm golden with it (dev
# and release). One run per preset, no slicing variants.
refpcm_inv="$root/data/expected/refpcm-scenarios.ids"
mkdir "$tmp/refpcm" || exit 1
while read -r rid rrate rrest; do
  case $rid in '' | '#'*) continue ;; esac
  ok=1
  : > "$tmp/why"
  if [ -z "$rrate" ] || [ -n "$rrest" ]; then
    ok=0; why inventory "not <scenario-id> <rate>"
  elif [ ! -f "$scen/$rid.ivss" ]; then
    ok=0; why inventory "no scenario file data/scenarios/$rid.ivss"
  else
    run_one "$tmp" "refpcm-$rid" "$ivs_run" --content-dir "$content" --audio-wav "$tmp/refpcm/$rid.wav" --wav-rate "$rrate" "$scen/$rid.ivss"
    judge "refpcm-$rid" 0 pass - "" || ok=0
    rfr=$(op_value "refpcm-$rid" refpcm.frames)
    rsz=$(wc -c < "$tmp/refpcm/$rid.wav" 2> /dev/null | tr -d ' ')
    [ "$(op_value "refpcm-$rid" refpcm.rate)" = "$rrate" ] || { ok=0; why refpcm "refpcm.rate '$(op_value "refpcm-$rid" refpcm.rate)', expected $rrate"; }
    [ -n "$rfr" ] && [ "$rfr" -gt 0 ] && [ "$rsz" = "$((44 + 2 * rfr))" ] \
      || { ok=0; why refpcm "file size '$rsz', refpcm.frames '$rfr'"; }
    if [ -n "$rep_dir" ] && [ -s "$tmp/runs/refpcm-$rid.out" ]; then
      cp "$tmp/runs/refpcm-$rid.out" "$rep_dir/$rid.refpcm.report" || { printf '# cannot write %s\n' "$rep_dir/$rid.refpcm.report" >&2; exit 1; }
    fi
  fi
  result "runner-process.refpcm.$rid"
done < "$refpcm_inv"
# The listening helper refuses a scenario with a `content ... user` line before it builds or runs anything
# (rights: derived audio of operator content stays out of shared records): exit 2, a message naming the rule.
: > "$tmp/why"
ok=1
run_one "$tmp" listen-user "$root/tools/listen-demo.sh" needs-user-exec
[ "$rc" -eq 2 ] || { ok=0; why listen-demo "exit $rc, expected 2"; }
[ ! -s "$tmp/runs/listen-user.out" ] || { ok=0; why listen-demo "output on stdout from a refusal"; }
grep -q -e 'content .* user' "$tmp/runs/listen-user.err" || { ok=0; why listen-demo "the message does not name the content user rule"; }
result runner-process.listen-demo.refuses-user

# The owner-local helper (plan 07-11, D-31, T-07-26 to T-07-28; docs/owner-images.md): its refusal, skip and identity cases, judged by exit
# code and one line of text, with no owner image anywhere: the only files are project-made zero-filled files of the exact sizes. Hermetic
# by construction: every case runs a COPY of the helper in a fresh scratch root (mktemp -d under this run's temp directory, outside the work
# tree), so the helper's own root, from its $0, is the scratch root and nothing of the repository can be read or written. The scratch root
# holds its own refs/ (locks and files written by the case), a copy of the template scenario and a link build/release/runner/ivs-run to the
# runner under test. The helper's TMPDIR is a directory outside every scratch root: a leftover there is a finding. CI and GITHUB_ACTIONS are
# set empty for every case except the two environment cases (the container and hosted gates set CI).
# By hand, the sizes are EXEC 8192 and GROM 2048 bytes; a lock is `<64 lower-case hex>  exec` and `<64 lower-case hex>  grom`; the nine cases:
# usage (exit 2), ci-env and github-actions-env (exit 2, checked before the absent-images skip), in-tree-path (exit 2: a path whose physical
# directory is inside the root but not under refs/, also by a `..` spelling and for a directory named -x), wrong-size (exit 2: too short, too long, a missing image of
# two, an image in a missing directory), missing-lock (exit 2; then --record writes the lock and a second --record refuses to replace it), bad-lock-line (exit 2, one token per defect), no-images-skip (exit 77 and the SKIPPED line, even
# when the directory of a path does not exist) and identity-mismatch (zero-filled files and a lock of 64 zero digits: the core's
# expect-sha256 refuses at load, exit 14, the report names IVS_E_DIGEST_MISMATCH, nothing was executed and nothing else was written).
or_tmpd="$tmp/or-tmpdir"
mkdir "$or_tmpd" || exit 1
or_ci_msg='owner-run: refusing to run in CI (CI or GITHUB_ACTIONS is set): owner images are never used there'
# The usage line carries the cartridge option since plan 14-03 (SCN-03): `--cart <cart-image>` is an option, never a third positional.
or_usage_msg='owner-run: usage: owner-run.sh [--preset dev|release] [--record] [--cart <cart-image>] <exec-image> <grom-image>'
or_lock_msg='owner-run: bad lock line: want 64 lower-case hex digits, two spaces, exec or grom'
or_z=$(printf '%064d' 0)
# or_scratch: a fresh scratch root in $sr.
or_scratch() {
  sr=$(mktemp -d "$tmp/owner-run-root.XXXXXX") || exit 1
  mkdir -p "$sr/tools" "$sr/data/scenarios" "$sr/build/release/runner" "$sr/refs" || exit 1
  cp "$root/tools/owner-run.sh" "$sr/tools/owner-run.sh" || exit 1
  cp "$scen/owner-exec-title.ivss" "$sr/data/scenarios/owner-exec-title.ivss" || exit 1
  ln -s "$ivs_run" "$sr/build/release/runner/ivs-run" || exit 1
}
# or_img <path> <bytes>: a project-made zero-filled file.
or_img() { dd if=/dev/zero of="$1" bs="$2" count=1 2> /dev/null || exit 1; }
# or_run <name> <CI> <GITHUB_ACTIONS> <helper arguments...>: the scratch copy as run or-<name> (its TMPDIR is $or_tmpd unless $or_tmp is set).
or_run() {
  _on=$1; _oc=$2; _og=$3; shift 3
  run_one "$tmp" "or-$_on" env "CI=$_oc" "GITHUB_ACTIONS=$_og" "TMPDIR=${or_tmp:-$or_tmpd}" sh "$sr/tools/owner-run.sh" "$@"
}
# or_same <file> <line>: 0 when the file holds exactly the one LF-terminated line <line>, or nothing when <line> is empty (shell builtins only,
# no process per check: these cases are cost-capped).
or_same() {
  _l1=; _l2=; _r1=0; _r2=0
  { IFS= read -r _l1 || _r1=1; IFS= read -r _l2 || _r2=1; } < "$1"
  if [ -z "$2" ]; then
    [ "$_r1" -eq 1 ] && [ -z "$_l1" ]
  else
    [ "$_r1" -eq 0 ] && [ "$_l1" = "$2" ] && [ "$_r2" -eq 1 ] && [ -z "$_l2" ]
  fi
}
# or_judge <name> <exit> <stdout line> <stderr line>: run or-<name> ended with the exit code, was not hung and wrote exactly that one stdout
# line and that one stderr line ('' for none). Findings owner-run-hung, owner-run-exit, owner-run-stdout, owner-run-stderr; returns 0 when
# it adds none.
or_judge() {
  found=0
  [ "$hung" -eq 0 ] || why owner-run-hung "still running after ${limit}s, stopped by the watchdog"
  [ "$rc" = "$2" ] || why owner-run-exit "exit $rc, expected $2"
  or_same "$tmp/runs/or-$1.out" "$3" || why owner-run-stdout "stdout is not exactly: $3 (got: $(sed -n '1,2p' "$tmp/runs/or-$1.out"))"
  or_same "$tmp/runs/or-$1.err" "$4" || why owner-run-stderr "stderr is not exactly: $4 (got: $(sed -n '1,2p' "$tmp/runs/or-$1.err"))"
  [ "$found" -eq 0 ]
}
# or_end: ends a case: nothing may be left in the helper's TMPDIR (finding owner-run-tmpdir), and the scratch root is removed.
or_end() {
  if [ -n "$(ls -A "$or_tmpd")" ]; then
    ok=0; why owner-run-tmpdir "left in the helper's TMPDIR: $(ls -A "$or_tmpd")"
    rm -rf "$or_tmpd"; mkdir "$or_tmpd"
  fi
  rm -rf "$sr"
}

: > "$tmp/why"
ok=1
or_scratch
or_run usage '' ''
or_judge usage 2 '' "$or_usage_msg" || ok=0
or_run usage '' '' --preset bogus "$sr/refs/a" "$sr/refs/b"
or_judge usage 2 '' "$or_usage_msg" || ok=0
# --cart names an argument: the option without a value is the usage refusal, not a positional that shifts the two images.
or_run usage '' '' --cart
or_judge usage 2 '' "$or_usage_msg" || ok=0
or_end
result runner-process.owner-run.usage

# Both environment variables refuse, and before the absent-images skip (the two paths do not exist, so an unchecked environment would skip).
: > "$tmp/why"
ok=1
or_scratch
or_run ci true '' "$sr/refs/a" "$sr/refs/b"
or_judge ci 2 '' "$or_ci_msg" || ok=0
or_end
result runner-process.owner-run.ci-env
: > "$tmp/why"
ok=1
or_scratch
or_run gha '' true "$sr/refs/a" "$sr/refs/b"
or_judge gha 2 '' "$or_ci_msg" || ok=0
or_end
result runner-process.owner-run.github-actions-env

# An image whose physical directory is inside the root but not under refs/ (also reached through a `..` spelling, and with only one image
# there) is refused.
: > "$tmp/why"
ok=1
or_scratch
mkdir "$sr/data/own"
or_img "$sr/data/own/e.bin" 8192
or_img "$sr/data/own/g.bin" 2048
or_run tree '' '' "$sr/data/own/e.bin" "$sr/data/own/g.bin"
or_judge tree 2 '' "owner-run: an image is inside the work tree outside refs/: $sr/data/own/e.bin" || ok=0
or_img "$sr/refs/e.bin" 8192
or_run tree '' '' "$sr/refs/e.bin" "$sr/refs/../data/own/g.bin"
or_judge tree 2 '' "owner-run: an image is inside the work tree outside refs/: $sr/refs/../data/own/g.bin" || ok=0
# A relative path whose directory is named like an option (-x) is a directory, not an option of cd: it resolves inside the root and is refused
# (an unresolved directory used to pass this check and reach the lock).
mkdir "$sr/-x"
or_img "$sr/-x/e.bin" 8192
or_img "$sr/-x/g.bin" 2048
run_one "$sr" or-tree env "CI=" "GITHUB_ACTIONS=" "TMPDIR=$or_tmpd" sh "$sr/tools/owner-run.sh" -x/e.bin -x/g.bin
or_judge tree 2 '' 'owner-run: an image is inside the work tree outside refs/: -x/e.bin' || ok=0
or_end
result runner-process.owner-run.in-tree-path

# Not a regular file of the exact size: too short, too long, a missing image of two (not the skip).
: > "$tmp/why"
ok=1
or_scratch
or_exec_msg='owner-run: the exec image is not a regular file of exactly 8192 bytes'
or_grom_msg='owner-run: the grom image is not a regular file of exactly 2048 bytes'
or_img "$sr/refs/short.bin" 8191
or_img "$sr/refs/e.bin" 8192
or_img "$sr/refs/long.bin" 2049
or_img "$sr/refs/g.bin" 2048
or_run size '' '' "$sr/refs/short.bin" "$sr/refs/g.bin"
or_judge size 2 '' "$or_exec_msg" || ok=0
or_run size '' '' "$sr/refs/e.bin" "$sr/refs/long.bin"
or_judge size 2 '' "$or_grom_msg" || ok=0
or_run size '' '' "$sr/refs/e.bin" "$sr/refs/none.bin"
or_judge size 2 '' "$or_grom_msg" || ok=0
or_run size '' '' "$sr/refs/e.bin" "$sr/refs/nodir/g.bin"
or_judge size 2 '' "$or_grom_msg" || ok=0
or_end
result runner-process.owner-run.wrong-size

# Right-sized files and no lock.
: > "$tmp/why"
ok=1
or_scratch
or_img "$sr/refs/e.bin" 8192
or_img "$sr/refs/g.bin" 2048
or_run nolock '' '' "$sr/refs/e.bin" "$sr/refs/g.bin"
or_judge nolock 2 '' 'owner-run: no lock refs/owner-images.sha256 (write it with --record)' || ok=0
# --record writes the lock from the two files (the digests of 8192 and of 2048 zero bytes, pinned here from an independent tool) and goes on;
# a TMPDIR that does not exist ends it right after the write, before anything is executed. A second --record refuses to replace the lock.
or_tmp="$tmp/no-such-dir"
or_run record '' '' --record "$sr/refs/e.bin" "$sr/refs/g.bin"
or_tmp=
or_judge record 2 '' 'owner-run: cannot make a temporary directory' || ok=0
printf '%s\n' '9f1dcbc35c350d6027f98be0f5c8b43b42ca52b7604459c0c42be3aa88913d47  exec' 'e5a00aa9991ac8a5ee3109844d84a55583bd20572ad3ffcd42792f3c36b183ad  grom' \
  > "$tmp/or.want"
cmp -s "$sr/refs/owner-images.sha256" "$tmp/or.want" || { ok=0; why owner-run-record "the recorded lock is not the digests of the two zero-filled files"; }
or_run record '' '' --record "$sr/refs/e.bin" "$sr/refs/g.bin"
or_judge record 2 '' 'owner-run: refs/owner-images.sha256 exists: remove it to record again' || ok=0
or_end
result runner-process.owner-run.missing-lock

# A lock line must be exactly 64 lower-case hex digits, two spaces and exec or grom, once each; one defect per run, one token each.
: > "$tmp/why"
ok=1
or_scratch
or_img "$sr/refs/e.bin" 8192
or_img "$sr/refs/g.bin" 2048
or_up=A$(printf '%063d' 0)
or_short=$(printf '%063d' 0)
# or_badlock <expected stderr line> <lock line>...: writes the lock (one argument per line) and runs the helper once.
or_badlock() {
  or_want=$1; shift
  printf '%s\n' "$@" > "$sr/refs/owner-images.sha256"
  or_run lock '' '' "$sr/refs/e.bin" "$sr/refs/g.bin"
  or_judge lock 2 '' "$or_want" || ok=0
}
or_badlock "$or_lock_msg" "$or_up  exec" "$or_z  grom"
or_badlock "$or_lock_msg" "$or_short  exec" "$or_z  grom"
or_badlock "$or_lock_msg" "$or_z exec" "$or_z  grom"
or_badlock 'owner-run: bad lock line: the role is not exec or grom' "$or_z  exec" "$or_z  cart"
or_badlock 'owner-run: bad lock: exec or grom is missing' "$or_z  exec"
or_end
result runner-process.owner-run.bad-lock-line

# Neither image exists: the SKIPPED line and exit 77, checked before any path or file check (a directory that does not exist is no refusal).
: > "$tmp/why"
ok=1
or_scratch
or_run skip '' '' "$sr/refs/none-a" "$sr/refs/none-b"
or_judge skip 77 'SKIPPED owner-run: no operator images (D11)' '' || ok=0
or_run skip '' '' "$sr/no-such-dir/a" "$sr/no-such-dir/b"
or_judge skip 77 'SKIPPED owner-run: no operator images (D11)' '' || ok=0
or_end
result runner-process.owner-run.no-images-skip

# A lock that does not match the loaded bytes: zero-filled project files of the exact sizes and a lock of 64 zero digits. The helper passes
# the lock digests to the core as expect-sha256 lines and the core refuses at load (IVS_E_DIGEST_MISMATCH), so the report says so, nothing was
# executed (cpu.run_state unreset), the banner is the first stdout line, stderr is empty and the scratch root holds no file but its own.
: > "$tmp/why"
ok=1
or_scratch
or_img "$sr/refs/e.bin" 8192
or_img "$sr/refs/g.bin" 2048
printf '%s  exec\n%s  grom\n' "$or_z" "$or_z" > "$sr/refs/owner-images.sha256"
or_run mismatch '' '' "$sr/refs/e.bin" "$sr/refs/g.bin"
[ "$rc" -eq 14 ] && [ "$hung" -eq 0 ] || { ok=0; why owner-run-exit "exit $rc (hung $hung), expected 14"; }
[ ! -s "$tmp/runs/or-mismatch.err" ] || { ok=0; why owner-run-stderr "stderr is not empty"; }
[ "$(sed -n '1p' "$tmp/runs/or-mismatch.out")" = "OWNER-LOCAL RUN (D11): inputs are the owner's, not redistributable, not run in CI, not evidence, no claim" ] \
  || { ok=0; why owner-run-banner "the first stdout line is not the banner"; }
grep -q '^outcome\.detail load-refused role=exec status=IVS_E_DIGEST_MISMATCH' "$tmp/runs/or-mismatch.out" \
  || { ok=0; why owner-run-identity "the report does not name the digest mismatch at load"; }
grep -q -x 'cpu.run_state unreset' "$tmp/runs/or-mismatch.out" || { ok=0; why owner-run-identity "the machine was run"; }
find "$sr" ! -type d | sed "s|^$sr/||" | sort > "$tmp/or.files"
printf '%s\n' build/release/runner/ivs-run data/scenarios/owner-exec-title.ivss refs/e.bin refs/g.bin refs/owner-images.sha256 tools/owner-run.sh \
  | sort > "$tmp/or.want"
cmp -s "$tmp/or.files" "$tmp/or.want" || { ok=0; why owner-run-files "the scratch root holds other files: $(tr '\n' ' ' < "$tmp/or.files")"; }
or_end
result runner-process.owner-run.identity-mismatch

# The cartridge pass path of the owner-local route (plan 14-03, SCN-03, criterion 4, D-47): `--cart <file>` is an OPTION of the helper, and
# with it the helper inserts one `content cart user` line into its temporary copy, forwards `--cart` to the runner, and the run loads an
# EXEC image and the container. Project-made files only: zero-filled refs/e.bin (8192) and refs/g.bin (2048), and a container the
# project's own wrap tool wrote into refs/ from a zero-filled flat file. The report's slot.cart.sha256 must be the digest the tool printed,
# the `exec:` label stays `-` (nothing reads as a real-EXEC result), and the outcome, exit code and outcome.detail are pinned to what this
# run MEASURED (recorded in the plan's SUMMARY), not to the research's prediction: the inserted `content cart user` line moves the halted
# step's scenario line from 23 to 24. The pass direction is then proved able to fail: after --record, one byte of refs/e.bin is flipped and
# the same run is refused at load (IVS_E_DIGEST_MISMATCH, exit 14), so neither half can pass alone. A container inside the work tree outside
# refs/ is refused exactly as the other two images are, which is why the cartridge joins the helper's location loop.
: > "$tmp/why"
ok=1
or_scratch
or_img "$sr/refs/e.bin" 8192
or_img "$sr/refs/g.bin" 2048
or_img "$sr/refs/flat.bin" 8192
mkdir "$sr/data/own" || exit 1
oc_d1=
if [ -z "$flatwrap" ]; then
  ok=0; why owner-run-cart 'the sixth argument (ivs_flatwrap) is missing: the case cannot build the container it loads'
else
  oc_d1=$("$flatwrap" "$sr/refs/flat.bin" 4000 "$sr/refs/c.ivsc" 2> "$tmp/oc-wrap.err") \
    || { ok=0; why owner-run-cart "ivs_flatwrap failed: $(sed -n '1p' "$tmp/oc-wrap.err")"; }
  [ "${#oc_d1}" -eq 64 ] || { ok=0; why owner-run-cart "the printed digest is '$oc_d1'"; }
  cp "$sr/refs/c.ivsc" "$sr/data/own/c.ivsc" || exit 1
  # A cartridge inside the work tree outside refs/ is refused by the same location rule as the two images.
  or_run carttree '' '' --cart "$sr/data/own/c.ivsc" "$sr/refs/e.bin" "$sr/refs/g.bin"
  or_judge carttree 2 '' "owner-run: an image is inside the work tree outside refs/: $sr/data/own/c.ivsc" || ok=0
  # --record writes the two-role lock from the two images and goes on; with no --cart this run is also the no-cartridge path.
  or_run record '' '' --record "$sr/refs/e.bin" "$sr/refs/g.bin"
  [ "$hung" -eq 0 ] || { ok=0; why owner-run-cart 'the --record run was stopped by the watchdog'; }
  [ ! -s "$tmp/runs/or-record.err" ] || { ok=0; why owner-run-cart "the --record run wrote on stderr: $(sed -n '1p' "$tmp/runs/or-record.err")"; }
  cp "$tmp/runs/or-record.out" "$tmp/oc-nocart.report" || exit 1
  # The lock keeps exactly two roles: no cartridge line was recorded, and the run without --cart names no cartridge role.
  [ "$(grep -c . "$sr/refs/owner-images.sha256")" -eq 2 ] \
    || { ok=0; why owner-run-cart "the lock has $(grep -c . "$sr/refs/owner-images.sha256") lines, expected 2"; }
  or_run cartpass '' '' --cart "$sr/refs/c.ivsc" "$sr/refs/e.bin" "$sr/refs/g.bin"
  [ "$hung" -eq 0 ] || { ok=0; why owner-run-cart 'the cartridge run was stopped by the watchdog'; }
  [ "$rc" -eq 10 ] || { ok=0; why owner-run-cart "exit $rc, expected 10"; }
  [ ! -s "$tmp/runs/or-cartpass.err" ] || { ok=0; why owner-run-cart "stderr is not empty: $(sed -n '1p' "$tmp/runs/or-cartpass.err")"; }
  [ "$(sed -n '1p' "$tmp/runs/or-cartpass.out")" = "OWNER-LOCAL RUN (D11): inputs are the owner's, not redistributable, not run in CI, not evidence, no claim" ] \
    || { ok=0; why owner-run-cart 'the first stdout line is not the banner'; }
  grep -q -x -F 'slot.exec.loaded 1' "$tmp/runs/or-cartpass.out" || { ok=0; why owner-run-cart 'slot.exec.loaded is not 1'; }
  grep -q -x -F 'slot.cart.loaded 1' "$tmp/runs/or-cartpass.out" || { ok=0; why owner-run-cart 'slot.cart.loaded is not 1'; }
  grep -q -x -F "slot.cart.sha256 $oc_d1" "$tmp/runs/or-cartpass.out" \
    || { ok=0; why owner-run-cart "slot.cart.sha256 is not the digest the tool printed ('$oc_d1')"; }
  grep -q -x -F 'exec: -' "$tmp/runs/or-cartpass.out" || { ok=0; why owner-run-cart 'the report does not carry the `exec: -` label'; }
  grep -q -x -F 'outcome guest-fail' "$tmp/runs/or-cartpass.out" || { ok=0; why owner-run-cart 'outcome is not guest-fail'; }
  grep -q -x -F 'exit.code 10' "$tmp/runs/or-cartpass.out" || { ok=0; why owner-run-cart 'exit.code is not 10'; }
  grep -q -x -F 'outcome.detail stop step=1 line=24 expected=target got=halted' "$tmp/runs/or-cartpass.out" \
    || { ok=0; why owner-run-cart "outcome.detail is '$(sed -n 's/^outcome\.detail //p' "$tmp/runs/or-cartpass.out")'"; }
  # The one-byte EXEC mutation, after --record: the core refuses at load, so the pinned pass report is not met.
  printf '\001' | dd of="$sr/refs/e.bin" bs=1 seek=0 conv=notrunc 2> /dev/null || exit 1
  or_run mutate '' '' --cart "$sr/refs/c.ivsc" "$sr/refs/e.bin" "$sr/refs/g.bin"
  [ "$hung" -eq 0 ] || { ok=0; why owner-run-cart 'the mutated EXEC run was stopped by the watchdog'; }
  [ "$rc" -eq 14 ] || { ok=0; why owner-run-cart "the mutated EXEC run: exit $rc, expected 14"; }
  grep -q '^outcome\.detail load-refused role=exec status=IVS_E_DIGEST_MISMATCH' "$tmp/runs/or-mutate.out" \
    || { ok=0; why owner-run-cart 'the mutated EXEC run does not name the digest mismatch at load'; }
  grep -q -x 'cpu.run_state unreset' "$tmp/runs/or-mutate.out" || { ok=0; why owner-run-cart 'the mutated EXEC run executed the machine'; }
  # The scratch root holds no file but the ones this case wrote.
  find "$sr" ! -type d | sed "s|^$sr/||" | sort > "$tmp/oc.files"
  printf '%s\n' build/release/runner/ivs-run data/own/c.ivsc data/scenarios/owner-exec-title.ivss refs/c.ivsc refs/e.bin refs/flat.bin \
    refs/g.bin refs/owner-images.sha256 tools/owner-run.sh | sort > "$tmp/oc.want"
  cmp -s "$tmp/oc.files" "$tmp/oc.want" \
    || { ok=0; why owner-run-cart "the scratch root holds other files: $(tr '\n' ' ' < "$tmp/oc.files")"; }
fi
or_end
result runner-process.judge.owner-run-cart-pass

# ---- the owner-local display-path sweep probe (plan 19-02, VID-07, criterion 5; docs/owner-images.md) ----
# tools/disc-sweep.sh is the probe, and it is not a gate step: its sweep needs the operator's own EXEC image, which the gate never has, so the
# gate judges the probe's CONTAINMENT and never its sweep. Each case runs a COPY of the helper in a fresh scratch root outside the work tree
# (its own tools/, data/scenarios/, build/release/runner/ivs-run and refs/), so the helper's root, taken from its $0, is the scratch root and
# nothing of the repository can be read or written. The only images are project-made zero-filled files of the exact sizes (EXEC 8192, GROM
# 2048). Three cases: ci-refusal (the environment refused with exit 2, one line, nothing on stdout); output-tree (the output path refused in
# three spellings - the literal path, a `..` spelling and a path through a symlink to a directory inside the root - each with exit 2 and no
# file left behind, then the same write under refs/ accepted and its table written); bound (a run count above the fixed bound refused before
# any run and before the output exists, and the helper's own skip: exit 77 with its SKIPPED line, a different code from the scenario's exit
# 13, both of which the criterion needs).
ds_tmpd="$tmp/ds-tmpdir"
mkdir "$ds_tmpd" || exit 1
ds_ci_msg='disc-sweep: refusing to run in CI (CI or GITHUB_ACTIONS is set): owner images are never used there'
# ds_scratch: a fresh scratch root in $sr.
ds_scratch() {
  sr=$(mktemp -d "$tmp/disc-sweep-root.XXXXXX") || exit 1
  mkdir -p "$sr/tools" "$sr/data/scenarios" "$sr/build/release/runner" "$sr/refs" || exit 1
  cp "$root/tools/disc-sweep.sh" "$sr/tools/disc-sweep.sh" || exit 1
  cp "$scen/disc-sweep-probe.ivss" "$sr/data/scenarios/disc-sweep-probe.ivss" || exit 1
  ln -s "$ivs_run" "$sr/build/release/runner/ivs-run" || exit 1
}
# ds_img <path> <bytes>: a project-made zero-filled file.
ds_img() { dd if=/dev/zero of="$1" bs="$2" count=1 2> /dev/null || exit 1; }
# ds_run <name> <CI> <GITHUB_ACTIONS> <helper arguments...>: the scratch copy as run ds-<name>, with its TMPDIR outside every scratch root.
ds_run() {
  _dn=$1; _dc=$2; _dg=$3; shift 3
  run_one "$tmp" "ds-$_dn" env "CI=$_dc" "GITHUB_ACTIONS=$_dg" "TMPDIR=$ds_tmpd" sh "$sr/tools/disc-sweep.sh" "$@"
}
# ds_judge <name> <exit> <stdout line> <stderr line>: the judgement or_judge makes, for the probe's runs ('' for no line).
ds_judge() {
  found=0
  [ "$hung" -eq 0 ] || why disc-sweep-hung "still running after ${limit}s, stopped by the watchdog"
  [ "$rc" = "$2" ] || why disc-sweep-exit "exit $rc, expected $2"
  or_same "$tmp/runs/ds-$1.out" "$3" || why disc-sweep-stdout "stdout is not exactly: $3 (got: $(sed -n '1,2p' "$tmp/runs/ds-$1.out"))"
  or_same "$tmp/runs/ds-$1.err" "$4" || why disc-sweep-stderr "stderr is not exactly: $4 (got: $(sed -n '1,2p' "$tmp/runs/ds-$1.err"))"
  [ "$found" -eq 0 ]
}
# ds_end: ends a case: nothing may be left in the helper's TMPDIR (finding disc-sweep-tmpdir), and the scratch root is removed.
ds_end() {
  if [ -n "$(ls -A "$ds_tmpd")" ]; then
    ok=0; why disc-sweep-tmpdir "left in the helper's TMPDIR: $(ls -A "$ds_tmpd")"
    rm -rf "$ds_tmpd"; mkdir "$ds_tmpd"
  fi
  rm -rf "$sr"
}

# The CI refusal: both environment variables at once, then GITHUB_ACTIONS alone, each before the absent-images skip (the two paths do not
# exist, so an unchecked environment would skip instead of refusing).
: > "$tmp/why"
ok=1
ds_scratch
ds_run ci true true --out "$sr/refs/x.tsv" "$sr/refs/a" "$sr/refs/b"
ds_judge ci 2 '' "$ds_ci_msg" || ok=0
ds_run gha '' true --out "$sr/refs/x.tsv" "$sr/refs/a" "$sr/refs/b"
ds_judge gha 2 '' "$ds_ci_msg" || ok=0
ds_end
result runner-process.disc-sweep.ci-refusal

# The output-path rule, in the three spellings the flatwrap rule must answer the same way: the literal path inside the root outside refs/, a
# spelling through `..`, and a path through a symlink to a directory inside the root. Each is refused with exit 2, leaves no file, and names
# refs/. Then the same write under the scratch root's refs/ is ACCEPTED: the helper runs its six bounded runs and writes its table, which is
# the positive half - a rule that refused every output would pass the three negative limbs alone.
: > "$tmp/why"
ok=1
ds_scratch
ds_img "$sr/refs/e.bin" 8192
ds_img "$sr/refs/g.bin" 2048
ln -s "$sr/data" "$sr/link" || exit 1
for ds_sp in "$sr/data/probe.tsv" "$sr/refs/../data/probe.tsv" "$sr/link/probe.tsv"; do
  ds_run tree '' '' --out "$ds_sp" "$sr/refs/e.bin" "$sr/refs/g.bin"
  ds_judge tree 2 '' "disc-sweep: the output $ds_sp is inside the work tree outside refs/" || ok=0
  [ ! -e "$sr/data/probe.tsv" ] || { ok=0; why disc-sweep-blind-write "the refused output $ds_sp was created"; }
done
ds_run treeok '' '' --out "$sr/refs/probe.tsv" "$sr/refs/e.bin" "$sr/refs/g.bin"
ds_judge treeok 0 '' '' || ok=0
[ -s "$sr/refs/probe.tsv" ] || { ok=0; why disc-sweep-no-table "the accepted write left no table under refs/"; }
# The table holds the swept offsets and the run's own words, and never an image identity: six offsets, and no digest-shaped token anywhere.
[ "$(grep -c -E '^[0-9]+ ' "$sr/refs/probe.tsv")" -eq 6 ] \
  || { ok=0; why disc-sweep-table "the table does not hold one line per swept offset"; }
! grep -q -E '[0-9a-f]{64}' "$sr/refs/probe.tsv" || { ok=0; why disc-sweep-table "the table holds a digest"; }
ds_end
result runner-process.disc-sweep.output-tree

# The bounds. A run count above the fixed bound is refused with exit 2 before any run and before the output exists (the refusal names the
# bound, so the case and the helper cannot drift); `--max-runs 2` is then honoured as a CAP - two rows, the first two offsets in list order, and
# a header naming the cap and the list length - which is the limb that fails if the option goes back to being inert above the refusal; and the
# helper's own skip, exit 77 with the SKIPPED line and no output, is a different code from the scenario's exit 13 and both are needed.
: > "$tmp/why"
ok=1
ds_scratch
ds_img "$sr/refs/e.bin" 8192
ds_img "$sr/refs/g.bin" 2048
ds_run bound '' '' --max-runs 100000 --out "$sr/refs/bound.tsv" "$sr/refs/e.bin" "$sr/refs/g.bin"
ds_judge bound 2 '' 'disc-sweep: the run count 100000 is above the bound 16' || ok=0
[ ! -e "$sr/refs/bound.tsv" ] || { ok=0; why disc-sweep-bound-write "the refused run count created its output"; }
# An accepted, in-range value must change what the sweep does, or the option's only effects are its two refusals. Two rows, the first two
# offsets in list order (a cap truncates the walk; it does not resample it), and a header that states the cap against the list length.
ds_run cap '' '' --max-runs 2 --out "$sr/refs/cap.tsv" "$sr/refs/e.bin" "$sr/refs/g.bin"
ds_judge cap 0 '' '' || ok=0
[ "$(grep -c -E '^[0-9]+ ' "$sr/refs/cap.tsv")" -eq 2 ] \
  || { ok=0; why disc-sweep-cap "the capped sweep wrote $(grep -c -E '^[0-9]+ ' "$sr/refs/cap.tsv") offset rows, expected 2"; }
[ "$(sed -n 's/^\([0-9]*\) .*/\1/p' "$sr/refs/cap.tsv" | tr '\n' ' ')" = '14000 14934 ' ] \
  || { ok=0; why disc-sweep-cap "the capped sweep did not sweep the first two offsets in list order: $(sed -n 's/^\([0-9]*\) .*/\1/p' "$sr/refs/cap.tsv" | tr '\n' ' ')"; }
grep -q -F '# disc-sweep: 2 of 6 offsets (run-count cap 2, bound 16)' "$sr/refs/cap.tsv" \
  || { ok=0; why disc-sweep-cap "the table header does not state the cap and the list length: $(sed -n '1p' "$sr/refs/cap.tsv")"; }
ds_run skip '' '' --out "$sr/refs/skip.tsv" "$sr/refs/absent-e.bin" "$sr/refs/absent-g.bin"
ds_judge skip 77 'SKIPPED disc-sweep: no operator images (D11)' '' || ok=0
[ ! -e "$sr/refs/skip.tsv" ] || { ok=0; why disc-sweep-skip-write "the skip created its output"; }
ds_end
result runner-process.disc-sweep.bound

# ---- the owner-local per-frame displayed probe (plan 63-05, FLK-01, D-103, D-111; docs/owner-images.md, docs/video/flicker-classification.md) ----
# tools/flicker-probe.sh is the probe, and it is not a gate step: run mode needs the operator's own images, which the gate never
# has, so the gate judges the probe's CONTAINMENT and CLASSIFICATION and never an owner run. Each case runs a COPY of the helper
# in a fresh scratch root outside the work tree (its own tools/, build/release/runner/ivs-run, data/ and refs/), so the helper's
# root, taken from its $0, is the scratch root and nothing of the repository can be read or written. The only images are
# project-made zero-filled files of the exact shapes (EXEC 8192, GROM 2048). Four cases: ci-refusal (run mode refuses the
# environment with exit 2, one stderr line, nothing on stdout, before the absent-images skip); output-tree (literal, `..` and
# symlink spellings refused with exit 2 and no file, then the same write under refs/ accepted with a table of frame rows only and
# no digest); bound (a --frames value above 4096 refused before any run and before the output exists, --frames 20 honoured in two
# 16-frame batches, and the helper's own skip 77); classify (classify mode with CI set reads only the named synthetic reports and
# prints the named flag, with the malformed report a `fail report` line and exit 1). A fifth id is the stand-in judge: a probe
# output that suppresses its named flag is judge-vacuous and one that reports another flag is judge-wrong-reason.
fp_tmpd="$tmp/fp-tmpdir"
mkdir "$fp_tmpd" || exit 1
fp_ci_msg='flicker-probe: refusing to run in CI (CI or GITHUB_ACTIONS is set): owner images are never used there'
# fp_scratch: a fresh scratch root in $sr.
fp_scratch() {
  sr=$(mktemp -d "$tmp/flicker-probe-root.XXXXXX") || exit 1
  mkdir -p "$sr/tools" "$sr/build/release/runner" "$sr/data" "$sr/refs" || exit 1
  cp "$root/tools/flicker-probe.sh" "$sr/tools/flicker-probe.sh" || exit 1
  ln -s "$ivs_run" "$sr/build/release/runner/ivs-run" || exit 1
}
# fp_img <path> <bytes>: a project-made zero-filled file.
fp_img() { dd if=/dev/zero of="$1" bs="$2" count=1 2> /dev/null || exit 1; }
# fp_run <name> <CI> <GITHUB_ACTIONS> <helper arguments...>: the scratch copy as run fp-<name>, TMPDIR outside every scratch root.
fp_run() {
  _fn=$1; _fc=$2; _fg=$3; shift 3
  run_one "$tmp" "fp-$_fn" env "CI=$_fc" "GITHUB_ACTIONS=$_fg" "TMPDIR=$fp_tmpd" sh "$sr/tools/flicker-probe.sh" "$@"
}
# fp_judge <name> <exit> <stdout line> <stderr line>: the judgement ds_judge makes, for the probe's runs ('' for no line).
fp_judge() {
  found=0
  [ "$hung" -eq 0 ] || why flicker-probe-hung "still running after ${limit}s, stopped by the watchdog"
  [ "$rc" = "$2" ] || why flicker-probe-exit "exit $rc, expected $2"
  or_same "$tmp/runs/fp-$1.out" "$3" || why flicker-probe-stdout "stdout is not exactly: $3 (got: $(sed -n '1,2p' "$tmp/runs/fp-$1.out"))"
  or_same "$tmp/runs/fp-$1.err" "$4" || why flicker-probe-stderr "stderr is not exactly: $4 (got: $(sed -n '1,2p' "$tmp/runs/fp-$1.err"))"
  [ "$found" -eq 0 ]
}
# fp_judge_status <name> <exit>: as fp_judge but for a run that legitimately prints output (classify mode): checks the exit code
# and that the watchdog did not stop it, and says nothing about stdout.
fp_judge_status() {
  found=0
  [ "$hung" -eq 0 ] || why flicker-probe-hung "still running after ${limit}s, stopped by the watchdog"
  [ "$rc" = "$2" ] || why flicker-probe-exit "exit $rc, expected $2"
  [ "$found" -eq 0 ]
}
# fp_end: ends a case: nothing may be left in the helper's TMPDIR, and the scratch root is removed.
fp_end() {
  if [ -n "$(ls -A "$fp_tmpd")" ]; then
    ok=0; why flicker-probe-tmpdir "left in the helper's TMPDIR: $(ls -A "$fp_tmpd")"
    rm -rf "$fp_tmpd"; mkdir "$fp_tmpd"
  fi
  rm -rf "$sr"
}
# fp_classify_check <output> <expected flag>: the ONE check the classify case and the stand-in judge share. 0 when the
# output's `flags` word equals the expected word. On disagreement it sets fp_reason to `judge-vacuous` (the named flag never
# fired: no word, or none) or `judge-wrong-reason` (a different flag), the same literal vocabulary the C judges print, and
# returns 1. A judge that only ever passed, or a classifier that only ever printed `none`, cannot satisfy both branches.
fp_classify_check() {
  _fpf=$(awk '{ for (i = 1; i < NF; i++) if ($i == "flags") { print $(i + 1); exit } }' "$1")
  if [ "$2" = none ]; then
    if [ "$_fpf" = none ]; then return 0; fi
    fp_reason=judge-wrong-reason; return 1
  fi
  if [ -z "$_fpf" ] || [ "$_fpf" = none ]; then fp_reason=judge-vacuous; return 1; fi
  if [ "$_fpf" = "$2" ]; then return 0; fi
  fp_reason=judge-wrong-reason; return 1
}

# The CI refusal: both variables at once, then GITHUB_ACTIONS alone. The two image paths do not exist, so an unchecked
# environment would skip (77) instead of refusing (2): the refusal is what proves run mode is mode-scoped.
: > "$tmp/why"
ok=1
fp_scratch
fp_run ci true true --frames 4 --out "$sr/refs/x.tsv" "$sr/refs/a" "$sr/refs/b"
fp_judge ci 2 '' "$fp_ci_msg" || ok=0
fp_run gha '' true --frames 4 --out "$sr/refs/x.tsv" "$sr/refs/a" "$sr/refs/b"
fp_judge gha 2 '' "$fp_ci_msg" || ok=0
fp_end
result runner-process.flicker-probe.ci-refusal

# The output-path rule, in the three spellings the flatwrap rule must answer the same way: the literal path inside the root
# outside refs/, a spelling through `..`, and a path through a symlink to a directory inside the root. Each is refused with exit
# 2, leaves no file, and names refs/. Then the same write under the scratch root's refs/ is ACCEPTED: the probe runs its 20
# frames in two batches and writes its table, which holds frame rows only and no digest-shaped token.
: > "$tmp/why"
ok=1
fp_scratch
fp_img "$sr/refs/e.bin" 8192
fp_img "$sr/refs/g.bin" 2048
ln -s "$sr/data" "$sr/link" || exit 1
for fp_sp in "$sr/data/probe.tsv" "$sr/refs/../data/probe.tsv" "$sr/link/probe.tsv"; do
  fp_run tree '' '' --frames 20 --out "$fp_sp" "$sr/refs/e.bin" "$sr/refs/g.bin"
  fp_judge tree 2 '' "flicker-probe: the output $fp_sp is inside the work tree outside refs/" || ok=0
  [ ! -e "$sr/data/probe.tsv" ] || { ok=0; why flicker-probe-blind-write "the refused output $fp_sp was created"; }
done
fp_run treeok '' '' --frames 20 --out "$sr/refs/probe.tsv" "$sr/refs/e.bin" "$sr/refs/g.bin"
fp_judge treeok 0 '' '' || ok=0
[ -s "$sr/refs/probe.tsv" ] || { ok=0; why flicker-probe-no-table "the accepted write left no table under refs/"; }
[ "$(grep -c '^frame ' "$sr/refs/probe.tsv")" -eq 20 ] \
  || { ok=0; why flicker-probe-table "the table holds $(grep -c '^frame ' "$sr/refs/probe.tsv") frame rows, expected 20"; }
[ -z "$(grep -v '^#' "$sr/refs/probe.tsv" | grep -v '^frame [0-9][0-9]* displayed \(yes\|no\|-\)$')" ] \
  || { ok=0; why flicker-probe-table "the table holds a line that is not a frame row"; }
! grep -q -E '[0-9a-f]{64}' "$sr/refs/probe.tsv" || { ok=0; why flicker-probe-table "the table holds a digest"; }
fp_end
result runner-process.flicker-probe.output-tree

# The bounds. A --frames value above 4096 is refused with exit 2 before any run and before the output exists (the refusal
# names the bound, so the case and the helper cannot drift); --frames 20 is then honoured and writes frames 0..19 in two batches
# (the header states the batch size); and the helper's own skip, exit 77 with the SKIPPED line and no output, is a different
# code from the scenario's exit 13 and both are needed.
: > "$tmp/why"
ok=1
fp_scratch
fp_img "$sr/refs/e.bin" 8192
fp_img "$sr/refs/g.bin" 2048
fp_run bound '' '' --frames 100000 --out "$sr/refs/bound.tsv" "$sr/refs/e.bin" "$sr/refs/g.bin"
fp_judge bound 2 '' 'flicker-probe: the frame count 100000 is above the bound 4096' || ok=0
[ ! -e "$sr/refs/bound.tsv" ] || { ok=0; why flicker-probe-bound-write "the refused frame count created its output"; }
fp_run twenty '' '' --frames 20 --out "$sr/refs/twenty.tsv" "$sr/refs/e.bin" "$sr/refs/g.bin"
fp_judge twenty 0 '' '' || ok=0
[ "$(sed -n 's/^frame \([0-9][0-9]*\) displayed .*/\1/p' "$sr/refs/twenty.tsv" | tr '\n' ' ')" = '0 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 ' ] \
  || { ok=0; why flicker-probe-bound "the twenty-frame table is not frames 0..19 in order: $(sed -n 's/^frame \([0-9][0-9]*\) displayed .*/\1/p' "$sr/refs/twenty.tsv" | tr '\n' ' ')"; }
grep -q -F '# flicker-probe: 20 frames in batches of at most 16' "$sr/refs/twenty.tsv" \
  || { ok=0; why flicker-probe-bound "the table header does not state the batch size: $(sed -n '1p' "$sr/refs/twenty.tsv")"; }
fp_run skip '' '' --frames 4 --out "$sr/refs/skip.tsv" "$sr/refs/absent-e.bin" "$sr/refs/absent-g.bin"
fp_judge skip 77 'SKIPPED flicker-probe: no operator images (D11)' '' || ok=0
[ ! -e "$sr/refs/skip.tsv" ] || { ok=0; why flicker-probe-skip-write "the skip created its output"; }
# WR-03: a positional with a space is passed as one argument, never re-split. Both images are zero-filled and the EXEC name
# carries a space; a re-split would turn it into two positionals (usage refusal, exit 2) or misassign the GROM (skip, exit
# 77). The run must reach the runner and write a table (exit 0).
cp "$sr/refs/e.bin" "$sr/refs/e space.bin" || exit 1
fp_run space '' '' --frames 2 --out "$sr/refs/space.tsv" "$sr/refs/e space.bin" "$sr/refs/g.bin"
fp_judge space 0 '' '' || ok=0
[ -s "$sr/refs/space.tsv" ] || { ok=0; why flicker-probe-arg "the space-path run left no table"; }
fp_end
result runner-process.flicker-probe.bound

# The classify mode, with CI set: it reads only the named synthetic runner-format reports (project-authored test inputs, no
# image byte) and applies the same per-index rule as the pure C classifier. steady prints none; extra-blank, dropped-frame and
# stalled-transition each print exactly their named flag; the malformed report is refused with one `fail report` line and exit 1,
# which is what makes the parser fail closed on a real runner report (its non-assert lines cannot satisfy this grammar).
: > "$tmp/why"
ok=1
fp_scratch
mkdir -p "$sr/tests/flicker/reports" || exit 1
cp "$root"/tests/flicker/reports/*.report "$sr/tests/flicker/reports/" || exit 1
fp_run clf-steady true '' --classify "$sr/tests/flicker/reports/steady.report" --expect yes,yes,yes,yes
fp_judge_status clf-steady 0 || ok=0
fp_classify_check "$tmp/runs/fp-clf-steady.out" none || { ok=0; why flicker-probe-classify "steady: $fp_reason"; }
for fp_spec in 'extra-blank yes,yes,yes' 'dropped-frame yes,yes,yes' 'stalled-transition yes,yes,no'; do
  _fk=${fp_spec% *}; _fe=${fp_spec#* }
  fp_run "clf-$_fk" true '' --classify "$sr/tests/flicker/reports/$_fk.report" --expect "$_fe"
  fp_judge_status "clf-$_fk" 0 || ok=0
  fp_classify_check "$tmp/runs/fp-clf-$_fk.out" "$_fk" \
    || { ok=0; why flicker-probe-classify "$_fk: $fp_reason"; }
done
fp_run clf-malformed true '' --classify "$sr/tests/flicker/reports/malformed.report" --expect yes,yes,no
[ "$hung" -eq 0 ] || { ok=0; why flicker-probe-malformed "the malformed report hung the probe"; }
[ "$rc" -eq 1 ] || { ok=0; why flicker-probe-malformed "exit $rc, expected 1"; }
grep -q '^fail report ' "$tmp/runs/fp-clf-malformed.out" \
  || { ok=0; why flicker-probe-malformed "the malformed report did not print a 'fail report' line: $(sed -n '1p' "$tmp/runs/fp-clf-malformed.out")"; }
# WR-01: match is vector equality, not "no flag fired". dropped-frame.report observes yes,-,yes; an expected blank at index 1
# must not match a missing observation, and because expected-blank-vs-missing is not one of the four flag branches the flags
# stay none - exactly the false agreement the old probe printed as match 1.
fp_run clf-mismatch true '' --classify "$sr/tests/flicker/reports/dropped-frame.report" --expect yes,no,yes
fp_judge_status clf-mismatch 0 || ok=0
grep -q ' match 0 flags none$' "$tmp/runs/fp-clf-mismatch.out" \
  || { ok=0; why flicker-probe-classify "the differing vector did not report match 0: $(sed -n '1p' "$tmp/runs/fp-clf-mismatch.out")"; }
fp_end
result runner-process.flicker-probe.classify

# The stand-in judge (FLK-01, the same fp_classify_check the classify case runs): a stand-in probe output that SUPPRESSES its
# named flag must be rejected as judge-vacuous, and one that reports a DIFFERENT flag as judge-wrong-reason. The exact stand-in
# for the named flag must pass, so the judge is not simply refusing everything.
: > "$tmp/why"
ok=1
printf 'frames 3 blank 1 content 2 missing 0 blank-runs 1 content-runs 2 transitions 2 first-blank 1 last-blank 1 terminal-blank 0 pattern CBC match 0 flags none\n' > "$tmp/fp-vacuous.txt"
printf 'frames 3 blank 0 content 2 missing 1 blank-runs 0 content-runs 2 transitions 2 first-blank -1 last-blank -1 terminal-blank 0 pattern CMC match 0 flags dropped-frame\n' > "$tmp/fp-wrong.txt"
printf 'frames 3 blank 1 content 2 missing 0 blank-runs 1 content-runs 2 transitions 2 first-blank 1 last-blank 1 terminal-blank 0 pattern CBC match 0 flags extra-blank\n' > "$tmp/fp-right.txt"
fp_reason=
if fp_classify_check "$tmp/fp-vacuous.txt" extra-blank; then
  ok=0; why flicker-probe-judge-vacuous 'a stand-in that suppresses its named flag was accepted'
elif [ "$fp_reason" != judge-vacuous ]; then
  ok=0; why flicker-probe-judge-vacuous "the suppressed stand-in was rejected as $fp_reason, expected judge-vacuous"
fi
fp_reason=
if fp_classify_check "$tmp/fp-wrong.txt" extra-blank; then
  ok=0; why flicker-probe-judge-wrong 'a stand-in reporting another flag was accepted'
elif [ "$fp_reason" != judge-wrong-reason ]; then
  ok=0; why flicker-probe-judge-wrong "the wrong-flag stand-in was rejected as $fp_reason, expected judge-wrong-reason"
fi
fp_classify_check "$tmp/fp-right.txt" extra-blank \
  || { ok=0; why flicker-probe-judge "the exact stand-in for extra-blank was refused: $fp_reason"; }
result runner-process.judge.flicker-probe-wrong-reason

# The per-frame blocked-write counts (FLK-06). Expected rows are typed from docs/video/diag-flicker-1-derivation.md section (e),
# frozen before the probe existed. The late and skip runs both show a blank frame and differ in its count. The stand-in is the
# late run's own output with every count forced to 0, a probe that ignores the counter: the same judge must refuse it. The
# last limb runs tools/flicker-probe.sh --counts in a scratch root and requires the same rows in the table it writes.
: > "$tmp/why"
ok=1
: > "$tmp/bc-none"
# bc_log <file> <c0 hex8>: a project-authored one-event input log.
bc_log() {
  printf 'ivsl 1\nscenario blank-counts\nprofile intv-2609-ntsc-family-p1\ncontent project\nat_tick 0 c0=%s c1=00000000\n' "$2" > "$1"
}
# bc_rows <row>...: each row is "<displayed> <count> <stop>", numbered from frame 0.
bc_rows() {
  _k=0
  for _r in "$@"; do
    # shellcheck disable=SC2086
    set -- $_r
    printf 'frame %s displayed %s blocked-writes %s stop IVS_STOP_%s\n' "$_k" "$1" "$2" "$3"
    _k=$((_k + 1))
  done
}
# bc_judge <expected> <observed>: 0 when the observed rows are exactly the expected ones.
bc_judge() { cmp -s "$1" "$2"; }
bc_rows 'no 0 FRAME' 'no 1 FRAME' 'yes 0 FRAME' '- 0 CPU_HALTED' > "$tmp/bc-late.exp"
bc_rows 'no 1 FRAME' 'no 0 FRAME' 'yes 0 FRAME' '- 0 CPU_HALTED' > "$tmp/bc-early.exp"
bc_rows 'no 0 FRAME' 'yes 0 FRAME' 'no 0 FRAME' 'yes 0 FRAME' > "$tmp/bc-skip.exp"
bc_rows 'no 0 FRAME' 'yes 0 FRAME' 'yes 0 FRAME' 'yes 0 FRAME' > "$tmp/bc-steady.exp"
if [ -z "$blank" ] || [ ! -x "$blank" ]; then
  ok=0; why blank-counts-absent 'no built ivs_blank_probe'
else
  dd if=/dev/zero of="$tmp/bc-grom" bs=2048 count=1 2> /dev/null || exit 1
  bc_log "$tmp/bc-late.ivsl" 00000002
  bc_log "$tmp/bc-early.ivsl" 00000004
  bc_log "$tmp/bc-skip.ivsl" 00000001
  for _bc in 'late boot-stub.exec flicker-edge.ivsc' 'early boot-stub.exec flicker-edge.ivsc' \
    'skip boot-stub-2.exec flicker-vbl.ivsc' 'steady boot-stub-2.exec flicker-vbl.ivsc'; do
    # shellcheck disable=SC2086
    set -- $_bc
    _log=
    [ "$1" = steady ] || _log="$tmp/bc-$1.ivsl"
    run_one "$tmp" "bc-$1" "$blank" --frames 4 --exec "$content/$2" --grom "$tmp/bc-grom" --cart "$content/$3" \
      ${_log:+--replay-input} ${_log:+"$_log"}
    [ "$hung" -eq 0 ] && [ "$rc" -eq 0 ] || { ok=0; why blank-counts-run "$1: exit $rc"; }
    bc_judge "$tmp/bc-$1.exp" "$tmp/runs/bc-$1.out" \
      || { ok=0; why blank-counts-rows "$1: $(tr '\n' ';' < "$tmp/runs/bc-$1.out")"; }
  done
  sed 's/blocked-writes [0-9][0-9]*/blocked-writes 0/' "$tmp/runs/bc-late.out" > "$tmp/bc-ignores"
  [ -s "$tmp/bc-ignores" ] || { ok=0; why blank-counts-vacuous 'the stand-in is empty'; }
  ! bc_judge "$tmp/bc-late.exp" "$tmp/bc-ignores" || { ok=0; why judge-vacuous 'a probe that ignores the counter was accepted'; }
  fp_scratch
  mkdir -p "$sr/build/release/tests" || exit 1
  ln -s "$blank" "$sr/build/release/tests/ivs_blank_probe" || exit 1
  cp "$content/boot-stub.exec" "$sr/refs/e.bin" && cp "$tmp/bc-grom" "$sr/refs/g.bin" \
    && cp "$content/flicker-edge.ivsc" "$sr/refs/c.ivsc" && cp "$tmp/bc-late.ivsl" "$sr/refs/i.ivsl" || exit 1
  fp_run counts '' '' --counts --frames 4 --replay-input "$sr/refs/i.ivsl" --out "$sr/refs/counts.txt" \
    "$sr/refs/e.bin" "$sr/refs/g.bin" "$sr/refs/c.ivsc"
  fp_judge counts 0 '' '' || ok=0
  sed '/^#/d' "$sr/refs/counts.txt" > "$tmp/bc-table" 2> /dev/null || : > "$tmp/bc-table"
  bc_judge "$tmp/bc-late.exp" "$tmp/bc-table" || { ok=0; why blank-counts-table "$(tr '\n' ';' < "$tmp/bc-table")"; }
  fp_end
fi
result runner-process.judge.blank-counts

# The output-vs-input guard (review CR-01): the header is written with `> "$out"` before any run, so an --out that names an
# input image would truncate it first, and a symlink at an allowed refs/ path would redirect that write onto its target. The
# guard refuses exit 2 before any write: a same-path output and a symlink to the image are each refused and the image byte
# count is unchanged. The image is the scratch copy, so a guard failure would show the truncation here.
: > "$tmp/why"
ok=1
fp_scratch
fp_img "$sr/refs/e.bin" 8192
fp_img "$sr/refs/g.bin" 2048
fp_run samepath '' '' --frames 2 --out "$sr/refs/e.bin" "$sr/refs/e.bin" "$sr/refs/g.bin"
fp_judge samepath 2 '' "flicker-probe: the output $sr/refs/e.bin resolves to the input $sr/refs/e.bin" || ok=0
[ "$(wc -c < "$sr/refs/e.bin" | tr -d ' ')" = 8192 ] \
  || { ok=0; why flicker-probe-overwrite "the refused same-path output truncated the image to $(wc -c < "$sr/refs/e.bin" | tr -d ' ') bytes"; }
ln -s "$sr/refs/e.bin" "$sr/refs/out.tsv" || exit 1
fp_run symlink '' '' --frames 2 --out "$sr/refs/out.tsv" "$sr/refs/e.bin" "$sr/refs/g.bin"
fp_judge symlink 2 '' "flicker-probe: the output $sr/refs/out.tsv is a symlink: refusing to write through it" || ok=0
[ "$(wc -c < "$sr/refs/e.bin" | tr -d ' ')" = 8192 ] \
  || { ok=0; why flicker-probe-overwrite "the symlink output wrote through to the image ($(wc -c < "$sr/refs/e.bin" | tr -d ' ') bytes)"; }
fp_end
result runner-process.flicker-probe.same-path

# The image-containment rule (review WR-04): an image whose physical directory is inside the scratch work tree but outside
# refs/ is refused with exit 2 naming the rule, and no output is created. The output-tree case exercises only the output rule;
# without this, the rule that keeps owner images out of the tracked tree could regress silently.
: > "$tmp/why"
ok=1
fp_scratch
fp_img "$sr/refs/g.bin" 2048
fp_img "$sr/data/x.bin" 8192
fp_run imgtree '' '' --frames 2 --out "$sr/refs/x.tsv" "$sr/data/x.bin" "$sr/refs/g.bin"
fp_judge imgtree 2 '' "flicker-probe: an image is inside the work tree outside refs/: $sr/data/x.bin" || ok=0
[ ! -e "$sr/refs/x.tsv" ] || { ok=0; why flicker-probe-blind-write "the refused image-tree run created its output"; }
fp_end
result runner-process.flicker-probe.image-tree

# A run that never executed is not an observation (review WR-02): a missing GROM (the EXEC is present, so the skip is not
# taken) and a bad-size GROM both exit 3/not-performed, never an exit-0 all-`-` table. The runner's own signals are a
# missing-fixture outcome and a report whose machine never reached a stop (stop_reason -). A legitimate blank frame is NOT a
# failure: it is pinned by the output-tree and run-parse cases.
: > "$tmp/why"
ok=1
fp_scratch
fp_img "$sr/refs/e.bin" 8192
fp_img "$sr/refs/g.bin" 2048
printf 'x' > "$sr/refs/bad.bin"
fp_run missing '' '' --frames 2 --out "$sr/refs/missing.tsv" "$sr/refs/e.bin" "$sr/refs/absent.bin"
fp_judge missing 3 '' "flicker-probe: the runner did not complete a run (outcome missing-fixture, exit 13)" || ok=0
fp_run bad '' '' --frames 2 --out "$sr/refs/bad.tsv" "$sr/refs/e.bin" "$sr/refs/bad.bin"
fp_judge bad 3 '' 'flicker-probe: the runner never ran the scenario to a stop (exit 14)' || ok=0
fp_end
result runner-process.flicker-probe.run-failure

# The run-mode report parsing (review WR-05): the accepted-write case uses zero images, whose guest delivers one blank frame,
# so it never exercises the `yes` extraction. A stand-in runner prints a crafted report with a known mix of got yes/no/-, and
# the probe must write those exactly - both the yes and no arms and the not-delivered dash are pinned, so an awk extraction
# that returned nothing (every row -) or mis-mapped yes cannot pass. The fake replaces the scratch copy's runner symlink only.
: > "$tmp/why"
ok=1
fp_scratch
fp_img "$sr/refs/e.bin" 8192
fp_img "$sr/refs/g.bin" 2048
rm -f "$sr/build/release/runner/ivs-run"
{
  printf '%s\n' '#!/bin/sh'
  printf '%s\n' "printf 'ivsr 4\\n'"
  printf '%s\n' "printf 'outcome guest-fail\\n'"
  printf '%s\n' "printf 'step.1.stop_reason halted\\n'"
  printf '%s\n' "printf 'step.1.assert.1 fail frame 0 displayed == yes got yes\\n'"
  printf '%s\n' "printf 'step.1.assert.2 fail frame 1 displayed == yes got no\\n'"
  printf '%s\n' "printf 'step.1.assert.3 not-run frame 2 displayed == yes got -\\n'"
  printf '%s\n' "printf 'report.end 7\\n'"
} > "$sr/build/release/runner/ivs-run"
chmod +x "$sr/build/release/runner/ivs-run"
fp_run parse '' '' --frames 3 --out "$sr/refs/parse.tsv" "$sr/refs/e.bin" "$sr/refs/g.bin"
fp_judge parse 0 '' '' || ok=0
[ "$(sed -n 's/^frame \([0-9][0-9]*\) displayed .*/\1/p' "$sr/refs/parse.tsv" | tr '\n' ' ')" = '0 1 2 ' ] \
  || { ok=0; why flicker-probe-parse 'the parsed table is not frames 0..2 in order'; }
[ "$(sed -n 's/^frame [0-9][0-9]* displayed \(.*\)$/\1/p' "$sr/refs/parse.tsv" | tr '\n' ' ')" = 'yes no - ' ] \
  || { ok=0; why flicker-probe-parse "the displayed words are not 'yes no -' (got: $(sed -n 's/^frame [0-9][0-9]* displayed \(.*\)$/\1/p' "$sr/refs/parse.tsv" | tr '\n' ' '))"; }
fp_end
result runner-process.flicker-probe.run-parse

# ---- the host shim (plan 15-01, TOOL-08, D-48, D-35) ----
# check_digest_lines <golden> <output>: exactly the two comparisons check_one_golden makes, applied to the fake
# frontend's stdout - the sorted `digest.` line set is byte-equal (both non-empty), and the observed domain set the
# golden's `# domains:` line declares equals the non-composite domains the output printed. 0 only when both hold.
check_digest_lines() {
  _cdg=$1; _cdo=$2
  _cdrc=0
  grep '^digest\.' "$_cdg" 2> /dev/null | sort > "$tmp/hd.want"
  grep '^digest\.' "$_cdo" 2> /dev/null | sort > "$tmp/hd.have"
  if [ ! -s "$tmp/hd.want" ] || ! cmp -s "$tmp/hd.want" "$tmp/hd.have"; then
    why digest-diff "golden only: $(comm -23 "$tmp/hd.want" "$tmp/hd.have" | awk '{ print $1 }' | tr '\n' ' ')output only: $(comm -13 "$tmp/hd.want" "$tmp/hd.have" | awk '{ print $1 }' | tr '\n' ' ')"
    _cdrc=1
  fi
  sed -n 's/^# domains: //p' "$_cdg" | tr ' ' '\n' | sed -n 's/=observed$//p' | sort > "$tmp/hd.dom.want"
  sed -n 's/^digest\.\([a-z]*\) .*/\1/p' "$_cdo" | grep -v -x -e composite | sort > "$tmp/hd.dom.have"
  if [ ! -s "$tmp/hd.dom.want" ] || ! cmp -s "$tmp/hd.dom.want" "$tmp/hd.dom.have"; then
    why digest-diff "observed domains: golden $(tr '\n' ' ' < "$tmp/hd.dom.want")output $(tr '\n' ' ' < "$tmp/hd.dom.have")"
    _cdrc=1
  fi
  return "$_cdrc"
}

# check_host_empty <output>: the empty-poll run judged in three limbs, each able to fail on its own (research Open
# Question 5, measured; criterion 3.2). 0 only when all three hold; findings in $tmp/why.
#   (1) at least one `digest.` line DIFFERS from the pass golden's same-named line - the "different set" the
#       criterion names, and the limb a constant judge (one that compared an output with itself) fails;
#   (2) `digest.images` is EQUAL to the pass golden's - the frames are the same, so a shim that stopped rendering
#       fails here while a judge that compared nothing would pass on limb (1) alone;
#   (3) every non-input `digest.` line the IDLE golden carries equals that golden's same-named line, and
#       `digest.input` differs from the pass golden's. The idle golden is read for the set it carries - eight
#       domains today (cpu mem images instance composite video audio psglog); its `# domains:` line reads
#       input=none, so it has no digest.input line - never from a list typed here.
check_host_empty() {
  _eh=$1; _rc=0
  _ehf=$(sed -n 's/^frames //p' "$_eh" | head -n 1)
  case $_ehf in
    '' | *[!0-9]*) why empty-poll-frames "frames '$_ehf' is not a positive integer"; return 1 ;;
  esac
  [ "$_ehf" -gt 0 ] || { why empty-poll-frames "frames $_ehf"; return 1; }
  # (1) at least one line differs from the pass golden's same-named line.
  _ehd=$(awk -v pass="$root/data/golden/demo-lamp-tone-pass.digests" '
    BEGIN { while ((getline l < pass) > 0) { split(l, kv, " "); if (kv[1] ~ /^digest[.]/) g[kv[1]] = kv[2] } close(pass) }
    /^digest[.]/ { if (!($1 in g) || g[$1] != $2) n++ }
    END { print n + 0 }' "$_eh")
  if [ "${_ehd:-0}" -lt 1 ]; then
    why empty-poll-identical 'no digest line differs from the pass golden, so the poll was not dropped'
    _rc=1
  fi
  # (2) digest.images equal to the pass golden's.
  _ehi=$(sed -n 's/^digest[.]images //p' "$_eh" | head -n 1)
  _ehig=$(sed -n 's/^digest[.]images //p' "$root/data/golden/demo-lamp-tone-pass.digests" | head -n 1)
  if [ -z "$_ehi" ] || [ "$_ehi" != "$_ehig" ]; then
    why empty-poll-images "digest.images '${_ehi:-missing}' is not the pass golden's '${_ehig:-missing}': the run stopped rendering, so a difference is not attributable to the input alone"
    _rc=1
  fi
  # (3) the idle golden's non-input lines, and digest.input differing from the pass golden's.
  awk '/^digest[.]/ && $1 != "digest.input" { print $1, $2 }' "$root/data/golden/demo-lamp-tone-idle.digests" \
    > "$tmp/eh.idle.want"
  if [ ! -s "$tmp/eh.idle.want" ]; then
    why empty-poll-idle 'the idle golden carries no non-input digest line, so the limb would compare nothing'
    _rc=1
  else
    while read -r _ehk _ehv; do
      _ehgot=$(sed -n "s/^${_ehk} //p" "$_eh" | head -n 1)
      if [ "$_ehgot" != "$_ehv" ]; then
        why empty-poll-idle "$_ehk '${_ehgot:-missing}' is not the idle golden's '$_ehv'"
        _rc=1
      fi
    done < "$tmp/eh.idle.want"
  fi
  _ehin=$(sed -n 's/^digest[.]input //p' "$_eh" | head -n 1)
  _ehing=$(sed -n 's/^digest[.]input //p' "$root/data/golden/demo-lamp-tone-pass.digests" | head -n 1)
  if [ -z "$_ehin" ] || [ -z "$_ehing" ] || [ "$_ehin" = "$_ehing" ]; then
    why empty-poll-idle "digest.input '${_ehin:-missing}' does not differ from the pass golden's '${_ehing:-missing}': the poll was not dropped"
    _rc=1
  fi
  return "$_rc"
}

# check_host <output>: the drive is not vacuous (a positive frame count is required before anything is compared) and
# the nine digest lines equal the pass golden's, byte for byte.
check_host() {
  _chf=$(sed -n 's/^frames //p' "$1" | head -n 1)
  case $_chf in
    '' | *[!0-9]*) why frames-zero "frames '$_chf' is not a positive integer"; return 1 ;;
  esac
  [ "$_chf" -gt 0 ] || { why frames-zero "frames $_chf"; return 1; }
  check_digest_lines "$root/data/golden/demo-lamp-tone-pass.digests" "$1"
}

: > "$tmp/why"
ok=1
if [ -z "$shim" ]; then
  ok=0; why host-shim 'the seventh argument (libivs_retro) is missing: the host case cannot be run'
elif [ -z "$harness" ]; then
  ok=0; why host-harness 'the eighth argument (ivs_host_harness) is missing: the host case cannot be run'
else
  run_one "$tmp" host-pass "$harness" "$shim" "$content"
  if [ "$hung" -eq 1 ] || [ "$rc" -ne 0 ]; then
    ok=0
    why host-run "exit $rc, hung $hung: $(sed -n 's/^fail //p' "$tmp/runs/host-pass.out" | head -n 1)"
  elif ! check_host "$tmp/runs/host-pass.out"; then
    ok=0
  fi
  # The evidence is inspectable, and deliberately NOT under IVS_TEST_OUT_DIR/runner/: the golden step compares
  # everything in that directory and a frontend's stdout is not a scenario report.
  if [ -n "${IVS_TEST_OUT_DIR:-}" ]; then
    cp "$tmp/runs/host-pass.out" "$IVS_TEST_OUT_DIR/host-pass.out" || exit 1
  fi
fi
result runner-process.host.digests

# ---- the shaped-entry contract (plan 15-02, TOOL-08, D-48): three cases over the SAME pass-mode run ----
# They judge lines of the run host.digests already made and start no second harness process: the cost unit is the
# id, but the wall time is the process, and a second run would double the suite's new time for no new evidence.
pass_out="$tmp/runs/host-pass.out"

# host_field <output> <expected line> <token>: the output carries exactly <expected line>. A missing or different
# line records a finding naming the key and the value the object returned, never a bare `missing`.
host_field() {
  grep -q -x -F -e "$2" "$1" && return 0
  _hf=${2%% *}
  _hv=$(sed -n "s/^${_hf} //p" "$1" | head -n 1)
  why "$3" "$_hf '${_hv:-missing}', expected '$2'"
  return 1
}

# host_scenario_words <scenario>: the six `<at_tick> <c0> <c1>` triples of the scenario's own `input` lines, each
# symbolic name resolved to its bit index through data/expected/input-bits.ids - the pinned table the core's
# IVS_CTRL_* defines are checked against - so the expectation comes from the two committed oracles and is not typed
# here. A name the table does not carry, a word form this cannot read, or a line without at_tick fails the
# derivation (exit 1) instead of printing a guess.
host_scenario_words() {
  awk -v bits="$root/data/expected/input-bits.ids" '
    function word(s,   k, parts, i, v, name) {
      if (s == "0x0") return "00000000"
      if (s ~ /^0[xX]/) { bad = 1; return "?" }
      v = 0
      k = split(s, parts, "+")
      for (i = 1; i <= k; i++) {
        name = "IVS_CTRL_" parts[i]
        if (!(name in bit)) { bad = 1; return "?" }
        v += 2 ^ bit[name]
      }
      return sprintf("%08x", v)
    }
    BEGIN {
      while ((getline l < bits) > 0) {
        if (l ~ /^#/ || l !~ /[^ \t]/) continue
        split(l, b, " ")
        bit[b[1]] = b[2]
      }
      close(bits)
    }
    /^input / {
      tick = ""; c0 = "0x0"; c1 = "0x0"
      for (i = 2; i <= NF; i++) {
        split($i, kv, "=")
        if (kv[1] == "at_tick") tick = kv[2]
        else if (kv[1] == "c0") c0 = kv[2]
        else if (kv[1] == "c1") c1 = kv[2]
      }
      if (tick == "") { bad = 1; next }
      print tick, word(c0), word(c1)
    }
    END { if (bad) exit 1 }
  ' "$1"
}

# runner-process.host.api (plan 15-02, TOOL-08): the shape's version, its refusal of an incomplete host (refused,
# not ignored) and the av_info metadata a frontend places a frame with. Every value is pinned in the harness from
# the profile's own fields - data/profiles/intv-2609-ntsc-family-p1.json: video.card_columns 20,
# video.card_size_px.w 8, video.last_card_column_px 7 (= 159), video.card_rows 12, video.card_size_px.h 8 (= 96),
# scanlines_per_frame 262 x cpu_cycles_per_scanline 57 x ticks_per_cpu_cycle 4 (= 59736), stic.frame_phase_ticks 0
# and crystal_hz.num 3579545 - and sample_rate 48000 is the rate the shim's own converter delivers
# (tools/pcm/ivs_refpcm.c), not the core's native level rate. The harness is not linked against the core, so the
# profile is the shared source both sides read rather than ivs_machine_info.
: > "$tmp/why"
ok=1
if [ ! -s "$pass_out" ]; then
  ok=0; why host-api 'the pass-mode run produced no output'
else
  for _l in 'api.version 1' 'env.denied 1' 'env.accepted 1' \
    'av_info.base_width 159' 'av_info.base_height 192' 'av_info.max_width 159' 'av_info.max_height 192' \
    'av_info.frame_phase_ticks 0' 'av_info.nominal_frame_ticks 59736' 'av_info.fps_num 3579545' \
    'av_info.fps_den 59736' 'av_info.sample_rate 48000'; do
    host_field "$pass_out" "$_l" host-api || ok=0
  done
fi
result runner-process.host.api

# runner-process.host.frames (plan 15-02, TOOL-08): the delivered streams. The frame count is required FIRST, so a
# run that delivered nothing cannot pass on a comparison of nothing; then the index plane (396864 = 13 x 159 x 192
# bytes, the plane the callback receives - deliberately NOT the golden's output.video.bytes 397280, which counts 13
# x 30560 slot bytes with the core's 32-byte header included: comparing the two is the trap, and the 416-byte
# difference is exactly 13 headers), the per-frame geometry and pitch count, the pixel probes, the mono
# signed-16-bit sample width (audio.bytes == 2 x audio.frames) and the poll's six words.
: > "$tmp/why"
ok=1
if [ ! -s "$pass_out" ]; then
  ok=0; why host-frames 'the pass-mode run produced no output'
elif host_field "$pass_out" 'frames 13' host-frames; then
  for _l in 'video.plane.bytes 396864' 'frame.geometry ok 13'; do
    host_field "$pass_out" "$_l" host-frames || ok=0
  done
  # The pixel probe counts DELIVERED PIXELS (plan 15-01), not frames: every delivered pixel must equal exactly one
  # of the 17 pinned-distinct palette triples, so its count equals the plane byte count. Requiring the two to agree
  # is the equality a frame-count form would lose.
  _pp=$(sed -n 's/^pixel[.]probes ok //p' "$pass_out" | head -n 1)
  _pb=$(sed -n 's/^video[.]plane[.]bytes //p' "$pass_out" | head -n 1)
  case ${_pp:-} in
    '' | *[!0-9]*) ok=0; why host-frames "pixel.probes '${_pp:-}' is not a count" ;;
    *) [ "$_pp" -gt 0 ] || { ok=0; why host-frames "pixel.probes $_pp"; }
       [ "$_pp" = "${_pb:-}" ] \
         || { ok=0; why host-frames "pixel.probes $_pp is not video.plane.bytes ${_pb:-}"; } ;;
  esac
  _af=$(sed -n 's/^audio.frames //p' "$pass_out" | head -n 1)
  _ab=$(sed -n 's/^audio.bytes //p' "$pass_out" | head -n 1)
  case ${_af:-} in
    '' | *[!0-9]*) ok=0; why host-frames "audio.frames '${_af:-}' is not a positive integer" ;;
    *) [ "$_af" -gt 0 ] || { ok=0; why host-frames "audio.frames $_af"; }
       [ "${_ab:-}" = "$((_af * 2))" ] \
         || { ok=0; why host-frames "audio.bytes '${_ab:-}' is not 2 x audio.frames $_af"; } ;;
  esac
  if host_scenario_words "$root/data/scenarios/demo-lamp-tone-pass.ivss" > "$tmp/host.words.want"; then
    awk '/^input[.]words / { print $2, $3, $4 }' "$pass_out" > "$tmp/host.words.have"
    cmp -s "$tmp/host.words.want" "$tmp/host.words.have" \
      || { ok=0; why host-frames "input.words differ from the scenario's six events: $(diff "$tmp/host.words.want" "$tmp/host.words.have" | tr '\n' ' ')"; }
  else
    ok=0; why host-frames 'the six scenario words could not be derived from data/scenarios/demo-lamp-tone-pass.ivss and data/expected/input-bits.ids'
  fi
else
  ok=0
fi
result runner-process.host.frames

# runner-process.host.unload (plan 15-02, TOOL-08): a real teardown, proved by the refusal it leaves behind. A single
# `unload.digest.refused 1` line could be printed by a harness that never asked, so the case also requires a digest
# line BEFORE it by line number: the digests were taken while the machine was still loaded, and only then refused.
: > "$tmp/why"
ok=1
if [ ! -s "$pass_out" ]; then
  ok=0; why host-unload 'the pass-mode run produced no output'
else
  grep -q -x -F -e 'unload.digest.refused 1' "$pass_out" \
    || { ok=0; why host-unload "no 'unload.digest.refused 1' line: the teardown answered a digest, or never unloaded"; }
  _dl=$(grep -n -m 1 -e '^digest[.]' "$pass_out" | cut -d: -f1)
  _ul=$(grep -n -m 1 -e '^unload[.]digest[.]refused ' "$pass_out" | cut -d: -f1)
  if [ -z "${_dl:-}" ] || [ -z "${_ul:-}" ]; then
    ok=0; why host-unload 'the output carries no digest line or no unload line, so their order proves nothing'
  elif [ "$_dl" -ge "$_ul" ]; then
    ok=0; why host-unload "the first digest line is line $_dl, not before the unload line $_ul"
  fi
fi
result runner-process.host.unload

# runner-process.host.empty-poll (plan 15-02, TOOL-08, criterion 3.2): the same harness, the same drive shape, no
# input. A judge that compared an output with itself would pass the digests case; this id is the limb that fails it,
# and it fails in three independent ways (check_host_empty). Its stdout is kept outside IVS_TEST_OUT_DIR/runner/ for
# the same reason host-pass.out is: the golden step compares everything in that directory and a frontend's stdout is
# not a scenario report.
: > "$tmp/why"
ok=1
if [ -z "$harness" ]; then
  ok=0; why host-empty-poll 'the eighth argument (ivs_host_harness) is missing: the empty-poll case cannot be run'
elif [ -z "$shim" ]; then
  ok=0; why host-empty-poll 'the seventh argument (libivs_retro) is missing: the empty-poll case cannot be run'
else
  run_one "$tmp" host-empty "$harness" "$shim" "$content" --empty-poll
  if [ "$hung" -eq 1 ] || [ "$rc" -ne 0 ]; then
    ok=0
    why host-empty-run "exit $rc, hung $hung: $(sed -n 's/^fail //p' "$tmp/runs/host-empty.out" | head -n 1)"
  elif ! check_host_empty "$tmp/runs/host-empty.out"; then
    ok=0
  fi
  if [ -n "${IVS_TEST_OUT_DIR:-}" ]; then
    cp "$tmp/runs/host-empty.out" "$IVS_TEST_OUT_DIR/host-empty.out" || exit 1
  fi
fi
result runner-process.host.empty-poll

# runner-process.host.delivery-1to1 (plan 63-03, FLK-03, D-103): the core-to-host seam delivered one-to-one.
# Over the same steady Lamp Tone idle stream the empty-poll case drives, the harness compares every delivered
# XRGB word for all 13 frames against the hand-derived F-S1 plane through the one project palette (frame 0
# all-zero, frames 1-12 F-S1), and reports the first mismatch with frame/x/y/index/expected/got. A frame count
# other than 13 or a missing delivery line is `not ok`, never a skip: the equality is judged only after the
# count, so a run that delivered nothing cannot pass on a comparison of nothing. The check proves adapter
# fidelity (INDEX8 plane to callback XRGB), not rendering correctness; the idle runner case anchors the core
# side independently.
: > "$tmp/why"
ok=1
if [ -z "$harness" ] || [ -z "$shim" ]; then
  ok=0
  why host-delivery-1to1 'the seventh or eighth argument (libivs_retro, ivs_host_harness) is missing: the 1:1 delivery case cannot be run'
else
  run_one "$tmp" host-delivery-1to1 "$harness" "$shim" "$content" \
    --expect-frame "$root/data/video/frames/F-S1.frame"
  if [ "$hung" -eq 1 ] || [ "$rc" -ne 0 ]; then
    ok=0
    why host-delivery-1to1 "exit $rc, hung $hung: $(sed -n 's/^fail //p' "$tmp/runs/host-delivery-1to1.out" | head -n 1)"
  else
    _f="$tmp/runs/host-delivery-1to1.out"
    host_field "$_f" 'frames 13' host-delivery-1to1 || ok=0
    host_field "$_f" 'delivery.frames 13' host-delivery-1to1 || ok=0
    host_field "$_f" 'delivery.checked 13' host-delivery-1to1 || ok=0
    host_field "$_f" 'delivery.equal 1' host-delivery-1to1 || ok=0
  fi
  if [ -n "${IVS_TEST_OUT_DIR:-}" ]; then
    cp "$tmp/runs/host-delivery-1to1.out" "$IVS_TEST_OUT_DIR/host-delivery-1to1.out" || exit 1
  fi
fi
result runner-process.host.delivery-1to1

# runner-process.judge.host-delivery-malformed-plane (plan 63-03, FLK-03, T-63-07): the F-S1 parser fails
# closed. A copy of F-S1 with one symbol removed from its first plane row (the cut-off '-' dropped, so the row
# holds 159 symbols instead of 160) must be refused with the named frame-plane line and exit 1. An exit 0 is
# plane-accepted; a nonzero exit without the frame-plane line is plane-wrong-reason, so the refusal cannot
# come from some other assertion. The copy is written in the suite's scratch directory and passed by absolute
# path, so neither the harness nor the case depends on the work-tree cwd.
: > "$tmp/why"
ok=1
if [ -z "$harness" ] || [ -z "$shim" ]; then
  ok=0
  why host-delivery-malformed-plane 'the seventh or eighth argument (libivs_retro, ivs_host_harness) is missing: the malformed-plane case cannot be run'
else
  awk 'BEGIN { p = 0; n = 0 } /^plane$/ { print; p = 1; next } p == 1 && n == 0 { sub(/.$/, ""); n = 1 } { print }' \
    "$root/data/video/frames/F-S1.frame" > "$tmp/plane-bad.frame"
  run_one "$tmp" host-delivery-malformed-plane "$harness" "$shim" "$content" \
    --expect-frame "$tmp/plane-bad.frame"
  _f="$tmp/runs/host-delivery-malformed-plane.out"
  if [ "$hung" -eq 1 ]; then
    ok=0; why host-delivery-malformed-plane 'hung on a malformed expected plane'
  elif [ "$rc" -eq 0 ]; then
    ok=0; why host-delivery-malformed-plane 'plane-accepted: the harness exited 0 on a malformed expected plane'
  elif ! grep -q '^fail frame-plane a plane row does not hold 160 symbols$' "$_f"; then
    ok=0; why host-delivery-malformed-plane "plane-wrong-reason: exit $rc without the short-row frame-plane line: $(sed -n 's/^fail //p' "$_f" | head -n 1)"
  fi
fi
result runner-process.judge.host-delivery-malformed-plane

# runner-process.judge.host-delivery-1to1 (plan 63-03, FLK-03, T-63-09): the equality judge has a live failure
# control. The harness loads the SAME F-S1 plane from the SAME absolute path the positive case takes, then at
# exactly frame 6, x 51, y 70 - the first television line of display row 35, where the idle plane index is 1
# (demo-lamp-tone-idle.ivss asserts the display row) - compares the delivered word against palette
# (1 + 1) % 16 = 2 instead of 1. Palette membership is still evaluated on the real delivered word, so it
# passes; only the equality judge fails. The run must exit nonzero with a
# `fail delivery.mismatch frame 6 x 51 y 70 index 1 expected <e> got <g>` line naming both words. An exit 0 is
# judge-vacuous; a failure at any other frame or coordinate is judge-wrong-reason, so the control cannot pass on
# a plane that was never resolved from the passed path.
: > "$tmp/why"
ok=1
if [ -z "$harness" ] || [ -z "$shim" ]; then
  ok=0
  why host-delivery-1to1 'the seventh or eighth argument (libivs_retro, ivs_host_harness) is missing: the 1:1 judge case cannot be run'
else
  run_one "$tmp" host-delivery-flip "$harness" "$shim" "$content" \
    --flip-pixel "$root/data/video/frames/F-S1.frame" 6 51 70
  _f="$tmp/runs/host-delivery-flip.out"
  if [ "$hung" -eq 1 ]; then
    ok=0; why host-delivery-1to1 'hung on the flip run'
  elif [ "$rc" -eq 0 ]; then
    ok=0; why host-delivery-1to1 'judge-vacuous: the flip run exited 0, so the equality did not fail'
  elif ! grep -Eq '^fail delivery[.]mismatch frame 6 x 51 y 70 index 1 expected [0-9a-f]+ got [0-9a-f]+$' "$_f"; then
    ok=0; why host-delivery-1to1 "judge-wrong-reason: $(sed -n 's/^fail //p' "$_f" | head -n 1)"
  fi
  if [ -n "${IVS_TEST_OUT_DIR:-}" ]; then
    cp "$_f" "$IVS_TEST_OUT_DIR/host-delivery-flip.out" || exit 1
  fi
fi
result runner-process.judge.host-delivery-1to1

# runner-process.judge.host-schedule (plan 15-04, TOOL-08, review CR-01): the input schedule is bounded and REFUSES rather
# than truncates. The pass drive's six events cannot reach the bound, so nothing else in the phase could notice a
# regression here: the review measured a probe host returning 5000 events and getting `poll_calls=4096 run=1`, 904
# events silently lost. Two limbs over the same harness, in two processes:
#   full - 5000 events pending in ONE drain. The run must be refused and deliver nothing, AND the poll must have been
#          asked at least once and fewer than 5000 times: the refusal came from the schedule's bound while the host
#          still had events left, never because the host ran out (which would print 5000 and mean nothing).
#   long - 8000 events over two calls, 4000 at a time. Both calls must succeed and all 8000 must be polled, so the
#          bound is on OUTSTANDING events: a schedule that never reclaimed its applied prefix stops polling at 4096
#          here, which is the silent loss the review measured, and one that refuses a merely long run is refused by
#          `runs.ok 2`.
# A refusal asserted only by `runs.ok 0` could pass on a harness that never called run, so the pair is required: the
# same harness, the same images, one count that fits over a lifetime and one that does not fit at once.
: > "$tmp/why"
ok=1
if [ -z "$shim" ] || [ -z "$harness" ]; then
  ok=0
  why host-schedule 'the seventh or eighth argument (libivs_retro, ivs_host_harness) is missing: the schedule case cannot be run'
else
  run_one "$tmp" host-schedule-full "$harness" "$shim" "$content" --schedule-full
  if [ "$hung" -eq 1 ] || [ "$rc" -ne 0 ]; then
    ok=0
    why host-schedule-full "exit $rc, hung $hung: $(sed -n 's/^fail //p' "$tmp/runs/host-schedule-full.out" | head -n 1)"
  else
    _f="$tmp/runs/host-schedule-full.out"
    host_field "$_f" 'schedule.mode full' host-schedule-full || ok=0
    host_field "$_f" 'schedule.runs 1' host-schedule-full || ok=0
    host_field "$_f" 'schedule.runs.ok 0' host-schedule-full || ok=0
    host_field "$_f" 'schedule.frames 0' host-schedule-full || ok=0
    _sp=$(sed -n 's/^schedule[.]polled //p' "$_f" | head -n 1)
    case ${_sp:-} in
      '' | *[!0-9]*) ok=0; why host-schedule-full "schedule.polled '${_sp:-}' is not a count" ;;
      *) [ "$_sp" -gt 0 ] || { ok=0; why host-schedule-full "schedule.polled $_sp: the host was never asked"; }
         [ "$_sp" -lt 5000 ] \
           || { ok=0; why host-schedule-full "schedule.polled $_sp: the host ran out, so the refusal is not the schedule's"; } ;;
    esac
  fi
  run_one "$tmp" host-schedule-long "$harness" "$shim" "$content" --schedule-long
  if [ "$hung" -eq 1 ] || [ "$rc" -ne 0 ]; then
    ok=0
    why host-schedule-long "exit $rc, hung $hung: $(sed -n 's/^fail //p' "$tmp/runs/host-schedule-long.out" | head -n 1)"
  else
    _f="$tmp/runs/host-schedule-long.out"
    host_field "$_f" 'schedule.mode long' host-schedule-long || ok=0
    host_field "$_f" 'schedule.runs 2' host-schedule-long || ok=0
    host_field "$_f" 'schedule.runs.ok 2' host-schedule-long || ok=0
    host_field "$_f" 'schedule.polled 8000' host-schedule-long || ok=0
    host_field "$_f" 'schedule.frames 2' host-schedule-long || ok=0
  fi
fi
result runner-process.judge.host-schedule

# runner-process.judge.host-load-refused (plan 15-04, TOOL-08, review WR-01): a refused load leaves NOTHING committed.
# The review measured the defect with a four-byte cartridge: `load_bad_cart_first=0` and then a digest answered on a
# half-loaded machine (EXEC and GROM stayed installed) and `load_good_retry=0` (the right images were then refused
# IVS_E_DUPLICATE_LOAD until retro_deinit). The harness reports the whole sequence, and the case requires all eight
# observations, so neither half can pass alone: the instance digest is UNMOVED by the refused attempt (nothing was
# committed, and a digest cannot answer a state no load produced), the run is refused (nothing to run), and the SAME
# call with the right images then succeeds and MOVES the digest - a refusal cannot pass as a machine that is simply
# dead. The `unchanged`/`moved` pair is what a bare `load.refused 1` could not establish.
: > "$tmp/why"
ok=1
if [ -z "$shim" ] || [ -z "$harness" ]; then
  ok=0
  why host-load-refused 'the seventh or eighth argument (libivs_retro, ivs_host_harness) is missing: the refused-load case cannot be run'
else
  run_one "$tmp" host-load-refused "$harness" "$shim" "$content" --refused-load
  if [ "$hung" -eq 1 ] || [ "$rc" -ne 0 ]; then
    ok=0
    why host-load-refused "exit $rc, hung $hung: $(sed -n 's/^fail //p' "$tmp/runs/host-load-refused.out" | head -n 1)"
  else
    for _l in 'load.before.digest 1' 'load.refused 1' 'load.refused.digest 1' 'load.refused.unchanged 1' \
      'load.refused.run 0' 'load.retry 1' 'load.retry.digest 1' 'load.retry.moved 1'; do
      host_field "$tmp/runs/host-load-refused.out" "$_l" host-load-refused || ok=0
    done
  fi
fi
result runner-process.judge.host-load-refused

# runner-process.host.exports (plan 15-02, TOOL-08, D-48, D-35): the export surface refused by name, in both
# directions and on both platforms. tools/check/host-symbols.sh compares the object's exported set against
# data/expected/host-symbols.ids and its undefined set against core-symbols-allow.txt plus data/expected/host-imports.ids.
# The three sanitizer prefixes are passed HERE, at the call site, exactly as tests/CMakeLists.txt passes them to
# core-symbols-tap.sh and never baked into the script: they are a property of the target that links ivs_san. The
# second direction is proved LIVE without a second build: a scratch copy of the ids file with one name appended must
# be refused, and refused by that name - on GNU's linker an export-list name nothing defines is accepted silently, so
# this limb is the only detector there. BOTH directions are proved live (review WR-04): a second scratch copy with an
# exported name DELETED must be refused as host-symbols-extra by that name, so an object that grew a symbol the pin
# does not carry is caught rather than silently accepted.
: > "$tmp/why"
ok=1
if [ -z "$shim" ]; then
  ok=0; why host-shim 'the seventh argument (libivs_retro) is missing: the export case cannot be run'
else
  check_sym="$root/tools/check/host-symbols.sh"
  if [ ! -f "$check_sym" ]; then
    ok=0; why host-exports "no $check_sym"
  else
    CHECK_DIR="$root/tools/check" ROOT="$root" sh "$check_sym" --allow-prefix __asan_ --allow-prefix __ubsan_ \
      --allow-prefix __sanitizer_ "$shim" > "$tmp/runs/host-symbols.out" 2>&1
    if ! grep -q -x -F -e '-- host-symbols pass exported=9 imports=0' "$tmp/runs/host-symbols.out"; then
      ok=0
      why host-exports "$(grep -m 1 -e '^-- FAIL ' "$tmp/runs/host-symbols.out")"
    fi
    awk '/^#/ { next } NF { print $1 }' "$root/data/expected/host-symbols.ids" > "$tmp/host-extra.ids"
    printf '%s\n' ivs_not_defined >> "$tmp/host-extra.ids"
    if CHECK_DIR="$root/tools/check" ROOT="$root" sh "$check_sym" --allow-prefix __asan_ --allow-prefix __ubsan_ \
      --allow-prefix __sanitizer_ "$shim" "$tmp/host-extra.ids" > "$tmp/runs/host-symbols-extra.out" 2>&1; then
      ok=0
      why host-exports-live 'the checker accepted an ids list carrying a name the object does not export'
    elif ! grep -q -x -F -e '-- FAIL host-symbols-missing: ivs_not_defined' "$tmp/runs/host-symbols-extra.out"; then
      ok=0
      why host-exports-live "the checker failed, but not by the appended name: $(grep -m 1 -e 'FAIL' "$tmp/runs/host-symbols-extra.out")"
    fi
    # The other direction (review WR-04): an EXPORTED name the list does not carry. The scratch copy drops retro_run,
    # a name the object defines, so the exact-set comparison must refuse it as host-symbols-extra and name it. Without
    # this limb half of the comparison - the half that catches a symbol the pin does not know about - was unproved.
    awk '/^#/ { next } NF { print $1 }' "$root/data/expected/host-symbols.ids" \
      | grep -v -x -F -e retro_run > "$tmp/host-short.ids"
    if [ ! -s "$tmp/host-short.ids" ]; then
      ok=0
      why host-exports-live 'the shortened ids copy is empty, so the extra direction would compare nothing'
    elif CHECK_DIR="$root/tools/check" ROOT="$root" sh "$check_sym" --allow-prefix __asan_ --allow-prefix __ubsan_ \
      --allow-prefix __sanitizer_ "$shim" "$tmp/host-short.ids" > "$tmp/runs/host-symbols-short.out" 2>&1; then
      ok=0
      why host-exports-live 'the checker accepted an ids list missing a name the object exports'
    elif ! grep -q -x -F -e '-- FAIL host-symbols-extra: retro_run' "$tmp/runs/host-symbols-short.out"; then
      ok=0
      why host-exports-live "the checker failed, but not by the dropped name: $(grep -m 1 -e 'FAIL' "$tmp/runs/host-symbols-short.out")"
    fi
  fi
fi
result runner-process.host.exports

# libretro_defined <module>: the ARTIFACT's own defined names, through the normalisation tools/check/
# host-symbols.sh applies (skip a line with fewer than two fields, skip an archive-member header ending in ':',
# drop an `@version` suffix, strip one Darwin leading underscore). Copied here rather than shared, for the
# reason runner-process.present.link-closure copies the same recipe: the case needs the artifact's OWN reading
# of its names, produced by a second reader, so the token line is not a comparison of the checker's output to
# itself (W24's liveness clause, T-31-09).
libretro_defined() {
  _ld_darwin=0
  [ "$(uname -s 2> /dev/null)" = Darwin ] && _ld_darwin=1
  "${NM:-nm}" -P -g --defined-only "$1" 2> /dev/null | awk -v darwin="$_ld_darwin" '
    NF < 2 { next }
    $1 ~ /:$/ { next }
    { n = $1; sub(/@.*/, "", n); if (darwin && n ~ /^_/) n = substr(n, 2); if (n != "") print n }'
}

# runner-process.libretro.exports (plan 31-02, FE-01, W24, I7, W11, T-31-09): the conforming MODULE's two name
# pins, driven through the SAME checker the shim's export case uses and against the MODULE's own two committed
# files. Nothing new is invented: host-symbols.sh already compares an exported set against an ids file in BOTH
# directions and subtracts an import allowlist, so this case is one call and a printed reading.
# The accept limb runs the checker ONCE and reuses its parsed output for both token lines. The two directions
# are then proved LIVE against the NEW ids file, INSIDE this case rather than as two more ids: the scoping
# record's section 4.2 requires the demonstration to be run rather than assumed inherited from the shim's,
# because the shim's ids file and the module's are different contracts. A copy carrying `ivs_not_defined` must
# be refused as host-symbols-missing, and a copy with one exported name removed must be refused as
# host-symbols-extra. Both directions matter: on GNU's linker an export-list name nothing defines is accepted
# silently, so only the missing direction catches a list/artifact disagreement there.
# WHAT IS PRINTED, and where each figure comes from - no literal count is typed here (W11, T-31-09):
#   exported=<have>/<want>  <want> is data/expected/libretro-symbols.ids's own data-row count; <have> is the
#                           ARTIFACT's own defined-name count from libretro_defined above, so the two sides are
#                           produced by two different readers and a comparison of one to itself cannot pass.
#   extra=<k> missing=<k>   the checker's own host-symbols-extra and host-symbols-missing finding counts.
#   allowed=<n>             data/expected/libretro-imports.ids's own data-row count. It is deliberately the
#                           FILE's count and not the artifact's allowed count: the checker does not report the
#                           latter, because it varies with the toolchain's fortified and stack-protector forms,
#                           so a pin on it would be fragile for no evidence.
#   outside=<k>             the checker's own disallowed-import count (its `imports=` on a pass, its
#                           host-symbols-import findings otherwise) - 0 on a correct object.
# Both token lines are written whenever the measurement was MADE, pass or fail: a failing case whose figures are
# visible says why, and a token that appeared only on success would be unreadable exactly when it matters.
: > "$tmp/why"
ok=1
abi_token=
imports_token=
if [ -z "$module" ]; then
  ok=0; why libretro-module 'the eleventh argument (ivs_retro_libretro) is missing: the export case cannot be run'
else
  check_sym="$root/tools/check/host-symbols.sh"
  sym_ids="$root/data/expected/libretro-symbols.ids"
  imp_ids="$root/data/expected/libretro-imports.ids"
  # The DENY set (Phase 31 code review WR-06): subtraction alone bounded what the module may import and nothing
  # bounded what could be ADDED to the allowlist, so `allowed=<n>` was a report of the file rather than a gate
  # on it. Every row of data/expected/libretro-import-denies.ids is passed as --deny, so a name that is in both
  # lists is refused by name and shows up in `outside` below. Read from the file, never typed here.
  deny_ids="$root/data/expected/libretro-import-denies.ids"
  deny_flags=
  if [ -f "$deny_ids" ]; then
    for _d in $(awk '!/^#/ && NF { print $1 }' "$deny_ids"); do
      deny_flags="$deny_flags --deny $_d"
    done
  fi
  if [ ! -f "$check_sym" ]; then
    ok=0; why libretro-exports "no $check_sym"
  elif [ ! -f "$sym_ids" ] || [ ! -f "$imp_ids" ]; then
    ok=0; why libretro-exports 'data/expected/libretro-symbols.ids or data/expected/libretro-imports.ids is missing'
  elif [ ! -f "$deny_ids" ]; then
    ok=0; why libretro-exports "no $deny_ids: the import allowlist would be subtracted with no deny set, so a new row could admit a new capability silently"
  elif [ -z "$deny_flags" ]; then
    ok=0; why libretro-exports "$deny_ids carries no deny row, so the deny set would refuse nothing"
  else
    CHECK_DIR="$root/tools/check" ROOT="$root" sh "$check_sym" --allow-prefix __asan_ --allow-prefix __ubsan_ \
      --allow-prefix __sanitizer_ $deny_flags "$module" "$sym_ids" "$imp_ids" > "$tmp/runs/libretro-symbols.out" 2>&1
    want=$(awk '!/^#/ && NF' "$sym_ids" | grep -c .)
    rows=$(awk '!/^#/ && NF' "$imp_ids" | grep -c .)
    have=$(libretro_defined "$module" | sort -u | grep -c .)
    extra=$(grep -c '^-- FAIL host-symbols-extra: ' "$tmp/runs/libretro-symbols.out")
    missing=$(grep -c '^-- FAIL host-symbols-missing: ' "$tmp/runs/libretro-symbols.out")
    outside=$(sed -n 's/^-- host-symbols pass exported=[0-9][0-9]* imports=\([0-9][0-9]*\)$/\1/p' \
      "$tmp/runs/libretro-symbols.out" | head -n 1)
    if [ -z "$outside" ]; then
      # A forbidden allowlist row is a disallowed import in effect: the checker refuses it, so it belongs in
      # the figure that says how far outside the contract this object's allowlist is (WR-06).
      outside=$(grep -c -e '^-- FAIL host-symbols-import: ' -e '^-- FAIL host-symbols-import-forbidden: ' \
        "$tmp/runs/libretro-symbols.out")
    fi
    if ! grep -q -x -F -e "-- host-symbols pass exported=$want imports=0" "$tmp/runs/libretro-symbols.out"; then
      ok=0
      _lf=$(grep -m 1 -e '^-- FAIL ' "$tmp/runs/libretro-symbols.out")
      [ -n "$_lf" ] || _lf='the checker printed no pass line and no FAIL line'
      why libretro-exports "$_lf"
    fi
    abi_token="# -- libretro-abi exported=$have/$want extra=$extra missing=$missing"
    imports_token="# -- libretro-imports allowed=$rows outside=$outside"
    # Direction 1: a listed name the object does not export.
    awk '!/^#/ && NF { print $1 }' "$sym_ids" > "$tmp/libretro-extra.ids"
    printf '%s\n' ivs_not_defined >> "$tmp/libretro-extra.ids"
    if CHECK_DIR="$root/tools/check" ROOT="$root" sh "$check_sym" --allow-prefix __asan_ \
      --allow-prefix __ubsan_ --allow-prefix __sanitizer_ $deny_flags "$module" "$tmp/libretro-extra.ids" "$imp_ids" \
      > "$tmp/runs/libretro-symbols-extra.out" 2>&1; then
      ok=0
      why libretro-exports-live 'the checker accepted an ids list carrying a name the object does not export'
    elif ! grep -q -x -F -e '-- FAIL host-symbols-missing: ivs_not_defined' \
      "$tmp/runs/libretro-symbols-extra.out"; then
      ok=0
      why libretro-exports-live "the checker failed, but not by the appended name: $(grep -m 1 -e 'FAIL' \
        "$tmp/runs/libretro-symbols-extra.out")"
    fi
    # Direction 2: an exported name the list does not carry.
    awk '!/^#/ && NF { print $1 }' "$sym_ids" | grep -v -x -F -e retro_api_version > "$tmp/libretro-short.ids"
    if [ ! -s "$tmp/libretro-short.ids" ]; then
      ok=0
      why libretro-exports-live 'the shortened ids copy is empty, so the extra direction would compare nothing'
    elif CHECK_DIR="$root/tools/check" ROOT="$root" sh "$check_sym" --allow-prefix __asan_ \
      --allow-prefix __ubsan_ --allow-prefix __sanitizer_ $deny_flags "$module" "$tmp/libretro-short.ids" "$imp_ids" \
      > "$tmp/runs/libretro-symbols-short.out" 2>&1; then
      ok=0
      why libretro-exports-live 'the checker accepted an ids list missing a name the object exports'
    elif ! grep -q -x -F -e '-- FAIL host-symbols-extra: retro_api_version' \
      "$tmp/runs/libretro-symbols-short.out"; then
      ok=0
      why libretro-exports-live "the checker failed, but not by the dropped name: $(grep -m 1 -e 'FAIL' \
        "$tmp/runs/libretro-symbols-short.out")"
    fi
  fi
fi
result runner-process.libretro.exports
[ -z "$abi_token" ] || printf '%s\n' "$abi_token" >> "$tmp/results"
[ -z "$imports_token" ] || printf '%s\n' "$imports_token" >> "$tmp/results"

# Judge self-controls (D-23, T-04-59): the same checks run against wrong runners, shell scripts
# in the temp dir that replay this run's recorded reports with one defect each. A control passes
# only when the check fails with a finding of its intended token.
fakes="$tmp/fakes"
mkdir "$fakes" || exit 1
cp "$tmp/runs/scen-guest-assert-mismatch.out" "$fakes/gam.report" 2> /dev/null || : > "$fakes/gam.report"
cp "$tmp/runs/scen-diag-boot-pass.out" "$fakes/dbp.report" 2> /dev/null || : > "$fakes/dbp.report"
z64=0000000000000000000000000000000000000000000000000000000000000000
{
  printf '#!/bin/sh\n# Fake ivs-run: the guest-fail report, but exit 0.\n'
  printf 'cat "$(dirname "$0")/gam.report"\nexit 0\n'
} > "$fakes/exit-mismatch.sh"
{
  printf '#!/bin/sh\n# Fake ivs-run: the guest-fail report without its report.end line.\n'
  printf 'sed '"'"'$d'"'"' "$(dirname "$0")/gam.report"\nexit 10\n'
} > "$fakes/no-report-end.sh"
{
  printf '#!/bin/sh\n# Fake ivs-run: outcome pass with exit.code 10.\n'
  printf 'sed '"'"'s/^outcome guest-fail$/outcome pass/'"'"' "$(dirname "$0")/gam.report"\nexit 10\n'
} > "$fakes/outcome-exit.sh"
{
  printf '#!/bin/sh\n# Fake ivs-run: the pass report with a different digest.cpu.\n'
  printf 'sed '"'"'s/^digest\\.cpu .*/digest.cpu %s/'"'"' "$(dirname "$0")/dbp.report"\nexit 0\n' "$z64"
} > "$fakes/body.sh"
# self_control_run <slug> <expect> <check...>: runs the check against a stand-in and sets _sc to `ok`, `vacuous`
# or `wrong-reason`. <expect> is the COMPLETE set of finding tokens the stand-in is declared to produce, space
# separated, and the control is healthy only when the check's OBSERVED token set equals it exactly (review WR-02).
# A stand-in differs from a passing output in one limb, so an extra token means it differs in a second place and the
# rejection says nothing about the limb under test; a missing token means the declaration claims a limb the check
# never saw. Requiring the intended token's PRESENCE alone accepted the first case, which is the opposite of the
# property the committed stand-ins claim. Two tokens in a declaration are legitimate when ONE defect is judged by two
# limbs of the same check (an outcome word that is neither the expected outcome nor a pair of runner-outcomes.ids),
# and the declaration is what makes that explicit instead of invisible.
self_control_run() {
  _slug=$1; _exp=$2; shift 2
  : > "$tmp/why"
  if "$@"; then
    _sc=vacuous
    : > "$tmp/why"
    why judge-vacuous "the check accepted the fake runner of $_slug"
    return 0
  fi
  _scwant=$(printf '%s\n' $_exp | sort -u)
  _schave=$(sed -n 's/^\([a-z0-9-]*\):.*/\1/p' "$tmp/why" | sort -u)
  if [ -n "$_schave" ] && [ "$_scwant" = "$_schave" ]; then
    _sc=ok
    return 0
  fi
  _sc=wrong-reason
  {
    printf 'judge-wrong-reason: the check did not fail for exactly the declared set of %s:\n' "$_slug"
    printf 'declared: %s\n' "$(printf '%s ' $_exp)"
    printf 'observed: %s\n' "$(printf '%s ' ${_schave:-none})"
    cat "$tmp/why"
  } > "$tmp/why.2"
  mv "$tmp/why.2" "$tmp/why"
}

# self_control <slug> <expect> <check...>: runs the check; ok only when it fails for exactly the declared set.
self_control() {
  _slug=$1; _exp=$2; shift 2
  self_control_run "$_slug" "$_exp" "$@"
  ok=0
  if [ "$_sc" = ok ]; then ok=1; fi
  result "runner-process.judge.$_slug"
}

# check_libretro_symbols <ids>: the conforming MODULE's export pin as a JUDGE, so a stand-in is driven through
# the SAME code path the accept limb used rather than through a re-statement of it. It returns 0 when the
# checker accepts (self_control_run then reports the stand-in `vacuous`), and otherwise turns each of the
# checker's own `-- FAIL <token>: <text>` lines into one `why <token> <text>` line, which is exactly what
# self_control_run's complete-token-set rule reads (review WR-02).
check_libretro_symbols() {
  _ls_out="$tmp/runs/libretro-judge.out"
  if CHECK_DIR="$root/tools/check" ROOT="$root" sh "$root/tools/check/host-symbols.sh" \
    --allow-prefix __asan_ --allow-prefix __ubsan_ --allow-prefix __sanitizer_ $deny_flags \
    "$module" "$1" "$root/data/expected/libretro-imports.ids" > "$_ls_out" 2>&1; then
    return 0
  fi
  while IFS= read -r _l; do
    _t=$(printf '%s\n' "$_l" | sed -n 's/^-- FAIL \(host-symbols-[a-z-]*\):.*/\1/p')
    [ -n "$_t" ] || continue
    why "$_t" "${_l#-- FAIL }"
  done < "$_ls_out"
  return 1
}

# check_libretro_imports <imports ids>: the import allowlist as a JUDGE, through the same checker and the same
# --deny set the accept limb used, so a stand-in is driven through the real code path. 0 when the checker
# accepts, otherwise one `why <token> <text>` line per `-- FAIL <token>: <text>` it printed.
check_libretro_imports() {
  _li_out="$tmp/runs/libretro-imports-judge.out"
  if CHECK_DIR="$root/tools/check" ROOT="$root" sh "$root/tools/check/host-symbols.sh" \
    --allow-prefix __asan_ --allow-prefix __ubsan_ --allow-prefix __sanitizer_ $deny_flags \
    "$module" "$root/data/expected/libretro-symbols.ids" "$1" > "$_li_out" 2>&1; then
    return 0
  fi
  while IFS= read -r _l; do
    _t=$(printf '%s\n' "$_l" | sed -n 's/^-- FAIL \(host-symbols-[a-z-]*\):.*/\1/p')
    [ -n "$_t" ] || continue
    why "$_t" "${_l#-- FAIL }"
  done < "$_li_out"
  return 1
}

# runner-process.judge.libretro-symbols (plan 31-02, FE-01, I7, review WR-02): the export pin's two directions
# proved able to fire on THIS contract, each limb declaring the COMPLETE finding-token set it must observe. A
# stand-in whose observed set differs from its declared set in EITHER direction is refused as
# judge-wrong-reason, so a rejection that happened for a second, unrelated reason is a finding and not a pass.
# This is a case and not an inheritance from runner-process.host.exports because the shim's ids file and the
# module's are different contracts (scoping record section 4.2): a demonstration proved against one says
# nothing about the other, so both limbs are RUN here.
: > "$tmp/why"
ok=1
if [ -z "$module" ]; then
  ok=0; why libretro-symbols 'the eleventh argument (ivs_retro_libretro) is missing: the export stand-ins cannot be run'
else
  awk '!/^#/ && NF { print $1 }' "$root/data/expected/libretro-symbols.ids" > "$tmp/judge-sym-extra.ids"
  printf '%s\n' ivs_not_defined >> "$tmp/judge-sym-extra.ids"
  awk '!/^#/ && NF { print $1 }' "$root/data/expected/libretro-symbols.ids" \
    | grep -v -x -F -e retro_api_version > "$tmp/judge-sym-short.ids"
  : > "$tmp/judge-sym.why"
  self_control_run libretro-symbols-missing host-symbols-missing check_libretro_symbols "$tmp/judge-sym-extra.ids"
  [ "$_sc" = ok ] || { ok=0; cat "$tmp/why" >> "$tmp/judge-sym.why"; }
  self_control_run libretro-symbols-extra host-symbols-extra check_libretro_symbols "$tmp/judge-sym-short.ids"
  [ "$_sc" = ok ] || { ok=0; cat "$tmp/why" >> "$tmp/judge-sym.why"; }
  # Limb 3 (Phase 31 code review WR-06): the import allowlist's DENY set. The first deny row is appended to a
  # scratch copy of the committed allowlist - exactly the "a new row admits a new capability" edit - and must
  # be refused as host-symbols-import-forbidden. One defect, one token: the module does not import the name, so
  # nothing else moves. Derived from the deny file, never typed.
  _d1=$(awk '!/^#/ && NF { print $1; exit }' "$deny_ids")
  if [ -z "$_d1" ]; then
    ok=0; why libretro-symbols-import-forbidden "$deny_ids carries no deny row, so the limb would append nothing"
  else
    awk '!/^#/ && NF { print $1 }' "$imp_ids" > "$tmp/judge-imp-deny.ids"
    printf '%s\n' "$_d1" >> "$tmp/judge-imp-deny.ids"
    self_control_run libretro-symbols-import-forbidden host-symbols-import-forbidden \
      check_libretro_imports "$tmp/judge-imp-deny.ids"
    [ "$_sc" = ok ] || { ok=0; cat "$tmp/why" >> "$tmp/judge-sym.why"; }
  fi
  [ "$ok" -eq 1 ] || cp "$tmp/judge-sym.why" "$tmp/why"
fi
result runner-process.judge.libretro-symbols

# runner-process.libretro.shape (plan 31-02, FE-01, W24, I7, W19, W23, T-31-09): the OTHER half of W24, and the
# half a names pin cannot be. The exported set cannot see a layout change, so a reordered field, a widened flag
# or a moved constant would pass the export check; this case is what refuses it. The two readers are deliberately
# different programs: tests/ivs_libretro_shape PRINTS the numbers of host/libretro/ivs_libretro.h and never reads
# data/expected/libretro-abi-shape.ids, which tools/check/libretro-shape.sh compares against, so a run that
# compared one of them to itself could not pass. The token prints the committed file's OWN data-row count on both
# sides - <m>/<m> - so no figure here is typed and a file that shrank or grew moves the printed number.
: > "$tmp/why"
ok=1
shape_token=
if [ -z "$shape_probe" ]; then
  ok=0; why libretro-shape 'the twelfth argument (ivs_libretro_shape) is missing: the shape case cannot be run'
else
  check_shape="$root/tools/check/libretro-shape.sh"
  shape_ids="$root/data/expected/libretro-abi-shape.ids"
  if [ ! -f "$check_shape" ]; then
    ok=0; why libretro-shape "no $check_shape"
  elif [ ! -f "$shape_ids" ]; then
    ok=0; why libretro-shape "no $shape_ids"
  else
    m=$(awk '!/^#/ && NF' "$shape_ids" | grep -c .)
    ROOT="$root" sh "$check_shape" "$shape_probe" "$shape_ids" > "$tmp/runs/libretro-shape.out" 2>&1
    if ! grep -q -x -F -e "-- libretro-abi-shape $m/$m" "$tmp/runs/libretro-shape.out"; then
      ok=0
      _lf=$(grep -m 1 -e '^-- FAIL ' "$tmp/runs/libretro-shape.out")
      [ -n "$_lf" ] || _lf='the checker printed no pass line and no FAIL line'
      why libretro-shape "$_lf"
    fi
    shape_token="# -- libretro-abi-shape $m/$m"
  fi
fi
result runner-process.libretro.shape
[ -z "$shape_token" ] || printf '%s\n' "$shape_token" >> "$tmp/results"

# shape_swap <in> <out> <first value> <second value>: a scratch copy of the committed shape file with the FIRST
# TWO DATA ROWS' values swapped. Both values are read from the file by the caller, never typed, and the comment
# lines are copied through untouched, so the copy differs from the contract in exactly the two cells. The two rows
# differ because 31-01 committed the four struct sizes LARGEST FIRST: on a natural order the first two would both
# be 32 and the swap would change nothing, which is precisely the defect a stand-in exists to prevent.
shape_swap() {
  awk -v a="$3" -v b="$4" '
    /^#/ || !NF { print; next }
    { n++; if (n == 1) sub(/[^ \t]+$/, a); else if (n == 2) sub(/[^ \t]+$/, b); print }' "$1" > "$2"
}

# check_libretro_shape <ids>: the shape pin as a JUDGE, through the same checker the accept limb used. 0 when the
# checker accepts, otherwise one `why <token> <text>` line per `-- FAIL <token>: <text>` the checker printed.
check_libretro_shape() {
  _cs_out="$tmp/runs/libretro-shape-judge.out"
  if ROOT="$root" sh "$root/tools/check/libretro-shape.sh" "$shape_probe" "$1" > "$_cs_out" 2>&1; then
    return 0
  fi
  while IFS= read -r _l; do
    _t=$(printf '%s\n' "$_l" | sed -n 's/^-- FAIL \(libretro-abi-shape-[a-z-]*\):.*/\1/p')
    [ -n "$_t" ] || continue
    why "$_t" "${_l#-- FAIL }"
  done < "$_cs_out"
  return 1
}

# runner-process.judge.libretro-shape-stale (plan 31-02, FE-01, I7, W19, review WR-02): THE one genuinely new
# stand-in this phase owes (v0.7.0-scoping-frontends.md section 4.2). The export set cannot see a layout change, so
# without this limb a reordered or re-widened field would pass every other case in this phase. Two limbs, and both
# are needed: limb 1 proves the token FIRES on a real value change, and limb 2 proves it is not STUCK at fail - the
# same fixture with the two values swapped back must PASS - which is the predictions-differ-zero/-one shape.
# The declared set for limb 1 carries TWO tokens and that is the honest complete set, not slack: ONE defect (two
# swapped values) is judged by two limbs of the same checker, the cell comparison (libretro-abi-shape-stale) and
# the whole-block SHA (libretro-abi-shape-file). Requiring the set EXACTLY is what refuses a rejection for a third,
# unrelated reason (WR-02).
: > "$tmp/why"
ok=1
if [ -z "$shape_probe" ]; then
  ok=0; why libretro-shape-stale 'the twelfth argument (ivs_libretro_shape) is missing: the shape stand-in cannot be run'
else
  shape_ids="$root/data/expected/libretro-abi-shape.ids"
  _v1=$(awk '!/^#/ && NF { n++; if (n == 1) { print $3; exit } }' "$shape_ids")
  _v2=$(awk '!/^#/ && NF { n++; if (n == 2) { print $3; exit } }' "$shape_ids")
  m=$(awk '!/^#/ && NF' "$shape_ids" | grep -c .)
  if [ -z "$_v1" ] || [ -z "$_v2" ]; then
    ok=0
    why libretro-shape-stale 'the committed shape file carries fewer than two data rows, so the swap would change nothing'
  elif [ "$_v1" = "$_v2" ]; then
    ok=0
    why libretro-shape-stale "the first two shape rows carry the same value ($_v1), so swapping them changes nothing and the stand-in could not fail"
  else
    shape_swap "$shape_ids" "$tmp/shape-swapped.ids" "$_v2" "$_v1"
    shape_swap "$tmp/shape-swapped.ids" "$tmp/shape-restored.ids" "$_v1" "$_v2"
    : > "$tmp/shape.why"
    # Limb 1: two swapped values must be refused, by exactly the two tokens that one defect can move.
    self_control_run libretro-shape-stale 'libretro-abi-shape-stale libretro-abi-shape-file' \
      check_libretro_shape "$tmp/shape-swapped.ids"
    [ "$_sc" = ok ] || { ok=0; cat "$tmp/why" >> "$tmp/shape.why"; }
    # Limb 2: the same fixture with the values swapped BACK must pass, or the token is stuck at fail.
    if ROOT="$root" sh "$root/tools/check/libretro-shape.sh" "$shape_probe" "$tmp/shape-restored.ids" \
      > "$tmp/runs/libretro-shape-restored.out" 2>&1; then
      if ! grep -q -x -F -e "-- libretro-abi-shape $m/$m" "$tmp/runs/libretro-shape-restored.out"; then
        ok=0
        why libretro-shape-stale 'the restored copy exited 0 but printed no pass line, so its acceptance proves nothing'
      fi
    else
      ok=0
      why libretro-shape-stale "the same fixture with the two values swapped BACK was still refused, so the token is stuck at fail: $(grep -m 1 -e '^-- FAIL ' "$tmp/runs/libretro-shape-restored.out")"
    fi
    [ "$ok" -eq 1 ] || cat "$tmp/shape.why" >> "$tmp/why"
  fi
fi
result runner-process.judge.libretro-shape-stale

# runner-process.libretro.frame (plan 31-02, FE-01, ROADMAP Phase 31 criterion 3, T-31-10, T-31-11): the module
# dlopens and delivers ONE FRAME through its OWN entry points. The probe is not linked against ivs_core, so
# everything it knows about the machine arrives through the module's 25 entries, and it counts the callbacks
# itself: `frames` is its video-refresh count and `audio` its audio-frame count, so a module that loaded and
# delivered nothing cannot pass on a comparison of nothing. Since the code review, `frames >= 2` (one run each
# side of a refused second load, CR-03), `reload == 0` and `distinct >= 2` (two different pixel words over the
# run, WR-07 - a NULL pixel pointer or a frame of one repeated word no longer passes on the call count alone)
# are required BEFORE anything else is judged, in that order, and the absent grom.bin is the branch the fixture
# is built to take: the
# scratch system directory holds exec.bin copied from the build tree's boot-stub-2.exec and NO grom.bin, so the
# module's zero substitution (logged by name, checked by the probe) is what runs.
# HAPPY PATH ONLY. The six named refusals of the system-directory reader, the per-case `intercepted` counts, the
# .info firmware declarations and the full fake frontend are Phase 32's (31-CONTEXT.md's appended boundary
# resolution, A13). A reader must not read this case as an envelope conformance check: it proves one frame is
# delivered through one happy read, and nothing about what happens when a read is refused.
# A missing probe or a missing module is `not ok` with that reason, never a skip.
: > "$tmp/why"
ok=1
frame_token=
if [ -z "$frame_probe" ]; then
  ok=0; why libretro-frame 'the thirteenth argument (ivs_libretro_probe) is missing: the one-frame case cannot be run'
elif [ -z "$module" ]; then
  ok=0; why libretro-frame 'the eleventh argument (ivs_retro_libretro) is missing: there is no module to drive'
elif [ ! -f "$images/boot-stub-2.exec" ]; then
  ok=0; why libretro-frame "no $images/boot-stub-2.exec: the scratch system directory cannot be prepared"
elif [ ! -f "$images/lamp-tone.ivsc" ]; then
  ok=0; why libretro-frame "no $images/lamp-tone.ivsc: the one-frame case has no content"
else
  _sys="$tmp/libretro-sys"
  if ! mkdir -p "$_sys" || ! cp "$images/boot-stub-2.exec" "$_sys/exec.bin"; then
    ok=0; why libretro-frame 'the scratch system directory could not be prepared'
  elif [ -e "$_sys/grom.bin" ]; then
    ok=0; why libretro-frame 'a grom.bin appeared in the scratch system directory, so the absent-firmware branch would not be the one exercised'
  else
    run_one "$tmp" libretro-frame "$frame_probe" "$module" "$_sys" "$images/lamp-tone.ivsc"
    _fl="$tmp/runs/libretro-frame.out"
    if [ "$hung" -eq 1 ] || [ "$rc" -ne 0 ]; then
      ok=0
      why libretro-frame "exit $rc, hung $hung: $(sed -n 's/^-- FAIL //p' "$_fl" | head -n 1)"
    else
      _frames=$(sed -n 's/^-- libretro-frame frames=\([0-9][0-9]*\) audio=[0-9][0-9]* api=[0-9][0-9]* reload=[0-9][0-9]* distinct=[0-9][0-9]*$/\1/p' "$_fl" | head -n 1)
      _audio=$(sed -n 's/^-- libretro-frame frames=[0-9][0-9]* audio=\([0-9][0-9]*\) api=[0-9][0-9]* reload=[0-9][0-9]* distinct=[0-9][0-9]*$/\1/p' "$_fl" | head -n 1)
      _api=$(sed -n 's/^-- libretro-frame frames=[0-9][0-9]* audio=[0-9][0-9]* api=\([0-9][0-9]*\) reload=[0-9][0-9]* distinct=[0-9][0-9]*$/\1/p' "$_fl" | head -n 1)
      _reload=$(sed -n 's/^-- libretro-frame frames=[0-9][0-9]* audio=[0-9][0-9]* api=[0-9][0-9]* reload=\([0-9][0-9]*\) distinct=[0-9][0-9]*$/\1/p' "$_fl" | head -n 1)
      _distinct=$(sed -n 's/^-- libretro-frame frames=[0-9][0-9]* audio=[0-9][0-9]* api=[0-9][0-9]* reload=[0-9][0-9]* distinct=\([0-9][0-9]*\)$/\1/p' "$_fl" | head -n 1)
      # The level the substitution ACTUALLY arrived at, compared against the committed numbering (CR-02). Two
      # readers: data/expected/libretro-log-levels.ids and the module's own callback in this process.
      _grom=$(sed -n 's/^-- libretro-levels grom=\([-0-9][0-9]*\) refuse=[-0-9][0-9]*$/\1/p' "$_fl" | head -n 1)
      _warn=$(awk '$2 == "warn" { print $1 }' "$root/data/expected/libretro-log-levels.ids")
      if [ -z "$_api" ]; then
        ok=0; why libretro-frame 'the probe printed no -- libretro-frame line, so nothing was counted'
      elif [ "$_api" != "1" ]; then
        ok=0; why libretro-frame "api=$_api: the module does not report the API version the declaration pins"
      elif [ "$_frames" -lt 2 ]; then
        ok=0; why libretro-frame "frames=$_frames: two runs must deliver two frames, so a refused second load that killed the loaded game (CR-03) or a run that delivered nothing cannot pass"
      elif [ "$_audio" -lt 1 ]; then
        ok=0; why libretro-frame "audio=$_audio: not one audio frame reached the frontend"
      elif [ -z "$_warn" ]; then
        ok=0; why libretro-frame 'data/expected/libretro-log-levels.ids carries no warn row, so the substitution level would be compared to nothing'
      elif [ "$_grom" != "$_warn" ]; then
        ok=0; why libretro-frame "the grom.bin substitution arrived at level '$_grom' and the committed numbering puts warn at $_warn"
      elif [ "$_reload" != "0" ]; then
        ok=0; why libretro-frame "a second retro_load_game returned '$_reload' while a game was loaded: a refusal leaves the machine as it was (CR-03)"
      elif [ -z "$_distinct" ] || [ "$_distinct" -lt 2 ]; then
        ok=0
        why libretro-frame "distinct='$_distinct': the delivered frames carried fewer than two different pixel words, so a frame of nothing (or a NULL pointer) would have passed the frame count alone (WR-07)"
      else
        frame_token="# -- libretro-frame frames=$_frames audio=$_audio api=$_api"
      fi
    fi
  fi
fi
result runner-process.libretro.frame
[ -z "$frame_token" ] || printf '%s\n' "$frame_token" >> "$tmp/results"

# runner-process.libretro.dash-paths (Phase 55 code review WR-02): the probe is launched from scratch with both
# relative paths beginning with `-`. The explicit `--` keeps those positional paths out of option parsing; a live
# frame from the copied cartridge proves the pair was parsed and consumed, not just accepted as non-usage input.
: > "$tmp/why"
ok=1
dash_paths_token=
if [ -z "$frame_probe" ]; then
  ok=0; why libretro-dash-paths 'the thirteenth argument (ivs_libretro_probe) is missing: the dash-path case cannot be run'
elif [ -z "$module" ]; then
  ok=0; why libretro-dash-paths 'the eleventh argument (ivs_retro_libretro) is missing: there is no module to drive'
elif [ ! -f "$images/boot-stub-2.exec" ] || [ ! -f "$images/lamp-tone.ivsc" ]; then
  ok=0; why libretro-dash-paths 'the project-generated boot stub or cartridge is missing'
else
  _dash_sys="$tmp/-libretro-path-sys"
  _dash_cart="$tmp/-libretro-path-cart.ivsc"
  if ! mkdir -p "$_dash_sys" || ! cp "$images/boot-stub-2.exec" "$_dash_sys/exec.bin" ||
     ! cp "$images/lamp-tone.ivsc" "$_dash_cart"; then
    ok=0; why libretro-dash-paths 'the dash-prefixed relative path fixtures could not be prepared'
  else
    run_one "$tmp" libretro-dash-paths "$frame_probe" "$module" -- "-libretro-path-sys" "-libretro-path-cart.ivsc"
    _dpf="$tmp/runs/libretro-dash-paths.out"
    if [ "$hung" -eq 1 ] || [ "$rc" -ne 0 ]; then
      ok=0; why libretro-dash-paths "exit $rc, hung $hung: $(sed -n 's/^-- FAIL //p' "$_dpf" | head -n 1)"
    else
      _dash_frames=$(sed -n 's/^-- libretro-frame frames=\([0-9][0-9]*\) audio=[0-9][0-9]* api=1 reload=0 distinct=[0-9][0-9]*$/\1/p' "$_dpf" | head -n 1)
      if [ -z "$_dash_frames" ] || [ "$_dash_frames" -lt 2 ]; then
        ok=0; why libretro-dash-paths 'the real probe printed no passing frame line from the dash-prefixed cartridge path'
      else
        dash_paths_token="# -- libretro-dash-paths system=1 content=1 frames=$_dash_frames"
      fi
    fi
  fi
fi
result runner-process.libretro.dash-paths
[ -z "$dash_paths_token" ] || printf '%s\n' "$dash_paths_token" >> "$tmp/results"

# runner-process.libretro.refusals (Phase 31 code review WR-02, W21, W25, T-31-04): a frontend hands the module a
# PATH and has no watchdog, so the module must refuse a path that is not a regular file BY NAME, before it opens
# anything. The recorded acceptance (T-31-04) rested on this suite's own watchdog, which says nothing about the
# artifact: open(2) on a FIFO with no writer blocks forever, and the frontend hangs inside retro_load_game with no
# timeout, no log line and no way back. The limb below hands the probe a real FIFO as the content path and
# requires: the probe returned (the watchdog never fired), it returned nonzero, its log named
# `the content path is not a regular file`, the load took under 1000 ms as the probe's own monotonic clock
# measured it, and no frame was delivered. A reader that opens before it stats cannot pass any of the four.
: > "$tmp/why"
ok=1
if [ -z "$frame_probe" ]; then
  ok=0; why libretro-refusals 'the thirteenth argument (ivs_libretro_probe) is missing: the refusal case cannot be run'
elif [ -z "$module" ]; then
  ok=0; why libretro-refusals 'the eleventh argument (ivs_retro_libretro) is missing: there is no module to hand a path to'
elif [ ! -f "$images/boot-stub-2.exec" ]; then
  ok=0; why libretro-refusals "no $images/boot-stub-2.exec: the scratch system directory cannot be prepared"
else
  _rsys="$tmp/libretro-refuse-sys"
  _rfifo="$tmp/libretro-refuse.fifo"
  if ! mkdir -p "$_rsys" || ! cp "$images/boot-stub-2.exec" "$_rsys/exec.bin"; then
    ok=0; why libretro-refusals 'the scratch system directory could not be prepared'
  elif ! mkfifo "$_rfifo"; then
    ok=0; why libretro-refusals 'mkfifo failed, so the non-regular-file limb cannot be built'
  else
    run_one "$tmp" libretro-refusal-fifo "$frame_probe" "$module" "$_rsys" "$_rfifo"
    _rf="$tmp/runs/libretro-refusal-fifo.out"
    _rms=$(sed -n 's/^-- libretro-load rc=[-0-9][0-9]* ms=\([0-9][0-9]*\)$/\1/p' "$_rf" | head -n 1)
    if [ "$hung" -eq 1 ]; then
      ok=0
      why libretro-refusals "the probe was still running after ${limit}s with a FIFO as the content path: a reader that opens before it stats blocks forever (W21)"
    elif [ "$rc" -eq 0 ]; then
      ok=0; why libretro-refusals 'the probe exited 0 with a FIFO as the content path, so the module opened it'
    elif ! grep -q -F -e 'the content path is not a regular file' "$_rf"; then
      ok=0
      why libretro-refusals "the refusal did not name the non-regular path: $(sed -n 's/^-- FAIL //p' "$_rf" | head -n 1)"
    elif [ -z "$_rms" ]; then
      ok=0; why libretro-refusals 'the probe printed no -- libretro-load line, so its own elapsed time was not measured'
    elif [ "$_rms" -ge 1000 ]; then
      ok=0; why libretro-refusals "the non-regular path was refused after ${_rms} ms: W25 requires under a second"
    elif grep -q -e '^-- libretro-frame ' "$_rf"; then
      ok=0; why libretro-refusals 'the refused load still delivered a frame'
    fi
    # Limb 2 (WR-03): a frontend that refuses SET_PIXEL_FORMAT. retro_set_environment clears libretro.log on
    # entry, so a refusal logged before GET_LOG_INTERFACE installs the writer can never reach the frontend and
    # is dead code. Both named lines must arrive - the callback's own refusal and the load's - and the level
    # must be the committed `error` row, which is what a level-filtering frontend acts on.
    run_one "$tmp" libretro-refusal-format "$frame_probe" "$module" "$_rsys" "$images/lamp-tone.ivsc" \
      --refuse-format
    _rff="$tmp/runs/libretro-refusal-format.out"
    _errlvl=$(sed -n 's/^-- libretro-levels grom=[-0-9][0-9]* refuse=\([-0-9][0-9]*\)$/\1/p' "$_rff" | head -n 1)
    _err=$(awk '$2 == "error" { print $1 }' "$root/data/expected/libretro-log-levels.ids")
    if [ "$hung" -eq 1 ]; then
      ok=0; why libretro-refusals 'the refused-pixel-format limb did not return'
    elif [ "$rc" -eq 0 ]; then
      ok=0; why libretro-refusals 'the module accepted a frontend that refused XRGB8888'
    elif ! grep -q -F -e 'pixel format refused' "$_rff"; then
      ok=0
      why libretro-refusals 'the pixel-format refusal never reached the frontend log: retro_set_environment logged it before it installed the writer (WR-03)'
    elif ! grep -q -F -e 'the frontend did not accept XRGB8888' "$_rff"; then
      ok=0; why libretro-refusals 'the load did not name the refused pixel format'
    elif [ -z "$_err" ]; then
      ok=0; why libretro-refusals 'data/expected/libretro-log-levels.ids carries no error row, so the refusal level would be compared to nothing'
    elif [ "$_errlvl" != "$_err" ]; then
      ok=0; why libretro-refusals "the named refusal arrived at level '$_errlvl' and the committed numbering puts error at $_err"
    fi
  fi
fi
result runner-process.libretro.refusals
# The FIFO limb's own token (plan 32-01, FE-02, W25). Two mechanisms refuse a non-regular content path and they must be
# distinguishable: THIS line is the ARTIFACT-level statement (a FIFO handed to the dlopened module is refused before
# anything opens, measured by the probe's own monotonic clock) and `# -- libretro-refusals` below is the SOURCE-level
# statement of each class (the matrix binary counting the calls it interposed). The figure is the `_rms` this case
# already measured, printed from that value and never re-derived. Phase 32's `libretro-cases` view (32-02) requires an
# `ok` result followed by at least one `# -- libretro` line for every counted id, so this line is part of the case's
# contract and not decoration: removing it later turns `libretro-cases` red for a reason that is not a defect.
[ -z "${_rms:-}" ] || printf '# -- libretro-refusal-fifo ms=%s\n' "$_rms" >> "$tmp/results"

# runner-process.libretro.input (plan 31-02, FE-01, I17, W19, W23, T-31-09): the 31 controller bits are TOTAL.
# tools/check/libretro-input.sh compares data/expected/libretro-input.ids against data/expected/input-bits.ids in
# both directions, so a bit with no row and a row naming a bit the inventory does not carry are each refused by
# name, and a state that is neither `mapped` nor `unmapped:<reason>` is refused too. The case spawns the script
# ONCE and the comparison is awk INSIDE it, so there is no second child (lever 1, 31-CONTEXT.md's cost section).
# WHAT IS PRINTED, and where each figure comes from: `mapped` and `unmapped` are the table's own state counts and
# `total` is data/expected/input-bits.ids's own data-row count, so `mapped + unmapped = total` is a printed
# arithmetic fact about two committed files and not an assertion inside this case. `total` is asserted to equal
# the inventory's count here, so a script that counted its own input differently could not pass.
: > "$tmp/why"
ok=1
input_token=
check_input="$root/tools/check/libretro-input.sh"
input_table="$root/data/expected/libretro-input.ids"
input_bits="$root/data/expected/input-bits.ids"
if [ ! -f "$check_input" ]; then
  ok=0; why libretro-input "no $check_input"
elif [ ! -f "$input_table" ] || [ ! -f "$input_bits" ]; then
  ok=0; why libretro-input 'data/expected/libretro-input.ids or data/expected/input-bits.ids is missing'
else
  _t=$(awk '!/^#/ && NF' "$input_bits" | grep -c .)
  _out="$tmp/runs/libretro-input.out"
  sh "$check_input" "$input_table" "$input_bits" > "$_out" 2>&1
  _m=$(sed -n 's/^-- libretro-input mapped=\([0-9][0-9]*\)\/[0-9][0-9]* unmapped=[0-9][0-9]* total=[0-9][0-9]*$/\1/p' "$_out" | head -n 1)
  _u=$(sed -n 's/^-- libretro-input mapped=[0-9][0-9]*\/[0-9][0-9]* unmapped=\([0-9][0-9]*\) total=[0-9][0-9]*$/\1/p' "$_out" | head -n 1)
  if [ -z "$_m" ]; then
    ok=0
    _lf=$(grep -m 1 -e '^-- FAIL ' "$_out")
    [ -n "$_lf" ] || _lf='the checker printed no pass line and no FAIL line'
    why libretro-input "$_lf"
  elif ! grep -q -x -F -e "-- libretro-input mapped=$_m/$_t unmapped=$_u total=$_t" "$_out"; then
    ok=0
    why libretro-input "the pass line does not carry the inventory's own bit count ($_t) as its total: $(grep -m 1 -e '^-- libretro-input mapped=' "$_out")"
  elif [ "$((_m + _u))" -ne "$_t" ]; then
    ok=0
    why libretro-input "mapped + unmapped = $((_m + _u)) is not the inventory's $_t bits, so the table is not total"
  else
    input_token="# -- libretro-input mapped=$_m/$_t unmapped=$_u"
  fi
fi
result runner-process.libretro.input
[ -z "$input_token" ] || printf '%s\n' "$input_token" >> "$tmp/results"

# runner-process.libretro.input-bindings (Phase 31 code review CR-01, WR-01, I17, W19): the case that PRESSES a
# control, and the reason CR-01 shipped. `libretro-input` above proves the TABLE is total; it says nothing about
# whether the artifact READS it, and until this case existed nothing in the phase ever set an input bit, so the
# disc predicate could report two directions for one and no case could see it. The executable INCLUDES
# host/libretro/ivs_libretro.c, so the predicate, the sampler and the generated table it drives are the module's
# own bytes; it probes every row of that table and requires EXACTLY the row's bit. The four AXIS rows are probed
# on the axis and again with a small orthogonal component on each side, which is the shape the unfixed predicate
# got wrong (a stick 0.29 degrees off vertical reported N|E = $06 = `disc_ene`).
# WHAT IS PRINTED, and where each figure comes from: `rows` is the ARTIFACT's own binding-table length, `probes`
# is the number of inputs the case pressed and `ok` the number that named exactly one bit. `rows` is compared to
# the COMMITTED table's own `mapped` row count - two readers, so a table that shrank or grew cannot agree with
# itself - and `ok` must equal `probes`, so a case that pressed nothing cannot pass.
: > "$tmp/why"
ok=1
if [ -z "$bind_probe" ]; then
  ok=0
  why libretro-input-bindings 'the fourteenth argument (ivs_libretro_input) is missing: the input case cannot be run'
elif [ ! -f "$input_table" ]; then
  ok=0; why libretro-input-bindings "no $input_table"
else
  run_one "$tmp" libretro-input-bindings "$bind_probe"
  _bl="$tmp/runs/libretro-input-bindings.out"
  if [ "$hung" -eq 1 ] || [ "$rc" -ne 0 ]; then
    ok=0
    why libretro-input-bindings "exit $rc, hung $hung: $(sed -n 's/^-- FAIL //p' "$_bl" | head -n 1)"
  else
    _br=$(sed -n 's/^-- libretro-input-bindings rows=\([0-9][0-9]*\) probes=[0-9][0-9]* ok=[0-9][0-9]*$/\1/p' "$_bl" | head -n 1)
    _bp=$(sed -n 's/^-- libretro-input-bindings rows=[0-9][0-9]* probes=\([0-9][0-9]*\) ok=[0-9][0-9]*$/\1/p' "$_bl" | head -n 1)
    _bo=$(sed -n 's/^-- libretro-input-bindings rows=[0-9][0-9]* probes=[0-9][0-9]* ok=\([0-9][0-9]*\)$/\1/p' "$_bl" | head -n 1)
    _bw=$(awk '$3 == "mapped"' "$input_table" | grep -c .)
    if [ -z "$_br" ]; then
      ok=0; why libretro-input-bindings 'the case printed no -- libretro-input-bindings line, so nothing was pressed'
    elif [ "$_br" -ne "$_bw" ]; then
      ok=0
      why libretro-input-bindings "the artifact's binding table carries $_br rows and data/expected/libretro-input.ids names $_bw mapped rows, so the table the case pressed is not the table the pin describes"
    elif [ "$_bo" -ne "$_bp" ]; then
      ok=0
      why libretro-input-bindings "only $_bo of $_bp probes named exactly the row's bit: $(sed -n 's/^-- FAIL libretro-input-bindings: //p' "$_bl" | head -n 1)"
    fi
  fi
fi
result runner-process.libretro.input-bindings
# The token (plan 32-01, FE-02). 32-02's `libretro-cases` view counts how many `^runner-process\.libretro\.` ids produced
# an `ok` result FOLLOWED BY at least one `# -- libretro` line, so an id that ran green but printed no token would read
# short on a correct tree. The figures are the ones this case already computed: `rows` the artifact's own binding-table
# length, `probes` the inputs it pressed and `ok` the number that named exactly one bit. Printed whenever the
# measurement was MADE, pass or fail, so a failing case still shows why.
[ -z "${_br:-}" ] || printf '# -- libretro-input-bindings rows=%s probes=%s ok=%s\n' "$_br" "$_bp" "$_bo" >> "$tmp/results"

# check_libretro_input <table>: the input pin as a JUDGE, through the same script the accept limb ran. 0 when the
# checker accepts, otherwise one `why <token> <text>` line per `-- FAIL <token>: <text>` it printed.
check_libretro_input() {
  _ci_out="$tmp/runs/libretro-input-judge.out"
  if sh "$root/tools/check/libretro-input.sh" "$1" "$root/data/expected/input-bits.ids" > "$_ci_out" 2>&1; then
    return 0
  fi
  while IFS= read -r _l; do
    _t=$(printf '%s\n' "$_l" | sed -n 's/^-- FAIL \(libretro-input-[a-z-]*\):.*/\1/p')
    [ -n "$_t" ] || continue
    why "$_t" "${_l#-- FAIL }"
  done < "$_ci_out"
  return 1
}

# runner-process.judge.libretro-input-gap (plan 31-02, FE-01, I17, W19, review WR-02): WHY this stand-in exists
# rather than being inherited - I17 refuses "a bit that is neither" BY NAME, and `mapped=31/31 unmapped=0` is only
# a measurement if that refusal is reachable: a table whose `unmapped` column could never fire would print the
# same 31/31 for the wrong reason (W19). Two limbs on scratch copies of the committed table, so the contract the
# gate judges is never mutated:
#   limb 1 - one row DELETED and a second row's state set to a word that is neither `mapped` nor
#            `unmapped:<reason>`; the declared set is the complete pair libretro-input-missing +
#            libretro-input-state, so a stand-in that produced only one of the two is judge-wrong-reason.
#   limb 2 - the same fixture with the bad state restored, and the declared set is exactly
#            libretro-input-missing. This is what tells the two limbs apart: neither token can hide the other.
# Phase 31 code review WR-04 and WR-05 add three more limbs on the same principle - a `mapped` row that reaches
# nothing and a bit listed twice are exactly the ways `mapped=31/31` can print while the table is not total:
#   limb 3 - the first joypad row's port changed to 7, which is outside the four controller words the artifact
#            reads; declared set exactly libretro-input-unreachable.
#   limb 4 - the first analog row's sign pair changed to 0:0, which no class test can reach; declared set
#            exactly libretro-input-unreachable.
#   limb 5 - the first data row appended a second time; declared set exactly libretro-input-duplicate, which is
#            the only token a duplicate can move because the check refuses it before any count is taken.
: > "$tmp/why"
ok=1
if [ ! -f "$check_input" ]; then
  ok=0; why libretro-input-gap "no $check_input"
else
  _n1=$(awk '!/^#/ && NF { n++; if (n == 1) { print $1; exit } }' "$input_table")
  _s2=$(awk '!/^#/ && NF { n++; if (n == 2) { print $3; exit } }' "$input_table")
  if [ -z "$_n1" ] || [ -z "$_s2" ]; then
    ok=0; why libretro-input-gap 'the committed table carries fewer than two data rows, so the fixture would change nothing'
  else
    # The first data row is dropped and the second carries a state that is neither of the two legal forms.
    awk '!NF || /^#/ { print; next }
         { n++; if (n == 1) next; if (n == 2) $3 = "neither"; print }' "$input_table" > "$tmp/input-gap.ids"
    # The same fixture with the bad state restored: the row is still missing, and nothing else is wrong with it.
    awk '!NF || /^#/ { print; next }
         { n++; if (n == 1) next; print }' "$input_table" > "$tmp/input-gap-restored.ids"
    : > "$tmp/input-gap.why"
    self_control_run libretro-input-gap 'libretro-input-missing libretro-input-state' \
      check_libretro_input "$tmp/input-gap.ids"
    [ "$_sc" = ok ] || { ok=0; cat "$tmp/why" >> "$tmp/input-gap.why"; }
    self_control_run libretro-input-gap-restored libretro-input-missing \
      check_libretro_input "$tmp/input-gap-restored.ids"
    [ "$_sc" = ok ] || { ok=0; cat "$tmp/why" >> "$tmp/input-gap.why"; }
    # limb 3: the first joypad row's port becomes 7. 7 is chosen only because it is outside the four words the
    # artifact reads (IVS_INPUT_CONTROLLER_WORDS); every value outside 0..3 behaves identically and the refusal
    # names the port it found. Derived from the committed row, never retyped.
    _jp=$(awk '!/^#/ && NF && $2 ~ /^joypad:/ { print $2; exit }' "$input_table")
    _jrow=$(awk '!/^#/ && NF && $2 ~ /^joypad:/ { print $1; exit }' "$input_table")
    if [ -n "$_jp" ] && [ -n "$_jrow" ]; then
      _jp_bad=$(printf '%s\n' "$_jp" | sed 's/^joypad:[0-3]:/joypad:7:/')
      awk -v row="$_jrow" -v bad="$_jp_bad" '
        !NF || /^#/ { print; next }
        $1 == row && !done { $2 = bad; done = 1 }
        { print }' "$input_table" > "$tmp/input-unreachable-port.ids"
      if [ "$_jp_bad" = "$_jp" ]; then
        ok=0; why libretro-input-unreachable-port "the first joypad row's port could not be moved off 0..3 ($_jp)"
      else
        self_control_run libretro-input-unreachable-port libretro-input-unreachable \
          check_libretro_input "$tmp/input-unreachable-port.ids"
        [ "$_sc" = ok ] || { ok=0; cat "$tmp/why" >> "$tmp/input-gap.why"; }
      fi
    else
      ok=0; why libretro-input-unreachable-port 'the committed table carries no joypad row, so the port limb would change nothing'
    fi
    # limb 4: the first analog row's sign pair becomes 0:0, the pair no class test can reach.
    _arow=$(awk '!/^#/ && NF && $2 ~ /^analog:/ { print $1; exit }' "$input_table")
    _ap=$(awk '!/^#/ && NF && $2 ~ /^analog:/ { print $2; exit }' "$input_table")
    if [ -n "$_arow" ] && [ -n "$_ap" ]; then
      _ap_bad=$(printf '%s\n' "$_ap" | awk -F: 'BEGIN { OFS = ":" } { $4 = "0"; $5 = "0"; print }')
      awk -v row="$_arow" -v bad="$_ap_bad" '
        !NF || /^#/ { print; next }
        $1 == row && !done { $2 = bad; done = 1 }
        { print }' "$input_table" > "$tmp/input-unreachable-zero.ids"
      if [ "$_ap_bad" = "$_ap" ]; then
        ok=0; why libretro-input-unreachable-zero "the first analog row already has both signs 0 ($_ap)"
      else
        self_control_run libretro-input-unreachable-zero libretro-input-unreachable \
          check_libretro_input "$tmp/input-unreachable-zero.ids"
        [ "$_sc" = ok ] || { ok=0; cat "$tmp/why" >> "$tmp/input-gap.why"; }
      fi
    else
      ok=0; why libretro-input-unreachable-zero 'the committed table carries no analog row, so the sign limb would change nothing'
    fi
    # limb 5: one data row listed twice.
    awk '!NF || /^#/ { print; next } !seen++ { first = $0 } { print } END { if (first != "") print first }' \
      "$input_table" > "$tmp/input-duplicate.ids"
    self_control_run libretro-input-duplicate libretro-input-duplicate \
      check_libretro_input "$tmp/input-duplicate.ids"
    [ "$_sc" = ok ] || { ok=0; cat "$tmp/why" >> "$tmp/input-gap.why"; }
    [ "$ok" -eq 1 ] || cat "$tmp/input-gap.why" >> "$tmp/why"
  fi
fi
result runner-process.judge.libretro-input-gap

# ---- The named refusal matrix (plan 32-01, FE-02, W25, W19, I7) ---------------------------------------------
# Two mechanisms refuse a content path and they are kept apart on purpose (32-CONTEXT.md). The probe's FIFO limb
# above is the ARTIFACT-LEVEL statement: the dlopened module refuses before anything opens, under a second. The
# matrix below is the SOURCE-LEVEL statement of each of FE-02's six classes, with the number of calls each case
# actually interposed. Counting through dlopen would print intercepted=0 for every case - a dlopened object binds
# fopen/stat to libc or libSystem - so the matrix is a SEPARATELY LINKED binary that INCLUDES the adapter.
#
# The scratch trees, prepared once and shared by the accept limb and its stand-ins: a system directory holding the
# project's own boot stub as exec.bin and NO grom.bin (so the module's zero-GROM substitution is the branch taken
# and the absent-firmware path is not what is under test), and a scratch directory the binary plants fixtures in.
refusal_sys="$tmp/libretro-refusal-matrix-sys"
refusal_scratch="$tmp/libretro-refusal-matrix-scratch"
refusal_pin="$root/data/expected/libretro-refusals.ids"
refusal_check="$root/tools/check/libretro-refusals.sh"
# The ONE reason table (CR-01): the pin names an `IVS_REASON_*` NAME and the comparator resolves the number a case
# prints through this file. Declared here, before the matrix cases, because the comparator takes it as its third
# argument and the state case below reads the same file - one path, never two copies of it.
api_reasons="$root/data/expected/api-reasons.ids"
refusals_ready=0
refusals_prepare() {
  if [ "$refusals_ready" -eq 1 ]; then return 0; fi
  if ! mkdir -p "$refusal_sys" "$refusal_scratch"; then return 1; fi
  if ! cp "$images/boot-stub-2.exec" "$refusal_sys/exec.bin"; then return 1; fi
  if [ -e "$refusal_sys/grom.bin" ]; then return 1; fi
  refusals_ready=1
  return 0
}

# check_refusals <pin> <run output>: the ONE comparison, run through the same script the plan's own verify runs, so
# the accept limb, the stand-ins and the plan's check are one code path and a stand-in is never a re-statement of
# the comparison it falsifies. 0 when both programs accepted, otherwise one `why <token> <text>` line per
# `-- FAIL <token>: <text>` either of them printed. The binary's own findings come FIRST and are read from the run
# output, because the binary refuses ITSELF when a case intercepted nothing (`libretro-refusals-nothing`); the
# comparator skips the count comparison for such a limb, so `--misplant` yields exactly one token and not two (WR-02).
refusal_pass=
check_refusals() {
  _cr_rc=0
  if [ ! -f "$2" ]; then
    why libretro-refusals-missing "no matrix run output at $2"
    return 1
  fi
  while IFS= read -r _l; do
    _t=$(printf '%s\n' "$_l" | sed -n 's/^-- FAIL \(libretro-refusals-[a-z-]*\):.*/\1/p')
    [ -n "$_t" ] || continue
    why "$_t" "${_l#-- FAIL }"
    _cr_rc=1
  done < "$2"
  _cr_out="$tmp/runs/libretro-refusals-check.out"
  if ! sh "$refusal_check" "$1" "$2" "$api_reasons" > "$_cr_out" 2>&1; then
    while IFS= read -r _l; do
      _t=$(printf '%s\n' "$_l" | sed -n 's/^-- FAIL \(libretro-refusals-[a-z-]*\):.*/\1/p')
      [ -n "$_t" ] || continue
      why "$_t" "${_l#-- FAIL }"
      _cr_rc=1
    done < "$_cr_out"
  fi
  [ "$_cr_rc" -eq 0 ] || return 1
  refusal_pass=$(grep -x -E -- '-- libretro-refusals named=[0-9]+/[0-9]+ limbs=[0-9]+ intercepted=[0-9]+' "$_cr_out" | head -n 1)
  [ -n "$refusal_pass" ] || { why libretro-refusals-missing 'the comparator printed no pass line'; return 1; }
  return 0
}

# runner-process.libretro.refusal-matrix (plan 32-01, FE-02, W25, W19, T-32-02): each of FE-02's six classes is
# refused BY NAME, and each case prints the number of calls IT drew on its OWN planted path. The comparison lives in
# tools/check/libretro-refusals.sh - one program, so the accept limb, the stand-ins and the plan's verify cannot
# disagree. WHAT IS PRINTED, and where each figure comes from: `named` is how many of the pin's own distinct classes
# produced a named refusal, its denominator is the pin's own class count, `limbs` is the pin's own data-row count and
# `intercepted` is the sum of the per-case counts THE RUN produced - never a typed figure. A limb that intercepted
# nothing fails in the binary (`libretro-refusals-nothing`), so a case that exercised no read cannot pass.
: > "$tmp/why"
ok=1
refusal_matrix_token=
if [ -z "$refusals_probe" ]; then
  ok=0; why libretro-refusals 'the fifteenth argument (ivs_libretro_refusals) is missing: the matrix case cannot be run'
elif [ ! -f "$images/boot-stub-2.exec" ]; then
  ok=0; why libretro-refusals "no $images/boot-stub-2.exec: the scratch system directory cannot be prepared"
elif [ ! -f "$refusal_pin" ]; then
  ok=0; why libretro-refusals "no $refusal_pin"
elif [ ! -f "$refusal_check" ]; then
  ok=0; why libretro-refusals "no $refusal_check"
elif [ ! -f "$api_reasons" ]; then
  ok=0; why libretro-refusals "no $api_reasons: the reason column would be compared to nothing"
elif ! refusals_prepare; then
  ok=0; why libretro-refusals 'the scratch system or scratch directory could not be prepared, or a grom.bin appeared in it'
else
  run_one "$tmp" libretro-refusals "$refusals_probe" "$refusal_sys" "$refusal_scratch"
  if [ "$hung" -eq 1 ]; then
    ok=0; why libretro-refusals 'the matrix binary was still running when the watchdog fired'
  elif [ "$rc" -ne 0 ]; then
    ok=0
    why libretro-refusals "exit $rc: $(sed -n 's/^-- FAIL //p' "$tmp/runs/libretro-refusals.out" | head -n 1)"
  elif ! check_refusals "$refusal_pin" "$tmp/runs/libretro-refusals.out"; then
    ok=0
  fi
  if [ -z "$refusal_pass" ]; then ok=0; fi
  if [ "$ok" -eq 1 ]; then refusal_matrix_token="# $refusal_pass"; fi
fi
result runner-process.libretro.refusal-matrix
[ -z "$refusal_matrix_token" ] || printf '%s\n' "$refusal_matrix_token" >> "$tmp/results"

# runner-process.judge.libretro-refusal-matrix (plan 32-01, FE-02, W25, I7, W19, WR-02): the matrix's stand-ins,
# each driven through the SAME comparator the accept limb ran, so a stand-in is never a re-statement of the
# comparison it falsifies. They are separate limbs because they are separate mechanisms:
#   1. `--misplant` - the adapter is handed a sibling path the matrix never counts, so the per-path count is 0 and the
#      binary refuses ITSELF (`libretro-refusals-nothing`). That proves the count can be ZERO and that zero is
#      refused - the falsifier W19 requires to be reachable in both directions, without which `intercepted=<n>` could
#      only ever print a positive number.
#   2. a scratch pin whose first `expected-calls` moved by one (`libretro-refusals-count`) - proves the COMPARISON is
#      live, not merely that a number is printed.
#   3. a scratch pin whose first expected TEXT is swapped with another row's (`libretro-refusals-text`) - proves the
#      NAME is compared and not merely printed.
#   4. a scratch pin in which the two expected REASON NAMES are swapped (`libretro-refusals-reason`) - Phase 32
#      review CR-01. `truncated/short` and `wrong-signature/magic` share one expected TEXT on purpose, so the
#      reason NAME is the only thing that tells them apart; swapping the names proves that comparison is live.
#   5. a scratch copy of the ACCEPT RUN in which `wrong-signature/magic` reports the TRUNCATED number
#      (`libretro-refusals-reason`) - CR-01's own near-miss: a run whose reason is TRUNCATED where the pin says
#      MAGIC. The number is taken from this run's `truncated/short` line, never typed.
#   6. a scratch copy of the ACCEPT RUN in which the absent case echoes the READ-ERROR case's own log line
#      (`libretro-refusals-text`) - Phase 32 review CR-02. The absent sentence is a strict PREFIX of the read-error
#      one, so the comparator's old substring check accepted this run; the two lines are the distinction the typed
#      reader exists to make, and the replacement line is taken from this run's own bytes, never typed.
# Each limb declares its COMPLETE finding-token set, so a rejection for a second, unrelated reason is
# judge-wrong-reason (WR-02). Every limb refuses itself BY NAME when the fixture cannot support it (fewer than two
# data rows, no two rows with different texts or reason names, no two distinct log lines), because a stand-in that
# changed nothing would be judged on a comparison of nothing.
: > "$tmp/why"
ok=1
refusal_judge_token=
_rj_limbs=0
_rj_nothing=0
_rj_count=0
_rj_text=0
_rj_reason=0
if [ -z "$refusals_probe" ]; then
  ok=0; why libretro-refusals-nothing 'the fifteenth argument (ivs_libretro_refusals) is missing: the matrix stand-in cannot be run'
elif [ ! -f "$refusal_pin" ]; then
  ok=0; why libretro-refusals-nothing "no $refusal_pin"
elif [ ! -f "$refusal_check" ]; then
  ok=0; why libretro-refusals-nothing "no $refusal_check"
elif [ ! -f "$api_reasons" ]; then
  ok=0; why libretro-refusals-nothing "no $api_reasons: the reason limb would compare nothing"
elif [ ! -f "$images/boot-stub-2.exec" ] || ! refusals_prepare; then
  ok=0; why libretro-refusals-nothing 'the scratch trees for the matrix stand-in could not be prepared'
elif [ ! -s "$tmp/runs/libretro-refusals.out" ]; then
  # Limbs 2 and 3 read the ACCEPT run's own output, so without it they would compare nothing and the stand-ins would
  # be judged on a vacuous comparison. Named, never skipped.
  ok=0; why libretro-refusals-nothing 'the accept limb produced no matrix output, so the stand-ins would compare nothing'
else
  : > "$tmp/refusal-judge.why"
  run_one "$tmp" libretro-refusals-misplant "$refusals_probe" "$refusal_sys" "$refusal_scratch" --misplant
  if [ "$hung" -eq 1 ]; then
    ok=0; why libretro-refusals-nothing 'the --misplant limb did not return'
  else
    self_control_run libretro-refusals-nothing libretro-refusals-nothing \
      check_refusals "$refusal_pin" "$tmp/runs/libretro-refusals-misplant.out"
    if [ "$_sc" = ok ]; then
      _rj_limbs=$((_rj_limbs + 1))
      _rj_nothing=1
    else
      ok=0; cat "$tmp/why" >> "$tmp/refusal-judge.why"
    fi
  fi
  # Limb 2: one `expected-calls` moved by one. The accept run's own output is reused - the SAME bytes the accept limb
  # judged - so the only thing that changed is the pin. The mutation is derived from the committed row, never retyped.
  _rj_rows=$(awk '!/^#/ && NF' "$refusal_pin" | grep -c .)
  if [ "$_rj_rows" -lt 2 ]; then
    ok=0
    why libretro-refusals-count "the pin carries $_rj_rows data row(s), so moving one count would be indistinguishable from a whole-file change"
  else
    awk '!NF || /^#/ { print; next }
         !done { $3 = $3 + 1; done = 1 }
         { print }' "$refusal_pin" > "$tmp/refusal-pin-count.ids"
    if cmp -s "$refusal_pin" "$tmp/refusal-pin-count.ids"; then
      ok=0
      why libretro-refusals-count 'the moved-count pin is byte-identical to the committed one, so the limb would compare nothing'
    else
      self_control_run libretro-refusals-count libretro-refusals-count \
        check_refusals "$tmp/refusal-pin-count.ids" "$tmp/runs/libretro-refusals.out"
      if [ "$_sc" = ok ]; then
        _rj_limbs=$((_rj_limbs + 1))
        _rj_count=1
      else
        ok=0; cat "$tmp/why" >> "$tmp/refusal-judge.why"
      fi
    fi
  fi
  # Limb 3: the first expected TEXT swapped with another row's. Two rows whose texts DIFFER are required, because
  # swapping two rows that carry the same sentence would change nothing - the vacuity guard the plan names.
  _rj_swap=$(awk '!/^#/ && NF {
                   text = $1; for (i = 5; i <= NF; i++) text = text " " $i
                   if (n == 0) { first = text; firstrow = $0; n = 1; next }
                   if (!done && text != first) { print firstrow; print $0; done = 1 }
                 }' "$refusal_pin")
  if [ -z "$_rj_swap" ]; then
    ok=0
    why libretro-refusals-text 'no two pin rows carry different expected texts, so swapping two would change nothing'
  else
    _rj_a=$(printf '%s\n' "$_rj_swap" | sed -n 1p)
    _rj_b=$(printf '%s\n' "$_rj_swap" | sed -n 2p)
    _rj_ta=$(printf '%s\n' "$_rj_a" | awk '{ for (i = 5; i <= NF; i++) printf "%s%s", (i > 5 ? " " : ""), $i }')
    _rj_tb=$(printf '%s\n' "$_rj_b" | awk '{ for (i = 5; i <= NF; i++) printf "%s%s", (i > 5 ? " " : ""), $i }')
    awk -v ra="$_rj_a" -v rb="$_rj_b" -v ta="$_rj_ta" -v tb="$_rj_tb" '
      !NF || /^#/ { print; next }
      $0 == ra { print $1 " " $2 " " $3 " " $4 " " tb; next }
      $0 == rb { print $1 " " $2 " " $3 " " $4 " " ta; next }
      { print }' "$refusal_pin" > "$tmp/refusal-pin-text.ids"
    if cmp -s "$refusal_pin" "$tmp/refusal-pin-text.ids"; then
      ok=0
      why libretro-refusals-text 'the swapped-text pin is byte-identical to the committed one, so the limb would compare nothing'
    else
      self_control_run libretro-refusals-text libretro-refusals-text \
        check_refusals "$tmp/refusal-pin-text.ids" "$tmp/runs/libretro-refusals.out"
      if [ "$_sc" = ok ]; then
        _rj_limbs=$((_rj_limbs + 1))
        _rj_text=1
      else
        ok=0; cat "$tmp/why" >> "$tmp/refusal-judge.why"
      fi
    fi
  fi
  # Limb 4 (Phase 32 review CR-01): the two expected REASON NAMES swapped. Two rows whose reason names DIFFER are
  # required, because swapping two rows that carry the same name (or two `-` rows) would change nothing. Both the
  # `-` rows and the named rows are compared, so the swap is taken between two NAMED rows - the pair the shared
  # text makes indistinguishable. Declared set exactly libretro-refusals-reason.
  _rj_rswap=$(awk '!/^#/ && NF && $4 != "-" {
                    if (n == 0) { first = $4; firstrow = $0; n = 1; next }
                    if (!done && $4 != first) { print firstrow; print $0; done = 1 }
                  }' "$refusal_pin")
  if [ -z "$_rj_rswap" ]; then
    ok=0
    why libretro-refusals-reason 'fewer than two pin rows carry different expected reason names, so swapping two would change nothing'
  else
    _rj_ra=$(printf '%s\n' "$_rj_rswap" | sed -n 1p)
    _rj_rb=$(printf '%s\n' "$_rj_rswap" | sed -n 2p)
    _rj_na=$(printf '%s\n' "$_rj_ra" | awk '{ print $4 }')
    _rj_nb=$(printf '%s\n' "$_rj_rb" | awk '{ print $4 }')
    awk -v ra="$_rj_ra" -v rb="$_rj_rb" -v na="$_rj_na" -v nb="$_rj_nb" '
      !NF || /^#/ { print; next }
      $0 == ra { $4 = nb; print; next }
      $0 == rb { $4 = na; print; next }
      { print }' "$refusal_pin" > "$tmp/refusal-pin-reason.ids"
    if cmp -s "$refusal_pin" "$tmp/refusal-pin-reason.ids"; then
      ok=0
      why libretro-refusals-reason 'the swapped-reason pin is byte-identical to the committed one, so the limb would compare nothing'
    else
      self_control_run libretro-refusals-reason libretro-refusals-reason \
        check_refusals "$tmp/refusal-pin-reason.ids" "$tmp/runs/libretro-refusals.out"
      if [ "$_sc" = ok ]; then
        _rj_limbs=$((_rj_limbs + 1))
        _rj_reason=$((_rj_reason + 1))
      else
        ok=0; cat "$tmp/why" >> "$tmp/refusal-judge.why"
      fi
    fi
  fi
  # Limb 5 (Phase 32 review CR-01): the `wrong-signature/magic` case line's `reason=` replaced by the number the
  # `truncated/short` case printed, both read out of this run. This is the near-miss the review names - a run whose
  # reason is TRUNCATED where the pin says MAGIC - and the old comparator printed `named=6/6 limbs=7 intercepted=20`
  # on exactly this run. Declared set exactly libretro-refusals-reason.
  _rj_trunc_reason=$(awk '$3 == "case=truncated/short" {
                            for (i = 1; i <= NF; i++) if (index($i, "reason=") == 1) { print substr($i, 8); exit }
                          }' "$tmp/runs/libretro-refusals.out")
  _rj_magic_reason=$(awk '$3 == "case=wrong-signature/magic" {
                            for (i = 1; i <= NF; i++) if (index($i, "reason=") == 1) { print substr($i, 8); exit }
                          }' "$tmp/runs/libretro-refusals.out")
  if [ -z "$_rj_trunc_reason" ] || [ "$_rj_trunc_reason" = "-" ] || [ "$_rj_trunc_reason" = "$_rj_magic_reason" ]; then
    ok=0
    why libretro-refusals-reason 'the run carries no truncated reason distinct from the wrong-signature one, so the near-miss limb would change nothing'
  else
    awk -v k="case=wrong-signature/magic" -v r="$_rj_trunc_reason" '
      /^-- libretro-refusals case=/ && $3 == k && !done { sub(/reason=[^ ]*$/, "reason=" r); done = 1 }
      { print }' "$tmp/runs/libretro-refusals.out" > "$tmp/refusal-run-magic-truncated.out"
    if cmp -s "$tmp/runs/libretro-refusals.out" "$tmp/refusal-run-magic-truncated.out"; then
      ok=0
      why libretro-refusals-reason 'the wrong-signature-reports-TRUNCATED run is byte-identical to the accept run, so the limb would compare nothing'
    else
      self_control_run libretro-refusals-reason libretro-refusals-reason \
        check_refusals "$refusal_pin" "$tmp/refusal-run-magic-truncated.out"
      if [ "$_sc" = ok ]; then
        _rj_limbs=$((_rj_limbs + 1))
        _rj_reason=$((_rj_reason + 1))
      else
        ok=0; cat "$tmp/why" >> "$tmp/refusal-judge.why"
      fi
    fi
  fi
  # Limb 6 (Phase 32 review CR-02): the absent case's `LOG:` line replaced by the read-error case's OWN line, both
  # taken from this run's own bytes. The absent expectation is a strict PREFIX of the read-error sentence, so the
  # comparator's old `grep -F` accepted this run; a WHOLE-LINE comparison refuses it. Declared set exactly
  # libretro-refusals-text.
  _rj_io_line=$(awk '/^-- libretro-refusals case=read-error\/io / { want = 1; next }
                     want && /^LOG: / { print; exit }' "$tmp/runs/libretro-refusals.out")
  _rj_absent_line=$(awk '/^-- libretro-refusals case=absent\/absent / { want = 1; next }
                         want && /^LOG: / { print; exit }' "$tmp/runs/libretro-refusals.out")
  if [ -z "$_rj_io_line" ] || [ "$_rj_io_line" = "$_rj_absent_line" ]; then
    ok=0
    why libretro-refusals-text 'the run carries no read-error log line distinct from the absent one, so the prefix limb would change nothing'
  else
    awk -v io="$_rj_io_line" '
      /^-- libretro-refusals case=/ { on = ($3 == "case=absent/absent") ? 1 : 0; print; next }
      on && /^LOG: / { print io; on = 0; next }
      { print }' "$tmp/runs/libretro-refusals.out" > "$tmp/refusal-run-absent-io.out"
    if cmp -s "$tmp/runs/libretro-refusals.out" "$tmp/refusal-run-absent-io.out"; then
      ok=0
      why libretro-refusals-text 'the absent-echoes-the-read-error run is byte-identical to the accept run, so the limb would compare nothing'
    else
      self_control_run libretro-refusals-text libretro-refusals-text \
        check_refusals "$refusal_pin" "$tmp/refusal-run-absent-io.out"
      if [ "$_sc" = ok ]; then
        _rj_limbs=$((_rj_limbs + 1))
        _rj_text=$((_rj_text + 1))
      else
        ok=0; cat "$tmp/why" >> "$tmp/refusal-judge.why"
      fi
    fi
  fi
  if [ "$ok" -ne 1 ]; then cat "$tmp/refusal-judge.why" >> "$tmp/why"; fi
  if [ "$ok" -eq 1 ]; then
    refusal_judge_token="# -- libretro-refusals-judge limbs=$_rj_limbs nothing=$_rj_nothing count=$_rj_count text=$_rj_text reason=$_rj_reason"
  fi
fi
result runner-process.judge.libretro-refusal-matrix
[ -z "$refusal_judge_token" ] || printf '%s\n' "$refusal_judge_token" >> "$tmp/results"

# Phase 55's entry gate: the same bounded output judge accepts the demo-shaped NULL-load stand-in and rejects
# blank, missing, stuck-idle and undersized bad-geometry streams through named reasons. Keep each child on
# run_one's watchdog path; the bad-geometry control also requires clean stderr so a sanitizer/crash cannot
# count as the expected refusal.
: > "$tmp/why"
ok=1
demo_output_token=
demo_output_line=
demo_late_ok=0
if [ -z "$frame_probe" ] || [ -z "$module" ]; then
  ok=0; why libretro-demo-output 'the dynamic probe or module argument is missing'
elif ! refusals_prepare; then
  ok=0; why libretro-demo-output 'the phase-55 scratch trees could not be prepared'
else
  run_one "$tmp" libretro-demo-output-pass "$frame_probe" "$module" "$tmp" "$tmp" --mode demo-output --standin pass
  if [ "$hung" -eq 1 ] || [ "$wdbad" -ne 0 ]; then
    ok=0; why libretro-demo-output 'the positive output stand-in did not complete under the watchdog'
  elif [ "$rc" -ne 0 ]; then
    ok=0; why libretro-demo-output "the positive output stand-in exited $rc: $(sed -n 's/^-- FAIL //p' "$tmp/runs/libretro-demo-output-pass.out" | head -n 1)"
  else
    demo_output_line=$(grep -x -E -- '^-- libretro-demo-output result=pass callbacks=11 runs=11 null=0 key1-samples=[1-9][0-9]* pressed=00D02020 idle=001040E0,001040E0,00000000 held=00D02020,001040E0,00000000$' "$tmp/runs/libretro-demo-output-pass.out" | head -n 1)
    [ -n "$demo_output_line" ] || { ok=0; why libretro-demo-output 'the positive output stand-in produced no complete observed witness'; }
  fi
  for demo_kind in blank missing stuck-idle bad-geometry late; do
    case "$demo_kind" in
      blank) demo_expected=libretro-demo-output-blank ;;
      missing) demo_expected=libretro-demo-output-missing ;;
      stuck-idle) demo_expected=libretro-demo-output-input-transition ;;
      bad-geometry) demo_expected=libretro-demo-output-geometry ;;
      late) demo_expected=press-to-frame-late ;;
    esac
    run_one "$tmp" "libretro-demo-output-$demo_kind" "$frame_probe" "$module" "$tmp" "$tmp" --mode demo-output --standin "$demo_kind"
    if [ "$hung" -eq 1 ] || [ "$wdbad" -ne 0 ]; then
      ok=0; why libretro-demo-output "the $demo_kind output control did not complete under the watchdog"
    elif [ "$rc" -eq 0 ]; then
      ok=0; why libretro-demo-output "the $demo_kind output control unexpectedly passed the shared judge"
    elif [ "$demo_kind" = bad-geometry ] && [ -s "$tmp/runs/libretro-demo-output-$demo_kind.err" ]; then
      ok=0; why libretro-demo-output 'the bad-geometry control wrote stderr (possible sanitizer or crash evidence)'
    elif ! grep -q -E -- "^-- FAIL $demo_expected:" "$tmp/runs/libretro-demo-output-$demo_kind.out"; then
      ok=0; why libretro-demo-output "the $demo_kind output control did not fail for $demo_expected"
    elif [ "$demo_kind" = late ]; then
      demo_late_ok=1
    fi
  done
  if [ "$ok" -eq 1 ]; then demo_output_token="# ${demo_output_line#-- }"; fi
fi
result runner-process.judge.libretro-demo-output
[ -z "$demo_output_token" ] || printf '%s\n' "$demo_output_token" >> "$tmp/results"
# Plan 94-03 (GRD-02): the one-call-late press is refused by name. Its call-8 lamp pixel is the idle word while its
# call-11 pixel is the held word, so only press-to-frame-late can fire; a judge that checked call 11 alone would pass it.
# Emitted unconditionally (review WR-04): when the probe or module is absent, refusals_prepare fails or the late
# stand-in does not fail for press-to-frame-late, this is a named not-ok rather than a missing id the inventory
# reports as tests-missing. The file's header rule is that a missing argument is not ok, never a skip.
: > "$tmp/why"
ok=1
if [ "$demo_late_ok" -ne 1 ]; then
  ok=0
  why host-press-late 'the late stand-in did not fail for press-to-frame-late (it did not run, or ran without the expected token)'
fi
result runner-process.judge.host-press-late

# The source-included access judge uses the same zero-access comparator for its no-call stand-in, a real wrapped
# stat attempt against a disposable missing path, and an independent frontend system-directory query.
: > "$tmp/why"
ok=1
demo_access_token=
demo_access_pass=
if [ -z "$refusals_probe" ]; then
  ok=0; why libretro-demo-access 'the source-included refusal probe argument is missing'
elif ! refusals_prepare; then
  ok=0; why libretro-demo-access 'the phase-55 access scratch trees could not be prepared'
else
  run_one "$tmp" libretro-demo-access-standin "$refusals_probe" "$refusal_sys" "$refusal_scratch" --demo-access-standin
  if [ "$hung" -eq 1 ] || [ "$wdbad" -ne 0 ]; then
    ok=0; why libretro-demo-access 'the no-call access stand-in did not complete under the watchdog'
  elif [ "$rc" -ne 0 ]; then
    ok=0; why libretro-demo-access "the no-call access stand-in exited $rc: $(sed -n 's/^-- FAIL //p' "$tmp/runs/libretro-demo-access-standin.out" | head -n 1)"
  else
    demo_access_pass=$(grep -x -E -- '^-- libretro-demo-access result=pass file-calls=0 system-directory-queries=0$' "$tmp/runs/libretro-demo-access-standin.out" | head -n 1)
    [ -n "$demo_access_pass" ] || { ok=0; why libretro-demo-access 'the no-call access stand-in printed no zero-access result'; }
  fi
  run_one "$tmp" libretro-demo-access-stat "$refusals_probe" "$refusal_sys" "$refusal_scratch" --demo-access-stat
  if [ "$hung" -eq 1 ] || [ "$wdbad" -ne 0 ]; then
    ok=0; why libretro-demo-access 'the injected stat attempt did not complete under the watchdog'
  elif [ "$rc" -eq 0 ] || ! grep -q -E -- '^-- FAIL libretro-demo-access-file: file-calls=[1-9][0-9]* system-directory-queries=0$' "$tmp/runs/libretro-demo-access-stat.out"; then
    ok=0; why libretro-demo-access 'the shared access judge did not reject the intercepted stat attempt by file-call count'
  fi
  run_one "$tmp" libretro-demo-access-query "$refusals_probe" "$refusal_sys" "$refusal_scratch" --demo-access-query
  if [ "$hung" -eq 1 ] || [ "$wdbad" -ne 0 ]; then
    ok=0; why libretro-demo-access 'the injected system-directory query did not complete under the watchdog'
  elif [ "$rc" -eq 0 ] || ! grep -q -E -- '^-- FAIL libretro-demo-access-query: file-calls=0 system-directory-queries=[1-9][0-9]*$' "$tmp/runs/libretro-demo-access-query.out"; then
    ok=0; why libretro-demo-access 'the shared access judge did not reject the frontend query by its independent count'
  fi
  if [ "$ok" -eq 1 ]; then
    demo_access_stat=$(sed -n 's/^-- FAIL libretro-demo-access-file: file-calls=\([0-9][0-9]*\) system-directory-queries=0$/\1/p' "$tmp/runs/libretro-demo-access-stat.out" | head -n 1)
    demo_access_query=$(sed -n 's/^-- FAIL libretro-demo-access-query: file-calls=0 system-directory-queries=\([0-9][0-9]*\)$/\1/p' "$tmp/runs/libretro-demo-access-query.out" | head -n 1)
    demo_access_token="# -- libretro-demo-access file-calls=0 system-directory-queries=0 injected-stat=$demo_access_stat injected-query=$demo_access_query"
  fi
fi
result runner-process.judge.libretro-demo-access
[ -z "$demo_access_token" ] || printf '%s\n' "$demo_access_token" >> "$tmp/results"

# ---- The fake frontend's three modes (plan 32-01, FE-02, T-32-04) -------------------------------------------
# The SAME dlopen probe extended with `--mode av|input|state`, default `frame`, so today's invocation and
# --refuse-format stay byte-identical and no second binary splits the artifact evidence. It still links no core
# library and includes only host/libretro/ivs_libretro.h for the module's ABI; the one core TU it compiles is
# core/src/common/ivs_sha256.c, for the reseal the state mode needs (stated in the probe's header and in
# tests/CMakeLists.txt, not absorbed).
#
# `ivsn-literals.ids` is the ORACLE that predates every serializer in this tree, so anchoring the snapshot's length,
# prefix, parameter digest and INPUT frame against it is what makes each offset here an observation. The state mode's
# six extra facts live in `libretro-state.ids` because ivsn-literals.ids is frozen (W9/I9) and because a second copy of
# a number it already holds is a number that can disagree.
ivsn_literals="$root/data/expected/ivsn-literals.ids"
state_ids="$root/data/expected/libretro-state.ids"
# `api_reasons` is declared with the refusal-matrix paths above: the state case resolves its two printed reasons
# through the same table the refusal comparator uses, and one declaration is one path.
modes_sys="$tmp/libretro-modes-sys"
modes_ready=0
modes_prepare() {
  if [ "$modes_ready" -eq 1 ]; then return 0; fi
  if ! mkdir -p "$modes_sys"; then return 1; fi
  if ! cp "$images/boot-stub-2.exec" "$modes_sys/exec.bin"; then return 1; fi
  if [ -e "$modes_sys/grom.bin" ]; then return 1; fi
  modes_ready=1
  return 0
}

# Phase 55 preserves the ordinary path's named null-path refusal and proves it touches no files or frontend directory.
: > "$tmp/why"
ok=1
null_path_token=
if [ -z "$refusals_probe" ]; then
  ok=0; why libretro-null-path 'the source-included refusal probe argument is missing'
elif ! refusals_prepare; then
  ok=0; why libretro-null-path 'the phase-55 access scratch trees could not be prepared'
else
  run_one "$tmp" libretro-null-path "$refusals_probe" "$refusal_sys" "$refusal_scratch" --null-path
  _np="$tmp/runs/libretro-null-path.out"
  if [ "$hung" -eq 1 ] || [ "$wdbad" -ne 0 ]; then
    ok=0; why libretro-null-path 'the non-null game with a null path did not complete under the watchdog'
  elif [ "$rc" -ne 0 ]; then
    ok=0; why libretro-null-path "exit $rc: $(sed -n 's/^-- FAIL //p' "$_np" | head -n 1)"
  else
    null_path_token=$(grep -x -F -- '-- libretro-null-path result=pass load=0 file-calls=0 directory-queries=0 video=0 content-path-logs=1 firmware-logs=0 reason=no content path was named' "$_np" | head -n 1)
    [ -n "$null_path_token" ] || { ok=0; why libretro-null-path 'the source-included harness did not report the exact named refusal with zero file, directory, and video calls'; }
  fi
fi
result runner-process.libretro.null-path-refusal
[ -z "$null_path_token" ] || printf '# %s\n' "$null_path_token" >> "$tmp/results"

# A live authored load and a declined system directory share the source-included adapter seam.
: > "$tmp/why"
ok=1
system_directory_token=
if [ -z "$refusals_probe" ] || ! refusals_prepare || [ ! -f "$images/lamp-tone.ivsc" ]; then
  ok=0; why libretro-system-directory 'the probe or authored fixtures could not be prepared'
else
  run_one "$tmp" libretro-system-directory "$refusals_probe" "$refusal_sys" "$refusal_scratch" \
    --decline-system-directory "$images/lamp-tone.ivsc"
  _sd="$tmp/runs/libretro-system-directory.out"
  if [ "$hung" -eq 1 ] || [ "$wdbad" -ne 0 ]; then
    ok=0; why libretro-system-directory 'the paired load did not complete under the watchdog'
  elif [ "$rc" -ne 0 ]; then
    ok=0; why libretro-system-directory "exit $rc: $(sed -n 's/^-- FAIL //p' "$_sd" | head -n 1)"
  else
    system_directory_token=$(grep -x -E -- '-- libretro-system-directory result=pass load=0 queries=1 errors=1 files=0 video=0 accepted-files=[1-9][0-9]* accepted-frames=[1-9][0-9]* controls=6' "$_sd" | head -n 1)
    [ -n "$system_directory_token" ] || { ok=0; why libretro-system-directory 'the paired load or controls produced no pass evidence'; }
  fi
fi
result runner-process.judge.libretro-system-directory-refusal
[ -z "$system_directory_token" ] || printf '# %s\n' "$system_directory_token" >> "$tmp/results"

# The supported load and missing EXEC use one system directory. Keep it separate
# from the matrix's shared firmware because this probe moves its stub to a sibling.
: > "$tmp/why"
ok=1
missing_exec_token=
missing_exec_sys="$tmp/libretro-missing-exec/system"
missing_exec_sibling="$tmp/libretro-missing-exec/sibling"
if [ -z "$refusals_probe" ] || [ ! -f "$images/lamp-tone.ivsc" ] ||
   ! mkdir -p "$missing_exec_sys" "$missing_exec_sibling" ||
   ! cp "$images/boot-stub-2.exec" "$missing_exec_sys/exec.bin"; then
  ok=0; why libretro-missing-exec 'the probe or authored fixtures could not be prepared'
else
  run_one "$tmp" libretro-missing-exec "$refusals_probe" "$missing_exec_sys" "$missing_exec_sibling" \
    --missing-exec "$images/lamp-tone.ivsc"
  _me="$tmp/runs/libretro-missing-exec.out"
  if [ "$hung" -ne 0 ] || [ "$wdbad" -ne 0 ]; then
    ok=0; why libretro-missing-exec 'the paired load did not complete under the watchdog'
  elif [ "$rc" -ne 0 ] || [ -s "$tmp/runs/libretro-missing-exec.err" ]; then
    ok=0; why libretro-missing-exec "exit $rc: $(sed -n 's/^-- FAIL //p' "$_me" | head -n 1)"
  else
    missing_exec_token=$(grep -x -E -- '-- libretro-missing-exec result=pass load=0 queries=1 cart-bytes=[1-9][0-9]* exec-absent=[1-9][0-9]* grom-accesses=0 errors=1 load-video=0 run-video=0 accepted-cart-bytes=[1-9][0-9]* accepted-exec-bytes=8192 accepted-frames=[1-9][0-9]* controls=10' "$_me")
    [ -n "$missing_exec_token" ] || { ok=0; why libretro-missing-exec 'the paired load or controls produced no pass evidence'; }
  fi
fi
result runner-process.judge.libretro-missing-exec
[ -z "$missing_exec_token" ] || printf '# %s\n' "$missing_exec_token" >> "$tmp/results"

# Phase 82. The genuine positive is checked against the authored diagnostic's
# checked expectations before its firmware identities become refusal expectations.
cart_directory_fields() {
  awk -v refusal="$3" '
    function expect(key, value) {
      if (seen[key] != 1 || actual[key] != value) print key
    }
    NR == FNR {
      if ($1 ~ /^slot\./ || $1 ~ /^step\.1\.assert\./)
        reference[$1] = substr($0, length($1) + 2)
      next
    }
    { seen[$1]++; actual[$1] = substr($0, length($1) + 2) }
    END {
      for (key in seen) if (seen[key] != 1) print "duplicate " key
      for (key in seen) if (key ~ /^step\.1\.assert\./ && !(key in reference)) print "unexpected " key
      for (key in reference) if (key ~ /^step\.1\.assert\./) assertions++
      if (assertions != 18) print "assertion inventory"
      expect("scenario.id", "diag-boot-pass")
      expect("scenario.profile", "intv-2609-ntsc-family-p1")
      expect("step.1.expected_stop", "halted")
      split("exec grom cart", roles, " ")
      for (i = 1; i <= (refusal ? 2 : 3); i++) {
        slot = "slot." roles[i]
        expect(slot ".loaded", "1")
        expect(slot ".status", "ok")
        expect(slot ".reason", "0")
        for (j = 1; j <= 2; j++) {
          key = slot (j == 1 ? ".length_bytes" : ".sha256")
          value = reference[key]
          if (j == 1 ? value !~ /^[1-9][0-9]*$/ : length(value) != 64 || value ~ /[^0-9a-f]/)
            print "invalid reference " key
          expect(key, value)
        }
      }
      for (key in reference) {
        if (key !~ /^step\.1\.assert\./) continue
        if (!refusal) expect(key, reference[key])
        else {
          value = reference[key]
          sub(/^pass /, "not-run ", value)
          sub(/ got [^ ]+$/, " got -", value)
          expect(key, value)
        }
      }
      if (refusal) {
        expect("slot.cart.loaded", "0"); expect("slot.cart.length_bytes", "0")
        expect("slot.cart.sha256", "-"); expect("slot.cart.status", "-"); expect("slot.cart.reason", "-")
        expect("step.1.now_ticks", "-"); expect("step.1.overshoot_ticks", "-")
        expect("step.1.stop_reason", "-"); expect("host.calls", "2")
      } else {
        expect("step.1.stop_reason", "halted")
        if (seen["step.1.now_ticks"] != 1 || actual["step.1.now_ticks"] !~ /^[1-9][0-9]*$/)
          print "step.1.now_ticks"
      }
    }
  ' "$1" "$2"
}

check_cart_directory_refusal() {
  judge "$1" 13 missing-fixture 'not-regular role=cart path=diag-cpu-1.ivsc' '' || :
  cart_bad_fields=$(cart_directory_fields "$tmp/runs/cart-dir-regular.out" "$tmp/runs/$1.out" 1) || why cart-directory-fields "could not read the reports"
  [ -z "$cart_bad_fields" ] || why cart-directory-fields "$cart_bad_fields"
  [ ! -s "$tmp/runs/$1.err" ] || why cart-directory-stderr 'runner wrote stderr'
  [ "$found" -eq 0 ]
}

cart_directory_control() {
  (
    whytarget="$tmp/cart-dir-control.why"
    : > "$whytarget"
    awk -v field="$1" -v value="$2" '
      $1 == field {
        if ($0 != field " " value) changed++
        print field " " value
        next
      }
      { print }
      END { if (changed != 1) exit 1 }
    ' "$tmp/runs/cart-dir-refusal.out" > "$tmp/runs/cart-dir-control.out" || exit 1
    : > "$tmp/runs/cart-dir-control.err"
    rc=$3
    if check_cart_directory_refusal cart-dir-control; then exit 1; fi
    [ "$(cat "$whytarget")" = "$4" ]
  ) || { ok=0; why cart-directory-control "control $1 did not fail solely at $4"; }
}

: > "$tmp/why"
ok=1
cart_dir="$tmp/cart-directory"
cart_path="$cart_dir/diag-cpu-1.ivsc"
if ! mkdir "$cart_dir" ||
   ! cp "$images/boot-stub.exec" "$images/diag-cpu-1.ivsc" "$cart_dir/" ||
   [ ! -f "$cart_path" ] || [ -L "$cart_path" ]; then
  ok=0; why cart-directory-fixture 'could not prepare the authored regular file'
else
  run_one "$tmp" cart-dir-regular "$ivs_run" --content-dir "$cart_dir" "$scen/diag-boot-pass.ivss"
  judge cart-dir-regular 0 pass '-' '' || ok=0
  cart_bad_fields=$(cart_directory_fields "$root/data/golden/diag-cpu-1.digests" "$tmp/runs/cart-dir-regular.out" 0) || { ok=0; why cart-directory-positive "could not read the reports"; }
  [ -z "$cart_bad_fields" ] || { ok=0; why cart-directory-positive "$cart_bad_fields"; }
  if ! mv "$cart_path" "$cart_dir/regular.ivsc" || ! mkdir "$cart_path" ||
     [ ! -d "$cart_path" ] || [ -L "$cart_path" ]; then
    ok=0; why cart-directory-fixture 'could not substitute an ordinary directory'
  elif [ "$ok" -eq 1 ]; then
    run_one "$tmp" cart-dir-refusal "$ivs_run" --content-dir "$cart_dir" "$scen/diag-boot-pass.ivss"
    if check_cart_directory_refusal cart-dir-refusal; then
      cart_directory_control host.calls 1 13 'cart-directory-fields: host.calls'
      cart_directory_control outcome.detail 'missing role=cart path=diag-cpu-1.ivsc' 13 \
        "detail: outcome.detail 'missing role=cart path=diag-cpu-1.ivsc', expected 'not-regular role=cart path=diag-cpu-1.ivsc'"
      cart_directory_control slot.exec.loaded 0 13 'cart-directory-fields: slot.exec.loaded'
      cart_directory_control slot.cart.status IVS_E_FORMAT 13 'cart-directory-fields: slot.cart.status'
      cart_directory_control slot.cart.loaded 1 13 'cart-directory-fields: slot.cart.loaded'
      cart_directory_control step.1.now_ticks 1 13 'cart-directory-fields: step.1.now_ticks'
      (rc=0; whytarget="$tmp/cart-dir-false-success.why"
       : > "$whytarget"
       if check_cart_directory_refusal cart-dir-refusal; then exit 1; fi
       [ "$(cat "$whytarget")" = 'exit-code: exit 0, expected 13' ]) ||
        { ok=0; why cart-directory-control 'false process success did not fail solely at exit-code'; }
    else
      ok=0
    fi
  fi
fi
result runner-process.judge.cart-directory-refusal

# Phase 55: the dynamic module unloads ordinary content, rejects an unloaded run, then loads exact NULL twice in the
# same init session. Both null sessions use the shared output judge and report zero path observations.
: > "$tmp/why"
ok=1
null_demo_token=
if [ -z "$frame_probe" ] || [ -z "$module" ]; then
  ok=0; why libretro-demo-null-lifecycle 'the dynamic probe or module argument is missing'
elif [ ! -f "$images/lamp-tone.ivsc" ]; then
  ok=0; why libretro-demo-null-lifecycle "no $images/lamp-tone.ivsc: the lifecycle probe has no ordinary transition"
elif ! modes_prepare; then
  ok=0; why libretro-demo-null-lifecycle 'the lifecycle probe system directory could not be prepared'
else
  run_one "$tmp" libretro-demo-null-lifecycle "$frame_probe" "$module" "$modes_sys" "$images/lamp-tone.ivsc" --mode demo-reload
  _nl="$tmp/runs/libretro-demo-null-lifecycle.out"
  if [ "$hung" -eq 1 ] || [ "$wdbad" -ne 0 ]; then
    ok=0; why libretro-demo-null-lifecycle 'the direct unload and exact-NULL reloads did not complete under the watchdog'
  elif [ "$rc" -ne 0 ]; then
    ok=0; why libretro-demo-null-lifecycle "exit $rc: $(sed -n 's/^-- FAIL //p' "$_nl" | head -n 1)"
  else
    _null_outputs=$(grep -c -E -- '^-- libretro-demo-output result=pass source=null callbacks=11 runs=11 null=0 key1-samples=[1-9][0-9]* pressed=00D02020 directory-queries=0 content-path-logs=0 firmware-logs=0 idle=001040E0,001040E0,00000000 held=00D02020,001040E0,00000000$' "$_nl" || true)
    _unloaded=$(grep -c -F -- '-- libretro-demo-unloaded result=pass video-callbacks=0' "$_nl" || true)
    _cycle=$(grep -c -F -- '-- libretro-demo-null-lifecycle result=pass launches=2 one-init=1 unloaded-video=0' "$_nl" || true)
    if [ "$_null_outputs" -ne 2 ] || [ "$_unloaded" -ne 2 ] || [ "$_cycle" -ne 1 ]; then
      ok=0; why libretro-demo-null-lifecycle "null-judges=$_null_outputs unloaded-runs=$_unloaded cycle=$_cycle"
    else
      null_demo_token='# -- libretro-demo-null-lifecycle launches=2 one-init=1 output-judges=2 unloaded-video=0'
    fi
  fi
fi
result runner-process.libretro.lamp-tone-no-content
[ -z "$null_demo_token" ] || printf '%s\n' "$null_demo_token" >> "$tmp/results"

# The source-included adapter measures the actual null sessions' total file calls and independent frontend directory
# queries. Its existing comparator controls remain in the adjacent judge case.
: > "$tmp/why"
ok=1
null_access_token=
if [ -z "$refusals_probe" ]; then
  ok=0; why libretro-demo-null-access 'the source-included refusal probe argument is missing'
elif ! refusals_prepare; then
  ok=0; why libretro-demo-null-access 'the null lifecycle scratch trees could not be prepared'
else
  run_one "$tmp" libretro-demo-null-access "$refusals_probe" "$refusal_sys" "$refusal_scratch" --demo-null-lifecycle
  _na="$tmp/runs/libretro-demo-null-access.out"
  if [ "$hung" -eq 1 ] || [ "$wdbad" -ne 0 ]; then
    ok=0; why libretro-demo-null-access 'the source-included null lifecycle did not complete under the watchdog'
  elif [ "$rc" -ne 0 ]; then
    ok=0; why libretro-demo-null-access "exit $rc: $(sed -n 's/^-- FAIL //p' "$_na" | head -n 1)"
  else
    null_access_token=$(grep -x -E -- '^-- libretro-demo-no-files result=pass launches=2 runs-per-launch=11 file-calls=0 system-directory-queries=0 content-path-logs=0 firmware-logs=0 callbacks=[1-9][0-9]*,[1-9][0-9]*$' "$_na" | head -n 1)
    [ -n "$null_access_token" ] || { ok=0; why libretro-demo-null-access 'the source-included adapter did not report two bounded, zero-access null sessions'; }
  fi
fi
result runner-process.libretro.lamp-tone-no-files
[ -z "$null_access_token" ] || printf '# %s\n' "$null_access_token" >> "$tmp/results"

# The ordinary project IVSC path unloads and reloads after one init. Both runs use the same output judge and retain the
# established visible zero-GROM substitution.
: > "$tmp/why"
ok=1
content_reload_token=
if [ -z "$frame_probe" ] || [ -z "$module" ]; then
  ok=0; why libretro-demo-content-reload 'the dynamic probe or module argument is missing'
elif [ ! -f "$images/lamp-tone.ivsc" ]; then
  ok=0; why libretro-demo-content-reload "no $images/lamp-tone.ivsc: the ordinary lifecycle probe has no content"
elif ! modes_prepare; then
  ok=0; why libretro-demo-content-reload 'the ordinary lifecycle system directory could not be prepared'
else
  run_one "$tmp" libretro-demo-content-reload "$frame_probe" "$module" "$modes_sys" "$images/lamp-tone.ivsc" --mode demo-ordinary
  _cr="$tmp/runs/libretro-demo-content-reload.out"
  if [ "$hung" -eq 1 ] || [ "$wdbad" -ne 0 ]; then
    ok=0; why libretro-demo-content-reload 'the direct ordinary unload/reload did not complete under the watchdog'
  elif [ "$rc" -ne 0 ]; then
    ok=0; why libretro-demo-content-reload "exit $rc: $(sed -n 's/^-- FAIL //p' "$_cr" | head -n 1)"
  else
    _ordinary_outputs=$(grep -c -E -- '^-- libretro-demo-output result=pass source=ordinary callbacks=11 runs=11 null=0 key1-samples=[1-9][0-9]* pressed=00D02020 directory-queries=[1-9][0-9]* content-path-logs=[0-9]+ firmware-logs=[0-9]+ idle=001040E0,001040E0,00000000 held=00D02020,001040E0,00000000$' "$_cr" || true)
    _unloaded=$(grep -c -F -- '-- libretro-demo-unloaded result=pass video-callbacks=0' "$_cr" || true)
    _cycle=$(grep -c -F -- '-- libretro-demo-content-reload result=pass sessions=2 one-init=1' "$_cr" || true)
    _grom=$(grep -c -F -- 'grom.bin' "$_cr" || true)
    if [ "$_ordinary_outputs" -ne 2 ] || [ "$_unloaded" -ne 1 ] || [ "$_cycle" -ne 1 ] || [ "$_grom" -lt 2 ]; then
      ok=0; why libretro-demo-content-reload "output-judges=$_ordinary_outputs unloaded-runs=$_unloaded cycle=$_cycle grom-logs=$_grom"
    else
      content_reload_token='# -- libretro-demo-content-reload sessions=2 one-init=1 output-judges=2 unloaded-video=0'
    fi
  fi
fi
result runner-process.libretro.lamp-tone-content-reload
[ -z "$content_reload_token" ] || printf '%s\n' "$content_reload_token" >> "$tmp/results"

# Plan 94-03 (GRD-02): the ordinary run above is the live proof that the press reached the core on the first expected
# call. Its exact line carries pressed=00D02020 (the call-8 lamp pixel equals the held word), so this id pins that
# witness on the same spawn rather than a second process.
result runner-process.host.press-to-frame

# pos_num <value>: 0 when the value is a finite, STRICTLY POSITIVE decimal. fps and sample rate have no second reader
# in this tree, so the case can only require that the number the module filled is a usable one - a nan, an inf, a
# zero or a negative would all be refused here, and docs/libretro.md's unmeasured list names the gap.
pos_num() {
  awk -v v="$1" 'BEGIN { if (v ~ /^[0-9]+(\.[0-9]+)?$/ && v + 0 > 0) exit 0; exit 1 }'
}

# runner-process.libretro.av-info (plan 32-01, FE-02, T-32-04): the geometry the MODULE answers, against the RUNNER's
# own observation of the same profile. `video.geometry` in demo-lamp-tone-pass.report is a real report key printed by
# runner/report.c, so this is two programs agreeing and not a pin compared to itself; a new ids row would have been a
# second copy of a number.
# The swapped-line limb drives the SAME comparison the accept limb ran - the report path is an ARGUMENT - so it costs no
# second spawn and a stand-in is never a re-statement of the comparison it falsifies. The moved figure is derived from
# the real report's own geometry, never typed.
_av_base=
# check_av_aspect <token> <probe-output> <report>: the geometry/aspect limb. Requires the probe's `base` to equal the
# runner report's own `video.geometry` AND BOTH to be 159x192, `video.row_lines` to be 1, and the probe's 6-decimal aspect
# to be the committed `1.333333` policy literal (4/3 from the NTSC 4:3 raster at one line per published row), refusing
# the width/height division `0.828125` (159/192) by name. <token> is the case's own finding token, so the accept case and the judge share
# this one function while each keeps its declared token.
check_av_aspect() {
  _caa_token=$1
  _caa_out=$2
  _caa_report=$3
  _caa_base=$(sed -n 's/^-- libretro-av base=\([0-9][0-9]*x[0-9][0-9]*\) .*$/\1/p' "$_caa_out" | head -n 1)
  _caa_aspect=$(sed -n 's/^-- libretro-av .* aspect=\([^ ]*\) .*$/\1/p' "$_caa_out" | head -n 1)
  _caa_expect=$(awk '$1 == "video.geometry" { print $2; exit }' "$_caa_report")
  _caa_rows=$(awk '$1 == "video.row_lines" { print $2; exit }' "$_caa_report")
  if [ -z "$_caa_base" ]; then
    why "$_caa_token" "the probe printed no -- libretro-av base line in $_caa_out"
    return 1
  fi
  if [ -z "$_caa_expect" ]; then
    why "$_caa_token" "no video.geometry row in $_caa_report"
    return 1
  fi
  if [ "$_caa_base" != "$_caa_expect" ]; then
    why "$_caa_token" "base=$_caa_base runner=$_caa_expect"
    return 1
  fi
  if [ "$_caa_base" != "159x192" ]; then
    why "$_caa_token" "geometry=$_caa_base is not the 159x192 precondition"
    return 1
  fi
  if [ "$_caa_rows" != "1" ]; then
    why "$_caa_token" "video.row_lines=${_caa_rows:-none} is not the 1-line precondition"
    return 1
  fi
  if [ "$_caa_aspect" != "1.333333" ]; then
    if [ "$_caa_aspect" = "0.828125" ]; then
      why "$_caa_token" "aspect=$_caa_aspect is the refused width/height division"
    else
      why "$_caa_token" "aspect=${_caa_aspect:-none} is not the committed 1.333333 policy"
    fi
    return 1
  fi
  return 0
}
: > "$tmp/why"
ok=1
av_token=
if [ -z "$frame_probe" ]; then
  ok=0; why libretro-av 'the thirteenth argument (ivs_libretro_probe) is missing: the av case cannot be run'
elif [ -z "$module" ]; then
  ok=0; why libretro-av 'the eleventh argument (ivs_retro_libretro) is missing: there is no module to ask'
elif [ ! -f "$images/lamp-tone.ivsc" ]; then
  ok=0; why libretro-av "no $images/lamp-tone.ivsc: the av case has no content"
elif [ -z "$rep_dir" ]; then
  ok=0; why libretro-av 'IVS_TEST_OUT_DIR is not set, so the runner report the geometry is compared to does not exist'
elif [ ! -f "$rep_dir/demo-lamp-tone-pass.report" ]; then
  ok=0; why libretro-av "no $rep_dir/demo-lamp-tone-pass.report: there is no runner observation to compare against"
elif ! modes_prepare; then
  ok=0; why libretro-av 'the scratch system directory could not be prepared'
else
  _avrep="$rep_dir/demo-lamp-tone-pass.report"
  run_one "$tmp" libretro-av "$frame_probe" "$module" "$modes_sys" "$images/lamp-tone.ivsc" --mode av
  _avf="$tmp/runs/libretro-av.out"
  if [ "$hung" -eq 1 ] || [ "$rc" -ne 0 ]; then
    ok=0
    why libretro-av "exit $rc, hung $hung: $(sed -n 's/^-- FAIL //p' "$_avf" | head -n 1)"
  else
    _av_base=$(sed -n 's/^-- libretro-av base=\([0-9][0-9]*x[0-9][0-9]*\) max=[^ ]* aspect=[^ ]* fps=.*$/\1/p' "$_avf" | head -n 1)
    _av_fps=$(sed -n 's/^-- libretro-av .* fps=\([^ ]*\) rate=[^ ]*$/\1/p' "$_avf" | head -n 1)
    _av_rate=$(sed -n 's/^-- libretro-av .* rate=\([^ ]*\)$/\1/p' "$_avf" | head -n 1)
    _av_aspect=$(sed -n 's/^-- libretro-av .* aspect=\([^ ]*\) .*$/\1/p' "$_avf" | head -n 1)
    if [ -z "$_av_base" ]; then
      ok=0; why libretro-av 'the probe printed no -- libretro-av line, so nothing was measured'
    elif ! check_av_aspect libretro-av "$_avf" "$_avrep"; then
      ok=0
    elif ! pos_num "$_av_fps"; then
      ok=0; why libretro-av "fps='$_av_fps' is not a finite, strictly positive number (docs/libretro.md names it unmeasured)"
    elif ! pos_num "$_av_rate"; then
      ok=0; why libretro-av "rate='$_av_rate' is not a finite, strictly positive number (docs/libretro.md names it unmeasured)"
    fi
    # Limb: a scratch report whose geometry moved by one. The comparison must REFUSE it, for exactly its own token.
    _av_geo=$(awk '$1 == "video.geometry" { print $2; exit }' "$_avrep")
    _av_w=${_av_geo%x*}
    _av_h=${_av_geo#*x}
    if [ -z "$_av_geo" ] || [ -z "$_av_w" ] || [ -z "$_av_h" ]; then
      ok=0; why libretro-av "the report's video.geometry ('$_av_geo') is not a <w>x<h> figure, so the limb would move nothing"
    else
      sed "s/^video[.]geometry .*/video.geometry $((_av_w + 1))x${_av_h}/" "$_avrep" > "$tmp/av-moved.report"
      if cmp -s "$_avrep" "$tmp/av-moved.report"; then
        ok=0; why libretro-av 'the moved report is byte-identical to the real one, so the limb would compare nothing'
      else
        : > "$tmp/av-limb.why"
        whytarget="$tmp/av-limb.why"
        if check_av_aspect libretro-av "$_avf" "$tmp/av-moved.report"; then
          ok=0; why libretro-av 'the report whose video.geometry moved by one was ACCEPTED, so equal=1 would prove nothing'
        else
          _avt=$(sed -n 's/^\([a-z0-9-]*\):.*/\1/p' "$tmp/av-limb.why" | sort -u)
          if [ "$_avt" = libretro-av ]; then
            _av_negative=1
          else
            ok=0
            why libretro-av "the moved report was refused for the wrong reason: $(cat "$tmp/av-limb.why")"
          fi
        fi
        whytarget=
      fi
    fi
    # Limb: the probe line rewritten to the width/height division 159/192 must be REFUSED by the same check_av_aspect.
    sed 's/aspect=[^ ]*/aspect=0.828125/' "$_avf" > "$tmp/av-old.out"
    if cmp -s "$_avf" "$tmp/av-old.out"; then
      ok=0; why libretro-av 'the rewritten probe line is byte-identical to the real one, so the aspect limb would compare nothing'
    else
      : > "$tmp/av-old-limb.why"
      whytarget="$tmp/av-old-limb.why"
      if check_av_aspect libretro-av "$tmp/av-old.out" "$_avrep"; then
        ok=0; why libretro-av 'the probe line carrying the 0.828125 width/height aspect was ACCEPTED, so aspect-old-refused=1 would prove nothing'
      else
        _avot=$(sed -n 's/^\([a-z0-9-]*\):.*/\1/p' "$tmp/av-old-limb.why" | sort -u)
        if [ "$_avot" = libretro-av ]; then
          _av_old_refused=1
        else
          ok=0
          why libretro-av "the old-aspect line was refused for the wrong reason: $(cat "$tmp/av-old-limb.why")"
        fi
      fi
      whytarget=
    fi
    if [ -n "$_av_base" ] && [ -n "${_av_negative:-}" ] && [ "${_av_old_refused:-}" = 1 ]; then
      av_token="# -- libretro-av base=$_av_base runner=$_av_geo equal=1 fps=$_av_fps rate=$_av_rate aspect=$_av_aspect aspect-expected=1.333333 aspect-equal=1 aspect-old-refused=1 negative=1"
    fi
  fi
fi
[ "$ok" -eq 1 ] || av_token=
result runner-process.libretro.av-info
[ -z "$av_token" ] || printf '%s\n' "$av_token" >> "$tmp/results"

# runner-process.judge.libretro-av-aspect (Phase 65, DESC-04, T-65-07): the aspect limb's must-fail control. A scratch
# copy of the ACCEPT case's own probe line with `aspect=1.333333` rewritten to the width/height division `0.828125` must be
# refused by the SAME check_av_aspect the accept case ran, through the judge's own token, and the limb refuses itself
# by name when the rewrite changes nothing. No stub module is built and no second spawn is spent.
: > "$tmp/why"
ok=1
av_judge_token=
if [ -z "$frame_probe" ]; then
  ok=0; why libretro-av-aspect 'the thirteenth argument (ivs_libretro_probe) is missing: the aspect judge cannot be run'
elif [ -z "$_avrep" ] || [ ! -f "$_avrep" ]; then
  ok=0; why libretro-av-aspect 'no runner report remains for the aspect judge to compare against'
elif [ -z "$_avf" ] || [ ! -f "$_avf" ]; then
  ok=0; why libretro-av-aspect 'the accept case printed no probe output, so there is no aspect line to rewrite'
else
  sed 's/aspect=[^ ]*/aspect=0.828125/' "$_avf" > "$tmp/av-old.out"
  if cmp -s "$_avf" "$tmp/av-old.out"; then
    ok=0; why libretro-av-aspect 'the rewritten probe line is byte-identical to the real one, so the limb would compare nothing'
  else
    : > "$tmp/why"
    self_control_run libretro-av-aspect libretro-av-aspect check_av_aspect libretro-av-aspect "$tmp/av-old.out" "$_avrep"
    if [ "$_sc" = ok ]; then
      av_judge_token="# -- libretro-av-judge limbs=1 old-refused=1"
    else
      ok=0
    fi
  fi
fi
[ "$ok" -eq 1 ] || av_judge_token=
result runner-process.judge.libretro-av-aspect
[ -z "$av_judge_token" ] || printf '%s\n' "$av_judge_token" >> "$tmp/results"

# check_analog <probe-output> <m>: parses the probe's `-- libretro-analog` line and holds every field to the
# pin-derived analog-row count. <m> is the number of `mapped` analog rows in data/expected/libretro-input.ids,
# read by the case, never typed. Returns 0 when the lane is green and otherwise records exactly one
# `libretro-analog` finding (the four lanes and the accept/refuse pair share that one token; the detail names
# the failing field). The disc must move with no setter call, under JOYPAD and under ANALOG, and not under
# NONE (D-122). Used by the analog accept case, its three-limb judge, and the input-drive analog lane.
check_analog() {
  _ca_line=$(sed -n 's/^-- libretro-analog \(.*\)$/\1/p' "$1" | head -n 1)
  if [ -z "$_ca_line" ]; then
    why libretro-analog 'the probe printed no -- libretro-analog line'
    return 1
  fi
  _ca_accept=; _ca_refuse=; _ca_analog=; _ca_nonzero=; _ca_unset=; _ca_joypad=; _ca_none=
  for _ca_f in $_ca_line; do
    case $_ca_f in
      accept=*) _ca_accept=${_ca_f#accept=} ;;
      refuse=*) _ca_refuse=${_ca_f#refuse=} ;;
      analog=*) _ca_analog=${_ca_f#analog=} ;;
      nonzero=*) _ca_nonzero=${_ca_f#nonzero=} ;;
      unset_moved=*) _ca_unset=${_ca_f#unset_moved=} ;;
      joypad_moved=*) _ca_joypad=${_ca_f#joypad_moved=} ;;
      none_zero=*) _ca_none=${_ca_f#none_zero=} ;;
    esac
  done
  if [ "$_ca_accept" != "1" ]; then
    why libretro-analog "accept=$_ca_accept, so the module did not accept ANALOG"
  elif [ "$_ca_refuse" != "1" ]; then
    why libretro-analog "refuse=$_ca_refuse, so the out-of-set id was not refused by name"
  elif [ "$_ca_analog" != "$2" ]; then
    why libretro-analog "analog=$_ca_analog but the input pin names $2 mapped analog rows"
  elif [ "$_ca_nonzero" != "$2" ]; then
    why libretro-analog "nonzero=$_ca_nonzero of $2 analog rows moved under ANALOG"
  elif [ "$_ca_unset" != "$2" ]; then
    why libretro-analog "unset_moved=$_ca_unset of $2 analog rows moved with no setter call"
  elif [ "$_ca_joypad" != "$2" ]; then
    why libretro-analog "joypad_moved=$_ca_joypad of $2 analog rows moved under JOYPAD"
  elif [ "$_ca_none" != "$2" ]; then
    why libretro-analog "none_zero=$_ca_none of $2 analog rows stayed zero under NONE"
  else
    return 0
  fi
  return 1
}

# runner-process.libretro.input-drive (plan 32-01, FE-02, T-32-04): all 31 rows driven THROUGH the module, comparing
# obs.input.words and nothing else. The probe's own control row proves the comparison can be zero (the rest of the
# 79-byte INPUT section and every other section move on every frame, so a whole-section comparison never could be), and
# the case's second limb proves a row that presses an id no row uses does NOT move - so `moved=31` is a measurement and
# not a token that can only print its own maximum. `rows` must equal BOTH the table's data-row count and
# input-bits.ids's own count, two readers of two committed files.
: > "$tmp/why"
ok=1
input_drive_token=
input_drive_analog_token=
_id_negative=0
if [ -z "$frame_probe" ]; then
  ok=0; why libretro-input-drive 'the thirteenth argument (ivs_libretro_probe) is missing: the input case cannot be run'
elif [ -z "$module" ]; then
  ok=0; why libretro-input-drive 'the eleventh argument (ivs_retro_libretro) is missing: there is no module to drive'
elif [ ! -f "$images/lamp-tone.ivsc" ]; then
  ok=0; why libretro-input-drive "no $images/lamp-tone.ivsc: the input case has no content"
elif [ ! -f "$input_table" ] || [ ! -f "$input_bits" ] || [ ! -f "$ivsn_literals" ]; then
  ok=0; why libretro-input-drive 'the input table, the bit inventory or the ivsn literals is missing'
elif ! modes_prepare; then
  ok=0; why libretro-input-drive 'the scratch system directory could not be prepared'
else
  _it_rows=$(awk '!/^#/ && NF' "$input_table" | grep -c .)
  _it_bits=$(awk '!/^#/ && NF' "$input_bits" | grep -c .)
  _it_total=$(awk '$1 == "total-bytes" { print $2; exit }' "$ivsn_literals")
  run_one "$tmp" libretro-input-drive "$frame_probe" "$module" "$modes_sys" "$images/lamp-tone.ivsc" \
    --mode input --options-answer ivs_dpad_first=disabled --input-table "$input_table" --ivsn-literals "$ivsn_literals"
  _idf="$tmp/runs/libretro-input-drive.out"
  if [ "$hung" -eq 1 ] || [ "$rc" -ne 0 ]; then
    ok=0
    why libretro-input-drive "exit $rc, hung $hung: $(sed -n 's/^-- FAIL //p' "$_idf" | head -n 1)"
  else
    _id_rows=$(sed -n 's/^-- libretro-input-drive rows=\([0-9][0-9]*\) moved=[0-9][0-9]* bytes=[0-9][0-9]* control=[0-9][0-9]*$/\1/p' "$_idf" | head -n 1)
    _id_moved=$(sed -n 's/^-- libretro-input-drive rows=[0-9][0-9]* moved=\([0-9][0-9]*\) bytes=[0-9][0-9]* control=[0-9][0-9]*$/\1/p' "$_idf" | head -n 1)
    _id_bytes=$(sed -n 's/^-- libretro-input-drive rows=[0-9][0-9]* moved=[0-9][0-9]* bytes=\([0-9][0-9]*\) control=[0-9][0-9]*$/\1/p' "$_idf" | head -n 1)
    _id_ctl=$(sed -n 's/^-- libretro-input-drive rows=[0-9][0-9]* moved=[0-9][0-9]* bytes=[0-9][0-9]* control=\([0-9][0-9]*\)$/\1/p' "$_idf" | head -n 1)
    if [ -z "$_id_rows" ]; then
      ok=0; why libretro-input-drive 'the probe printed no -- libretro-input-drive line, so nothing was pressed'
    elif [ "$_id_rows" -ne "$_it_rows" ] || [ "$_id_rows" -ne "$_it_bits" ]; then
      ok=0
      why libretro-input-drive "the probe drove $_id_rows rows, the table names $_it_rows and input-bits.ids names $_it_bits"
    elif [ "$_id_moved" -ne "$_id_rows" ]; then
      ok=0
      why libretro-input-drive "only $_id_moved of $_id_rows rows reached obs.input.words: $(sed -n 's/^-- FAIL libretro-input-drive: //p' "$_idf" | head -n 1)"
    elif [ -z "$_it_total" ] || [ "$_id_bytes" -ne "$_it_total" ]; then
      ok=0
      why libretro-input-drive "the snapshot is $_id_bytes bytes and ivsn-literals.ids states total-bytes $_it_total"
    elif [ "$_id_ctl" != "0" ]; then
      ok=0; why libretro-input-drive "the control row moved (control=$_id_ctl), so the comparison is not a measurement"
    else
      _id_negative=1
    fi
  fi
  # Limb: the FIRST data row's button moved to the one joypad id NO row presses. That id is DERIVED - the sixteen names
  # come from the header's own defines and the fifteen used ones from the table - never typed, and the probe must refuse
  # the table with exactly `libretro-input-drive: row=<n> moved=0`.
  sed -n 's/^#define IVS_RETRO_DEVICE_ID_JOYPAD_\([A-Z0-9_]*\) .*/\1/p' "$root/host/libretro/ivs_libretro.h" \
    | sort > "$tmp/joypad-all.names"
  awk '!/^#/ && NF && $2 ~ /^joypad:/ { n = split($2, f, ":"); print f[3] }' "$input_table" \
    | sort -u > "$tmp/joypad-used.names"
  comm -23 "$tmp/joypad-all.names" "$tmp/joypad-used.names" > "$tmp/joypad-unused.names"
  _id_unused=$(head -n 1 "$tmp/joypad-unused.names")
  _id_nunused=$(grep -c . "$tmp/joypad-unused.names")
  _id_port=$(awk '!/^#/ && NF && $2 ~ /^joypad:/ { n = split($2, f, ":"); print f[2]; exit }' "$input_table")
  if [ "$_id_nunused" -ne 1 ] || [ -z "$_id_unused" ] || [ -z "$_id_port" ]; then
    ok=0
    why libretro-input-drive "the table leaves $_id_nunused joypad ids unpressed, so the limb cannot name the one id no row uses"
  else
    awk -v bad="joypad:$_id_port:$_id_unused" '!NF || /^#/ { print; next } !done { $2 = bad; done = 1 } { print }' \
      "$input_table" > "$tmp/input-down-table.ids"
    if cmp -s "$input_table" "$tmp/input-down-table.ids"; then
      ok=0; why libretro-input-drive 'the moved row is byte-identical to the committed one, so the limb would change nothing'
    else
      run_one "$tmp" libretro-input-drive-down "$frame_probe" "$module" "$modes_sys" "$images/lamp-tone.ivsc" \
        --mode input --options-answer ivs_dpad_first=disabled --input-table "$tmp/input-down-table.ids" --ivsn-literals "$ivsn_literals"
      _idl="$tmp/runs/libretro-input-drive-down.out"
      if [ "$hung" -eq 1 ]; then
        ok=0; why libretro-input-drive 'the moved-row limb did not return'
      elif [ "$rc" -eq 0 ]; then
        ok=0; why libretro-input-drive 'the probe accepted a table whose first row presses an id every row leaves alone'
      else
        _idt=$(grep -c -x -E -- '-- FAIL libretro-input-drive: row=[0-9]+ moved=0' "$_idl")
        _idother=$(grep -c -- '^-- FAIL ' "$_idl")
        if [ "$_idt" -ne 1 ] || [ "$_idother" -ne 1 ]; then
          ok=0
          why libretro-input-drive "the moved-row limb was refused for the wrong reason: $(sed -n 's/^-- FAIL //p' "$_idl" | head -n 1)"
        else
          _id_negative=2
        fi
      fi
    fi
  fi
  # The ANALOG LANE (plan 65-02, DESC-02): the same input table's disc rows, driven through --mode analog, so
  # the case carries both the unchanged 31-row joypad-plus-analog drive and the device accept/refuse contract
  # with every disc row moved unset, under JOYPAD and under ANALOG, and zero under NONE. Its token is additive; a failing lane prints
  # neither token because both are gated on `ok`.
  if [ "$ok" -eq 1 ]; then
    _id_m=$(awk '!/^#/ && NF && $3 == "mapped" && $2 ~ /^analog:/' "$input_table" | grep -c .)
    run_one "$tmp" libretro-input-drive-analog "$frame_probe" "$module" "$modes_sys" "$images/lamp-tone.ivsc" \
      --mode analog --analog-standin pass --input-table "$input_table" --ivsn-literals "$ivsn_literals"
    _idal="$tmp/runs/libretro-input-drive-analog.out"
    if [ "$hung" -eq 1 ]; then
      ok=0; why libretro-input-drive-analog 'the analog lane did not return'
    elif [ "$rc" -ne 0 ]; then
      ok=0; why libretro-input-drive-analog "exit $rc: $(sed -n 's/^-- FAIL //p' "$_idal" | head -n 1)"
    elif check_analog "$_idal" "$_id_m"; then
      input_drive_analog_token="# -- libretro-input-drive-analog analog=$_id_m nonzero=$_id_m unset_moved=$_id_m joypad_moved=$_id_m none_zero=$_id_m"
    else
      ok=0
    fi
  fi
  if [ -n "${_id_rows:-}" ]; then
    input_drive_token="# -- libretro-input-drive rows=$_id_rows moved=$_id_moved bytes=$_id_bytes negative=$_id_negative"
  fi
fi
# A FAILING case must not print a passing token (Phase 32 review WR-03). The old guard kept the token whenever the
# moved-row limb had fired, so a `not ok` case could still carry `# -- libretro-input-drive rows=31 moved=31 ...`,
# and `ok=0` is reachable with the limb intact (the control row, or a rows/bytes count mismatch) - the one shape in
# this phase that let a green token outlive a red result. The limb's own finding still reaches $tmp/why, and
# rows=/moved=/bytes= are printed from the counters, so nothing is lost by requiring `ok`.
[ "$ok" -eq 1 ] || { input_drive_token=; input_drive_analog_token=; }
result runner-process.libretro.input-drive
[ -z "$input_drive_token" ] || printf '%s\n' "$input_drive_token" >> "$tmp/results"
[ -z "$input_drive_analog_token" ] || printf '%s\n' "$input_drive_analog_token" >> "$tmp/results"

# runner-process.libretro.analog (plan 65-02, DESC-02; behaviour superseded by D-122): the device contract and the
# disc lane. The probe first drives every `mapped` analog row with no setter call, then sets port 0 to ANALOG,
# provokes the named refusal with an out-of-set id (9999) and reads the frontend's own log for the refused number
# and the accepted set, and drives the rows under ANALOG, JOYPAD and NONE: all move the controller word unset,
# under ANALOG and under JOYPAD, and none under NONE. `<m>` is the pin's mapped-analog-row count, read here and
# never typed. check_analog holds all seven fields to it.
: > "$tmp/why"
ok=1
analog_token=
if [ -z "$frame_probe" ]; then
  ok=0; why libretro-analog 'the thirteenth argument (ivs_libretro_probe) is missing: the analog case cannot be run'
elif [ -z "$module" ]; then
  ok=0; why libretro-analog 'the eleventh argument (ivs_retro_libretro) is missing: there is no module to drive'
elif [ ! -f "$images/lamp-tone.ivsc" ]; then
  ok=0; why libretro-analog "no $images/lamp-tone.ivsc: the analog case has no content"
elif [ ! -f "$input_table" ] || [ ! -f "$ivsn_literals" ]; then
  ok=0; why libretro-analog 'the input table or the ivsn literals is missing'
elif ! modes_prepare; then
  ok=0; why libretro-analog 'the scratch system directory could not be prepared'
else
  _a_m=$(awk '!/^#/ && NF && $3 == "mapped" && $2 ~ /^analog:/' "$input_table" | grep -c .)
  if [ "$_a_m" -eq 0 ]; then
    ok=0; why libretro-analog 'the input pin names no mapped analog row, so the lane would compare nothing'
  else
    run_one "$tmp" libretro-analog "$frame_probe" "$module" "$modes_sys" "$images/lamp-tone.ivsc" \
      --mode analog --analog-standin pass --input-table "$input_table" --ivsn-literals "$ivsn_literals"
    _af="$tmp/runs/libretro-analog.out"
    if [ "$hung" -eq 1 ]; then
      ok=0; why libretro-analog 'the analog case did not return'
    elif [ "$rc" -ne 0 ]; then
      ok=0; why libretro-analog "exit $rc: $(sed -n 's/^-- FAIL //p' "$_af" | head -n 1)"
    elif check_analog "$_af" "$_a_m"; then
      analog_token="# -- libretro-analog accept=1 refuse=1 analog=$_a_m nonzero=$_a_m unset_moved=$_a_m joypad_moved=$_a_m none_zero=$_a_m"
    else
      ok=0
    fi
  fi
fi
result runner-process.libretro.analog
[ -z "$analog_token" ] || printf '%s\n' "$analog_token" >> "$tmp/results"

# runner-process.judge.libretro-analog (plan 65-02, DESC-02; D-122): the analog lane's three-limb must-fail
# control, all driven through the SAME check_analog the accept case ran. The `never` stand-in answers 0 and must
# drop the nonzero lane; the `always` stand-in reports every NONE-lane row moved (only after the earlier lanes
# proved the module issued analog queries) and must drop none_zero; the `joypad-dead` stand-in answers 0 in the
# unset and JOYPAD lanes and must drop joypad_moved. Each limb declares exactly the single `libretro-analog`
# token, and each is also held to its INTENDED lane before it is judged, so a missing line or a crash cannot
# masquerade as the expected failure. One result line; the three limbs are one mechanism.
: > "$tmp/why"
ok=1
analog_judge_token=
if [ -z "$frame_probe" ] || [ -z "$module" ] || [ ! -f "$images/lamp-tone.ivsc" ] || [ ! -f "$input_table" ] ||
  [ ! -f "$ivsn_literals" ]; then
  ok=0; why libretro-analog 'the probe, module, content, input table or ivsn literals is missing, so no limb can run'
elif ! modes_prepare; then
  ok=0; why libretro-analog 'the scratch system directory could not be prepared'
else
  _aj_m=$(awk '!/^#/ && NF && $3 == "mapped" && $2 ~ /^analog:/' "$input_table" | grep -c .)
  _aj_never=0
  _aj_always=0
  _aj_dead=0
  : > "$tmp/analog-judge.limb.why"
  # Limb 1 - never: it answers 0, so `nonzero` must fall below the row count.
  run_one "$tmp" libretro-analog-never "$frame_probe" "$module" "$modes_sys" "$images/lamp-tone.ivsc" \
    --mode analog --analog-standin never --input-table "$input_table" --ivsn-literals "$ivsn_literals"
  _ajn="$tmp/runs/libretro-analog-never.out"
  _ajn_nz=$(sed -n 's/^-- libretro-analog .*nonzero=\([0-9][0-9]*\).*$/\1/p' "$_ajn" | head -n 1)
  if [ "$hung" -eq 1 ]; then
    ok=0; why libretro-analog 'the never stand-in did not return'
  elif [ -z "$_ajn_nz" ] || [ "$_ajn_nz" -ge "$_aj_m" ]; then
    ok=0; why libretro-analog "the never stand-in did not drop the nonzero lane (nonzero=${_ajn_nz:-none} of $_aj_m)"
  else
    : > "$tmp/why"
    self_control_run libretro-analog libretro-analog check_analog "$_ajn" "$_aj_m"
    if [ "$_sc" = ok ]; then _aj_never=1; else ok=0; cat "$tmp/why" >> "$tmp/analog-judge.limb.why"; fi
  fi
  # Limb 2 - always: it reports the NONE lane moved, so none_zero must fall below the row count.
  run_one "$tmp" libretro-analog-always "$frame_probe" "$module" "$modes_sys" "$images/lamp-tone.ivsc" \
    --mode analog --analog-standin always --input-table "$input_table" --ivsn-literals "$ivsn_literals"
  _aja="$tmp/runs/libretro-analog-always.out"
  _aja_nz=$(sed -n 's/^-- libretro-analog .*none_zero=\([0-9][0-9]*\).*$/\1/p' "$_aja" | head -n 1)
  if [ "$hung" -eq 1 ]; then
    ok=0; why libretro-analog 'the always stand-in did not return'
  elif [ -z "$_aja_nz" ] || [ "$_aja_nz" -ge "$_aj_m" ]; then
    ok=0; why libretro-analog "the always stand-in did not drop the NONE lane (none_zero=${_aja_nz:-none} of $_aj_m)"
  else
    : > "$tmp/why"
    self_control_run libretro-analog libretro-analog check_analog "$_aja" "$_aj_m"
    if [ "$_sc" = ok ]; then _aj_always=1; else ok=0; cat "$tmp/why" >> "$tmp/analog-judge.limb.why"; fi
  fi
  # Limb 3 - joypad-dead: the stick is dead unset and under JOYPAD, so joypad_moved must fall below the row count.
  run_one "$tmp" libretro-analog-joypad-dead "$frame_probe" "$module" "$modes_sys" "$images/lamp-tone.ivsc" \
    --mode analog --analog-standin joypad-dead --input-table "$input_table" --ivsn-literals "$ivsn_literals"
  _ajd="$tmp/runs/libretro-analog-joypad-dead.out"
  _ajd_jm=$(sed -n 's/^-- libretro-analog .*joypad_moved=\([0-9][0-9]*\).*$/\1/p' "$_ajd" | head -n 1)
  if [ "$hung" -eq 1 ]; then
    ok=0; why libretro-analog 'the joypad-dead stand-in did not return'
  elif [ -z "$_ajd_jm" ] || [ "$_ajd_jm" -ge "$_aj_m" ]; then
    ok=0; why libretro-analog "the joypad-dead stand-in did not drop the JOYPAD lane (joypad_moved=${_ajd_jm:-none} of $_aj_m)"
  else
    : > "$tmp/why"
    self_control_run libretro-analog libretro-analog check_analog "$_ajd" "$_aj_m"
    if [ "$_sc" = ok ]; then _aj_dead=1; else ok=0; cat "$tmp/why" >> "$tmp/analog-judge.limb.why"; fi
  fi
  : > "$tmp/why"
  cat "$tmp/analog-judge.limb.why" > "$tmp/why"
  if [ "$ok" -eq 1 ]; then
    analog_judge_token="# -- libretro-analog-judge limbs=3 never=$_aj_never always=$_aj_always joypad-dead=$_aj_dead"
  fi
fi
result runner-process.judge.libretro-analog
[ -z "$analog_judge_token" ] || printf '%s\n' "$analog_judge_token" >> "$tmp/results"

# check_ports <probe-output> <m>: holds the probe's `-- libretro-ports` line to <m>, the pin's mapped-row count,
# read by the case. Records one `libretro-ports` finding naming the field. Used by the accept case and its judge.
check_ports() {
  _cp_line=$(sed -n 's/^-- libretro-ports \(.*\)$/\1/p' "$1" | head -n 1)
  if [ -z "$_cp_line" ]; then
    why libretro-ports 'the probe printed no -- libretro-ports line'
    return 1
  fi
  _cp_want="rows=$2 port0=$2 port1=$2 cross=0 upper=0 none=0"
  if [ "$_cp_line" != "$_cp_want" ]; then
    why libretro-ports "the probe reports '$_cp_line' and '$_cp_want' is required"
    return 1
  fi
  return 0
}

# runner-process.libretro.ports (D-122): port 1 drives controller word 1 and port 0 word 0. The probe presses
# every mapped row on port 1, then on port 0, then on port 1 set to NONE, and compares the four controller words.
# `port0` and `port1` count presses that moved their own word, `cross` the other of words 0 and 1, `upper` words
# 2 or 3, `none` presses that moved word 1 under NONE.
: > "$tmp/why"
ok=1
ports_token=
if [ -z "$frame_probe" ] || [ -z "$module" ] || [ ! -f "$images/lamp-tone.ivsc" ] || [ ! -f "$input_table" ] ||
  [ ! -f "$ivsn_literals" ]; then
  ok=0; why libretro-ports 'the probe, module, content, input table or ivsn literals is missing, so the case cannot run'
elif ! modes_prepare; then
  ok=0; why libretro-ports 'the scratch system directory could not be prepared'
else
  _po_m=$(awk '!/^#/ && NF && $3 == "mapped"' "$input_table" | grep -c .)
  if [ "$_po_m" -eq 0 ]; then
    ok=0; why libretro-ports 'the input pin names no mapped row, so the case would compare nothing'
  else
    run_one "$tmp" libretro-ports "$frame_probe" "$module" "$modes_sys" "$images/lamp-tone.ivsc" \
      --mode ports --ports-standin pass --options-answer ivs_dpad_first=disabled --input-table "$input_table" --ivsn-literals "$ivsn_literals"
    _pof="$tmp/runs/libretro-ports.out"
    if [ "$hung" -eq 1 ]; then
      ok=0; why libretro-ports 'the ports case did not return'
    elif [ "$rc" -ne 0 ]; then
      ok=0; why libretro-ports "exit $rc: $(sed -n 's/^-- FAIL //p;s/^-- libretro-ports //p' "$_pof" | head -n 1)"
    elif check_ports "$_pof" "$_po_m"; then
      ports_token="# $(sed -n '/^-- libretro-ports /p' "$_pof" | head -n 1)"
    else
      ok=0
    fi
  fi
fi
result runner-process.libretro.ports
[ -z "$ports_token" ] || printf '%s\n' "$ports_token" >> "$tmp/results"

# runner-process.judge.libretro-ports (D-122): the ports case's must-fail control, two limbs through the SAME
# check_ports. `none` sets port 1 to NONE for the port-1 lane; `port0-only` answers only port 0, as a module that
# reads one port would see. Each is first held to port1=0, so a crash cannot pass as the expected refusal.
: > "$tmp/why"
ok=1
ports_judge_token=
if [ -z "$frame_probe" ] || [ -z "$module" ] || [ ! -f "$images/lamp-tone.ivsc" ] || [ ! -f "$input_table" ] ||
  [ ! -f "$ivsn_literals" ]; then
  ok=0; why libretro-ports 'the probe, module, content, input table or ivsn literals is missing, so no limb can run'
elif ! modes_prepare; then
  ok=0; why libretro-ports 'the scratch system directory could not be prepared'
else
  _pj_m=$(awk '!/^#/ && NF && $3 == "mapped"' "$input_table" | grep -c .)
  _pj_none=0
  _pj_port0=0
  : > "$tmp/ports-judge.limb.why"
  for _pj_limb in none port0-only; do
    run_one "$tmp" "libretro-ports-$_pj_limb" "$frame_probe" "$module" "$modes_sys" "$images/lamp-tone.ivsc" \
      --mode ports --ports-standin "$_pj_limb" --options-answer ivs_dpad_first=disabled --input-table "$input_table" --ivsn-literals "$ivsn_literals"
    _pjf="$tmp/runs/libretro-ports-$_pj_limb.out"
    _pj_p1=$(sed -n 's/^-- libretro-ports .* port1=\([0-9][0-9]*\) .*$/\1/p' "$_pjf" | head -n 1)
    : > "$tmp/why"
    if [ "$hung" -eq 1 ]; then
      ok=0; why libretro-ports "the $_pj_limb stand-in did not return"
      cat "$tmp/why" >> "$tmp/ports-judge.limb.why"
    elif [ "$_pj_p1" != 0 ]; then
      ok=0; why libretro-ports "the $_pj_limb stand-in did not stop port 1 (port1=${_pj_p1:-none})"
      cat "$tmp/why" >> "$tmp/ports-judge.limb.why"
    else
      self_control_run libretro-ports libretro-ports check_ports "$_pjf" "$_pj_m"
      if [ "$_sc" != ok ]; then
        ok=0; cat "$tmp/why" >> "$tmp/ports-judge.limb.why"
      elif [ "$_pj_limb" = none ]; then
        _pj_none=1
      else
        _pj_port0=1
      fi
    fi
  done
  : > "$tmp/why"
  cat "$tmp/ports-judge.limb.why" > "$tmp/why"
  if [ "$ok" -eq 1 ]; then
    ports_judge_token="# -- libretro-ports-judge limbs=2 none=$_pj_none port0-only=$_pj_port0"
  fi
fi
result runner-process.judge.libretro-ports
[ -z "$ports_judge_token" ] || printf '%s\n' "$ports_judge_token" >> "$tmp/results"

# check_options <probe-output> <pin>: tools/check/libretro-options.sh as a judge, each of its findings becoming one
# `why` line. Used by the accept case and its judge.
check_options() {
  _oc_out="$tmp/runs/libretro-options-check.out"
  if sh "$root/tools/check/libretro-options.sh" words "$1" "$2" "$input_bits" "$_op_labels" > "$_oc_out" 2>&1; then
    return 0
  fi
  while IFS= read -r _l; do
    # BSD sed has no \| alternation, so the two tokens are two substitutions in one -n program.
    _t=$(printf '%s\n' "$_l" | sed -n -e 's/^-- FAIL \(dpad-default-disabled\):.*/\1/p' -e 's/^-- FAIL \(libretro-options-[a-z-]*\):.*/\1/p')
    [ -n "$_t" ] || continue
    why "$_t" "${_l#-- FAIL }"
  done < "$_oc_out"
  return 1
}

# check_mapping_profiles <pin> <options-pin> <input-pin> [<opt-root>]: the per-content mapping pin through
# tools/check/mapping-profiles.sh, the SAME checker the mapping limbs drive. Each `-- FAIL mapping-profiles-*`
# becomes one `why`, so self_control_run's complete-token-set rule reads the checker's own findings. Defined
# beside check_options (before the remaps case) because the remaps accept case now holds the generated `.opt`
# to the mapping pin; the guest-readback case and its mapping limbs call it later.
check_mapping_profiles() {
  _mp_out="$tmp/runs/libretro-mapping-check.out"
  if sh "$root/tools/check/mapping-profiles.sh" "$1" "$2" "$3" ${4:+"$4"} > "$_mp_out" 2>&1; then
    return 0
  fi
  while IFS= read -r _l; do
    _t=$(printf '%s\n' "$_l" | sed -n 's/^-- FAIL \(mapping-profiles-[a-z-]*\):.*/\1/p')
    [ -n "$_t" ] || continue
    why "$_t" "${_l#-- FAIL }"
  done < "$_mp_out"
  return 1
}

# runner-process.libretro.options (D-122, CTL-01, CTL-03): the probe answers each case of the options pin and
# prints what the module declared, delivered, logged and described; the checker holds it to the pin. The unit
# lines of the source-included input binary cover every dead zone, 8-way boundary, START role and the D-pad-first
# scheme.
_op_pin="$root/data/expected/libretro-options.ids"
_op_labels="$root/data/expected/libretro-labels.ids"
: > "$tmp/why"
ok=1
options_token=
options_unit_token=
options_schemes_token=
if [ -z "$frame_probe" ] || [ -z "$bind_probe" ] || [ -z "$module" ] || [ ! -f "$images/lamp-tone.ivsc" ] ||
  [ ! -f "$_op_pin" ] || [ ! -f "$_op_labels" ] || [ ! -f "$input_bits" ] || [ ! -f "$ivsn_literals" ]; then
  ok=0; why libretro-options 'a probe, the module, content, options pin or literals is missing, so the case cannot run'
elif ! modes_prepare; then
  ok=0; why libretro-options 'the scratch system directory could not be prepared'
else
  run_one "$tmp" libretro-options "$frame_probe" "$module" "$modes_sys" "$images/lamp-tone.ivsc" \
    --mode options --options-ids "$_op_pin" --ivsn-literals "$ivsn_literals"
  _opf="$tmp/runs/libretro-options.out"
  if [ "$hung" -eq 1 ]; then
    ok=0; why libretro-options 'the options case did not return'
  elif [ "$rc" -ne 0 ]; then
    ok=0; why libretro-options "exit $rc: $(sed -n 's/^-- FAIL //p' "$_opf" | head -n 1)"
  elif check_options "$_opf" "$_op_pin"; then
    options_token="# $(sed -n '/^-- libretro-options /p' "$tmp/runs/libretro-options-check.out" | head -n 1)"
  else
    ok=0
  fi
  run_one "$tmp" libretro-options-unit "$bind_probe"
  options_unit_token=$(grep -x -F -- '-- libretro-input-options deadzones=4 eight=8 start=3 ok=1' "$tmp/runs/libretro-options-unit.out" | head -n 1)
  options_schemes_token=$(grep -x -F -- '-- libretro-input-schemes dpad=8 stick=16 combos=16 ok=1' "$tmp/runs/libretro-options-unit.out" | head -n 1)
  if [ "$hung" -eq 1 ] || [ "$rc" -ne 0 ] || [ -z "$options_unit_token" ] || [ -z "$options_schemes_token" ]; then
    ok=0; why libretro-options "the unit probes did not pass: exit $rc, $(sed -n 's/^-- FAIL //p' "$tmp/runs/libretro-options-unit.out" | head -n 1)"
  fi
fi
result runner-process.libretro.options
[ "$ok" -ne 1 ] ||
  printf '%s\n# %s\n# %s\n' "$options_token" "$options_unit_token" "$options_schemes_token" >> "$tmp/results"

# runner-process.judge.libretro-options: the options case's must-fail control, four limbs through the SAME
# check_options. A changed default (every `-` case answered ivs_start_button=key-1), a pin that lost `8-way` (so
# the declaration and the two cases' silence both disagree), an output with the option log lines removed, and an
# output whose D-pad-first port-0 descriptor naming KEY 2 is removed.
# Each limb refuses itself when its mutation changed nothing.
: > "$tmp/why"
ok=1
options_judge_token=
if [ -z "$frame_probe" ] || [ -z "$module" ] || [ ! -f "$images/lamp-tone.ivsc" ] || [ ! -f "$_op_pin" ] ||
  [ ! -f "$_op_labels" ] || [ ! -f "$input_bits" ] || [ ! -f "$ivsn_literals" ]; then
  ok=0; why libretro-options 'the probe, module, content, options pin or literals is missing, so no limb can run'
elif ! modes_prepare; then
  ok=0; why libretro-options 'the scratch system directory could not be prepared'
else
  _oj_default=0
  _oj_vocab=0
  _oj_silent=0
  _oj_visible=0
  _oj_dpaddefault=0
  : > "$tmp/options-judge.limb.why"
  run_one "$tmp" libretro-options-judged "$frame_probe" "$module" "$modes_sys" "$images/lamp-tone.ivsc" \
    --mode options --options-ids "$_op_pin" --ivsn-literals "$ivsn_literals"
  _ojf="$tmp/runs/libretro-options-judged.out"
  run_one "$tmp" libretro-options-changed "$frame_probe" "$module" "$modes_sys" "$images/lamp-tone.ivsc" \
    --mode options --options-standin changed-default --options-ids "$_op_pin" --ivsn-literals "$ivsn_literals"
  _ojc="$tmp/runs/libretro-options-changed.out"
  run_one "$tmp" libretro-options-disabled "$frame_probe" "$module" "$modes_sys" "$images/lamp-tone.ivsc" \
    --mode options --options-standin disabled-default --options-ids "$_op_pin" --ivsn-literals "$ivsn_literals"
  _ojd="$tmp/runs/libretro-options-disabled.out"
  sed 's/^key ivs_disc_mode 16-way|8-way$/key ivs_disc_mode 16-way/' "$_op_pin" > "$tmp/options-no-8way.ids"
  sed '/^-- libretro-option-log /d' "$_ojf" > "$tmp/options-silent.out"
  sed '/^-- libretro-option-desc set=dpad port=0 label=.*KEY 2/d' "$_ojf" > "$tmp/options-hidden.out"
  for _oj_limb in default vocabulary silent visible dpad-default; do
    case $_oj_limb in
      default) _oj_a=$_ojc; _oj_p=$_op_pin; _oj_from=$_ojf; _oj_to=$_ojc; _oj_set=libretro-options-word ;;
      vocabulary)
        _oj_a=$_ojf; _oj_p="$tmp/options-no-8way.ids"; _oj_from=$_op_pin; _oj_to=$_oj_p
        _oj_set='libretro-options-vocabulary libretro-options-refusal'
        ;;
      silent)
        _oj_a="$tmp/options-silent.out"; _oj_p=$_op_pin; _oj_from=$_ojf; _oj_to=$_oj_a
        _oj_set=libretro-options-refusal
        ;;
      visible)
        _oj_a="$tmp/options-hidden.out"; _oj_p=$_op_pin; _oj_from=$_ojf; _oj_to=$_oj_a
        _oj_set=libretro-options-visible
        ;;
      dpad-default)
        _oj_a=$_ojd; _oj_p=$_op_pin; _oj_from=$_ojf; _oj_to=$_ojd
        _oj_set='dpad-default-disabled libretro-options-word'
        ;;
    esac
    : > "$tmp/why"
    if cmp -s "$_oj_from" "$_oj_to"; then
      ok=0; why libretro-options "the $_oj_limb limb's mutation changed nothing"
      cat "$tmp/why" >> "$tmp/options-judge.limb.why"
      continue
    fi
    self_control_run libretro-options "$_oj_set" check_options "$_oj_a" "$_oj_p"
    if [ "$_sc" != ok ]; then
      ok=0; cat "$tmp/why" >> "$tmp/options-judge.limb.why"
      continue
    fi
    case $_oj_limb in
      default) _oj_default=1 ;;
      vocabulary) _oj_vocab=1 ;;
      silent) _oj_silent=1 ;;
      visible) _oj_visible=1 ;;
      dpad-default) _oj_dpaddefault=1 ;;
    esac
  done
  : > "$tmp/why"
  cat "$tmp/options-judge.limb.why" > "$tmp/why"
  if [ "$ok" -eq 1 ]; then
    options_judge_token="# -- libretro-options-judge limbs=5 default=$_oj_default vocabulary=$_oj_vocab silent=$_oj_silent visible=$_oj_visible dpad-default=$_oj_dpaddefault"
  fi
fi
result runner-process.judge.libretro-options
[ -z "$options_judge_token" ] || printf '%s\n' "$options_judge_token" >> "$tmp/results"

# check_card <file>...: the card mode of tools/check/libretro-options.sh as a judge, each finding one `why` line.
check_card() {
  _cc_out="$tmp/runs/libretro-card-check.out"
  if sh "$root/tools/check/libretro-options.sh" card "$_op_pin" "$_op_input" "$_op_labels" "$_op_positions" "$@" > "$_cc_out" 2>&1; then
    return 0
  fi
  while IFS= read -r _l; do
    _t=$(printf '%s\n' "$_l" | sed -n 's/^-- FAIL \(libretro-[a-z-]*\):.*/\1/p')
    [ -n "$_t" ] || continue
    why "$_t" "${_l#-- FAIL }"
  done < "$_cc_out"
  return 1
}

# runner-process.libretro.controls-card (CTL-05): the asset README and docs/controls.md each carry every option
# key of the pin with its values and its default, the default-scheme and D-pad-first tables row for row with the
# input and options pins (control per button, the disc direction list and count, the SELECT row), and the two
# sentences the pins back (D-pad over stick, ENTER under D-pad-first).
_op_input="$root/data/expected/libretro-input.ids"
_op_positions="$root/data/expected/libretro-positions.ids"
_card_readme="$root/host/libretro/README.txt.in"
_card_doc="$root/docs/controls.md"
: > "$tmp/why"
ok=1
card_token=
if [ ! -f "$_op_pin" ] || [ ! -f "$_op_input" ] || [ ! -f "$_op_labels" ] || [ ! -f "$_op_positions" ] || [ ! -f "$_card_readme" ] || [ ! -f "$_card_doc" ]; then
  ok=0; why libretro-card-option 'a pin, the asset README or docs/controls.md is missing'
elif check_card "$_card_readme" "$_card_doc"; then
  card_token="# $(sed -n '/^-- libretro-card /p' "$tmp/runs/libretro-card-check.out" | head -n 1)"
else
  ok=0
fi
result runner-process.libretro.controls-card
[ -z "$card_token" ] || printf '%s\n' "$card_token" >> "$tmp/results"

# runner-process.judge.libretro-controls-card: the card case's must-fail control, twelve limbs through the SAME
# check_card, each on a scratch copy of docs/controls.md, each declaring its COMPLETE finding-token set:
#   dropped   `8-way` removed from the disc-mode line                      -> libretro-card-option
#   default   the disc mode's printed default changed                     -> libretro-card-option
#   mapping   the keypad-first south row given KEY 2                      -> libretro-card-table
#   count     the disc direction count changed from 16 to 15              -> libretro-card-table
#   select    the SELECT row's layer statement reworded                   -> libretro-card-table
#   enter     the ENTER-under-D-pad-first sentence removed                -> libretro-card-sentence
#   actions   the ACTION 2 row deleted                                    -> libretro-card-actions
#   label     ACTION 1 renamed to ACTION ONE in a D-pad-first row         -> libretro-card-table
#   chord     the SELECT+south/north chord sentence changed               -> libretro-card-sentence
#   restore   the Controls-screen restore sentence deleted                -> libretro-card-restore
#   notice    the saved-option notice deleted                             -> libretro-card-notice
#   position  a bare-letter row inserted after the D-pad-first heading    -> libretro-card-position
# Each limb refuses itself when its mutation changed nothing.
: > "$tmp/why"
ok=1
card_judge_token=
if [ ! -f "$_op_pin" ] || [ ! -f "$_op_input" ] || [ ! -f "$_op_labels" ] || [ ! -f "$_op_positions" ] || [ ! -f "$_card_doc" ]; then
  ok=0; why libretro-card-option 'a pin or docs/controls.md is missing, so no limb can run'
else
  _kj_n=0
  : > "$tmp/card-judge.limb.why"
  sed 's/^ivs_disc_mode: 16-way|8-way /ivs_disc_mode: 16-way /' "$_card_doc" > "$tmp/card-dropped.md"
  sed 's/^\(ivs_disc_mode: 16-way|8-way\) (default 16-way)$/\1 (default 8-way)/' "$_card_doc" > "$tmp/card-default.md"
  sed 's/^south face button  *KEY 1$/south face button    KEY 2/' "$_card_doc" > "$tmp/card-mapping.md"
  sed 's/^Left stick  *the 16 disc directions: /Left stick           the 15 disc directions: /' "$_card_doc" > "$tmp/card-count.md"
  sed 's/the keypad layer while held/the keypad layer while tapped/' "$_card_doc" > "$tmp/card-select.md"
  sed '/^Under D-pad-first, ENTER moves/d' "$_card_doc" > "$tmp/card-enter.md"
  sed '/^ACTION 2 /d' "$_card_doc" > "$tmp/card-actions.md"
  sed 's/^south face button    ACTION 1 /south face button    ACTION ONE /' "$_card_doc" > "$tmp/card-label.md"
  sed 's/for one player/for a single player/' "$_card_doc" > "$tmp/card-chord.md"
  sed "/^The frontend's Controls screen maps/d" "$_card_doc" > "$tmp/card-restore.md"
  sed '/^A saved ivs_dpad_first=disabled option/d' "$_card_doc" > "$tmp/card-notice.md"
  sed '/^## D-pad-first scheme/a\
B                    KEY 1' "$_card_doc" > "$tmp/card-position.md"
  for _kj_limb in dropped default mapping count select enter actions label chord restore notice position; do
    : > "$tmp/why"
    case $_kj_limb in
      dropped | default) _kj_tok=libretro-card-option ;;
      mapping | count | select | label) _kj_tok=libretro-card-table ;;
      enter | chord) _kj_tok=libretro-card-sentence ;;
      actions) _kj_tok=libretro-card-actions ;;
      restore) _kj_tok=libretro-card-restore ;;
      notice) _kj_tok=libretro-card-notice ;;
      position) _kj_tok=libretro-card-position ;;
    esac
    if cmp -s "$_card_doc" "$tmp/card-$_kj_limb.md"; then
      ok=0; why libretro-card-option "the $_kj_limb limb's mutation changed nothing"
      cat "$tmp/why" >> "$tmp/card-judge.limb.why"
      continue
    fi
    self_control_run libretro-card-$_kj_limb "$_kj_tok" check_card "$tmp/card-$_kj_limb.md"
    if [ "$_sc" != ok ]; then
      ok=0; cat "$tmp/why" >> "$tmp/card-judge.limb.why"
      continue
    fi
    _kj_n=$((_kj_n + 1))
  done
  : > "$tmp/why"
  cat "$tmp/card-judge.limb.why" > "$tmp/why"
  if [ "$ok" -eq 1 ]; then
    card_judge_token="# -- libretro-card-judge limbs=$_kj_n dropped-value=1 changed-default=1 mapping=1 count=1 select=1 enter=1 actions=1 label=1 chord=1 restore=1 notice=1 position=1"
  fi
fi
result runner-process.judge.libretro-controls-card
[ -z "$card_judge_token" ] || printf '%s\n' "$card_judge_token" >> "$tmp/results"

# runner-process.libretro.state (plan 32-01, FE-02, T-32-04): the savestate round-trip, its determinism and the
# cross-build refusal - with the LIVENESS clause the review round demanded. S1 != S2 across two runs and S1 == S1 are
# required BEFORE any round-trip comparison, so a constant serializer cannot pass. The refusal is at the PARAMS DIGEST
# (74) and not at the trailer (70): a raw flip trips the trailer check first, so the mode proves BOTH - the unresealed
# flip must report 70 and the resealed one 74 - and this case resolves both printed numbers to
# IVS_REASON_SNAP_PROFILE_PARAMS and IVS_REASON_SNAP_TRAILER through api-reasons.ids, so "exactly 70" is a checked fact
# against the reason table and not a number typed anywhere. The token is spelled EXACTLY as the roadmap spells it, so
# the phase exit line's `grep -x -F` matches byte for byte.
: > "$tmp/why"
ok=1
state_token=
state_detail_token=
if [ -z "$frame_probe" ]; then
  ok=0; why libretro-state 'the thirteenth argument (ivs_libretro_probe) is missing: the state case cannot be run'
elif [ -z "$module" ]; then
  ok=0; why libretro-state 'the eleventh argument (ivs_retro_libretro) is missing: there is no module to drive'
elif [ ! -f "$images/lamp-tone.ivsc" ]; then
  ok=0; why libretro-state "no $images/lamp-tone.ivsc: the state case has no content"
elif [ ! -f "$state_ids" ] || [ ! -f "$ivsn_literals" ] || [ ! -f "$api_reasons" ] || [ ! -f "$input_table" ]; then
  ok=0; why libretro-state 'libretro-state.ids, ivsn-literals.ids, api-reasons.ids or the input table is missing'
elif ! modes_prepare; then
  ok=0; why libretro-state 'the scratch system directory could not be prepared'
else
  # The input table is a REQUIRED argument of --mode state (Phase 32 review WR-04): the restored-controller limb
  # presses the first `joypad:` row of it, so the button it holds is read from the table and never typed here.
  run_one "$tmp" libretro-state "$frame_probe" "$module" "$modes_sys" "$images/lamp-tone.ivsc" \
    --mode state --state-ids "$state_ids" --ivsn-literals "$ivsn_literals" --input-table "$input_table"
  _stf="$tmp/runs/libretro-state.out"
  if [ "$hung" -eq 1 ] || [ "$rc" -ne 0 ]; then
    ok=0
    why libretro-state "exit $rc, hung $hung: $(sed -n 's/^-- FAIL //p' "$_stf" | head -n 1)"
  else
    _st_frames=$(sed -n 's/^-- libretro-state-detail frames=\([0-9][0-9]*\) bytes=[0-9][0-9]* reason=.*$/\1/p' "$_stf" | head -n 1)
    _st_bytes=$(sed -n 's/^-- libretro-state-detail frames=[0-9][0-9]* bytes=\([0-9][0-9]*\) reason=.*$/\1/p' "$_stf" | head -n 1)
    _st_reason=$(sed -n 's/^-- libretro-state-detail .* reason=IVS_REASON_\([0-9][0-9]*\) unsealed=.*$/\1/p' "$_stf" | head -n 1)
    _st_unsealed=$(sed -n 's/^-- libretro-state-detail .* unsealed=IVS_REASON_\([0-9][0-9]*\) liveness=.*$/\1/p' "$_stf" | head -n 1)
    _st_live=$(sed -n 's/^-- libretro-state-detail .* liveness=\([0-9][0-9]*\) input=.*$/\1/p' "$_stf" | head -n 1)
    _st_input=$(sed -n 's/^-- libretro-state-detail .* input=\([0-9][0-9]*\)$/\1/p' "$_stf" | head -n 1)
    _st_total=$(awk '$1 == "total-bytes" { print $2; exit }' "$ivsn_literals")
    _st_sealed_name=
    _st_unsealed_name=
    if [ -n "$_st_reason" ]; then
      _st_sealed_name=$(awk -v n="$_st_reason" '$2 == n { print $1; exit }' "$api_reasons")
    fi
    if [ -n "$_st_unsealed" ]; then
      _st_unsealed_name=$(awk -v n="$_st_unsealed" '$2 == n { print $1; exit }' "$api_reasons")
    fi
    if [ -z "$_st_frames" ]; then
      ok=0; why libretro-state 'the probe printed no -- libretro-state-detail line, so nothing was proved'
    elif [ "$_st_live" != "1" ]; then
      ok=0; why libretro-state "liveness=$_st_live: a constant serializer would pass this case"
    elif [ "$_st_input" != "1" ]; then
      ok=0
      why libretro-state "input=$_st_input: a button held across a state load was dropped, or the limb never pressed one (WR-04)"
    elif [ -z "$_st_total" ] || [ "$_st_bytes" -ne "$_st_total" ]; then
      ok=0; why libretro-state "the snapshot is $_st_bytes bytes and ivsn-literals.ids states total-bytes $_st_total"
    elif [ "$_st_sealed_name" != "IVS_REASON_SNAP_PROFILE_PARAMS" ]; then
      ok=0
      why libretro-state "the resealed flip reported reason '$_st_reason', which api-reasons.ids names '${_st_sealed_name:-nothing}' and not IVS_REASON_SNAP_PROFILE_PARAMS"
    elif [ "$_st_unsealed_name" != "IVS_REASON_SNAP_TRAILER" ]; then
      ok=0
      why libretro-state "the unresealed flip reported reason '$_st_unsealed' which api-reasons.ids names '${_st_unsealed_name:-nothing}' and not IVS_REASON_SNAP_TRAILER, so the reseal is not proved to be the mechanism"
    else
      state_token='# -- libretro-state roundtrip=1 determinism=1 cross-build=refused'
      state_detail_token="# -- libretro-state-detail frames=$_st_frames bytes=$_st_bytes reason=IVS_REASON_$_st_reason unsealed=IVS_REASON_$_st_unsealed liveness=$_st_live input=$_st_input"
    fi
  fi
fi
# The faulted guest, in the same case: tests/host/guest-fault.asm (assembled and packed here) faults before its
# first frame. Every retro_run still delivers one video frame and the reason is logged once per fault.
if [ "$ok" -eq 1 ]; then
  if [ -z "$asm" ] || [ ! -x "$asm" ]; then
    ok=0; why libretro-fault 'the sixteenth argument (ivs_asm) is missing or not executable'
  elif ! cp "$root/tests/host/guest-fault.asm" "$tmp/guest-fault.asm" ||
       ! (cd "$tmp" && "$asm" guest-fault.asm guest-fault.listing) 2> "$tmp/guest-fault.asm.err" ||
       ! "$pack" --ivsc "$tmp/guest-fault.listing" "$content/guest-fault.ivsc" 2> "$tmp/guest-fault.pack.err"; then
    ok=0; why libretro-fault "the faulting cartridge could not be built: $(cat "$tmp/guest-fault.asm.err" "$tmp/guest-fault.pack.err" 2> /dev/null | head -n 1)"
  else
    run_one "$tmp" libretro-fault "$frame_probe" "$module" "$modes_sys" "$content/guest-fault.ivsc" \
      --mode fault --input-table "$input_table"
    _ft="$tmp/runs/libretro-fault.out"
    if [ "$hung" -eq 1 ] || [ "$rc" -ne 0 ] || ! grep -q -x -F -- '-- libretro-fault result=pass runs=48 logs=2' "$_ft"; then
      ok=0; why libretro-fault "exit $rc, hung $hung: $(sed -n 's/^-- FAIL //p' "$_ft" | head -n 1)"
      state_token=
      state_detail_token=
    fi
  fi
fi
result runner-process.libretro.state
[ -z "$state_token" ] || printf '%s\n' "$state_token" >> "$tmp/results"
[ -z "$state_detail_token" ] || printf '%s\n' "$state_detail_token" >> "$tmp/results"

# runner-process.libretro.load-every-frame (plan 94-04, GRD-03): every frame, not one round trip. The probe saves
# S_k, runs (delivery A = frame k+1), loads S_k, runs (delivery B must equal A), runs again (delivery C), for
# k = 0,1,2, then replays the same sequence from S_0. The frame identity is the SHA-256 of the delivered 159x192
# plane, so the comparison is byte-exact and no numeric tolerance exists. The case requires the detail line's own
# figures: frames=3 (three runs observed), loads=3 (a load per frame - zero would mean the load never happened),
# saves-changed>=1 (the saves are not a constant), equal=3 (every loaded delivery equals its forward delivery) and
# next-changed>=1 (a forward frame moved, so a constant serializer could not pass), plus repeat=1 (the replay from
# S_0 delivered the same (A, B, C) sets). Each missing field is its own named finding, never a silent pass.
: > "$tmp/why"
ok=1
load_every_frame_token=
if [ -z "$frame_probe" ]; then
  ok=0; why libretro-load-every-frame 'the thirteenth argument (ivs_libretro_probe) is missing: the load-every-frame case cannot be run'
elif [ -z "$module" ]; then
  ok=0; why libretro-load-every-frame 'the eleventh argument (ivs_retro_libretro) is missing: there is no module to drive'
elif [ ! -f "$images/lamp-tone.ivsc" ]; then
  ok=0; why libretro-load-every-frame "no $images/lamp-tone.ivsc: the load-every-frame case has no content"
elif ! modes_prepare; then
  ok=0; why libretro-load-every-frame 'the scratch system directory could not be prepared'
else
  run_one "$tmp" libretro-load-every-frame "$frame_probe" "$module" "$modes_sys" "$images/lamp-tone.ivsc" \
    --mode load-frames
  _lf="$tmp/runs/libretro-load-every-frame.out"
  if [ "$hung" -eq 1 ] || [ "$wdbad" -ne 0 ]; then
    ok=0; why libretro-load-every-frame 'the 3-frame limb did not complete under the watchdog'
  elif [ "$rc" -ne 0 ]; then
    ok=0; why libretro-load-every-frame "exit $rc: $(sed -n 's/^-- FAIL //p' "$_lf" | head -n 1)"
  else
    _lf_frames=$(sed -n 's/^-- libretro-load-frames frames=\([0-9][0-9]*\) loads=.*$/\1/p' "$_lf" | head -n 1)
    _lf_loads=$(sed -n 's/^-- libretro-load-frames frames=[0-9][0-9]* loads=\([0-9][0-9]*\) .*$/\1/p' "$_lf" | head -n 1)
    _lf_saves=$(sed -n 's/^-- libretro-load-frames .* saves-changed=\([0-9][0-9]*\) equal=.*$/\1/p' "$_lf" | head -n 1)
    _lf_equal=$(sed -n 's/^-- libretro-load-frames .* equal=\([0-9][0-9]*\) next-changed=.*$/\1/p' "$_lf" | head -n 1)
    _lf_next=$(sed -n 's/^-- libretro-load-frames .* next-changed=\([0-9][0-9]*\) repeat=.*$/\1/p' "$_lf" | head -n 1)
    _lf_repeat=$(sed -n 's/^-- libretro-load-frames .* repeat=\([0-9][0-9]*\)$/\1/p' "$_lf" | head -n 1)
    if [ -z "$_lf_frames" ]; then
      ok=0; why libretro-load-every-frame 'the probe printed no -- libretro-load-frames detail line, so nothing was proved'
    elif [ "$_lf_frames" != 3 ]; then
      ok=0; why libretro-load-every-frame "frames=$_lf_frames: the limb observed fewer than three frames, so the claim is not over every frame"
    elif [ "$_lf_loads" != 3 ]; then
      ok=0; why libretro-load-every-frame "loads=$_lf_loads: a load per frame is required; zero would mean the load never happened"
    elif [ -z "$_lf_saves" ] || [ "$_lf_saves" -lt 1 ]; then
      ok=0; why libretro-load-every-frame "saves-changed=$_lf_saves: every save is the same bytes, so the serializer is constant"
    elif [ "$_lf_equal" != 3 ]; then
      ok=0; why libretro-load-every-frame "equal=$_lf_equal: a loaded delivery did not equal its forward delivery"
    elif [ -z "$_lf_next" ] || [ "$_lf_next" -lt 1 ]; then
      ok=0; why libretro-load-every-frame "next-changed=$_lf_next: no forward frame moved, so the comparison could not fail"
    elif [ "$_lf_repeat" != 1 ]; then
      ok=0; why libretro-load-every-frame "repeat=$_lf_repeat: the replay from S_0 delivered a different (A, B, C) set"
    else
      load_every_frame_token="# -- libretro-load-frames frames=$_lf_frames loads=$_lf_loads saves-changed=$_lf_saves equal=$_lf_equal next-changed=$_lf_next repeat=$_lf_repeat"
    fi
  fi
fi
result runner-process.libretro.load-every-frame
[ -z "$load_every_frame_token" ] || printf '%s\n' "$load_every_frame_token" >> "$tmp/results"

# runner-process.judge.load-every-frame-skipped (plan 94-04, GRD-03): the limb's must-fail stand-in. The same
# sequence with the load skipped performs no load, so the second delivery is frame k+2 rather than frame k+1 and the
# very first comparison must fail as `load-every-frame-ignored`. The exact FAIL line is required, so an acceptance
# (exit 0) or a refusal for another token cannot count.
: > "$tmp/why"
ok=1
if [ -z "$frame_probe" ] || [ -z "$module" ] || [ ! -f "$images/lamp-tone.ivsc" ]; then
  ok=0; why load-every-frame-skipped 'the probe, the module or lamp-tone.ivsc is missing: the ignored-load stand-in cannot run'
elif ! modes_prepare; then
  ok=0; why load-every-frame-skipped 'the scratch system directory could not be prepared'
else
  run_one "$tmp" libretro-load-frames-skip "$frame_probe" "$module" "$modes_sys" "$images/lamp-tone.ivsc" \
    --mode load-frames --load-standin skip
  _lfs="$tmp/runs/libretro-load-frames-skip.out"
  if [ "$hung" -eq 1 ] || [ "$wdbad" -ne 0 ]; then
    ok=0; why load-every-frame-skipped 'the ignored-load stand-in did not complete under the watchdog'
  elif [ "$rc" -eq 0 ]; then
    ok=0; why load-every-frame-skipped 'the ignored-load stand-in passed a limb that never loaded a snapshot'
  elif ! grep -q -F -- '-- FAIL load-every-frame-ignored:' "$_lfs"; then
    ok=0; why load-every-frame-skipped "the ignored-load stand-in did not fail for load-every-frame-ignored: $(sed -n 's/^-- FAIL //p' "$_lfs" | head -n 1)"
  fi
fi
result runner-process.judge.load-every-frame-skipped

# ---- The metadata file and the cases view (plan 32-02, FE-02) -----------------------------------------------
# runner-process.libretro.info (plan 32-02, FE-02, W26, W23, W21, C7, T-32-07, T-32-08): the frontend-facing
# metadata artifact, judged key by key. The tracked `.info.in` template produces this build-tree `.info`; neither
# module nor metadata is installed or released (I16). WHAT IS PRINTED, and where each figure comes from: `keys=<n>/<m>` is the
# checker's OWN pair count - <m> is data/expected/libretro-info.ids's own data-row count and <n> the rows that
# matched - so a pin that lost a row fails the pair instead of shrinking quietly. `unknown=0` is printed only
# after the checker exited 0, which is the only way that token can be printed at all.
# THREE READERS, so the run cannot agree with itself: `_iv` is the BUILT ARTIFACT's own answer, read out of the
# frame case's probe output ($tmp/runs/libretro-frame.out) - same run, same program, no extra child; the pin's
# `@version` cell is substituted from core/include/ivs/ivs.h; and the generated file's cell is the third. The
# checker compares all three.
# C7's "core/info stems agree": the .info's stem is compared to the MODULE's own built filename, prefix and
# suffix stripped, so the comparison is against the artifact and never against a typed string. The probe's
# `name=<n>` is compared to the pin's `display_name` cell by ONE awk, and the pin is the only place a value
# enters, so this case transcribes nothing.
# A missing probe output, a missing line in it, a missing build copy or template, pin or checker is `not ok` with that reason,
# never a skip: the same rule the sixth, seventh and eighth arguments follow.
info_file="${module%.*}.info"
info_template="$root/host/libretro/ivs_retro_libretro.info.in"
info_ids="$root/data/expected/libretro-info.ids"
info_header="$root/core/include/ivs/ivs.h"
info_check="$root/tools/check/libretro-info.sh"
info_sysinfo="$tmp/runs/libretro-frame.out"

# check_info <info> <pin> <built-version>: the .info pin as a JUDGE, through the SAME checker the accept limb
# ran. 0 when the checker accepts, otherwise one `why <token> <text>` line per `-- FAIL <token>: <text>` it
# printed. The last checker output is left in $_cif_out so the accept limb can read the checker's own pair count
# rather than recomputing it. The header is this tree's, never an argument, because @version must come from the
# header the build reads.
check_info() {
  _cif_out="$tmp/runs/libretro-info-judge.out"
  if ROOT="$root" sh "$info_check" "$1" "$2" "$info_header" "$3" > "$_cif_out" 2>&1; then
    return 0
  fi
  while IFS= read -r _l; do
    _t=$(printf '%s\n' "$_l" | sed -n 's/^-- FAIL \(libretro-info-[a-z-]*\):.*/\1/p')
    [ -n "$_t" ] || continue
    why "$_t" "${_l#-- FAIL }"
  done < "$_cif_out"
  return 1
}

: > "$tmp/why"
ok=1
info_token=
if [ -z "$module" ]; then
  ok=0; why libretro-info 'the eleventh argument (ivs_retro_libretro) is missing: the .info stem cannot be compared to the artifact'
elif [ ! -f "$info_file" ]; then
  ok=0; why libretro-info "no $info_file"
elif [ -L "$info_file" ]; then
  ok=0; why libretro-info "the build-tree metadata path is not a regular file: $info_file"
elif [ ! -f "$info_template" ] || [ -L "$info_template" ]; then
  ok=0; why libretro-info "the tracked metadata template is missing or not a regular file: $info_template"
elif ! cmp -s "$info_file" "$info_template"; then
  ok=0; why libretro-info 'the generated build-tree .info differs byte for byte from its tracked template'
elif [ ! -f "$info_ids" ]; then
  ok=0; why libretro-info "no $info_ids"
elif [ ! -f "$info_check" ]; then
  ok=0; why libretro-info "no $info_check"
elif [ ! -f "$info_sysinfo" ]; then
  ok=0
  why libretro-info 'the frame case left no probe output, so the built artifact never answered its own version and the version cell would be compared to nothing'
else
  _in=$(sed -n 's/^-- libretro-system-info name=\([^ ]*\) version=.*$/\1/p' "$info_sysinfo" | head -n 1)
  _iv=$(sed -n 's/^-- libretro-system-info name=[^ ]* version=\([^ ]*\)$/\1/p' "$info_sysinfo" | head -n 1)
  _ist_mod=$(basename "$module")
  _ist_mod=${_ist_mod%.*}
  _ist_info=$(basename "$info_file")
  _ist_info=${_ist_info%.info}
  _ist_pin=$(awk '$1 == "display_name" { print $2; exit }' "$info_ids")
  if [ -z "$_in" ] || [ -z "$_iv" ]; then
    ok=0
    why libretro-info 'the frame case printed no -- libretro-system-info line, so the built artifact never answered its own name and version'
  elif [ -z "$_ist_pin" ]; then
    ok=0
    why libretro-info 'data/expected/libretro-info.ids carries no display_name row, so the artifact name would be compared to nothing'
  elif [ "$_ist_mod" != "$_ist_info" ]; then
    ok=0
    why libretro-info "the .info stem '$_ist_info' does not equal the module's own OUTPUT_NAME '$_ist_mod' (C7)"
  elif [ "$_in" != "$_ist_pin" ]; then
    ok=0
    why libretro-info "the module answers library_name '$_in' and the pin's display_name cell is '$_ist_pin'"
  elif check_info "$info_file" "$info_ids" "$_iv"; then
    _ipass=$(awk '$1 == "--" && $2 == "libretro-info" && $3 ~ /^keys=[0-9][0-9]*\/[0-9][0-9]*$/ && $4 == "unknown=0" { split($3, kv, "="); print kv[2]; exit }' "$_cif_out")
    if [ -z "$_ipass" ]; then
      ok=0; why libretro-info 'the checker exited 0 but printed no pass line, so its acceptance proves nothing'
    else
      info_token="# -- libretro-info keys=$_ipass unknown=0"
    fi
  else
    ok=0
  fi
fi
result runner-process.libretro.info
[ -z "$info_token" ] || printf '%s\n' "$info_token" >> "$tmp/results"

# runner-process.judge.libretro-info (plan 32-02, FE-02, I7, W19, WR-02, T-32-08): the .info pin's stand-in,
# with FOUR limbs, each driven through the SAME check_info the accept limb ran and each declaring its COMPLETE
# finding-token set, so a rejection for a second, unrelated reason is judge-wrong-reason and a stand-in that
# cannot fail is a finding rather than a pass. Every limb works on a scratch copy of the committed file, so the
# contract the gate judges is never mutated, and every limb refuses ITSELF by name when its fixture would change
# nothing (a scratch copy byte-identical to the committed file).
#   limb 1 - the first `firmwareN_path` row of the pin DELETED from the file; declared set exactly
#            libretro-info-missing.
#   limb 2 - one boolean key's value blanked (`key = ""`); declared set exactly libretro-info-blank (W23).
#   limb 3 - one key the pin does NOT carry appended; declared set exactly libretro-info-unknown. The appended
#            spelling is a literal this tree does not use, and the limb refuses itself if the pin happens to
#            carry it, because then it would change nothing.
#   limb 4 - one boolean key's value moved OUTSIDE its row's closed set; declared set exactly
#            libretro-info-value. The chosen row is required to pin `true` or `false` in a `true|false` set, so
#            the moved word is provably outside the set and the fixture is not a no-op.
# Neither key is typed: both are read from the pin (the first `firmwareN_path` row, and the first `true|false`
# row whose expected cell is a member), so this case cannot drift from the pin it judges.
: > "$tmp/why"
ok=1
info_judge_token=
_j_iv=$(sed -n 's/^-- libretro-system-info name=[^ ]* version=\([^ ]*\)$/\1/p' "$info_sysinfo" 2> /dev/null | head -n 1)
_j_missing_key=$(awk '!/^#/ && NF && $1 ~ /^firmware[0-9]+_path$/ { print $1; exit }' "$info_ids" 2> /dev/null)
_j_bool_key=$(awk '!/^#/ && NF && $3 == "true|false" && ($2 == "true" || $2 == "false") { print $1; exit }' "$info_ids" 2> /dev/null)
_j_unk_key=firmware9_path
if [ -z "$_j_iv" ]; then
  ok=0; why libretro-info-missing 'the frame case printed no -- libretro-system-info line, so no limb can pass a built version to the checker'
elif [ -z "$_j_missing_key" ] || [ -z "$_j_bool_key" ]; then
  ok=0; why libretro-info-missing 'data/expected/libretro-info.ids carries no firmwareN_path row or no true|false row, so a limb would change nothing'
elif ! awk -v k="$_j_unk_key" '!/^#/ && NF && $1 == k { f = 1 } END { exit f ? 1 : 0 }' "$info_ids"; then
  ok=0; why libretro-info-unknown "the pin already carries $_j_unk_key, so appending it would change nothing"
else
  _j_limbs=0
  _j_missing=0
  _j_blank=0
  _j_unknown=0
  _j_value=0
  cp "$tmp/why" "$tmp/info-judge.accept.why"
  : > "$tmp/info-judge.limb.why"
  # Limb 1: one pin key's row deleted.
  awk -v k="$_j_missing_key" '
    done == 0 {
      l = $0; sub(/^[ \t]+/, "", l); p = index(l, "=")
      if (p > 0) { kk = substr(l, 1, p - 1); gsub(/^[ \t]+/, "", kk); gsub(/[ \t]+$/, "", kk)
        if (kk == k) { done = 1; next } }
    }
    { print }' "$info_file" > "$tmp/info-missing.info"
  if cmp -s "$info_file" "$tmp/info-missing.info"; then
    ok=0; why libretro-info-missing "deleting the row of '$_j_missing_key' changed nothing, so the limb would compare nothing"
  else
    : > "$tmp/why"
    self_control_run libretro-info-missing libretro-info-missing check_info "$tmp/info-missing.info" "$info_ids" "$_j_iv"
    if [ "$_sc" = ok ]; then
      _j_limbs=$((_j_limbs + 1)); _j_missing=1
    else
      ok=0; cat "$tmp/why" >> "$tmp/info-judge.limb.why"
    fi
  fi
  # Limb 2: one boolean key's value blanked. `key = ""` and `key =` are BOTH blank, and the row is found by its
  # own `=` separator, never by a field split (W23).
  awk -v k="$_j_bool_key" '
    {
      l = $0; sub(/^[ \t]+/, "", l); p = index(l, "=")
      if (p > 0) { kk = substr(l, 1, p - 1); gsub(/^[ \t]+/, "", kk); gsub(/[ \t]+$/, "", kk)
        if (kk == k) { print kk " = \"\""; next } }
    }
    { print }' "$info_file" > "$tmp/info-blank.info"
  if cmp -s "$info_file" "$tmp/info-blank.info"; then
    ok=0; why libretro-info-blank "blanking the value of '$_j_bool_key' changed nothing, so the limb would compare nothing"
  else
    : > "$tmp/why"
    self_control_run libretro-info-blank libretro-info-blank check_info "$tmp/info-blank.info" "$info_ids" "$_j_iv"
    if [ "$_sc" = ok ]; then
      _j_limbs=$((_j_limbs + 1)); _j_blank=1
    else
      ok=0; cat "$tmp/why" >> "$tmp/info-judge.limb.why"
    fi
  fi
  # Limb 3: a key the pin does not carry, appended.
  awk -v k="$_j_unk_key" '{ print } END { print k " = \"true\"" }' "$info_file" > "$tmp/info-unknown.info"
  if cmp -s "$info_file" "$tmp/info-unknown.info"; then
    ok=0; why libretro-info-unknown 'appending the unknown key changed nothing, so the limb would compare nothing'
  else
    : > "$tmp/why"
    self_control_run libretro-info-unknown libretro-info-unknown check_info "$tmp/info-unknown.info" "$info_ids" "$_j_iv"
    if [ "$_sc" = ok ]; then
      _j_limbs=$((_j_limbs + 1)); _j_unknown=1
    else
      ok=0; cat "$tmp/why" >> "$tmp/info-judge.limb.why"
    fi
  fi
  # Limb 4: one boolean key's value moved outside its row's closed set.
  awk -v k="$_j_bool_key" '
    {
      l = $0; sub(/^[ \t]+/, "", l); p = index(l, "=")
      if (p > 0) { kk = substr(l, 1, p - 1); gsub(/^[ \t]+/, "", kk); gsub(/[ \t]+$/, "", kk)
        if (kk == k) { print kk " = \"not-in-the-set\""; next } }
    }
    { print }' "$info_file" > "$tmp/info-value.info"
  if cmp -s "$info_file" "$tmp/info-value.info"; then
    ok=0; why libretro-info-value "moving the value of '$_j_bool_key' changed nothing, so the limb would compare nothing"
  else
    : > "$tmp/why"
    self_control_run libretro-info-value libretro-info-value check_info "$tmp/info-value.info" "$info_ids" "$_j_iv"
    if [ "$_sc" = ok ]; then
      _j_limbs=$((_j_limbs + 1)); _j_value=1
    else
      ok=0; cat "$tmp/why" >> "$tmp/info-judge.limb.why"
    fi
  fi
  cat "$tmp/info-judge.accept.why" > "$tmp/why"
  cat "$tmp/info-judge.limb.why" >> "$tmp/why"
  if [ "$ok" -eq 1 ]; then
    info_judge_token="# -- libretro-info-judge limbs=$_j_limbs missing=$_j_missing blank=$_j_blank unknown=$_j_unknown value=$_j_value"
  fi
fi
result runner-process.judge.libretro-info
[ -z "$info_judge_token" ] || printf '%s\n' "$info_judge_token" >> "$tmp/results"

# ---- The input descriptors (plan 65-03, DESC-03) --------------------------------------------
# runner-process.libretro.descriptors: the module answers SET_INPUT_DESCRIPTORS from a STATIC array generated
# from the pin, BEFORE init (the probe prints it before api.init()). The shared checker derives every label from
# the same `mapped` rows and reads every numeric id from the header, so no button number is typed; `<n>` is the
# probe's own count and `<m>` the pin's mapped-row count, both read here. Each row is carried on ports 0 and 1 and
# each port adds two left-stick summaries (D-122), so `<n>` must equal twice `<m>` plus 4. The token is printed
# only after the checker accepts, so a failing case cannot also print a passing line (the libretro-cases view
# requires an `ok` result followed by a `# -- libretro` line for every counted id).
check_descriptors() {
  _cd_out="$tmp/runs/libretro-descriptors-judge.out"
  if ROOT="$root" sh "$root/tools/check/libretro-descriptors.sh" "$1" "$2" "$3" "$4" "$5" > "$_cd_out" 2>&1; then
    return 0
  fi
  while IFS= read -r _l; do
    _t=$(printf '%s\n' "$_l" | sed -n 's/^-- FAIL \(libretro-descriptors-[a-z-]*\):.*/\1/p')
    [ -n "$_t" ] || continue
    why libretro-descriptors "${_l#-- FAIL }"
  done < "$_cd_out"
  return 1
}
: > "$tmp/why"
ok=1
descriptors_token=
desc_header="$root/host/libretro/ivs_libretro.h"
desc_check="$root/tools/check/libretro-descriptors.sh"
_desc_labels="$root/data/expected/libretro-labels.ids"
if [ -z "$frame_probe" ]; then
  ok=0; why libretro-descriptors 'the thirteenth argument (ivs_libretro_probe) is missing: the descriptor case cannot be run'
elif [ -z "$module" ]; then
  ok=0; why libretro-descriptors 'the eleventh argument (ivs_retro_libretro) is missing: there is no module to drive'
elif [ ! -f "$input_table" ]; then
  ok=0; why libretro-descriptors 'data/expected/libretro-input.ids is missing'
elif [ ! -f "$_desc_labels" ]; then
  ok=0; why libretro-descriptors 'data/expected/libretro-labels.ids is missing'
elif [ ! -f "$_op_pin" ]; then
  ok=0; why libretro-descriptors 'data/expected/libretro-options.ids is missing'
elif [ ! -f "$desc_check" ]; then
  ok=0; why libretro-descriptors "no $desc_check"
elif [ ! -f "$desc_header" ]; then
  ok=0; why libretro-descriptors "no $desc_header"
else
  _desc_pinrows=$(awk '!/^#/ && NF && $3 == "mapped"' "$input_table" | grep -c .)
  if [ "$_desc_pinrows" -eq 0 ]; then
    ok=0; why libretro-descriptors 'the input pin names no mapped row, so the count would compare nothing'
  else
    run_one "$tmp" libretro-descriptors "$frame_probe" "$module" --mode descriptors
    _df="$tmp/runs/libretro-descriptors.out"
    _desc_n=$(sed -n 's/^-- libretro-descriptors n=\([0-9][0-9]*\)$/\1/p' "$_df" | head -n 1)
    if [ "$hung" -eq 1 ]; then
      ok=0; why libretro-descriptors 'the descriptor case did not return'
    elif [ "$rc" -ne 0 ]; then
      ok=0; why libretro-descriptors "exit $rc: $(sed -n 's/^-- FAIL //p' "$_df" | head -n 1)"
    elif [ -z "$_desc_n" ]; then
      ok=0; why libretro-descriptors 'the probe printed no -- libretro-descriptors n= line'
    elif check_descriptors "$_df" "$input_table" "$_desc_labels" "$_op_pin" "$desc_header"; then
      # The checker's own <m> is the D-pad-first expected-row count (32), never the input pin's mapped count.
      _desc_m=$(sed -n 's/^-- libretro-descriptors n=[0-9][0-9]*\/\([0-9][0-9]*\) ports=2 summaries=4 actions=1$/\1/p' \
        "$tmp/runs/libretro-descriptors-judge.out" | head -n 1)
      if [ -z "$_desc_m" ]; then
        ok=0; why libretro-descriptors 'the checker accepted but printed no -- libretro-descriptors n=... actions=1 pass line'
      elif [ "$_desc_n" -ne $((2 * _desc_m + 4)) ]; then
        ok=0; why libretro-descriptors "the probe answered $_desc_n descriptor(s) and the checker expects $_desc_m row(s) on two ports plus 4 summaries"
      else
        descriptors_token="# -- libretro-descriptors descriptors=$_desc_m/$_desc_m ports=2 summaries=4 actions=1"
      fi
    else
      ok=0
    fi
  fi
fi
result runner-process.libretro.descriptors
[ -z "$descriptors_token" ] || printf '%s\n' "$descriptors_token" >> "$tmp/results"

# runner-process.judge.libretro-descriptors (plan 65-03, DESC-03; D-122; plan 101-01, CTL-02): the descriptor
# checker's must-fail control, FIVE limbs, each driven through the SAME check_descriptors the accept case ran.
# Three mutate the committed probe output: `bad-id` moves ONE `id=` to a value the pin does not carry (999),
# `dropped`/`dropped-port1` delete one descriptor line on port 0/1 and lower `n=` by one. Two mutate a scratch
# copy of the labels pin: `labels-missing` removes the IVS_CTRL_KEY_5 row (a mapped control with no label row,
# refused libretro-descriptors-inventory-missing), `labels-orphan` appends a row for a control the input pin
# does not map (refused libretro-descriptors-label). Every copy is `cmp -s`-refused if the mutation changed
# nothing, and a removed/appended-line limb must also change the line count, so a copy that only rewrote `n=`
# cannot stand in for a real removal. check_descriptors turns every checker finding into one
# `why libretro-descriptors <text>` line, so the judge's declared token is exactly `libretro-descriptors`; a limb
# that passed (judge-vacuous), failed for a second reason (judge-wrong-reason), or was refused without naming
# the limb's own finding text is a finding, not a pass.
: > "$tmp/why"
ok=1
descriptors_judge_token=
if [ -z "$frame_probe" ] || [ -z "$module" ] || [ ! -f "$input_table" ] || [ ! -f "$desc_check" ] || [ ! -f "$desc_header" ] || [ ! -f "$_desc_labels" ] || [ ! -f "$_op_pin" ]; then
  ok=0; why libretro-descriptors 'the probe, module, pin, labels pin, options pin, checker or header is missing, so no limb can run'
elif [ ! -f "$tmp/runs/libretro-descriptors.out" ]; then
  ok=0; why libretro-descriptors 'the accept case left no probe output, so there is nothing to mutate'
else
  _dj_src="$tmp/runs/libretro-descriptors.out"
  _dj_bad=0; _dj_drop=0; _dj_drop1=0; _dj_lmiss=0; _dj_lorph=0
  : > "$tmp/descriptors-judge.limb.why"
  awk '/^-- libretro-descriptor port=/ { n++; if (n == 1) sub(/ id=[0-9]+/, " id=999") } { print }' \
    "$_dj_src" > "$tmp/descriptors-bad.out"
  _dj_n=$(sed -n 's/^-- libretro-descriptors n=\([0-9][0-9]*\)$/\1/p' "$_dj_src" | head -n 1)
  for _dj_p in 0 1; do
    awk -v p="$_dj_p" -v n="$((${_dj_n:-0} - 1))" '
      /^-- libretro-descriptors n=[0-9]+$/ { sub(/n=[0-9]+/, "n=" n); print; next }
      !done && index($0, "-- libretro-descriptor port=" p " ") == 1 { done = 1; next }
      { print }' "$_dj_src" > "$tmp/descriptors-drop$_dj_p.out"
  done
  grep -v '^IVS_CTRL_KEY_5 ' "$_desc_labels" > "$tmp/labels-missing.ids"
  cat "$_desc_labels" > "$tmp/labels-orphan.ids"
  printf 'IVS_CTRL_NOT_A_CONTROL NOT_A_CONTROL keypad\n' >> "$tmp/labels-orphan.ids"
  for _dj_limb in bad drop0 drop1 labels-missing labels-orphan; do
    case $_dj_limb in
      bad) _dj_orig="$_dj_src"; _dj_copy="$tmp/descriptors-bad.out"; _dj_reason='device/index/id' ;;
      drop0) _dj_orig="$_dj_src"; _dj_copy="$tmp/descriptors-drop0.out"; _dj_reason='has no descriptor' ;;
      drop1) _dj_orig="$_dj_src"; _dj_copy="$tmp/descriptors-drop1.out"; _dj_reason='has no descriptor' ;;
      labels-missing) _dj_orig="$_desc_labels"; _dj_copy="$tmp/labels-missing.ids"; _dj_reason='has no label row for' ;;
      labels-orphan) _dj_orig="$_desc_labels"; _dj_copy="$tmp/labels-orphan.ids"; _dj_reason='does not map' ;;
    esac
    _dj_lo=$(grep -c . "$_dj_orig"); _dj_lc=$(grep -c . "$_dj_copy")
    case $_dj_limb in
      bad) _dj_want=$_dj_lo ;;
      drop0|drop1|labels-missing) _dj_want=$((${_dj_lo:-0} - 1)) ;;
      labels-orphan) _dj_want=$((${_dj_lo:-0} + 1)) ;;
    esac
    if cmp -s "$_dj_orig" "$_dj_copy" || [ "$_dj_lc" -ne "$_dj_want" ]; then
      ok=0; why libretro-descriptors "the $_dj_limb mutation did not change what it names, so the limb would compare nothing"
      cat "$tmp/why" >> "$tmp/descriptors-judge.limb.why"; : > "$tmp/why"
      continue
    fi
    : > "$tmp/why"
    case $_dj_limb in
      labels-*) self_control_run libretro-descriptors libretro-descriptors check_descriptors "$_dj_src" "$input_table" "$_dj_copy" "$_op_pin" "$desc_header" ;;
      *) self_control_run libretro-descriptors libretro-descriptors check_descriptors "$_dj_copy" "$input_table" "$_desc_labels" "$_op_pin" "$desc_header" ;;
    esac
    if [ "$_sc" = ok ] && ! grep -q "$_dj_reason" "$tmp/why"; then
      _sc=wrong-reason
      why libretro-descriptors "the $_dj_limb limb was refused without naming \"$_dj_reason\""
    fi
    if [ "$_sc" != ok ]; then
      ok=0; cat "$tmp/why" >> "$tmp/descriptors-judge.limb.why"
    else
      case $_dj_limb in
        bad) _dj_bad=1 ;;
        drop0) _dj_drop=1 ;;
        drop1) _dj_drop1=1 ;;
        labels-missing) _dj_lmiss=1 ;;
        labels-orphan) _dj_lorph=1 ;;
      esac
    fi
  done
  : > "$tmp/why"
  cat "$tmp/descriptors-judge.limb.why" > "$tmp/why"
  if [ "$ok" -eq 1 ]; then
    descriptors_judge_token="# -- libretro-descriptors-judge limbs=5 bad-id=$_dj_bad dropped=$_dj_drop dropped-port1=$_dj_drop1 labels-missing=$_dj_lmiss labels-orphan=$_dj_lorph"
  fi
fi
result runner-process.judge.libretro-descriptors
[ -z "$descriptors_judge_token" ] || printf '%s\n' "$descriptors_judge_token" >> "$tmp/results"

# ---- The ES-DE fragment's judge (plan 64-02, ESDE-01, T-64-06) --------------------------------
# runner-process.judge.esde-install: the fragment checker's stand-in, with FOUR limbs, each driven
# through the SAME tools/check/esde-fragment.sh the accept case runs and each declaring its COMPLETE
# finding-token set, so a rejection for a second, unrelated reason is judge-wrong-reason and a
# stand-in that cannot fail is a finding rather than a pass. Every limb works on a scratch copy of
# the committed fragment, so the contract the gate judges is never mutated, and every limb refuses
# ITSELF by name when its mutation would change nothing (a scratch copy byte-identical to the
# committed fragment). One result line, not four: the four limbs are one mechanism.
#   limb 1 - the extension filter moved to a different word; declared set exactly
#            esde-fragment-extension.
#   limb 2 - the core stem moved; declared set exactly esde-fragment-core.
#   limb 3 - a balanced, well-formed foreign system block appended inside the wrapper; declared set
#            exactly esde-fragment-foreign. The block names a system the pin does not carry, so the
#            name, extension and core substrings of the committed block stay present.
#   limb 4 - the <systemList> wrapper deleted while the block and its tokens stay; declared set
#            exactly esde-fragment-shape (the checker must refuse no wrapper).
check_esde_fragment() {
  _ef_out="$tmp/runs/esde-fragment-judge.out"
  if sh "$root/tools/check/esde-fragment.sh" "$1" "$root/data/expected/esde-fragment.ids" > "$_ef_out" 2>&1; then
    return 0
  fi
  while IFS= read -r _l; do
    _t=$(printf '%s\n' "$_l" | sed -n 's/^-- FAIL \(esde-fragment-[a-z-]*\):.*/\1/p')
    [ -n "$_t" ] || continue
    why "$_t" "${_l#-- FAIL }"
  done < "$_ef_out"
  return 1
}

: > "$tmp/why"
ok=1
ef_judge_token=
_ef_base="$root/host/libretro/es_systems.xml"
_ef_check="$root/tools/check/esde-fragment.sh"
_ef_ids="$root/data/expected/esde-fragment.ids"
if [ ! -f "$_ef_base" ] || [ ! -f "$_ef_check" ] || [ ! -f "$_ef_ids" ]; then
  ok=0; why esde-fragment-shape 'the committed fragment, checker or pin is missing, so no limb can run'
else
  cp "$tmp/why" "$tmp/esde-judge.accept.why"
  : > "$tmp/esde-judge.limb.why"
  _el_limbs=0
  _el_ext=0
  _el_core=0
  _el_foreign=0
  _el_wrapper=0
  # Limb 1: the extension filter moved to a different word.
  sed 's/\.ivsc/.rom/' "$_ef_base" > "$tmp/esde-ext.xml"
  if cmp -s "$_ef_base" "$tmp/esde-ext.xml"; then
    ok=0; why esde-fragment-extension 'the extension mutation changed nothing, so the limb would compare nothing'
  else
    : > "$tmp/why"
    self_control_run esde-extension esde-fragment-extension check_esde_fragment "$tmp/esde-ext.xml"
    if [ "$_sc" = ok ]; then
      _el_limbs=$((_el_limbs + 1)); _el_ext=1
    else
      ok=0; cat "$tmp/why" >> "$tmp/esde-judge.limb.why"
    fi
  fi
  # Limb 2: the core stem moved.
  sed 's/ivs_retro_libretro\.so/othercore_libretro.so/' "$_ef_base" > "$tmp/esde-core.xml"
  if cmp -s "$_ef_base" "$tmp/esde-core.xml"; then
    ok=0; why esde-fragment-core 'the core mutation changed nothing, so the limb would compare nothing'
  else
    : > "$tmp/why"
    self_control_run esde-core esde-fragment-core check_esde_fragment "$tmp/esde-core.xml"
    if [ "$_sc" = ok ]; then
      _el_limbs=$((_el_limbs + 1)); _el_core=1
    else
      ok=0; cat "$tmp/why" >> "$tmp/esde-judge.limb.why"
    fi
  fi
  # Limb 3: a balanced foreign block appended inside the wrapper.
  awk '{ if ($0 ~ /<\/systemList>/) { print "  <system>"; print "    <name>other</name>"; print "    <extension>.xyz</extension>"; print "  </system>" } print }' \
    "$_ef_base" > "$tmp/esde-foreign.xml"
  if cmp -s "$_ef_base" "$tmp/esde-foreign.xml"; then
    ok=0; why esde-fragment-foreign 'the foreign-block mutation changed nothing, so the limb would compare nothing'
  else
    : > "$tmp/why"
    self_control_run esde-foreign esde-fragment-foreign check_esde_fragment "$tmp/esde-foreign.xml"
    if [ "$_sc" = ok ]; then
      _el_limbs=$((_el_limbs + 1)); _el_foreign=1
    else
      ok=0; cat "$tmp/why" >> "$tmp/esde-judge.limb.why"
    fi
  fi
  # Limb 4: the <systemList> wrapper deleted; the block and its tokens stay.
  sed '/systemList/d' "$_ef_base" > "$tmp/esde-nowrap.xml"
  if cmp -s "$_ef_base" "$tmp/esde-nowrap.xml"; then
    ok=0; why esde-fragment-shape 'the wrapper-deletion mutation changed nothing, so the limb would compare nothing'
  else
    : > "$tmp/why"
    self_control_run esde-nowrapper esde-fragment-shape check_esde_fragment "$tmp/esde-nowrap.xml"
    if [ "$_sc" = ok ]; then
      _el_limbs=$((_el_limbs + 1)); _el_wrapper=1
    else
      ok=0; cat "$tmp/why" >> "$tmp/esde-judge.limb.why"
    fi
  fi
  cat "$tmp/esde-judge.accept.why" > "$tmp/why"
  cat "$tmp/esde-judge.limb.why" >> "$tmp/why"
  if [ "$ok" -eq 1 ]; then
    ef_judge_token="# -- esde-fragment-judge limbs=$_el_limbs extension=$_el_ext core=$_el_core foreign=$_el_foreign wrapper=$_el_wrapper"
  fi
fi
result runner-process.judge.esde-install
[ -z "$ef_judge_token" ] || printf '%s\n' "$ef_judge_token" >> "$tmp/results"

# ---- The ES-DE installer (plan 64-02, ESDE-02, T-64-03, T-64-04, T-64-05) ---------------------
# legacy_body <script>: prints the bytes between the `cat <<'IVS_LEGACY_END'` line and the
# `IVS_LEGACY_END` line. The same extractor is the fixture source for the shim limbs and the subject
# of the pinned-digest guard, so a one-byte drift in either shipped copy is a finding by name.
legacy_body() {
  awk -v open="IVS_LEGACY_END" '
    index($0, "cat <<") > 0 && index($0, open) > 0 { f = 1; next }
    f && $0 == open { f = 0; exit }
    f { print }
  ' "$1"
}
# check_esde_install <installer> <asset> <home>: the liveness and idempotence check shared by the
# accept case and its no-op stand-in. It runs the installer twice against a fresh <home>, compares
# the two sorted file sets and each file with a saved copy by cmp -s, and refuses by name when
# files=<n> is absent or 0 (esde-install-files) or the two invocations differ (esde-install-set).
# It never uses sha256sum, xmllint, realpath, diff -r or the host HOME.
check_esde_install() {
  _ei_inst=$1
  _ei_asset=$2
  _ei_home=$3
  _ei_ok=1
  mkdir -p "$_ei_home" || { why esde-install-files "cannot create $_ei_home"; return 1; }
  if ! HOME=$_ei_home sh "$_ei_inst" --from "$_ei_asset" --retroarch-dir "$_ei_home/ra" --esde-dir "$_ei_home/esde" \
    > "$tmp/runs/esde-install-1.out" 2>&1; then
    why esde-install-files "the first installer invocation failed: $(sed -n '1p' "$tmp/runs/esde-install-1.out")"
    return 1
  fi
  find "$_ei_home" -type f | sort > "$tmp/esde.set1"
  rm -rf "$tmp/esde.saved"
  mkdir -p "$tmp/esde.saved"
  while IFS= read -r _f; do
    _rel=${_f#"$_ei_home"/}
    mkdir -p "$tmp/esde.saved/$(dirname "$_rel")" 2> /dev/null || :
    cp "$_f" "$tmp/esde.saved/$_rel"
  done < "$tmp/esde.set1"
  if ! HOME=$_ei_home sh "$_ei_inst" --from "$_ei_asset" --retroarch-dir "$_ei_home/ra" --esde-dir "$_ei_home/esde" \
    > "$tmp/runs/esde-install-2.out" 2>&1; then
    why esde-install-files "the second installer invocation failed: $(sed -n '1p' "$tmp/runs/esde-install-2.out")"
    return 1
  fi
  find "$_ei_home" -type f | sort > "$tmp/esde.set2"
  if ! cmp -s "$tmp/esde.set1" "$tmp/esde.set2"; then
    why esde-install-set 'the two invocations left different file sets'
    _ei_ok=0
  fi
  while IFS= read -r _f; do
    _rel=${_f#"$_ei_home"/}
    if ! cmp -s "$_f" "$tmp/esde.saved/$_rel"; then
      why esde-install-set "the second invocation changed $_rel"
      _ei_ok=0
    fi
  done < "$tmp/esde.set1"
  if ! grep -q '^files=[1-9][0-9]*$' "$tmp/runs/esde-install-1.out"; then
    why esde-install-files 'files=<n> was absent or 0'
    _ei_ok=0
  fi
  [ "$_ei_ok" -eq 1 ]
}

# runner-process.esde.install: the fragment shape through the SAME checker the judge drives, then
# the installer against a scratch HOME built from the committed bytes. The installer is run twice
# and must leave a byte-identical file set; the module lands in cores/, the .info in info/ and the
# fragment in the custom-systems directory; --dry-run writes nothing and prints a would-line;
# --uninstall strips only the intellivision block, keeps a foreign block and its file, and removes a
# fully owned fragment; each refusal is asserted by name. A static denylist scan proves the installer
# names no privilege, network or foreign-tool command. The no-op limb in the same commit proves the
# liveness guard can fail: a stand-in that writes nothing and reports files=0 is refused as
# esde-install-files through the same helper. The legacy-shim limbs (plan 100-03) drive the fixed
# core-level candidate in scratch HOMEs: a byte-identical table is reported (or migrated with a
# verified backup), a customized one is legacy-unrecognized at exit 0 and left untouched, and a
# symlink, directory, FIFO, unreadable file, existing backup, failed backup comparison and failed
# delete are each refused by name at exit 2.
: > "$tmp/why"
ok=1
_esde_src="$root/host/libretro/es_systems.xml"
_esde_inst="$root/host/libretro/install.sh"
_esde_check="$root/tools/check/esde-fragment.sh"
_esde_ids="$root/data/expected/esde-fragment.ids"
if [ ! -f "$_esde_src" ] || [ ! -f "$_esde_inst" ] || [ ! -f "$_esde_check" ] || [ ! -f "$_esde_ids" ]; then
  ok=0; why esde-install-source 'the committed fragment, installer, checker or pin is missing'
else
  # (a) the fragment through the shared checker.
  if ! sh "$_esde_check" "$_esde_src" "$_esde_ids" > "$tmp/runs/esde-shape.out" 2>&1; then
    ok=0
    while IFS= read -r _l; do
      _t=$(printf '%s\n' "$_l" | sed -n 's/^-- FAIL \(esde-fragment-[a-z-]*\):.*/\1/p')
      [ -n "$_t" ] || continue
      why "$_t" "${_l#-- FAIL }"
    done < "$tmp/runs/esde-shape.out"
  fi
  # (b) a scratch asset built from the committed bytes.
  _esde_asset="$tmp/esde-asset"
  rm -rf "$_esde_asset"
  mkdir -p "$_esde_asset"
  cp "$_esde_src" "$_esde_asset/es_systems.xml"
  cp "$_esde_inst" "$_esde_asset/install.sh"
  printf 'fake-module\n' > "$_esde_asset/ivs_retro_libretro.so"
  printf 'display_name = "ivs"\n' > "$_esde_asset/ivs_retro_libretro.info"
  # (c) two invocations against a fresh HOME, then placement.
  rm -rf "$tmp/esde-home"
  if ! check_esde_install "$_esde_asset/install.sh" "$_esde_asset" "$tmp/esde-home"; then
    ok=0
  else
    [ -f "$tmp/esde-home/ra/cores/ivs_retro_libretro.so" ] \
      || { ok=0; why esde-install-placement 'the module did not land in cores/'; }
    [ -f "$tmp/esde-home/ra/info/ivs_retro_libretro.info" ] \
      || { ok=0; why esde-install-placement 'the .info did not land in info/'; }
    [ -f "$tmp/esde-home/esde/es_systems.xml" ] \
      || { ok=0; why esde-install-placement 'the fragment did not land in the custom-systems directory'; }
  fi
  # (d) --dry-run writes nothing and prints a would-line on a fresh HOME.
  _esde_dry="$tmp/esde-dry-home"
  rm -rf "$_esde_dry"
  mkdir -p "$_esde_dry"
  if HOME=$_esde_dry sh "$_esde_asset/install.sh" --from "$_esde_asset" \
    --retroarch-dir "$_esde_dry/ra" --esde-dir "$_esde_dry/esde" --dry-run > "$tmp/runs/esde-dry.out" 2>&1; then
    if [ -n "$(find "$_esde_dry" -type f 2> /dev/null)" ]; then
      ok=0; why esde-install-dry 'the dry run wrote a file'
    fi
    grep -q '^would write ' "$tmp/runs/esde-dry.out" \
      || { ok=0; why esde-install-dry 'the dry run printed no would-write line'; }
  else
    ok=0; why esde-install-dry 'the dry run failed'
  fi
  # (e) --uninstall: a foreign block is preserved and its file kept; a fully owned fragment is removed.
  _esde_fr="$tmp/esde-home/esde/es_systems.xml"
  if [ -f "$_esde_fr" ]; then
    awk '{ if ($0 ~ /<\/systemList>/) { print "  <system>"; print "    <name>other</name>"; print "    <path>%ROMPATH%/other</path>"; print "    <extension>.zzz</extension>"; print "  </system>" } print }' \
      "$_esde_fr" > "$tmp/esde-with-foreign.xml"
    cp "$tmp/esde-with-foreign.xml" "$_esde_fr"
    if HOME=$tmp/esde-home sh "$_esde_asset/install.sh" --from "$_esde_asset" \
      --retroarch-dir "$tmp/esde-home/ra" --esde-dir "$tmp/esde-home/esde" > "$tmp/runs/esde-foreign-run.out" 2>&1; then
      [ "$(grep -c '<name>other</name>' "$_esde_fr")" -eq 1 ] \
        || { ok=0; why esde-install-foreign 'the foreign block was not preserved'; }
      [ "$(grep -c '<name>intellivision</name>' "$_esde_fr")" -eq 1 ] \
        || { ok=0; why esde-install-foreign 'the intellivision block is not exactly one'; }
    else
      ok=0; why esde-install-foreign 'the installer refused a tree holding a foreign block'
    fi
    if HOME=$tmp/esde-home sh "$_esde_asset/install.sh" --from "$_esde_asset" \
      --retroarch-dir "$tmp/esde-home/ra" --esde-dir "$tmp/esde-home/esde" --uninstall > "$tmp/runs/esde-uninstall.out" 2>&1; then
      [ -f "$_esde_fr" ] || { ok=0; why esde-install-uninstall 'the file was removed while a foreign block remained'; }
      grep -q '<name>other</name>' "$_esde_fr" 2> /dev/null \
        || { ok=0; why esde-install-uninstall 'the foreign block was removed'; }
      if grep -q '<name>intellivision</name>' "$_esde_fr" 2> /dev/null; then
        ok=0; why esde-install-uninstall 'the intellivision block was not stripped'
      fi
      [ ! -f "$tmp/esde-home/ra/cores/ivs_retro_libretro.so" ] \
        || { ok=0; why esde-install-uninstall 'the module was not removed'; }
      [ ! -f "$tmp/esde-home/ra/info/ivs_retro_libretro.info" ] \
        || { ok=0; why esde-install-uninstall 'the .info was not removed'; }
    else
      ok=0; why esde-install-uninstall 'the uninstall failed on a tree holding a foreign block'
    fi
  else
    ok=0; why esde-install-uninstall 'no installed fragment to uninstall'
  fi
  _esde_un="$tmp/esde-un-home"
  rm -rf "$_esde_un"
  mkdir -p "$_esde_un"
  if HOME=$_esde_un sh "$_esde_asset/install.sh" --from "$_esde_asset" \
      --retroarch-dir "$_esde_un/ra" --esde-dir "$_esde_un/esde" > /dev/null 2>&1 \
    && HOME=$_esde_un sh "$_esde_asset/install.sh" --from "$_esde_asset" \
      --retroarch-dir "$_esde_un/ra" --esde-dir "$_esde_un/esde" --uninstall > "$tmp/runs/esde-un-owned.out" 2>&1; then
    [ ! -e "$_esde_un/esde/es_systems.xml" ] \
      || { ok=0; why esde-install-uninstall 'a fully owned fragment was not removed'; }
  else
    ok=0; why esde-install-uninstall 'the fully owned install or uninstall failed'
  fi
  # (f) refusals by name.
  _r=0
  ( unset HOME; sh "$_esde_asset/install.sh" --from "$_esde_asset" ) > "$tmp/runs/esde-nohome.out" 2>&1 || _r=$?
  if [ "$_r" -ne 2 ] || ! grep -q 'HOME is unset or empty' "$tmp/runs/esde-nohome.out"; then
    ok=0; why esde-install-refusal 'an unset HOME was not refused by name'
  fi
  _r=0
  HOME= sh "$_esde_asset/install.sh" --from "$_esde_asset" > "$tmp/runs/esde-emptyhome.out" 2>&1 || _r=$?
  if [ "$_r" -ne 2 ] || ! grep -q 'HOME is unset or empty' "$tmp/runs/esde-emptyhome.out"; then
    ok=0; why esde-install-refusal 'an empty HOME was not refused by name'
  fi
  _r=0
  HOME=/ sh "$_esde_asset/install.sh" --from "$_esde_asset" > "$tmp/runs/esde-roothome.out" 2>&1 || _r=$?
  if [ "$_r" -ne 2 ] || ! grep -q 'HOME is /' "$tmp/runs/esde-roothome.out"; then
    ok=0; why esde-install-refusal 'HOME=/ was not refused by name'
  fi
  _esde_ln="$tmp/esde-ln-home"
  rm -rf "$_esde_ln" "$tmp/esde-outside"
  mkdir -p "$_esde_ln" "$tmp/esde-outside"
  ln -s "$tmp/esde-outside" "$_esde_ln/esde"
  _r=0
  HOME=$_esde_ln sh "$_esde_asset/install.sh" --from "$_esde_asset" \
    --retroarch-dir "$_esde_ln/ra" --esde-dir "$_esde_ln/esde" > "$tmp/runs/esde-symlink.out" 2>&1 || _r=$?
  if [ "$_r" -ne 2 ] || ! grep -q -E 'is a symlink|outside HOME' "$tmp/runs/esde-symlink.out"; then
    ok=0; why esde-install-refusal 'a symlink escape was not refused by name'
  fi
  # (f2) the legacy-shim ladder (plan 100-03, QGT-03, T-100-05..08). One scratch HOME per limb; the
  # fixture is the installer's own embedded table, so the limb classifies exactly the bytes the script
  # carries. Detect-and-report paths must exit 0, print files=<n> and leave the candidate byte-identical;
  # every refusal is asserted by name with exit 2. The unreadable limb uses mode 000 and, when the run
  # is root (the Linux gate), a selective fake cmp that returns 2 for the candidate, because root
  # bypasses mode bits and the token must still be exercised.
  _lg_legacy="$tmp/runs/esde-legacy.rmp"
  legacy_body "$_esde_inst" > "$_lg_legacy"
  if [ ! -s "$_lg_legacy" ]; then
    ok=0; why esde-install-refusal 'the installer holds no IVS_LEGACY_END body'
  else
    _lg_real_cmp=$(command -v cmp) || _lg_real_cmp=
    _lg_real_rm=$(command -v rm) || _lg_real_rm=
    esde_shim_invoke() {
      _si_home=$1; shift
      HOME="$_si_home" sh "$_esde_asset/install.sh" --from "$_esde_asset" \
        --retroarch-dir "$_si_home/ra" --esde-dir "$_si_home/esde" "$@"
    }
    # a. byte-identical legacy candidate -> shim=refused reason=legacy-identical, exit 0, files=, unchanged.
    _lg_h="$tmp/esde-shim-identical"
    rm -rf "$_lg_h"; mkdir -p "$_lg_h/ra/config/remaps/ivs"
    cp "$_lg_legacy" "$_lg_h/ra/config/remaps/ivs/ivs.rmp"
    cp "$_lg_h/ra/config/remaps/ivs/ivs.rmp" "$tmp/runs/esde-shim-identical.saved"
    _lg_r=0
    esde_shim_invoke "$_lg_h" > "$tmp/runs/esde-shim-identical.out" 2>&1 || _lg_r=$?
    if [ "$_lg_r" -ne 0 ] || ! grep -q 'shim=refused reason=legacy-identical' "$tmp/runs/esde-shim-identical.out" \
      || ! grep -q '^files=[1-9][0-9]*$' "$tmp/runs/esde-shim-identical.out" \
      || ! cmp -s "$_lg_h/ra/config/remaps/ivs/ivs.rmp" "$tmp/runs/esde-shim-identical.saved"; then
      ok=0; why esde-install-refusal 'a byte-identical legacy candidate was not reported at exit 0 with files= and left unchanged'
    fi
    # b. a customized candidate (the legacy bytes plus one line) -> legacy-unrecognized, exit 0, unchanged.
    _lg_h="$tmp/esde-shim-custom"
    rm -rf "$_lg_h"; mkdir -p "$_lg_h/ra/config/remaps/ivs"
    cp "$_lg_legacy" "$_lg_h/ra/config/remaps/ivs/ivs.rmp"
    printf 'input_player1_btn_down = "5"\n' >> "$_lg_h/ra/config/remaps/ivs/ivs.rmp"
    cp "$_lg_h/ra/config/remaps/ivs/ivs.rmp" "$tmp/runs/esde-shim-custom.saved"
    _lg_r=0
    esde_shim_invoke "$_lg_h" > "$tmp/runs/esde-shim-custom.out" 2>&1 || _lg_r=$?
    if [ "$_lg_r" -ne 0 ] || ! grep -q 'shim=refused reason=legacy-unrecognized' "$tmp/runs/esde-shim-custom.out" \
      || ! grep -q '^files=[1-9][0-9]*$' "$tmp/runs/esde-shim-custom.out" \
      || ! cmp -s "$_lg_h/ra/config/remaps/ivs/ivs.rmp" "$tmp/runs/esde-shim-custom.saved"; then
      ok=0; why esde-install-refusal 'a customized remap was not reported legacy-unrecognized at exit 0 and left unchanged'
    fi
    # c. a symlink at the candidate -> legacy-symlink, exit 2, the link target is never touched.
    _lg_h="$tmp/esde-shim-symlink"; rm -rf "$_lg_h"; mkdir -p "$_lg_h/ra/config/remaps/ivs"
    ln -s "$tmp/esde-shim-symlink-target" "$_lg_h/ra/config/remaps/ivs/ivs.rmp"
    _lg_r=0
    esde_shim_invoke "$_lg_h" > "$tmp/runs/esde-shim-symlink.out" 2>&1 || _lg_r=$?
    if [ "$_lg_r" -ne 2 ] || ! grep -q 'legacy-symlink' "$tmp/runs/esde-shim-symlink.out"; then
      ok=0; why esde-install-refusal 'a symlink candidate was not refused legacy-symlink at exit 2'
    fi
    # d. a directory at the candidate -> legacy-is-directory, exit 2.
    _lg_h="$tmp/esde-shim-directory"; rm -rf "$_lg_h"; mkdir -p "$_lg_h/ra/config/remaps/ivs/ivs.rmp"
    _lg_r=0
    esde_shim_invoke "$_lg_h" > "$tmp/runs/esde-shim-directory.out" 2>&1 || _lg_r=$?
    if [ "$_lg_r" -ne 2 ] || ! grep -q 'legacy-is-directory' "$tmp/runs/esde-shim-directory.out"; then
      ok=0; why esde-install-refusal 'a directory candidate was not refused legacy-is-directory at exit 2'
    fi
    # e. a FIFO at the candidate -> legacy-not-regular, exit 2, and no read hangs.
    _lg_h="$tmp/esde-shim-fifo"; rm -rf "$_lg_h"; mkdir -p "$_lg_h/ra/config/remaps/ivs"
    if mkfifo "$_lg_h/ra/config/remaps/ivs/ivs.rmp" 2> /dev/null; then
      _lg_r=0
      esde_shim_invoke "$_lg_h" > "$tmp/runs/esde-shim-fifo.out" 2>&1 || _lg_r=$?
      if [ "$_lg_r" -ne 2 ] || ! grep -q 'legacy-not-regular' "$tmp/runs/esde-shim-fifo.out"; then
        ok=0; why esde-install-refusal 'a FIFO candidate was not refused legacy-not-regular at exit 2'
      fi
    else
      ok=0; why esde-install-refusal 'the FIFO candidate could not be created'
    fi
    # f. an unreadable regular file (mode 000) -> legacy-unreadable, exit 2.
    _lg_h="$tmp/esde-shim-unreadable"; rm -rf "$_lg_h"; mkdir -p "$_lg_h/ra/config/remaps/ivs"
    cp "$_lg_legacy" "$_lg_h/ra/config/remaps/ivs/ivs.rmp"; chmod 000 "$_lg_h/ra/config/remaps/ivs/ivs.rmp"
    _lg_r=0
    if [ "$(id -u)" -eq 0 ]; then
      _lg_fake="$tmp/esde-fakecmp-unreadable"
      rm -rf "$_lg_fake"; mkdir -p "$_lg_fake"
      {
        printf '#!/bin/sh\n'
        printf 'for a in "$@"; do case $a in */ivs.rmp) : > %s/used; exit 2;; esac; done\n' "$_lg_fake"
        printf 'exec %s "$@"\n' "$_lg_real_cmp"
      } > "$_lg_fake/cmp"
      chmod +x "$_lg_fake/cmp"
      ( PATH="$_lg_fake:$PATH"; export PATH; esde_shim_invoke "$_lg_h" ) > "$tmp/runs/esde-shim-unreadable.out" 2>&1 || _lg_r=$?
      if [ ! -f "$_lg_fake/used" ]; then        ok=0; why esde-install-refusal 'the unreadable limb did not use its fake cmp'
      fi
    else
      esde_shim_invoke "$_lg_h" > "$tmp/runs/esde-shim-unreadable.out" 2>&1 || _lg_r=$?
    fi
    chmod 644 "$_lg_h/ra/config/remaps/ivs/ivs.rmp"
    if [ "$_lg_r" -ne 2 ] || ! grep -q 'legacy-unreadable' "$tmp/runs/esde-shim-unreadable.out"; then
      ok=0; why esde-install-refusal 'an unreadable candidate was not refused legacy-unreadable at exit 2'
    fi
    # g. --migrate on the byte-identical candidate -> shim=migrated, verified backup, source gone.
    _lg_h="$tmp/esde-shim-migrate"; rm -rf "$_lg_h"; mkdir -p "$_lg_h/ra/config/remaps/ivs"
    cp "$_lg_legacy" "$_lg_h/ra/config/remaps/ivs/ivs.rmp"
    _lg_r=0
    esde_shim_invoke "$_lg_h" --migrate > "$tmp/runs/esde-shim-migrate.out" 2>&1 || _lg_r=$?
    if [ "$_lg_r" -ne 0 ] || ! grep -q 'shim=migrated' "$tmp/runs/esde-shim-migrate.out" \
      || [ ! -f "$_lg_h/ra/config/remaps/ivs/ivs.rmp.legacy-backup" ] \
      || ! cmp -s "$_lg_h/ra/config/remaps/ivs/ivs.rmp.legacy-backup" "$_lg_legacy" \
      || [ -e "$_lg_h/ra/config/remaps/ivs/ivs.rmp" ] \
      || ! grep -q '^files=[1-9][0-9]*$' "$tmp/runs/esde-shim-migrate.out"; then
      ok=0; why esde-install-refusal '--migrate did not report shim=migrated with a verified backup and a removed source'
    fi
    # h. --migrate with an existing backup -> legacy-backup-exists, exit 2, neither file touched.
    _lg_h="$tmp/esde-shim-backup-exists"; rm -rf "$_lg_h"; mkdir -p "$_lg_h/ra/config/remaps/ivs"
    cp "$_lg_legacy" "$_lg_h/ra/config/remaps/ivs/ivs.rmp"
    : > "$_lg_h/ra/config/remaps/ivs/ivs.rmp.legacy-backup"
    _lg_r=0
    esde_shim_invoke "$_lg_h" --migrate > "$tmp/runs/esde-shim-backup-exists.out" 2>&1 || _lg_r=$?
    if [ "$_lg_r" -ne 2 ] || ! grep -q 'legacy-backup-exists' "$tmp/runs/esde-shim-backup-exists.out" \
      || ! cmp -s "$_lg_h/ra/config/remaps/ivs/ivs.rmp" "$_lg_legacy"; then
      ok=0; why esde-install-refusal 'an existing backup was not refused legacy-backup-exists at exit 2'
    fi
    # i. --content -> legacy-no-content-argument, exit 2.
    _lg_h="$tmp/esde-shim-content"; rm -rf "$_lg_h"; mkdir -p "$_lg_h"
    _lg_r=0
    esde_shim_invoke "$_lg_h" --content anything > "$tmp/runs/esde-shim-content.out" 2>&1 || _lg_r=$?
    if [ "$_lg_r" -ne 2 ] || ! grep -q 'legacy-no-content-argument' "$tmp/runs/esde-shim-content.out"; then
      ok=0; why esde-install-refusal '--content was not refused legacy-no-content-argument at exit 2'
    fi
    # j. a selective fake cmp that fails the backup comparison -> legacy-backup-failed, exit 2, before any rm.
    _lg_h="$tmp/esde-shim-backup-failed"; rm -rf "$_lg_h"; mkdir -p "$_lg_h/ra/config/remaps/ivs"
    cp "$_lg_legacy" "$_lg_h/ra/config/remaps/ivs/ivs.rmp"
    _lg_fake="$tmp/esde-fakecmp-backup"; rm -rf "$_lg_fake"; mkdir -p "$_lg_fake"
    {
      printf '#!/bin/sh\n'
      printf 'for a in "$@"; do case $a in *.legacy-backup) : > %s/used; exit 1;; esac; done\n' "$_lg_fake"
      printf 'exec %s "$@"\n' "$_lg_real_cmp"
    } > "$_lg_fake/cmp"
    chmod +x "$_lg_fake/cmp"
    _lg_r=0
    ( PATH="$_lg_fake:$PATH"; export PATH; esde_shim_invoke "$_lg_h" --migrate ) > "$tmp/runs/esde-shim-backup-failed.out" 2>&1 || _lg_r=$?
    if [ ! -f "$_lg_fake/used" ]; then
      ok=0; why esde-install-refusal 'the legacy-backup-failed limb did not use its fake cmp'
    fi
    if [ "$_lg_r" -ne 2 ] || ! grep -q 'legacy-backup-failed' "$tmp/runs/esde-shim-backup-failed.out" \
      || ! cmp -s "$_lg_h/ra/config/remaps/ivs/ivs.rmp" "$_lg_legacy"; then
      ok=0; why esde-install-refusal 'a failed backup comparison was not refused legacy-backup-failed at exit 2'
    fi
    # k. a selective fake rm that fails the candidate delete -> legacy-delete-failed, exit 2.
    _lg_h="$tmp/esde-shim-delete-failed"; rm -rf "$_lg_h"; mkdir -p "$_lg_h/ra/config/remaps/ivs"
    cp "$_lg_legacy" "$_lg_h/ra/config/remaps/ivs/ivs.rmp"
    _lg_fake="$tmp/esde-fakerm"; rm -rf "$_lg_fake"; mkdir -p "$_lg_fake"
    {
      printf '#!/bin/sh\n'
      printf 'for a in "$@"; do case $a in *.rmp) : > %s/used; exit 1;; esac; done\n' "$_lg_fake"
      printf 'exec %s "$@"\n' "$_lg_real_rm"
    } > "$_lg_fake/rm"
    chmod +x "$_lg_fake/rm"
    _lg_r=0
    ( PATH="$_lg_fake:$PATH"; export PATH; esde_shim_invoke "$_lg_h" --migrate ) > "$tmp/runs/esde-shim-delete-failed.out" 2>&1 || _lg_r=$?
    if [ ! -f "$_lg_fake/used" ]; then
      ok=0; why esde-install-refusal 'the legacy-delete-failed limb did not use its fake rm'
    fi
    if [ "$_lg_r" -ne 2 ] || ! grep -q 'legacy-delete-failed' "$tmp/runs/esde-shim-delete-failed.out"; then
      ok=0; why esde-install-refusal 'a failed delete was not refused legacy-delete-failed at exit 2'
    fi
  fi
  # (g) static denylist.
  if grep -E -n 'sudo|curl|wget|nc |git |python|xmlstarlet|eval ' "$_esde_inst" > /dev/null; then
    ok=0; why esde-install-denylist 'the installer names a privilege, network or foreign-tool command'
  fi
  # (h) the no-op limb: a stand-in that writes nothing and reports files=0 must fail the liveness
  # guard as esde-install-files through the SAME helper. The accept findings are saved and restored.
  cp "$tmp/why" "$tmp/esde-accept.why"
  : > "$tmp/esde-noop.limb.why"
  _esde_noop="$tmp/esde-noop"
  rm -rf "$_esde_noop" "$tmp/esde-noop-home"
  mkdir -p "$_esde_noop"
  printf '#!/bin/sh\nprintf "files=0\\n"\n' > "$_esde_noop/install.sh"
  self_control_run esde-install-files esde-install-files check_esde_install \
    "$_esde_noop/install.sh" "$_esde_asset" "$tmp/esde-noop-home"
  if [ "$_sc" = ok ]; then
    :
  else
    ok=0; cat "$tmp/why" >> "$tmp/esde-noop.limb.why"
  fi
  cat "$tmp/esde-accept.why" > "$tmp/why"
  cat "$tmp/esde-noop.limb.why" >> "$tmp/why"
fi
result runner-process.esde.install

# ---- The controller remap (plan 67-02, DECK-02, T-67-04) -------------------------------------
# runner-process.libretro.remaps: the committed remap directory through tools/check/libretro-remaps.sh,
# the SAME checker the judge drives. The checker requires the surface to be exactly the two scope-named
# files, every assignment to match the pinned grammar, and every target to be a `mapped` joypad row of
# data/expected/libretro-input.ids. After it accepts, the content-stem generator is driven in a scratch
# HOME against a content path that does not exist (so the file is never opened), its `generic` output is
# compared byte for byte with the committed `.rmp`, a second run is compared for idempotence, and a
# declared-not-run profile, a `..` stem and a symlinked `ivs` remap directory are refused by name. Both `# -- libretro` lines print only
# after every limb passes, so a failing case cannot also print a passing line. The legacy-shim limbs
# (plan 100-03) drive the old generator's path, the new target and the `.opt` override in scratch HOMEs:
# a byte-identical table is reported (or migrated with a verified backup), a customized file is
# legacy-unrecognized at exit 0 and left untouched, and multiple candidates, an .opt override, a
# directory outside HOME, an asset-tree target, an existing backup, a failed backup comparison and a
# failed delete are each refused by name at exit 2.
check_remaps() {
  _rr_out="$tmp/runs/libretro-remaps-judge.out"
  if sh "$root/tools/check/libretro-remaps.sh" "$1" "$2" > "$_rr_out" 2>&1; then
    return 0
  fi
  while IFS= read -r _l; do
    _t=$(printf '%s\n' "$_l" | sed -n 's/^-- FAIL \(libretro-remaps-[a-z-]*\):.*/\1/p')
    [ -n "$_t" ] || continue
    why "$_t" "${_l#-- FAIL }"
  done < "$_rr_out"
  return 1
}

# check_remaps_shim <generator> <legacy> <home>: the ladder's must-fail check. It stages the legacy bytes
# at the NEW target path in a scratch HOME and runs <generator> with --force. A ladder-bearing generator
# prints shim=refused reason=legacy-identical and leaves the file byte-identical; a generator whose
# ladder invocation was removed overwrites it. Either an overwrite, a non-zero exit or a missing token is
# refused libretro-remaps-legacy-overwrite, the limb's complete declared token set.
check_remaps_shim() {
  _cs_gen=$1
  _cs_legacy=$2
  _cs_home=$3
  _cs_dir="$_cs_home/.var/app/org.libretro.RetroArch/config/retroarch/config/remaps/ivs"
  rm -rf "$_cs_home"
  mkdir -p "$_cs_dir" || { why libretro-remaps-legacy-overwrite "cannot create $_cs_dir"; return 1; }
  cp "$_cs_legacy" "$_cs_dir/content-x.rmp" || { why libretro-remaps-legacy-overwrite 'cannot stage the legacy candidate'; return 1; }
  HOME="$_cs_home" sh "$_cs_gen" --force --content /nonexistent/content-x.ivsc \
    > "$tmp/runs/remaps-shim-judge.out" 2>&1
  _cs_rc=$?
  if [ "$_cs_rc" -ne 0 ]; then
    why libretro-remaps-legacy-overwrite "the generator exited $_cs_rc instead of refusing the legacy candidate"
    return 1
  fi
  if ! cmp -s "$_cs_dir/content-x.rmp" "$_cs_legacy"; then
    why libretro-remaps-legacy-overwrite 'the generator overwrote the legacy candidate'
    return 1
  fi
  if ! grep -q 'shim=refused reason=legacy-identical' "$tmp/runs/remaps-shim-judge.out"; then
    why libretro-remaps-legacy-overwrite 'the generator did not name the legacy candidate'
    return 1
  fi
  return 0
}

: > "$tmp/why"
ok=1
remaps_token=
_rm_check="$root/tools/check/libretro-remaps.sh"
_rm_dir="$root/host/libretro/remap"
_rm_base="$_rm_dir/ivs-core.rmp"
_rm_gen="$_rm_dir/make-content-remap.sh"
_rm_input="$root/data/expected/libretro-input.ids"
if [ ! -f "$_rm_check" ] || [ ! -f "$_rm_base" ] || [ ! -f "$_rm_gen" ] || [ ! -f "$_rm_input" ]; then
  ok=0; why libretro-remaps-inventory-missing 'the checker, the remap directory or the input pin is missing'
else
  if ! sh "$_rm_check" "$_rm_dir" "$_rm_input" > "$tmp/runs/libretro-remaps.out" 2>&1; then
    ok=0
    while IFS= read -r _l; do
      _t=$(printf '%s\n' "$_l" | sed -n 's/^-- FAIL \(libretro-remaps-[a-z-]*\):.*/\1/p')
      [ -n "$_t" ] || continue
      why "$_t" "${_l#-- FAIL }"
    done < "$tmp/runs/libretro-remaps.out"
  else
    _rm_line=$(sed -n 's/^\(-- libretro-remaps remaps=[0-9][0-9]* targets=[0-9][0-9]*\)$/\1/p' "$tmp/runs/libretro-remaps.out" | head -n 1)
    if [ -z "$_rm_line" ]; then
      ok=0; why libretro-remaps-inventory-missing 'the checker accepted but printed no libretro-remaps pass line'
    fi
  fi
  # The embedded legacy table is duplicated in BOTH shipped scripts; each copy must hash to the pinned
  # digest, so a one-byte drift in either is a finding by name, never a skip. The digest is computed by
  # shasum or cmake -E sha256sum (never a second SHA-256 implementation).
  _rm_digest=cc3a9d95c6d1fac17b33d5a5f4ea193f2911f3340d25fc2ecbd51651bce8def7
  for _rm_src in "$root/host/libretro/install.sh" "$_rm_gen"; do
    _rm_body="$tmp/runs/legacy-body-$(basename "$_rm_src")"
    legacy_body "$_rm_src" > "$_rm_body"
    if [ ! -s "$_rm_body" ]; then
      ok=0; why libretro-remaps-legacy-bytes "$_rm_src holds no IVS_LEGACY_END body"
      continue
    fi
    if command -v shasum > /dev/null 2>&1; then
      _rm_hash=$(shasum -a 256 "$_rm_body" | awk '{ print $1 }')
    else
      _rm_hash=$(cmake -E sha256sum "$_rm_body" | awk '{ print $1 }')
    fi
    if [ "$_rm_hash" != "$_rm_digest" ]; then
      ok=0; why libretro-remaps-legacy-bytes "$_rm_src body hashes to $_rm_hash, expected $_rm_digest"
    fi
  done
  # The generator limbs: a scratch HOME, a content path that does not exist, one write, a second
  # identical run, and the refusals by name.
  _rm_home="$tmp/remaps-home"
  rm -rf "$_rm_home"
  mkdir -p "$_rm_home" || { ok=0; why libretro-remaps-generator "cannot create $_rm_home"; }
  _rm_out="$_rm_home/.var/app/org.libretro.RetroArch/config/retroarch/config/remaps/ivs/content-a.rmp"
  _rm_ref=0
  if HOME="$_rm_home" sh "$_rm_gen" --content /nonexistent/content-a.ivsc > "$tmp/runs/remaps-gen-1.out" 2>&1; then
    if [ ! -f "$_rm_out" ] || ! cmp -s "$_rm_out" "$_rm_base"; then
      ok=0; why libretro-remaps-generator 'the generic output is not byte-identical to the committed .rmp'
    fi
    _rm_gen_targets=$(grep -c '^input_player1_btn_' "$_rm_out" 2> /dev/null || printf '0')
    if [ "$_rm_gen_targets" -ne 15 ]; then
      ok=0; why libretro-remaps-generator "the generic output holds $_rm_gen_targets assignment(s), expected 15"
    fi
    cp "$_rm_out" "$tmp/runs/remaps-gen-saved.rmp" || ok=0
    if ! HOME="$_rm_home" sh "$_rm_gen" --content /nonexistent/content-a.ivsc > "$tmp/runs/remaps-gen-2.out" 2>&1; then
      ok=0; why libretro-remaps-generator 'the second identical invocation failed'
    elif ! cmp -s "$_rm_out" "$tmp/runs/remaps-gen-saved.rmp"; then
      ok=0; why libretro-remaps-generator 'the second identical invocation changed the file'
    fi
  else
    ok=0; why libretro-remaps-generator 'the generator failed against a content path that does not exist'
  fi
  # profile-a is active (plan 101-04): one invocation writes the pair: the `.rmp` first, then the
  # 106-byte `.opt`; a second is a no-op, the dry run previews both and writes nothing, and the
  # generated `.opt` is held to the mapping pin by the same checker the guest-readback case uses. A
  # dedicated scratch HOME keeps the mapping checker's config/ivs holding exactly one `.opt`.
  _rm_pa_home="$tmp/remaps-pa-home"
  rm -rf "$_rm_pa_home"; mkdir -p "$_rm_pa_home" || { ok=0; why libretro-remaps-generator "cannot create $_rm_pa_home"; }
  _rm_pa_ra="$_rm_pa_home/.var/app/org.libretro.RetroArch/config/retroarch"
  _rm_pa_rmp="$_rm_pa_ra/config/remaps/ivs/content-pa.rmp"
  _rm_pa_opt="$_rm_pa_ra/config/ivs/content-pa.opt"
  _r=0
  HOME="$_rm_pa_home" sh "$_rm_gen" --profile profile-a --content /nonexistent/content-pa.ivsc > "$tmp/runs/remaps-pa.out" 2>&1 || _r=$?
  if [ "$_r" -ne 0 ]; then
    ok=0; why libretro-remaps-generator "profile-a exited $_r instead of writing the pair"
  else
    if [ ! -f "$_rm_pa_rmp" ] || ! cmp -s "$_rm_pa_rmp" "$_rm_base"; then
      ok=0; why libretro-remaps-generator 'the profile-a .rmp is not byte-identical to the committed .rmp'
    fi
    _rm_pa_bytes=$(wc -c < "$_rm_pa_opt" 2> /dev/null | tr -d ' ')
    if [ "$_rm_pa_bytes" != "106" ]; then
      ok=0; why libretro-remaps-generator "the profile-a .opt is $_rm_pa_bytes byte(s), expected 106"
    fi
    if ! printf 'ivs_start_button = "enter"\nivs_disc_mode = "16-way"\nivs_disc_deadzone = "8192"\nivs_dpad_first = "enabled"\n' | cmp -s - "$_rm_pa_opt"; then
      ok=0; why libretro-remaps-generator 'the profile-a .opt does not equal the four pinned lines'
    fi
    if ! grep -q '^opt=.*content-pa\.opt$' "$tmp/runs/remaps-pa.out" || ! grep -q '^opt-bytes=106$' "$tmp/runs/remaps-pa.out"; then
      ok=0; why libretro-remaps-generator 'the profile-a run did not print opt= and opt-bytes=106'
    fi
    cp "$_rm_pa_opt" "$tmp/runs/remaps-pa-opt.saved" || ok=0
    cp "$_rm_pa_rmp" "$tmp/runs/remaps-pa-rmp.saved" || ok=0
    if ! HOME="$_rm_pa_home" sh "$_rm_gen" --profile profile-a --content /nonexistent/content-pa.ivsc > "$tmp/runs/remaps-pa-2.out" 2>&1; then
      ok=0; why libretro-remaps-generator 'the second profile-a invocation failed'
    elif ! cmp -s "$_rm_pa_opt" "$tmp/runs/remaps-pa-opt.saved"; then
      ok=0; why libretro-remaps-generator 'the second profile-a invocation changed the .opt'
    fi
    # The dry run previews both halves and writes nothing (both files unchanged).
    _r=0
    HOME="$_rm_pa_home" sh "$_rm_gen" --profile profile-a --content /nonexistent/content-pa.ivsc --dry-run > "$tmp/runs/remaps-pa-dry.out" 2>&1 || _r=$?
    if [ "$_r" -ne 0 ] || ! grep -q '^opt=' "$tmp/runs/remaps-pa-dry.out" || ! grep -q '^opt-bytes=106$' "$tmp/runs/remaps-pa-dry.out" \
      || ! cmp -s "$_rm_pa_opt" "$tmp/runs/remaps-pa-opt.saved" || ! cmp -s "$_rm_pa_rmp" "$tmp/runs/remaps-pa-rmp.saved"; then
      ok=0; why libretro-remaps-generator 'the profile-a dry run did not preview opt= and opt-bytes=106 and write nothing'
    fi
    # The generated `.opt` is the mapping pin's own bytes, held by the same checker the guest-readback
    # case uses. The three pins are assigned here from the remaps case's own paths, never the later case's
    # `_gr_*` globals.
    _rm_map="$root/data/expected/mapping-profiles.ids"
    _rm_opt_pin="$root/data/expected/libretro-options.ids"
    if [ ! -f "$_rm_map" ] || [ ! -f "$_rm_opt_pin" ]; then
      ok=0; why libretro-remaps-generator 'the mapping pin or the options pin is missing, so the .opt cannot be held to the pin'
    elif check_mapping_profiles "$_rm_map" "$_rm_opt_pin" "$_rm_input" "$_rm_pa_ra"; then
      _rm_mp_line=$(sed -n 's/^\(-- libretro-mapping profiles=[0-9][0-9]* lanes=[0-9][0-9]* rows=[0-9][0-9]* keys=[0-9][0-9]* mapping=pin mechanism=option+remap\)$/\1/p' "$tmp/runs/libretro-mapping-check.out" | head -n 1)
      if [ -z "$_rm_mp_line" ]; then
        ok=0; why libretro-remaps-generator 'the mapping checker accepted but printed no libretro-mapping pass line'
      fi
    else
      ok=0
    fi
  fi
  # A generic run in a fresh HOME keeps today's `.rmp`-only behaviour: no config/ivs directory, no opt= line.
  _rm_g_home="$tmp/remaps-generic-home"; rm -rf "$_rm_g_home"; mkdir -p "$_rm_g_home"
  _r=0
  HOME="$_rm_g_home" sh "$_rm_gen" --profile generic --content /nonexistent/content-g.ivsc > "$tmp/runs/remaps-generic.out" 2>&1 || _r=$?
  if [ "$_r" -ne 0 ] || [ -d "$_rm_g_home/.var/app/org.libretro.RetroArch/config/retroarch/config/ivs" ] \
    || grep -q '^opt=' "$tmp/runs/remaps-generic.out"; then
    ok=0; why libretro-remaps-generator 'a generic run created a config/ivs directory or printed an opt= line'
  fi
  _r=0
  HOME="$_rm_home" sh "$_rm_gen" --content '/tmp/..' > "$tmp/runs/remaps-dot.out" 2>&1 || _r=$?
  if [ "$_r" -ne 2 ] || ! grep -q 'content-stem' "$tmp/runs/remaps-dot.out"; then
    ok=0; why libretro-remaps-generator 'a .. stem was not refused by name'
  else
    _rm_ref=$((_rm_ref + 1))
  fi
  # A second scratch HOME whose `ivs` remap directory is a symlink: refused, and nothing lands behind it.
  _rm_link_home="$tmp/remaps-link-home"
  _rm_link_dest="$tmp/remaps-link-dest"
  _rm_link_dir="$_rm_link_home/.var/app/org.libretro.RetroArch/config/retroarch/config/remaps"
  rm -rf "$_rm_link_home" "$_rm_link_dest"
  if ! mkdir -p "$_rm_link_dir" "$_rm_link_dest" || ! ln -s "$_rm_link_dest" "$_rm_link_dir/ivs"; then
    ok=0; why libretro-remaps-generator 'the symlinked ivs directory could not be prepared'
  fi
  _r=0
  HOME="$_rm_link_home" sh "$_rm_gen" --content /nonexistent/content-a.ivsc > "$tmp/runs/remaps-link.out" 2>&1 || _r=$?
  if [ "$_r" -ne 2 ] || ! grep -q 'remap directory is a symlink' "$tmp/runs/remaps-link.out" ||
    [ -e "$_rm_link_dest/content-a.rmp" ]; then
    ok=0; why libretro-remaps-generator 'a symlinked ivs directory was not refused by name'
  else
    _rm_ref=$((_rm_ref + 1))
  fi
  # An unrecognized file at the NEW target is left untouched at exit 0 (legacy-unrecognized), never dying
  # target-exists-differs and never overwritten, even under --force. A file byte-identical to the generated
  # table is the idempotent no-op (proved by the accept case's second run); a differing file is this case.
  _rm_diff_dir="$_rm_home/.var/app/org.libretro.RetroArch/config/retroarch/config/remaps/ivs"
  _rm_diff="$_rm_diff_dir/content-b.rmp"
  printf '# a remap saved from the frontend\ninput_player1_btn_b = "5"\n' > "$_rm_diff"
  cp "$_rm_diff" "$tmp/runs/remaps-diff-saved.rmp" || ok=0
  _r=0
  HOME="$_rm_home" sh "$_rm_gen" --content /nonexistent/content-b.ivsc > "$tmp/runs/remaps-diff.out" 2>&1 || _r=$?
  if [ "$_r" -ne 0 ] || ! grep -q 'shim=refused reason=legacy-unrecognized' "$tmp/runs/remaps-diff.out" ||
    ! cmp -s "$_rm_diff" "$tmp/runs/remaps-diff-saved.rmp"; then
    ok=0; why libretro-remaps-generator 'an unrecognized new-target remap was not left untouched at exit 0'
  fi
  _r=0
  HOME="$_rm_home" sh "$_rm_gen" --force --content /nonexistent/content-b.ivsc > "$tmp/runs/remaps-force.out" 2>&1 || _r=$?
  if [ "$_r" -ne 0 ] || ! grep -q 'shim=refused reason=legacy-unrecognized' "$tmp/runs/remaps-force.out" ||
    ! cmp -s "$_rm_diff" "$tmp/runs/remaps-diff-saved.rmp"; then
    ok=0; why libretro-remaps-generator 'the --force run overwrote an unrecognized new-target remap'
  fi
  if [ -n "$(find "$_rm_diff_dir" -name '.ivs-remap.*' 2> /dev/null)" ]; then
    ok=0; why libretro-remaps-generator 'the write left a temporary file behind'
  fi
  # A symlinked config or remaps component is refused by name, and nothing lands behind it.
  for _rm_comp in config remaps; do
    _rm_c_home="$tmp/remaps-$_rm_comp-home"
    _rm_c_dest="$tmp/remaps-$_rm_comp-dest"
    _rm_c_ra="$_rm_c_home/.var/app/org.libretro.RetroArch/config/retroarch"
    rm -rf "$_rm_c_home" "$_rm_c_dest"
    if [ "$_rm_comp" = config ]; then
      _rm_c_parent="$_rm_c_ra"
    else
      _rm_c_parent="$_rm_c_ra/config"
    fi
    if ! mkdir -p "$_rm_c_parent" "$_rm_c_dest" || ! ln -s "$_rm_c_dest" "$_rm_c_parent/$_rm_comp"; then
      ok=0; why libretro-remaps-generator "the symlinked $_rm_comp directory could not be prepared"
      continue
    fi
    _r=0
    HOME="$_rm_c_home" sh "$_rm_gen" --content /nonexistent/content-a.ivsc > "$tmp/runs/remaps-$_rm_comp.out" 2>&1 || _r=$?
    if [ "$_r" -ne 2 ] || ! grep -q "$_rm_comp directory is a symlink" "$tmp/runs/remaps-$_rm_comp.out" ||
      [ -n "$(find "$_rm_c_dest" -type f 2> /dev/null)" ]; then
      ok=0; why libretro-remaps-generator "a symlinked $_rm_comp directory was not refused by name"
    else
      _rm_ref=$((_rm_ref + 1))
    fi
  done
  # The legacy-shim ladder (plan 100-03, QGT-03, T-100-05..08): the per-content candidate paths and
  # the `.opt` override, driven in scratch HOMEs. The fixture is the generator's own embedded table, so
  # the limb classifies exactly the bytes the script carries. The ordinary generation must still write
  # the generic table when an old-path legacy file is detected or left unrecognized.
  _rm_legacy="$tmp/runs/remaps-legacy.rmp"
  legacy_body "$_rm_gen" > "$_rm_legacy"
  if [ ! -s "$_rm_legacy" ]; then
    ok=0; why libretro-remaps-generator 'the generator holds no IVS_LEGACY_END body'
  else
    _rm_real_cmp=$(command -v cmp) || _rm_real_cmp=
    _rm_real_rm=$(command -v rm) || _rm_real_rm=
    remaps_shim_invoke() {
      _rsi_home=$1; shift
      HOME="$_rsi_home" sh "$_rm_gen" "$@"
    }
    # a. a legacy file at the old generator's path -> legacy-identical, exit 0, new target written.
    _rs_h="$tmp/remaps-shim-old"; rm -rf "$_rs_h"; mkdir -p "$_rs_h/ra/remaps"
    cp "$_rm_legacy" "$_rs_h/ra/remaps/content-x.rmp"
    cp "$_rs_h/ra/remaps/content-x.rmp" "$tmp/runs/remaps-shim-old.saved"
    _rs_r=0
    remaps_shim_invoke "$_rs_h" --content /nonexistent/content-x.ivsc --retroarch-dir "$_rs_h/ra" \
      > "$tmp/runs/remaps-shim-old.out" 2>&1 || _rs_r=$?
    if [ "$_rs_r" -ne 0 ] || ! grep -q 'shim=refused reason=legacy-identical' "$tmp/runs/remaps-shim-old.out" \
      || ! cmp -s "$_rs_h/ra/config/remaps/ivs/content-x.rmp" "$_rm_base" \
      || ! cmp -s "$_rs_h/ra/remaps/content-x.rmp" "$tmp/runs/remaps-shim-old.saved"; then
      ok=0; why libretro-remaps-generator 'an old-path legacy file was not reported legacy-identical while the new target was written and the old file kept'
    fi
    # b. the same table at both the new and old paths -> legacy-multiple, exit 2, nothing written.
    _rs_h="$tmp/remaps-shim-multiple"; rm -rf "$_rs_h"
    mkdir -p "$_rs_h/ra/config/remaps/ivs" "$_rs_h/ra/remaps"
    cp "$_rm_legacy" "$_rs_h/ra/config/remaps/ivs/content-x.rmp"
    cp "$_rm_legacy" "$_rs_h/ra/remaps/content-x.rmp"
    _rs_r=0
    remaps_shim_invoke "$_rs_h" --content /nonexistent/content-x.ivsc --retroarch-dir "$_rs_h/ra" \
      > "$tmp/runs/remaps-shim-multiple.out" 2>&1 || _rs_r=$?
    if [ "$_rs_r" -ne 2 ] || ! grep -q 'legacy-multiple' "$tmp/runs/remaps-shim-multiple.out"; then
      ok=0; why libretro-remaps-generator 'two legacy candidates were not refused legacy-multiple at exit 2'
    fi
    # c. a legacy .opt (byte-identical to the embedded table) -> legacy-option-override, exit 2, unchanged.
    _rs_h="$tmp/remaps-shim-opt"; rm -rf "$_rs_h"; mkdir -p "$_rs_h/ra/config/ivs"
    cp "$_rm_legacy" "$_rs_h/ra/config/ivs/content-x.opt"
    cp "$_rs_h/ra/config/ivs/content-x.opt" "$tmp/runs/remaps-shim-opt.saved"
    _rs_r=0
    remaps_shim_invoke "$_rs_h" --content /nonexistent/content-x.ivsc --retroarch-dir "$_rs_h/ra" \
      > "$tmp/runs/remaps-shim-opt.out" 2>&1 || _rs_r=$?
    if [ "$_rs_r" -ne 2 ] || ! grep -q 'legacy-option-override' "$tmp/runs/remaps-shim-opt.out" \
      || ! cmp -s "$_rs_h/ra/config/ivs/content-x.opt" "$tmp/runs/remaps-shim-opt.saved"; then
      ok=0; why libretro-remaps-generator 'a legacy .opt was not refused legacy-option-override at exit 2 and left unchanged'
    fi
    # c2. a current-format per-content .opt -> not a legacy artifact: the companion .rmp is written and the
    #     .opt is left byte-identical, so the option+remap mechanism's own file never blocks its .rmp.
    _rs_h="$tmp/remaps-shim-opt-current"; rm -rf "$_rs_h"; mkdir -p "$_rs_h/ra/config/ivs"
    printf 'ivs_start_button = "enter"\nivs_disc_mode = "16-way"\nivs_disc_deadzone = "8192"\nivs_dpad_first = "enabled"\n' \
      > "$_rs_h/ra/config/ivs/content-x.opt"
    cp "$_rs_h/ra/config/ivs/content-x.opt" "$tmp/runs/remaps-shim-opt-current.saved"
    _rs_r=0
    remaps_shim_invoke "$_rs_h" --content /nonexistent/content-x.ivsc --retroarch-dir "$_rs_h/ra" \
      > "$tmp/runs/remaps-shim-opt-current.out" 2>&1 || _rs_r=$?
    if [ "$_rs_r" -ne 0 ] || ! cmp -s "$_rs_h/ra/config/remaps/ivs/content-x.rmp" "$_rm_base" \
      || ! cmp -s "$_rs_h/ra/config/ivs/content-x.opt" "$tmp/runs/remaps-shim-opt-current.saved"; then
      ok=0; why libretro-remaps-generator 'a current-format .opt blocked the companion .rmp write or was changed'
    fi
    # d. a customized old-path file -> legacy-unrecognized, exit 0, new target written, old file kept.
    _rs_h="$tmp/remaps-shim-custom"; rm -rf "$_rs_h"; mkdir -p "$_rs_h/ra/remaps"
    cp "$_rm_legacy" "$_rs_h/ra/remaps/content-x.rmp"
    printf 'input_player1_btn_down = "5"\n' >> "$_rs_h/ra/remaps/content-x.rmp"
    cp "$_rs_h/ra/remaps/content-x.rmp" "$tmp/runs/remaps-shim-custom.saved"
    _rs_r=0
    remaps_shim_invoke "$_rs_h" --content /nonexistent/content-x.ivsc --retroarch-dir "$_rs_h/ra" \
      > "$tmp/runs/remaps-shim-custom.out" 2>&1 || _rs_r=$?
    if [ "$_rs_r" -ne 0 ] || ! grep -q 'shim=refused reason=legacy-unrecognized' "$tmp/runs/remaps-shim-custom.out" \
      || ! cmp -s "$_rs_h/ra/config/remaps/ivs/content-x.rmp" "$_rm_base" \
      || ! cmp -s "$_rs_h/ra/remaps/content-x.rmp" "$tmp/runs/remaps-shim-custom.saved"; then
      ok=0; why libretro-remaps-generator 'a customized old-path file was not reported legacy-unrecognized at exit 0 while the new target was written and the old file kept'
    fi
    # e. a --retroarch-dir outside HOME with an old-path candidate -> legacy-outside-home, exit 2.
    _rs_h="$tmp/remaps-shim-outside-home"; _rs_out="$tmp/remaps-shim-outside"
    rm -rf "$_rs_h" "$_rs_out"; mkdir -p "$_rs_h" "$_rs_out/remaps"
    cp "$_rm_legacy" "$_rs_out/remaps/content-x.rmp"
    _rs_r=0
    remaps_shim_invoke "$_rs_h" --content /nonexistent/content-x.ivsc --retroarch-dir "$_rs_out" \
      > "$tmp/runs/remaps-shim-outside-home.out" 2>&1 || _rs_r=$?
    if [ "$_rs_r" -ne 2 ] || ! grep -q 'legacy-outside-home' "$tmp/runs/remaps-shim-outside-home.out"; then
      ok=0; why libretro-remaps-generator 'a --retroarch-dir outside HOME was not refused legacy-outside-home at exit 2'
    fi
    # f. a --retroarch-dir resolving inside the asset tree -> legacy-in-asset-tree, exit 2.
    _rs_h="$tmp/remaps-shim-asset-home"; rm -rf "$_rs_h"; mkdir -p "$_rs_h/asset/remaps"
    cp "$_rm_gen" "$_rs_h/asset/make-content-remap.sh"
    cp "$_rm_legacy" "$_rs_h/asset/remaps/content-x.rmp"
    _rs_r=0
    HOME="$_rs_h" sh "$_rs_h/asset/make-content-remap.sh" --content /nonexistent/content-x.ivsc \
      --retroarch-dir "$_rs_h/asset" > "$tmp/runs/remaps-shim-in-asset-tree.out" 2>&1 || _rs_r=$?
    if [ "$_rs_r" -ne 2 ] || ! grep -q 'legacy-in-asset-tree' "$tmp/runs/remaps-shim-in-asset-tree.out"; then
      ok=0; why libretro-remaps-generator 'a --retroarch-dir inside the asset tree was not refused legacy-in-asset-tree at exit 2'
    fi
    # g. --migrate on the new target -> shim=migrated, verified backup, new table written.
    _rs_h="$tmp/remaps-shim-migrate"; rm -rf "$_rs_h"; mkdir -p "$_rs_h/ra/config/remaps/ivs"
    cp "$_rm_legacy" "$_rs_h/ra/config/remaps/ivs/content-x.rmp"
    _rs_r=0
    remaps_shim_invoke "$_rs_h" --content /nonexistent/content-x.ivsc --retroarch-dir "$_rs_h/ra" --migrate \
      > "$tmp/runs/remaps-shim-migrate.out" 2>&1 || _rs_r=$?
    if [ "$_rs_r" -ne 0 ] || ! grep -q 'shim=migrated' "$tmp/runs/remaps-shim-migrate.out" \
      || [ ! -f "$_rs_h/ra/config/remaps/ivs/content-x.rmp.legacy-backup" ] \
      || ! cmp -s "$_rs_h/ra/config/remaps/ivs/content-x.rmp.legacy-backup" "$_rm_legacy" \
      || ! cmp -s "$_rs_h/ra/config/remaps/ivs/content-x.rmp" "$_rm_base"; then
      ok=0; why libretro-remaps-generator '--migrate did not report shim=migrated with a verified backup and the new table written'
    fi
    # h. --migrate with an existing backup -> legacy-backup-exists, exit 2.
    _rs_h="$tmp/remaps-shim-backup-exists"; rm -rf "$_rs_h"; mkdir -p "$_rs_h/ra/config/remaps/ivs"
    cp "$_rm_legacy" "$_rs_h/ra/config/remaps/ivs/content-x.rmp"
    : > "$_rs_h/ra/config/remaps/ivs/content-x.rmp.legacy-backup"
    _rs_r=0
    remaps_shim_invoke "$_rs_h" --content /nonexistent/content-x.ivsc --retroarch-dir "$_rs_h/ra" --migrate \
      > "$tmp/runs/remaps-shim-backup-exists.out" 2>&1 || _rs_r=$?
    if [ "$_rs_r" -ne 2 ] || ! grep -q 'legacy-backup-exists' "$tmp/runs/remaps-shim-backup-exists.out"; then
      ok=0; why libretro-remaps-generator 'an existing backup was not refused legacy-backup-exists at exit 2'
    fi
    # i. a selective fake cmp -> legacy-backup-failed, exit 2, before any rm.
    _rs_h="$tmp/remaps-shim-backup-failed"; rm -rf "$_rs_h"; mkdir -p "$_rs_h/ra/config/remaps/ivs"
    cp "$_rm_legacy" "$_rs_h/ra/config/remaps/ivs/content-x.rmp"
    _rs_fake="$tmp/remaps-fakecmp"; rm -rf "$_rs_fake"; mkdir -p "$_rs_fake"
    {
      printf '#!/bin/sh\n'
      printf 'for a in "$@"; do case $a in *.legacy-backup) : > %s/used; exit 1;; esac; done\n' "$_rs_fake"
      printf 'exec %s "$@"\n' "$_rm_real_cmp"
    } > "$_rs_fake/cmp"
    chmod +x "$_rs_fake/cmp"
    _rs_r=0
    ( PATH="$_rs_fake:$PATH"; export PATH; remaps_shim_invoke "$_rs_h" --content /nonexistent/content-x.ivsc --retroarch-dir "$_rs_h/ra" --migrate ) \
      > "$tmp/runs/remaps-shim-backup-failed.out" 2>&1 || _rs_r=$?
    if [ ! -f "$_rs_fake/used" ]; then
      ok=0; why libretro-remaps-generator 'the legacy-backup-failed limb did not use its fake cmp'
    fi
    if [ "$_rs_r" -ne 2 ] || ! grep -q 'legacy-backup-failed' "$tmp/runs/remaps-shim-backup-failed.out"; then
      ok=0; why libretro-remaps-generator 'a failed backup comparison was not refused legacy-backup-failed at exit 2'
    fi
    # j. a selective fake rm -> legacy-delete-failed, exit 2.
    _rs_h="$tmp/remaps-shim-delete-failed"; rm -rf "$_rs_h"; mkdir -p "$_rs_h/ra/config/remaps/ivs"
    cp "$_rm_legacy" "$_rs_h/ra/config/remaps/ivs/content-x.rmp"
    _rs_fake="$tmp/remaps-fakerm"; rm -rf "$_rs_fake"; mkdir -p "$_rs_fake"
    {
      printf '#!/bin/sh\n'
      printf 'for a in "$@"; do case $a in *.rmp) : > %s/used; exit 1;; esac; done\n' "$_rs_fake"
      printf 'exec %s "$@"\n' "$_rm_real_rm"
    } > "$_rs_fake/rm"
    chmod +x "$_rs_fake/rm"
    _rs_r=0
    ( PATH="$_rs_fake:$PATH"; export PATH; remaps_shim_invoke "$_rs_h" --content /nonexistent/content-x.ivsc --retroarch-dir "$_rs_h/ra" --migrate ) \
      > "$tmp/runs/remaps-shim-delete-failed.out" 2>&1 || _rs_r=$?
    if [ ! -f "$_rs_fake/used" ]; then
      ok=0; why libretro-remaps-generator 'the legacy-delete-failed limb did not use its fake rm'
    fi
    if [ "$_rs_r" -ne 2 ] || ! grep -q 'legacy-delete-failed' "$tmp/runs/remaps-shim-delete-failed.out"; then
      ok=0; why libretro-remaps-generator 'a failed delete was not refused legacy-delete-failed at exit 2'
    fi
  fi
  # The player's-file refusals (plan 101-04): the `.opt` half of the pair is never force-overwritten.
  # Each limb runs in its own scratch HOME and asserts exit 2, the exact token on stderr, and that the
  # file behind the path did not change. The Phase 100 ladder classifies the `.opt`'s unsafe shapes
  # (a symlinked file, a directory, a FIFO, an unreadable file, legacy bytes) BEFORE this arm, so these
  # limbs exercise only the shapes the ladder does not own.
  _rm_pa_cmp=$(command -v cmp) || _rm_pa_cmp=
  _rm_pa_invoke() { _pi_home=$1; shift; HOME="$_pi_home" sh "$_rm_gen" "$@"; }
  # k. a differing current-format .opt -> opt-exists-differs, exit 2, unchanged, and no .rmp written.
  _rs_h="$tmp/remaps-opt-differs"; rm -rf "$_rs_h"; mkdir -p "$_rs_h/ra/config/ivs"
  printf 'ivs_start_button = "enter"\nivs_disc_mode = "16-way"\nivs_disc_deadzone = "8192"\nivs_dpad_first = "disabled"\n' \
    > "$_rs_h/ra/config/ivs/content-pa.opt"
  cp "$_rs_h/ra/config/ivs/content-pa.opt" "$tmp/runs/remaps-opt-differs.saved"
  _rs_r=0
  _rm_pa_invoke "$_rs_h" --profile profile-a --content /nonexistent/content-pa.ivsc --retroarch-dir "$_rs_h/ra" \
    > "$tmp/runs/remaps-opt-differs.out" 2>&1 || _rs_r=$?
  if [ "$_rs_r" -ne 2 ] || ! grep -q 'opt-exists-differs' "$tmp/runs/remaps-opt-differs.out" \
    || ! cmp -s "$_rs_h/ra/config/ivs/content-pa.opt" "$tmp/runs/remaps-opt-differs.saved" \
    || [ -e "$_rs_h/ra/config/remaps/ivs/content-pa.rmp" ]; then
    ok=0; why libretro-remaps-generator 'a differing current-format .opt was not refused opt-exists-differs at exit 2 and left unchanged'
  else
    _rm_ref=$((_rm_ref + 1))
  fi
  # l. the same differing .opt under --force -> opt-exists-differs too: --force has no .opt escape.
  _rs_h="$tmp/remaps-opt-differs-force"; rm -rf "$_rs_h"; mkdir -p "$_rs_h/ra/config/ivs"
  printf 'ivs_start_button = "enter"\nivs_disc_mode = "16-way"\nivs_disc_deadzone = "8192"\nivs_dpad_first = "disabled"\n' \
    > "$_rs_h/ra/config/ivs/content-pa.opt"
  cp "$_rs_h/ra/config/ivs/content-pa.opt" "$tmp/runs/remaps-opt-differs-force.saved"
  _rs_r=0
  _rm_pa_invoke "$_rs_h" --profile profile-a --content /nonexistent/content-pa.ivsc --retroarch-dir "$_rs_h/ra" --force \
    > "$tmp/runs/remaps-opt-differs-force.out" 2>&1 || _rs_r=$?
  if [ "$_rs_r" -ne 2 ] || ! grep -q 'opt-exists-differs' "$tmp/runs/remaps-opt-differs-force.out" \
    || ! cmp -s "$_rs_h/ra/config/ivs/content-pa.opt" "$tmp/runs/remaps-opt-differs-force.saved"; then
    ok=0; why libretro-remaps-generator '--force overwrote or failed to refuse a differing .opt with opt-exists-differs at exit 2'
  else
    _rm_ref=$((_rm_ref + 1))
  fi
  # m. a selective fake cmp that returns 2 only for the staged .opt vs the target -> opt-unreadable.
  _rs_h="$tmp/remaps-opt-unreadable"; rm -rf "$_rs_h"; mkdir -p "$_rs_h/ra/config/ivs"
  printf 'ivs_start_button = "enter"\nivs_disc_mode = "16-way"\nivs_disc_deadzone = "8192"\nivs_dpad_first = "disabled"\n' \
    > "$_rs_h/ra/config/ivs/content-pa.opt"
  cp "$_rs_h/ra/config/ivs/content-pa.opt" "$tmp/runs/remaps-opt-unreadable.saved"
  _rs_fake="$tmp/remaps-fakecmp-opt"; rm -rf "$_rs_fake"; mkdir -p "$_rs_fake"
  {
    printf '#!/bin/sh\n'
    printf 'o=0; d=0\n'
    printf 'for a in "$@"; do case $a in */opt) o=1;; esac; case $a in *.opt) d=1;; esac; done\n'
    printf '[ "$o" = 1 ] && [ "$d" = 1 ] && { : > %s/used; exit 2; }\n' "$_rs_fake"
    printf 'exec %s "$@"\n' "$_rm_pa_cmp"
  } > "$_rs_fake/cmp"
  chmod +x "$_rs_fake/cmp"
  _rs_r=0
  ( PATH="$_rs_fake:$PATH"; export PATH; _rm_pa_invoke "$_rs_h" --profile profile-a --content /nonexistent/content-pa.ivsc --retroarch-dir "$_rs_h/ra" ) \
    > "$tmp/runs/remaps-opt-unreadable.out" 2>&1 || _rs_r=$?
  if [ ! -f "$_rs_fake/used" ]; then
    ok=0; why libretro-remaps-generator 'the opt-unreadable limb did not use its fake cmp'
  fi
  if [ "$_rs_r" -ne 2 ] || ! grep -q 'opt-unreadable' "$tmp/runs/remaps-opt-unreadable.out" \
    || ! cmp -s "$_rs_h/ra/config/ivs/content-pa.opt" "$tmp/runs/remaps-opt-unreadable.saved"; then
    ok=0; why libretro-remaps-generator 'a cmp read error was not refused opt-unreadable at exit 2 and left unchanged'
  else
    _rm_ref=$((_rm_ref + 1))
  fi
  # n. a symlinked config/ivs directory -> opt-symlink, exit 2, nothing lands behind it.
  _rs_h="$tmp/remaps-opt-symlink"; _rs_dest="$tmp/remaps-opt-symlink-dest"
  rm -rf "$_rs_h" "$_rs_dest"; mkdir -p "$_rs_h/ra/config" "$_rs_dest"
  ln -s "$_rs_dest" "$_rs_h/ra/config/ivs"
  _rs_r=0
  _rm_pa_invoke "$_rs_h" --profile profile-a --content /nonexistent/content-pa.ivsc --retroarch-dir "$_rs_h/ra" \
    > "$tmp/runs/remaps-opt-symlink.out" 2>&1 || _rs_r=$?
  if [ "$_rs_r" -ne 2 ] || ! grep -q 'opt-symlink' "$tmp/runs/remaps-opt-symlink.out" \
    || [ -n "$(find "$_rs_dest" -type f 2> /dev/null)" ]; then
    ok=0; why libretro-remaps-generator 'a symlinked config/ivs directory was not refused opt-symlink at exit 2 with nothing behind it'
  else
    _rm_ref=$((_rm_ref + 1))
  fi
  if [ "$ok" -eq 1 ]; then
    remaps_token=$(printf '%s\n# -- libretro-remap-generator refusals=%s idempotent=1 targets=%s\n# -- mapping=pin profile-a\n' \
      "# $_rm_line" "$_rm_ref" "$_rm_gen_targets")
  fi
fi
result runner-process.libretro.remaps
[ -z "$remaps_token" ] || printf '%s\n' "$remaps_token" >> "$tmp/results"

# runner-process.judge.libretro-remaps (plan 67-02, DECK-02, T-67-04; plan 100-03): the remap checker's
# five-limb must-fail control. Limbs 1-4 work on a scratch directory that carries the committed `.rmp` and a
# copy of the generator (so the surface rule is satisfied), mutate ONE thing in the `.rmp`, refuse themselves
# by name when the mutation changed nothing (cmp -s), and drive the copy through the SAME check_remaps the
# accept case ran. Each limb declares its COMPLETE finding-token set:
#   limb 1 - one target replaced by a DOWN target the pin does not map  -> libretro-remaps-target
#   limb 2 - one target renamed to duplicate another                   -> libretro-remaps-duplicate
#   limb 3 - a comments-only `.rmp`                                    -> libretro-remaps-empty
#   limb 4 - one line back in the form the frontend does not read       -> libretro-remaps-key
#   limb 5 - the generator with its legacy ladder invocation removed    -> libretro-remaps-legacy-overwrite
# Limb 5 stages the 1373 legacy bytes at the new target path in a scratch HOME and runs the generator under
# test with --force: the ladder-bearing generator refuses legacy-identical and leaves the file byte-identical,
# while the mutant overwrites it. A limb that passed (judge-vacuous) or failed for a second reason
# (judge-wrong-reason) is a finding, not a pass; the five aggregate into ONE result and ONE token.
: > "$tmp/why"
ok=1
remaps_judge_token=
if [ ! -f "$_rm_check" ] || [ ! -f "$_rm_base" ] || [ ! -f "$_rm_gen" ] || [ ! -f "$_rm_input" ]; then
  ok=0; why libretro-remaps-inventory-missing 'the checker, the remap directory or the input pin is missing, so no limb can run'
else
  cp "$tmp/why" "$tmp/remaps-judge.accept.why"
  : > "$tmp/remaps-judge.limb.why"
  _rj_limbs=0
  _rj_target=0
  _rj_duplicate=0
  _rj_empty=0
  _rj_old=0
  _rj_legacy=0
  # Limb 1: a DOWN target the pin does not map.
  rm -rf "$tmp/remaps-target-dir"
  mkdir -p "$tmp/remaps-target-dir"
  cp "$_rm_gen" "$tmp/remaps-target-dir/make-content-remap.sh"
  sed 's/^input_player1_btn_b = "0"$/input_player1_btn_down = "0"/' "$_rm_base" > "$tmp/remaps-target-dir/ivs-core.rmp"
  if cmp -s "$_rm_base" "$tmp/remaps-target-dir/ivs-core.rmp"; then
    ok=0; why libretro-remaps-target 'the DOWN-target mutation changed nothing, so the limb would compare nothing'
  else
    : > "$tmp/why"
    self_control_run remaps-target libretro-remaps-target check_remaps "$tmp/remaps-target-dir" "$_rm_input"
    if [ "$_sc" = ok ]; then
      _rj_limbs=$((_rj_limbs + 1)); _rj_target=1
    else
      ok=0; cat "$tmp/why" >> "$tmp/remaps-judge.limb.why"
    fi
  fi
  # Limb 2: a target renamed to duplicate another.
  rm -rf "$tmp/remaps-dup-dir"
  mkdir -p "$tmp/remaps-dup-dir"
  cp "$_rm_gen" "$tmp/remaps-dup-dir/make-content-remap.sh"
  sed 's/^input_player1_btn_y = "1"$/input_player1_btn_b = "1"/' "$_rm_base" > "$tmp/remaps-dup-dir/ivs-core.rmp"
  if cmp -s "$_rm_base" "$tmp/remaps-dup-dir/ivs-core.rmp"; then
    ok=0; why libretro-remaps-duplicate 'the duplicate mutation changed nothing, so the limb would compare nothing'
  else
    : > "$tmp/why"
    self_control_run remaps-duplicate libretro-remaps-duplicate check_remaps "$tmp/remaps-dup-dir" "$_rm_input"
    if [ "$_sc" = ok ]; then
      _rj_limbs=$((_rj_limbs + 1)); _rj_duplicate=1
    else
      ok=0; cat "$tmp/why" >> "$tmp/remaps-judge.limb.why"
    fi
  fi
  # Limb 3: a comments-only `.rmp`.
  rm -rf "$tmp/remaps-empty-dir"
  mkdir -p "$tmp/remaps-empty-dir"
  cp "$_rm_gen" "$tmp/remaps-empty-dir/make-content-remap.sh"
  printf '# no assignment here\n' > "$tmp/remaps-empty-dir/ivs-core.rmp"
  if cmp -s "$_rm_base" "$tmp/remaps-empty-dir/ivs-core.rmp"; then
    ok=0; why libretro-remaps-empty 'the empty-file mutation changed nothing, so the limb would compare nothing'
  else
    : > "$tmp/why"
    self_control_run remaps-empty libretro-remaps-empty check_remaps "$tmp/remaps-empty-dir" "$_rm_input"
    if [ "$_sc" = ok ]; then
      _rj_limbs=$((_rj_limbs + 1)); _rj_empty=1
    else
      ok=0; cat "$tmp/why" >> "$tmp/remaps-judge.limb.why"
    fi
  fi
  # Limb 4: one assignment back in the old key form.
  rm -rf "$tmp/remaps-old-dir"
  mkdir -p "$tmp/remaps-old-dir"
  cp "$_rm_gen" "$tmp/remaps-old-dir/make-content-remap.sh"
  sed 's/^input_player1_btn_b = "0"$/input_player1_b_btn = "0"/' "$_rm_base" > "$tmp/remaps-old-dir/ivs-core.rmp"
  if cmp -s "$_rm_base" "$tmp/remaps-old-dir/ivs-core.rmp"; then
    ok=0; why libretro-remaps-key 'the old-form mutation changed nothing, so the limb would compare nothing'
  else
    : > "$tmp/why"
    self_control_run remaps-old-form libretro-remaps-key check_remaps "$tmp/remaps-old-dir" "$_rm_input"
    if [ "$_sc" = ok ]; then
      _rj_limbs=$((_rj_limbs + 1)); _rj_old=1
    else
      ok=0; cat "$tmp/why" >> "$tmp/remaps-judge.limb.why"
    fi
  fi
  # Limb 5: a generator with its legacy ladder removed must overwrite the legacy file; refused. The
  # ladder-bearing generator is driven first (positive), then the mutant through the SAME
  # check_remaps_shim. --force is load-bearing: without it the ordinary target-exists-differs guard
  # would leave the file byte-identical even in a ladder-less mutant, so the limb would be vacuous.
  _rj_legacy_body="$tmp/remaps-judge-legacy.rmp"
  legacy_body "$_rm_gen" > "$_rj_legacy_body"
  if [ ! -s "$_rj_legacy_body" ]; then
    ok=0; why libretro-remaps-legacy-overwrite 'the generator holds no IVS_LEGACY_END body, so the limb would compare nothing'
  else
    rm -rf "$tmp/remaps-shim-mut"
    mkdir -p "$tmp/remaps-shim-mut"
    sed '/^legacy_ladder$/d' "$_rm_gen" > "$tmp/remaps-shim-mut/make-content-remap.sh"
    if cmp -s "$_rm_gen" "$tmp/remaps-shim-mut/make-content-remap.sh"; then
      ok=0; why libretro-remaps-legacy-overwrite 'removing the ladder invocation changed nothing, so the limb would compare nothing'
    else
      rm -rf "$tmp/remaps-shim-real-home" "$tmp/remaps-shim-mut-home"
      if check_remaps_shim "$_rm_gen" "$_rj_legacy_body" "$tmp/remaps-shim-real-home"; then
        : > "$tmp/why"
        self_control_run remaps-shim libretro-remaps-legacy-overwrite check_remaps_shim \
          "$tmp/remaps-shim-mut/make-content-remap.sh" "$_rj_legacy_body" "$tmp/remaps-shim-mut-home"
        if [ "$_sc" = ok ]; then
          _rj_limbs=$((_rj_limbs + 1)); _rj_legacy=1
        else
          ok=0; cat "$tmp/why" >> "$tmp/remaps-judge.limb.why"
        fi
      else
        ok=0; why libretro-remaps-legacy-overwrite 'the ladder-bearing generator did not refuse the legacy candidate'
      fi
    fi
  fi
  cat "$tmp/remaps-judge.accept.why" > "$tmp/why"
  cat "$tmp/remaps-judge.limb.why" >> "$tmp/why"
  if [ "$ok" -eq 1 ]; then
    remaps_judge_token="# -- libretro-remaps-judge limbs=$_rj_limbs target=$_rj_target duplicate=$_rj_duplicate empty=$_rj_empty old-form=$_rj_old legacy=$_rj_legacy"
  fi
fi
result runner-process.judge.libretro-remaps
[ -z "$remaps_judge_token" ] || printf '%s\n' "$remaps_judge_token" >> "$tmp/results"

# ---- The guest-readback witness (plan 100-01/100-02, QGT-01, QGT-02, MAP-01, MAP-02, VAC-01) ---
# runner-process.libretro.guest-readback: the probe drives all 31 rows of the input pin through the built
# module, restores the neutral snapshot, runs a clearing frame and two driven frames, anchors the IVSN MEM
# section against data/expected/libretro-mem.ids and reads the guest's own sysram word at $02F2; the
# checker compares each low byte to the independent tier-4 literal and refuses a zero-row selection. The
# mapping pin data/expected/mapping-profiles.ids is validated by tools/check/mapping-profiles.sh against a
# scratch `.opt` generated from its own opt-key rows with the in-tree `key = "value"` one-liner, so the
# per-content option contract is proved and the fixture never becomes a committed player artifact. Both
# `# -- libretro` tokens print only after their checker accepts, so a failing case cannot also print a
# passing line.
check_guest_readback() {
  _gr_out="$tmp/runs/libretro-guest-readback-check.out"
  if sh "$root/tools/check/libretro-guest-readback.sh" "$1" "$2" "$3" ${4:+"$4"} > "$_gr_out" 2>&1; then
    return 0
  fi
  while IFS= read -r _l; do
    _t=$(printf '%s\n' "$_l" | sed -n 's/^-- FAIL \(guest-readback-[a-z-]*\):.*/\1/p')
    [ -n "$_t" ] || continue
    why "$_t" "${_l#-- FAIL }"
  done < "$_gr_out"
  return 1
}

: > "$tmp/why"
ok=1
guest_readback_token=
_gr_check="$root/tools/check/libretro-guest-readback.sh"
_gr_input="$root/data/expected/libretro-input.ids"
_gr_mem="$root/data/expected/libretro-mem.ids"
_gr_lit="$root/data/input/intv-2609-ntsc-family-p1.literal.txt"
_gr_map="$root/data/expected/mapping-profiles.ids"
_gr_opt_pin="$root/data/expected/libretro-options.ids"
_gr_mapcheck="$root/tools/check/mapping-profiles.sh"
if [ -z "$frame_probe" ] || [ -z "$module" ] || [ ! -f "$images/lamp-tone.ivsc" ] || [ ! -f "$_gr_check" ] ||
  [ ! -f "$_gr_input" ] || [ ! -f "$_gr_mem" ] || [ ! -f "$_gr_lit" ] || [ ! -f "$ivsn_literals" ] ||
  [ ! -f "$_gr_map" ] || [ ! -f "$_gr_opt_pin" ] || [ ! -f "$_gr_mapcheck" ]; then
  ok=0; why libretro-guest-readback-inventory-missing 'the probe, module, content, checker, pins or literals is missing, so the case cannot run'
elif ! modes_prepare; then
  ok=0; why libretro-guest-readback-inventory-missing 'the scratch system directory could not be prepared'
else
  # The scratch `.opt`: the mapping pin's own opt-key rows through the in-tree one-liner, so the fixture
  # is generated, never committed, and the checker validates the file the frontend would read.
  _gr_optroot="$tmp/gr-opt-root"
  rm -rf "$_gr_optroot"
  _gr_optfile="$_gr_optroot/config/ivs/witness.opt"
  if ! mkdir -p "$_gr_optroot/config/ivs" ||
    ! awk '!/^#/ && $1 == "opt-key" { printf "%s = \"%s\"\n", $2, $3 }' "$_gr_map" > "$_gr_optfile"; then
    ok=0; why libretro-guest-readback-inventory-missing 'the scratch .opt could not be generated from the mapping pin'
  fi
  _mp_line=
  if [ "$ok" -eq 1 ]; then
    if check_mapping_profiles "$_gr_map" "$_gr_opt_pin" "$_gr_input" "$_gr_optroot"; then
      _mp_line=$(sed -n 's/^\(-- libretro-mapping profiles=[0-9][0-9]* lanes=[0-9][0-9]* rows=[0-9][0-9]* keys=[0-9][0-9]* mapping=pin mechanism=option+remap\)$/\1/p' "$tmp/runs/libretro-mapping-check.out" | head -n 1)
      if [ -z "$_mp_line" ]; then
        ok=0; why libretro-guest-readback-inventory-missing 'the mapping checker accepted but printed no libretro-mapping pass line'
      fi
    else
      ok=0
    fi
  fi
  _gr_line=
  if [ "$ok" -eq 1 ]; then
    # Lane inventory (all 31 rows, ivs_dpad_first=disabled), then lane default (the mapping pin's 11 rows,
    # ivs_dpad_first=enabled at run time), concatenated into ONE output the checker reads as two lanes.
    run_one "$tmp" libretro-guest-readback "$frame_probe" "$module" "$modes_sys" "$images/lamp-tone.ivsc" \
      --mode guest-readback --input-table "$_gr_input" --ivsn-literals "$ivsn_literals" --mem-ids "$_gr_mem" \
      --guest-lane inventory --guest-standin pass
    _grf_inv="$tmp/runs/libretro-guest-readback.out"
    if [ "$hung" -eq 1 ]; then
      ok=0; why libretro-guest-readback-not-live 'the inventory lane did not return'
    elif [ "$rc" -ne 0 ]; then
      ok=0; why libretro-guest-readback-not-live "inventory lane exit $rc: $(sed -n 's/^-- FAIL //p' "$_grf_inv" | head -n 1)"
    fi
  fi
  if [ "$ok" -eq 1 ]; then
    run_one "$tmp" libretro-guest-readback-default "$frame_probe" "$module" "$modes_sys" "$images/lamp-tone.ivsc" \
      --mode guest-readback --input-table "$_gr_input" --ivsn-literals "$ivsn_literals" --mem-ids "$_gr_mem" \
      --mapping-ids "$_gr_map" --guest-lane default --guest-standin pass
    _grf_def="$tmp/runs/libretro-guest-readback-default.out"
    if [ "$hung" -eq 1 ]; then
      ok=0; why libretro-guest-readback-not-live 'the default lane did not return'
    elif [ "$rc" -ne 0 ]; then
      ok=0; why libretro-guest-readback-not-live "default lane exit $rc: $(sed -n 's/^-- FAIL //p' "$_grf_def" | head -n 1)"
    fi
  fi
  if [ "$ok" -eq 1 ]; then
    _grf="$tmp/runs/libretro-guest-readback-both.out"
    cat "$_grf_inv" "$_grf_def" > "$_grf"
    if check_guest_readback "$_grf" "$_gr_input" "$_gr_lit" "$_gr_map"; then
      _gr_line=$(sed -n 's/^\(-- libretro-guest-readback lanes=[0-9][0-9]* rows=[0-9][0-9]*\/[0-9][0-9]* .*\)$/\1/p' "$tmp/runs/libretro-guest-readback-check.out" | head -n 1)
      if [ -z "$_gr_line" ]; then
        ok=0; why libretro-guest-readback-inventory-missing 'the checker accepted but printed no libretro-guest-readback pass line'
      elif ! printf '%s\n' "$_gr_line" | grep -q 'dpad=8/8 disc=16/16'; then
        ok=0; why libretro-guest-readback-mismatch "the pass line does not prove dpad=8/8 and disc=16/16: $_gr_line"
      fi
    else
      ok=0
    fi
  fi
  if [ "$ok" -eq 1 ]; then
    guest_readback_token=$(printf '# %s\n# %s\n' "$_gr_line" "$_mp_line")
  fi
fi
result runner-process.libretro.guest-readback
[ -z "$guest_readback_token" ] || printf '%s\n' "$guest_readback_token" >> "$tmp/results"

# runner-process.judge.libretro-guest-readback (plan 100-01/100-02, QGT-01, QGT-02, MAP-01, MAP-02,
# VAC-01): the witness's and the mapping pin's must-fail control. Seven witness limbs run the probe with one
# stand-in each and drive the SAME check_guest_readback the accept case ran: the five observation stand-ins,
# the committed zero-match control (VAC-01: a scratch copy of the input pin with its mapped rows removed,
# driven through the SAME checker against the normal probe output), and the committed D-pad up/down swap
# (the default lane's UP row presses DOWN and DOWN presses UP, so the checker names the mismatched disc
# rows). Seven mapping limbs work on a scratch copy of the mapping pin (or a scratch `.opt`) with a
# `cmp -s` mutation guard and drive the SAME check_mapping_profiles the accept case ran: a wrong opt-path, a
# sectioned `.opt` key, a missing opt-key, a value outside the vocabulary, a row control the input pin does
# not map, a wrong tier, and a pin with no lane/row rows (the checker's own zero-match control). Each limb
# declares its COMPLETE finding-token set; a limb that passed (judge-vacuous) or failed for a second reason
# (judge-wrong-reason) is a finding, not a pass. The fourteen aggregate into ONE result and ONE token.
: > "$tmp/why"
ok=1
guest_readback_judge_token=
if [ -z "$frame_probe" ] || [ -z "$module" ] || [ ! -f "$images/lamp-tone.ivsc" ] || [ ! -f "$_gr_check" ] ||
  [ ! -f "$_gr_input" ] || [ ! -f "$_gr_mem" ] || [ ! -f "$_gr_lit" ] || [ ! -f "$ivsn_literals" ] ||
  [ ! -f "$_gr_map" ] || [ ! -f "$_gr_opt_pin" ] || [ ! -f "$_gr_mapcheck" ]; then
  ok=0; why libretro-guest-readback-inventory-missing 'the probe, module, content, checker, pins or literals is missing, so no limb can run'
elif ! modes_prepare; then
  ok=0; why libretro-guest-readback-inventory-missing 'the scratch system directory could not be prepared'
else
  cp "$tmp/why" "$tmp/gr-judge.accept.why"
  : > "$tmp/gr-judge.limb.why"
  _gj_witness=0
  _gj_mapping=0
  _gj_swap=0
  for _gj_kind in cached constant sector-off wrong-base stale; do
    case $_gj_kind in
      cached) _gj_expect=guest-readback-not-guest ;;
      constant) _gj_expect=guest-readback-constant ;;
      sector-off) _gj_expect=guest-readback-mismatch ;;
      wrong-base) _gj_expect=guest-readback-anchor ;;
      stale) _gj_expect=guest-readback-not-live ;;
    esac
    run_one "$tmp" "gr-$_gj_kind" "$frame_probe" "$module" "$modes_sys" "$images/lamp-tone.ivsc" \
      --mode guest-readback --input-table "$_gr_input" --ivsn-literals "$ivsn_literals" --mem-ids "$_gr_mem" \
      --guest-lane inventory --guest-standin "$_gj_kind"
    _gjf="$tmp/runs/gr-$_gj_kind.out"
    if [ "$hung" -eq 1 ]; then
      ok=0; why guest-readback-not-live "the $_gj_kind stand-in did not return"
    elif grep -q 'libretro-guest-readback-standin-vacuous' "$_gjf" 2> /dev/null; then
      ok=0; why guest-readback-standin-vacuous "the $_gj_kind stand-in changed nothing, so the limb would compare nothing"
    else
      : > "$tmp/why"
      self_control_run "gr-$_gj_kind" "$_gj_expect" check_guest_readback "$_gjf" "$_gr_input" "$_gr_lit"
      if [ "$_sc" = ok ]; then
        _gj_witness=$((_gj_witness + 1))
      else
        ok=0; cat "$tmp/why" >> "$tmp/gr-judge.limb.why"
      fi
    fi
  done
  _gj_stripped="$tmp/gr-empty-pin.ids"
  grep -v ' mapped$' "$_gr_input" > "$_gj_stripped"
  if cmp -s "$_gr_input" "$_gj_stripped"; then
    ok=0; why guest-readback-empty 'the stripped pin equals the input pin, so the zero-match control would compare nothing'
  else
    : > "$tmp/why"
    self_control_run gr-empty guest-readback-empty check_guest_readback "$tmp/runs/libretro-guest-readback.out" \
      "$_gj_stripped" "$_gr_lit"
    if [ "$_sc" = ok ]; then
      _gj_witness=$((_gj_witness + 1))
    else
      ok=0; cat "$tmp/why" >> "$tmp/gr-judge.limb.why"
    fi
  fi
  # Witness limb seven: the committed D-pad up/down swap (plan 100-02). The default lane's UP row presses
  # DOWN and DOWN presses UP, so each reports the other direction's byte. The probe's own standin-vacuous
  # guard refuses a swap that matched no row; the checker must name the mismatched disc rows.
  run_one "$tmp" gr-swap "$frame_probe" "$module" "$modes_sys" "$images/lamp-tone.ivsc" \
    --mode guest-readback --input-table "$_gr_input" --ivsn-literals "$ivsn_literals" --mem-ids "$_gr_mem" \
    --mapping-ids "$_gr_map" --guest-lane default --guest-standin swap
  _gjf_swap="$tmp/runs/gr-swap.out"
  if [ "$hung" -eq 1 ]; then
    ok=0; why guest-readback-not-live 'the swap stand-in did not return'
  elif grep -q 'libretro-guest-readback-standin-vacuous' "$_gjf_swap" 2> /dev/null; then
    ok=0; why guest-readback-standin-vacuous 'the swap changed no stimulus, so the limb would compare nothing'
  else
    : > "$tmp/why"
    self_control_run gr-swap guest-readback-mismatch check_guest_readback "$_gjf_swap" "$_gr_input" "$_gr_lit" "$_gr_map"
    if [ "$_sc" = ok ]; then
      _gj_witness=$((_gj_witness + 1)); _gj_swap=1
    else
      ok=0; cat "$tmp/why" >> "$tmp/gr-judge.limb.why"
    fi
  fi
  # The seven mapping limbs. Each mutation is guarded by `cmp -s`; a mutation that changed nothing refuses
  # itself in the limb's own why (so the reason survives the aggregate's why reconstruction) and fails the
  # case rather than letting a vacuous limb report a pass.
  _mp_mut() {
    if cmp -s "$1" "$2"; then
      ok=0
      printf '%s: the %s mutation changed nothing, so the limb would compare nothing\n' "$3" "$4" >> "$tmp/gr-judge.limb.why"
      return 1
    fi
    return 0
  }
  _mp_scratch="$tmp/mp-scratch"
  rm -rf "$_mp_scratch"
  mkdir -p "$_mp_scratch" || ok=0
  # Limb M1: opt-path names the remap directory and an .rmp, not config/ivs/<stem>.opt.
  sed 's|^opt-path config/ivs/<stem>\.opt$|opt-path config/remaps/<stem>.rmp|' "$_gr_map" > "$_mp_scratch/pin-path.ids"
  if _mp_mut "$_gr_map" "$_mp_scratch/pin-path.ids" mapping-profiles-path opt-path; then
    : > "$tmp/why"
    self_control_run mp-path mapping-profiles-path check_mapping_profiles "$_mp_scratch/pin-path.ids" "$_gr_opt_pin" "$_gr_input"
    if [ "$_sc" = ok ]; then _gj_mapping=$((_gj_mapping + 1)); else ok=0; cat "$tmp/why" >> "$tmp/gr-judge.limb.why"; fi
  fi
  # Limb M2: a sectioned key `[core]` in the generated .opt.
  _mp_optroot="$tmp/mp-opt-root"
  rm -rf "$_mp_optroot"
  mkdir -p "$_mp_optroot/config/ivs" || ok=0
  awk '!/^#/ && $1 == "opt-key" { printf "%s = \"%s\"\n", $2, $3 }' "$_gr_map" > "$_mp_scratch/opt-clean"
  { printf '[core]\n'; cat "$_mp_scratch/opt-clean"; } > "$_mp_optroot/config/ivs/witness.opt"
  if _mp_mut "$_mp_scratch/opt-clean" "$_mp_optroot/config/ivs/witness.opt" mapping-profiles-key '.opt'; then
    : > "$tmp/why"
    self_control_run mp-opt-key mapping-profiles-key check_mapping_profiles "$_gr_map" "$_gr_opt_pin" "$_gr_input" "$_mp_optroot"
    if [ "$_sc" = ok ]; then _gj_mapping=$((_gj_mapping + 1)); else ok=0; cat "$tmp/why" >> "$tmp/gr-judge.limb.why"; fi
  fi
  # Limb M3: the pin drops the opt-key for ivs_dpad_first.
  grep -v '^opt-key ivs_dpad_first ' "$_gr_map" > "$_mp_scratch/pin-missing.ids"
  if _mp_mut "$_gr_map" "$_mp_scratch/pin-missing.ids" mapping-profiles-incomplete opt-key; then
    : > "$tmp/why"
    self_control_run mp-incomplete mapping-profiles-incomplete check_mapping_profiles "$_mp_scratch/pin-missing.ids" "$_gr_opt_pin" "$_gr_input"
    if [ "$_sc" = ok ]; then _gj_mapping=$((_gj_mapping + 1)); else ok=0; cat "$tmp/why" >> "$tmp/gr-judge.limb.why"; fi
  fi
  # Limb M4: a value outside its key's closed vocabulary.
  sed 's|^opt-key ivs_disc_mode 16-way$|opt-key ivs_disc_mode 32-way|' "$_gr_map" > "$_mp_scratch/pin-vocab.ids"
  if _mp_mut "$_gr_map" "$_mp_scratch/pin-vocab.ids" mapping-profiles-vocabulary vocabulary; then
    : > "$tmp/why"
    self_control_run mp-vocabulary mapping-profiles-vocabulary check_mapping_profiles "$_mp_scratch/pin-vocab.ids" "$_gr_opt_pin" "$_gr_input"
    if [ "$_sc" = ok ]; then _gj_mapping=$((_gj_mapping + 1)); else ok=0; cat "$tmp/why" >> "$tmp/gr-judge.limb.why"; fi
  fi
  # Limb M5: a row control (DOWN) the input pin does not map.
  sed 's|^row default UP DISC_N$|row default UP DOWN|' "$_gr_map" > "$_mp_scratch/pin-lane.ids"
  if _mp_mut "$_gr_map" "$_mp_scratch/pin-lane.ids" mapping-profiles-lane 'row control'; then
    : > "$tmp/why"
    self_control_run mp-lane mapping-profiles-lane check_mapping_profiles "$_mp_scratch/pin-lane.ids" "$_gr_opt_pin" "$_gr_input"
    if [ "$_sc" = ok ]; then _gj_mapping=$((_gj_mapping + 1)); else ok=0; cat "$tmp/why" >> "$tmp/gr-judge.limb.why"; fi
  fi
  # Limb M6: a tier that is not source-expectation C16.
  sed 's|^tier source-expectation C16$|tier hardware C1|' "$_gr_map" > "$_mp_scratch/pin-tier.ids"
  if _mp_mut "$_gr_map" "$_mp_scratch/pin-tier.ids" mapping-profiles-tier tier; then
    : > "$tmp/why"
    self_control_run mp-tier mapping-profiles-tier check_mapping_profiles "$_mp_scratch/pin-tier.ids" "$_gr_opt_pin" "$_gr_input"
    if [ "$_sc" = ok ]; then _gj_mapping=$((_gj_mapping + 1)); else ok=0; cat "$tmp/why" >> "$tmp/gr-judge.limb.why"; fi
  fi
  # Limb M7: the checker's own zero-match control (VAC-01): a pin with no lane and no row.
  grep -v -e '^lane ' -e '^row ' "$_gr_map" > "$_mp_scratch/pin-empty.ids"
  if _mp_mut "$_gr_map" "$_mp_scratch/pin-empty.ids" mapping-profiles-empty 'lane/row'; then
    : > "$tmp/why"
    self_control_run mp-empty mapping-profiles-empty check_mapping_profiles "$_mp_scratch/pin-empty.ids" "$_gr_opt_pin" "$_gr_input"
    if [ "$_sc" = ok ]; then _gj_mapping=$((_gj_mapping + 1)); else ok=0; cat "$tmp/why" >> "$tmp/gr-judge.limb.why"; fi
  fi
  cat "$tmp/gr-judge.accept.why" > "$tmp/why"
  cat "$tmp/gr-judge.limb.why" >> "$tmp/why"
  if [ "$ok" -eq 1 ]; then
    _gj_limbs=$((_gj_witness + _gj_mapping))
    guest_readback_judge_token="# -- libretro-guest-readback-judge limbs=$_gj_limbs witness=$_gj_witness mapping=$_gj_mapping swap=$_gj_swap"
  fi
fi
result runner-process.judge.libretro-guest-readback
[ -z "$guest_readback_judge_token" ] || printf '%s\n' "$guest_readback_judge_token" >> "$tmp/results"

# ---- The deck action tables (plan 67-01, DECK-01, T-67-02) ----------------------------------
# runner-process.deck.tables: the two neutral action-table pins through tools/check/deck-tables.sh,
# the SAME checker the judge drives. The checker derives every count from the pins and refuses a
# control the input pin does not map, a duplicated (profile, action), an action outside the closed
# vocabulary, an active profile with a required pending row, and a profile-set disagreement. The
# token is printed only after the checker accepts, so a failing case cannot also print a passing line.
check_deck_tables() {
  _dt_out="$tmp/runs/deck-tables-judge.out"
  if sh "$root/tools/check/deck-tables.sh" "$1" "$2" "$3" > "$_dt_out" 2>&1; then
    return 0
  fi
  while IFS= read -r _l; do
    _t=$(printf '%s\n' "$_l" | sed -n 's/^-- FAIL \(deck-tables-[a-z-]*\):.*/\1/p')
    [ -n "$_t" ] || continue
    why "$_t" "${_l#-- FAIL }"
  done < "$_dt_out"
  return 1
}
: > "$tmp/why"
ok=1
deck_table_token=
_dt_actions="$root/data/expected/deck-actions.ids"
_dt_profiles="$root/data/expected/deck-profiles.ids"
_dt_input="$root/data/expected/libretro-input.ids"
_dt_check="$root/tools/check/deck-tables.sh"
if [ ! -f "$_dt_actions" ] || [ ! -f "$_dt_profiles" ] || [ ! -f "$_dt_input" ] || [ ! -f "$_dt_check" ]; then
  ok=0; why deck-tables-inventory-missing 'the actions pin, profiles pin, input pin or checker is missing'
else
  _dt_file="$tmp/runs/deck-tables.out"
  if sh "$_dt_check" "$_dt_actions" "$_dt_profiles" "$_dt_input" > "$_dt_file" 2>&1; then
    _dt_line=$(sed -n 's/^\(-- deck-tables rows=[0-9][0-9]* profiles=[0-9][0-9]* active=[0-9][0-9]* declared-not-run=[0-9][0-9]*\)$/\1/p' "$_dt_file" | head -n 1)
    if [ -z "$_dt_line" ]; then
      ok=0; why deck-tables-inventory-missing 'the checker accepted but printed no deck-tables pass line'
    else
      deck_table_token="# $_dt_line"
    fi
  else
    ok=0
    while IFS= read -r _l; do
      _t=$(printf '%s\n' "$_l" | sed -n 's/^-- FAIL \(deck-tables-[a-z-]*\):.*/\1/p')
      [ -n "$_t" ] || continue
      why "$_t" "${_l#-- FAIL }"
    done < "$_dt_file"
  fi
fi
result runner-process.deck.tables
[ -z "$deck_table_token" ] || printf '%s\n' "$deck_table_token" >> "$tmp/results"

# runner-process.judge.deck-tables (plan 67-01, DECK-01, T-67-02): the deck-tables checker's three-limb
# must-fail control. Each limb works on a scratch copy of a committed pin, mutating ONE thing, refusing
# itself by name when the mutation changed nothing (cmp -s), then driving the copy through the SAME
# check_deck_tables the accept case ran. Each limb declares its COMPLETE finding-token set:
#   limb 1 - one IVS_CTRL_name replaced by a name the input pin does not map -> deck-tables-control
#   limb 2 - one generic action renamed to duplicate another in the same profile -> deck-tables-duplicate
#            (and the renamed action's own row is gone -> deck-tables-coverage)
#   limb 3 - a scratch deck-profiles.ids marking the pending profile-b active -> deck-tables-active-pending
# A limb that passed (judge-vacuous) or failed for a second reason (judge-wrong-reason) is a finding,
# not a pass; the three aggregate into ONE result and ONE token.
: > "$tmp/why"
ok=1
deck_judge_token=
if [ ! -f "$_dt_actions" ] || [ ! -f "$_dt_profiles" ] || [ ! -f "$_dt_input" ] || [ ! -f "$_dt_check" ]; then
  ok=0; why deck-tables-inventory-missing 'a pin or the checker is missing, so no limb can run'
else
  cp "$tmp/why" "$tmp/deck-judge.accept.why"
  : > "$tmp/deck-judge.limb.why"
  _dj_limbs=0
  _dj_control=0
  _dj_duplicate=0
  _dj_active=0
  # Limb 1: an IVS_CTRL_name the input pin does not map.
  sed 's/^generic move_n IVS_CTRL_DISC_N /generic move_n IVS_CTRL_UNMAPPED /' "$_dt_actions" > "$tmp/deck-control.ids"
  if cmp -s "$_dt_actions" "$tmp/deck-control.ids"; then
    ok=0; why deck-tables-control 'the unmapped-control mutation changed nothing, so the limb would compare nothing'
  else
    : > "$tmp/why"
    self_control_run deck-control deck-tables-control check_deck_tables "$tmp/deck-control.ids" "$_dt_profiles" "$_dt_input"
    if [ "$_sc" = ok ]; then
      _dj_limbs=$((_dj_limbs + 1)); _dj_control=1
    else
      ok=0; cat "$tmp/why" >> "$tmp/deck-judge.limb.why"
    fi
  fi
  # Limb 2: a repeated (profile, action).
  sed 's/^generic move_nne /generic move_n /' "$_dt_actions" > "$tmp/deck-dup.ids"
  if cmp -s "$_dt_actions" "$tmp/deck-dup.ids"; then
    ok=0; why deck-tables-duplicate 'the duplicate mutation changed nothing, so the limb would compare nothing'
  else
    : > "$tmp/why"
    self_control_run deck-duplicate "deck-tables-duplicate deck-tables-coverage" check_deck_tables "$tmp/deck-dup.ids" "$_dt_profiles" "$_dt_input"
    if [ "$_sc" = ok ]; then
      _dj_limbs=$((_dj_limbs + 1)); _dj_duplicate=1
    else
      ok=0; cat "$tmp/why" >> "$tmp/deck-judge.limb.why"
    fi
  fi
  # Limb 3: a pending profile marked active.
  sed 's/^profile-b declared-not-run action-set-pending$/profile-b active -/' "$_dt_profiles" > "$tmp/deck-active.ids"
  if cmp -s "$_dt_profiles" "$tmp/deck-active.ids"; then
    ok=0; why deck-tables-active-pending 'the active mutation changed nothing, so the limb would compare nothing'
  else
    : > "$tmp/why"
    self_control_run deck-active-pending deck-tables-active-pending check_deck_tables "$_dt_actions" "$tmp/deck-active.ids" "$_dt_input"
    if [ "$_sc" = ok ]; then
      _dj_limbs=$((_dj_limbs + 1)); _dj_active=1
    else
      ok=0; cat "$tmp/why" >> "$tmp/deck-judge.limb.why"
    fi
  fi
  cat "$tmp/deck-judge.accept.why" > "$tmp/why"
  cat "$tmp/deck-judge.limb.why" >> "$tmp/why"
  if [ "$ok" -eq 1 ]; then
    deck_judge_token="# -- deck-tables-judge limbs=$_dj_limbs control=$_dj_control duplicate=$_dj_duplicate active-pending=$_dj_active"
  fi
fi
result runner-process.judge.deck-tables
[ -z "$deck_judge_token" ] || printf '%s\n' "$deck_judge_token" >> "$tmp/results"

# runner-process.libretro.colours (plan 87-02, PIC-01): the built module delivers the authored sixteen-cell scene
#   tests/video/colour-bars.asm (assembled and packed here) and the probe's --mode colours judges every delivered word
#   against the colour NAMES of data/expected/colour-names.ids. Prints `# -- libretro-colours indices=16 distinct=16`.
# runner-process.judge.libretro-colours: the SAME judge refuses seven stand-ins - the old preview table, three
#   two-colour swaps, a Blue / Light Blue pair only the order rule refuses, a blank frame and a name file with one row
#   removed. The name file must also equal the profile's video.color_names, index by index, and a copy with two
#   names swapped must not. Prints
#   `# -- libretro-colours-judge limbs=8 old-table=1 swaps=3 order=1 blank=1 names=1 profile=1`.
_col_names="$root/data/expected/colour-names.ids"
_col_cart="$content/colour-bars.ivsc"
_col_ready=0
_col_reason=
if [ -z "$frame_probe" ] || [ -z "$module" ]; then
  _col_reason='the ivs_libretro_probe or ivs_retro_libretro argument is missing'
elif [ -z "$asm" ] || [ ! -x "$asm" ]; then
  _col_reason='the sixteenth argument (ivs_asm) is missing or not executable'
elif [ ! -f "$root/tests/video/colour-bars.asm" ] || [ ! -f "$_col_names" ]; then
  _col_reason='tests/video/colour-bars.asm or data/expected/colour-names.ids is missing'
elif ! cp "$root/tests/video/colour-bars.asm" "$tmp/colour-bars.asm"; then
  _col_reason='the scene source could not be copied'
elif ! (cd "$tmp" && "$asm" colour-bars.asm colour-bars.listing) 2> "$tmp/colour-bars.asm.err"; then
  _col_reason="ivs_asm failed: $(sed -n '1p' "$tmp/colour-bars.asm.err")"
elif ! "$pack" --ivsc "$tmp/colour-bars.listing" "$_col_cart" 2> "$tmp/colour-bars.pack.err"; then
  _col_reason="ivs_pack failed: $(sed -n '1p' "$tmp/colour-bars.pack.err")"
elif ! modes_prepare; then
  _col_reason='the scratch system directory could not be prepared'
else
  _col_ready=1
fi

: > "$tmp/why"
ok=1
colours_token=
if [ "$_col_ready" -ne 1 ]; then
  ok=0; why libretro-colours "$_col_reason"
else
  run_one "$tmp" libretro-colours "$frame_probe" "$module" "$modes_sys" "$_col_cart" --mode colours \
    --colour-names "$_col_names"
  _co="$tmp/runs/libretro-colours.out"
  if [ "$hung" -eq 1 ] || [ "$wdbad" -ne 0 ] || [ "$rc" -ne 0 ]; then
    ok=0; why libretro-colours "exit $rc, hung $hung: $(sed -n 's/^-- FAIL //p' "$_co" | head -n 1)"
  elif ! grep -q -x -F -- '-- libretro-colours result=pass indices=16 distinct=16' "$_co"; then
    ok=0; why libretro-colours 'the exact success line is missing'
  else
    colours_token='# -- libretro-colours indices=16 distinct=16'
  fi
fi
result runner-process.libretro.colours
[ -z "$colours_token" ] || printf '%s\n' "$colours_token" >> "$tmp/results"

# colour_limb <name> <names file> <expected FAIL line> [probe options...]
colour_limb() {
  _cl=$1; _cl_names=$2; _cl_want=$3; shift 3
  run_one "$tmp" "libretro-colours-$_cl" "$frame_probe" "$module" "$modes_sys" "$_col_cart" --mode colours \
    --colour-names "$_cl_names" "$@"
  _cl_got=$(grep -- '^-- FAIL' "$tmp/runs/libretro-colours-$_cl.out")
  if [ "$hung" -eq 1 ] || [ "$wdbad" -ne 0 ] || [ "$rc" -eq 0 ] || [ -s "$tmp/runs/libretro-colours-$_cl.err" ] ||
     [ "$_cl_got" != "$_cl_want" ]; then
    ok=0; why libretro-colours-judge "$_cl: exit $rc, hung $hung, got '$_cl_got', expected '$_cl_want'"
  fi
}

# colour_names_match <names file>: its rows are exactly the profile's video.color_names in index order, each with the
# profile's tag. A profile the reader cannot parse yields no rows and so never matches.
_col_profile="$root/data/profiles/intv-2609-ntsc-family-p1.json"
colour_names_match() {
  awk '
    found {
      if (sub(/^ *"value": \["/, "") && sub(/"\], *$/, "")) {
        n = split($0, name, /", "/)
        for (i = 1; i <= n; i++) print i - 1 " tier1-primary-doc " name[i]
      }
      exit
    }
    /^ *"video[.]color_names": [{]$/ { found = 1 }
  ' "$_col_profile" > "$tmp/colour-names-profile.rows"
  grep -v '^#' "$1" > "$tmp/colour-names-file.rows"
  [ -s "$tmp/colour-names-profile.rows" ] && cmp -s "$tmp/colour-names-profile.rows" "$tmp/colour-names-file.rows"
}

: > "$tmp/why"
ok=1
colours_judge_token=
if [ "$_col_ready" -ne 1 ]; then
  ok=0; why libretro-colours-judge "$_col_reason"
else
  colour_limb old-table "$_col_names" '-- FAIL libretro-colours-class: indices=3,5,6,7,9,10,11,12,13,14,15' \
    --colours-standin old-table
  colour_limb swap-2-9 "$_col_names" '-- FAIL libretro-colours-class: indices=2,9' --colours-standin swap-2-9
  colour_limb swap-4-5 "$_col_names" '-- FAIL libretro-colours-class: indices=4,5' --colours-standin swap-4-5
  colour_limb swap-1-13 "$_col_names" '-- FAIL libretro-colours-class: indices=1,13' --colours-standin swap-1-13
  colour_limb order-1-13 "$_col_names" '-- FAIL libretro-colours-class: indices=1,13' --colours-standin order-1-13
  colour_limb blank "$_col_names" '-- FAIL libretro-colours-cells: cells 0 and 1 hold the same word 00000000' \
    --colours-standin blank
  sed '/^15 /d' "$_col_names" > "$tmp/colour-names-short.ids"
  if cmp -s "$_col_names" "$tmp/colour-names-short.ids"; then
    ok=0; why libretro-colours-judge 'the scratch name file did not change'
  else
    colour_limb names "$tmp/colour-names-short.ids" \
      '-- FAIL libretro-colours-names: not every index from 0 to 15 has a row'
  fi
  colour_names_match "$_col_names" ||
    { ok=0; why libretro-colours-judge 'colour-names.ids differs from the profile field video.color_names'; }
  sed -e 's/^14 tier1-primary-doc Yellow-Green$/14 tier1-primary-doc Purple/' \
    -e 's/^15 tier1-primary-doc Purple$/15 tier1-primary-doc Yellow-Green/' "$_col_names" > "$tmp/colour-names-swapped.ids"
  if cmp -s "$_col_names" "$tmp/colour-names-swapped.ids"; then
    ok=0; why libretro-colours-judge 'the scratch swapped name file did not change'
  elif colour_names_match "$tmp/colour-names-swapped.ids"; then
    ok=0; why libretro-colours-judge 'a name file with two names swapped matched the profile'
  fi
  [ "$ok" -ne 1 ] || colours_judge_token='# -- libretro-colours-judge limbs=8 old-table=1 swaps=3 order=1 blank=1 names=1 profile=1'
fi
result runner-process.judge.libretro-colours
[ -z "$colours_judge_token" ] || printf '%s\n' "$colours_judge_token" >> "$tmp/results"

# runner-process.libretro.picture-delay (plan 88-01, PIC-02): the built module delivers the authored scene
#   tests/video/picture-delay.asm (assembled and packed here) and the probe's --mode picture judges every delivered word:
#   the exposed positions hold the border color under delays 3 and 2, and the same scene with both delays 0 is uniform.
#   Prints `# -- libretro-picture-delay exposed=1200 card=29328 zero=30528`.
# runner-process.judge.libretro-picture-delay: the SAME judge refuses five painted stand-ins. Prints
#   `# -- libretro-picture-delay-judge limbs=5 magenta=1 exposed=1 interior=1 delay-as-zero=1 geometry=1`.
_pic_sys="$tmp/picture-sys"
_pic_cart="$content/picture-delay.ivsc"
_pic_zero="$tmp/picture-zero"
_pic_ready=0
_pic_reason=
if [ -z "$frame_probe" ] || [ -z "$module" ]; then
  _pic_reason='the ivs_libretro_probe or ivs_retro_libretro argument is missing'
elif [ -z "$asm" ] || [ ! -x "$asm" ]; then
  _pic_reason='the sixteenth argument (ivs_asm) is missing or not executable'
elif [ ! -f "$root/tests/video/picture-delay.asm" ]; then
  _pic_reason='tests/video/picture-delay.asm is missing'
elif ! mkdir -p "$_pic_sys" "$_pic_zero" || ! cp "$images/boot-stub-2.exec" "$_pic_sys/exec.bin"; then
  _pic_reason='the scratch system directory could not be prepared'
elif ! cp "$root/tests/video/picture-delay.asm" "$tmp/picture-delay.asm"; then
  _pic_reason='the scene source could not be copied'
elif ! sed -e 's/^HDLY    EQU   3/HDLY    EQU   0/' -e 's/^VDLY    EQU   2/VDLY    EQU   0/' \
  "$tmp/picture-delay.asm" > "$_pic_zero/picture-delay.asm" || cmp -s "$tmp/picture-delay.asm" "$_pic_zero/picture-delay.asm"; then
  _pic_reason='the delay-0 variant did not change'
elif ! (cd "$tmp" && "$asm" picture-delay.asm picture-delay.listing) 2> "$tmp/picture-delay.asm.err"; then
  _pic_reason="ivs_asm failed: $(sed -n '1p' "$tmp/picture-delay.asm.err")"
elif ! (cd "$_pic_zero" && "$asm" picture-delay.asm picture-delay.listing) 2> "$tmp/picture-delay.asm.err"; then
  _pic_reason="ivs_asm failed on the delay-0 variant: $(sed -n '1p' "$tmp/picture-delay.asm.err")"
elif ! "$pack" --ivsc "$tmp/picture-delay.listing" "$_pic_cart" 2> "$tmp/picture-delay.pack.err" ||
  ! "$pack" --ivsc "$_pic_zero/picture-delay.listing" "$_pic_zero/picture-delay.ivsc" 2> "$tmp/picture-delay.pack.err"; then
  _pic_reason="ivs_pack failed: $(sed -n '1p' "$tmp/picture-delay.pack.err")"
else
  _pic_ready=1
fi

: > "$tmp/why"
ok=1
picture_token=
if [ "$_pic_ready" -ne 1 ]; then
  ok=0; why libretro-picture-delay "$_pic_reason"
else
  for _pd in "delay:$_pic_cart:exposed=1200 card=29328" "delay-zero:$_pic_zero/picture-delay.ivsc:card=30528"; do
    _pd_scene=${_pd%%:*}; _pd_rest=${_pd#*:}; _pd_cart=${_pd_rest%:*}; _pd_counts=${_pd_rest##*:}
    run_one "$tmp" "libretro-picture-$_pd_scene" "$frame_probe" "$module" "$_pic_sys" "$_pd_cart" --mode picture \
      --picture-scene "$_pd_scene"
    _po="$tmp/runs/libretro-picture-$_pd_scene.out"
    if [ "$hung" -eq 1 ] || [ "$wdbad" -ne 0 ] || [ "$rc" -ne 0 ]; then
      ok=0; why libretro-picture-delay "$_pd_scene: exit $rc, hung $hung: $(sed -n 's/^-- FAIL //p' "$_po" | head -n 1)"
    elif ! grep -q -x -F -- "-- libretro-picture result=pass scene=$_pd_scene $_pd_counts" "$_po"; then
      ok=0; why libretro-picture-delay "$_pd_scene: the exact success line is missing"
    fi
  done
  [ "$ok" -ne 1 ] || picture_token='# -- libretro-picture-delay exposed=1200 card=29328 zero=30528'
fi
result runner-process.libretro.picture-delay
[ -z "$picture_token" ] || printf '%s\n' "$picture_token" >> "$tmp/results"

# picture_limb <name> <scene> <cart> <stand-in> <expected FAIL line>
picture_limb() {
  run_one "$tmp" "libretro-picture-$1" "$frame_probe" "$module" "$_pic_sys" "$3" --mode picture \
    --picture-scene "$2" --picture-standin "$4"
  _pl_got=$(grep -- '^-- FAIL' "$tmp/runs/libretro-picture-$1.out")
  if [ "$hung" -eq 1 ] || [ "$wdbad" -ne 0 ] || [ "$rc" -eq 0 ] || [ -s "$tmp/runs/libretro-picture-$1.err" ] ||
     [ "$_pl_got" != "$5" ]; then
    ok=0; why libretro-picture-delay-judge "$1: exit $rc, hung $hung, got '$_pl_got', expected '$5'"
  fi
}

: > "$tmp/why"
ok=1
picture_judge_token=
if [ "$_pic_ready" -ne 1 ]; then
  ok=0; why libretro-picture-delay-judge "$_pic_reason"
else
  picture_limb magenta delay "$_pic_cart" magenta '-- FAIL libretro-picture-delay-magenta: count=1200'
  picture_limb exposed delay "$_pic_cart" exposed-card \
    '-- FAIL libretro-picture-delay-exposed: x=0 y=0 is 001040E0, expected 00D02020'
  picture_limb interior delay "$_pic_cart" interior \
    '-- FAIL libretro-picture-delay-card: x=3 y=4 is 00D02020, expected 001040E0'
  picture_limb delayed delay-zero "$_pic_zero/picture-delay.ivsc" delayed \
    '-- FAIL libretro-picture-delay-zero: x=0 y=0 is 00D02020, expected 001040E0'
  picture_limb short delay "$_pic_cart" short '-- FAIL libretro-picture-geometry: bad-geometry=0 frame=0'
  [ "$ok" -ne 1 ] ||
    picture_judge_token='# -- libretro-picture-delay-judge limbs=5 magenta=1 exposed=1 interior=1 delay-as-zero=1 geometry=1'
fi
result runner-process.judge.libretro-picture-delay
[ -z "$picture_judge_token" ] || printf '%s\n' "$picture_judge_token" >> "$tmp/results"

# runner-process.libretro.picture-card (plan 88-02, PIC-03): the two card scenes through the built module, with an authored graphics ROM
#   holding card 10 (rows 0F) and card 74 (rows F0) and nothing else: Foreground/Background draws card 10 and graphics RAM card 6, Color
#   Stack draws card 74. Prints `# -- libretro-picture-card fgbg=10,6 cs=74,6`.
# runner-process.judge.libretro-picture-card: the SAME judge refuses three painted or swapped stand-ins. Prints
#   `# -- libretro-picture-card-judge limbs=3 card74=1 fgbg-as-cs=1 ram-drop=1`.
_card_ready=0
_card_reason=$_pic_reason
# card_rows <octal byte>: eight graphics ROM rows of that byte.
card_rows() {
  _cr_i=0
  while [ "$_cr_i" -lt 8 ]; do
    printf "\\$1"
    _cr_i=$((_cr_i + 1))
  done
}
if [ "$_pic_ready" -eq 1 ]; then
  if ! { dd if=/dev/zero of="$_pic_sys/grom.bin" bs=2048 count=1 2> /dev/null &&
    card_rows 017 | dd of="$_pic_sys/grom.bin" bs=1 seek=80 conv=notrunc 2> /dev/null &&
    card_rows 360 | dd of="$_pic_sys/grom.bin" bs=1 seek=592 conv=notrunc 2> /dev/null &&
    [ "$(wc -c < "$_pic_sys/grom.bin" | tr -d ' ')" = 2048 ]; }; then
    _card_reason='the authored graphics ROM could not be written'
  else
    _card_ready=1
    for _pc in fgbg cs; do
      if ! cp "$root/tests/video/picture-card-$_pc.asm" "$tmp/picture-card-$_pc.asm" ||
        ! (cd "$tmp" && "$asm" "picture-card-$_pc.asm" "picture-card-$_pc.listing") 2> "$tmp/picture-card.err" ||
        ! "$pack" --ivsc "$tmp/picture-card-$_pc.listing" "$content/picture-card-$_pc.ivsc" 2> "$tmp/picture-card.err"; then
        _card_ready=0; _card_reason="the $_pc card scene did not build: $(sed -n '1p' "$tmp/picture-card.err")"
      fi
    done
  fi
fi
: > "$tmp/why"
ok=1
picture_card_token=
if [ "$_card_ready" -ne 1 ]; then
  ok=0; why libretro-picture-card "$_card_reason"
else
  for _pc in "fgbg:sprite=128" "cs:sprite=128"; do
    _pc_scene=card-${_pc%%:*}
    run_one "$tmp" "libretro-picture-$_pc_scene" "$frame_probe" "$module" "$_pic_sys" "$content/picture-$_pc_scene.ivsc" \
      --mode picture --picture-scene "$_pc_scene"
    _po="$tmp/runs/libretro-picture-$_pc_scene.out"
    if [ "$hung" -eq 1 ] || [ "$wdbad" -ne 0 ] || [ "$rc" -ne 0 ]; then
      ok=0; why libretro-picture-card "$_pc_scene: exit $rc, hung $hung: $(sed -n 's/^-- FAIL //p' "$_po" | head -n 1)"
    elif ! grep -q -x -F -- "-- libretro-picture result=pass scene=$_pc_scene ${_pc#*:}" "$_po"; then
      ok=0; why libretro-picture-card "$_pc_scene: the exact success line is missing"
    fi
  done
  [ "$ok" -ne 1 ] || picture_card_token='# -- libretro-picture-card fgbg=10,6 cs=74,6'
fi
result runner-process.libretro.picture-card
[ -z "$picture_card_token" ] || printf '%s\n' "$picture_card_token" >> "$tmp/results"

# card_limb <name> <scene> <cart> <stand-in> <expected FAIL line>
card_limb() {
  run_one "$tmp" "libretro-picture-$1" "$frame_probe" "$module" "$_pic_sys" "$3" --mode picture --picture-scene "$2" \
    --picture-standin "$4"
  _cl_got=$(grep -- '^-- FAIL' "$tmp/runs/libretro-picture-$1.out")
  if [ "$hung" -eq 1 ] || [ "$wdbad" -ne 0 ] || [ "$rc" -eq 0 ] || [ -s "$tmp/runs/libretro-picture-$1.err" ] ||
     [ "$_cl_got" != "$5" ]; then
    ok=0; why libretro-picture-card-judge "$1: exit $rc, hung $hung, got '$_cl_got', expected '$5'"
  fi
}

: > "$tmp/why"
ok=1
picture_card_judge_token=
if [ "$_card_ready" -ne 1 ]; then
  ok=0; why libretro-picture-card-judge "$_card_reason"
else
  card_limb card74 card-fgbg "$content/picture-card-fgbg.ivsc" card74 \
    '-- FAIL libretro-picture-card: x=40 y=80 is 00D02020, expected 00000000'
  card_limb fgbg-as-cs card-cs "$content/picture-card-cs.ivsc" fgbg \
    '-- FAIL libretro-picture-card: x=40 y=80 is 00000000, expected 00D02020'
  card_limb ram-drop card-fgbg "$content/picture-card-fgbg.ivsc" ram-drop \
    '-- FAIL libretro-picture-card: x=80 y=80 is 00000000, expected 0030C040'
  [ "$ok" -ne 1 ] ||
    picture_card_judge_token='# -- libretro-picture-card-judge limbs=3 card74=1 fgbg-as-cs=1 ram-drop=1'
fi
result runner-process.judge.libretro-picture-card
[ -z "$picture_card_judge_token" ] || printf '%s\n' "$picture_card_judge_token" >> "$tmp/results"

# runner-process.libretro.cases (plan 32-02, FE-02, W22, W19, I7, T-32-10): the phase's SECOND exit token, and a
# VIEW of two existing refusals rather than a third inventory. The inventory (tests-inventory) proves every listed
# id RAN; it cannot see an id that ran `ok` and printed no exit token, because its parser skips `^#`. That is the
# one failure this view adds, and it is what makes the phase exit line a measurement instead of a list.
# THE DENOMINATOR is data/expected/tests/runner-process.ids's own count of `^runner-process[.]libretro[.]` ids MINUS
# ONE: the printer, `runner-process.libretro.cases`, is excluded BY NAME through the single literal `$_self` below.
# Judge ids do not match the pattern at all - `runner-process.judge.libretro-*` begins `runner-process.judge.` -
# so they are outside the denominator by the REGEX and NOT by a second exception. There is exactly ONE exception;
# a reader who believes there are two will add a third.
# THE NUMERATOR is the results file's own count of counted ids whose `ok` result line is IMMEDIATELY FOLLOWED BY a
# line beginning `# -- libretro`. It keeps the PREVIOUS line in a variable and never uses `getline`, and that is
# not a style choice: `getline` CONSUMES the line it reads, so an id whose result line is followed by another
# result line (exactly the token-less case this view exists to catch) is never visited, and the id that follows a
# token-less one is dropped too. Measured on this tree's own TAP file, the `getline` form printed `numerator=0`
# over a results-only extract and `3` over the whole file although four ids carried a token. A numerator that
# reported the right verdict for the wrong reason, and the wrong count to a reader, is the defect avoided here.
# BOTH SIDES ARE BUILT FROM THE SAME POPULATION: the printer is excluded from the RESULTS side by the same single
# literal, not only from the ids-file side. Measured with the printer on one side only, a set comparison reports
# `> runner-process.libretro.cases` and differs; excluding it on both sides, the sets are equal.
# THE TOKEN IS PART OF EVERY COUNTED CASE'S CONTRACT AND NOT DECORATION: adding a token is what makes this view
# pass, and removing one later turns the phase red for a reason that is not a defect. The two negative limbs below
# are this view's own proof that it can fail - one scratch copy of the results with a counted id's token line(s)
# deleted must be refused by EXACTLY libretro-cases-token, and one with a counted id removed entirely by EXACTLY
# libretro-cases-missing. Only when both fired does the case print its token; if either near-miss passed, the case
# is `not ok` with libretro-cases-vacuous and prints NO token, so a vacuous comparison cannot pass the plan's
# verify by printing nothing.
# The figures come from a run THIS case is part of - the results file the suite is writing - never from a
# build/gate/*/runner-process.txt a previous task left behind.
: > "$tmp/why"
ok=1
cases_token=
_self=runner-process.libretro.cases
_cases_ids="$root/data/expected/tests/runner-process.ids"

# cases_view <results> <pair-out> <findings-out>: 0 when every counted id in the ids file produced an `ok` result
# followed by a token and nothing else differs, 1 otherwise (with one `<token>: <detail>` line per finding in
# <findings-out>, and `<numerator> <denominator>` in <pair-out>). The ids file is read first (FNR == NR) so the
# two populations are built in ONE program from two named files.
cases_view() {
  : > "$3"
  awk -v self="$_self" -v numf="$2" -v failf="$3" '
    FNR == NR {
      if ($0 !~ /^#/ && NF > 0 && $1 ~ /^runner-process[.]libretro[.]/ && $1 != self) want[$1] = 1
      next
    }
    {
      if (prev ~ /^ok [0-9]+ runner-process[.]libretro[.]/ && $0 ~ /^# -- libretro/) {
        id = prev; sub(/^ok [0-9]+ /, "", id)
        if (id != self) tok[id] = 1
      }
      if ($0 ~ /^ok [0-9]+ runner-process[.]libretro[.]/) {
        id = $0; sub(/^ok [0-9]+ /, "", id)
        if (id != self) seen[id] = 1
      }
      prev = $0
    }
    END {
      n = 0
      for (id in seen) if (id in tok) n++
      for (id in seen) if (!(id in tok)) print "libretro-cases-token: " id > failf
      for (id in want) if (!(id in seen)) print "libretro-cases-missing: " id > failf
      for (id in seen) if (!(id in want)) print "libretro-cases-extra: " id > failf
      nd = 0; for (id in want) nd++
      printf "%d %d\n", n, nd > numf
      close(numf); close(failf)
    }
  ' "$_cases_ids" "$1"
  if [ -s "$3" ]; then
    while IFS= read -r _l; do why "${_l%%:*}" "${_l#*: }"; done < "$3"
    return 1
  fi
  return 0
}

if [ ! -f "$_cases_ids" ]; then
  ok=0; why libretro-cases-missing "no $_cases_ids"
else
  cases_view "$tmp/results" "$tmp/cases.pair" "$tmp/cases.bad" || ok=0
  read -r _cn _cd < "$tmp/cases.pair"
  if [ -z "${_cd:-}" ] || [ "$_cd" -lt 1 ]; then
    ok=0; why libretro-cases-missing "the ids file names no counted id, so the denominator is zero and the view compares nothing"
  fi
  # The two negative limbs, on SCRATCH copies of the results - never on the results itself. The id they operate on
  # is the first counted id the ids file names, so it is derived and never typed.
  _neg_id=$(awk -v self="$_self" '!/^#/ && NF && $1 ~ /^runner-process[.]libretro[.]/ && $1 != self { print $1; exit }' "$_cases_ids")
  _neg=0
  cp "$tmp/why" "$tmp/cases.accept.why" 2> /dev/null || : > "$tmp/cases.accept.why"
  : > "$tmp/cases.limb.why"
  if [ -z "$_neg_id" ]; then
    ok=0; why libretro-cases-vacuous 'the ids file names no counted id, so neither negative limb can be built'
  else
    # Limb 1: the contiguous run of `# -- libretro` lines immediately after that id's `ok` result is dropped, so the
    # id is counted and token-less. No `getline`, so no line is consumed and the rest of the stream is intact.
    awk -v id="$_neg_id" '
      {
        if (skipping && $0 ~ /^# -- libretro/) next
        skipping = 0
        print
        if ($0 ~ /^ok [0-9]+ /) { p = $0; sub(/^ok [0-9]+ /, "", p); if (p == id) skipping = 1 }
      }' "$tmp/results" > "$tmp/cases-neg-token.res"
    : > "$tmp/why"
    self_control_run libretro-cases-token libretro-cases-token cases_view "$tmp/cases-neg-token.res" "$tmp/cases-neg-token.pair" "$tmp/cases-neg-token.bad"
    if [ "$_sc" = ok ]; then
      _neg=$((_neg + 1))
    else
      ok=0; cat "$tmp/why" >> "$tmp/cases.limb.why"
    fi
    # Limb 2: that id's `ok` result AND its token lines are dropped, so the id is in the file and not in the results.
    awk -v id="$_neg_id" '
      {
        if ($0 ~ /^ok [0-9]+ /) { p = $0; sub(/^ok [0-9]+ /, "", p); if (p == id) { skipping = 1; next } }
        if (skipping && $0 ~ /^# -- libretro/) next
        skipping = 0
        print
      }' "$tmp/results" > "$tmp/cases-neg-missing.res"
    : > "$tmp/why"
    self_control_run libretro-cases-missing libretro-cases-missing cases_view "$tmp/cases-neg-missing.res" "$tmp/cases-neg-missing.pair" "$tmp/cases-neg-missing.bad"
    if [ "$_sc" = ok ]; then
      _neg=$((_neg + 1))
    else
      ok=0; cat "$tmp/why" >> "$tmp/cases.limb.why"
    fi
  fi
  cat "$tmp/cases.accept.why" > "$tmp/why"
  cat "$tmp/cases.limb.why" >> "$tmp/why"
  if [ "$_neg" -ne 2 ]; then
    ok=0
    why libretro-cases-vacuous "only $_neg of the view's two near-misses fired, so a vacuous comparison would have passed"
  fi
  if [ "$ok" -eq 1 ]; then
    cases_token="# -- libretro-cases=$_cn/$_cd negative=$_neg"
  fi
fi
result runner-process.libretro.cases
[ -z "$cases_token" ] || printf '%s\n' "$cases_token" >> "$tmp/results"

self_control exit-mismatch exit-code \
  check_scenario "$fakes/exit-mismatch.sh" fake-exit guest-assert-mismatch 10 guest-fail -
self_control no-report-end report-end \
  check_scenario "$fakes/no-report-end.sh" fake-end guest-assert-mismatch 10 guest-fail -
# One defect, two judged limbs: the outcome word stops being the expected one AND stops being a pair with exit 10.
self_control outcome-exit-disagree 'outcome outcome-exit-disagree' \
  check_scenario "$fakes/outcome-exit.sh" fake-pair guest-assert-mismatch 10 guest-fail -
self_control body-differs body-differs \
  check_repeat "$tmp" "$fakes/body.sh" fake-body diag-boot-pass "$tmp/runs/scen-diag-boot-pass.out"

# The host judge's two COMMITTED stand-ins (plan 15-02, TOOL-08, criterion 3.3): fake frontends written into $fakes
# by this suite and judged by the SAME check_host the real run is judged by. Each differs from a passing output in
# ONE limb, so a rejection for any other token means it differs in two places (self_control reports
# judge-wrong-reason) and a pass means the limb it was written to test is dead (judge-vacuous). No second .so is
# built, no fault site is added and no golden is added (GUARDRAILS 2.1). They are cases, not scratch probes.
cp "$root/data/golden/demo-lamp-tone-pass.digests" "$fakes/host.digests" || exit 1
{
  printf '#!/bin/sh\n'
  printf '# Fake frontend: the pass golden'"'"'s nine digest lines and frames 0 - a stub that rendered nothing.\n'
  printf 'printf "frames 0\\n"\n'
  printf 'grep "^digest[.]" "$(dirname "$0")/host.digests"\n'
} > "$fakes/host-vacuous.sh"
# The digest a poll-dropped host prints IS the empty chain's input digest, so this stand-in takes that value from the
# empty-poll run this suite has just made - never typed - and changes nothing else. With no value to substitute it
# prints the pass golden unchanged, so check_host ACCEPTS it and the case fails as judge-vacuous: the honest report
# of an empty-poll run that produced no input digest, rather than a rejection for a wrong reason.
_empty_input=$(sed -n 's/^digest[.]input //p' "$tmp/runs/host-empty.out" | head -n 1)
{
  printf '#!/bin/sh\n'
  printf '# Fake frontend: the pass golden'"'"'s nine digest lines with the input poll dropped, and frames 13.\n'
  printf 'printf "frames 13\\n"\n'
  if [ -n "$_empty_input" ]; then
    printf 'sed "s|^digest[.]input .*|digest.input %s|" "$(dirname "$0")/host.digests"\n' "$_empty_input"
  else
    printf 'cat "$(dirname "$0")/host.digests"\n'
  fi
} > "$fakes/host-digest-diff.sh"
# host_stand_in <slug>: run the fake frontend, require it to have printed something (a stand-in that produced no
# output would fail for the wrong reason), then judge its stdout with check_host.
host_stand_in() {
  run_one "$tmp" "fake-$1" "$fakes/$1.sh"
  if [ ! -s "$tmp/runs/fake-$1.out" ]; then
    why stand-in-empty "the fake frontend of $1 printed nothing"
    return 1
  fi
  check_host "$tmp/runs/fake-$1.out"
}
self_control host-vacuous frames-zero host_stand_in host-vacuous
self_control host-digest-diff digest-diff host_stand_in host-digest-diff
# The guard ON the guard (plan 15-04, review WR-02): a control is healthy only when the check's OBSERVED token set
# equals the DECLARED one, in both directions. Two limbs, over stand-ins this suite already has:
#   extra   - the pass golden's own lines with `frames 13` are an empty-poll output that dropped nothing, so
#             check_host_empty finds it identical to the pass golden (empty-poll-identical, the declared token) AND
#             still carrying the pass run's input (empty-poll-idle). Two limbs, and only the first is under test.
#   missing - the host-vacuous stand-in is declared to produce frames-zero AND digest-diff, but check_host returns at
#             frames-zero, so the digest limb is never exercised: a declaration that claimed it would report a limb as
#             covered that nothing tested.
# Without this id a self_control that only grepped for the intended token could not tell a one-limb stand-in from a
# two-limb one, which is the defect the review measured. Findings go to their own file because each self_control_run
# starts by clearing $tmp/why.
{ printf 'frames 13\n'; cat "$fakes/host.digests"; } > "$fakes/host-two-limb.out"
: > "$tmp/two.bad"
self_control_run host-two-limb empty-poll-identical check_host_empty "$fakes/host-two-limb.out"
case $_sc in
  ok) printf 'judge-two-limb: self_control accepted a stand-in that differs from a passing output in two limbs\n' >> "$tmp/two.bad" ;;
  wrong-reason) : ;;
  *) printf 'judge-two-limb: self_control refused the two-limb stand-in as %s, not judge-wrong-reason\n' "$_sc" >> "$tmp/two.bad" ;;
esac
self_control_run host-two-limb-missing 'frames-zero digest-diff' host_stand_in host-vacuous
case $_sc in
  ok) printf 'judge-two-limb: self_control accepted a declaration claiming a limb the check never exercised\n' >> "$tmp/two.bad" ;;
  wrong-reason) : ;;
  *) printf 'judge-two-limb: self_control refused the unexercised-limb declaration as %s, not judge-wrong-reason\n' "$_sc" >> "$tmp/two.bad" ;;
esac
: > "$tmp/why"
ok=1
if [ -s "$tmp/two.bad" ]; then ok=0; cat "$tmp/two.bad" > "$tmp/why"; fi
result runner-process.judge.host-two-limb
# Judge self-control of the round-trip comparison (plan 08-16, D-18): check_roundtrip must be shown to fail before it is trusted, twice. A fake runner
# that replays the report of ANOTHER scenario (diag-ctrl-psg-pass) for the hook run must be rejected for body-differs (the comparison with the plain
# report fails on a report that differs); a fake that replays the plain report unchanged, as a hook that never cut would, must be rejected for
# roundtrip-no-cut (equal reports are not enough: host.calls must show the cuts).
cp "$tmp/runs/scen-diag-ctrl-psg-pass.out" "$fakes/cps.report" 2> /dev/null || : > "$fakes/cps.report"
{
  printf '#!/bin/sh\n# Fake ivs-run: the report of another scenario.\n'
  printf 'cat "$(dirname "$0")/cps.report"\nexit 0\n'
} > "$fakes/rt-other.sh"
{
  printf '#!/bin/sh\n# Fake ivs-run: the plain report, as if the hook had never cut.\n'
  printf 'cat "$(dirname "$0")/dbp.report"\nexit 0\n'
} > "$fakes/rt-nocut.sh"
: > "$tmp/rt.bad"
rt_control() {
  _rtok=$1; shift
  : > "$tmp/why"
  if "$@"; then
    printf 'judge-vacuous: the check accepted the fake runner of %s\n' "$_rtok" >> "$tmp/rt.bad"
  elif ! grep -q -e "^$_rtok: " "$tmp/why"; then
    { printf 'judge-wrong-reason: the check failed, but without %s:\n' "$_rtok"; cat "$tmp/why"; } >> "$tmp/rt.bad"
  fi
}
rt_control body-differs check_roundtrip "$fakes/rt-other.sh" diag-boot-pass 600 2
rt_control roundtrip-no-cut check_roundtrip "$fakes/rt-nocut.sh" diag-boot-pass 600 2
cp "$tmp/rt.bad" "$tmp/why"
ok=1
[ ! -s "$tmp/rt.bad" ] || ok=0
result runner-process.judge.roundtrip-differs

# Outcome table anti-drift (D-20): `ivs-run --help` (the lines after its `outcomes (` line),
# the outcome table of docs/runner.md and data/expected/runner-outcomes.ids list the same
# `<outcome> <exit>` pairs in the same order.
: > "$tmp/why"
ok=1
run_one "$tmp" help "$ivs_run" --help
[ "$rc" -eq 0 ] || { ok=0; why help "ivs-run --help exit $rc"; }
sed -n '/^outcomes (/,$p' "$tmp/runs/help.out" | sed '1d' > "$tmp/help.pairs"
awk -F '|' '/^## Outcomes and exit codes/ { f = 1; next } /^## / { f = 0 }
  f && /^\| `/ { o = $2; e = $3; gsub(/[ `]/, "", o); gsub(/ /, "", e); print o, e }' \
  "$root/docs/runner.md" > "$tmp/docs.pairs"
[ -s "$tmp/pairs" ] || { ok=0; why outcomes "data/expected/runner-outcomes.ids lists no pair"; }
for src in help docs; do
  if ! cmp -s "$tmp/$src.pairs" "$tmp/pairs"; then
    ok=0
    why outcomes "$src pairs differ from runner-outcomes.ids (< $src, > inventory):"
    diff "$tmp/$src.pairs" "$tmp/pairs" >> "$tmp/why"
  fi
done
result runner-process.outcomes-consistent

# Every outcome has a demonstrating scenario that runs (skip run), and every scenario line names a
# pair of runner-outcomes.ids.
# check_covered <pairs> <scenario pairs>: every `<outcome> <exit>` line of <pairs> has a line
# `<outcome> <exit> run` in <scenario pairs> (outcome-uncovered), every scenario line names a pair
# (outcome-unknown) and <pairs> is not empty (outcomes). Appends findings to $tmp/why; returns 0
# when it adds none.
check_covered() {
  found=0
  while read -r o e; do
    grep -q -x -F -e "$o $e run" "$2" || why outcome-uncovered "no running scenario for $o $e"
  done < "$1"
  while read -r o e s; do
    grep -q -x -F -e "$o $e" "$1" || why outcome-unknown "scenario pair $o $e is not in runner-outcomes.ids"
  done < "$2"
  [ -s "$1" ] || why outcomes "data/expected/runner-outcomes.ids lists no pair"
  [ "$found" -eq 0 ]
}
: > "$tmp/why"
ok=1
awk '!/^#/ && NF { print $3, $2, $5 }' "$inv" > "$tmp/scen.pairs"
check_covered "$tmp/pairs" "$tmp/scen.pairs" || ok=0
result runner-process.outcomes-covered

# Judge self-control of outcomes-covered (plan 04-24, D-46): the scenario pairs without every
# scenario of the first outcome (a demonstrating scenario removed) must fail with
# outcome-uncovered.
o1=
read -r o1 e1 < "$tmp/pairs" || :
grep -v -x -F -e "$o1 ${e1:-} run" "$tmp/scen.pairs" > "$tmp/scen.dropped" || :
self_control outcome-uncovered outcome-uncovered check_covered "$tmp/pairs" "$tmp/scen.dropped"

# Judge self-controls of the metamorphic pair judge (plan 07-07, D-23, T-07-17): fake report pairs made from this run's reports of
# demo-lamp-tone-pass and demo-lamp-tone-idle, each with one defect, must be rejected by check_pair for the stated token, using the
# differ and equal lists of the pass and idle line of data/expected/scenario-pairs.ids.
lt_pass="$tmp/runs/scen-demo-lamp-tone-pass.out"
lt_idle="$tmp/runs/scen-demo-lamp-tone-idle.out"
lt_d=$(awk '$1 == "demo-lamp-tone-pass" && $2 == "demo-lamp-tone-idle" { sub(/^differ=/, "", $3); print $3; exit }' "$pairs")
lt_e=$(awk '$1 == "demo-lamp-tone-pass" && $2 == "demo-lamp-tone-idle" { sub(/^equal=/, "", $4); print $4; exit }' "$pairs")
lt_v=$(rkey "$lt_pass" digest.video)
lt_ev=$(rkey "$lt_pass" input.events)
awk -v v="$lt_v" '$1 == "digest.video" { print $1, v; next } { print }' "$lt_idle" > "$fakes/idle-video-equal.report" 2> /dev/null || : > "$fakes/idle-video-equal.report"
awk -v c="$((${lt_ev:-0} - 1))" '$1 == "input.consumed" { print $1, c; next } { print }' "$lt_pass" > "$fakes/pass-not-consumed.report" 2> /dev/null || : > "$fakes/pass-not-consumed.report"
awk '$1 == "output.audio.changes" { print $1, 3; next } { print }' "$lt_idle" > "$fakes/idle-audible.report" 2> /dev/null || : > "$fakes/idle-audible.report"
self_control pair-video-equal pair-not-different \
  check_pair demo-lamp-tone-pass demo-lamp-tone-idle "$lt_pass" "$fakes/idle-video-equal.report" "${lt_d:-}" "${lt_e:-}"
self_control input-not-consumed input-not-consumed \
  check_pair demo-lamp-tone-pass demo-lamp-tone-idle "$fakes/pass-not-consumed.report" "$lt_idle" "${lt_d:-}" "${lt_e:-}"
self_control idle-audible idle-audible \
  check_pair demo-lamp-tone-pass demo-lamp-tone-idle "$lt_pass" "$fakes/idle-audible.report" "${lt_d:-}" "${lt_e:-}"

# Judge self-control of the owner-helper cases (plan 07-11, D-31): a fake helper in its own scratch root that exits 0 where the real one must
# refuse (CI set) is rejected by or_judge for its exit code.
or_fake() {
  or_scratch
  printf '#!/bin/sh\nexit 0\n' > "$sr/tools/owner-run.sh"
  or_run fake true '' "$sr/refs/a" "$sr/refs/b"
  or_judge fake 2 '' "$or_ci_msg"
  _fj=$?
  or_end
  return "$_fj"
}
# One defect, two judged limbs: the helper exits 0 instead of 2 and prints none of the refusal line.
self_control owner-run-refusal 'owner-run-exit owner-run-stderr' or_fake

# ---- the inspection instrument (plan 18-02, TOOL-02, TOOL-09) ----
# The tool is build-only and driven by a script, so every case here drives it the way an operator would. The
# four ids assert a domain and never a bare exit status: a record count above zero, a tick domain (non-decreasing
# AND at least two distinct values - a constant column is non-decreasing and would assert nothing), a witness pair
# between two documents, and a byte equality. The tick domain lives in one function because the repeat-tick
# stand-in of the next plan is judged by the same code.

# ix_records <trace>: the end record's records= field, required above zero.
ix_records() {
  _rc=$(sed -n 's/^end .*records=\([0-9][0-9]*\).*/\1/p' "$1" | head -n 1)
  case $_rc in
    '' | *[!0-9]*) why trace-records "no records= field in the end record of $1"; return 1 ;;
  esac
  [ "$_rc" -gt 0 ] || { why trace-records "records=$_rc in $1"; return 1; }
  return 0
}

# ix_digests_equal <report a> <report b>: the nine `digest.` lines of each, required nine on each side before
# anything is compared (a silent empty extraction must not pass), then a byte equality. The trace-digests case
# and the poked-register stand-in are both judged by this one function, so the stand-in defeats the same code
# the real case trusts.
ix_digests_equal() {
  sed -n 's/^digest\.//p' "$1" > "$tmp/ix.digests.a"
  sed -n 's/^digest\.//p' "$2" > "$tmp/ix.digests.b"
  for _f in "$tmp/ix.digests.a" "$tmp/ix.digests.b"; do
    _nd=$(grep -c . "$_f")
    [ "$_nd" -eq 9 ] || { why digest-lines "$_f holds $_nd digest lines, expected 9"; return 1; }
  done
  cmp -s "$tmp/ix.digests.a" "$tmp/ix.digests.b" \
    || { why digest-differs "the nine digest lines of $1 and $2 differ"; return 1; }
  return 0
}

# ix_break_pair <break report> <trace>: the frozen page's pair in ONE assertion set, and reconciled with the
# trace's own end record so the two documents are compared rather than trusted. A matcher that always hits
# reports 1 where the answer is 0, so the pair fails on its second number - which is why the always-hits
# stand-in is judged by this function and not by a second one written for it.
ix_break_pair() {
  _bp=$(sed -n 's/^break\.hits //p' "$1" | head -n 1)
  _bq=$(sed -n 's/^break\.other\.hits //p' "$1" | head -n 1)
  case $_bp in '' | *[!0-9]*) why break-zero "no break.hits count in $1"; return 1 ;; esac
  case $_bq in '' | *[!0-9]*) why break-zero "no break.other.hits count in $1"; return 1 ;; esac
  # The pair, measured on this build: the reset entry at 1000 is executed once (an IAB, which is why the hit
  # rule names it) and 1002 is never executed. Typed here as the pinned expectation, not read from the listing.
  [ "$_bp $_bq" = '1 0' ] \
    || { why break-zero "the pair is '$_bp $_bq', expected '1 0' (a matcher that always hits reads 1 here)"; return 1; }
  _ep=$(sed -n 's/^end .*break_hits=\([0-9][0-9]*\).*/\1/p' "$2" | head -n 1)
  _eq=$(sed -n 's/^end .*other_hits=\([0-9][0-9]*\).*/\1/p' "$2" | head -n 1)
  [ "$_bp" = "$_ep" ] && [ "$_bq" = "$_eq" ] \
    || { why break-zero "the file-derived counts '$_bp $_bq' are not the trace's own in-run counts '$_ep $_eq'"; return 1; }
  return 0
}

# ix_tick_domain <trace>: the frozen page's fifth equality - access ticks non-decreasing AND not all equal.
# Both clauses, because monotonicity alone is satisfied by a trace that repeats one tick.
ix_tick_domain() {
  sed -n 's/^tick=\([0-9][0-9]*\) .*/\1/p' "$1" > "$tmp/ix.ticks"
  [ -s "$tmp/ix.ticks" ] || { why trace-ticks "no access records in $1"; return 1; }
  sort -n "$tmp/ix.ticks" > "$tmp/ix.ticks.sorted"
  cmp -s "$tmp/ix.ticks" "$tmp/ix.ticks.sorted" || { why trace-ticks "the access ticks of $1 are not non-decreasing"; return 1; }
  sort -u "$tmp/ix.ticks" > "$tmp/ix.ticks.distinct"
  [ "$(grep -c . "$tmp/ix.ticks.distinct")" -gt 1 ] \
    || { why trace-ticks "the access ticks of $1 hold one distinct value, so the trace asserts nothing"; return 1; }
  return 0
}

# ix_end_tick <trace> <report>: the frozen page's end-tick equality, in the two clauses the page pins -
# the last step record's `end` equals the end record's `tick`, and that number equals the report's own
# `step.<k>.now_ticks`. Both documents are read here, so the trace-records case and the committed
# target-instead-of-stop stand-in (inside the trace-state case) are judged by ONE function: the stand-in
# defeats the same code the real case trusts, which is what makes it a liveness guard rather than a
# second assertion written for it.
ix_end_tick() {
  sed -n 's/^step=[0-9][0-9]* target=[0-9][0-9]* end=\([0-9][0-9]*\) .*/\1/p' "$1" > "$tmp/ix.endtick.stepend"
  sed -n 's/^end tick=\([0-9][0-9]*\) .*/\1/p' "$1" > "$tmp/ix.endtick.endrec"
  cmp -s "$tmp/ix.endtick.stepend" "$tmp/ix.endtick.endrec" \
    || { why trace-end-tick "the end record's tick is not the last step record's end in $1"; return 1; }
  sed -n 's/^step\.1\.now_ticks //p' "$2" > "$tmp/ix.endtick.report"
  [ "$(grep -c . "$tmp/ix.endtick.report")" -eq 1 ] \
    || { why report-step "the report $2 holds no single step.1.now_ticks line"; return 1; }
  cmp -s "$tmp/ix.endtick.stepend" "$tmp/ix.endtick.report" \
    || { why trace-end-tick "the step record's end '$(head -n 1 "$tmp/ix.endtick.stepend")' is not the report's own step.1.now_ticks '$(head -n 1 "$tmp/ix.endtick.report")'"; return 1; }
  return 0
}

mkdir -p "$tmp/ix" || exit 1

# runner-process.inspect.trace-records: the tracer, end to end. Exit 0, a report that begins `ivsr 4` and ends
# `report.end <n>`, a trace whose records and units are above zero, a tick domain, one step record, the end
# record last, and the end tick equal to the step record's end equal to the report's own step.1.now_ticks.
: > "$tmp/why"
ok=1
if [ -z "$inspect" ]; then
  ok=0; why inspect-missing 'the ninth argument (ivs_inspect) is missing: the inspection cases cannot run'
else
  ixt="$tmp/ix/trace.ivst"
  rm -f "$ixt"
  run_one "$tmp" ix-trace "$inspect" trace "$scen/diag-boot-pass.ivss" --content-dir "$content" --out "$ixt"
  [ "$hung" -eq 0 ] || { ok=0; why hung "the trace run was stopped by the watchdog"; }
  [ "$rc" -eq 0 ] || { ok=0; why exit-code "the trace run exited $rc: $(sed -n '1p' "$tmp/runs/ix-trace.err")"; }
  [ -s "$ixt" ] || { ok=0; why no-output "the trace run wrote no trace"; }
  if [ "$ok" -eq 1 ]; then
    [ "$(sed -n '1p' "$tmp/runs/ix-trace.out")" = 'ivsr 4' ] \
      || { ok=0; why report-header "the report's first line is '$(sed -n '1p' "$tmp/runs/ix-trace.out")', not 'ivsr 4'"; }
    grep -q -E '^report\.end [0-9]+$' "$tmp/runs/ix-trace.out" \
      || { ok=0; why report-end "the report does not end with a report.end line"; }
    ix_records "$ixt" || ok=0
    _u=$(sed -n 's/^end .*units=\([0-9][0-9]*\).*/\1/p' "$ixt" | head -n 1)
    case $_u in
      '' | *[!0-9]*) ok=0; why trace-units "no units= field in the end record of the trace" ;;
      *) [ "$_u" -gt 0 ] || { ok=0; why trace-units "units=$_u in the trace"; } ;;
    esac
    ix_tick_domain "$ixt" || ok=0
    _ns=$(grep -c '^step=' "$ixt" || true)
    [ "$_ns" -eq 1 ] || { ok=0; why trace-steps "$_ns step records, expected 1"; }
    case $(sed -n '$p' "$ixt") in
      'end tick='*) ;;
      *) ok=0; why trace-end "the last line of the trace is not the end record" ;;
    esac
    # The end-tick equality, both clauses, through the one function the target-instead-of-stop stand-in in
    # the trace-state case is judged by. The witness pair is the trace's step end against the report's own
    # step.1.now_ticks, never a literal typed here.
    ix_end_tick "$ixt" "$tmp/runs/ix-trace.out" || ok=0
  fi
fi
result runner-process.inspect.trace-records

# runner-process.inspect.trace-digests: the tool's nine `digest.` lines against ivs-run's for the same scenario
# and the same content, nine on each side before anything is compared (a silent empty extraction must not pass),
# and a second traced run agreeing with the first - the traced and untraced runs of one scenario agree as well
# as the tool and the runner do.
: > "$tmp/why"
ok=1
if [ -z "$inspect" ]; then
  ok=0; why inspect-missing 'the ninth argument (ivs_inspect) is missing: the digest equality cannot be run'
else
  rm -f "$tmp/ix/trace2.ivst"
  run_one "$tmp" ix-run "$ivs_run" --content-dir "$content" "$scen/diag-boot-pass.ivss"
  [ "$hung" -eq 0 ] && [ "$rc" -eq 0 ] || { ok=0; why exit-code "ivs-run on the pass scenario exited $rc (hung $hung)"; }
  run_one "$tmp" ix-trace2 "$inspect" trace "$scen/diag-boot-pass.ivss" --content-dir "$content" --out "$tmp/ix/trace2.ivst"
  [ "$hung" -eq 0 ] && [ "$rc" -eq 0 ] || { ok=0; why exit-code "the second trace run exited $rc (hung $hung)"; }
  ix_digests_equal "$tmp/runs/ix-run.out" "$tmp/runs/ix-trace.out" || ok=0
  ix_digests_equal "$tmp/runs/ix-trace2.out" "$tmp/runs/ix-trace.out" || ok=0
fi
result runner-process.inspect.trace-digests

# runner-process.inspect.neg.inspect-output-tree: the three spellings of the frozen page - the literal path, a
# path through `..`, and a path through a symlink to a directory inside the tree - each refused with exit 1, an
# empty stdout, exactly one stderr line and no file left; then the positive beside it, the same write under the
# ignored refs/, which must be accepted. The probe path is removed at the start of every limb, because a leftover
# file would turn the next limb into an exists refusal and the case would pass for the wrong reason. Both probe
# paths are also held by the suite's EXIT trap (installed above, before any case runs), so an interrupted run
# cannot leave a rights-bearing `.ivst` in the work tree - which neither `git ls-files` nor `hygiene --tree` would
# see, because the extension is ignored.
: > "$tmp/why"
ok=1
if [ -z "$inspect" ]; then
  ok=0; why inspect-missing 'the ninth argument (ivs_inspect) is missing: the output policy cannot be run'
else
  mkdir -p "$root/build" "$root/refs" "$tmp/ix/linkdir" || exit 1
  ln -sfn "$root/build" "$tmp/ix/linkdir/inside" || exit 1
  _i=0
  for _p in "$root/build/$inspect_probe.ivst" "$root/tools/../build/$inspect_probe.ivst" \
            "$tmp/ix/linkdir/inside/inspect-probe.ivst"; do
    _i=$((_i + 1))
    rm -f "$root/build/$inspect_probe.ivst" "$root/tools/../build/$inspect_probe.ivst"
    run_one "$tmp" "ix-tree-$_i" "$inspect" trace "$scen/diag-boot-pass.ivss" --content-dir "$content" --out "$_p"
    [ "$rc" -eq 1 ] || { ok=0; why output-tree "spelling $_i ($_p) exited $rc, expected 1"; }
    [ ! -s "$tmp/runs/ix-tree-$_i.out" ] || { ok=0; why output-tree "spelling $_i ($_p) printed on stdout"; }
    grep -q -F -e 'ivs-inspect: inspect-output-tree: ' "$tmp/runs/ix-tree-$_i.err" \
      || { ok=0; why output-tree "spelling $_i ($_p) did not refuse with the tree token: $(sed -n '1p' "$tmp/runs/ix-tree-$_i.err")"; }
    [ "$(grep -c . "$tmp/runs/ix-tree-$_i.err")" -eq 1 ] \
      || { ok=0; why output-tree "spelling $_i ($_p) printed more than one stderr line"; }
    [ ! -e "$root/build/$inspect_probe.ivst" ] || { ok=0; why output-tree "spelling $_i ($_p) left a file behind"; }
  done
  rm -f "$root/refs/$inspect_probe.ivst"
  run_one "$tmp" ix-refs "$inspect" trace "$scen/diag-boot-pass.ivss" --content-dir "$content" \
    --out "$root/refs/$inspect_probe.ivst"
  [ "$hung" -eq 0 ] && [ "$rc" -eq 0 ] \
    || { ok=0; why output-tree "the write under refs/ exited $rc (hung $hung): $(sed -n '1p' "$tmp/runs/ix-refs.err")"; }
  [ -s "$root/refs/$inspect_probe.ivst" ] || { ok=0; why output-tree "the write under refs/ created no trace"; }
  rm -f "$root/refs/$inspect_probe.ivst"
fi
result runner-process.inspect.neg.inspect-output-tree

# runner-process.inspect.neg.inspect-output-exists: an existing file outside the tree is refused, and the refused
# run leaves it byte-identical - a writer that truncated first cannot pass on its exit status alone - while a path
# that does not exist is created.
: > "$tmp/why"
ok=1
if [ -z "$inspect" ]; then
  ok=0; why inspect-missing 'the ninth argument (ivs_inspect) is missing: the exists refusal cannot be run'
else
  printf 'keep this file\n' > "$tmp/ix/exists.ivst"
  cp "$tmp/ix/exists.ivst" "$tmp/ix/exists.before" || exit 1
  run_one "$tmp" ix-exists "$inspect" trace "$scen/diag-boot-pass.ivss" --content-dir "$content" \
    --out "$tmp/ix/exists.ivst"
  [ "$rc" -eq 1 ] || { ok=0; why output-exists "the existing-path run exited $rc, expected 1"; }
  grep -q -F -e 'ivs-inspect: inspect-output-exists: ' "$tmp/runs/ix-exists.err" \
    || { ok=0; why output-exists "the existing-path run did not refuse with the exists token: $(sed -n '1p' "$tmp/runs/ix-exists.err")"; }
  cmp -s "$tmp/ix/exists.ivst" "$tmp/ix/exists.before" \
    || { ok=0; why output-exists "the refused run changed the file it refused to overwrite"; }
  rm -f "$tmp/ix/fresh.ivst"
  run_one "$tmp" ix-fresh "$inspect" trace "$scen/diag-boot-pass.ivss" --content-dir "$content" \
    --out "$tmp/ix/fresh.ivst"
  [ "$hung" -eq 0 ] && [ "$rc" -eq 0 ] \
    || { ok=0; why output-exists "a path that did not exist exited $rc (hung $hung): $(sed -n '1p' "$tmp/runs/ix-fresh.err")"; }
  [ -s "$tmp/ix/fresh.ivst" ] || { ok=0; why output-exists "a path that did not exist was not created"; }
fi
result runner-process.inspect.neg.inspect-output-exists

# runner-process.inspect.trace-state: `--report` substitutes a stored report for the run's own as the oracle.
# The positive half: the report this run printed, handed back through the flag, must produce a trace
# byte-identical to the run without the flag - so the flag cannot turn a good run into a refusal, and the
# substitution is a substitution rather than a second oracle.
: > "$tmp/why"
ok=1
if [ -z "$inspect" ]; then
  ok=0; why inspect-missing 'the ninth argument (ivs_inspect) is missing: the stored-report case cannot be run'
else
  rm -f "$tmp/ix/state-plain.ivst" "$tmp/ix/state-report.ivst" "$tmp/ix/state.report"
  run_one "$tmp" ix-state-plain "$inspect" trace "$scen/diag-boot-pass.ivss" --content-dir "$content" \
    --out "$tmp/ix/state-plain.ivst"
  [ "$hung" -eq 0 ] && [ "$rc" -eq 0 ] \
    || { ok=0; why exit-code "the plain run exited $rc (hung $hung): $(sed -n '1p' "$tmp/runs/ix-state-plain.err")"; }
  cp "$tmp/runs/ix-state-plain.out" "$tmp/ix/state.report" 2> /dev/null || : > "$tmp/ix/state.report"
  [ -s "$tmp/ix/state.report" ] || { ok=0; why report-flag 'the plain run printed no report to hand back'; }
  if [ "$ok" -eq 1 ]; then
    run_one "$tmp" ix-state-report "$inspect" trace "$scen/diag-boot-pass.ivss" --content-dir "$content" \
      --out "$tmp/ix/state-report.ivst" --report "$tmp/ix/state.report"
    [ "$hung" -eq 0 ] && [ "$rc" -eq 0 ] \
      || { ok=0; why report-flag "the run with its own report as --report exited $rc (hung $hung): $(sed -n '1p' "$tmp/runs/ix-state-report.err")"; }
    cmp -s "$tmp/ix/state-report.ivst" "$tmp/ix/state-plain.ivst" \
      || { ok=0; why report-flag 'the run with --report produced a trace that differs from the run without it'; }
    # The end-tick equality's committed stand-in, as a second limb of THIS id rather than a new one (the
    # frozen page's guard 1, which named a stand-in that was never committed). It is a trace that steps to
    # the scenario's target instead of to the stop: BOTH the step record's `end` and the end record's `tick`
    # are set to the page's 16000, so the trace is internally consistent and only its disagreement with the
    # report's own `step.1.now_ticks` (2084) can refuse it - which is exactly the limb under test, and why a
    # monotonic or self-consistent trace cannot pass. Judged by ix_end_tick, the same function the
    # trace-records case uses, so the stand-in defeats the code the real case trusts. Declared token set:
    # trace-end-tick, and only that.
    sed 's/^\(step=[0-9][0-9]* target=[0-9][0-9]* end=\)[0-9][0-9]*\( .*\)$/\116000\2/; s/^\(end tick=\)[0-9][0-9]*\( .*\)$/\116000\2/' \
      "$tmp/ix/state-plain.ivst" > "$fakes/trace-target.ivst"
    if cmp -s "$fakes/trace-target.ivst" "$tmp/ix/state-plain.ivst"; then
      ok=0; why judge-vacuous 'the target-instead-of-stop trace is identical to the real one, so it stands in for nothing'
    else
      self_control_run trace-target-instead-of-stop trace-end-tick ix_end_tick \
        "$fakes/trace-target.ivst" "$tmp/ix/state.report"
      _scv=$_sc
      _scw=$(tr '\n' ' ' < "$tmp/why")
      : > "$tmp/why"
      case $_scv in
        ok) : ;;
        vacuous) ok=0; why judge-vacuous 'the end-tick equality accepted a trace whose step end and end tick disagree with the report' ;;
        *) ok=0; why judge-wrong-reason "the end-tick equality did not fail for exactly trace-end-tick: $_scw" ;;
      esac
    fi
  fi
fi
result runner-process.inspect.trace-state

# runner-process.inspect.break-pair: the breakpoint as a PAIR in one assertion set - hit 1 at 1000 and 0 at
# 1002 in the same report - with the in-run count (the trace's end record) and the file-derived count (the
# `break` report) reconciling, the latter's three copied keys each reconciled with the file independently;
# then
# the third limb, `inspect-break-empty` in BOTH directions the frozen page names - zero access records refused
# even when the end record declares records=5, one access record accepted even when it declares records=0 - so
# the refusal is decided on the records the file holds rather than on a declared field. That token's only case.
# The pair is measured on this build and pinned in ix_break_pair, never read from the listing.
: > "$tmp/why"
ok=1
if [ -z "$inspect" ]; then
  ok=0; why inspect-missing 'the ninth argument (ivs_inspect) is missing: the breakpoint pair cannot be run'
else
  rm -f "$tmp/ix/brk.ivst" "$tmp/ix/brk.brk"
  run_one "$tmp" ix-brk "$inspect" trace "$scen/diag-boot-pass.ivss" --content-dir "$content" \
    --out "$tmp/ix/brk.ivst" --break 1000 --other 1002
  [ "$hung" -eq 0 ] && [ "$rc" -eq 0 ] \
    || { ok=0; why exit-code "the armed run exited $rc (hung $hung): $(sed -n '1p' "$tmp/runs/ix-brk.err")"; }
  sed -n 's/^end .*break_hits=\([0-9][0-9]*\) other_pc=[0-9A-Fa-f]* other_hits=\([0-9][0-9]*\).*/\1 \2/p' \
    "$tmp/ix/brk.ivst" > "$tmp/ix.brk.endpair"
  [ "$(grep -c . "$tmp/ix.brk.endpair")" -eq 1 ] \
    || { ok=0; why break-pair 'the armed trace holds no single end record with both break counts'; }
  grep -q -x -F -e '1 0' "$tmp/ix.brk.endpair" \
    || { ok=0; why break-pair "the end record's pair is '$(cat "$tmp/ix.brk.endpair")', expected '1 0'"; }
  run_one "$tmp" ix-brkfile "$inspect" break --pc 1000 --other 1002 --trace "$tmp/ix/brk.ivst" \
    --out "$tmp/ix/brk.brk"
  [ "$hung" -eq 0 ] && [ "$rc" -eq 0 ] \
    || { ok=0; why break-pair "the file-derived break run exited $rc (hung $hung): $(sed -n '1p' "$tmp/runs/ix-brkfile.err")"; }
  ix_break_pair "$tmp/ix/brk.brk" "$tmp/ix/brk.ivst" || ok=0
  # The last three keys are COPIED from the trace's `end` record, so comparing each one to that same record
  # would compare a copy to its own source and could only fail if the copy itself were broken. Each is
  # compared instead to the thing it is a copy OF, read independently from the file: `break.records` to the
  # `tick=` records the file actually holds, `break.end_tick` to the last step record's `end` (which the page
  # pins equal to the end tick), and `break.steps` to the step records the file actually holds. Three
  # independent computations of three numbers, not three copies checked against themselves.
  _counted=$(grep -c '^tick=' "$tmp/ix/brk.ivst" || true)
  _reported=$(sed -n 's/^break\.records //p' "$tmp/ix/brk.brk" | head -n 1)
  case $_counted in
    '' | *[!0-9]*) ok=0; why break-pair 'the armed trace holds no access record to count against break.records' ;;
    *) [ "$_counted" -gt 0 ] \
         || { ok=0; why break-pair 'the armed trace holds no access record to count against break.records'; } ;;
  esac
  [ "$_reported" = "$_counted" ] \
    || { ok=0; why break-pair "break.records '$_reported' is not the $_counted access records the trace holds"; }
  _stepend=$(sed -n 's/^step=[0-9][0-9]* target=[0-9][0-9]* end=\([0-9][0-9]*\) .*/\1/p' "$tmp/ix/brk.ivst" | tail -n 1)
  _brkend=$(sed -n 's/^break\.end_tick //p' "$tmp/ix/brk.brk" | head -n 1)
  [ -n "$_stepend" ] || { ok=0; why break-pair 'the armed trace holds no step record end to reconcile break.end_tick with'; }
  [ "$_brkend" = "$_stepend" ] \
    || { ok=0; why break-pair "break.end_tick '$_brkend' is not the last step record's end '$_stepend'"; }
  _stepcount=$(grep -c '^step=' "$tmp/ix/brk.ivst" || true)
  _brksteps=$(sed -n 's/^break\.steps //p' "$tmp/ix/brk.brk" | head -n 1)
  [ "$_brksteps" = "$_stepcount" ] \
    || { ok=0; why break-pair "break.steps '$_brksteps' is not the $_stepcount step records the trace holds"; }
  # `inspect-break-empty`, both directions the frozen page names, and the refusal decided on the access
  # records the file HOLDS rather than on the `end` record's declared `records=` field. A declared field
  # that disagrees with the file is exactly what separates the two rules, so each limb makes the two
  # disagree: zero access records declared as five must be REFUSED (a declared-field rule reads 5 and
  # accepts), and one access record declared as zero must be ACCEPTED with its own count (a declared-field
  # rule reads 0 and refuses). The first limb's trace is the shape a tracer that recorded nothing writes;
  # the second's single record is a `fetch` at 1000, so the accepted count is the pair `1 0` and not a
  # bare exit status.
  printf 'end tick=0 records=5 units=0 steps=0 break_pc=none break_hits=0 other_pc=none other_hits=0\n' \
    > "$tmp/ix/empty.ivst"
  rm -f "$tmp/ix/empty.brk"
  run_one "$tmp" ix-brkempty "$inspect" break --pc 1000 --other 1002 --trace "$tmp/ix/empty.ivst" \
    --out "$tmp/ix/empty.brk"
  [ "$rc" -eq 1 ] \
    || { ok=0; why break-empty "a zero-record trace declaring records=5 exited $rc, expected 1: $(sed -n '1p' "$tmp/runs/ix-brkempty.err")"; }
  grep -q -F -e 'ivs-inspect: inspect-break-empty: ' "$tmp/runs/ix-brkempty.err" \
    || { ok=0; why break-empty "the zero-record trace was not refused by that token: $(sed -n '1p' "$tmp/runs/ix-brkempty.err")"; }
  [ ! -s "$tmp/runs/ix-brkempty.out" ] || { ok=0; why break-empty 'the refused run printed on stdout'; }
  [ ! -e "$tmp/ix/empty.brk" ] || { ok=0; why break-empty 'the refused run left an output file behind'; }
  printf 'tick=0 kind=fetch addr=1000 value=0000 wait=0 cycle=0 unit_start=0 unit_end=4\nend tick=0 records=0 units=1 steps=0 break_pc=none break_hits=0 other_pc=none other_hits=0\n' \
    > "$tmp/ix/one.ivst"
  rm -f "$tmp/ix/one.brk"
  run_one "$tmp" ix-brkone "$inspect" break --pc 1000 --other 1002 --trace "$tmp/ix/one.ivst" \
    --out "$tmp/ix/one.brk"
  [ "$hung" -eq 0 ] && [ "$rc" -eq 0 ] \
    || { ok=0; why break-empty "a one-record trace declaring records=0 exited $rc (hung $hung), and the page says it is not refused: $(sed -n '1p' "$tmp/runs/ix-brkone.err")"; }
  [ ! -s "$tmp/runs/ix-brkone.err" ] || { ok=0; why break-empty 'the one-record trace was refused on stderr'; }
  [ -s "$tmp/ix/one.brk" ] || { ok=0; why break-empty 'the one-record trace wrote no report'; }
  sed -n 's/^break\.hits \([0-9][0-9]*\)$/\1/p' "$tmp/ix/one.brk" > "$tmp/ix.one.hits"
  sed -n 's/^break\.other\.hits \([0-9][0-9]*\)$/\1/p' "$tmp/ix/one.brk" > "$tmp/ix.one.otherhits"
  [ "$(cat "$tmp/ix.one.hits" "$tmp/ix.one.otherhits" | tr '\n' ' ')" = '1 0 ' ] \
    || { ok=0; why break-empty "the one-record trace's pair is '$(cat "$tmp/ix.one.hits" 2> /dev/null) $(cat "$tmp/ix.one.otherhits" 2> /dev/null)', expected '1 0' for its single fetch at 1000"; }
fi
result runner-process.inspect.break-pair

# runner-process.inspect.break-noninterference: arming a breakpoint changes no access record and no digest.
# The nine `digest.` lines of the armed and unarmed reports are byte-identical, the access records are
# byte-identical, and the two trace files differ on exactly two diff lines - the end record removed and the
# end record added - so the breakpoint moved the two counts and nothing else. Asserted separately from the
# trace's own equalities, because a later implementation that re-stepped the machine under a breakpoint would
# break it silently.
: > "$tmp/why"
ok=1
if [ -z "$inspect" ]; then
  ok=0; why inspect-missing 'the ninth argument (ivs_inspect) is missing: the non-interference case cannot be run'
else
  rm -f "$tmp/ix/ni-plain.ivst" "$tmp/ix/ni-armed.ivst"
  run_one "$tmp" ix-ni-plain "$inspect" trace "$scen/diag-boot-pass.ivss" --content-dir "$content" \
    --out "$tmp/ix/ni-plain.ivst"
  [ "$hung" -eq 0 ] && [ "$rc" -eq 0 ] \
    || { ok=0; why exit-code "the unarmed run exited $rc (hung $hung): $(sed -n '1p' "$tmp/runs/ix-ni-plain.err")"; }
  run_one "$tmp" ix-ni-armed "$inspect" trace "$scen/diag-boot-pass.ivss" --content-dir "$content" \
    --out "$tmp/ix/ni-armed.ivst" --break 1000 --other 1002
  [ "$hung" -eq 0 ] && [ "$rc" -eq 0 ] \
    || { ok=0; why exit-code "the armed run exited $rc (hung $hung): $(sed -n '1p' "$tmp/runs/ix-ni-armed.err")"; }
  ix_digests_equal "$tmp/runs/ix-ni-armed.out" "$tmp/runs/ix-ni-plain.out" || ok=0
  sed -n '/^tick=/p' "$tmp/ix/ni-armed.ivst" > "$tmp/ix.ni.armed.acc"
  sed -n '/^tick=/p' "$tmp/ix/ni-plain.ivst" > "$tmp/ix.ni.plain.acc"
  [ -s "$tmp/ix.ni.armed.acc" ] || { ok=0; why break-moves 'the armed trace holds no access record'; }
  cmp -s "$tmp/ix.ni.armed.acc" "$tmp/ix.ni.plain.acc" \
    || { ok=0; why break-moves 'arming the breakpoint changed an access record'; }
  diff "$tmp/ix/ni-armed.ivst" "$tmp/ix/ni-plain.ivst" > "$tmp/ix.ni.diff" 2>&1 || true
  grep -E '^[<>] ' "$tmp/ix.ni.diff" > "$tmp/ix.ni.lines" || true
  [ "$(grep -c . "$tmp/ix.ni.lines")" -eq 2 ] \
    || { ok=0; why break-moves "the two traces differ on $(grep -c . "$tmp/ix.ni.lines") lines, expected the end record only"; }
  grep -q -E '^[<>] end tick=' "$tmp/ix.ni.lines" \
    || { ok=0; why break-moves 'the armed and unarmed traces differ on a line that is not the end record'; }
fi
result runner-process.inspect.break-noninterference

# runner-process.inspect.step: the `step` surface, reconciled with two other documents rather than with
# literals. `step.units` equals the trace's own `units` (a reconciliation between two subcommands), `step.ticks`
# equals the trace's end tick, `step.halted yes`, the seven registers equal the scenario's own `assert reg`
# lines and `step.mem.0200` its `assert mem 0200` line - all extracted with sed into files and compared, so no
# witness value is typed into this script.
: > "$tmp/why"
ok=1
if [ -z "$inspect" ]; then
  ok=0; why inspect-missing 'the ninth argument (ivs_inspect) is missing: the step surface cannot be run'
else
  rm -f "$tmp/ix/step-trace.ivst" "$tmp/ix/step.report"
  run_one "$tmp" ix-step-trace "$inspect" trace "$scen/diag-boot-pass.ivss" --content-dir "$content" \
    --out "$tmp/ix/step-trace.ivst"
  [ "$hung" -eq 0 ] && [ "$rc" -eq 0 ] \
    || { ok=0; why exit-code "the trace the step case reads exited $rc (hung $hung): $(sed -n '1p' "$tmp/runs/ix-step-trace.err")"; }
  sed -n 's/^end .*units=\([0-9][0-9]*\).*/\1/p' "$tmp/ix/step-trace.ivst" > "$tmp/ix.step.units"
  [ "$(grep -c . "$tmp/ix.step.units")" -eq 1 ] \
    || { ok=0; why step-units 'the trace holds no single units= field to reconcile against'; }
  run_one "$tmp" ix-step "$inspect" step "$scen/diag-boot-pass.ivss" --content-dir "$content" \
    --units "$(cat "$tmp/ix.step.units")" --peek 0200 16
  [ "$hung" -eq 0 ] && [ "$rc" -eq 0 ] \
    || { ok=0; why exit-code "the step run exited $rc (hung $hung): $(sed -n '1p' "$tmp/runs/ix-step.err")"; }
  cp "$tmp/runs/ix-step.out" "$tmp/ix/step.report" 2> /dev/null || : > "$tmp/ix/step.report"
  sed -n 's/^step\.units //p' "$tmp/ix/step.report" > "$tmp/ix.step.reported"
  cmp -s "$tmp/ix.step.reported" "$tmp/ix.step.units" \
    || { ok=0; why step-units "step.units '$(cat "$tmp/ix.step.reported" 2> /dev/null)' is not the trace's own '$(cat "$tmp/ix.step.units")'"; }
  sed -n 's/^end tick=\([0-9][0-9]*\) .*/\1/p' "$tmp/ix/step-trace.ivst" > "$tmp/ix.step.endtick"
  sed -n 's/^step\.ticks //p' "$tmp/ix/step.report" > "$tmp/ix.step.ticks"
  cmp -s "$tmp/ix.step.ticks" "$tmp/ix.step.endtick" \
    || { ok=0; why step-ticks "step.ticks '$(cat "$tmp/ix.step.ticks" 2> /dev/null)' is not the trace's end tick '$(cat "$tmp/ix.step.endtick")'"; }
  grep -q -x -F -e 'step.halted yes' "$tmp/ix/step.report" \
    || { ok=0; why step-halted "the scenario stops halted and the step report says '$(sed -n 's/^step\.halted //p' "$tmp/ix/step.report")'"; }
  sed -n 's/^assert reg R\([0-6]\) == \([0-9A-F]\{4\}\)$/\1 \2/p' "$scen/diag-boot-pass.ivss" > "$tmp/ix.step.wantreg"
  [ "$(grep -c . "$tmp/ix.step.wantreg")" -eq 7 ] \
    || { ok=0; why step-reg "the scenario states $(grep -c . "$tmp/ix.step.wantreg") register asserts, expected 7"; }
  while read -r _r _v; do
    grep -q -x -F -e "step.reg.R$_r $_v" "$tmp/ix/step.report" \
      || { ok=0; why step-reg "step.reg.R$_r is not the scenario's own $_v: $(sed -n "s/^step\.reg\.R$_r //p" "$tmp/ix/step.report")"; }
  done < "$tmp/ix.step.wantreg"
  sed -n 's/^assert mem 0200 == \([0-9A-F]\{4\}\)$/step.mem.0200 \1/p' "$scen/diag-boot-pass.ivss" > "$tmp/ix.step.wantmem"
  [ "$(grep -c . "$tmp/ix.step.wantmem")" -eq 1 ] \
    || { ok=0; why step-mem 'the scenario states no single `assert mem 0200` line to use as the witness'; }
  grep -q -x -F -e "$(cat "$tmp/ix.step.wantmem")" "$tmp/ix/step.report" \
    || { ok=0; why step-mem "step.mem.0200 is not the scenario's own value: $(sed -n 's/^step\.mem\.0200 //p' "$tmp/ix/step.report")"; }
fi
result runner-process.inspect.step

# runner-process.inspect.surface: the command surface and the token coverage, in both directions. `--help`
# names the four subcommands; an unknown subcommand and a `break` without `--pc` each exit 2 with a usage
# line and no token; and every token the tool can print for all four subcommands is named in the frozen
# page's block, and every token that block names is one the tool can print. All five are compared in both
# directions, `inspect-dis-row` included: 18-03 landed the `dis` surface in this phase, so the two sets are
# identical and an exclusion would be dead leniency on the phase's own token - a rename or a removal of the
# disassembly refusal would go unnoticed by the only id that compares the two sets.
: > "$tmp/why"
ok=1
if [ -z "$inspect" ]; then
  ok=0; why inspect-missing 'the ninth argument (ivs_inspect) is missing: the command surface cannot be run'
else
  run_one "$tmp" ix-help "$inspect" --help
  [ "$hung" -eq 0 ] && [ "$rc" -eq 0 ] || { ok=0; why surface "--help exited $rc (hung $hung)"; }
  [ ! -s "$tmp/runs/ix-help.err" ] || { ok=0; why surface '--help wrote on stderr'; }
  for _s in trace break dis step; do
    grep -q -F -e "ivs-inspect $_s " "$tmp/runs/ix-help.out" \
      || { ok=0; why surface "--help does not name the $_s subcommand"; }
  done
  run_one "$tmp" ix-usage "$inspect" nosuchsubcommand
  [ "$rc" -eq 2 ] || { ok=0; why surface "an unknown subcommand exited $rc, expected 2"; }
  [ ! -s "$tmp/runs/ix-usage.out" ] || { ok=0; why surface 'an unknown subcommand printed on stdout'; }
  grep -q -F -e 'usage' "$tmp/runs/ix-usage.err" || { ok=0; why surface 'an unknown subcommand printed no usage line'; }
  [ "$(grep -c -E '^ivs-inspect: [a-z][a-z-]*: ' "$tmp/runs/ix-usage.err" || true)" -eq 0 ] \
    || { ok=0; why surface 'an unknown subcommand printed a refusal token'; }
  run_one "$tmp" ix-usage-break "$inspect" break --other 1002 --trace "$tmp/ix/brk.ivst" --out "$tmp/ix/x.brk"
  [ "$rc" -eq 2 ] || { ok=0; why surface "a break without --pc exited $rc, expected 2"; }
  # The extraction. `-h` is load-bearing: grep -o prints the file name before each match when its argument
  # list holds more than one file, and tools/inspect/*.c holds three since 18-03, so without it every token
  # would read `tools/inspect/inspect.c:inspect-output-tree` and look undocumented.
  sed -n '/^## Refusal tokens/,/^## Liveness guards/p' "$root/docs/inspection.md" \
    | grep -o -E 'inspect-[a-z-]+' | sort -u > "$tmp/ix.doc.tokens"
  grep -h -o -E '"inspect-[a-z-]+"' "$root"/tools/inspect/*.c | tr -d '"' | sort -u > "$tmp/ix.src.tokens"
  [ "$(grep -c . "$tmp/ix.doc.tokens")" -eq 5 ] \
    || { ok=0; why surface-tokens "the frozen page's block holds $(grep -c . "$tmp/ix.doc.tokens") tokens, expected 5"; }
  [ "$(grep -c . "$tmp/ix.src.tokens")" -eq 5 ] \
    || { ok=0; why surface-tokens "the extraction found $(grep -c . "$tmp/ix.src.tokens") tokens in tools/inspect/*.c, expected 5"; }
  comm -13 "$tmp/ix.doc.tokens" "$tmp/ix.src.tokens" > "$tmp/ix.undoc.tokens"
  [ ! -s "$tmp/ix.undoc.tokens" ] \
    || { ok=0; why surface-tokens "the tool prints a token the frozen page does not name: $(tr '\n' ' ' < "$tmp/ix.undoc.tokens")"; }
  comm -23 "$tmp/ix.doc.tokens" "$tmp/ix.src.tokens" > "$tmp/ix.unprinted.tokens"
  [ ! -s "$tmp/ix.unprinted.tokens" ] \
    || { ok=0; why surface-tokens "the frozen page names a token the tool cannot print: $(tr '\n' ' ' < "$tmp/ix.unprinted.tokens")"; }
fi
result runner-process.inspect.surface

# runner-process.present.neg.present-output-tree: the presentation limb's output policy, its CI refusal, its
# two caps and its removal, in ONE id (plan 23-02, TOOL-10, D23-07, D23-08, D23-09). The frozen page is
# docs/presenting.md: three refusal tokens, each beside the boundary that must still be accepted, and two
# caps that are a bound and never a truncation. The three tree spellings are the page's own - the literal
# path, a path through `..`, and a path through a symlink to a directory inside the tree - and the fourth
# limb is the case the page states in words, "a parent that cannot be resolved is a refusal and never a blind
# write" (CR-01), and the fifth is F-01's: the parent is replaced DURING the run, which the pre-check cannot
# see, and the create must still land nowhere but the directory containment approved. The probe
# paths are cleared before every limb, because a leftover file would turn the next limb into an exists
# refusal and the case would pass for the wrong reason. Both probe paths inside the work tree are also
# held by the suite's EXIT trap.
#
# Every invocation goes through pr_run, which passes `env "CI=" "GITHUB_ACTIONS="` the way the owner-run
# cases do. That is load-bearing and not stylistic: run_one clears neither variable, .github/workflows/
# gate.yml runs `sh tools/gate.sh` inside GitHub Actions where `CI=true` is exported, and the limb refuses
# first when either is non-empty - so an unqualified invocation would pass locally and fail in CI. Exactly
# one limb sets CI=1 and one sets GITHUB_ACTIONS=1, and both must refuse.
#
# The four readings this case takes of the two outputs are the ONLY ones the frozen page permits: the
# `.ppm`'s `P6` magic and its exact ivs_frameppm_bound(159, 96) size, the `.wav`'s `RIFF` magic with its
# rate and its 44 + 2n length, and non-emptiness. No pixel, no sample, no digest: a picture or a sound a
# person judges is never evidence.
: > "$tmp/why"
ok=1
if [ -z "$present" ]; then
  ok=0; why present-missing 'the tenth argument (ivs_present) is missing: the output policy cannot be run'
else
  mkdir -p "$root/build" "$root/refs" "$tmp/pr" "$tmp/pr/linkdir" || exit 1
  ln -sfn "$root/build" "$tmp/pr/linkdir/inside" || exit 1
  or_img "$tmp/pr/e.bin" 8192
  or_img "$tmp/pr/g.bin" 2048
  # pr_run <name> <CI> <GITHUB_ACTIONS> <arguments...>: the limb as run pr-<name>. The two variables are the
  # helper's second and third arguments so a limb that wants CI=1 says so at the call site; every other
  # invocation passes '' ''. $present is the resolved absolute path, because run_one cds into $tmp.
  pr_run() {
    _pn=$1; _pc=$2; _pg=$3; shift 3
    run_one "$tmp" "pr-$_pn" env "CI=$_pc" "GITHUB_ACTIONS=$_pg" "TMPDIR=$tmp/pr" "$present" "$@"
  }
  pr_clear() {
    rm -rf "$root/build/$present_probe-nodir"
    rm -f "$root/build/$present_probe.ppm" "$root/build/$present_probe.wav" "$root/refs/$present_probe.ppm" \
      "$root/refs/$present_probe.wav" "$tmp/pr/a.ppm" "$tmp/pr/a.wav" "$tmp/pr/removal.ppm"
  }
  # pr_quiet <name> <reason>: the run printed nothing on stdout and exactly one stderr line.
  pr_quiet() {
    [ ! -s "$tmp/runs/pr-$1.out" ] || { ok=0; why "$2" "$1 printed on stdout"; }
    [ "$(grep -c . "$tmp/runs/pr-$1.err")" -eq 1 ] || { ok=0; why "$2" "$1 did not print exactly one stderr line"; }
  }
  # pr_no_token <name> <reason>: the one stderr line carries no refusal token. Separate from pr_quiet because
  # the three output refusals DO carry one - that is what a named refusal is - so a shared token check would
  # make every tree limb fail on the token it is supposed to print.
  pr_no_token() {
    if grep -q -E 'present-[a-z-]+' "$tmp/runs/pr-$1.err"; then ok=0; why "$2" "$1 printed a refusal token"; fi
  }
  # (a) the CI refusal, in both variables, and no file either way.
  pr_clear
  pr_run ci 1 '' --exec "$tmp/pr/e.bin" --grom "$tmp/pr/g.bin" --frames 2 \
    --frame-out "$root/refs/$present_probe.ppm" --audio-out "$root/refs/$present_probe.wav"
  [ "$hung" -eq 0 ] && [ "$rc" -eq 2 ] || { ok=0; why ci-refusal "CI=1 exited $rc (hung $hung), expected 2"; }
  pr_quiet ci ci-refusal
  pr_no_token ci ci-refusal
  grep -q -F -e 'ivs-present: refusing to run in CI' "$tmp/runs/pr-ci.err" \
    || { ok=0; why ci-refusal "CI=1 did not refuse with the CI line: $(sed -n '1p' "$tmp/runs/pr-ci.err")"; }
  [ ! -e "$root/refs/$present_probe.ppm" ] && [ ! -e "$root/refs/$present_probe.wav" ] \
    || { ok=0; why ci-refusal 'CI=1 created an output file'; }
  pr_clear
  pr_run gha '' 1 --exec "$tmp/pr/e.bin" --grom "$tmp/pr/g.bin" --frames 2 \
    --frame-out "$root/refs/$present_probe.ppm" --audio-out "$root/refs/$present_probe.wav"
  [ "$hung" -eq 0 ] && [ "$rc" -eq 2 ] || { ok=0; why ci-refusal "GITHUB_ACTIONS=1 exited $rc (hung $hung), expected 2"; }
  pr_quiet gha ci-refusal
  pr_no_token gha ci-refusal
  grep -q -F -e 'ivs-present: refusing to run in CI' "$tmp/runs/pr-gha.err" \
    || { ok=0; why ci-refusal "GITHUB_ACTIONS=1 did not refuse with the CI line: $(sed -n '1p' "$tmp/runs/pr-gha.err")"; }
  [ ! -e "$root/refs/$present_probe.ppm" ] && [ ! -e "$root/refs/$present_probe.wav" ] \
    || { ok=0; why ci-refusal 'GITHUB_ACTIONS=1 created an output file'; }
  # (b) the three spellings of an in-tree output, each refused with the tree token and no file left.
  _i=0
  for _p in "$root/build/$present_probe.ppm" "$root/tools/../build/$present_probe.ppm" \
            "$tmp/pr/linkdir/inside/present-probe.ppm"; do
    _i=$((_i + 1))
    pr_clear
    pr_run "tree$_i" '' '' --exec "$tmp/pr/e.bin" --grom "$tmp/pr/g.bin" --frames 2 \
      --frame-out "$_p" --audio-out "$root/refs/$present_probe.wav"
    [ "$rc" -eq 1 ] || { ok=0; why output-tree "spelling $_i ($_p) exited $rc, expected 1"; }
    pr_quiet "tree$_i" output-tree
    grep -q -F -e 'ivs-present: present-output-tree: ' "$tmp/runs/pr-tree$_i.err" \
      || { ok=0; why output-tree "spelling $_i ($_p) did not refuse with the tree token: $(sed -n '1p' "$tmp/runs/pr-tree$_i.err")"; }
    [ ! -e "$root/build/$present_probe.ppm" ] || { ok=0; why output-tree "spelling $_i ($_p) left a file behind"; }
    [ ! -e "$root/refs/$present_probe.wav" ] \
      || { ok=0; why output-tree "spelling $_i ($_p) created the accepted output before refusing"; }
  done
  # (b2) the case the page states in words rather than as a path spelling: "A parent that cannot be resolved
  # is a refusal and never a blind write" (docs/presenting.md:94), and a refusal is exit 1 with one tokened
  # line (:62). This limb is CR-01's: before the fix the same invocation printed an untokened exit 2, so a
  # script that tells a refusal from a file error read a containment refusal as a file error. The parent does
  # not exist, so nothing can be created there either way - which is why the two absences below are asserted
  # as well as the token: both outputs are still decided before either is opened.
  pr_clear
  pr_run nodir '' '' --exec "$tmp/pr/e.bin" --grom "$tmp/pr/g.bin" --frames 2 \
    --frame-out "$root/build/$present_probe-nodir/$present_probe.ppm" --audio-out "$root/refs/$present_probe.wav"
  [ "$hung" -eq 0 ] && [ "$rc" -eq 1 ] \
    || { ok=0; why output-tree "an unresolvable output parent exited $rc (hung $hung), expected 1: $(sed -n '1p' "$tmp/runs/pr-nodir.err")"; }
  pr_quiet nodir output-tree
  grep -q -F -e 'ivs-present: present-output-tree: ' "$tmp/runs/pr-nodir.err" \
    || { ok=0; why output-tree "an unresolvable output parent did not refuse with the tree token: $(sed -n '1p' "$tmp/runs/pr-nodir.err")"; }
  [ ! -e "$root/build/$present_probe-nodir" ] || { ok=0; why output-tree 'an unresolvable output parent was created'; }
  [ ! -e "$root/refs/$present_probe.wav" ] \
    || { ok=0; why output-tree 'an unresolvable output parent created the accepted output before refusing'; }
  # (b3) F-01's limb: the output's parent directory is REPLACED while the run is in progress. The approved
  # directory is made, the run is started with the 2596-frame count (3.43 s measured), and 0.4 s in the
  # parent is removed and replaced by a symlink to the tracked runner/ directory. Before the fix the create
  # followed the path string and wrote a 45,806-byte picture and a 4,158,998-byte sound inside runner/ with
  # exit 0, git status silent and the gate green (23-SECURITY.md F-01); the limb failed on exactly that.
  # After it, the approved parent is held as an O_DIRECTORY descriptor across the run and the create is
  # `openat` on that descriptor, so the swap cannot be followed: it is refused with the tree token and
  # nothing is created.
  #
  # What IS raced: the instant the swap lands, 0.4 s into a run measured at 3.43 s (an 8.5x margin). The
  # assertions are timing-independent in both directions -- a swap that lands before the pre-check is refused
  # by the containment check (the parent is then a symlink into the tree) and one that lands after it is
  # refused by the create-time identity re-check, and neither leaves a file -- so the case cannot pass for
  # the wrong reason. What is NOT raced: the microseconds between that re-check and the openat. The
  # descriptor is what makes that window harmless (openat cannot leave the approved directory) but no
  # committed case can pin a window that narrow, and this comment says so rather than implying it is tested.
  # A run that finished before the swap would exit 0 and fail the first assertion below, so the limb reports
  # a false pass as a failure and never the other way round.
  pr_clear
  rm -rf "$tmp/pr/race"
  rm -f "$root/runner/$present_probe.ppm" "$root/runner/$present_probe.wav"
  mkdir -p "$tmp/pr/race" || exit 1
  ( sleep 0.4; rm -rf "$tmp/pr/race"; ln -s "$root/runner" "$tmp/pr/race" ) > /dev/null 2>&1 &
  _swapper=$!
  pr_run race '' '' --exec "$tmp/pr/e.bin" --grom "$tmp/pr/g.bin" --frames 2596 \
    --frame-out "$tmp/pr/race/present-probe.ppm" --audio-out "$tmp/pr/race/present-probe.wav"
  wait "$_swapper" 2> /dev/null
  [ "$hung" -eq 0 ] || { ok=0; why output-tree 'the mid-run parent swap was stopped by the watchdog'; }
  [ -L "$tmp/pr/race" ] \
    || { ok=0; why output-tree 'the mid-run parent swap did not take place, so this limb asserted nothing'; }
  [ "$rc" -eq 1 ] \
    || { ok=0; why output-tree "the mid-run parent swap exited $rc, expected 1 (a run that reports success has written into a directory nobody approved): $(sed -n '1p' "$tmp/runs/pr-race.err")"; }
  pr_quiet race output-tree
  grep -q -F -e 'ivs-present: present-output-tree: ' "$tmp/runs/pr-race.err" \
    || { ok=0; why output-tree "the mid-run parent swap did not refuse with the tree token: $(sed -n '1p' "$tmp/runs/pr-race.err")"; }
  [ ! -e "$root/runner/$present_probe.ppm" ] && [ ! -e "$root/runner/$present_probe.wav" ] \
    || { ok=0; why output-tree 'the mid-run parent swap put a presented file inside runner/, which is a tracked path'; }
  rm -rf "$tmp/pr/race"
  # (c) the positive beside them: the ignored refs/ write, which must be accepted, and the four permitted
  # readings of what it wrote.
  pr_clear
  pr_run refs '' '' --exec "$tmp/pr/e.bin" --grom "$tmp/pr/g.bin" --frames 2 \
    --frame-out "$root/refs/$present_probe.ppm" --audio-out "$root/refs/$present_probe.wav"
  [ "$hung" -eq 0 ] && [ "$rc" -eq 0 ] \
    || { ok=0; why output-tree "the write under refs/ exited $rc (hung $hung): $(sed -n '1p' "$tmp/runs/pr-refs.err")"; }
  [ -s "$root/refs/$present_probe.ppm" ] || { ok=0; why output-tree 'the write under refs/ created no picture'; }
  [ -s "$root/refs/$present_probe.wav" ] || { ok=0; why output-tree 'the write under refs/ created no sound'; }
  [ "$(head -c 2 "$root/refs/$present_probe.ppm")" = 'P6' ] || { ok=0; why output-tree 'the picture does not begin with P6'; }
  _ppm_size=$(wc -c < "$root/refs/$present_probe.ppm" | tr -d ' ')
  [ "$_ppm_size" = 91599 ] \
    || { ok=0; why output-tree "the picture is $_ppm_size bytes, not ivs_frameppm_bound(159, 192) = 91599"; }
  [ "$(head -c 4 "$root/refs/$present_probe.wav")" = 'RIFF' ] || { ok=0; why output-tree 'the sound does not begin with RIFF'; }
  _rate=$(od -An -tu4 -j24 -N4 "$root/refs/$present_probe.wav" | tr -d ' ')
  [ "$_rate" = 48000 ] || { ok=0; why output-tree "the sound declares rate $_rate, not 48000"; }
  _wav_size=$(wc -c < "$root/refs/$present_probe.wav" | tr -d ' ')
  [ "$_wav_size" -ge 44 ] && [ $(((_wav_size - 44) % 2)) -eq 0 ] \
    || { ok=0; why output-tree "the sound is $_wav_size bytes, not 44 + 2n"; }
  # (d1) the frame cap: two usage errors, and the legal count beside them that must be accepted.
  for _f in 3601 0; do
    pr_clear
    pr_run "fc$_f" '' '' --exec "$tmp/pr/e.bin" --grom "$tmp/pr/g.bin" --frames "$_f" \
      --frame-out "$tmp/pr/a.ppm" --audio-out "$tmp/pr/a.wav"
    [ "$rc" -eq 2 ] || { ok=0; why bounds-cap "--frames $_f exited $rc, expected 2"; }
    pr_quiet "fc$_f" bounds-cap
    pr_no_token "fc$_f" bounds-cap
    grep -q -F -e 'ivs-present: usage error' "$tmp/runs/pr-fc$_f.err" \
      || { ok=0; why bounds-cap "--frames $_f did not print a usage error: $(sed -n '1p' "$tmp/runs/pr-fc$_f.err")"; }
    [ ! -e "$tmp/pr/a.ppm" ] && [ ! -e "$tmp/pr/a.wav" ] || { ok=0; why bounds-cap "--frames $_f created a file"; }
  done
  pr_clear
  pr_run f100 '' '' --exec "$tmp/pr/e.bin" --grom "$tmp/pr/g.bin" --frames 100 \
    --frame-out "$tmp/pr/a.ppm" --audio-out "$tmp/pr/a.wav"
  [ "$hung" -eq 0 ] && [ "$rc" -eq 0 ] && [ -s "$tmp/pr/a.ppm" ] && [ -s "$tmp/pr/a.wav" ] \
    || { ok=0; why bounds-cap "--frames 100 exited $rc (hung $hung), expected 0 with both files"; }
  # (d1b) the accepted count NEAREST the byte cap, which is the only limb that can catch a cap that binds too
  # early (IN-07): 2596 frames is the largest count the 4,194,304-byte cap admits - its projected sound is
  # under the cap and its measured sound is 4,158,998 bytes - and 2597 is the first it refuses, projecting
  # 4,195,706 bytes. Without this limb a check comparing `2 x bound + 44` would pass every other limb while
  # silently refusing legal runs.
  pr_clear
  pr_run f2596 '' '' --exec "$tmp/pr/e.bin" --grom "$tmp/pr/g.bin" --frames 2596 \
    --frame-out "$tmp/pr/a.ppm" --audio-out "$tmp/pr/a.wav"
  [ "$hung" -eq 0 ] && [ "$rc" -eq 0 ] && [ -s "$tmp/pr/a.ppm" ] && [ -s "$tmp/pr/a.wav" ] \
    || { ok=0; why bounds-cap "--frames 2596 exited $rc (hung $hung), expected 0 with both files: $(sed -n '1p' "$tmp/runs/pr-f2596.err")"; }
  # (d2) the byte cap: a LEGAL frame count whose projected sound (4,846,784 bytes) exceeds the
  # 4194304-byte cap. This is why the constant is 4 MiB and not 16 MiB - a cap the fixed profile can never
  # reach is a cap no case can falsify.
  pr_clear
  pr_run b3000 '' '' --exec "$tmp/pr/e.bin" --grom "$tmp/pr/g.bin" --frames 3000 \
    --frame-out "$tmp/pr/a.ppm" --audio-out "$tmp/pr/a.wav"
  [ "$rc" -eq 2 ] || { ok=0; why bounds-cap "--frames 3000 exited $rc, expected 2"; }
  pr_quiet b3000 bounds-cap
  pr_no_token b3000 bounds-cap
  grep -q -F -e '4194304-byte cap' "$tmp/runs/pr-b3000.err" \
    || { ok=0; why bounds-cap "--frames 3000 did not name the byte cap: $(sed -n '1p' "$tmp/runs/pr-b3000.err")"; }
  [ ! -e "$tmp/pr/a.ppm" ] && [ ! -e "$tmp/pr/a.wav" ] || { ok=0; why bounds-cap '--frames 3000 created a file'; }
  # (d3) the removal: a second create that fails after the first file was written must leave that file gone.
  # Both pre-checks pass (the parent realpath resolves, the extension is right, lstat fails), so the failure
  # is the create's own. The failure is a base name of 304 bytes, one over NAME_MAX on every POSIX
  # filesystem, which the create refuses with ENAMETOOLONG -- F-01's fix moved the parent-directory failure
  # to the pre-check (the approved directory is opened there and held), so a parent that is a regular file
  # is now a tree refusal before anything is created and can no longer reach this limb. A too-long name is
  # the same shape the limb needs: nothing about it is visible to the pre-check, and it is root-proof,
  # unlike a read-only directory.
  pr_clear
  _pr_long=$(printf '%0300d' 0 | tr '0' 'x')
  pr_run removal '' '' --exec "$tmp/pr/e.bin" --grom "$tmp/pr/g.bin" --frames 2 \
    --frame-out "$tmp/pr/removal.ppm" --audio-out "$tmp/pr/$_pr_long.wav"
  [ "$rc" -eq 2 ] || { ok=0; why bounds-removal "the failed second create exited $rc, expected 2"; }
  pr_quiet removal bounds-removal
  pr_no_token removal bounds-removal
  [ ! -e "$tmp/pr/removal.ppm" ] \
    || { ok=0; why bounds-removal 'the picture this run created survived the failed second create'; }
  pr_clear
fi
result runner-process.present.neg.present-output-tree

# runner-process.present.neg.present-output-exists: an existing file OUTSIDE the work tree is refused, and the
# refused invocation leaves it byte-identical - a writer that truncated first cannot pass on its exit status
# alone, which is why the file is copied to a `.before` sibling and compared - while a path that does not exist
# is created. The dangling-symlink limb is the third answer the page names: `lstat` is what makes a link a path
# that exists rather than its target, so a link to nothing is a refusal and never a create.
: > "$tmp/why"
ok=1
if [ -z "$present" ]; then
  ok=0; why present-missing 'the tenth argument (ivs_present) is missing: the exists refusal cannot be run'
else
  mkdir -p "$tmp/pr" || exit 1
  or_img "$tmp/pr/e.bin" 8192
  or_img "$tmp/pr/g.bin" 2048
  pr_run() {
    _pn=$1; _pc=$2; _pg=$3; shift 3
    run_one "$tmp" "pr-$_pn" env "CI=$_pc" "GITHUB_ACTIONS=$_pg" "TMPDIR=$tmp/pr" "$present" "$@"
  }
  rm -f "$tmp/pr/exists.ppm" "$tmp/pr/exists.ppm.before" "$tmp/pr/fresh.ppm" "$tmp/pr/fresh.wav" \
    "$tmp/pr/dangling.ppm" "$tmp/pr/nowhere.ppm"
  printf 'keep this file\n' > "$tmp/pr/exists.ppm"
  cp "$tmp/pr/exists.ppm" "$tmp/pr/exists.ppm.before" || exit 1
  pr_run exists '' '' --exec "$tmp/pr/e.bin" --grom "$tmp/pr/g.bin" --frames 2 \
    --frame-out "$tmp/pr/exists.ppm" --audio-out "$tmp/pr/exists.wav"
  [ "$rc" -eq 1 ] || { ok=0; why output-exists "the existing-path run exited $rc, expected 1"; }
  [ ! -s "$tmp/runs/pr-exists.out" ] || { ok=0; why output-exists 'the existing-path run printed on stdout'; }
  grep -q -F -e 'ivs-present: present-output-exists: ' "$tmp/runs/pr-exists.err" \
    || { ok=0; why output-exists "the existing-path run did not refuse with the exists token: $(sed -n '1p' "$tmp/runs/pr-exists.err")"; }
  cmp -s "$tmp/pr/exists.ppm" "$tmp/pr/exists.ppm.before" \
    || { ok=0; why output-exists 'the refused run changed the file it refused to overwrite'; }
  [ ! -e "$tmp/pr/exists.wav" ] || { ok=0; why output-exists 'the refused run created the sound it never reached'; }
  pr_run fresh '' '' --exec "$tmp/pr/e.bin" --grom "$tmp/pr/g.bin" --frames 2 \
    --frame-out "$tmp/pr/fresh.ppm" --audio-out "$tmp/pr/fresh.wav"
  [ "$hung" -eq 0 ] && [ "$rc" -eq 0 ] \
    || { ok=0; why output-exists "a path that did not exist exited $rc (hung $hung): $(sed -n '1p' "$tmp/runs/pr-fresh.err")"; }
  [ -s "$tmp/pr/fresh.ppm" ] || { ok=0; why output-exists 'a path that did not exist was not created'; }
  [ -s "$tmp/pr/fresh.wav" ] || { ok=0; why output-exists 'the fresh sound path was not created'; }
  ln -s "$tmp/pr/nowhere.ppm" "$tmp/pr/dangling.ppm" || exit 1
  pr_run dangling '' '' --exec "$tmp/pr/e.bin" --grom "$tmp/pr/g.bin" --frames 2 \
    --frame-out "$tmp/pr/dangling.ppm" --audio-out "$tmp/pr/dangling.wav"
  [ "$rc" -eq 1 ] || { ok=0; why output-exists "the dangling-symlink run exited $rc, expected 1"; }
  grep -q -F -e 'ivs-present: present-output-exists: ' "$tmp/runs/pr-dangling.err" \
    || { ok=0; why output-exists "a dangling symlink was not refused as a path that exists: $(sed -n '1p' "$tmp/runs/pr-dangling.err")"; }
  [ ! -e "$tmp/pr/nowhere.ppm" ] || { ok=0; why output-exists 'the dangling-symlink run created its target'; }
  rm -f "$tmp/pr/exists.ppm" "$tmp/pr/exists.ppm.before" "$tmp/pr/fresh.ppm" "$tmp/pr/fresh.wav" \
    "$tmp/pr/dangling.ppm" "$tmp/pr/dangling.wav" "$tmp/pr/nowhere.ppm"
fi
result runner-process.present.neg.present-output-exists

# runner-process.present.neg.present-output-extension: three names refused with the extension token - a text
# extension, an upper-case `.PPM` (the rule is case-sensitive) and a name with no dot at all - each leaving no
# file, and the `.ppm`/`.wav` pair beside them accepted. The text-extension limb is the one that matters for
# T-23-04: the extension refusal exists so an output cannot be given a TEXT extension and staged as text.
: > "$tmp/why"
ok=1
if [ -z "$present" ]; then
  ok=0; why present-missing 'the tenth argument (ivs_present) is missing: the extension refusal cannot be run'
else
  mkdir -p "$tmp/pr" || exit 1
  or_img "$tmp/pr/e.bin" 8192
  or_img "$tmp/pr/g.bin" 2048
  pr_run() {
    _pn=$1; _pc=$2; _pg=$3; shift 3
    run_one "$tmp" "pr-$_pn" env "CI=$_pc" "GITHUB_ACTIONS=$_pg" "TMPDIR=$tmp/pr" "$present" "$@"
  }
  _i=0
  for _p in "$tmp/pr/out.txt" "$tmp/pr/out.PPM" "$tmp/pr/out"; do
    _i=$((_i + 1))
    rm -f "$tmp/pr/out.txt" "$tmp/pr/out.PPM" "$tmp/pr/out" "$tmp/pr/ext$_i.wav"
    pr_run "ext$_i" '' '' --exec "$tmp/pr/e.bin" --grom "$tmp/pr/g.bin" --frames 2 \
      --frame-out "$_p" --audio-out "$tmp/pr/ext$_i.wav"
    [ "$rc" -eq 1 ] || { ok=0; why output-extension "name $_i ($_p) exited $rc, expected 1"; }
    [ ! -s "$tmp/runs/pr-ext$_i.out" ] || { ok=0; why output-extension "name $_i ($_p) printed on stdout"; }
    [ "$(grep -c . "$tmp/runs/pr-ext$_i.err")" -eq 1 ] \
      || { ok=0; why output-extension "name $_i ($_p) did not print exactly one stderr line"; }
    grep -q -F -e 'ivs-present: present-output-extension: ' "$tmp/runs/pr-ext$_i.err" \
      || { ok=0; why output-extension "name $_i ($_p) did not refuse with the extension token: $(sed -n '1p' "$tmp/runs/pr-ext$_i.err")"; }
    [ ! -e "$_p" ] || { ok=0; why output-extension "name $_i ($_p) created a file"; }
    [ ! -e "$tmp/pr/ext$_i.wav" ] || { ok=0; why output-extension "name $_i ($_p) created the accepted sound"; }
  done
  rm -f "$tmp/pr/ok.ppm" "$tmp/pr/ok.wav"
  pr_run ext-ok '' '' --exec "$tmp/pr/e.bin" --grom "$tmp/pr/g.bin" --frames 2 \
    --frame-out "$tmp/pr/ok.ppm" --audio-out "$tmp/pr/ok.wav"
  [ "$hung" -eq 0 ] && [ "$rc" -eq 0 ] \
    || { ok=0; why output-extension "the .ppm/.wav pair exited $rc (hung $hung): $(sed -n '1p' "$tmp/runs/pr-ext-ok.err")"; }
  [ -s "$tmp/pr/ok.ppm" ] || { ok=0; why output-extension 'the accepted pair created no picture'; }
  [ -s "$tmp/pr/ok.wav" ] || { ok=0; why output-extension 'the accepted pair created no sound'; }
  rm -f "$tmp/pr/ok.ppm" "$tmp/pr/ok.wav" "$tmp/pr/out.txt" "$tmp/pr/out.PPM" "$tmp/pr/out"
fi
result runner-process.present.neg.present-output-extension

# runner-process.present.surface: the command surface and the token coverage, in both directions, plus the two
# numbers the page freezes against the two the header defines. `--help` exits 0, writes nothing on stderr,
# names all six options and prints no refusal token; a positional argument is a usage error with no token; and
# every token the frozen page's block names is one the tool can print, and the other way round.
#
# The equivalence carries its own stand-ins, because a two-direction comparison nobody has seen fail is a guard
# nobody has seen fire: pr_surface_diff is called on the real page and sources (both directions empty), on a
# doctored copy that names a fourth spelling (the page-to-tool direction must be non-empty) and on a doctored
# copy with one token deleted (the tool-to-page direction must be non-empty). Both copies are made at test time
# under $tmp/pr and neither is committed. The reason string for a stand-in that does not fire is
# surface-guard-dead, so a comparison that can no longer fail reads as a finding rather than as a pass.
#
# The bounds-drift limb is here for the same reason and is new: the page freezes two numbers and present.h
# defines two constants, and nothing compared them before this id. A page number the header does not carry is a
# bound the tool does not have; a header value absent from the page is a bound the page does not freeze. Its own
# doctored copy makes the comparison demonstrably able to fail, with surface-bounds-drift as the reason a dead
# stand-in reports.
#
# The freeze limb is the page's own claim, which nothing read before IN-05: the text above `## Amendments`
# digests to one pinned value, so an edit above the freeze line is caught here and an appended amendment is
# not. Its stand-in is a doctored copy with the first heading changed.
: > "$tmp/why"
ok=1
if [ -z "$present" ]; then
  ok=0; why present-missing 'the tenth argument (ivs_present) is missing: the command surface cannot be run'
else
  mkdir -p "$tmp/pr" || exit 1
  pr_run() {
    _pn=$1; _pc=$2; _pg=$3; shift 3
    run_one "$tmp" "pr-$_pn" env "CI=$_pc" "GITHUB_ACTIONS=$_pg" "TMPDIR=$tmp/pr" "$present" "$@"
  }
  pr_run help '' '' --help
  [ "$hung" -eq 0 ] && [ "$rc" -eq 0 ] || { ok=0; why surface "--help exited $rc (hung $hung)"; }
  [ ! -s "$tmp/runs/pr-help.err" ] || { ok=0; why surface '--help wrote on stderr'; }
  for _o in --exec --grom --cart --frames --frame-out --audio-out; do
    grep -q -F -e "$_o" "$tmp/runs/pr-help.out" || { ok=0; why surface "--help does not name $_o"; }
  done
  if grep -q -E 'present-[a-z-]+' "$tmp/runs/pr-help.out"; then ok=0; why surface '--help printed a refusal token'; fi
  pr_run usage '' '' foo
  [ "$rc" -eq 2 ] || { ok=0; why surface "a positional argument exited $rc, expected 2"; }
  [ ! -s "$tmp/runs/pr-usage.out" ] || { ok=0; why surface 'a positional argument printed on stdout'; }
  grep -q -F -e 'usage error' "$tmp/runs/pr-usage.err" || { ok=0; why surface 'a positional argument printed no usage line'; }
  if grep -q -E 'present-[a-z-]+' "$tmp/runs/pr-usage.err"; then ok=0; why surface 'a positional argument printed a refusal token'; fi
  # pr_surface_diff <page> <source dir>: the two directions, each line prefixed with the direction it came from.
  pr_surface_diff() {
    sed -n '/^## Refusal tokens/,/^## Liveness guards/p' "$1" | grep -o -E 'present-[a-z-]+' | sort -u > "$tmp/pr/doc.tokens"
    grep -h -o -E '"present-[a-z-]+"' "$2"/*.c | tr -d '"' | sort -u > "$tmp/pr/src.tokens"
    comm -23 "$tmp/pr/doc.tokens" "$tmp/pr/src.tokens" | sed 's/^/page-only /'
    comm -13 "$tmp/pr/doc.tokens" "$tmp/pr/src.tokens" | sed 's/^/tool-only /'
  }
  # pr_page_bounds <page>: every four-or-more-digit integer in the page's `## Liveness guards` block.
  pr_page_bounds() {
    sed -n '/^## Liveness guards/,/^## Rights/p' "$1" | grep -o -E '[0-9]{4,}' | sort -u
  }
  _d=$(pr_surface_diff "$root/docs/presenting.md" "$root/tools/present")
  [ -z "$_d" ] || { ok=0; why surface-tokens "the page and the tool disagree: $(printf '%s ' $_d)"; }
  [ "$(grep -c . "$tmp/pr/doc.tokens")" -eq 3 ] \
    || { ok=0; why surface-tokens "the page's block holds $(grep -c . "$tmp/pr/doc.tokens") tokens, expected 3"; }
  [ "$(grep -c . "$tmp/pr/src.tokens")" -eq 3 ] \
    || { ok=0; why surface-tokens "the extraction found $(grep -c . "$tmp/pr/src.tokens") tokens in tools/present/*.c, expected 3"; }
  awk '{ print } /^## Refusal tokens$/ { print ""; print "`present-output-extra`"; print "A fourth spelling, planted by the case." }' \
    "$root/docs/presenting.md" > "$tmp/pr/page-extra.md"
  grep -v -x -F -e '`present-output-exists`' "$root/docs/presenting.md" > "$tmp/pr/page-short.md"
  _x=$(pr_surface_diff "$tmp/pr/page-extra.md" "$root/tools/present")
  case $_x in *'page-only '*) ;; *) ok=0; why surface-guard-dead 'the page-extra stand-in produced no page-to-tool difference, so that direction cannot fail' ;; esac
  _y=$(pr_surface_diff "$tmp/pr/page-short.md" "$root/tools/present")
  case $_y in *'tool-only '*) ;; *) ok=0; why surface-guard-dead 'the page-short stand-in produced no tool-to-page difference, so that direction cannot fail' ;; esac
  _hf=$(sed -n 's/^#define PR_FRAMES_MAX \([0-9][0-9]*\)u.*$/\1/p' "$root/tools/present/present.h")
  _hb=$(sed -n 's/^#define PR_BYTES_MAX \([0-9][0-9]*\)u.*$/\1/p' "$root/tools/present/present.h")
  [ -n "$_hf" ] && [ -n "$_hb" ] \
    || { ok=0; why surface-bounds-drift 'present.h no longer defines PR_FRAMES_MAX and PR_BYTES_MAX in the shape this case reads'; }
  _hset=$(printf '%s\n%s\n' "$_hf" "$_hb" | sort -u | tr '\n' ' ')
  _pset=$(pr_page_bounds "$root/docs/presenting.md" | tr '\n' ' ')
  [ "$_pset" = "$_hset" ] \
    || { ok=0; why surface-bounds-drift "the page's guards block names '$_pset' and present.h defines '$_hset'"; }
  sed 's/4194304/8388608/' "$root/docs/presenting.md" > "$tmp/pr/page-bounds.md"
  _bset=$(pr_page_bounds "$tmp/pr/page-bounds.md" | tr '\n' ' ')
  [ "$_bset" != "$_hset" ] \
    || { ok=0; why surface-bounds-drift 'the bounds stand-in produced no difference, so the comparison cannot fail'; }
  # pr_freeze <page>: the digest of every byte ABOVE the page's `## Amendments` heading. The page claims that
  # comparison twice (:15 and :177: "the freeze check is a byte-prefix comparison over everything above that
  # section") and no committed reader performed it (IN-05), so an edit above the freeze line was caught by
  # nothing. Appending under `## Amendments` stays legal and does not move the digest - that is the whole of
  # the page's own rule. The stand-in is a doctored copy with one character changed in the first heading, and
  # surface-freeze is the reason a dead comparison reports.
  pr_freeze() {
    awk '/^## Amendments$/{ exit } { print }' "$1" > "$tmp/pr/page.prefix"
    cmake -E sha256sum "$tmp/pr/page.prefix" | awk '{ print $1 }'
  }
  _freeze=$(pr_freeze "$root/docs/presenting.md")
  [ "$_freeze" = 'cba35fb21d7b41c6a97e4638501b4fe12c8d579dd2ef9ce283a888fdba0828e4' ] \
    || { ok=0; why surface-freeze "the text above docs/presenting.md's ## Amendments digests to $_freeze, not the frozen cba35fb2...: an edit above the freeze line is a recorded deviation under ## Amendments, never a page edit"; }
  sed 's/^# The presentation limb$/# The presentation limb (planted)/' "$root/docs/presenting.md" \
    > "$tmp/pr/page-edited.md"
  _freeze2=$(pr_freeze "$tmp/pr/page-edited.md")
  [ "$_freeze2" != "$_freeze" ] \
    || { ok=0; why surface-freeze 'the page-edited stand-in produced no digest difference, so the freeze check cannot fail'; }
  rm -f "$tmp/pr/page-extra.md" "$tmp/pr/page-short.md" "$tmp/pr/page-bounds.md" \
    "$tmp/pr/page-edited.md" "$tmp/pr/page.prefix" "$tmp/pr/doc.tokens" "$tmp/pr/src.tokens"
fi
result runner-process.present.surface

# runner-process.present.link-closure: the artifact carries no runner name. The predicate is `nm -P` piped
# through tools/check/core-symbols.sh:100-105's norm() recipe, COPIED into this case rather than reusing that
# script: the script's export limb is pinned to the shim's nine names and its palette limb refuses names
# matching palette|rgb|ppm|framepreview, which would fire on ivs_frameppm_palette under GNU ELF and not under
# Darwin - a platform-split verdict. The -P is a recorded deviation from the research, and it is load-bearing:
# BSD nm prints the address first and the name last, so bare nm makes norm() read a hex number and the
# predicate matches nothing at all. Asserted: the artifact's set is non-empty (or the predicate is vacuous), it
# holds at least one ^ivs_ name (the liveness guard - an artifact with no core name of its own proves nothing),
# it holds ZERO ^ivs_runner_ names, $ivs_run fires the predicate (the stand-in that must fire) and $flatwrap
# does not (a second negative, which also proves the predicate is not simply matching everything).
: > "$tmp/why"
ok=1
if [ -z "$present" ]; then
  ok=0; why present-missing 'the tenth argument (ivs_present) is missing: the link closure cannot be run'
elif [ -z "$flatwrap" ]; then
  ok=0; why link-closure 'the sixth argument (ivs_flatwrap) is missing: the second negative cannot be run'
else
  _pr_darwin=0
  [ "$(uname -s 2> /dev/null)" = Darwin ] && _pr_darwin=1
  pr_symbols() {
    "${NM:-nm}" -P "$1" 2> /dev/null | awk -v darwin="$_pr_darwin" '
      NF < 2 { next }
      $1 ~ /:$/ { next }
      { n = $1; sub(/@.*/, "", n); if (darwin && n ~ /^_/) n = substr(n, 2); if (n != "") print n }'
  }
  _ns=$(pr_symbols "$present" | grep -c .)
  _ni=$(pr_symbols "$present" | grep -c '^ivs_')
  _nr=$(pr_symbols "$present" | grep -c '^ivs_runner_')
  _rr=$(pr_symbols "$ivs_run" | grep -c '^ivs_runner_')
  _rf=$(pr_symbols "$flatwrap" | grep -c '^ivs_runner_')
  [ "$_ns" -ge 1 ] || { ok=0; why link-closure 'the artifact was read as no symbols, so the predicate is vacuous'; }
  [ "$_ni" -ge 1 ] || { ok=0; why link-closure 'the artifact carries no ivs_ name of its own'; }
  [ "$_nr" -eq 0 ] \
    || { ok=0; why link-closure "the artifact carries $_nr ivs_runner_ names: the limb links runner code, which is the D-31 regression and a stop rather than a reprice"; }
  [ "$_rr" -ge 1 ] || { ok=0; why link-closure 'the predicate does not fire on ivs-run, so it cannot fail'; }
  [ "$_rf" -eq 0 ] || { ok=0; why link-closure "the second negative carries $_rf ivs_runner_ names, so the predicate matches everything"; }
fi
result runner-process.present.link-closure

# runner-process.present.d31-non-regression: the runner's refusals are byte-identical and the guard still sits
# before the call. Three static assertions, each its own reason, and one honest note about overlap: limb (a)
# restates what runner-process.record.command-line already pins and limb (c) is an inventory read rather than a
# behavioural assertion, so the ONE fact this id contributes is limb (b) - the frame-ppm-user-content guard's
# position relative to the ex_create(&x) CALL SITE, which no id asserted before this phase. The call site is the
# LAST ex_create( line, never the first: the first is the definition at runner/exec.c:1428, so asserting against
# it would pass from anywhere after the definition and would miss exactly the regression ROADMAP criterion 3
# names - a guard moved after the call. Measured at the plan's start commit: guard 1541 < call 1542.
: > "$tmp/why"
ok=1
rec_block() {
  awk -v start="$2" 'NR < start { next } NR == start { p = 1 } p { print } p && NR > start && /^  }$/ { exit }' \
    "$root/runner/main.c" > "$1"
}
_b1=$(grep -n -F -e 'if (frame_ppm_path != NULL || video_raw_path != NULL) {' "$root/runner/main.c" | sed -n 's/:.*//p')
_b2=$(grep -n -F -e 'if (audio_raw_path != NULL || psg_log_path != NULL || audio_wav_path != NULL) {' "$root/runner/main.c" | sed -n 's/:.*//p')
if [ -z "$_b1" ] || [ -z "$_b2" ]; then
  ok=0; why d31-posture 'a content-user refusal block of runner/main.c is gone'
else
  mkdir -p "$tmp/pr" || exit 1
  rec_block "$tmp/pr/block1" "$_b1"
  rec_block "$tmp/pr/block2" "$_b2"
  _o1=$(grep -o -E -- '--[a-z][a-z-]*' "$tmp/pr/block1" | sort -u | tr '\n' ' ')
  _o2=$(grep -o -E -- '--[a-z][a-z-]*' "$tmp/pr/block2" | sort -u | tr '\n' ' ')
  [ "$_o1" = '--frame-ppm --video-raw ' ] || { ok=0; why d31-posture "the frame refusal block names '$_o1', expected '--frame-ppm --video-raw '"; }
  [ "$_o2" = '--audio-raw --audio-wav --psg-log-out ' ] || { ok=0; why d31-posture "the audio refusal block names '$_o2', expected '--audio-raw --audio-wav --psg-log-out '"; }
  for _o in --record-input --replay-input; do
    grep -q -F -e "$_o" "$tmp/pr/block1" && { ok=0; why d31-posture "the frame refusal block names $_o"; }
    grep -q -F -e "$_o" "$tmp/pr/block2" && { ok=0; why d31-posture "the audio refusal block names $_o"; }
  done
  rm -f "$tmp/pr/block1" "$tmp/pr/block2"
fi
# The guard is anchored on the ex_observe STATEMENT, never on the first mention of the token (IN-04): a
# comment, a refusal table or a doc line above the real guard would otherwise become the asserted "guard",
# and the ordering comparison would pass with the statement itself moved below the call - the exact
# regression ROADMAP criterion 3 names. The anchored text is the statement, so its first match IS the guard.
_guard=$(grep -n -F -e 'ex_observe(&x, IVS_RUNNER_OBS_HARNESS_FAIL, "frame-ppm-user-content")' "$root/runner/exec.c" \
  | sed -n 's/:.*//p' | head -n 1)
_call=$(grep -n -F -e 'ex_create(' "$root/runner/exec.c" | sed -n 's/:.*//p' | tail -n 1)
if [ -z "$_guard" ] || [ -z "$_call" ]; then
  ok=0; why d31-order 'the frame-ppm-user-content guard or the ex_create call site is gone from runner/exec.c'
elif [ "$_guard" -lt "$_call" ]; then
  : # the ordering criterion 3 names: the guard is decided before the instance is made
else
  ok=0; why d31-order "the frame-ppm-user-content guard is at line $_guard and the ex_create(&x) call site at $_call: the guard is not before the call"
fi
for _id in runner-process.operator.frame-ppm-refused-user-content runner-process.refuse-user.audio-raw \
           runner-process.refuse-user.psg-log-out runner-process.refuse-user.audio-wav \
           runner-process.cart-user.refuse-derived; do
  grep -q -x -F -e "$_id" "$root/data/expected/tests/runner-process.ids" \
    || { ok=0; why d31-posture "the committed D-31 id $_id is not in the suite's inventory, so it did not run"; }
 done
result runner-process.present.d31-non-regression

# runner-process.judge.trace-empty: the `records > 0` guard's committed stand-in. The trace has an end record
# and zero access records - what a tracer that recorded nothing would write - and is judged by ix_records, the
# same function the real trace-records case uses. Declared token set: trace-records, and only that, because
# the file differs from a real trace in the record count alone.
printf 'end tick=0 records=0 units=0 steps=0 break_pc=none break_hits=0 other_pc=none other_hits=0\n' \
  > "$fakes/trace-empty.ivst"
self_control trace-empty trace-records ix_records "$fakes/trace-empty.ivst"

# runner-process.judge.trace-repeat-tick: the fifth equality's `not all equal` clause, which is the only clause
# a repeated-tick trace fails - a constant sequence IS non-decreasing, so a monotonicity-only check would accept
# this stand-in and the case would report judge-vacuous. Built from the real trace with every access record's
# tick set to the first record's value, and judged by the same ix_tick_domain the real case uses.
if [ -s "$tmp/ix/trace.ivst" ]; then
  _first=$(sed -n 's/^tick=\([0-9][0-9]*\) .*/\1/p' "$tmp/ix/trace.ivst" | head -n 1)
else
  _first=
fi
if [ -n "$_first" ]; then
  sed "s/^tick=[0-9][0-9]* /tick=$_first /" "$tmp/ix/trace.ivst" > "$fakes/trace-repeat-tick.ivst"
else
  # No real trace to repeat (an earlier case is already red): one access record is also a constant column, so
  # the clause under test is still the one that fires.
  printf 'tick=0 kind=fetch addr=1000 value=0000 wait=0 cycle=0 unit_start=0 unit_end=4\n' \
    > "$fakes/trace-repeat-tick.ivst"
fi
self_control trace-repeat-tick trace-ticks ix_tick_domain "$fakes/trace-repeat-tick.ivst"

# runner-process.judge.trace-pokes-register: the liveness guard on the reconciliation, in the form the frozen
# page names - a tracing build that pokes one register diverges on exactly one digest domain. Applied here to
# the mechanism under test: the real report with `digest.cpu` replaced by another domain's own value, which is
# a report one domain away from this run. Judged by ix_digests_equal, the same function the trace-digests case
# uses, and then fed to the tool's own `--report`, which must refuse it with `inspect-reconcile`, exit 1, print
# nothing on stdout and leave no output file. A tool that accepted it is reported as judge-vacuous.
: > "$tmp/why"
ok=1
if [ -z "$inspect" ]; then
  ok=0; why inspect-missing 'the ninth argument (ivs_inspect) is missing: the poked-report stand-in cannot be run'
else
  _real="$tmp/runs/ix-trace.out"
  _mem=$(sed -n 's/^digest\.mem //p' "$_real" 2> /dev/null | head -n 1)
  if [ ! -s "$_real" ] || [ -z "$_mem" ]; then
    ok=0; why judge-vacuous 'the real report of the trace run is missing, so the stand-in cannot be built'
  else
    sed "s/^digest\.cpu .*/digest.cpu $_mem/" "$_real" > "$fakes/poked.report"
    if cmp -s "$fakes/poked.report" "$_real"; then
      ok=0; why judge-vacuous 'the poked report is identical to the real one, so it stands in for nothing'
    else
      self_control_run trace-pokes-register digest-differs ix_digests_equal "$fakes/poked.report" "$_real"
      _scv=$_sc
      _scw=$(tr '\n' ' ' < "$tmp/why")
      : > "$tmp/why"
      case $_scv in
        ok) : ;;
        vacuous) ok=0; why judge-vacuous 'the digest-equality check accepted a report whose digest.cpu is another domain value' ;;
        *) ok=0; why judge-wrong-reason "the digest-equality check did not fail for exactly digest-differs: $_scw" ;;
      esac
      rm -f "$tmp/ix/poked.ivst"
      run_one "$tmp" ix-poked "$inspect" trace "$scen/diag-boot-pass.ivss" --content-dir "$content" \
        --out "$tmp/ix/poked.ivst" --report "$fakes/poked.report"
      [ "$hung" -eq 0 ] || { ok=0; why reconcile 'the run over the poked report was stopped by the watchdog'; }
      [ "$rc" -eq 1 ] \
        || { ok=0; why reconcile "the tool did not refuse the poked report: exit $rc, $(sed -n '1p' "$tmp/runs/ix-poked.err")"; }
      grep -q -F -e 'ivs-inspect: inspect-reconcile: ' "$tmp/runs/ix-poked.err" \
        || { ok=0; why reconcile "the poked report was refused, but not by that token: $(sed -n '1p' "$tmp/runs/ix-poked.err")"; }
      [ ! -s "$tmp/runs/ix-poked.out" ] || { ok=0; why reconcile 'the refused run printed a report on stdout'; }
      [ ! -e "$tmp/ix/poked.ivst" ] || { ok=0; why reconcile 'the refused run left an output file behind'; }
    fi
  fi
fi
result runner-process.judge.trace-pokes-register

# runner-process.judge.break-always-hits: the breakpoint pair's zero case. The real break report with
# `break.other.hits` set to 1 is what a matcher that always hits prints: it reports 1 where the answer is 0,
# and the pair fails on its second number. Judged by the same ix_break_pair the real break-pair case uses, so
# the clause it defeats and the clause the real case asserts are the same clause. Declared set: break-zero.
if [ -s "$tmp/ix/brk.brk" ]; then
  sed 's/^break\.other\.hits .*/break.other.hits 1/' "$tmp/ix/brk.brk" > "$fakes/break-always.brk"
else
  # No real break report (an earlier case is already red): the same shape with the second number wrong.
  printf 'break.pc 1000\nbreak.hits 1\nbreak.other.pc 1002\nbreak.other.hits 1\nbreak.records 0\nbreak.end_tick 0\nbreak.steps 0\n' \
    > "$fakes/break-always.brk"
fi
self_control break-always-hits break-zero ix_break_pair "$fakes/break-always.brk" "$tmp/ix/brk.ivst"

# Watchdog self-control (the hosted false `hung` of run 43148343848, see wd_start): 20 watchdogs
# of a live target, each stopped at once, must leave no marker and the target alive (before the
# arming handshake dash dropped most of these stops: 95 of 100 in a local Ubuntu 24.04 container);
# a run of `true` must end with exit 0 and not hung; `sleep 30` under a 1-second limit must be
# stopped by the watchdog (hung, exit 143). The quiet limit is 10 s and the first marker ends the
# loop, so a regression fails in about 10 seconds.
: > "$tmp/why"
ok=1
limit0=$limit
limit=10
sleep 100 > /dev/null 2>&1 < /dev/null &
tgt=$!
k=0
while [ "$k" -lt 20 ]; do
  wd_start "$tgt" "$tmp/runs/wd-quiet.mark"
  wd_stop
  if [ -f "$tmp/runs/wd-quiet.mark" ]; then
    ok=0
    why watchdog-quiet "a watchdog stopped at once wrote its marker (stop $((k + 1)) of 20)"
    break
  fi
  k=$((k + 1))
done
kill -0 "$tgt" 2> /dev/null || { ok=0; why watchdog-quiet "the target of the stopped watchdogs is gone"; }
# A watchdog that dies before it arms and one that never arms (10 polls) must each end wd_start with a
# failure and no marker, in a subshell so the redefinition of wd_child stays there (review WR-03).
( wd_child() { exit 0; }; wd_start "$tgt" "$tmp/runs/wd-dead.mark"; _r=$?; wd_stop; exit "$_r" ) 2> /dev/null
[ $? -ne 0 ] || { ok=0; why watchdog-unarmed "a watchdog that died before it armed was reported armed"; }
( wd_child() { exec sleep 3; }; wd_polls=10; wd_start "$tgt" "$tmp/runs/wd-stall.mark"; _r=$?; wd_stop; exit "$_r" ) 2> /dev/null
[ $? -ne 0 ] || { ok=0; why watchdog-unarmed "a watchdog that never armed was reported armed"; }
[ ! -f "$tmp/runs/wd-dead.mark" ] && [ ! -f "$tmp/runs/wd-stall.mark" ] \
  || { ok=0; why watchdog-unarmed "an unarmed watchdog wrote its marker"; }
kill "$tgt" 2> /dev/null
wait "$tgt" 2> /dev/null
run_one "$tmp" wd-true true
[ "$hung" -eq 0 ] && [ "$rc" -eq 0 ] || { ok=0; why watchdog-quiet "true: exit $rc, hung $hung"; }
limit=1
run_one "$tmp" wd-fire sleep 30
[ "$hung" -eq 1 ] && [ "$rc" -eq 143 ] || { ok=0; why watchdog-fire "sleep 30 under a 1 s limit: exit $rc, hung $hung"; }
limit=$limit0
result runner-process.watchdog

{
  printf '# suite=%s nonce=%s\n' "$suite" "$nonce"
  printf '1..%s\n' "$n"
  cat "$tmp/results"
  printf '# mutants: configuration=%s full=%s static=%s variants=%s variant-static=%s\n' \
    "${config:-none}" "$mut_full" "$mut_static" "$scen_full" "$scen_static"
  printf '# suite=%s executed=%s skipped=%s failed=%s\n' "$suite" "$executed" "$skipped" "$failed"
} > "$tmp/tap"
cat "$tmp/tap"
if [ -n "${IVS_TEST_OUT_DIR:-}" ]; then
  cp "$tmp/tap" "$IVS_TEST_OUT_DIR/$suite.txt" || { printf '# cannot write %s\n' "$IVS_TEST_OUT_DIR/$suite.txt" >&2; exit 1; }
fi
[ "$failed" -eq 0 ] || exit 1
[ "$n" -gt 0 ] || exit 1
[ "$executed" -gt 0 ] || exit 77
exit 0
