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
# Tokens: profile-* (kinds/profile.cmake), profile-dependents-* (kinds/profile-dependents.cmake),
#   profile-discharge-* (kinds/profile-discharge.cmake); from profile-vocab.cmake:
#   profile-vocab-pair: <word>, profile-vocab-denotation: <word>, profile-vocab-missing: <word>,
#   profile-vocab-count-inventory-missing: <path>, profile-vocab-count-missing: <token>,
#   profile-vocab-count-stale: <token> (printed <p>, expected <e>).
# Stats: records=<n> fields=<n> unknown-fields=<n> applicable-vocab=<n> discharge-vocab=<n>
#   denotation=<n>/<d>.
# The list above is exactly what the pass line carries, in the same order. The first three tokens are
# the frozen prefix and are a consequence of records.cmake's gate_stat(records) landing before
# hook_finish, so the prefix is never reordered here.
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

# The kinds. One kind today; each iteration filters that kind's own pass line and splices its whole
# stats suffix into a variable, so a stat added to a kind reaches the merged line without a second
# edit here. Every spliced suffix is guarded: a renamed stat is a failure, not an empty comparison.
kstats=
for kind in profile; do
  out=$(cmake -DROOT="$ROOT" -DKIND="$kind" -P "$CHECK_DIR/records.cmake" 2>&1) || rc=1
  printf '%s\n' "$out" | grep -v "^-- $kind pass "
  s=$(printf '%s\n' "$out" | sed -n "s/^-- $kind pass //p")
  [ -n "$s" ] || rc=1
  kstats=$s
done

[ "$rc" -eq 0 ] || exit 1
printf -- '-- profile pass %s applicable-vocab=%s discharge-vocab=%s denotation=%s\n' \
  "$kstats" "$app" "$dis" "$den"
