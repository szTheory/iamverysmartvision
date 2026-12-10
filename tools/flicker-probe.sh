#!/bin/sh
# SPDX-License-Identifier: MIT
# Owner-local per-frame displayed probe (plan 63-05, FLK-01, D-103, D-111; docs/owner-images.md). NOT a gate step: the gate
# never passes it an owner image and CI never runs run mode. It writes one per-frame `displayed` table of an owner run, and
# nothing else: counts and yes/no/dash flags only.
#
# What it is for, and what it is not. FLK-01 asks for a per-frame `displayed` table for a reported title, and the project may
# never run an owner-local game (D11 hard stop), so no tool on this host can perform the title run. This probe is the route the
# owner runs locally: it drives the owner's own EXEC and GROM images through the headless runner in batches of at most 16 frames
# and records the observed `displayed` word of each frame. Its result is an observation of the owner's own run and nothing more:
# it is never evidence for any statement in this repository, never a claim, never a golden, and never committed. The durable
# table is written only under refs/; the runner report is a temporary file and is removed with the temporary directory.
#
# Two modes, and only one of them may run in CI. Run mode refuses a CI environment, requires every image and the output under
# refs/ by physical path, and opens the owner's images. Classify mode reads one NAMED synthetic runner-format report and is
# CI-safe: the committed reports under tests/flicker/reports are project-authored test inputs that carry no image byte, and the
# same per-index rule as the pure C classifier (tests/video/video_flicker.c) is applied to the observed vector they carry. This
# is the synthetic test grammar, not a real runner report: a real `ivsr 3` report carries scenario.id, outcome, exit.code,
# digest.* and output.video.frames lines and is out of scope, so classify mode is never run on an owner run. The owner applies
# the zero-blank drop rule to the durable table instead (docs/video/flicker-classification.md).
#
# Usage:
#   sh tools/flicker-probe.sh [--preset dev|release] [--frames <n>] [--replay-input <path>] --out <table> <exec> <grom> [<cart>]
#   sh tools/flicker-probe.sh --classify <report> [--expect yes,no,...]
#   Run mode: --frames is required (1..4096), --out is required and must resolve under refs/, and the two positional images are
#   the owner's EXEC and GROM; an optional third positional is an IVSC cartridge. Each batch covers at most 16 frames (the
#   scenario capture cap) and the report is read for each frame assert's `got` word: `yes`, `no`, or `-` (the frame was not
#   delivered, so its assert never ran). The temporary scenario is made in a mktemp directory outside the work tree.
#   Classify mode: the report is read fail-closed (first line `ivsr 3`, last line `report.end <n>` with n the lines before it,
#   one `step.<k>.assert.<j> <pass|fail> ... got <yes|no|->` per intermediate line). With --expect the per-index rule prints a
#   named flag; a malformed report prints one `fail report <reason>` line and exits 1.
# Env: in RUN mode, CI and GITHUB_ACTIONS must be empty or unset (classify mode is CI-safe). TMPDIR is honoured for the temporary
#   scenario and is refused inside the work tree.
# Refuses (one stderr line `flicker-probe: <reason>`, exit 2), in this order in run mode: a CI environment; bad arguments; a
#   --frames value above the bound; an image (or replay log) path whose physical directory is inside the work tree outside refs/;
#   an output path whose physical parent is inside the work tree and not under refs/ (a parent that cannot be resolved is a
#   refusal, never a blind write); a missing runner. The output rule is the flatwrap rule verbatim (tools/flatwrap/flatwrap.c,
#   fw_inside_tree), resolved with a physical cd, so a literal path, a spelling through `..` and a path through a symlink to a
#   directory inside the tree all get the same answer.
# Skip: in run mode, when neither image exists it prints `SKIPPED flicker-probe: no operator images (D11)` on stdout and exits 77.
# Exit: 0 the table was written (run) or the report was classified (classify); 1 the table could not be written or the report is
#   malformed; 2 refusal; 77 no operator images.
# Bounds: --frames is 1..4096 and a value above the bound is refused before any run or output; each batch captures at most 16
#   frames and holds at most 16 asserts (well inside IVS_SCN_MAX_ASSERTS 64); every run carries the runner's own wall cap and the
#   total wall bound is re-checked between batches, so a run that ends late cannot hold the probe open past it.
LC_ALL=C; export LC_ALL
unset CDPATH
die() { printf 'flicker-probe: %s\n' "$1" >&2; exit 2; }
usage='usage: flicker-probe.sh [--preset dev|release] [--frames <n>] [--replay-input <path>] --out <table> <exec> <grom> [<cart>] | --classify <report> [--expect yes,no,...]'
case $0 in */*) here=${0%/*} ;; *) here=. ;; esac
root=$(cd -P -- "$here/.." 2> /dev/null && pwd -P) || die 'cannot find the repository root'

max_frames=4096
batch=16
wall_bound=600
run_wall_ms=20000

preset=release
out=
frames=
replay=
classify=
expect=
positionals=''
while [ "$#" -gt 0 ]; do
  case $1 in
    --preset) [ "$#" -ge 2 ] || die "$usage"; preset=$2; shift 2 ;;
    --out) [ "$#" -ge 2 ] || die "$usage"; out=$2; shift 2 ;;
    --frames) [ "$#" -ge 2 ] || die "$usage"; frames=$2; shift 2 ;;
    --replay-input) [ "$#" -ge 2 ] || die "$usage"; replay=$2; shift 2 ;;
    --classify) [ "$#" -ge 2 ] || die "$usage"; classify=$2; shift 2 ;;
    --expect) [ "$#" -ge 2 ] || die "$usage"; expect=$2; shift 2 ;;
    --) shift; while [ "$#" -gt 0 ]; do positionals="$positionals $1"; shift; done ;;
    -*) die "$usage" ;;
    *) positionals="$positionals $1"; shift ;;
  esac
done
case $preset in dev | release) ;; *) die "$usage" ;; esac
# shellcheck disable=SC2086
set -- $positionals

# The classify mode: one named synthetic report, no images, no output, CI-safe. It reuses the same per-index rule as the C
# classifier and prints the same schema and named flag.
if [ -n "$classify" ]; then
  [ "$#" -eq 0 ] || die "$usage"
  [ -z "$out" ] || die "$usage"
  [ -f "$classify" ] || die "cannot read the report $classify"
  # Validate the synthetic grammar and compute the verdict in one pass. Fail closed: any deviation is one `fail report` line.
  awk -v expect="$expect" '
    function flagset(f) { if (flag == "none") flag = f }
    BEGIN { n = 0; bad = ""; endseen = 0; decl = -1 }
    NR == 1 {
      if ($0 != "ivsr 3") { bad = "header"; exit }
      next
    }
    /^report[.]end / {
      if (endseen) { bad = "duplicate-end"; exit }
      if (NF != 2) { bad = "end-arity"; exit }
      endseen = 1; decl = $2; next
    }
    {
      if (endseen) { bad = "line-after-end"; exit }
      if ($1 !~ /^step[.][0-9]+[.]assert[.][0-9]+$/) { bad = "line"; exit }
      g = 0
      for (i = 1; i <= NF; i++) if ($i == "got") g = i
      if (g == 0 || g == NF) { bad = "got"; exit }
      w = $(g + 1)
      if (w != "yes" && w != "no" && w != "-") { bad = "word"; exit }
      obs[n++] = w
    }
    END {
      if (bad != "") { printf "fail report %s\n", bad; exit 1 }
      if (!endseen) { printf "fail report no-end\n"; exit 1 }
      if (decl !~ /^[0-9]+$/ || decl + 0 != n + 1) { printf "fail report count %d declared %s\n", n + 1, decl; exit 1 }
      ne = 0
      if (expect != "") {
        ne = split(expect, exv, ",")
        for (i = 1; i <= ne; i++) if (exv[i] != "yes" && exv[i] != "no") { printf "fail report expect\n"; exit 1 }
      }
      blank = 0; content = 0; missing = 0
      br = 0; cr = 0; prev = ""
      transitions = 0; firstb = -1; lastb = -1; pattern = ""
      for (i = 0; i < n; i++) {
        if (obs[i] == "no") { blank++; cls = "B"; if (firstb < 0) firstb = i; lastb = i }
        else if (obs[i] == "yes") { content++; cls = "C" }
        else { missing++; cls = "M" }
        if (i > 0 && cls != prev) transitions++
        if (cls == "B") { if (prev != "B") br++ }
        if (cls == "C") { if (prev != "C") cr++ }
        prev = cls
        pattern = pattern cls
      }
      terminal = (n > 0 && obs[n - 1] == "no") ? 1 : 0
      flag = "none"; matched = 0
      if (ne == n) {
        matched = 1
        for (i = 0; i < n; i++) {
          e = (exv[i + 1] == "yes") ? 1 : 0
          if (e == 1 && obs[i] == "-") { flagset("dropped-frame"); matched = 0 }
          else if (e == 1 && obs[i] == "no") {
            later = 0
            for (j = i + 1; j < n; j++) if (exv[j + 1] == "yes") later = 1
            if (later) flagset("extra-blank"); else flagset("stalled-transition")
            matched = 0
          } else if (e == 0 && obs[i] == "yes") { flagset("unexpected-content"); matched = 0 }
        }
      }
      if (n == 0) pattern = "-"
      printf "frames %d blank %d content %d missing %d blank-runs %d content-runs %d transitions %d first-blank %d last-blank %d terminal-blank %d pattern %s match %d flags %s\n",
        n, blank, content, missing, br, cr, transitions, firstb, lastb, terminal, pattern, matched, flag
    }
  ' "$classify"
  exit $?
fi

# Run mode. The arguments, then the bound, then the environment, then containment, then the skip.
[ -n "$out" ] || die "$usage"
[ -n "$frames" ] || die "$usage"
[ "$#" -eq 2 ] || [ "$#" -eq 3 ] || die "$usage"
case $frames in '' | *[!0-9]*) die "$usage" ;; esac
[ "$frames" -ge 1 ] || die "$usage"
[ "$frames" -le "$max_frames" ] || die "the frame count $frames is above the bound $max_frames"
[ -z "${CI:-}" ] && [ -z "${GITHUB_ACTIONS:-}" ] || die 'refusing to run in CI (CI or GITHUB_ACTIONS is set): owner images are never used there'

ex=$1; gr=$2; cart=${3:-}
# The image location rule (tools/owner-run.sh): an image, a cartridge or a replay log whose physical directory is inside the work
# tree but not under refs/ is refused. A directory that cannot be entered is not a refusal here: no file can be read there either,
# and the runner refuses the image at load.
for p in "$ex" "$gr" ${cart:+"$cart"} ${replay:+"$replay"}; do
  case $p in */*) d=${p%/*} ;; *) d=. ;; esac
  d=$(cd -P -- "${d:-/}" 2> /dev/null && pwd -P) || continue
  case $d/ in "$root/refs/"*) ;; "$root/"*) die "an image is inside the work tree outside refs/: $p" ;; esac
done
# The output location rule (flatwrap fw_inside_tree): the physical parent of the output is compared with the physical work-tree root
# and allowed only under refs/, so a literal spelling, a `..` spelling and a symlink spelling all get the same answer.
case $out in */*) od=${out%/*} ;; *) od=. ;; esac
odname=$od
od=$(cd -P -- "${od:-/}" 2> /dev/null && pwd -P) || die "cannot resolve the output directory ${odname:-/}: the output must be under refs/"
case $od/ in
  "$root/refs/"*) ;;
  "$root/"*) die "the output $out is inside the work tree outside refs/" ;;
esac
# The helper's own skip, a different code from the scenario's exit 13 (docs/owner-images.md).
if [ ! -e "$ex" ] && [ ! -e "$gr" ]; then
  printf 'SKIPPED flicker-probe: no operator images (D11)\n'
  exit 77
fi
run=$root/build/$preset/runner/ivs-run
[ -x "$run" ] || die "no runner build/$preset/runner/ivs-run (cmake --build --preset $preset)"

tmp=$(mktemp -d "${TMPDIR:-/tmp}/flicker-probe.XXXXXX" 2> /dev/null) || die 'cannot make a temporary directory'
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
case $(cd -P -- "$tmp" && pwd -P)/ in "$root/"*) die 'TMPDIR is inside the work tree' ;; esac

printf '# flicker-probe: %s frames in batches of at most %s, per-run wall cap %sms, total wall bound %ss\n' \
  "$frames" "$batch" "$run_wall_ms" "$wall_bound" > "$out" \
  || { printf 'flicker-probe: cannot write the output %s\n' "$out" >&2; exit 1; }
started=$(date +%s)
made=0
b=0
while [ "$made" -lt "$frames" ]; do
  first=$((b * batch))
  count=$batch
  [ $((frames - first)) -lt "$count" ] && count=$((frames - first))
  end=$((first + count))
  # The total wall bound is re-checked between batches: the remaining frames are recorded `-` and the table is closed.
  if [ $(( $(date +%s) - started )) -ge "$wall_bound" ]; then
    k=$first
    while [ "$k" -lt "$end" ]; do printf 'frame %s displayed -\n' "$k" >> "$out"; k=$((k + 1)); done
    made=$((made + count)); b=$((b + 1)); continue
  fi
  {
    printf 'ivss 1\n'
    printf 'id flicker-probe\n'
    printf 'profile intv-2609-ntsc-family-p1\n'
    printf 'content exec user\n'
    printf 'content grom user\n'
    [ -n "$cart" ] && printf 'content cart user\n'
    printf 'capture video %s %s\n' "$first" "$count"
    printf 'run-to %s frames\n' "$end"
    k=$first
    while [ "$k" -lt "$end" ]; do printf 'assert frame %s displayed == yes\n' "$k"; k=$((k + 1)); done
  } > "$tmp/scn.ivss" || { printf 'flicker-probe: cannot write the temporary scenario\n' >&2; exit 1; }
  if [ -n "$cart" ]; then
    if [ -n "$replay" ]; then
      "$run" --exec "$ex" --grom "$gr" --cart "$cart" --replay-input "$replay" --wall-timeout-ms "$run_wall_ms" "$tmp/scn.ivss" > "$tmp/report" 2> "$tmp/err" || true
    else
      "$run" --exec "$ex" --grom "$gr" --cart "$cart" --wall-timeout-ms "$run_wall_ms" "$tmp/scn.ivss" > "$tmp/report" 2> "$tmp/err" || true
    fi
  elif [ -n "$replay" ]; then
    "$run" --exec "$ex" --grom "$gr" --replay-input "$replay" --wall-timeout-ms "$run_wall_ms" "$tmp/scn.ivss" > "$tmp/report" 2> "$tmp/err" || true
  else
    "$run" --exec "$ex" --grom "$gr" --wall-timeout-ms "$run_wall_ms" "$tmp/scn.ivss" > "$tmp/report" 2> "$tmp/err" || true
  fi
  k=$first
  while [ "$k" -lt "$end" ]; do
    v=$(awk -v k="$k" '
      index($0, " frame " k " displayed ") > 0 {
        for (i = 1; i < NF; i++) if ($i == "got") { print $(i + 1); exit }
      }' "$tmp/report" 2> /dev/null)
    case $v in yes | no) ;; *) v=- ;; esac
    printf 'frame %s displayed %s\n' "$k" "$v" >> "$out" || { printf 'flicker-probe: cannot write the output %s\n' "$out" >&2; exit 1; }
    k=$((k + 1))
  done
  # The report is deleted with the temporary directory at exit; only the table under refs/ survives.
  rm -f "$tmp/report" "$tmp/err"
  made=$((made + count)); b=$((b + 1))
done
exit 0
