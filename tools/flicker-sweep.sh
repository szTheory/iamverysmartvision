#!/bin/sh
# SPDX-License-Identifier: MIT
# The one-command authored flicker sweep (plan 92-02, PRB-01, Phase 92). NOT a gate step and never a CI lane: it is an
# owner-local observation (`evidence: none`) of the authored strobe-offset guest `FX-flicker-sweep-1` against the built
# module. It is never a claim, never a golden, never an exit criterion, and it moves no default.
#
# What it does: builds `ivs_blank_probe` and `ivs_images`, runs the guest under the boot stub with the zero graphics ROM,
# and writes ONE text report under `refs/` with a header naming the derivation page, the pin and the affine law, then one
# `offset <cycles> frame <k> displayed <yes|no|->` row per swept frame. Every constant it uses is read from
# `data/expected/flicker-sweep.ids`; no sweep number is typed here.
#
# Usage:
#   sh tools/flicker-sweep.sh [--preset dev|release] [--out <path>] [--selftest]
#   The default output is `refs/flicker-sweep/report.txt`. `--out` must resolve under `refs/`; any other location is
#   refused before a byte is written. `--selftest` proves the containment rules in five hand-run cases, starts no build
#   and no probe, and is in no gate inventory (like `tools/frontend-lane.sh --selftest`).
# Exit: 0 the report was written; 1 the report could not be written; 2 a refusal (arguments, the pin, containment);
#   3 the run was not performed (a build or the probe failed, or the probe did not report every frame).
LC_ALL=C; export LC_ALL
unset CDPATH

die() { printf 'flicker-sweep: %s\n' "$1" >&2; exit 2; }
unperformed() { printf 'flicker-sweep: %s\n' "$1" >&2; exit 3; }

case $0 in */*) here=${0%/*} ;; *) here=. ;; esac
root=$(cd -P -- "$here/.." 2> /dev/null && pwd -P) || die 'cannot find the repository root'
pin_file=$root/data/expected/flicker-sweep.ids
usage='usage: flicker-sweep.sh [--preset dev|release] [--out <path>] [--selftest]'

preset=release
out=
selftest=0
while [ "$#" -gt 0 ]; do
  case $1 in
    --selftest) selftest=1; shift ;;
    --preset) [ "$#" -ge 2 ] || die "$usage"; preset=$2; shift 2 ;;
    --out) [ "$#" -ge 2 ] || die "$usage"; out=$2; shift 2 ;;
    -*) die "$usage" ;;
    *) die "$usage" ;;
  esac
done
case $preset in dev | release) ;; *) die "$usage" ;; esac

# ---- the containment judgement: one function, called by the write path and by the selftest --------------------------------
# can_write <candidate>: returns 0 only when the candidate may be written under the rules. It resolves the nearest existing
# ancestor of the candidate's directory with a physical `cd -P`, requires that ancestor to lie under `$root/refs/` (a path
# that cannot be resolved is refused), refuses a symlink at the final component, and refuses a candidate that is an input by
# physical path or by file identity (`-ef`, which also covers a hard link). Nothing is created or opened here.
# The inputs are the two build-tree images; $in_ex and $in_cart are set before the write path (empty under --selftest).
can_write() {
  cw_out=$1
  cw_reason=
  if [ -L "$cw_out" ]; then cw_reason='is a symlink'; return 1; fi
  case $cw_out in */*) cw_dir=${cw_out%/*} ;; *) cw_dir=. ;; esac
  [ -n "$cw_dir" ] || cw_dir=/
  cw_probe=$cw_dir
  while [ ! -e "$cw_probe" ]; do
    case $cw_probe in
      */*) cw_probe=${cw_probe%/*} ;;
      *) cw_probe=. ;;
    esac
    [ -n "$cw_probe" ] || cw_probe=/
  done
  cw_phys=$(cd -P -- "$cw_probe" 2> /dev/null && pwd -P) || { cw_reason='is outside refs/'; return 1; }
  case $cw_phys/ in
    "$root/refs/"*) ;;
    *) cw_reason='is outside refs/'; return 1 ;;
  esac
  cw_outp=$cw_phys/${cw_out##*/}
  for cw_p in "${in_ex:-}" "${in_cart:-}"; do
    [ -n "$cw_p" ] || continue
    case $cw_p in */*) cw_pd=${cw_p%/*} ;; *) cw_pd=. ;; esac
    cw_pp=$(cd -P -- "$cw_pd" 2> /dev/null && pwd -P) || continue
    cw_pp=$cw_pp/${cw_p##*/}
    if [ "$cw_outp" = "$cw_pp" ] || { [ -e "$cw_out" ] && [ -e "$cw_p" ] && [ "$cw_out" -ef "$cw_p" ]; }; then
      cw_reason='is an input'
      return 1
    fi
  done
  return 0
}

# prepare_output <candidate>: can_write, then create the leaf directory if it is absent and re-resolve it physically so a
# symlink placed at the leaf cannot redirect the write. This is the rule that lets the default output work in a fresh checkout.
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

# ---- selftest: five hand-run cases over the production judgement ----------------------------------------------------------
selftest_cases() {
  st_cases=0
  st_ok=0
  st_dir=$root/refs/flicker-sweep
  st_made=
  st_fail() { printf 'selftest case %s %s\n' "$1" "$2" >&2; exit 1; }
  st_pass() { st_cases=$((st_cases + 1)); st_ok=$((st_ok + 1)); printf -- '-- flicker-sweep-case %s ok\n' "$1"; }
  trap 'rm -f "$st_dir/selftest-link" 2> /dev/null; [ -z "$st_made" ] || rmdir "$st_dir" 2> /dev/null || true' EXIT
  if [ ! -d "$st_dir" ]; then
    mkdir -p -- "$st_dir" || st_fail 1 'cannot create refs/flicker-sweep'
    st_made=1
  fi
  # Case 1: a literal path inside the tree but outside refs/ is refused.
  if can_write "$root/tests/flicker-sweep.txt"; then st_fail 1 'allowed a tests/ path'; fi
  case $cw_reason in *'outside refs/'*) st_pass 1 ;; *) st_fail 1 "$cw_reason" ;; esac
  # Case 2: a `..` spelling that resolves there is refused for the same reason.
  if can_write "$root/refs/../tests/flicker-sweep.txt"; then st_fail 2 'allowed a .. spelling'; fi
  case $cw_reason in *'outside refs/'*) st_pass 2 ;; *) st_fail 2 "$cw_reason" ;; esac
  # Case 3: a symlink at the output is refused.
  ln -s /flicker-sweep-selftest-nonexistent "$st_dir/selftest-link" 2> /dev/null
  if can_write "$st_dir/selftest-link"; then st_fail 3 'allowed a symlink'; fi
  case $cw_reason in *'is a symlink'*) st_pass 3 ;; *) st_fail 3 "$cw_reason" ;; esac
  rm -f "$st_dir/selftest-link"
  # Case 4: a path under refs/ is allowed.
  if can_write "$st_dir/report.txt"; then st_pass 4; else st_fail 4 "$cw_reason"; fi
  # Case 5: an allowed path whose leaf directory is absent is allowed and the leaf is created after the ancestor check.
  st_leaf=$st_dir/selftest-leaf
  rm -rf -- "$st_leaf"
  if prepare_output "$st_leaf/report.txt" && [ -d "$st_leaf" ]; then
    rm -rf -- "$st_leaf"
    st_pass 5
  else
    st_fail 5 "${cw_reason:-the leaf was not created}"
  fi
  printf 'selftest cases=%s ok=%s\n' "$st_cases" "$st_ok"
  [ "$st_cases" = "$st_ok" ]
}

if [ "$selftest" = 1 ]; then
  selftest_cases
  exit $?
fi

# ---- the pin: one awk key reader; names and numbers validated separately ---------------------------------------------------
[ -f "$pin_file" ] || die "the pin $pin_file is missing"
pin() { awk -v k="$1" '!/^#/ && $1 == k { sub(/^[^ \t]+[ \t]+/, ""); print; exit }' "$pin_file"; }

probe_dir=$(pin probe-dir)
probe=$(pin probe)
image_dir=$(pin image-dir)
exec_image=$(pin exec-image)
cart_image=$(pin cart-image)
grom_bytes=$(pin grom-bytes)
sweep_frames=$(pin sweep-frames)
sweep_base=$(pin sweep-base-cycles)
sweep_step=$(pin sweep-step-cycles)
accept_phase=$(pin accept-phase-cycles)

numkey() {
  case $2 in '' | *[!0-9]*) die "the pin key $1 is not a non-negative decimal integer" ;; esac
  [ "$2" -ge "$3" ] || die "the pin key $1 is below $3"
}
namekey() {
  [ -n "$2" ] || die "the pin key $1 is empty"
  case $2 in
    */*) die "the pin key $1 contains a slash" ;;
    . | ..) die "the pin key $1 is not a single path component" ;;
    -*) die "the pin key $1 begins with a dash" ;;
  esac
}
namekey probe-dir "$probe_dir"
namekey probe "$probe"
namekey image-dir "$image_dir"
namekey exec-image "$exec_image"
namekey cart-image "$cart_image"
numkey grom-bytes "$grom_bytes" 1
numkey sweep-frames "$sweep_frames" 1
numkey sweep-base-cycles "$sweep_base" 0
numkey sweep-step-cycles "$sweep_step" 0
numkey accept-phase-cycles "$accept_phase" 0

# ---- paths and containment, before anything is written --------------------------------------------------------------------
probe_path=$root/build/$preset/$probe_dir/$probe
exec_path=$root/build/$preset/$image_dir/$exec_image
cart_path=$root/build/$preset/$image_dir/$cart_image
in_ex=$exec_path
in_cart=$cart_path

if [ -z "$out" ]; then
  out=$root/refs/flicker-sweep/report.txt
fi
can_write "$out" || die "the output $out $cw_reason"

# ---- the build: output goes to stderr, so stdout stays the one result line ------------------------------------------------
cmake --build --preset "$preset" --target ivs_blank_probe ivs_images 1>&2 || unperformed "the build did not complete (cmake --build --preset $preset)"
[ -x "$probe_path" ] || unperformed "no probe $probe_path (the build did not produce it)"
[ -f "$exec_path" ] || unperformed "no image $exec_path"
[ -f "$cart_path" ] || unperformed "no image $cart_path"

# ---- the temporary zero GROM, outside the work tree -----------------------------------------------------------------------
tmp=$(mktemp -d "${TMPDIR:-/tmp}/flicker-sweep.XXXXXX" 2> /dev/null) || die 'cannot make a temporary directory'
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
tmp=$(cd -P -- "$tmp" 2> /dev/null && pwd -P) || die 'cannot resolve the temporary directory'
case $tmp/ in "$root/"*) die 'TMPDIR is inside the work tree' ;; esac
dd if=/dev/zero of="$tmp/zero-grom.bin" bs="$grom_bytes" count=1 > /dev/null 2>&1 || unperformed 'cannot write the temporary zero GROM'

# ---- the run: one probe pass, frames 0 through sweep_frames (frame 0 is consumed, not printed) -----------------------------
if ! "$probe_path" --frames "$((sweep_frames + 1))" --exec "$exec_path" --grom "$tmp/zero-grom.bin" --cart "$cart_path" > "$tmp/rows" 2> "$tmp/err"; then
  unperformed 'the probe did not complete'
fi
if ! awk -v last="$sweep_frames" '
  $1 == "frame" && $3 == "displayed" { d[$2 + 0] = $4; seen[$2 + 0] = 1 }
  END {
    for (k = 0; k <= last; k++) {
      if (!(k in seen) || (d[k] != "yes" && d[k] != "no" && d[k] != "-")) { print "frame " k; exit 1 }
    }
    for (k = 1; k <= last; k++) printf "%s %s\n", k, d[k]
  }' "$tmp/rows" > "$tmp/parsed" 2> "$tmp/awkerr"; then
  unperformed "the probe did not report every frame ($(cat "$tmp/awkerr" 2> /dev/null))"
fi

# ---- the report: a header naming the page, the pin, evidence: none and the law, then one offset row per swept frame --------
{
  printf '# flicker-sweep: authored strobe-offset sweep; owner-local observation, evidence: none, never a gate or a claim\n'
  printf '# derivation: docs/video/flicker-sweep-derivation.md\n'
  printf '# pin: data/expected/flicker-sweep.ids\n'
  printf '# law: offset(f) = %s + (f - 1) * %s frame cycles, frames 1..%s, accept-phase bound %s cycles\n' \
    "$sweep_base" "$sweep_step" "$sweep_frames" "$accept_phase"
  while read -r k d; do
    printf 'offset %s frame %s displayed %s\n' "$((sweep_base + (k - 1) * sweep_step))" "$k" "$d"
  done < "$tmp/parsed"
} > "$tmp/report" || unperformed 'cannot compose the report'

# the write path calls the same judgement, then creates the leaf and re-resolves it so a symlink cannot redirect the write
prepare_output "$out" || die "the output $out $cw_reason"
cat -- "$tmp/report" > "$out" || { printf 'flicker-sweep: cannot write the report %s\n' "$out" >&2; exit 1; }

printf 'flicker-sweep: report %s rows=%s\n' "$out" "$sweep_frames"
exit 0
