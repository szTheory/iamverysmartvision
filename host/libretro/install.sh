#!/bin/sh
# SPDX-License-Identifier: MIT
# The project-authored player installer for the ivs libretro asset (plan 64-02, ESDE-02, T-64-03,
# T-64-04, T-64-05). It writes only under $HOME and reads only $HOME plus its own flags; it never
# reads XDG_CONFIG_HOME or another user's config, so a temporary HOME makes it deterministic.
# Usage: sh install.sh [--from <dir>] [--retroarch-dir <dir>] [--esde-dir <dir>]
#                      [--dry-run] [--uninstall] [--help]
#   --from <dir>          the unpacked asset (default: this script's own directory)
#   --retroarch-dir <dir> the RetroArch config root (default: the Flatpak config root under HOME)
#   --esde-dir <dir>      the ES-DE custom-systems directory (default: HOME/ES-DE/custom_systems)
#   --dry-run             print what would be written, updated or removed; change nothing
#   --uninstall           remove the files this script owns and strip its system block
#   --help                print this usage and exit 0
#
# WHAT IT COPIES: whatever the asset carries of the fragment (es_systems.xml, always required),
# the module (the ivs_retro_libretro.* member other than the .info) and the .info member. An absent
# optional member is skipped by name; no placeholder member is ever created. The asset now carries the
# two remap members (remap/intellivision-core.rmp and remap/make-content-remap.sh); this installer copies
# neither, because a remap is placed by the owner for a named content file or a named core.
#
# THE MERGE IS BLOCK LEVEL, NEVER A WHOLE-FILE REPLACE. The installed frontend file may hold a
# user's other custom systems, so only the system block whose name matches the asset fragment's
# name is replaced; every other byte is copied through untouched. A file that is not a simple
# wrapper of balanced system blocks fails closed with manual steps and is never rewritten.
#
# REFUSALS: HOME unset or empty; HOME=/; a target outside HOME; a target or parent that is a
# symlink, or whose physical parent resolves outside HOME. No privilege elevation, no network
# client and no dynamic evaluation is used or needed.
#
# IDEMPOTENCE: a second invocation leaves each file byte-identical and writes nothing when the
# wanted bytes already exist. The last line is files=<n>, counted from the installed tree, so an
# invocation that wrote nothing reports 0 and cannot look like a success.
LC_ALL=C; export LC_ALL
unset CDPATH
die() { printf 'install: %s\n' "$1" >&2; exit 2; }
usage='usage: install.sh [--from <dir>] [--retroarch-dir <dir>] [--esde-dir <dir>] [--dry-run] [--uninstall] [--help]'

home_in=${HOME:-}
from=
ra_dir=
esde_dir=
dry=0
uninstall=0
while [ "$#" -gt 0 ]; do
  case $1 in
    --from) [ "$#" -ge 2 ] || die "$usage"; from=$2; shift 2 ;;
    --retroarch-dir) [ "$#" -ge 2 ] || die "$usage"; ra_dir=$2; shift 2 ;;
    --esde-dir) [ "$#" -ge 2 ] || die "$usage"; esde_dir=$2; shift 2 ;;
    --dry-run) dry=1; shift ;;
    --uninstall) uninstall=1; shift ;;
    --help) printf '%s\n' "$usage"; exit 0 ;;
    *) die "$usage" ;;
  esac
done

[ -n "$home_in" ] || die 'HOME is unset or empty: refusing to install without a home directory'
# Normalize a trailing slash once, before any containment test or default target is built. A
# trailing-slash HOME is a legal environment value; used raw, it broke the `"$home_in"/*`
# prefix test and walked the containment loop one level above HOME. `/` (and `//`) still refuse.
home_in=${home_in%/}
[ -n "$home_in" ] || home_in=/
[ "$home_in" = "/" ] && die 'HOME is /: refusing to install into the root directory'
home_p=$(cd -P -- "$home_in" 2> /dev/null && pwd -P) || die "cannot resolve HOME: $home_in"
[ -d "$home_p" ] || die "HOME is not a directory: $home_p"

if [ -z "$from" ]; then
  case $0 in */*) from=${0%/*} ;; *) from=. ;; esac
fi
src_frag="$from/es_systems.xml"
[ -f "$src_frag" ] || die "no es_systems.xml in $from: the fragment is required"
want=$(sed -n 's/.*<name>\([^<]*\)<\/name>.*/\1/p' "$src_frag" | sed -n '1p')
[ -n "$want" ] || die "no system name in $src_frag"

[ -n "$ra_dir" ] || ra_dir="$home_in/.var/app/org.libretro.RetroArch/config/retroarch"
[ -n "$esde_dir" ] || esde_dir="$home_in/ES-DE/custom_systems"

# Containment. The target must be spelled under HOME; every existing component up to HOME must not
# be a symlink; and the nearest existing parent must resolve physically to HOME or below it.
contain() {
  _p=$1
  case $_p in "$home_in"/*) ;; *) die "refusing a target outside HOME: $_p" ;; esac
  _t=$_p
  while [ "$_t" != "$home_in" ] && [ "$_t" != "/" ] && [ "$_t" != "." ]; do
    [ ! -L "$_t" ] || die "the path $_t is a symlink: refusing to write through it"
    _t=$(dirname "$_t")
  done
  _d=$(dirname "$_p")
  _d0=$_d
  while [ ! -d "$_d" ] && [ "$_d" != "/" ] && [ "$_d" != "." ]; do _d=$(dirname "$_d"); done
  _dp=$(cd -P -- "$_d" 2> /dev/null && pwd -P) || die "cannot resolve $_d0"
  case $_dp in "$home_p"|"$home_p"/*) ;; *) die "refusing a target whose parent resolves outside HOME: $_p" ;; esac
}

mod_src=
for _f in "$from"/ivs_retro_libretro.*; do
  [ -e "$_f" ] || continue
  case $_f in *.info) continue ;; esac
  mod_src=$_f
  break
done
info_src="$from/ivs_retro_libretro.info"
[ -f "$info_src" ] || info_src=

mod_dst=
[ -z "$mod_src" ] || mod_dst="$ra_dir/cores/$(basename "$mod_src")"
info_dst=
[ -z "$info_src" ] || info_dst="$ra_dir/info/$(basename "$info_src")"
frag_dst="$esde_dir/es_systems.xml"

contain "$frag_dst"
[ -z "$mod_dst" ] || contain "$mod_dst"
[ -z "$info_dst" ] || contain "$info_dst"

tmp=$(mktemp -d "${TMPDIR:-/tmp}/ivs-install.XXXXXX") || die 'cannot create a scratch directory'
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM

write_if_changed() {
  _src=$1
  _dst=$2
  if [ -f "$_dst" ] && cmp -s "$_src" "$_dst"; then
    return 0
  fi
  if [ "$dry" -eq 1 ]; then
    if [ -e "$_dst" ]; then printf 'would update %s\n' "$_dst"; else printf 'would write %s\n' "$_dst"; fi
    return 0
  fi
  _pd=$(dirname "$_dst")
  [ -d "$_pd" ] || mkdir -p "$_pd" || die "cannot create $_pd"
  [ ! -d "$_dst" ] || die "a directory is in the way: $_dst"
  cp "$_src" "$_dst" || die "cannot write $_dst"
}

remove_file() {
  _f=$1
  [ -e "$_f" ] || [ -L "$_f" ] || return 0
  if [ "$dry" -eq 1 ]; then
    printf 'would remove %s\n' "$_f"
    return 0
  fi
  rm -f "$_f" || die "cannot remove $_f"
}

# The asset's one system block, byte for byte, extracted for the merge.
awk '/<system[ \t>]/ { f = 1 } f { print } f && /<\/system>/ { exit }' "$src_frag" > "$tmp/block"
[ -s "$tmp/block" ] || die "no <system> block in $src_frag"

if [ "$uninstall" -eq 1 ]; then
  # Validate and strip the fragment FIRST. A malformed frontend file dies here, before the module
  # and .info are removed, so a refused uninstall never leaves a launch entry pointing at a core
  # that is already gone.
  if [ -e "$frag_dst" ]; then
    awk -v want="$want" -v errf="$tmp/strip.err" '
      {
        line = $0
        if (!inb) {
          if (line ~ /^[ \t]*<system[ \t>]/) { inb = 1; bn = 0; name = ""; has = 0 }
          if (inb) { bn++; BUF[bn] = line; next }
          print line; next
        }
        bn++; BUF[bn] = line
        if (match(line, /<name>[^<]*<\/name>/)) {
          name = substr(line, RSTART + 6, RLENGTH - 13)
          has = 1
        }
        if (line ~ /<\/system>/) {
          inb = 0
          if (!has) { print "a system block has no name" >> errf; close(errf); exit 3 }
          if (name != want) for (i = 1; i <= bn; i++) print BUF[i]
        }
      }
      END { if (inb) { print "a system block did not close" >> errf; close(errf); exit 3 } }' \
      "$frag_dst" > "$tmp/stripped.xml" || die "the existing $frag_dst is not a simple wrapper; strip the $want block by hand"
    [ -s "$tmp/strip.err" ] && die "the existing $frag_dst is not a simple wrapper; strip the $want block by hand"
    if grep -q -E '<system[[:space:]>]' "$tmp/stripped.xml"; then
      write_if_changed "$tmp/stripped.xml" "$frag_dst"
    else
      remove_file "$frag_dst"
    fi
  fi
  if [ -n "$mod_dst" ] && [ -f "$mod_dst" ] && cmp -s "$mod_src" "$mod_dst"; then
    remove_file "$mod_dst"
  elif [ -n "$mod_dst" ] && [ -e "$mod_dst" ]; then
    printf 'kept %s (bytes differ from the asset)\n' "$mod_dst"
  fi
  if [ -n "$info_dst" ] && [ -f "$info_dst" ] && cmp -s "$info_src" "$info_dst"; then
    remove_file "$info_dst"
  elif [ -n "$info_dst" ] && [ -e "$info_dst" ]; then
    printf 'kept %s (bytes differ from the asset)\n' "$info_dst"
  fi
  if [ "$dry" -eq 0 ]; then
    rmdir "$ra_dir/cores" 2> /dev/null || :
    rmdir "$ra_dir/info" 2> /dev/null || :
    rmdir "$esde_dir" 2> /dev/null || :
  fi
else
  if [ -n "$mod_dst" ]; then
    write_if_changed "$mod_src" "$mod_dst"
  fi
  if [ -n "$info_dst" ]; then
    write_if_changed "$info_src" "$info_dst"
  fi
  if [ ! -e "$frag_dst" ]; then
    write_if_changed "$src_frag" "$frag_dst"
  else
    awk -v want="$want" -v blk="$tmp/block" -v errf="$tmp/merge.err" '
      BEGIN {
        while ((getline l < blk) > 0) { nb++; B[nb] = l }
        close(blk)
      }
      function fail(msg) { print msg >> errf; close(errf); exit 3 }
      {
        line = $0
        if (!inb) {
          if (line ~ /^[ \t]*<system[ \t>]/) { inb = 1; bn = 0; name = ""; has = 0; ns++ }
          l = line
          while (match(l, /<[^>]*>/)) {
            tag = substr(l, RSTART + 1, RLENGTH - 2)
            gsub(/[ \t].*/, "", tag)
            if (tag == "/system") nsclose++
            else if (tag == "systemList") ol++
            else if (tag == "/systemList") cl++
            l = substr(l, RSTART + RLENGTH)
          }
          if (inb) { bn++; BUF[bn] = line; next }
          if (line ~ /^[ \t]*<\/systemList/ && done == 0) {
            for (i = 1; i <= nb; i++) print B[i]
            done = 1
          }
          print line
          next
        }
        bn++; BUF[bn] = line
        if (match(line, /<name>[^<]*<\/name>/)) {
          name = substr(line, RSTART + 6, RLENGTH - 13)
          has = 1
        }
        if (line ~ /<\/system>/) {
          inb = 0; nsclose++
          if (!has) fail("a system block has no name")
          if (name == want) {
            if (done) fail("two system blocks name " want)
            done = 1
            for (i = 1; i <= nb; i++) print B[i]
          } else {
            for (i = 1; i <= bn; i++) print BUF[i]
          }
        }
      }
      END {
        if (inb) fail("a system block did not close")
        if (ns != nsclose) fail("unbalanced system tags")
        if (ol != cl) fail("unbalanced systemList tags")
        if (ol > 1 || cl > 1) fail("more than one systemList wrapper")
        if (ol == 0) fail("no systemList wrapper")
        if (done == 0) fail("no matching system block and no insertion point")
      }' "$frag_dst" > "$tmp/merged.xml" || die "the existing $frag_dst is not a simple wrapper; merge the $want block by hand"
    [ -s "$tmp/merge.err" ] && die "the existing $frag_dst is not a simple wrapper; merge the $want block by hand"
    write_if_changed "$tmp/merged.xml" "$frag_dst"
  fi
fi

files=$(find "$ra_dir/cores" "$ra_dir/info" "$esde_dir" -type f 2> /dev/null | sort | wc -l | tr -d ' ')
printf 'files=%s\n' "$files"
exit 0
