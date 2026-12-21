#!/bin/sh
# SPDX-License-Identifier: MIT
# The per-content remap generator for the ivs libretro core (plan 67-02, DECK-02, T-67-03).
# Project-authored. It writes a frontend remap named after the BASENAME of an owner content file into
# the frontend's remaps directory. It never opens, stats or reads the content path: only `basename`
# sees it, so a missing path, a FIFO or an owner image behave the same. The generic table is the
# byte-identical content of ivs-core.rmp. `--profile generic` writes that `.rmp` alone; `--profile
# profile-a` writes the pair — the `.rmp` first, then a 106-byte per-content `.opt` (the four option
# values that make the action set a real option set) — in that order. `--profile profile-b` stays
# `declared-not-run` and refuses. The `.opt` is never force-overwritten: a differing file is
# `opt-exists-differs`, an unreadable one `opt-unreadable`, a symlinked `config/ivs` directory
# `opt-symlink`; the Phase 100 ladder classifies the `.opt`'s own unsafe shapes first.
# Usage: sh make-content-remap.sh --content <path> [--profile <generic|profile-a|profile-b>]
#                                 [--retroarch-dir <dir>] [--dry-run] [--force] [--migrate] [--help]
# The write goes to a temporary file in the same directory and is renamed into place. A symlinked config,
# remaps or ivs component is refused.
#
# THE LEGACY SHIM (plan 100-03, QGT-03, T-100-05..08). A v0.7.x old-form per-content remap written by the
# earlier generator at <ra>/remaps/<stem>.rmp (or a file at the new path, or a legacy .opt) is classified by
# WHOLE-FILE BYTES, never by filename: a file byte-identical to the embedded 1373-byte table is reported (or
# migrated with --migrate). At the new target a file byte-identical to the table this generator writes is
# the idempotent no-op; any other file is `legacy-unrecognized` on stdout at exit 0 and left untouched. At
# the old path a differing file is `legacy-unrecognized` and left alone while the ordinary generation still
# writes the new target. The ladder executes BEFORE --force and supersedes it at the new target: an
# unrecognized file there is never overwritten, even under --force, and only --migrate acts on a detected
# legacy candidate. An .opt byte-identical to the embedded legacy table is `legacy-option-override` and is
# never rewritten; any other .opt is the player's own current-format option file (the companion of the
# `option+remap` mechanism) and does not block the companion .rmp write. Two legacy .rmp
# candidates are `legacy-multiple`. --migrate backs up with an exclusive create, `cmp`s the backup BEFORE
# any `rm`, and deletes only then. Stat before open refuses a symlink, directory, FIFO or unreadable file
# by name.
# Exit: 0 wrote or would write; 2 a refusal or usage error.
LC_ALL=C; export LC_ALL
unset CDPATH
die() { printf 'make-content-remap: %s\n' "$1" >&2; exit 2; }

# BEGIN LEGACY-RMP
# The exact v0.7.5 old-form core-level table (1373 bytes, SHA-256
# cc3a9d95c6d1fac17b33d5a5f4ea193f2911f3340d25fc2ecbd51651bce8def7). It is embedded so a legacy
# candidate is classified by whole-file bytes, never by filename or key shape; the test extracts this
# body and requires the pinned digest in both shipped scripts.
legacy_rmp_write() {
  cat <<'IVS_LEGACY_END'
# The generic (core-level) controller remap for the ivs libretro core (plan 67-02, DECK-02, T-67-04).
# Project-authored. The key suffix and the value range were pinned from ONE bounded read under the
# committed `retroarch-interface` rights row (D-113) on 2026-12-11; nothing was copied from it.
#   key grammar:  input_player1_<joypad-id>_btn = "<physical-button-number>"
#   value range:  a decimal 0..15, the frontend's RetroPad digital button id
# Every target id below is a `mapped` joypad row of data/expected/libretro-input.ids, which
# tools/check/libretro-remaps.sh proves. DOWN is absent because no control of this core uses it. The
# analog disc is read from the left axis pair and is not expressible in a .rmp file, so no assignment
# names it.
#
# Owner: copy this file to <core>.rmp for a core-level remap, or use remap/make-content-remap.sh to
# write a per-content remap named after your own content file. This file carries no title name.
input_player1_b_btn = "0"
input_player1_y_btn = "1"
input_player1_select_btn = "2"
input_player1_start_btn = "3"
input_player1_up_btn = "4"
input_player1_left_btn = "6"
input_player1_right_btn = "7"
input_player1_a_btn = "8"
input_player1_x_btn = "9"
input_player1_l_btn = "10"
input_player1_r_btn = "11"
input_player1_l2_btn = "12"
input_player1_r2_btn = "13"
input_player1_l3_btn = "14"
input_player1_r3_btn = "15"
IVS_LEGACY_END
}
# END LEGACY-RMP

# The legacy candidate is held to HOME containment (when HOME is usable) and to the script's own
# directory (the asset tree), with its own names.
legacy_contain() {
  _lp=$1
  _lh=${HOME:-}
  _lh=${_lh%/}
  if [ -n "$_lh" ] && [ "$_lh" != "/" ]; then
    case $_lp in "$_lh"/*) ;; *) die "legacy-outside-home: $_lp" ;; esac
    _lt=$_lp
    while [ "$_lt" != "$_lh" ] && [ "$_lt" != "/" ] && [ "$_lt" != "." ]; do
      [ ! -L "$_lt" ] || die "legacy-symlink: $_lt"
      _lt=$(dirname "$_lt")
    done
    _ld=$(dirname "$_lp")
    while [ ! -d "$_ld" ] && [ "$_ld" != "/" ] && [ "$_ld" != "." ]; do _ld=$(dirname "$_ld"); done
    _ldp=$(cd -P -- "$_ld" 2> /dev/null && pwd -P) || die "legacy-outside-home: $_lp"
    _lhp=$(cd -P -- "$_lh" 2> /dev/null && pwd -P) || die "legacy-outside-home: $_lp"
    case $_ldp in "$_lhp"|"$_lhp"/*) ;; *) die "legacy-outside-home: $_lp" ;; esac
  fi
  _ld2=$(dirname "$_lp")
  while [ ! -d "$_ld2" ] && [ "$_ld2" != "/" ] && [ "$_ld2" != "." ]; do _ld2=$(dirname "$_ld2"); done
  _ldp2=$(cd -P -- "$_ld2" 2> /dev/null && pwd -P) || _ldp2=
  if [ -n "$_ldp2" ]; then
    case $_ldp2 in "$sdir_p"|"$sdir_p"/*) die "legacy-in-asset-tree: $_lp" ;; esac
  fi
}

# Migrate one byte-identical legacy candidate. The backup is an exclusive create, so an existing
# backup is refused rather than clobbered; the backup is compared with the candidate BEFORE any rm.
legacy_migrate() {
  _mp=$1
  _mb="$_mp.legacy-backup"
  # The repository guard applies here as well as in the main flow, because the ladder executes first: a
  # --migrate on a candidate inside a git checkout must refuse BEFORE the backup or the delete, never
  # after them. The candidate's nearest existing parent is resolved the same way the main flow does.
  _mtop=$(git -C "$sdir" rev-parse --show-toplevel 2> /dev/null) || _mtop=
  if [ -n "$_mtop" ]; then
    _mtop_p=$(cd -P -- "$_mtop" 2> /dev/null && pwd -P) || _mtop_p=
    _mpd=$(dirname "$_mp")
    while [ ! -d "$_mpd" ] && [ "$_mpd" != "/" ] && [ "$_mpd" != "." ]; do _mpd=$(dirname "$_mpd"); done
    _mpd_p=$(cd -P -- "$_mpd" 2> /dev/null && pwd -P) || _mpd_p=
    if [ -n "$_mtop_p" ] && [ -n "$_mpd_p" ]; then
      case $_mpd_p in
        "$_mtop_p" | "$_mtop_p"/*) die "target resolves inside the repository: $_mp" ;;
      esac
    fi
  fi
  ( set -C; cat -- "$_mp" > "$_mb" ) 2> /dev/null || die "legacy-backup-exists: $_mb"
  cmp -s "$_mb" "$_mp" || die "legacy-backup-failed: $_mb"
  rm -f "$_mp" || die "legacy-delete-failed: $_mp"
  printf 'shim=migrated backup=%s path=%s\n' "$_mb" "$_mp"
}

# Stat before open, then whole-file bytes. 0 = legacy candidate; 1 = unrecognized (printed, left alone);
# 2 = absent; an unsafe candidate or a cmp read error dies by name.
legacy_check_one() {
  _p=$1
  [ -L "$_p" ] && die "legacy-symlink: $_p"
  [ -e "$_p" ] || return 2
  [ -d "$_p" ] && die "legacy-is-directory: $_p"
  [ -f "$_p" ] || die "legacy-not-regular: $_p"
  legacy_contain "$_p"
  cmp -s "$_p" "$tmpd/legacy"; _lrc=$?
  case $_lrc in
    0) return 0 ;;
    1) printf 'shim=refused reason=legacy-unrecognized path=%s\n' "$_p"; return 1 ;;
    *) die "legacy-unreadable: $_p" ;;
  esac
}

# The new target, classified by whole-file bytes. 0 = legacy candidate (byte-identical to the embedded
# legacy table); 1 = the table this generator writes, already in place (the idempotent no-op); 2 = absent;
# 3 = an unrecognized file (printed on stdout and left untouched at exit 0, never overwritten, even under
# --force). An unsafe candidate or a cmp read error dies by name.
legacy_check_new() {
  _np=$1
  [ -L "$_np" ] && die "legacy-symlink: $_np"
  [ -e "$_np" ] || return 2
  [ -d "$_np" ] && die "legacy-is-directory: $_np"
  [ -f "$_np" ] || die "legacy-not-regular: $_np"
  legacy_contain "$_np"
  cmp -s "$_np" "$tmpd/legacy"; _nrc=$?
  case $_nrc in
    0) return 0 ;;
    1)
      cmp -s "$_np" "$tmpd/table"; _ngc=$?
      case $_ngc in
        0) return 1 ;;
        1) printf 'shim=refused reason=legacy-unrecognized path=%s\n' "$_np"; return 3 ;;
        *) die "legacy-unreadable: $_np" ;;
      esac
      ;;
    *) die "legacy-unreadable: $_np" ;;
  esac
}

# The .opt candidate is a legacy artifact ONLY when it is byte-identical to the embedded legacy table; any
# other .opt is the player's own current-format option file (the companion of the `option+remap` mechanism)
# and must not block the companion .rmp write. Stat before open, then whole-file bytes.
legacy_check_opt() {
  _op=$1
  [ -L "$_op" ] && die "legacy-symlink: $_op"
  [ -e "$_op" ] || return 0
  [ -d "$_op" ] && die "legacy-is-directory: $_op"
  [ -f "$_op" ] || die "legacy-not-regular: $_op"
  legacy_contain "$_op"
  cmp -s "$_op" "$tmpd/legacy"; _orc=$?
  case $_orc in
    0) die "legacy-option-override: $_op" ;;
    1) return 0 ;;
    *) die "legacy-unreadable: $_op" ;;
  esac
}

# The fixed candidates (never a directory enumeration): the new target, the old generator's path, and
# the .opt override. The .opt is a legacy candidate only by bytes and does not count toward multiple; two
# legacy .rmp candidates are legacy-multiple.
legacy_ladder() {
  _new=$target
  _old="$ra_dir/remaps/$stem.rmp"
  _opt="$ra_dir/config/ivs/$stem.opt"
  _lc_count=0
  _lc_path=
  _lc_new=0
  legacy_check_new "$_new"; _lcr=$?
  case $_lcr in
    0) _lc_count=$((_lc_count + 1)); _lc_path=$_new; _lc_new=1 ;;
    3) legacy_skip_write=1 ;;
  esac
  legacy_check_one "$_old"; _lcr=$?
  if [ "$_lcr" -eq 0 ]; then _lc_count=$((_lc_count + 1)); _lc_path=$_old; fi
  legacy_check_opt "$_opt"
  if [ "$_lc_count" -gt 1 ]; then die "legacy-multiple: $_new $_old"; fi
  if [ "$_lc_count" -eq 0 ]; then return 0; fi
  if [ "$migrate" -eq 1 ]; then
    if [ "$dry" -eq 1 ]; then
      printf 'would migrate path=%s\n' "$_lc_path"
      # A dry run writes nothing, so a candidate at the new target path must still suppress the
      # ordinary write: otherwise the target-exists-differs guard would die instead of previewing.
      if [ "$_lc_new" -eq 1 ]; then legacy_skip_write=1; fi
      return 0
    fi
    legacy_migrate "$_lc_path"
    return 0
  fi
  printf 'shim=refused reason=legacy-identical path=%s\n' "$_lc_path"
  if [ "$_lc_new" -eq 1 ]; then legacy_skip_write=1; fi
  return 0
}
usage='usage: make-content-remap.sh --content <path> [--profile <generic|profile-a|profile-b>] [--retroarch-dir <dir>] [--dry-run] [--force] [--migrate] [--help]'

content=
profile=generic
ra_dir=
dry=0
force=0
migrate=0
while [ "$#" -gt 0 ]; do
  case $1 in
    --content) [ "$#" -ge 2 ] || die "$usage"; content=$2; shift 2 ;;
    --profile) [ "$#" -ge 2 ] || die "$usage"; profile=$2; shift 2 ;;
    --retroarch-dir) [ "$#" -ge 2 ] || die "$usage"; ra_dir=$2; shift 2 ;;
    --dry-run) dry=1; shift ;;
    --force) force=1; shift ;;
    --migrate) migrate=1; shift ;;
    --help) printf '%s\n' "$usage"; exit 0 ;;
    *) die "$usage" ;;
  esac
done

# The per-title selectors exist as a function of --profile. `profile-a` is active: it writes the pair
# (the `.rmp` and the 106-byte `.opt`). `profile-b` stays `declared-not-run` until its action set is
# confirmed; asking for it refuses and writes nothing.
write_opt=0
case $profile in
  generic) ;;
  profile-a) write_opt=1 ;;
  profile-b) die "profile-declared-not-run: profile-b (action-set-pending)" ;;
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
optdir="$ra_dir/config/ivs"
opttarget="$optdir/$stem.opt"
[ -L "$outdir" ] && die "remap directory is a symlink: $outdir"
[ -L "$ra_dir/config" ] && die "config directory is a symlink: $ra_dir/config"
[ -L "$ra_dir/config/remaps" ] && die "remaps directory is a symlink: $ra_dir/config/remaps"
[ "$write_opt" -eq 1 ] && [ -L "$ra_dir/config/ivs" ] && die "opt-symlink: $ra_dir/config/ivs"

# A target that is a directory or a symlink is refused, and so is a target whose nearest existing
# parent resolves inside this script's own directory (the asset tree).
[ -d "$target" ] && die "target is a directory: $target"
[ -L "$target" ] && die "target is a symlink: $target"
case $0 in */*) sdir=${0%/*} ;; *) sdir=. ;; esac
sdir_p=$(cd -P -- "$sdir" 2> /dev/null && pwd -P) || die "cannot resolve the script directory: $sdir"

tmpd=$(mktemp -d "${TMPDIR:-/tmp}/ivs-remap.XXXXXX") || die 'cannot create a scratch directory'
tmpf=
trap 'rm -rf "$tmpd"; [ -z "$tmpf" ] || rm -f "$tmpf"' EXIT
trap 'exit 2' HUP INT TERM
legacy_rmp_write > "$tmpd/legacy" || die 'cannot stage the legacy table'

# The generated table is built BEFORE the ladder so the ladder can recognise its own output as the
# idempotent no-op rather than reporting it legacy-unrecognized.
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

# The per-content option file is four newline-terminated `key = "value"` lines in the options pin's
# order, no header and always all four keys: the frontend loads a `.opt` INSTEAD of the base config,
# so a partial file would reset the unlisted options to the core defaults. 106 bytes, self-checked.
if [ "$write_opt" -eq 1 ]; then
  cat > "$tmpd/opt" <<'OPT'
ivs_start_button = "enter"
ivs_disc_mode = "16-way"
ivs_disc_deadzone = "8192"
ivs_dpad_first = "enabled"
OPT
  opt_bytes=$(wc -c < "$tmpd/opt" | tr -d ' ')
  [ "$opt_bytes" -eq 106 ] || die 'the option file is not 106 bytes'
fi

targets=$(grep -c '^input_player1_btn_' "$tmpd/table" | tr -d ' ')
[ "$targets" -gt 0 ] || die 'the generic table holds no assignment'

# The legacy ladder executes BEFORE the --force arm and supersedes it at the new target: --force no longer
# replaces a file the ladder classifies, so an unrecognized new-target file is left untouched at exit 0 even
# under --force. Only --migrate acts on a detected legacy candidate.
legacy_skip_write=0
legacy_ladder
if [ "$legacy_skip_write" -eq 1 ]; then exit 0; fi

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

# The ladder normally classifies the new target first, so this is a defensive guard against a file that
# appears between the ladder and the write. An existing different file is the user's: refuse it unless
# --force names the overwrite.
if [ -e "$target" ] && { [ ! -f "$target" ] || ! cmp -s "$tmpd/table" "$target"; } && [ "$force" -ne 1 ]; then
  die "target-exists-differs: $target (use --force to replace it)"
fi

# The `.opt` classification executes AFTER the legacy ladder (which already owns the file's unsafe shapes:
# a symlinked file is legacy-symlink, a directory legacy-is-directory, a FIFO legacy-not-regular, an
# unreadable file legacy-unreadable, and legacy bytes legacy-option-override) and BEFORE the dry-run
# exit, so a differing target refuses before anything is printed as a preview. This arm owns only the
# shapes the ladder does not: a symlinked config/ivs directory (opt-symlink, above), a differing
# current-format file (opt-exists-differs), a cmp read error (opt-unreadable) and a failed write
# (opt-write-failed). --force is never consulted for the .opt, so it has no escape.
opt_status=write
if [ "$write_opt" -eq 1 ] && [ -e "$opttarget" ]; then
  cmp -s "$tmpd/opt" "$opttarget"; _orc=$?
  case $_orc in
    0) opt_status=noop ;;
    1) die "opt-exists-differs: $opttarget" ;;
    *) die "opt-unreadable: $opttarget" ;;
  esac
fi

if [ "$dry" -eq 1 ]; then
  printf 'output=%s\n' "$target"
  printf 'targets=%s\n' "$targets"
  if [ "$write_opt" -eq 1 ]; then
    printf 'opt=%s\n' "$opttarget"
    printf 'opt-bytes=106\n'
  fi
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
# The pair cannot be written atomically. The `.rmp` is written first and the `.opt` after it, so a
# failure between them leaves a complete `.rmp` and no `.opt` — the safe half. Never the reverse: an
# `.opt` without its `.rmp` would enable D-pad-first on the frontend's default bindings.
if [ "$write_opt" -eq 1 ] && [ "$opt_status" = write ]; then
  mkdir -p "$optdir" || die "opt-write-failed: $optdir"
  tmpf=$(mktemp "$optdir/.ivs-opt.XXXXXX") || die "opt-write-failed: $opttarget"
  cp "$tmpd/opt" "$tmpf" || die "opt-write-failed: $opttarget"
  chmod 644 "$tmpf" || die "opt-write-failed: $opttarget"
  mv -f "$tmpf" "$opttarget" || die "opt-write-failed: $opttarget"
  tmpf=
fi
printf 'output=%s\n' "$target"
printf 'targets=%s\n' "$targets"
if [ "$write_opt" -eq 1 ]; then
  printf 'opt=%s\n' "$opttarget"
  printf 'opt-bytes=106\n'
fi
exit 0
