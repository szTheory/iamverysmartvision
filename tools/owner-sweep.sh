#!/bin/sh
# SPDX-License-Identifier: MIT
# The owner-content sweep (plan 97-02, SWP-01, SWP-02, Phase 97; D-97-01..D-97-03). NOT a gate
# step and never a CI lane: it is an owner-local, bounded census of the owner's own cartridge
# containers, and it is never a claim, never a golden, never an exit criterion and never an evidence
# tier. CI must never hand it an owner file, so the production path refuses a CI environment and the
# only part the gate re-runs is `--selftest`, on synthetic images in a scratch tree.
#
# What it does: reads one pin (`data/expected/sweep-media.ids`), classifies each named image by the
# IVSC magic, runs the built runner once per container for the first load refusal or the first CPU
# fault and the delivered frame count, runs the built blank probe once per loaded container for the
# blank-frame count, and writes ONE ordinal-only report under the ignored `refs/` tree. An image
# whose first eight bytes are not the magic has no stated memory map, so it is counted
# `unknown-memory-map` and the loader is not called; that count is kept apart from the core's own
# refusal reasons.
#
# Usage:
#   sh tools/owner-sweep.sh [--preset dev|release] [--out <path>] [--exec <file>] [--grom <file>] <image>...
#   sh tools/owner-sweep.sh --selftest
#   sh tools/owner-sweep.sh --selftests <inventory> <ran>
# The positional images are the owner's cartridge containers and `--exec`/`--grom` are the owner's
# two system images. The default output is `refs/owner-sweep/report.tsv`; `--out` must resolve under
# `refs/` by physical path. `--selftest` is CI-safe: it uses synthetic images in a scratch tree
# outside the work tree, starts no build and reads no owner file. `--selftests` checks that every
# name in a committed inventory was a case this run passed.
#
# Refuses (one stderr line `owner-sweep: <reason>`, exit 2), in this order: a CI environment; bad
# arguments; zero images; a missing, non-regular or unreadable named image (named by ordinal only);
# a count above the pin; a missing, non-regular or unreadable `--exec`/`--grom` image; an output
# whose path carries a `.`/`..` or empty component; an output in an input's own directory; an
# output that is an input by physical path or file identity (`-ef`); an output outside `refs/` or
# through a symlink; an existing output; a missing runner or probe.
# Exit: 0 the report was written; 1 the report could not be written; 2 a refusal (arguments, the
# pin, containment, an input image) or a run not performed.
#
# What the report never carries: an image path, basename, title, digest, frame, pixel or image byte.
# Images are identified by an ordinal in invocation order, and the ordinal-to-path mapping is never
# written, not even to stdout. The header names only project-authored facts: the pin, the tool, the
# commit, the date, the image count, the window and the bounds.
LC_ALL=C; export LC_ALL
unset CDPATH   # a set CDPATH would let cd resolve a relative directory somewhere else and print it

usage='usage: owner-sweep.sh [--preset dev|release] [--out <path>] [--exec <file>] [--grom <file>] [--selftest] [--selftests <inventory> <ran>] <image>...'

case $0 in */*) here=${0%/*} ;; *) here=. ;; esac
real_root=$(cd -P -- "$here/.." 2> /dev/null && pwd -P) || {
  printf 'owner-sweep: cannot find the repository root\n' >&2
  exit 2
}
root=$real_root
pin_file=$root/data/expected/sweep-media.ids

# ---- the run-not-performed and report-write statuses ---------------------------------------------------------------
# run_sweep returns 2 for a refusal or a run not performed and 1 only when the report cannot be
# written; main returns it unchanged, so a caller can tell the two apart.

# ---- the CI gate: the production path only; --selftest and --selftests are CI-safe -------------------------
check_ci() {
  for ci_var in CI GITHUB_ACTIONS BUILD_ID TF_BUILD JENKINS_URL GITLAB_CI CIRCLECI TRAVIS APPVEYOR \
    TEAMCITY_VERSION BUILDKITE; do
    eval "ci_set=\${$ci_var:-}"
    if [ -n "$ci_set" ]; then
      printf 'owner-sweep: refusing to run in CI (%s is set): owner images are never used there\n' \
        "$ci_var" >&2
      return 1
    fi
  done
  return 0
}

# ---- argument parsing ------------------------------------------------------------------------------------------------------
# parse_args fills mode, inv, ran, preset, out, ex, gr and the newline-separated sw_images list.
# It prints the usage on a bad flag and returns 1, so the self-test can drive it directly.
parse_args() {
  mode=run
  inv=
  ran=
  preset=
  out=
  out_set=0
  ex=
  gr=
  sw_images=
  while [ "$#" -gt 0 ]; do
    case $1 in
      --selftest)
        mode=selftest
        shift
        ;;
      --selftests)
        [ "$#" -ge 3 ] || { printf 'owner-sweep: %s\n' "$usage" >&2; return 1; }
        mode=selftests
        inv=$2
        ran=$3
        shift 3
        ;;
      --preset)
        [ "$#" -ge 2 ] || { printf 'owner-sweep: %s\n' "$usage" >&2; return 1; }
        preset=$2
        shift 2
        ;;
      --out)
        [ "$#" -ge 2 ] || { printf 'owner-sweep: %s\n' "$usage" >&2; return 1; }
        out=$2
        out_set=1
        shift 2
        ;;
      --exec)
        [ "$#" -ge 2 ] || { printf 'owner-sweep: %s\n' "$usage" >&2; return 1; }
        ex=$2
        shift 2
        ;;
      --grom)
        [ "$#" -ge 2 ] || { printf 'owner-sweep: %s\n' "$usage" >&2; return 1; }
        gr=$2
        shift 2
        ;;
      -*)
        printf 'owner-sweep: %s\n' "$usage" >&2
        return 1
        ;;
      *)
        sw_images=$sw_images$1'
'
        shift
        ;;
    esac
  done
  case $preset in
    '' | dev | release) ;;
    *)
      printf 'owner-sweep: %s\n' "$usage" >&2
      return 1
      ;;
  esac
  return 0
}

# ---- the pin: one awk key reader; numbers, names and relative paths validated separately -------------------
pin_get() { awk -v k="$1" '!/^#/ && $1 == k { sub(/^[^ \t]+[ \t]+/, ""); print; exit }' "$pin_file"; }

pin_num() {
  case $2 in
    '' | *[!0-9]*) printf 'owner-sweep: the pin key %s is not a non-negative decimal integer\n' "$1" >&2; return 1 ;;
  esac
  return 0
}

pin_name() {
  [ -n "$2" ] || { printf 'owner-sweep: the pin key %s is empty\n' "$1" >&2; return 1; }
  case $2 in
    */* | . | .. | -*)
      printf 'owner-sweep: the pin key %s is not a single path component\n' "$1" >&2
      return 1
      ;;
  esac
  return 0
}

pin_rel() {
  [ -n "$2" ] || { printf 'owner-sweep: the pin key %s is empty\n' "$1" >&2; return 1; }
  case $2 in
    /*) printf 'owner-sweep: the pin key %s is absolute\n' "$1" >&2; return 1 ;;
    .. | ../* | */.. | */../*)
      printf 'owner-sweep: the pin key %s carries a .. component\n' "$1" >&2
      return 1
      ;;
  esac
  return 0
}

# load_pin reads the nine keys and validates them. A missing or malformed pin is a refusal by name.
load_pin() {
  [ -f "$pin_file" ] || { printf 'owner-sweep: the pin %s is missing\n' "$pin_file" >&2; return 1; }
  p_max_images=$(pin_get max-images)
  p_window=$(pin_get window-frames)
  p_per_image_wall=$(pin_get per-image-wall-ms)
  p_total_wall=$(pin_get total-wall-s)
  p_preset=$(pin_get preset)
  p_runner=$(pin_get runner)
  p_probe=$(pin_get probe)
  p_magic=$(pin_get magic)
  p_default_out=$(pin_get default-out)
  pin_num max-images "$p_max_images" || return 1
  pin_num window-frames "$p_window" || return 1
  pin_num per-image-wall-ms "$p_per_image_wall" || return 1
  pin_num total-wall-s "$p_total_wall" || return 1
  [ "$p_max_images" -ge 1 ] || { printf 'owner-sweep: the pin key max-images is below 1\n' >&2; return 1; }
  [ "$p_window" -ge 1 ] || { printf 'owner-sweep: the pin key window-frames is below 1\n' >&2; return 1; }
  [ "$p_per_image_wall" -ge 1 ] && [ "$p_per_image_wall" -le 4294967295 ] || {
    printf 'owner-sweep: the pin key per-image-wall-ms is outside 1..4294967295\n' >&2
    return 1
  }
  [ "$p_total_wall" -ge 1 ] || { printf 'owner-sweep: the pin key total-wall-s is below 1\n' >&2; return 1; }
  pin_name preset "$p_preset" || return 1
  case $p_preset in
    dev | release) ;;
    *) printf 'owner-sweep: the pin key preset is neither dev nor release\n' >&2; return 1 ;;
  esac
  pin_rel runner "$p_runner" || return 1
  pin_rel probe "$p_probe" || return 1
  pin_rel default-out "$p_default_out" || return 1
  case $p_magic in
    '' | *[!0-9a-f]*) printf 'owner-sweep: the pin key magic is not lower-case hexadecimal\n' >&2; return 1 ;;
  esac
  [ "${#p_magic}" -eq 16 ] || { printf 'owner-sweep: the pin key magic is not eight bytes\n' >&2; return 1; }
  [ -n "$preset" ] || preset=$p_preset
  case $preset in
    dev | release) ;;
    *) printf 'owner-sweep: the preset %s is neither dev nor release\n' "$preset" >&2; return 1 ;;
  esac
  return 0
}

# ---- the containment judgement: one function, called by the write path and by the self-test -----------------
# out_plain <path>: true when no component is empty, `.` or `..`. Checked before anything resolves or
# creates a directory, so a `..` in `--out` cannot create a directory outside `refs/` before refusal
# (WR-02) and a trailing slash or `dir/..` is refused before `mkdir` (IN-05). An absolute path is
# allowed; only its components are judged.
out_plain() {
  op_p=$1
  case $op_p in
    '' | */) return 1 ;;
  esac
  op_p=${op_p#/}
  while [ -n "$op_p" ]; do
    case $op_p in
      */*) op_comp=${op_p%%/*}; op_p=${op_p#*/} ;;
      *) op_comp=$op_p; op_p= ;;
    esac
    case $op_comp in
      '' | . | ..) return 1 ;;
    esac
  done
  return 0
}

# can_write <candidate>: returns 0 only when the candidate may be written under the rules. It refuses
# a path with an empty/`.`/`..` component, a symlink at the final component, resolves the nearest
# existing ancestor of the candidate's directory with a physical `cd -P`, requires the candidate's
# directory to lie under `$root/refs/` (a directory that cannot be resolved is refused), refuses a
# candidate that is an input by physical path or by file identity (`-ef`, which also covers a hard
# link), and refuses a candidate in an input's own directory or under it. The one exception is an
# input directory that contains `$root/refs/` (an input in the work-tree root or above it, or the two
# system images kept beside `refs/`): the default output must stay usable there, so only an output in
# that directory itself is refused, not one in a subdirectory of it. The inputs are $sw_inputs, set
# by run_sweep before the write path. Nothing is created or opened here.
can_write() {
  cw_out=$1
  cw_reason=
  if ! out_plain "$cw_out"; then cw_reason='has a . or .. component'; return 1; fi
  if [ -L "$cw_out" ]; then cw_reason='is a symlink'; return 1; fi
  case $cw_out in */*) cw_dir=${cw_out%/*} ;; *) cw_dir=. ;; esac
  [ -n "$cw_dir" ] || cw_dir=/
  cw_probe=$cw_dir
  cw_rest=
  while [ ! -e "$cw_probe" ]; do
    cw_rest=/${cw_probe##*/}$cw_rest
    case $cw_probe in
      */*) cw_probe=${cw_probe%/*} ;;
      *) cw_probe=. ;;
    esac
    [ -n "$cw_probe" ] || cw_probe=/
  done
  cw_phys=$(cd -P -- "$cw_probe" 2> /dev/null && pwd -P) || { cw_reason='is outside refs/'; return 1; }
  cw_outdir=$cw_phys$cw_rest
  case $cw_outdir/ in
    "$root/refs/"*) ;;
    *) cw_reason='is outside refs/'; return 1 ;;
  esac
  cw_outp=$cw_outdir/${cw_out##*/}
  while IFS= read -r cw_in; do
    [ -n "$cw_in" ] || continue
    case $cw_in in */*) cw_ind=${cw_in%/*} ;; *) cw_ind=. ;; esac
    cw_inp=$(cd -P -- "${cw_ind:-/}" 2> /dev/null && pwd -P) || continue
    cw_inpath=$cw_inp/${cw_in##*/}
    if [ "$cw_outp" = "$cw_inpath" ] || { [ -e "$cw_out" ] && [ -e "$cw_in" ] && [ "$cw_out" -ef "$cw_in" ]; }; then
      cw_reason='is an input'
      return 1
    fi
    if [ "$cw_outdir" = "$cw_inp" ]; then
      cw_reason='is inside the input tree'
      return 1
    fi
    case $cw_outdir/ in
      "$cw_inp/"*)
        case "$root/refs/" in
          "$cw_inp/"*) ;;
          *) cw_reason='is inside the input tree'; return 1 ;;
        esac
        ;;
    esac
  done <<EOF
$sw_inputs
EOF
  return 0
}

# prepare_output <candidate>: can_write, then create the leaf directory if it is absent and
# re-resolve it physically so a symlink placed at the leaf cannot redirect the write.
prepare_output() {
  po_out=$1
  can_write "$po_out" || return 1
  case $po_out in */*) po_dir=${po_out%/*} ;; *) po_dir=. ;; esac
  [ -n "$po_dir" ] || po_dir=/
  if [ ! -d "$po_dir" ]; then
    mkdir -p -- "$po_dir" || { cw_reason='cannot be created'; return 1; }
  fi
  po_phys=$(cd -P -- "$po_dir" 2> /dev/null && pwd -P) || { cw_reason='is outside refs/'; return 1; }
  case $po_phys/ in
    "$root/refs/"*) ;;
    *) cw_reason='is outside refs/'; return 1 ;;
  esac
  return 0
}

# ---- classification and the per-image run ----------------------------------------------------------------------------------
# classify_image <path>: returns 0 when the first eight bytes are the pin's IVSC magic, 1 when the
# magic differs (a magic-less image has no stated memory map, so it is counted unknown-memory-map and
# the loader is never called), and 2 when the bytes could not be read (a read error is a run not
# performed, never a format observation, WR-08).
classify_image() {
  od -An -tx1 -N8 -- "$1" > "$sw_work/magic.raw" 2> "$sw_work/magic.err"
  ci_rc=$?
  [ "$ci_rc" -eq 0 ] || return 2
  ci_magic=$(tr -d ' \n' < "$sw_work/magic.raw")
  [ "$ci_magic" = "$p_magic" ]
}

# alive <pid>: true while the process exists and is not a zombie. `kill -0` alone succeeds for a
# zombie, so an unwaited fast probe would look alive; `ps` closes that gap.
alive() {
  kill -0 "$1" 2> /dev/null || return 1
  al_stat=$(ps -o stat= -p "$1" 2> /dev/null)
  case $al_stat in
    Z*) return 1 ;;
  esac
  return 0
}

# run_probe <cap-seconds> <command...>: one bounded probe. The probe runs in the background so a
# signal trap can terminate it; a poll loop kills it after the cap, so the per-image wall bound is a
# hard bound on the probe too and not only on the runner (WR-03). Returns 124 when the cap fired and
# the probe's own exit status otherwise.
run_probe() {
  rp_cap=$1
  shift
  rm -f "$sw_work/probe.timeout"
  "$@" > "$sw_work/blank" 2> "$sw_work/blank.err" &
  sw_child=$!
  rp_i=0
  while alive "$sw_child"; do
    if [ "$rp_i" -ge "$rp_cap" ]; then
      : > "$sw_work/probe.timeout"
      kill -TERM "$sw_child" 2> /dev/null
      rp_j=0
      while alive "$sw_child" && [ "$rp_j" -lt 2 ]; do sleep 1; rp_j=$((rp_j + 1)); done
      alive "$sw_child" && kill -KILL "$sw_child" 2> /dev/null
      break
    fi
    sleep 1
    rp_i=$((rp_i + 1))
  done
  wait "$sw_child" 2> /dev/null
  rp_rc=$?
  sw_child=
  [ -f "$sw_work/probe.timeout" ] && return 124
  return "$rp_rc"
}

# run_one <ordinal> <image>: one runner process, then one blank probe when the container loaded. The
# report's status and reason for a refusal come from outcome.detail (the first refusal in
# exec, grom, cart order), never from slot.cart.*, so a refusal at exec or grom is reported rather
# than lost. A status of `-` means the cart was never attempted (CR-01), and a run outcome of
# missing-fixture/harness-fail/cancelled is a run-level failure, never `loaded`. A probe that did not
# perform, or whose delivered count disagrees with the runner, leaves the blank count unknown (`-`)
# and makes the sweep exit 2 rather than publish a false `blank 0` (WR-06).
run_one() {
  ro_n=$1
  ro_img=$2
  ro_outcome=
  ro_status=-
  ro_reason=-
  ro_fault=not-run
  ro_frames=0
  ro_blank=0
  ro_umap=0
  classify_image "$ro_img"
  case $? in
    0)
      "$sw_runner" --exec "$ex" --grom "$gr" --cart "$ro_img" \
        --wall-timeout-ms "$p_per_image_wall" "$sw_work/sweep.ivss" > "$sw_work/rep" 2> "$sw_work/err" &
      sw_child=$!
      wait "$sw_child" || true
      sw_child=
      ro_detail=$(sed -n 's/^outcome\.detail //p' "$sw_work/rep" | sed -n '1p')
      ro_out=$(sed -n 's/^outcome //p' "$sw_work/rep" | sed -n '1p')
      ro_cstatus=$(sed -n 's/^slot\.cart\.status //p' "$sw_work/rep" | sed -n '1p')
      ro_creason=$(sed -n 's/^slot\.cart\.reason //p' "$sw_work/rep" | sed -n '1p')
      ro_fault=$(sed -n 's/^cpu\.fault_reason //p' "$sw_work/rep" | sed -n '1p')
      ro_frames=$(sed -n 's/^output\.video\.frames //p' "$sw_work/rep" | sed -n '1p')
      [ -n "$ro_fault" ] || ro_fault=not-run
      [ -n "$ro_frames" ] || ro_frames=0
      case $ro_detail in
        load-refused*)
          ro_outcome=refused
          ro_status=$(printf '%s\n' "$ro_detail" | sed -n 's/.*status=\([^ ]*\).*/\1/p')
          ro_reason=$(printf '%s\n' "$ro_detail" | sed -n 's/.*reason=\([^ ]*\).*/\1/p')
          [ -n "$ro_status" ] || ro_status=-
          [ -n "$ro_reason" ] || ro_reason=-
          ro_fault=not-run
          ro_frames=0
          ;;
        *)
          if [ ! -s "$sw_work/rep" ]; then
            ro_outcome=not-performed
            ro_status=-
            ro_reason=-
            ro_fault=not-run
            ro_frames=0
            ro_blank=-
            sw_rc=2
          elif [ "$ro_out" = timeout ]; then
            ro_outcome=timeout
            [ -n "$ro_cstatus" ] && [ "$ro_cstatus" != "-" ] && ro_status=$ro_cstatus
            [ -n "$ro_creason" ] && ro_reason=$ro_creason
            ro_blank=-
          elif [ "$ro_out" = missing-fixture ] || [ "$ro_out" = harness-fail ] || [ "$ro_out" = cancelled ]; then
            ro_outcome=run-failed
            ro_status=-
            ro_reason=-
            ro_fault=not-run
            ro_frames=0
            ro_blank=-
            sw_rc=2
            printf 'owner-sweep: image %s: the run did not perform (outcome %s)\n' "$ro_n" "$ro_out" >&2
          elif [ -n "$ro_cstatus" ] && [ "$ro_cstatus" != "-" ]; then
            ro_outcome=loaded
            ro_status=$ro_cstatus
            ro_reason=${ro_creason:-0}
          else
            ro_outcome=not-performed
            ro_status=-
            ro_reason=-
            ro_fault=not-run
            ro_frames=0
            ro_blank=-
            sw_rc=2
          fi
          ;;
      esac
      if [ "$ro_outcome" = loaded ]; then
        run_probe "$sw_probe_cap" "$sw_probe" --frames "$p_window" --exec "$ex" --grom "$gr" --cart "$ro_img"
        rp_rc=$?
        if [ "$rp_rc" -ne 0 ]; then
          ro_blank=-
          sw_rc=2
          printf 'owner-sweep: image %s: the blank probe did not perform (exit %s)\n' "$ro_n" "$rp_rc" >&2
        else
          ro_blank=$(awk '$1 == "frame" && $3 == "displayed" && $4 == "no" { n++ } END { print n + 0 }' "$sw_work/blank")
          ro_delivered=$(awk '$1 == "frame" && $3 == "displayed" && ($4 == "yes" || $4 == "no") { n++ } END { print n + 0 }' "$sw_work/blank")
          if [ "$ro_delivered" -ne "$ro_frames" ]; then
            ro_blank=-
            sw_rc=2
            printf 'owner-sweep: image %s: the probe delivered %s frames, the runner reported %s\n' \
              "$ro_n" "$ro_delivered" "$ro_frames" >&2
          fi
        fi
      fi
      ;;
    1)
      ro_outcome=unknown-memory-map
      ro_umap=1
      ;;
    *)
      ro_outcome=not-performed
      ro_status=-
      ro_reason=-
      ro_fault=not-run
      ro_frames=0
      ro_blank=-
      sw_rc=2
      printf 'owner-sweep: image %s: the image could not be read\n' "$ro_n" >&2
      ;;
  esac
  printf 'image %s outcome %s status %s reason %s fault %s frames %s blank %s unknown-map %s\n' \
    "$ro_n" "$ro_outcome" "$ro_status" "$ro_reason" "$ro_fault" "$ro_frames" "$ro_blank" "$ro_umap" \
    >> "$sw_work/rows" || return 1
  return 0
}

# require_image <role> <path>: a named refusal for a missing, non-regular or unreadable system image,
# before the per-image loop (CR-01). A typo in `--exec`/`--grom` must never be reported as `loaded`.
require_image() {
  ri_role=$1
  ri_path=$2
  [ -n "$ri_path" ] || {
    printf 'owner-sweep: no %s image: --%s is required\n' "$ri_role" "$ri_role" >&2
    return 1
  }
  [ -f "$ri_path" ] || {
    printf 'owner-sweep: the %s image is not a regular file\n' "$ri_role" >&2
    return 1
  }
  [ -r "$ri_path" ] || {
    printf 'owner-sweep: the %s image is unreadable\n' "$ri_role" >&2
    return 1
  }
  return 0
}

# sweep_cleanup removes the work tree (which holds the runner's full report, including the owner
# cartridge digest) and terminates any child still running. It is idempotent and safe to call from
# the normal path and from a signal trap (WR-04).
sweep_cleanup() {
  if [ -n "$sw_child" ]; then
    kill -TERM "$sw_child" 2> /dev/null
    kill -KILL "$sw_child" 2> /dev/null
  fi
  sw_child=
  if [ -n "$sw_work" ]; then rm -rf "$sw_work"; fi
  sw_work=
  if [ -n "$sw_tmp" ]; then rm -f "$sw_tmp"; fi
  sw_tmp=
}

# ---- the sweep: refusals in the pinned order, then the per-image ladder and the one report ------------------
run_sweep() {
  sw_rc=0
  sw_work=
  sw_tmp=
  sw_child=
  load_pin || return 2
  sw_n=0
  while IFS= read -r sw_img; do
    [ -n "$sw_img" ] || continue
    sw_n=$((sw_n + 1))
  done <<EOF
$sw_images
EOF
  [ "$sw_n" -gt 0 ] || { printf 'owner-sweep: no images: the census is empty\n' >&2; return 2; }
  sw_i=0
  while IFS= read -r sw_img; do
    [ -n "$sw_img" ] || continue
    sw_i=$((sw_i + 1))
    [ -f "$sw_img" ] || { printf 'owner-sweep: no image %s\n' "$sw_i" >&2; return 2; }
    [ -r "$sw_img" ] || { printf 'owner-sweep: image %s is unreadable\n' "$sw_i" >&2; return 2; }
  done <<EOF
$sw_images
EOF
  [ "$sw_n" -le "$p_max_images" ] || {
    printf 'owner-sweep: count %s above the pin %s\n' "$sw_n" "$p_max_images" >&2
    return 2
  }
  require_image exec "$ex" || return 2
  require_image grom "$gr" || return 2
  if [ "$out_set" -eq 1 ] && [ -z "$out" ]; then
    printf 'owner-sweep: the output path is empty\n' >&2
    return 2
  fi
  [ -n "$out" ] || out=$root/$p_default_out
  sw_runner=$root/build/$preset/$p_runner
  sw_probe=$root/build/$preset/$p_probe
  sw_probe_cap=$(( (p_per_image_wall + 999) / 1000 ))
  [ "$sw_probe_cap" -ge 1 ] || sw_probe_cap=1
  sw_inputs=$(printf '%s\n' "$ex" "$gr" "$sw_images")
  can_write "$out" || { printf 'owner-sweep: the output %s %s\n' "$out" "$cw_reason" >&2; return 2; }
  if [ -e "$out" ] || [ -L "$out" ]; then
    printf 'owner-sweep: the output %s already exists\n' "$out" >&2
    return 2
  fi
  [ -x "$sw_runner" ] || { printf 'owner-sweep: no runner %s\n' "$sw_runner" >&2; return 2; }
  [ -x "$sw_probe" ] || { printf 'owner-sweep: no probe %s\n' "$sw_probe" >&2; return 2; }
  sw_work=$(mktemp -d "${TMPDIR:-/tmp}/owner-sweep.XXXXXX" 2> /dev/null) || {
    printf 'owner-sweep: cannot make a temporary directory\n' >&2
    return 2
  }
  sw_work=$(cd -P -- "$sw_work" 2> /dev/null && pwd -P) || {
    sweep_cleanup
    printf 'owner-sweep: cannot resolve the temporary directory\n' >&2
    return 2
  }
  case $sw_work/ in
    "$real_root/"*)
      sweep_cleanup
      printf 'owner-sweep: TMPDIR is inside the work tree\n' >&2
      return 2
      ;;
  esac
  {
    printf 'ivss 1\n'
    printf 'id owner-sweep\n'
    printf 'profile intv-2609-ntsc-family-p1\n'
    printf 'content exec user\n'
    printf 'content grom user\n'
    printf 'content cart user\n'
    printf 'run-to %s frames\n' "$p_window"
  } > "$sw_work/sweep.ivss" || {
    sweep_cleanup
    printf 'owner-sweep: cannot write the temporary scenario\n' >&2
    return 2
  }
  : > "$sw_work/rows" || {
    sweep_cleanup
    printf 'owner-sweep: cannot create the report rows\n' >&2
    return 1
  }
  sw_started=$(date +%s)
  sw_i=0
  while IFS= read -r sw_img; do
    [ -n "$sw_img" ] || continue
    sw_i=$((sw_i + 1))
    if [ $(( $(date +%s) - sw_started )) -ge "$p_total_wall" ]; then
      printf 'image %s outcome not-performed status - reason - fault not-run frames 0 blank - unknown-map 0\n' \
        "$sw_i" >> "$sw_work/rows" || {
        sweep_cleanup
        printf 'owner-sweep: cannot write a report row\n' >&2
        return 1
      }
      sw_rc=2
      continue
    fi
    run_one "$sw_i" "$sw_img" || {
      sweep_cleanup
      printf 'owner-sweep: cannot write a report row\n' >&2
      return 1
    }
  done <<EOF
$sw_images
EOF
  sw_rows=$(awk 'END { print NR + 0 }' "$sw_work/rows") || {
    sweep_cleanup
    printf 'owner-sweep: cannot count the report rows\n' >&2
    return 1
  }
  if [ "$sw_rows" -ne "$sw_n" ]; then
    sweep_cleanup
    printf 'owner-sweep: the report has %s rows for %s images\n' "$sw_rows" "$sw_n" >&2
    return 1
  fi
  sw_commit=$(git -C "$real_root" rev-parse --short HEAD 2> /dev/null) || sw_commit=unknown
  [ -n "$sw_commit" ] || sw_commit=unknown
  {
    printf '# owner-sweep: owner-local observation, evidence: none, never a gate or a claim\n'
    printf '# pin: data/expected/sweep-media.ids\n'
    printf '# tool: tools/owner-sweep.sh\n'
    printf '# commit: %s\n' "$sw_commit"
    printf '# date: %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
    printf '# images: %s\n' "$sw_n"
    printf '# window: %s frames\n' "$p_window"
    printf '# bounds: max-images %s, per-image %s ms, total %s s\n' \
      "$p_max_images" "$p_per_image_wall" "$p_total_wall"
    cat "$sw_work/rows"
    printf '# end %s\n' "$sw_rows"
  } > "$sw_work/report" || {
    sweep_cleanup
    printf 'owner-sweep: cannot compose the report\n' >&2
    return 1
  }
  prepare_output "$out" || {
    printf 'owner-sweep: the output %s %s\n' "$out" "${cw_reason:-cannot be created}" >&2
    sweep_cleanup
    return 1
  }
  sw_tmp=$po_phys/.owner-sweep.$$.tmp
  cat "$sw_work/report" > "$sw_tmp" || {
    rm -f "$sw_tmp"
    sw_tmp=
    sweep_cleanup
    printf 'owner-sweep: cannot write the report %s\n' "$out" >&2
    return 1
  }
  mv -f -- "$sw_tmp" "$out" || {
    rm -f "$sw_tmp"
    sw_tmp=
    sweep_cleanup
    printf 'owner-sweep: cannot write the report %s\n' "$out" >&2
    return 1
  }
  sw_tmp=
  sweep_cleanup
  return "$sw_rc"
}

# ---- the self-test: CI-safe, synthetic, and outside the work tree -----------------------------------------------------------
# reset_sweep points the production functions at the scratch tree. set_images fills the newline list.
reset_sweep() {
  root=$st
  pin_file=$st/sweep-media.ids
  preset=release
  ex=$st/inputs/exec.bin
  gr=$st/inputs/grom.bin
  out=
  out_set=0
  sw_images=
  sw_rc=0
}
set_images() { sw_images=$(printf '%s\n' "$@"); }

selftest_cases() {
  st_cases=0
  st_ok=0
  st_name=setup
  st_fail() {
    printf 'owner-sweep: selftest case %s failed: %s\n' "$st_name" "$1" >&2
    exit 1
  }
  st_pass() {
    st_cases=$((st_cases + 1))
    st_ok=$((st_ok + 1))
    printf -- '-- sweep-case %s ok\n' "$1"
  }
  st=$(mktemp -d "${TMPDIR:-/tmp}/owner-sweep-selftest.XXXXXX" 2> /dev/null) || {
    printf 'owner-sweep: cannot make a scratch tree\n' >&2
    exit 1
  }
  st=$(cd -P -- "$st" 2> /dev/null && pwd -P) || {
    rm -rf "$st"
    printf 'owner-sweep: cannot resolve the scratch tree\n' >&2
    exit 1
  }
  case $st/ in
    "$real_root/"*)
      rm -rf "$st"
      printf 'owner-sweep: TMPDIR is inside the work tree\n' >&2
      exit 1
      ;;
  esac
  trap 'rm -rf "$st"' EXIT
  trap 'exit 1' HUP INT TERM
  mkdir -p "$st/build/release/runner" "$st/build/release/tests" "$st/inputs" "$st/refs/games" \
    || st_fail 'cannot make the scratch tree'

  # The fake runner reads the marker byte after the eight magic bytes, so the production resolver,
  # the production parser and the production probe loop are the ones under test. It logs each
  # invocation to SWEEP_FAKE_LOG, which the unknown-map case reads to prove the loader was not called.
  cat > "$st/build/release/runner/ivs-run" <<'FAKE'
#!/bin/sh
img=
prev=
for a in "$@"; do
  [ "$prev" = "--cart" ] && img=$a
  prev=$a
done
if [ -n "${SWEEP_FAKE_LOG:-}" ] && [ -n "$img" ]; then printf '%s\n' "$img" >> "$SWEEP_FAKE_LOG"; fi
marker=$(dd if="$img" bs=1 skip=8 count=1 2> /dev/null)
case $marker in
  C)
    printf 'slot.cart.status ok\nslot.cart.reason 0\ncpu.run_state running\ncpu.fault_reason none\noutput.video.frames 300\n'
    exit 0
    ;;
  R)
    printf 'outcome.detail load-refused role=cart status=IVS_E_MALFORMED reason=3\n'
    printf 'slot.cart.status IVS_E_MALFORMED\nslot.cart.reason 3\ncpu.fault_reason not-run\noutput.video.frames 0\n'
    exit 14
    ;;
  E)
    printf 'outcome.detail load-refused role=exec status=IVS_E_MALFORMED reason=3\n'
    printf 'slot.exec.status IVS_E_MALFORMED\nslot.exec.reason 3\ncpu.fault_reason not-run\noutput.video.frames 0\n'
    exit 14
    ;;
  F)
    printf 'slot.cart.status ok\nslot.cart.reason 0\ncpu.run_state faulted\n'
    printf 'cpu.fault_reason unsupported-mvo-sss-eq-mmm\noutput.video.frames 0\n'
    exit 10
    ;;
  B)
    printf 'slot.cart.status ok\nslot.cart.reason 0\ncpu.run_state running\ncpu.fault_reason none\noutput.video.frames 300\n'
    exit 0
    ;;
  M)
    printf 'outcome missing-fixture\n'
    printf 'outcome.detail missing role=exec path=/nonexistent\n'
    printf 'slot.cart.status -\nslot.cart.reason -\ncpu.fault_reason not-run\noutput.video.frames 0\n'
    exit 13
    ;;
  P)
    printf 'slot.cart.status ok\nslot.cart.reason 0\ncpu.run_state running\ncpu.fault_reason none\noutput.video.frames 300\n'
    exit 0
    ;;
  *) exit 1 ;;
esac
FAKE
  cat > "$st/build/release/tests/ivs_blank_probe" <<'FAKE'
#!/bin/sh
img=
frames=0
prev=
for a in "$@"; do
  [ "$prev" = "--cart" ] && img=$a
  [ "$prev" = "--frames" ] && frames=$a
  prev=$a
done
marker=$(dd if="$img" bs=1 skip=8 count=1 2> /dev/null)
case $marker in
  C)
    i=0
    while [ "$i" -lt "$frames" ]; do
      d=yes
      [ "$i" -eq 0 ] && d=no
      printf 'frame %s displayed %s blocked-writes 0 stop IVS_STOP_FRAME\n' "$i" "$d"
      i=$((i + 1))
    done
    exit 0
    ;;
  B)
    i=0
    while [ "$i" -lt "$frames" ]; do
      d=yes
      [ "$i" -lt 2 ] && d=no
      printf 'frame %s displayed %s blocked-writes 0 stop IVS_STOP_FRAME\n' "$i" "$d"
      i=$((i + 1))
    done
    exit 0
    ;;
  F)
    i=0
    while [ "$i" -lt "$frames" ]; do
      printf 'frame %s displayed - blocked-writes - stop IVS_STOP_GUEST_FAULT\n' "$i"
      i=$((i + 1))
    done
    exit 0
    ;;
  *)
    printf 'blank-probe: an image was not loaded\n' >&2
    exit 3
    ;;
esac
FAKE
  chmod +x "$st/build/release/runner/ivs-run" "$st/build/release/tests/ivs_blank_probe" \
    || st_fail 'cannot make the fake tools executable'
  cat > "$st/sweep-media.ids" <<'PIN'
max-images 64
window-frames 300
per-image-wall-ms 30000
total-wall-s 1800
preset release
runner runner/ivs-run
probe tests/ivs_blank_probe
magic 89495653430d0a1a
default-out refs/owner-sweep/report.tsv
PIN
  awk '$1 == "max-images" { print "max-images 2"; next } { print }' \
    "$st/sweep-media.ids" > "$st/pin-max2.ids"
  awk '$1 == "runner" { print "runner runner/nope"; next } { print }' \
    "$st/sweep-media.ids" > "$st/pin-norunner.ids"
  printf '\211IVSC\r\n\032C' > "$st/refs/games/clean.ivsc"
  printf '\211IVSC\r\n\032R' > "$st/refs/games/refused.ivsc"
  printf '\211IVSC\r\n\032E' > "$st/refs/games/exec-refused.ivsc"
  printf '\211IVSC\r\n\032F' > "$st/refs/games/fault.ivsc"
  printf '\211IVSC\r\n\032B' > "$st/refs/games/blank.ivsc"
  printf '\211IVSC\r\n\032M' > "$st/refs/games/missing-fixture.ivsc"
  printf '\211IVSC\r\n\032P' > "$st/refs/games/probe-fail.ivsc"
  dd if=/dev/zero of="$st/refs/games/flat.bin" bs=16 count=1 2> /dev/null
  : > "$st/inputs/exec.bin"
  : > "$st/inputs/grom.bin"
  SWEEP_FAKE_LOG=$st/calls.log
  export SWEEP_FAKE_LOG
  : > "$SWEEP_FAKE_LOG"

  # The committed pin is read by the production path only, so the gate would never notice a typo in
  # its bounds, magic or paths. Read it here and join its magic to the core's own eight bytes, so a
  # real-pin/core drift fails the self-test instead of misclassifying every container (WR-10).
  st_name=sweep-pin-committed
  pin_file=$real_root/data/expected/sweep-media.ids
  load_pin || st_fail 'the committed pin is malformed'
  core_magic=$(grep -m 1 'ivsc_magic\[IVS_IVSC_MAGIC_BYTES\]' "$real_root/core/src/content/ivsc.c" \
    | grep -o '0x[0-9A-Fa-f][0-9A-Fa-f]u' | sed 's/^0x//; s/u$//' | tr 'A-F' 'a-f' | tr -d '\n')
  [ "${#core_magic}" -eq 16 ] || st_fail 'the core magic is not eight bytes'
  [ "$p_magic" = "$core_magic" ] || st_fail "the committed pin magic $p_magic is not the core's $core_magic"
  scratch_magic=$(awk '$1 == "magic" { print $2 }' "$st/sweep-media.ids")
  [ "$scratch_magic" = "$core_magic" ] || st_fail 'the scratch pin magic is not the core magic'
  st_pass "$st_name"

  # ---- the case helpers ---------------------------------------------------------------------------
  expect_reason() {
    er_want=$1
    shift
    er_out=$st/refusal.out
    if "$@" > /dev/null 2> "$er_out"; then
      st_fail "expected a refusal containing '$er_want', got success"
    fi
    grep -q -F -e "$er_want" "$er_out" || st_fail "expected '$er_want', got '$(cat "$er_out")'"
  }
  expect_cw() {
    ec_want=$1
    if can_write "$2"; then st_fail "allowed $2"; fi
    case $cw_reason in
      *"$ec_want"*) ;;
      *) st_fail "expected '$ec_want', got '$cw_reason'" ;;
    esac
  }
  count_row() {
    cr_name=$1
    cr_img=$2
    cr_out=$3
    cr_want=$4
    st_name=$cr_name
    reset_sweep
    set_images "$cr_img"
    out=$st/refs/owner-sweep/$cr_out
    rm -f "$out"
    run_sweep 2> "$st/last.err" || st_fail "run_sweep refused: $(cat "$st/last.err")"
    cr_row=$(sed -n 's/^image 1 //p' "$out" | sed -n '1p')
    [ "$cr_row" = "$cr_want" ] || st_fail "row '$cr_row' != '$cr_want'"
    st_pass "$cr_name"
  }

  # 1. A CI environment is refused by name, and the check covers more than `CI`/`GITHUB_ACTIONS`.
  st_name=sweep-refuses-ci
  if ( CI=1; export CI; check_ci ) 2> "$st/ci.out"; then st_fail 'check_ci allowed CI'; fi
  grep -q 'refusing to run in CI' "$st/ci.out" || st_fail "got '$(cat "$st/ci.out")'"
  if ( unset CI GITHUB_ACTIONS BUILD_ID TF_BUILD JENKINS_URL GITLAB_CI CIRCLECI TRAVIS APPVEYOR \
      TEAMCITY_VERSION BUILDKITE; GITLAB_CI=1; export GITLAB_CI; check_ci ) 2> "$st/ci2.out"; then
    st_fail 'check_ci allowed GITLAB_CI'
  fi
  grep -q 'GITLAB_CI is set' "$st/ci2.out" || st_fail "got '$(cat "$st/ci2.out")'"
  if ( unset CI GITHUB_ACTIONS BUILD_ID TF_BUILD JENKINS_URL GITLAB_CI CIRCLECI TRAVIS APPVEYOR \
      TEAMCITY_VERSION BUILDKITE; TEAMCITY_VERSION=1; export TEAMCITY_VERSION; check_ci ) 2> "$st/ci3.out"; then
    st_fail 'check_ci allowed TEAMCITY_VERSION'
  fi
  grep -q 'TEAMCITY_VERSION is set' "$st/ci3.out" || st_fail "got '$(cat "$st/ci3.out")'"
  st_pass "$st_name"

  # 2. An unknown flag prints the usage.
  st_name=sweep-refuses-bad-args
  if parse_args --bogus 2> "$st/args.out"; then st_fail 'parse_args allowed an unknown flag'; fi
  grep -q 'usage:' "$st/args.out" || st_fail "got '$(cat "$st/args.out")'"
  st_pass "$st_name"

  # 3. Zero images is an error, never an empty pass.
  st_name=sweep-refuses-zero-images
  reset_sweep
  expect_reason 'no images: the census is empty' run_sweep
  st_pass "$st_name"

  # 4. A missing named image is named by ordinal, never by path.
  st_name=sweep-refuses-missing-image
  reset_sweep
  set_images "$st/refs/games/nope.ivsc"
  expect_reason 'no image 1' run_sweep
  st_pass "$st_name"

  # 5. A count above the pin is a refusal, never a truncated sweep.
  st_name=sweep-refuses-count-above-pin
  reset_sweep
  pin_file=$st/pin-max2.ids
  cp "$st/refs/games/clean.ivsc" "$st/refs/games/c2.ivsc"
  cp "$st/refs/games/clean.ivsc" "$st/refs/games/c3.ivsc"
  set_images "$st/refs/games/clean.ivsc" "$st/refs/games/c2.ivsc" "$st/refs/games/c3.ivsc"
  expect_reason 'count 3 above the pin 2' run_sweep
  st_pass "$st_name"

  # 6. An output in an input's own directory, or under it, is refused.
  st_name=sweep-refuses-output-inside-tree
  reset_sweep
  set_images "$st/refs/games/clean.ivsc"
  sw_inputs=$(printf '%s\n' "$ex" "$gr" "$sw_images")
  mkdir -p "$st/refs/games/sub"
  expect_cw 'is inside the input tree' "$st/refs/games/sub/report.tsv"
  expect_cw 'is inside the input tree' "$st/refs/games/report.tsv"
  st_pass "$st_name"

  # 7. An output that is an input by file identity is refused.
  st_name=sweep-refuses-output-input-identity
  reset_sweep
  set_images "$st/refs/games/clean.ivsc"
  sw_inputs=$(printf '%s\n' "$ex" "$gr" "$sw_images")
  rm -f "$st/refs/linked.ivsc"
  ln "$st/refs/games/clean.ivsc" "$st/refs/linked.ivsc"
  expect_cw 'is an input' "$st/refs/linked.ivsc"
  st_pass "$st_name"

  # 8. An output outside refs/ is refused.
  st_name=sweep-refuses-output-outside-refs
  reset_sweep
  set_images "$st/refs/games/clean.ivsc"
  sw_inputs=$(printf '%s\n' "$ex" "$gr" "$sw_images")
  expect_cw 'is outside refs/' "$st/elsewhere/report.tsv"
  st_pass "$st_name"

  # 9. A symlink at the output is refused.
  st_name=sweep-refuses-output-symlink
  reset_sweep
  set_images "$st/refs/games/clean.ivsc"
  sw_inputs=$(printf '%s\n' "$ex" "$gr" "$sw_images")
  rm -f "$st/refs/link.tsv"
  ln -s /owner-sweep-selftest-nonexistent "$st/refs/link.tsv"
  expect_cw 'is a symlink' "$st/refs/link.tsv"
  rm -f "$st/refs/link.tsv"
  st_pass "$st_name"

  # 10. An existing output is refused, so a second invocation needs the first removed.
  st_name=sweep-refuses-existing-output
  reset_sweep
  set_images "$st/refs/games/clean.ivsc"
  mkdir -p "$st/refs/owner-sweep"
  : > "$st/refs/owner-sweep/exists.tsv"
  out=$st/refs/owner-sweep/exists.tsv
  expect_reason 'already exists' run_sweep
  rm -f "$st/refs/owner-sweep/exists.tsv"
  st_pass "$st_name"

  # 11. A missing runner is refused by name.
  st_name=sweep-refuses-missing-runner
  reset_sweep
  pin_file=$st/pin-norunner.ids
  set_images "$st/refs/games/clean.ivsc"
  expect_reason 'no runner' run_sweep
  st_pass "$st_name"

  # 12. A clean container loads end-to-end and yields the clean-load row.
  count_row sweep-counts-clean-load "$st/refs/games/clean.ivsc" clean.tsv \
    'outcome loaded status ok reason 0 fault none frames 300 blank 1 unknown-map 0'

  # 13. A cart refusal is read from outcome.detail and counted.
  count_row sweep-counts-named-refusal "$st/refs/games/refused.ivsc" refused.tsv \
    'outcome refused status IVS_E_MALFORMED reason 3 fault not-run frames 0 blank 0 unknown-map 0'

  # 14. The first refusal is not cart-only: this fake prints outcome.detail role=exec and no
  #     slot.cart.* line, so a cart-only parser would report -/- and this row proves it does not.
  count_row sweep-counts-exec-refusal "$st/refs/games/exec-refused.ivsc" exec-refused.tsv \
    'outcome refused status IVS_E_MALFORMED reason 3 fault not-run frames 0 blank 0 unknown-map 0'

  # 15. A magic-less image is counted unknown-memory-map, and the loader is not called.
  st_name=sweep-counts-unknown-memory-map
  reset_sweep
  set_images "$st/refs/games/flat.bin"
  out=$st/refs/owner-sweep/unknown.tsv
  rm -f "$out"
  : > "$SWEEP_FAKE_LOG"
  run_sweep 2> "$st/last.err" || st_fail "run_sweep refused: $(cat "$st/last.err")"
  um_row=$(sed -n 's/^image 1 //p' "$out" | sed -n '1p')
  [ "$um_row" = 'outcome unknown-memory-map status - reason - fault not-run frames 0 blank 0 unknown-map 1' ] \
    || st_fail "row '$um_row'"
  if grep -q -F -e 'flat.bin' "$SWEEP_FAKE_LOG"; then st_fail 'the loader was called for a magic-less image'; fi
  st_pass "$st_name"

  # 16. A CPU fault is a loaded container with the fault token and no delivered frame.
  count_row sweep-counts-cpu-fault "$st/refs/games/fault.ivsc" fault.tsv \
    'outcome loaded status ok reason 0 fault unsupported-mvo-sss-eq-mmm frames 0 blank 0 unknown-map 0'

  # 17. Blank frames come from the probe, not from the runner report.
  count_row sweep-counts-blank-frames "$st/refs/games/blank.ivsc" blank.tsv \
    'outcome loaded status ok reason 0 fault none frames 300 blank 2 unknown-map 0'

  # 18. The report is ordinal-only: no scratch path, no basename, no 64-hex digest, no frame row.
  st_name=sweep-report-ordinal-only
  reset_sweep
  set_images "$st/refs/games/clean.ivsc"
  out=$st/refs/owner-sweep/ordinal.tsv
  rm -f "$out"
  run_sweep 2> "$st/last.err" || st_fail "run_sweep refused: $(cat "$st/last.err")"
  if grep -q -F -e "$st" "$out"; then st_fail 'the report names the scratch path'; fi
  if grep -q -F -e 'clean.ivsc' "$out"; then st_fail 'the report names an image basename'; fi
  if grep -q -E '[0-9a-f]{64}' "$out"; then st_fail 'the report carries a 64-hex digest'; fi
  if grep -q '^frame ' "$out"; then st_fail 'the report carries a frame row'; fi
  st_pass "$st_name"

  # 19. A `..` (or a trailing slash) in --out is refused before anything is created, so a refused
  #     invocation cannot make a directory outside refs/ (WR-02, IN-05).
  st_name=sweep-refuses-output-dotdot
  reset_sweep
  set_images "$st/refs/games/clean.ivsc"
  rm -rf "$st/ivs-escape-dir"
  out=$st/refs/x/../../ivs-escape-dir/report.tsv
  out_set=1
  expect_reason 'has a . or .. component' run_sweep
  [ ! -e "$st/ivs-escape-dir" ] || st_fail 'a refused .. output created a directory outside refs/'
  reset_sweep
  set_images "$st/refs/games/clean.ivsc"
  out=$st/refs/owner-sweep/trailing/
  out_set=1
  expect_reason 'has a . or .. component' run_sweep
  [ ! -e "$st/refs/owner-sweep/trailing" ] || st_fail 'a refused trailing-slash output created a directory'
  st_pass "$st_name"

  # 20. An explicitly empty --out is a usage error, not a silent fallback to the default (IN-06).
  st_name=sweep-refuses-output-empty
  reset_sweep
  set_images "$st/refs/games/clean.ivsc"
  out=
  out_set=1
  expect_reason 'the output path is empty' run_sweep
  st_pass "$st_name"

  # 21. A missing or non-regular system image is refused before the loop, by name (CR-01).
  st_name=sweep-refuses-missing-exec
  reset_sweep
  set_images "$st/refs/games/clean.ivsc"
  ex=
  expect_reason 'no exec image' run_sweep
  reset_sweep
  set_images "$st/refs/games/clean.ivsc"
  ex=$st/inputs/nope.bin
  expect_reason 'the exec image is not a regular file' run_sweep
  reset_sweep
  set_images "$st/refs/games/clean.ivsc"
  mkdir -p "$st/inputs/dir-exec"
  ex=$st/inputs/dir-exec
  expect_reason 'the exec image is not a regular file' run_sweep
  st_pass "$st_name"

  # 22. A run-level failure is not `loaded`: the runner prints slot.cart.status - and outcome
  #     missing-fixture, so the row is run-failed and the sweep exits 2 (CR-01).
  st_name=sweep-counts-missing-fixture
  reset_sweep
  set_images "$st/refs/games/missing-fixture.ivsc"
  out=$st/refs/owner-sweep/missing-fixture.tsv
  rm -f "$out"
  run_sweep 2> "$st/last.err"
  mf_rc=$?
  [ "$mf_rc" -eq 2 ] || st_fail "a run not performed exited $mf_rc, expected 2"
  mf_row=$(sed -n 's/^image 1 //p' "$out" | sed -n '1p')
  [ "$mf_row" = 'outcome run-failed status - reason - fault not-run frames 0 blank - unknown-map 0' ] \
    || st_fail "row '$mf_row'"
  st_pass "$st_name"

  # 23. A probe failure is a named refusal, never `blank 0` (WR-06): the loaded row keeps its
  #     load outcome but the blank count is unknown and the sweep exits 2.
  st_name=sweep-counts-probe-failure
  reset_sweep
  set_images "$st/refs/games/probe-fail.ivsc"
  out=$st/refs/owner-sweep/probe-fail.tsv
  rm -f "$out"
  run_sweep 2> "$st/last.err"
  pf_rc=$?
  [ "$pf_rc" -eq 2 ] || st_fail "a probe failure exited $pf_rc, expected 2"
  pf_row=$(sed -n 's/^image 1 //p' "$out" | sed -n '1p')
  [ "$pf_row" = 'outcome loaded status ok reason 0 fault none frames 300 blank - unknown-map 0' ] \
    || st_fail "row '$pf_row'"
  grep -q 'the blank probe did not perform' "$st/last.err" || st_fail 'the probe failure was not named'
  st_pass "$st_name"

  # 24. A non-regular image is refused by ordinal, so a directory or FIFO cannot block the magic read
  #     or be misclassified (WR-07).
  st_name=sweep-refuses-non-regular-image
  reset_sweep
  mkdir -p "$st/refs/games/dir.ivsc"
  set_images "$st/refs/games/dir.ivsc"
  expect_reason 'no image 1' run_sweep
  rm -rf "$st/refs/games/dir.ivsc"
  reset_sweep
  rm -f "$st/refs/games/fifo.ivsc"
  mkfifo "$st/refs/games/fifo.ivsc" || st_fail 'cannot make a FIFO'
  set_images "$st/refs/games/fifo.ivsc"
  expect_reason 'no image 1' run_sweep
  rm -f "$st/refs/games/fifo.ivsc"
  st_pass "$st_name"

  # 25. The containment exception is live: an input in the work-tree root may use the default output
  #     under refs/ (WR-11). Without the exception this case would refuse.
  st_name=sweep-allows-input-in-worktree-root
  reset_sweep
  printf '\211IVSC\r\n\032C' > "$st/root-input.ivsc"
  set_images "$st/root-input.ivsc"
  out=
  out_set=0
  rm -f "$st/refs/owner-sweep/report.tsv"
  run_sweep 2> "$st/last.err" || st_fail "run_sweep refused: $(cat "$st/last.err")"
  [ -f "$st/refs/owner-sweep/report.tsv" ] || st_fail 'the default output was not written'
  st_pass "$st_name"

  # 26. A malformed pin is refused by name (WR-10).
  st_name=sweep-refuses-malformed-pin
  awk '$1 == "magic" { print "magic nothex"; next } { print }' \
    "$st/sweep-media.ids" > "$st/pin-bad.ids"
  reset_sweep
  pin_file=$st/pin-bad.ids
  set_images "$st/refs/games/clean.ivsc"
  expect_reason 'magic is not lower-case hexadecimal' run_sweep
  st_pass "$st_name"

  # 27. The documented exit codes are real: a refusal exits 2, and a report that cannot be written
  #     exits 1 (WR-01). The write-failure half needs a non-root user; root bypasses the mode.
  st_name=sweep-exit-codes
  reset_sweep
  run_sweep 2> /dev/null
  ec_rc=$?
  [ "$ec_rc" -eq 2 ] || st_fail "a refusal exited $ec_rc, expected 2"
  if [ "$(id -u)" -ne 0 ]; then
    mkdir -p "$st/refs/ro"
    chmod 500 "$st/refs/ro"
    reset_sweep
    set_images "$st/refs/games/clean.ivsc"
    out=$st/refs/ro/sub/report.tsv
    out_set=1
    run_sweep 2> /dev/null
    ec_rc=$?
    chmod 700 "$st/refs/ro"
    [ "$ec_rc" -eq 1 ] || st_fail "a report write failure exited $ec_rc, expected 1"
  fi
  st_pass "$st_name"

  # 28. The entry point refuses a CI environment before run_sweep, with exit 2 (IN-03, WR-09).
  st_name=sweep-main-refuses-ci
  ( unset CI GITHUB_ACTIONS BUILD_ID TF_BUILD JENKINS_URL GITLAB_CI CIRCLECI TRAVIS APPVEYOR \
      TEAMCITY_VERSION BUILDKITE
    GITHUB_ACTIONS=1
    export GITHUB_ACTIONS
    main --exec "$st/inputs/exec.bin" --grom "$st/inputs/grom.bin" "$st/refs/games/clean.ivsc" ) \
    > /dev/null 2> "$st/main-ci.out"
  mc_rc=$?
  [ "$mc_rc" -eq 2 ] || st_fail "main exited $mc_rc for a CI environment, expected 2"
  grep -q 'GITHUB_ACTIONS is set' "$st/main-ci.out" || st_fail "got '$(cat "$st/main-ci.out")'"
  st_pass "$st_name"

  # ---- the inventory guard's own honesty: three hermetic stand-ins, excluded from the inventory ----
  printf 'honesty-one\nhonesty-absent\n' > "$st/honesty1.ids"
  printf 'honesty-one\n' > "$st/honesty1.ran"
  if selftests_mode "$st/honesty1.ids" "$st/honesty1.ran" > "$st/h1.out" 2>&1; then
    printf -- '-- FAIL sweep-selftest-missing: honesty-absent\n'
    exit 1
  fi
  grep -q -x -F -e '-- FAIL sweep-selftest-missing: honesty-absent' "$st/h1.out" || {
    printf -- '-- FAIL sweep-selftest-missing: honesty-absent\n'
    exit 1
  }
  printf '# no rows\n' > "$st/honesty2.ids"
  : > "$st/honesty2.ran"
  if selftests_mode "$st/honesty2.ids" "$st/honesty2.ran" > "$st/h2.out" 2>&1; then
    printf -- '-- FAIL sweep-selftest-inventory: empty\n'
    exit 1
  fi
  grep -q -F -e '-- FAIL sweep-selftest-inventory:' "$st/h2.out" || {
    printf -- '-- FAIL sweep-selftest-inventory: empty\n'
    exit 1
  }
  printf 'honesty-one\n' > "$st/honesty3.ids"
  printf 'honesty-one\nhonesty-extra\n' > "$st/honesty3.ran"
  if selftests_mode "$st/honesty3.ids" "$st/honesty3.ran" > "$st/h3.out" 2>&1; then
    printf -- '-- FAIL sweep-selftest-inventory: honesty-extra\n'
    exit 1
  fi
  grep -q -x -F -e '-- FAIL sweep-selftest-inventory: honesty-extra' "$st/h3.out" || {
    printf -- '-- FAIL sweep-selftest-inventory: honesty-extra\n'
    exit 1
  }
  printf -- '-- sweep-selftest honesty ok\n'

  printf 'sweep=selftest cases=%s ok=%s\n' "$st_cases" "$st_ok"
  # st_ok counts the same passes as st_cases, so comparing them would be vacuous (IN-02); the
  # independent guard is the inventory check below, which refuses a committed name this run did not
  # pass and a passed name the inventory does not hold.
  return 0
}

# ---- the inventory check: every committed name must be a case this run passed --------------------------------
selftests_mode() {
  ss_inv=$1
  ss_ran=$2
  if [ ! -f "$ss_inv" ]; then
    printf -- '-- FAIL sweep-selftest-inventory: empty\n'
    return 1
  fi
  ss_names=$(awk '/^#/ { next } NF { print $1 }' "$ss_inv")
  if [ -z "$ss_names" ]; then
    printf -- '-- FAIL sweep-selftest-inventory: empty\n'
    return 1
  fi
  ss_bad=0
  ss_n=0
  for ss_name in $ss_names; do
    ss_n=$((ss_n + 1))
    if [ ! -f "$ss_ran" ] || ! grep -q -x -F -e "$ss_name" "$ss_ran"; then
      printf -- '-- FAIL sweep-selftest-missing: %s\n' "$ss_name"
      ss_bad=1
    fi
  done
  if [ -f "$ss_ran" ]; then
    while IFS= read -r ss_r; do
      [ -n "$ss_r" ] || continue
      if ! printf '%s\n' "$ss_names" | grep -q -x -F -e "$ss_r"; then
        printf -- '-- FAIL sweep-selftest-inventory: %s\n' "$ss_r"
        ss_bad=1
      fi
    done < "$ss_ran"
  fi
  [ "$ss_bad" -eq 0 ] || return 1
  printf 'sweep=selftests cases=%s ok\n' "$ss_n"
  return 0
}

# ---- main: --selftest and --selftests before the CI gate, so both are CI-safe ---------------------------------
main() {
  parse_args "$@" || return 2
  case $mode in
    selftest)
      selftest_cases
      return $?
      ;;
    selftests)
      selftests_mode "$inv" "$ran"
      return $?
      ;;
  esac
  check_ci || return 2
  # The production path owns the work tree, which holds the runner's full report (including the
  # owner cartridge digest). Remove it and stop any child on every exit or signal (WR-04).
  trap 'sweep_cleanup; exit 2' HUP INT TERM
  trap 'sweep_cleanup' EXIT
  run_sweep
  sw_main_rc=$?
  trap - EXIT HUP INT TERM
  sweep_cleanup
  return "$sw_main_rc"
}

main "$@"
exit $?
