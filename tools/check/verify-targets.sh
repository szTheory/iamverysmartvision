#!/bin/sh
# SPDX-License-Identifier: MIT
# The vacuity-audit rule (VAC-01, phase 94). A verify is only an assertion if the target it selects
# exists: this file reads an inventory of verifies, evaluates every row in list mode and refuses any
# row whose selected count is zero, so a verify that would pass vacuously fails by name.
# Usage:  sh verify-targets.sh <inventory> <root>
#         sh verify-targets.sh --selftests <inventory> <ran>
# Rows (three whitespace-separated columns):
#   <verify-id> <ctest|grep|tool-list> <selector>
#   ctest <suite-regex>   matches the suite names of the committed ctest list
#                         (<root>/build/gate/dev/ctest-list.txt, or $IVS_GATE_DIR/dev/...). ctest
#                         names are suites, so a per-test-id `ctest -R` selector would always count
#                         zero; this kind never invokes ctest.
#   grep <file>:<literal> counts the lines of <root>/<file> containing <literal>; <file> must start
#                         with data/expected/. A skipped id's line is still in its ids file, so it
#                         counts, which is the rule's intent (a skip is a recorded result).
#   tool-list <tool>      counts the non-empty lines `"<root>/<tool>" --list` prints; <tool> must
#                         start with tools/. Reserved for later phases; no Phase 94 row uses it.
# Findings are `-- FAIL <token>: <detail>` lines; exit 0 on pass, 1 on any finding, 3 on usage.
# Selectors containing `..` or starting with `/` are verify-targets-unrunnable, as are a malformed
# row, an unknown kind, a grep selector whose literal is empty (an empty `grep -F -e ""` matches
# every line, so it would pass with the file's line count) and a tool that cannot list. An absent or row-less inventory is
# verify-targets-empty. In --selftests mode every first token of <inventory> must appear as an exact
# line in <ran>; a name this run did not pass is verify-targets-selftest-missing, and an absent or
# nameless inventory is verify-targets-selftest-inventory. This rule lives in its own file for the
# same reason selftest-inventory.sh does: a guard inlined in the step is reachable only by the step
# running itself.
LC_ALL=C; export LC_ALL
[ "$#" -ge 1 ] || exit 3

if [ "$1" = "--selftests" ]; then
  [ "$#" -eq 3 ] || exit 3
  inv=$2
  ran=$3
  if [ ! -f "$inv" ]; then
    printf -- '-- FAIL verify-targets-selftest-inventory: %s\n' "$inv"
    exit 1
  fi
  names=$(awk '/^#/ { next } NF { print $1 }' "$inv")
  if [ -z "$names" ]; then
    printf -- '-- FAIL verify-targets-selftest-inventory: %s\n' "$inv"
    exit 1
  fi
  bad=0
  cases=0
  for name in $names; do
    cases=$((cases + 1))
    if [ ! -f "$ran" ] || ! grep -q -x -F -e "$name" "$ran"; then
      printf -- '-- FAIL verify-targets-selftest-missing: %s\n' "$name"
      bad=1
    fi
  done
  [ "$bad" -eq 0 ] || exit 1
  printf -- '-- verify-targets selftests pass cases=%s\n' "$cases"
  exit 0
fi

case $1 in
  -*) exit 3 ;;
esac
[ "$#" -eq 2 ] || exit 3
inv=$1
root=$2

if [ ! -f "$inv" ]; then
  printf -- '-- FAIL verify-targets-empty: %s\n' "$inv"
  exit 1
fi
nrows=$(awk '/^#/ { next } NF { n++ } END { print n + 0 }' "$inv")
[ -n "$nrows" ] || nrows=0
if [ "$nrows" -eq 0 ]; then
  printf -- '-- FAIL verify-targets-empty: %s\n' "$inv"
  exit 1
fi

rc=0
while IFS= read -r line; do
  case $line in
    '#'*) continue ;;
  esac
  [ -n "$line" ] || continue
  set -f
  # shellcheck disable=SC2086
  set -- $line
  set +f
  vid=${1:-}
  if [ "$#" -ne 3 ]; then
    printf -- '-- FAIL verify-targets-unrunnable: %s malformed row\n' "${vid:-?}"
    rc=1
    continue
  fi
  kind=$2
  sel=$3
  badid=0
  case $vid in
    ''|*[!a-z0-9.-]*) badid=1 ;;
    [a-z0-9]*) ;;
    *) badid=1 ;;
  esac
  if [ "$badid" -ne 0 ]; then
    printf -- '-- FAIL verify-targets-unrunnable: %s malformed row\n' "$vid"
    rc=1
    continue
  fi
  case $kind in
    ctest|grep|tool-list) ;;
    *)
      printf -- '-- FAIL verify-targets-unrunnable: %s unknown kind %s\n' "$vid" "$kind"
      rc=1
      continue
      ;;
  esac
  case $sel in
    *..*|/*)
      printf -- '-- FAIL verify-targets-unrunnable: %s escaping selector\n' "$vid"
      rc=1
      continue
      ;;
  esac
  count=0
  case $kind in
    ctest)
      clist=${IVS_GATE_DIR:-$root/build/gate}/dev/ctest-list.txt
      if [ -f "$clist" ]; then
        suites=$(sed -n 's/^[[:space:]]*Test[[:space:]]*#[0-9][0-9]*:[[:space:]]*\([^[:space:]]*\).*$/\1/p' "$clist")
        matched=$(printf '%s\n' "$suites" | grep -E -e "$sel" 2> /dev/null)
        grc=$?
        if [ "$grc" -eq 2 ]; then
          printf -- '-- FAIL verify-targets-unrunnable: %s invalid regex\n' "$vid"
          rc=1
          continue
        fi
        count=$(printf '%s\n' "$matched" | grep -c .)
      fi
      ;;
    grep)
      file=${sel%%:*}
      lit=${sel#*:}
      if [ "$file" = "$sel" ]; then
        printf -- '-- FAIL verify-targets-unrunnable: %s selector has no file\n' "$vid"
        rc=1
        continue
      fi
      if [ -z "$lit" ]; then
        printf -- '-- FAIL verify-targets-unrunnable: %s empty literal\n' "$vid"
        rc=1
        continue
      fi
      case $file in
        data/expected/*) ;;
        *)
          printf -- '-- FAIL verify-targets-unrunnable: %s file outside data/expected\n' "$vid"
          rc=1
          continue
          ;;
      esac
      if [ -f "$root/$file" ]; then
        count=$(grep -F -c -e "$lit" "$root/$file" 2> /dev/null) || count=0
      else
        count=0
      fi
      [ -n "$count" ] || count=0
      ;;
    tool-list)
      case $sel in
        tools/*) ;;
        *)
          printf -- '-- FAIL verify-targets-unrunnable: %s tool outside tools/\n' "$vid"
          rc=1
          continue
          ;;
      esac
      if [ ! -f "$root/$sel" ] || [ ! -x "$root/$sel" ]; then
        printf -- '-- FAIL verify-targets-unrunnable: %s tool cannot run\n' "$vid"
        rc=1
        continue
      fi
      if out=$("$root/$sel" --list 2> /dev/null < /dev/null); then
        count=$(printf '%s\n' "$out" | grep -c .)
      else
        printf -- '-- FAIL verify-targets-unrunnable: %s tool cannot list\n' "$vid"
        rc=1
        continue
      fi
      ;;
  esac
  printf -- '-- verify-targets %s kind=%s count=%s\n' "$vid" "$kind" "$count"
  if [ "$count" -eq 0 ]; then
    printf -- '-- FAIL verify-targets-empty: %s (%s selected 0)\n' "$vid" "$sel"
    rc=1
  fi
done < "$inv"

[ "$rc" -eq 0 ] || exit 1
printf -- '-- verify-targets pass rows=%s\n' "$nrows"
exit 0
