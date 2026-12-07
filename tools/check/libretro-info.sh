#!/bin/sh
# SPDX-License-Identifier: MIT
# The frontend core information file's key comparison (plan 32-02, FE-02, W26, W23, W21, W19, T-32-07,
# T-32-08). Not a gate step: called by the runner-process case runner-process.libretro.info, by its
# four-limb stand-in runner-process.judge.libretro-info and by a plan's own verify, exactly as
# tools/check/libretro-input.sh and tools/check/libretro-shape.sh are.
# Usage: sh libretro-info.sh <info> <pin> <header> <built-version>
#   <info>    the generated build-tree .info sibling beside the module target
#   <pin>     the key pin (data/expected/libretro-info.ids)
#   <header>  the header the build reads its version from (core/include/ivs/ivs.h)
#   <built-version> the version the built artifact answers on `-- libretro-system-info version=<v>`
#   Not four arguments is a usage error (exit 2).
# Env: ROOT (repository root; default: two levels above this script).
#
# NO KEY NAME APPEARS IN THIS SCRIPT. It iterates the pin's rows and never spells a key, which is the
# data/expected/libretro-import-denies.ids rule: the judging source never transcribes the data it judges.
# So the pin is the only place a spelling enters, and a key the file carries that the pin does not is
# refused by name instead of being silently allowed.
#
# WHAT IT CHECKS:
#   a pin key with no row in the file                       -> libretro-info-missing: <key>
#   a key the file carries that the pin does not            -> libretro-info-unknown: <key>
#   a blank cell (`key =` or `key = ""`)                    -> libretro-info-blank: <key>          (W23)
#   a value outside the row's closed set                    -> libretro-info-value: <key> (printed <p>, allowed <set>)
#   a value that is not the row's expected cell              -> libretro-info-value: <key> (printed <p>, expected <e>)
#   a cell quoted on only one side                          -> libretro-info-value: <key> (printed <p>, ...)
#   a key listed twice in the file                          -> libretro-info-duplicate: <key>
#   display_version differing from the built artifact       -> libretro-info-version: <key> (printed <p>, ...)
#   the header's version differing from the built artifact  -> libretro-info-version: the built artifact answers ...
#   a missing or non-regular <info>, <pin> or <header>      -> libretro-info-inventory-missing: <path>
#   a pin with no data row                                  -> libretro-info-inventory-empty: <pin>
#   a pin row that is not three fields, or a key twice      -> libretro-info-inventory-missing: <pin> (...)
#
# THE BLANK RULE IS THE ROW'S OWN SEPARATOR RUNS, NEVER A WHITESPACE SPLIT. A row is split at its first
# `=`; the key and the value are the text either side with leading and trailing runs of spaces and tabs
# trimmed. So `key =` and `key = ""` are BOTH `libretro-info-blank`, and a blank middle cell is visible
# rather than being silently dropped by a field split that would see fewer fields and skip the row.
#
# THE QUOTING RULE: the generated file spells every value as a double-quoted string, the pin spells every
# expected value unquoted, and this script strips EXACTLY one leading and one trailing `"` before
# comparing. A cell quoted on only one side is a value refusal, so the two spellings can never agree by
# accident.
#
# THE VERSION IS THREE READERS. `@version` is substituted from the <header> argument (the
# IVS_API_VERSION_{MAJOR,MINOR,PATCH} macros, the same chain CMakeLists.txt's project() reads), and the
# substituted value must equal BOTH the file's cell and the <built-version> argument, which is the probe's
# own `-- libretro-system-info version=<v>`. An awk over a header, the generated file and the built artifact
# - so a run cannot agree with itself.
#
# The vocabulary check runs BEFORE the expected-cell check, so both branches are reachable: a value that
# is in the closed set but is not the pinned word (`false` where `true` is pinned) fails the cell check,
# and a word outside the set fails the vocabulary check. Neither branch is dead.
# Stat before open (W21): a non-regular file at any of the three paths is refused by name and never
# opened, so a FIFO here cannot block.
# Pass: -- libretro-info keys=<n>/<m> unknown=0, where <m> is the pin's own data-row count, read here and
#   never quoted from a plan or a SUMMARY, and <n> is the number of those rows that matched. A shrunken
#   pin therefore fails the pair count instead of passing quietly.
# Exit: 0 pass, 1 a finding, 2 a usage error or a missing input.
LC_ALL=C; export LC_ALL
usage() {
  printf 'usage: sh libretro-info.sh <info> <pin> <header> <built-version>\n' >&2
  exit 2
}
[ "$#" -eq 4 ] || usage
info=$1
pin=$2
header=$3
built=$4
# A stat, not an open: a directory, a FIFO or a dangling path is refused here (W21).
for _p in "$info" "$pin" "$header"; do
  if [ ! -f "$_p" ]; then
    printf -- '-- FAIL libretro-info-inventory-missing: %s\n' "$_p"
    exit 2
  fi
done
tmp=$(mktemp -d "${TMPDIR:-/tmp}/libretro-info.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
rc=0
bad() { printf -- '-- FAIL %s: %s\n' "$1" "$2"; rc=1; }

awk '/^#/ { next } NF { print }' "$pin" > "$tmp/pin.rows"
if [ ! -s "$tmp/pin.rows" ]; then
  printf -- '-- FAIL libretro-info-inventory-empty: %s\n' "$pin"
  exit 2
fi
# The pin's own grammar: three fields per row, and no key twice. A pin that cannot be read as a pin is a
# missing usable input, not a finding about the .info.
if ! awk '{ if (NF != 3 || ($1 in s)) exit 1; s[$1] = 1 }' "$tmp/pin.rows"; then
  printf -- '-- FAIL libretro-info-inventory-missing: %s (a row is not three fields, or a key is listed twice)\n' "$pin"
  exit 2
fi

# The version, from the header the build reads. Three macros, one reader.
ver=$(awk '
  $1 == "#define" {
    if ($2 == "IVS_API_VERSION_MAJOR" || $2 == "IVS_API_VERSION_MINOR" || $2 == "IVS_API_VERSION_PATCH") {
      v = $3
      sub(/[uU]$/, "", v)
      part[$2] = v
    }
  }
  END {
    if (part["IVS_API_VERSION_MAJOR"] == "" || part["IVS_API_VERSION_MINOR"] == "" \
        || part["IVS_API_VERSION_PATCH"] == "") exit 1
    printf "%s.%s.%s\n", part["IVS_API_VERSION_MAJOR"], part["IVS_API_VERSION_MINOR"], \
      part["IVS_API_VERSION_PATCH"]
  }' "$header") || ver=
if [ -z "$ver" ]; then
  bad libretro-info-version "$header names no IVS_API_VERSION_{MAJOR,MINOR,PATCH} triple, so @version cannot be substituted"
fi

# One pass: the pin first (FNR == NR), then the .info. Findings are printed as they are found, and the
# matched/expected pair is written for the pass line.
if ! awk -v ver="$ver" -v built="$built" -v numf="$tmp/num" '
  function fail(t, d) { printf "-- FAIL %s: %s\n", t, d; nfail++ }

  FNR == NR {
    pexp[$1] = $2
    allowed[$1] = $3
    if ($2 == "@version") isver[$1] = 1
    porder[++np] = $1
    next
  }

  {
    line = $0
    sub(/\r$/, "", line)
    if (line ~ /^[ \t]*#/) next
    if (line ~ /^[ \t]*$/) next
    eq = index(line, "=")
    if (eq == 0) { fail("libretro-info-value", line " (no = separator)"); next }
    k = substr(line, 1, eq - 1)
    v = substr(line, eq + 1)
    gsub(/^[ \t]+/, "", k); gsub(/[ \t]+$/, "", k)
    gsub(/^[ \t]+/, "", v); gsub(/[ \t]+$/, "", v)
    if (k == "") { fail("libretro-info-blank", "a row with no key before its = separator"); next }
    if (k in have) { fail("libretro-info-duplicate", k); next }
    have[k] = v
    if (v == "" || v == "\"\"") { fail("libretro-info-blank", k); next }
    if (v ~ /^".*"$/) { clean[k] = substr(v, 2, length(v) - 2); next }
    if (v ~ /^"/ || v ~ /"$/) {
      fail("libretro-info-value", k " (printed " v ", a cell quoted on one side only)")
      next
    }
    clean[k] = v
  }

  END {
    matched = 0
    for (i = 1; i <= np; i++) {
      key = porder[i]
      if (!(key in have)) { fail("libretro-info-missing", key); continue }
      if (!(key in clean)) continue
      val = clean[key]
      if (allowed[key] != "-") {
        n = split(allowed[key], w, "|")
        okw = 0
        for (j = 1; j <= n; j++) if (val == w[j]) okw = 1
        if (!okw) {
          fail("libretro-info-value", key " (printed " val ", allowed " allowed[key] ")")
          continue
        }
      }
      if (key in isver) {
        if (val != ver) {
          fail("libretro-info-version", key " (printed " val ", the built artifact answers " ver ")")
          continue
        }
      } else if (val != pexp[key]) {
        fail("libretro-info-value", key " (printed " val ", expected " pexp[key] ")")
        continue
      }
      matched++
    }
    for (k in have) if (!(k in pexp)) fail("libretro-info-unknown", k)
    if (built != ver) \
      fail("libretro-info-version", "the built artifact answers " built " and the header states " ver)
    printf "%d %d\n", matched, np > numf
    close(numf)
    exit (nfail ? 1 : 0)
  }
' "$tmp/pin.rows" "$info"; then
  rc=1
fi

if [ "$rc" -eq 0 ]; then
  read -r _n _m < "$tmp/num"
  printf -- '-- libretro-info keys=%s/%s unknown=0\n' "$_n" "$_m"
fi
exit "$rc"
