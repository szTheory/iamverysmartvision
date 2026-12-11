#!/bin/sh
# SPDX-License-Identifier: MIT
# The ES-DE custom-system fragment's required substrings and shape (plan 64-02, ESDE-01, ESDE-02,
# T-64-06). Not a gate step: called by the runner-process case runner-process.esde.install and by
# its three-limb stand-in runner-process.judge.esde-install, exactly as tools/check/libretro-info.sh
# is called by its own case.
# Usage: sh esde-fragment.sh <fragment> <pin>
#   <fragment> the authored fragment (host/libretro/es_systems.xml)
#   <pin>      the required-substring pin (data/expected/esde-fragment.ids)
#   Any other argument count is a usage error (exit 2).
#
# NO REQUIRED SUBSTRING APPEARS IN THIS SCRIPT. It iterates the pin's rows and never spells one,
# the data/expected/libretro-info.ids rule: the judging source never transcribes the data it
# judges. So the pin is the only place a required substring enters, and the expected system name
# is read back out of the pin's own name row rather than typed here.
#
# WHAT IT CHECKS:
#   a pin row whose required substring is absent         -> the row's own finding token
#   a `<!DOCTYPE` or `<!ENTITY` declaration              -> esde-fragment-shape
#   a non-predefined entity reference                    -> esde-fragment-shape
#   no <system> block                                    -> esde-fragment-shape
#   unbalanced <system> or <systemList> tags             -> esde-fragment-shape
#   no <systemList> wrapper                              -> esde-fragment-shape
#   more than one <systemList> wrapper                   -> esde-fragment-shape
#   a <system> block with no <name>                      -> esde-fragment-shape
#   two <system> blocks naming the expected system       -> esde-fragment-shape
#   a <system> block naming another system               -> esde-fragment-foreign
#   a missing or non-regular <fragment> or <pin>         -> esde-fragment-inventory-missing
#   a pin with no data row                               -> esde-fragment-inventory-empty
#   a pin row that is not a token and a substring        -> esde-fragment-inventory-missing
#   a pin with no substring that names the system        -> esde-fragment-inventory-missing
#
# This is a line-and-tag contract, not an XML parser: it reads the file as text and never resolves
# the document tree. That is a known limit, not a statement that a frontend accepts the file.
# Stat before open: a folder, a FIFO or a dangling path is refused by name and never opened.
# Pass: -- esde-fragment tokens=<n>/<m>, where <m> is the pin's own data-row count, read here and
#   never quoted, and <n> is the number of those rows whose substring was present. A shrunken pin
#   therefore fails the pair count instead of passing quietly.
# Exit: 0 pass, 1 a finding, 2 a usage error or a missing input.
LC_ALL=C; export LC_ALL
usage() {
  printf 'usage: sh esde-fragment.sh <fragment> <pin>\n' >&2
  exit 2
}
[ "$#" -eq 2 ] || usage
frag=$1
pin=$2
# A stat, not an open: a directory, a FIFO or a dangling path is refused here.
for _p in "$frag" "$pin"; do
  if [ ! -f "$_p" ]; then
    printf -- '-- FAIL esde-fragment-inventory-missing: %s\n' "$_p"
    exit 2
  fi
done
tmp=$(mktemp -d "${TMPDIR:-/tmp}/esde-fragment.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
rc=0
bad() { printf -- '-- FAIL %s: %s\n' "$1" "$2"; rc=1; }

# The pin's data rows, and the expected system name read back out of them.
awk '/^#/ { next } NF { print }' "$pin" > "$tmp/rows"
if [ ! -s "$tmp/rows" ]; then
  printf -- '-- FAIL esde-fragment-inventory-empty: %s\n' "$pin"
  exit 2
fi
if ! awk '{ if (NF < 2) exit 1 }' "$tmp/rows"; then
  printf -- '-- FAIL esde-fragment-inventory-missing: %s (a row is not a finding token and a required substring)\n' "$pin"
  exit 2
fi
want=$(sed -n 's/.*<name>\([^<]*\)<\/name>.*/\1/p' "$tmp/rows" | sed -n '1p')
if [ -z "$want" ]; then
  printf -- '-- FAIL esde-fragment-inventory-missing: %s (no required substring names the expected system)\n' "$pin"
  exit 2
fi

# Every pin row: the token is its first field, the required substring is the rest with the
# separating whitespace trimmed. A missing substring is refused by the row's OWN token.
m=0
n=0
while IFS= read -r _row; do
  _tok=$(printf '%s\n' "$_row" | awk '{ print $1 }')
  _rest=$(printf '%s\n' "$_row" | sed 's/^[^[:space:]]*[[:space:]]*//')
  m=$((m + 1))
  if grep -F -q -- "$_rest" "$frag"; then
    n=$((n + 1))
  else
    bad "$_tok" "the required substring is absent from $frag"
  fi
done < "$tmp/rows"

# A DTD or an entity declaration is a shape refusal: the fragment carries neither.
if grep -q -E '<!DOCTYPE|<!ENTITY' "$frag"; then
  bad esde-fragment-shape 'a DTD or entity declaration is present; the fragment carries none'
fi
# A non-predefined entity reference is a shape refusal; the five predefined ones are allowed.
if ! awk '
  {
    line = $0
    while (match(line, /&[A-Za-z][A-Za-z0-9._-]*;/)) {
      e = substr(line, RSTART + 1, RLENGTH - 2)
      if (e != "amp" && e != "lt" && e != "gt" && e != "quot" && e != "apos") exit 1
      line = substr(line, RSTART + RLENGTH)
    }
  }' "$frag"; then
  bad esde-fragment-shape 'a non-predefined entity reference is present'
fi

# Tag counts and block names, read in one pass. Blocks are buffered only to learn their name.
awk '
  {
    line = $0
    while (match(line, /<[^>]*>/)) {
      tag = substr(line, RSTART + 1, RLENGTH - 2)
      gsub(/[ \t].*/, "", tag)
      if (tag == "system") os++
      else if (tag == "/system") cs++
      else if (tag == "systemList") ol++
      else if (tag == "/systemList") cl++
      line = substr(line, RSTART + RLENGTH)
    }
    if (!inb) {
      if ($0 ~ /<system[ \t>]/) { inb = 1; bname = ""; has = 0 }
    }
    if (inb) {
      if (match($0, /<name>[^<]*<\/name>/)) {
        bname = substr($0, RSTART + 6, RLENGTH - 13)
        has = 1
      }
      if ($0 ~ /<\/system>/) {
        if (!has) print "NONAME"
        else print "BLOCK " bname
        inb = 0
      }
    }
  }
  END {
    printf "COUNTS %d %d %d %d\n", os, cs, ol, cl
    if (inb) print "UNCLOSED"
  }' "$frag" > "$tmp/shape"

_counts=$(awk '/^COUNTS / { print $2, $3, $4, $5; exit }' "$tmp/shape")
set -- $_counts
os=$1
cs=$2
ol=$3
cl=$4
blocks=$(awk '/^BLOCK / || /^NONAME$/ { n++ } END { print n + 0 }' "$tmp/shape")
if grep -q '^NONAME$' "$tmp/shape"; then
  bad esde-fragment-shape 'a <system> block carries no <name>'
fi
if grep -q '^UNCLOSED$' "$tmp/shape"; then
  bad esde-fragment-shape 'a <system> block did not close'
fi
if [ "$os" -ne "$cs" ]; then
  bad esde-fragment-shape 'unbalanced <system> tags'
fi
if [ "$ol" -ne "$cl" ]; then
  bad esde-fragment-shape 'unbalanced <systemList> tags'
fi
if [ "$ol" -eq 0 ]; then
  bad esde-fragment-shape 'no <systemList> wrapper'
fi
if [ "$ol" -gt 1 ] || [ "$cl" -gt 1 ]; then
  bad esde-fragment-shape 'more than one <systemList> wrapper'
fi
if [ "$blocks" -eq 0 ]; then
  bad esde-fragment-shape 'no <system> block'
fi
set -- $(awk -v w="$want" '
  $1 == "BLOCK" {
    name = $0
    sub(/^BLOCK /, "", name)
    if (name == w) nw++
    else nf++
  }
  END { print nw + 0, nf + 0 }' "$tmp/shape")
nwant=$1
nforeign=$2
if [ "$nwant" -gt 1 ]; then
  bad esde-fragment-shape "two <system> blocks name $want"
fi
if [ "$nforeign" -gt 0 ]; then
  bad esde-fragment-foreign "a <system> block names another system"
fi

if [ "$rc" -eq 0 ]; then
  printf -- '-- esde-fragment tokens=%s/%s\n' "$n" "$m"
fi
exit "$rc"
