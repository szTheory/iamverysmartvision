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
#   sh tools/flicker-sweep.sh [--preset dev|release] [--out <path>]
#   The default output is `refs/flicker-sweep/report.txt`. `--out` must resolve under `refs/`; any other location is
#   refused before a byte is written.
# Exit: 0 the report was written; 1 the report could not be written; 2 a refusal (arguments, the pin, containment);
#   3 the run was not performed (a build or the probe failed, or the probe did not report every frame).
LC_ALL=C; export LC_ALL
unset CDPATH

die() { printf 'flicker-sweep: %s\n' "$1" >&2; exit 2; }
unperformed() { printf 'flicker-sweep: %s\n' "$1" >&2; exit 3; }

case $0 in */*) here=${0%/*} ;; *) here=. ;; esac
root=$(cd -P -- "$here/.." 2> /dev/null && pwd -P) || die 'cannot find the repository root'
pin_file=$root/data/expected/flicker-sweep.ids
usage='usage: flicker-sweep.sh [--preset dev|release] [--out <path>]'

preset=release
out=
while [ "$#" -gt 0 ]; do
  case $1 in
    --preset) [ "$#" -ge 2 ] || die "$usage"; preset=$2; shift 2 ;;
    --out) [ "$#" -ge 2 ] || die "$usage"; out=$2; shift 2 ;;
    -*) die "$usage" ;;
    *) die "$usage" ;;
  esac
done
case $preset in dev | release) ;; *) die "$usage" ;; esac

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
[ ! -L "$out" ] || die "the output $out is a symlink"
case $out in */*) out_dir=${out%/*} ;; *) out_dir=. ;; esac
[ -n "$out_dir" ] || out_dir=/
out_anc=$out_dir
while [ ! -e "$out_anc" ]; do
  case $out_anc in
    */*) out_anc=${out_anc%/*} ;;
    *) out_anc=. ;;
  esac
  [ -n "$out_anc" ] || out_anc=/
done
out_phys=$(cd -P -- "$out_anc" 2> /dev/null && pwd -P) || die "the output $out is outside refs/"
case $out_phys/ in "$root/refs/"*) ;; *) die "the output $out is outside refs/" ;; esac
out_phys=$out_phys/${out##*/}
for in_p in "$in_ex" "$in_cart"; do
  case $in_p in */*) in_dir=${in_p%/*} ;; *) in_dir=. ;; esac
  in_phys=$(cd -P -- "$in_dir" 2> /dev/null && pwd -P) || continue
  in_phys=$in_phys/${in_p##*/}
  if [ "$out_phys" = "$in_phys" ] || { [ -e "$out" ] && [ -e "$in_p" ] && [ "$out" -ef "$in_p" ]; }; then
    die "the output $out is an input $in_p"
  fi
done

report_rows=$sweep_frames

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

# create the leaf only after the ancestor check passed, then re-resolve it so a symlink at the leaf cannot redirect the write
[ -d "$out_dir" ] || mkdir -p -- "$out_dir" || { printf 'flicker-sweep: cannot create the output directory %s\n' "$out_dir" >&2; exit 1; }
out_leaf=$(cd -P -- "$out_dir" 2> /dev/null && pwd -P) || die "the output $out is outside refs/"
case $out_leaf/ in "$root/refs/"*) ;; *) die "the output $out is outside refs/" ;; esac
cat -- "$tmp/report" > "$out" || { printf 'flicker-sweep: cannot write the report %s\n' "$out" >&2; exit 1; }

printf 'flicker-sweep: report %s rows=%s\n' "$out" "$report_rows"
exit 0
