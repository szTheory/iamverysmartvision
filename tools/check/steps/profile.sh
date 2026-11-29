#!/bin/sh
# SPDX-License-Identifier: MIT
# Step profile: the intv-2609-ntsc-family-p1 record (kind profile), the profile-dependents ledger
# (kind profile-dependents) and the rule-discharge rows (kind profile-discharge), plus the two closed
# vocabularies that say *this rule does not apply in this tree's state, and here is why*.
# The vocabulary limb (tools/check/profile-vocab.cmake, a script and not a kind) runs BEFORE any kind
# dispatch, because records.cmake returns through gate_finish when a record file is absent or empty,
# so a vocabulary check hosted in a hook_finish would silently not run on the very tree that most
# needs it. Each kind's own pass line is filtered out of stdout and its stats merged into this step's
# ONE pass line (the steps/vocab.sh and steps/sources.sh idiom).
# Tokens: profile-* (kinds/profile.cmake); from kinds/profile-dependents.cmake:
#   profile-dependents-digest: <row>/<column>, profile-dependents-owner-observable: <row>,
#   profile-dependents-empty-evidence: <row>/<column>, profile-dependents-not-applicable:
#   <row>/<column>, profile-dependents-consulted: <n> (rows <rows>); from
#   kinds/profile-discharge.cmake: profile-discharge-unregistered: <rule>/<value>,
#   profile-discharge-review-missing: <rule>/<path>, profile-discharge-none-unrecorded: <rule>,
#   discharge-rules-id-missing: <id>, discharge-rules-id-extra: <id>,
#   discharge-rules-derivation-missing: <path>, profile-discharge-resolved-zero: <n>/<g>; and the
#   generic profile-dependents-* / profile-discharge-* record tokens (records.cmake); from
#   profile-vocab.cmake: profile-vocab-pair: <word>, profile-vocab-denotation: <word>,
#   profile-vocab-missing: <word>, profile-vocab-count-inventory-missing: <path>,
#   profile-vocab-count-missing: <token>, profile-vocab-count-stale: <token> (printed <p>,
#   expected <e>).
# Stats: records=<n> fields=<n> unknown-fields=<n> discharge-rows=<n> discharge-resolved=<r>/<g>
#   debt-sources=<n> debt-rows=<n> applicable-vocab=<n> discharge-vocab=<n> denotation=<n>/<d>.
# The list above is exactly what the pass line carries, in the same order. The first three tokens are
# the frozen prefix and are a consequence of records.cmake's gate_stat(records) landing before
# hook_finish, so the prefix is never reordered here. Plan 25-02 splices the discharge kind's four
# stats into the MIDDLE, before the three vocabulary tokens (A-25-04), so the frozen exit string
# (`applicable-vocab= discharge-vocab= denotation=`) stays a SUFFIX and every earlier log stays
# readable; the discharge figures sit where a reader of the line meets them after the record counts.
LC_ALL=C; export LC_ALL
: "${ROOT:?ROOT is not set}"
: "${CHECK_DIR:?CHECK_DIR is not set}"
rc=0

# The vocabulary limb first. Its output carries refusals and exactly one value line; the value line is
# printed last by this step, not here.
vout=$(cmake -DROOT="$ROOT" -DCHECK_DIR="$CHECK_DIR" -P "$CHECK_DIR/profile-vocab.cmake" 2>&1) || rc=1
printf '%s\n' "$vout" | grep -v -e '^applicable-vocab='
vline=$(printf '%s\n' "$vout" | grep -e '^applicable-vocab=' | tail -n 1)
# The trailing `.*` is load-bearing, not slack: profile-vocab.cmake prints ONE line carrying all three
# values, so a `$`-anchored form matches no line at all, the stat is empty, and the [ -n ] guard below
# would turn a CORRECT tree into exit 1.
app=$(printf '%s\n' "$vline" | sed -n 's/^applicable-vocab=\([0-9][0-9]*\).*/\1/p')
[ -n "$app" ] || rc=1
dis=$(printf '%s\n' "$vline" | sed -n 's/.*discharge-vocab=\([0-9][0-9]*\).*/\1/p')
[ -n "$dis" ] || rc=1
den=$(printf '%s\n' "$vline" | sed -n 's/.*denotation=\([0-9][0-9]*\/[0-9][0-9]*\).*/\1/p')
[ -n "$den" ] || rc=1

# The ledger's declared opening state, read from its own pin. The dispatch of profile-dependents is
# driven by THIS pin and never by the record file's existence: records.cmake refuses a zero-length
# collection (profile-dependents-empty), so a zero-row ledger cannot pass through the generic kind,
# and the pin is what makes both directions falsifiable with one comparison.
openf="$ROOT/data/expected/profile-dependents-open.ids"
recf="$ROOT/data/profile-dependents.json"
open_rows=
open_until=
if [ -f "$openf" ]; then
  open_rows=$(awk '!/^#/ && NF && $1 == "rows" { print $2; exit }' "$openf")
  open_until=$(awk '!/^#/ && NF && $1 == "until" { print $2; exit }' "$openf")
fi

# The kinds. Each iteration filters that kind's own pass line and splices its whole stats suffix into
# a variable, so a stat added to a kind reaches the merged line without a second edit here. Every
# suffix is guarded: a renamed stat is a failure, not an empty comparison. The DISCHARGE suffix is
# spliced onto the merged line before the vocabulary tokens (A-25-04); the dependents kind's suffix is
# parsed and guarded but NOT spliced -- its `consulted=` figure is informational only (LO-04).
kstats=
pstats=
dstats=
dline=
for kind in profile profile-dependents profile-discharge; do
  if [ "$kind" = profile-dependents ] && [ "$open_rows" = 0 ]; then
    # The pin declares a zero-row ledger: the kind is not dispatched. A record file that exists with
    # any row disagrees with the pin and is refused by name; the two shapes that mean "no rows" -- a
    # zero-byte file and an empty `dependents` array -- are the kind's own -file-empty / -empty and
    # are not stale. Any other refusal is the record's own defect and is printed through by name.
    if [ -e "$recf" ]; then
      cout=$(cmake -DROOT="$ROOT" -DKIND="profile-dependents" -DFILELIST="${FILELIST:-}" -P "$CHECK_DIR/records.cmake" 2>&1) || :
      case $(printf '%s\n' "$cout" | awk 'NF { l = $0 } END { print l }') in
        '-- profile-dependents pass records='*)
          cn=$(printf '%s\n' "$cout" | sed -n 's/^-- profile-dependents pass records=\([0-9][0-9]*\).*/\1/p')
          [ -n "$cn" ] || rc=1
          if [ -n "$cn" ] && [ "$cn" -ne 0 ]; then
            printf -- '-- FAIL profile-dependents-open-stale: rows (printed %s, expected 0)\n' "$cn"
            rc=1
          fi
          ;;
        *)
          if printf '%s\n' "$cout" | grep -q -e '^-- FAIL profile-dependents-file-empty: ' \
            -e '^-- FAIL profile-dependents-empty: '; then
            :
          else
            printf '%s\n' "$cout"
            rc=1
          fi
          ;;
      esac
    fi
    printf -- '-- profile-dependents open rows=0 until=%s\n' "$open_until"
    continue
  fi
  # FILELIST is passed through so the profile-discharge kind can prove a `review` pointer names a
  # COMMITTED record (MD-04); the kind refuses when it is absent, and the gate and the control runner
  # both set it.
  out=$(cmake -DROOT="$ROOT" -DKIND="$kind" -DFILELIST="${FILELIST:-}" -P "$CHECK_DIR/records.cmake" 2>&1) || rc=1
  printf '%s\n' "$out" | grep -v "^-- $kind pass "
  s=$(printf '%s\n' "$out" | sed -n "s/^-- $kind pass //p")
  [ -n "$s" ] || rc=1
  case $kind in
    profile) kstats=$s ;;
    profile-dependents) pstats=$s ;;
    profile-discharge)
      dstats=$s
      # The discharge stats as a whole suffix, with the generic `records=` stripped (A-25-04):
      # the four tokens below are read from ONE string, so a renamed stat leaves an empty value
      # and the [ -n ] guards turn it into exit 1 rather than a silently short line.
      dline=$(printf '%s\n' "$out" | sed -n 's/^-- profile-discharge pass records=[0-9][0-9]* //p')
      ;;
  esac
done

[ "$rc" -eq 0 ] || exit 1

# The four discharge stats, each parsed and guarded: a stat that was renamed, dropped or moved out of
# the suffix is a failure here, never an empty comparison on the merged line.
drows=$(printf '%s\n' "$dline" | sed -n 's/^discharge-rows=\([0-9][0-9]*\).*/\1/p')
[ -n "$drows" ] || rc=1
# The first token is anchored at the start of the suffix, so the suffix is proved to begin at
# `discharge-rows=`; the other three are read with a leading `.*` because they follow it, and each is
# still guarded by name.
dres=$(printf '%s\n' "$dline" | sed -n 's/.*discharge-resolved=\([0-9][0-9]*\/[0-9][0-9]*\).*/\1/p')
[ -n "$dres" ] || rc=1
dsrc=$(printf '%s\n' "$dline" | sed -n 's/.*debt-sources=\([0-9][0-9]*\).*/\1/p')
[ -n "$dsrc" ] || rc=1
drow=$(printf '%s\n' "$dline" | sed -n 's/.*debt-rows=\([0-9][0-9]*\).*/\1/p')
[ -n "$drow" ] || rc=1

[ "$rc" -eq 0 ] || exit 1
# ONE printf, so the merged line is a single byte string: frozen prefix, discharge middle, vocabulary
# suffix. The order is the header's # Stats: line, and it is not reordered here.
printf -- '-- profile pass %s discharge-rows=%s discharge-resolved=%s debt-sources=%s debt-rows=%s applicable-vocab=%s discharge-vocab=%s denotation=%s\n' \
  "$kstats" "$drows" "$dres" "$dsrc" "$drow" "$app" "$dis" "$den"
