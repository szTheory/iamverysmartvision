#!/bin/sh
# SPDX-License-Identifier: MIT
# The owner Deck/ES-DE packet's consistency with the committed pins (plan 69-01, QUAL-01, T-69-02,
# T-69-03). Not a gate step: called by the release-assets case `packet`, exactly as
# tools/check/deck-tables.sh is called by runner-process.deck.tables.
# Usage: sh packet.sh <handoffs-doc> <members-pin> <info-pin>
#   <handoffs-doc>  docs/handoffs.md - only the fenced `sh` commands of its `## H64-1` section are read
#   <members-pin>   data/expected/libretro-asset-members.ids - the only valid `$asset/` members
#   <info-pin>      data/expected/libretro-info.ids - the firmware paths and their optionality
#   Any other argument count is a usage error (exit 2).
#
# THE PINS ARE THE ONLY SPELLING SOURCE. No member name, firmware path or optionality word is typed in
# this script: it iterates the pins' own rows, which is the data/expected/libretro-import-denies.ids rule
# that the judging source never transcribes the data it judges. A member the H64-1 section fence names is
# compared whole against the members pin after its `$asset/` prefix; `exec.bin`/`grom.bin` are owner-
# supplied firmware paths, never archive members, so the member test only sees `$asset/` references.
#
# WHAT IT CHECKS (one `-- FAIL <token>: <detail>` line per defect):
#   an input is not a regular file                          -> packet-inventory-missing: <path>   (exit 2)
#   the `.info` pin has no firmware row, or a `_path` row
#     without its `_opt` row, or an `_opt` outside true/false -> packet-inventory-missing: <path>   (exit 2)
#   the H64-1 section fence has fewer than three command lines      -> packet-count: <n>
#   a `$asset/<path>` reference not a members-pin row        -> packet-member: <path>
#   no fence line names a firmware path with its required/
#     optional word (missing or contradictory)               -> packet-firmware: <path>
#   no fence line names `install.sh` and carries `--from`    -> packet-install-form: <detail>
#   the section lacks `H64-1 not-performed evidence: none`      -> packet-h64: docs/handoffs.md
#
# THE FIRMWARE WORDS ARE DATA. The `.info` pin's `<prefix>_path` and `<prefix>_opt` rows are paired
# here; opt `false` maps to `required` and opt `true` to `optional`, so neither word nor path is typed.
#
# Stat before open: a folder, a FIFO or a dangling path is refused by name and never opened.
# Pass: -- packet members=<m> packet=<n>, where <m> is the members pin's data-row count and <n> the
#   H64-1 section fence's non-comment, non-blank line count; both are derived, never typed.
# Exit: 0 pass, 1 a finding, 2 a usage error or a missing/empty/malformed input.
LC_ALL=C; export LC_ALL
usage() {
  printf 'usage: sh packet.sh <handoffs-doc> <members-pin> <info-pin>\n' >&2
  exit 2
}
[ "$#" -eq 3 ] || usage
doc=$1
members=$2
info=$3
# Stat, not open: a directory, a FIFO or a dangling path is refused here.
for _p in "$doc" "$members" "$info"; do
  if [ ! -f "$_p" ]; then
    printf -- '-- FAIL packet-inventory-missing: %s\n' "$_p"
    exit 2
  fi
done
tmp=$(mktemp -d "${TMPDIR:-/tmp}/packet.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
rc=0
bad() { printf -- '-- FAIL %s: %s\n' "$1" "$2"; rc=1; }

# The `## H64-1` section: from the heading to the next `## ` heading.
awk '
  /^## H64-1/ { s = 1; print; next }
  s && /^## / { exit }
  s { print }
' "$doc" > "$tmp/section"

# The section's triple-backtick `sh` fence only.
awk '
  /^## H64-1/ { s = 1; next }
  s && /^## / { exit }
  s && /^```/ {
    if (infence) { infence = 0; next }
    if ($0 ~ /^```sh[[:space:]]*$/) { infence = 1 }
    next
  }
  infence { print }
' "$doc" > "$tmp/fence"

# The hand-off literal.
if ! grep -q -F -e 'H64-1 not-performed evidence: none' "$tmp/section"; then
  bad packet-h64 "docs/handoffs.md"
fi

# n: the fence's non-comment, non-blank line count.
n=$(awk '!/^[[:space:]]*#/ && NF { c++ } END { print c + 0 }' "$tmp/fence")
if [ "$n" -lt 3 ]; then
  bad packet-count "$n"
fi

# m: the members pin's non-comment, non-blank row count.
awk '/^#/ { next } NF { print }' "$members" > "$tmp/members.rows"
m=$(awk 'NF { c++ } END { print c + 0 }' "$tmp/members.rows")

# Every `$asset/<path>` reference is a members-pin row, by name.
grep -o -E '\$asset/[A-Za-z0-9._/-]+' "$tmp/fence" | sed 's|^\$asset/||' | sort -u > "$tmp/refs"
while IFS= read -r ref; do
  [ -n "$ref" ] || continue
  if ! grep -q -x -F -e "$ref" "$tmp/members.rows"; then
    bad packet-member "$ref"
  fi
done < "$tmp/refs"

# The `.info` pin's firmware rows: every `<prefix>_path` row paired with its `<prefix>_opt` row. An
# empty or malformed pin is a missing usable input, not a finding about the packet.
awk '
  /^#/ { next }
  NF < 2 { malformed = 1; next }
  {
    k = $1
    if (k ~ /_path$/) { p = substr(k, 1, length(k) - 5); path[p] = $2 }
    else if (k ~ /_opt$/) { p = substr(k, 1, length(k) - 4); opt[p] = $2 }
  }
  END {
    if (malformed) exit 3
    np = 0
    for (p in path) {
      if (!(p in opt)) exit 3
      np++
    }
    if (np == 0) exit 4
    for (p in path) {
      if (opt[p] == "false") w = "required"
      else if (opt[p] == "true") w = "optional"
      else exit 3
      print path[p], w
    }
  }
' "$info" > "$tmp/fw.raw"
if [ "$?" -ne 0 ]; then
  printf -- '-- FAIL packet-inventory-missing: %s\n' "$info"
  exit 2
fi
sort "$tmp/fw.raw" > "$tmp/fw"

# A fence line names each firmware path and carries its required/optional word.
while IFS=' ' read -r fw fword; do
  [ -n "$fw" ] || continue
  if ! awk -v p="$fw" -v w="$fword" 'index($0, p) && index($0, w) { f = 1 } END { exit f ? 0 : 1 }' "$tmp/fence"; then
    bad packet-firmware "$fw"
  fi
done < "$tmp/fw"

# The installer form: a fence line naming install.sh that also carries --from.
if ! awk 'index($0, "install.sh") && index($0, "--from") { f = 1 } END { exit f ? 0 : 1 }' "$tmp/fence"; then
  bad packet-install-form "the install line does not carry --from"
fi

[ "$rc" -eq 0 ] || exit 1
printf -- '-- packet members=%s packet=%s\n' "$m" "$n"
