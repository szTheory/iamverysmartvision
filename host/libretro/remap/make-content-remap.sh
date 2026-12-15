#!/bin/sh
# SPDX-License-Identifier: MIT
# The per-content remap generator for the ivs libretro core (plan 67-02, DECK-02, T-67-03).
# Project-authored. It writes a frontend remap named after the BASENAME of an owner content file into
# the frontend's remaps directory. It never opens, stats or reads the content path: only `basename`
# sees it, so a missing path, a FIFO or an owner image behave the same. The generic table is the
# byte-identical content of ivs-core.rmp. The per-title profiles are neutral selectors and
# are `declared-not-run` until an owner-confirmed pass, so asking for one refuses and writes nothing.
# Usage: sh make-content-remap.sh --content <path> [--profile <generic|profile-a|profile-b>]
#                                 [--retroarch-dir <dir>] [--dry-run] [--force] [--help]
# An existing target that differs from the generated table is refused unless --force is given, so a remap
# saved from the frontend's own screen is never replaced by accident. The write goes to a temporary file in
# the same directory and is renamed into place. A symlinked config, remaps or ivs component is refused.
# Exit: 0 wrote or would write; 2 a refusal or usage error.
LC_ALL=C; export LC_ALL
unset CDPATH
die() { printf 'make-content-remap: %s\n' "$1" >&2; exit 2; }
usage='usage: make-content-remap.sh --content <path> [--profile <generic|profile-a|profile-b>] [--retroarch-dir <dir>] [--dry-run] [--force] [--help]'

content=
profile=generic
ra_dir=
dry=0
force=0
while [ "$#" -gt 0 ]; do
  case $1 in
    --content) [ "$#" -ge 2 ] || die "$usage"; content=$2; shift 2 ;;
    --profile) [ "$#" -ge 2 ] || die "$usage"; profile=$2; shift 2 ;;
    --retroarch-dir) [ "$#" -ge 2 ] || die "$usage"; ra_dir=$2; shift 2 ;;
    --dry-run) dry=1; shift ;;
    --force) force=1; shift ;;
    --help) printf '%s\n' "$usage"; exit 0 ;;
    *) die "$usage" ;;
  esac
done

# The per-title selectors exist as a function of --profile so a later owner-confirmed pass changes a
# constant here, not the script. Until then both title profiles are declared-not-run.
case $profile in
  generic) ;;
  profile-a | profile-b) die "profile-declared-not-run: $profile (action-set-pending)" ;;
  *) die "profile: unknown $profile (expected generic, profile-a or profile-b)" ;;
esac
[ -n "$content" ] || die 'content-stem: --content is required'

# The content path is used ONLY through basename. It is never statted, opened or read.
base=$(basename -- "$content") || die 'content-stem: cannot derive a basename'
[ -n "$base" ] || die 'content-stem: empty basename'
stem=${base%.*}
[ -n "$stem" ] || die 'content-stem: empty stem'
[ "$stem" = "." ] && die 'content-stem: the stem is .'
[ "$stem" = ".." ] && die 'content-stem: the stem is ..'
case $stem in */*) die 'content-stem: the stem holds a slash' ;; esac
case $stem in *..*) die 'content-stem: the stem holds ..' ;; esac

if [ -z "$ra_dir" ]; then
  home=${HOME:-}
  [ -n "$home" ] || die 'HOME is unset or empty: refusing the default retroarch directory'
  [ "$home" = "/" ] && die 'HOME is /: refusing the default retroarch directory'
  ra_dir="$home/.var/app/org.libretro.RetroArch/config/retroarch"
fi
# The frontend reads a content remap from a directory named after the core.
outdir="$ra_dir/config/remaps/ivs"
target="$outdir/$stem.rmp"
[ -L "$outdir" ] && die "remap directory is a symlink: $outdir"
[ -L "$ra_dir/config" ] && die "config directory is a symlink: $ra_dir/config"
[ -L "$ra_dir/config/remaps" ] && die "remaps directory is a symlink: $ra_dir/config/remaps"

# A target that is a directory or a symlink is refused, and so is a target whose nearest existing
# parent resolves inside this script's own directory (the asset tree).
[ -d "$target" ] && die "target is a directory: $target"
[ -L "$target" ] && die "target is a symlink: $target"
case $0 in */*) sdir=${0%/*} ;; *) sdir=. ;; esac
sdir_p=$(cd -P -- "$sdir" 2> /dev/null && pwd -P) || die "cannot resolve the script directory: $sdir"
p=$outdir
while [ ! -d "$p" ] && [ "$p" != "/" ] && [ "$p" != "." ]; do p=$(dirname "$p"); done
pp=$(cd -P -- "$p" 2> /dev/null && pwd -P) || die "cannot resolve $outdir"
case $pp in
  "$sdir_p" | "$sdir_p"/*) die "target resolves inside the asset tree: $target" ;;
esac
# The generated remap belongs in the frontend's remaps directory, outside the checkout. A target that
# resolves inside the repository is refused as well, so a generated `.rmp` is never silently created in
# the source tree where it could be committed. Outside a git checkout this guard cannot apply.
if top=$(git -C "$sdir" rev-parse --show-toplevel 2> /dev/null) && [ -n "$top" ]; then
  top_p=$(cd -P -- "$top" 2> /dev/null && pwd -P) || top_p=
  if [ -n "$top_p" ]; then
    case $pp in
      "$top_p" | "$top_p"/*) die "target resolves inside the repository: $target" ;;
    esac
  fi
fi

tmpd=$(mktemp -d "${TMPDIR:-/tmp}/ivs-remap.XXXXXX") || die 'cannot create a scratch directory'
tmpf=
trap 'rm -rf "$tmpd"; [ -z "$tmpf" ] || rm -f "$tmpf"' EXIT
trap 'exit 2' HUP INT TERM
cat > "$tmpd/table" <<'TABLE'
# The generic (core-level) controller remap for the ivs libretro core (plan 67-02, DECK-02, T-67-04).
# Project-authored. The value range (2026-12-11, D-113) and the key form (2026-12-14, D-122) are
# interface facts read under the committed `retroarch-interface` rights row; nothing was copied.
#   key grammar:  input_player1_btn_<joypad-id> = "<physical-button-number>"
#   value range:  a decimal 0..15, the frontend's RetroPad digital button id
# Every target id below is a `mapped` joypad row of data/expected/libretro-input.ids, which
# tools/check/libretro-remaps.sh proves. DOWN is absent: the default scheme gives it no control. This
# file carries no stick entry, so the frontend's own stick handling applies to the disc.
#
# Owner: a core-level copy goes to config/remaps/ivs/ivs.rmp under the frontend's configuration
# directory, or use remap/make-content-remap.sh to write a per-content remap named after your own
# content file. This file carries no title name.
input_player1_btn_b = "0"
input_player1_btn_y = "1"
input_player1_btn_select = "2"
input_player1_btn_start = "3"
input_player1_btn_up = "4"
input_player1_btn_left = "6"
input_player1_btn_right = "7"
input_player1_btn_a = "8"
input_player1_btn_x = "9"
input_player1_btn_l = "10"
input_player1_btn_r = "11"
input_player1_btn_l2 = "12"
input_player1_btn_r2 = "13"
input_player1_btn_l3 = "14"
input_player1_btn_r3 = "15"
TABLE

targets=$(grep -c '^input_player1_btn_' "$tmpd/table" | tr -d ' ')
[ "$targets" -gt 0 ] || die 'the generic table holds no assignment'

# An existing different file is the user's: refuse it unless --force names the overwrite.
if [ -e "$target" ] && { [ ! -f "$target" ] || ! cmp -s "$tmpd/table" "$target"; } && [ "$force" -ne 1 ]; then
  die "target-exists-differs: $target (use --force to replace it)"
fi

if [ "$dry" -eq 1 ]; then
  printf 'output=%s\n' "$target"
  printf 'targets=%s\n' "$targets"
  exit 0
fi
mkdir -p "$outdir" || die "cannot create $outdir"
if [ -f "$target" ] && cmp -s "$tmpd/table" "$target"; then
  :
else
  tmpf=$(mktemp "$outdir/.ivs-remap.XXXXXX") || die "cannot write $target"
  cp "$tmpd/table" "$tmpf" || die "cannot write $target"
  chmod 644 "$tmpf" || die "cannot write $target"
  mv -f "$tmpf" "$target" || die "cannot write $target"
  tmpf=
fi
printf 'output=%s\n' "$target"
printf 'targets=%s\n' "$targets"
exit 0
