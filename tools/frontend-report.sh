#!/bin/sh
# SPDX-License-Identifier: MIT
# The one writer of a lane result packet (plan 76-02, LANE-02, T-76-08). Not a gate step.
# Usage: sh tools/frontend-report.sh <packet-path> < observation-lines
#   <packet-path>  the file to create: its directory must exist and be OUTSIDE the work tree, and the path must not exist
#                  (not even as a symlink). The lines on stdin are `key value` lines of the pin
#                  data/expected/frontend-capture-packet.ids.
# The lines are copied to a private temporary file in the destination directory, judged by tools/check/frontend-packet.sh
# against the two committed pins, and only a passing file is linked into place; a refused file is removed and the
# checker's finding lines go to stderr. The path is never printed. Nothing is kept in the work tree.
# Exit: 0 written, 1 the checker refused the lines, 2 a usage error or an unsafe destination.
LC_ALL=C; export LC_ALL
unset CDPATH
case $0 in */*) HERE=${0%/*} ;; *) HERE=. ;; esac
ROOT=$(cd -P -- "$HERE/.." 2> /dev/null && pwd -P) || { printf 'frontend-report: cannot find the repository root\n' >&2; exit 2; }
if [ "$#" -ne 1 ] || [ -z "$1" ]; then
  printf 'usage: sh frontend-report.sh <packet-path>\n' >&2
  exit 2
fi
dest=$1
case $dest in */*) dir=${dest%/*}; base=${dest##*/} ;; *) dir=.; base=$dest ;; esac
[ -n "$dir" ] || dir=/
if [ -z "$base" ] || [ "$base" = . ] || [ "$base" = .. ]; then
  printf 'frontend-report: the path does not name a file\n' >&2
  exit 2
fi
if [ ! -d "$dir" ]; then
  printf 'frontend-report: the destination directory does not exist\n' >&2
  exit 2
fi
pdir=$(cd -P -- "$dir" 2> /dev/null && pwd -P) || { printf 'frontend-report: the destination directory cannot be resolved\n' >&2; exit 2; }
case $pdir/ in
  "$ROOT/"*)
    printf 'frontend-report: the destination is inside the work tree\n' >&2
    exit 2
    ;;
esac
if [ -e "$pdir/$base" ] || [ -h "$pdir/$base" ]; then
  printf 'frontend-report: the destination already exists\n' >&2
  exit 2
fi
umask 077
tmp=$(mktemp "$pdir/.frontend-report.XXXXXX" 2> /dev/null) || { printf 'frontend-report: cannot make a temporary file\n' >&2; exit 2; }
trap 'rm -f "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
cat > "$tmp" || { printf 'frontend-report: cannot read the observation lines\n' >&2; exit 1; }
out=$(sh "$ROOT/tools/check/frontend-packet.sh" "$ROOT/data/expected/frontend-capture-packet.ids" "$ROOT/data/expected/frontend-lane.ids" "$tmp")
st=$?
if [ "$st" -ne 0 ]; then
  printf '%s\n' "$out" >&2
  exit 1
fi
n=$(printf '%s\n' "$out" | sed -n 's/^-- frontend-packet fields=\([0-9][0-9]*\)$/\1/p')
[ -n "$n" ] || { printf 'frontend-report: the checker gave no field count\n' >&2; exit 1; }
# link, not rename: a file that appeared in the meantime is never overwritten
if ! ln "$tmp" "$pdir/$base" 2> /dev/null; then
  printf 'frontend-report: the destination already exists\n' >&2
  exit 2
fi
printf 'frontend-report: wrote fields=%s\n' "$n"
