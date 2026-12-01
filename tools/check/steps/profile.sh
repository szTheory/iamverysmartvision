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
#   expected <e>); and from this file's own in-step selftest: profile-selftest-missing: <case> (a
#   name data/expected/profile-selftests.ids lists and the harness below does not implement),
#   profile-selftest-<case>: <detail> (that case did not print what it exists to print).
# The variant limb (plan 27-02, TOOL-11's gate half, W20.1, W21, W23, C6/D-75) adds these tokens:
#   profile-variant-canary: <path> (missing) / (not a regular file), <n> fields (the canary is one),
#   <line> (not '<field> <variant-id> <run|not-run>'); profile-variant-canary-state: <field>/<token>
#   (a blank third column prints <field>/(blank) -- a blank is a refusal, never agreement, W23);
#   profile-variant-canary-reason: <field> (absent); profile-variant-covered-include: <path> (missing);
#   profile-variant-covered: <n>/4; profile-variant-canary-base: <variant-id>;
#   profile-variant-not-live: <variant-id> (probe absent) / <variant-id>/<member> /
#   <variant-id>/<member> (no live token) -- a row whose `live=` token is absent is a refusal and
#   never agreement (W23), which is the shape `variant-live-token-absent` proves;
# and the measured limb (plan 27-04, I14, 27-REVIEW M-1/M-6) prints
#   profile-measured-directory: <dir> (not a directory) and profile-measured-entry: <path> (not a
#   regular file) / (no field) -- both UNREACHABLE BY CONSTRUCTION and kept as defence in depth (the
#   falsifier refuses those conditions first; the measured limb's own comment records the measured
#   pre-emption) -- and profile-measured-extra: <field> (not in the measurable set), an orphan row
#   printed so it is visible and counted by neither figure;
#   profile-variant-member-absent: <field>/<member>; profile-live-inventory-missing: <path>;
#   profile-live-count-stale: <token> (printed <p>, expected <e>); profile-deviations-stale:
#   no pin / differed (printed <k>, expected <n>).
# The LOG limb (Phase 27's retroactive Nyquist audit, gaps V-1/V-2/V-3, W21, W11, I14) pins and joins
# the 29 committed probe logs under data/expected/profile-measurement-logs/, the phase's only substrate
# that distinguishes a measurement from a transcription of its prediction. Tokens:
#   profile-logs-inventory-missing: <path> [ (not a regular file) / (no row) ]   the pin absent, a
#     non-regular file at it, or a pin with no row -- an absent pin is never agreement (W21/W23);
#   profile-logs: <path> (missing) / (not a regular file)   a PINNED log absent or non-regular, stat-ed
#     before it is opened so a FIFO is a named refusal in under a second and never a hang (W21);
#   profile-logs-stale: <path> (printed <hex>, expected <hex>)   a log edited or replaced;
#   profile-logs-extra: <path>   a log the pin does not name -- the reverse direction, so the pin is
#     an EXACT inventory and not a subset;
#   profile-logs-row: <field>/<vid> [ (the manifest names no pinned log) ]   a pin row (or a measured
#     row, or the manifest's variant id) that resolves to no log line;
#   profile-logs-variant: <field>/<vid> (log <v>)   the four-place id spelling disagrees -- argv (pin
#     column 2), log file name, the log's own `variant=` column, the manifest (V-3);
#   profile-logs-member: <field> (pin <m>, log <l>)   pin column 3 against the log's `member=`;
#   profile-row-not-from-log: <field> (measured <t>, log <u>)   a measurement row's `observed` token
#     against the log line it claims to have been copied from (V-1's third limb);
#   profile-live-log-disagree: <field> (pin <p>, log <l>)   the `live` inventory recomputed from the
#     logs' own `live=1` rows, against the pin, in BOTH directions (V-2) -- so `live=29` has a second
#     substrate and is not a self-consistent pair with data/expected/profile-live-count.ids.
# The limb prints its own line, in the variant limb's shape and for the same reason (I14: a per-run
# measurement is printed, never implied):
#   -- profile-logs files=<n> rows=<n> live=<n>
# where `files` is the number of distinct logs read, `rows` the measurement rows joined (a row the
# falsifier reports `differ=1` is an APPENDED DEVIATION under W19/A10 and is not expected to equal any
# log), and `live` the number of fields the logs' own `live=1` rows name. A tree that pins no `live`
# row and carries no measurement prints `-- profile-logs not-asserted (this tree pins no live row and
# carries no measurement)`: the toy tree's state, keyed on the tree's OWN substrates so deleting the
# pin on the real tree cannot reach it.
# Stats: records=<n> fields=<n> unknown-fields=<n> <class segment incl. deferred-named= lookup-rows=>
#   discharge-rows=<n>
#   discharge-resolved=<r>/<g> debt-sources=<n> debt-rows=<n> profile-selftest=<ok>/<total>
#   covered=<n>/4 live=<n> measured=<n> differed=<k> unmeasured=<n> canary=<state>
#   class-vocab=<n> deferral-vocab=<n> applicable-vocab=<n> discharge-vocab=<n> denotation=<n>/<d>
#   sweep=<n>   (the separability sweep's committed data-row count, plan 30-01, TOOL-14).
# `sweep=` is the LAST token and is APPENDED, never inserted: the frozen five-token suffix above does not
# move, so every earlier log stays readable (A-25-04's rule, honoured by appending).
# The six Phase 27 exit tokens (plan 27-04, TOOL-11's gate half, I14, C6/D-75, W11) sit BETWEEN
# `profile-selftest=` and the frozen `class-vocab=` suffix, in exactly the order `covered live measured
# differed unmeasured canary`, and each has ONE named source (T-27-22, lesson 32):
#   covered    the variant limb's own two-substrate figure -- the four base includes' `*_PROFILE_COUNT`
#              macros against the base root's `data/profiles/*.json` glob when the manifest declares
#              the canary `not-run` (the shipped state, D-75), the probe's variant root when it says
#              `run`. It is spliced, never recomputed here, and it can fail: a stale include reads
#              3/4 or 0/4 and refuses before this line is printed.
#   live       the count pin in data/expected/profile-live-count.ids, recomputed in limb (d) in BOTH
#              declared states. Never a literal and never the probe's runtime value.
#   measured   the `field` cells of the regular files under data/profiles/measurements/ that appear in
#              the measurable set the profile-dependents kind derived ($tmp/measurable.ids).
#   differed   the falsifier's own `differed` (tools/check/profile-predictions.cmake), spliced and not
#              recomputed: limb (e) has already compared it to the deviation pin in both directions.
#   unmeasured the complement of `measured` in that same set, so `measured + unmeasured = measurable`
#              closes arithmetically on the line and `measured` cannot restate `compared`.
#   canary     the manifest's DECLARED state itself (`run` / `not-run` / `none`) -- the one token that
#              says out loud whether the gate regenerated a variant table (T-27-28). `canary-live=`,
#              the probe's runtime row, is printed by the variant limb's own line and is
#              `not-asserted` in the `not-run` state: two sources for two different questions, and
#              neither is ever the other.
# The RETARGET limb (plan 29-01, EV-10, W18, W23, I13, C7) generates the 48-row lookup
# (data/expected/profile-retarget.ids) and the 19-row deferred list (data/expected/profile-deferred.ids)
# from data/profile-dependents.json on every run and compares them to the committed files, so a
# hand-edited row is a red gate and not an update. Tokens (tools/check/profile-retarget.cmake states
# every shape):
#   profile-retarget-stale: <field> (no lookup row) / (no ledger row) / (no class row)
#     <field>/<n> (blank) / <field>/<n> (printed <p>, expected <e>)
#     <path> (not a regular file)     a directory or empty file at a pinned path (W21 stat-before-open)
#     data/expected/profile-retarget.ids (regenerated <sha>, committed <sha>)   the whole-file digest,
#                                     compared LAST so a stray comment or a reordering cannot pass
#   profile-deferred-stale: <field> (no deferred row) / (measurable in the ledger) / <field>/<n> ...
#   profile-deferred-reversal: <field>/<key>   a key data/expected/profile-reversals.ids does not hold
#   profile-deferred-count-stale: deferred-named (ledger <a>, classes <b>)   the ledger's row count
#                                     against the class pin's own arithmetic, two substrates
#   profile-retarget-count-stale: <token> (printed <p>, expected <e>) / profile-retarget-count-missing:
#     <token> / profile-retarget-inventory-missing: <path> / profile-retarget-classes-missing: <detail>
# It prints its own measurement line, passed through unchanged (I14):
#   -- profile-retarget rows=<n> named=<n> none-measured=<n> dependents=<n> reversal-words=<n>
# `named=` and not `deferred=`: the class pin's `deferred=0` and this limb's `deferred-named=19` print
# ADJACENT on the pass line, and one token for two quantities would undercut why they are adjacent.
# The limb is depth-0 only (`PROFILE_SELFTEST_RETARGET=1` is the per-case opt-in, the
# `PROFILE_SELFTEST_GENERATOR` precedent), so it adds no `profile-selftest=` case by itself; the ten
# cases that prove its refusals are ordinary inventory cases.
# The SEPARABILITY SWEEP limb (plan 30-01, TOOL-14, D-76, W11, W19, W23) reads this tree's committed
# census -- the kind's measurable set, the 29 committed predictions and the 29 committed measurements --
# BY FAMILY and regenerates data/expected/profile-sweep.ids on every run, comparing it cell by cell in
# BOTH directions and by whole-file sha256. No generator runs and no probe is built: the claim TOOL-14
# makes is SEPARABILITY, so the evidence is a reading of the census the tree already carries, not a
# second measurement (D-75's throwaway local act stays throwaway). Tokens
# (tools/check/profile-sweep.cmake states every shape):
#   profile-sweep-stale: <field> (no sweep row) / (no measurable field) / <field>/<n> (blank) /
#     <field>/<n> (printed <p>, expected <e>) / <path> (regenerated <sha>, committed <sha>)
#   profile-sweep-inventory-missing: <path> / profile-sweep-count-inventory-missing: <path> /
#     profile-sweep-count-missing: <token> /
#     profile-sweep-count-stale: <token> (printed <p>, expected <e>)
#   profile-sweep-prediction: <field> (no prediction file) / (not a regular file) /
#     (no generated_member array)
#   profile-sweep-unreadable: <path> (not readable)   a pinned prediction or measurement is PRESENT but
#     this process cannot read it; `EXISTS` is a read test, so presence and readability are asked
#     separately and the shape is named rather than collapsed into `missing` (WR-02, 30-REVIEW)
#   profile-sweep-family: <field> (two families: <a>, <b>) / <family> (no fields)
# It prints its own lines, passed through unchanged (I14):
#   -- profile-sweep families=<n> measured=<n> differed=<k>
#   -- profile-sweep-family <family> fields=<n> members=<n> measured=<n> moved=<n>
# The word on the family line is `moved=` and NOT `differed=` on purpose: the sweep line's `differed=`
# counts FAMILIES carrying a moved field, the pass line's `differed=` is Phase 27's ROW count, and one
# spelling never carries two quantities (the `named=`-not-`deferred=` precedent). `fields=`/`members=`
# is the pair that makes a family which LOST a field fail by name instead of shrinking quietly.
# `sweep=` is APPENDED at the tail of the pass line, after `denotation=`: the frozen five-token suffix
# (`class-vocab= deferral-vocab= applicable-vocab= discharge-vocab= denotation=`) does not move and no
# existing token's position changes (A-25-04's rule, honoured by appending rather than inserting). It is
# read from the COMMITTED table, never from the regeneration (W11), so the figure a reader checks is the
# figure the tree holds. The limb is depth-0 only (`PROFILE_SELFTEST_SWEEP=1` is the per-case opt-in,
# the `PROFILE_SELFTEST_RETARGET` precedent), and a child run that does not opt in prints the DECLARED
# `not-asserted` shape, so the merged line's grammar never depends on the depth.
# The generator limb is depth-0 only and adds no selftest case (it is not a case of this step), so it
# moves neither `profile-selftest=` nor any registry count.
# The I14 sentence is printed on its OWN line immediately before the pass line (`-- profile-measured`),
# never merged into it, because it is a statement about what the gate does NOT read and a reader must
# meet it on every run rather than in a record.
# The variant limb prints its own line rather than splicing the pass line, because its figures are a
# per-run MEASUREMENT (I14) and plan 27-04 owns the exit tokens. Its two shapes are
#   -- profile-variant not-asserted canary=<variant-id> (not run: <reason>) covered=<n>/4   (declared)
#   -- profile-variant covered=<n>/4 live=<pin> canary-live=<probe> canary=<variant-id>     (measured)
# and a tree that declares no canary at all prints `-- profile-variant not-asserted canary=none`. A
# `not-run` line is C6's DEBT ROW under D-75 and never a pass, which is why the word is `not-asserted`
# and why the reason travels on the same physical line.
# The generator's own refusal selftest (27-REVIEW M-2/M-3) prints a THIRD line, on its own line like
# the I14 sentence and for the same reason -- a statement about what the gate does NOT run must be met
# on every run:
#   -- profile-variant-generator refused=<n>/2 guard=<1>
# `refused` counts the two named refusals IvsProfileVariant.cmake now makes before it removes or opens
# anything (a FIFO at the base profile, W21; OUT inside data/profiles/ or the tree itself, R10/M-3) and
# `guard` is the liveness half: a real profile must PASS the W21 probe and fail at the NEXT refusal.
# The class segment (plan 26-01, TOOL-13) is spliced from the profile-dependents kind's own stats and
# carries two declared shapes, so ONE grammar covers both:
#   an OPEN ledger  -> classified=open predicted=<n> partition=open class-join=not-asserted
#                      inert-keys=not-asserted
#   a CLOSED ledger -> classified=<n> inert-gated=<n> inert-adjudicated=<n> policy-refused=<n>
#                      measurable=<n> deferred=<n> deferred-named=<n> lookup-rows=<n>
#                      predicted=<n> partition=<sum>/<rows>
#                      class-join=<classified>/<unknown-fields> inert-keys=<n>
# `deferred-named=` and `lookup-rows=` are the retarget limb's TWO exit figures (plan 29-01, EV-10),
# spliced by ONE sed immediately after the class pin's own `deferred=`. They answer different questions
# -- `deferred=0` is the class vocabulary's count of rows classified `deferred`, `deferred-named=19` is
# the number of fields this tree cannot measure, and `lookup-rows=48` is the data-row count of the file
# a retarget reads -- and they are adjacent precisely so none can be read for another. In the
# `open`/`unclosed` states both print `not-asserted`: the declared state, printed and never implied.
# `predicted` is the PIN LIMB's matched-digest count (plan 26-03), taken from
# tools/check/profile-predictions.cmake's value line and spliced in where 26-01 inserted the token,
# so the figure has one carrier. It is compared to this file's `predicted` token in
# data/expected/profile-classes-count.ids, so a prediction file that stops matching its pin is a
# finding and never a silent re-count. The same script prints the falsifier's own line
# (`-- profile-dependents-prediction compared=<c> differed=<k>`, or the DECLARED-open line), which
# this step passes through and does not splice: `compared`/`differed` are Phase 27's exit tokens.
# The prediction limb is gated on the partition's closure (STATE, below), so an open ledger or an
# unclosed partition prints `not-asserted` rather than a second consequence of one defect.
# The two new vocabulary tokens sit BEFORE the three Phase 25 tokens (A-25-04's rule: the frozen exit
# suffix never moves).
# The list above is exactly what the pass line carries, in the same order. The first three tokens are
# the frozen prefix and are a consequence of records.cmake's gate_stat(records) landing before
# hook_finish, so the prefix is never reordered here. Plan 25-02 splices the discharge kind's four
# stats into the MIDDLE, before the three vocabulary tokens (A-25-04), so the frozen exit string
# (`applicable-vocab= discharge-vocab= denotation=`) stays a SUFFIX and every earlier log stays
# readable; the discharge figures sit where a reader of the line meets them after the record counts.
# The in-step selftest's own count sits between the discharge figures and the vocabulary suffix, for
# the same reason: it was added last and the frozen exit string does not move.
LC_ALL=C; export LC_ALL
: "${ROOT:?ROOT is not set}"
: "${CHECK_DIR:?CHECK_DIR is not set}"
# Every scratch tree the in-step selftest builds lives under this one directory, and the EXIT trap
# removes it on every exit path including the `exit 1`s above the selftest loop.
tmp=$(mktemp -d "${TMPDIR:-/tmp}/profile.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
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
cls=$(printf '%s\n' "$vline" | sed -n 's/.*class-vocab=\([0-9][0-9]*\).*/\1/p')
[ -n "$cls" ] || rc=1
def=$(printf '%s\n' "$vline" | sed -n 's/.*deferral-vocab=\([0-9][0-9]*\).*/\1/p')
[ -n "$def" ] || rc=1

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
pd_field_set=
dstats=
dline=
: > "$tmp/measurable.ids"
: > "$tmp/classes.ids"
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
    profile-dependents)
      pstats=$s
      # The measurable set AND the class column, taken from the kind's OWN
      # `field=<id> class=<word>` lines (plan 26-03, extended by plan 29-01): ONE read feeds both
      # files, so the required set and the deferred list's class column can never be a second list
      # that drifts from the classification (T-26-01, T-29-01). Both are empty when the ledger has no
      # row; a field the derivation did not name is `profile-retarget-stale: <field> (no class row)`
      # by name in the retarget limb rather than a silent skip.
      printf '%s\n' "$out" | awk -v meas="$tmp/measurable.ids" -v cls="$tmp/classes.ids" '
        /^-- field=/ && / class=/ {
          l = $0
          sub(/^-- field=/, "", l)
          f = l; sub(/ class=.*$/, "", f)
          c = l; sub(/^.* class=/, "", c)
          print f " " c > cls
          if (c == "measurable") print f > meas
        }'
      # The join's SET sizes, read from the kind's own STATUS twin (26-REVIEW.md H-2). The kind owns
      # the comparison (ledger id set == the profile record's unknown-tagged id set, by list equality)
      # and prints the two set sizes; this step only splices them where the count used to be.
      pd_field_set=$(printf '%s\n' "$out" | sed -n 's/^-- profile-dependents-field-set=//p')
      ;;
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

# ---- the class segment (plan 26-01, TOOL-13) --------------------------------------------------
nunk=$(printf '%s\n' "$kstats" | sed -n 's/.*unknown-fields=\([0-9][0-9]*\).*/\1/p')
[ -n "$nunk" ] || rc=1
# The three declared states, decided HERE from the kind's own figures and handed to the prediction
# limb, so the limb never re-derives the partition it is gated on:
#   open      the dependents pin says `rows 0` -- the kind is not dispatched, so no class counter
#             exists and the segment says `open` rather than printing zeros nothing compared.
#   unclosed  the ledger IS dispatched but the partition does not close: the partition refusal is the
#             finding, and the prediction limb must not report a second consequence of it.
#   closed    the measurable set is real and every limb below is asserted.
csuffix=
psum=
prows=
pstate=unclosed
if [ "$open_rows" = 0 ]; then
  pstate=open
else
  # Strip the kind's FIRST stat, `consulted=<n>/<rows>`: it is informational and has never entered
  # this exit line (LO-04), so a whole-suffix splice would silently prepend it and move the phase's
  # exit string. `records=<n>` is records.cmake's own prefix (the discharge branch strips it the same
  # way), so both are stripped and the rest is spliced by ONE sed, keeping the kind's token order.
  csuffix=$(printf '%s\n' "$pstats" | sed -n 's/^records=[0-9][0-9]* consulted=[0-9][0-9]*\/[0-9][0-9]* //p')
  [ -n "$csuffix" ] || rc=1
  psum=$(printf '%s\n' "$csuffix" | sed -n 's/.*partition=\([0-9][0-9]*\)\/[0-9][0-9]*.*/\1/p')
  prows=$(printf '%s\n' "$csuffix" | sed -n 's/.*partition=[0-9][0-9]*\/\([0-9][0-9]*\).*/\1/p')
  [ -n "$psum" ] || rc=1
  [ -n "$prows" ] || rc=1
  if [ -n "$psum" ] && [ -n "$prows" ] && [ "$psum" = "$prows" ]; then
    pstate=closed
  fi
fi

# ---- the prediction limb (plan 26-03, TOOL-13, TOOL-11's Phase 26 half, A9) --------------------
# The pin limb, the content limb and the falsifier live in one script whose ONE value line carries
# `predictions=<matched>/<n> compared=<c> differed=<k>`. `MEASURABLE` is a file of FIELD IDS (see the
# header of tools/check/profile-predictions.cmake for why feeding the pin's path column would print
# a green-looking `predictions=0/29`).
predicted=0
pout=$(cmake -DROOT="$ROOT" -DCHECK_DIR="$CHECK_DIR" -DSTATE="$pstate" \
  -DMEASURABLE="$tmp/measurable.ids" -P "$CHECK_DIR/profile-predictions.cmake" 2>&1) || rc=1
printf '%s\n' "$pout" | grep -v -e '^predictions='
pline=$(printf '%s\n' "$pout" | grep -e '^predictions=' | tail -n 1)
[ -n "$pline" ] || rc=1
if [ "$pstate" = closed ]; then
  predicted=$(printf '%s\n' "$pline" | sed -n 's/^predictions=\([0-9][0-9]*\)\/[0-9][0-9]*.*/\1/p')
  [ -n "$predicted" ] || { predicted=0; rc=1; }
  # Parsed and guarded, never spliced: `compared`/`differed` are Phase 27's exit tokens (I14).
  pcompared=$(printf '%s\n' "$pline" | sed -n 's/.*compared=\([0-9][0-9]*\).*/\1/p')
  [ -n "$pcompared" ] || rc=1
  pdiffered=$(printf '%s\n' "$pline" | sed -n 's/.*differed=\([0-9][0-9]*\).*/\1/p')
  [ -n "$pdiffered" ] || rc=1
  # The pin's own `predicted` figure, one awk read (the shape this step already uses for the open
  # pin's `rows`): the carrier moved from a file count to the pin limb's matched count, so the pin
  # must carry the same figure or the two have diverged.
  pin_pred=$(awk '!/^#/ && NF && $1 == "predicted" { print $2; exit }' \
    "$ROOT/data/expected/profile-classes-count.ids" 2> /dev/null)
  # An ABSENT pin figure is a refusal, not a skip (26-REVIEW.md M-2): `grep -v '^predicted '` on the
  # pin used to silence this comparison while `predicted=29` still printed. The kind's required-token
  # list names `predicted` too, so both halves refuse a deleted line by name.
  if [ -z "$pin_pred" ]; then
    printf -- '-- FAIL profile-classes-count-missing: predicted\n'
    rc=1
  elif [ "$predicted" != "$pin_pred" ]; then
    printf -- '-- FAIL profile-classes-count-stale: predicted (printed %s, expected %s)\n' \
      "$predicted" "$pin_pred"
    rc=1
  fi
fi

# ---- the retarget limb (plan 29-01, EV-10, W18, W23, I13) --------------------------------------
# One script, ONE value line (`lookup-rows=<n> deferred-named=<n> reversal-words=<n>`), one
# `-- profile-retarget` measurement line and seven named refusal tokens (see the header of
# tools/check/profile-retarget.cmake). It GENERATES the 48-row lookup and the 19-row deferred list from
# the ledger on every run and compares them to the committed files, so a hand-edited row is a red gate
# and not an update (C7). `CLASSES` is the file derived just above, so the class column is the kind's
# derivation and never a second one.
#
# Depth-0 only, and `PROFILE_SELFTEST_RETARGET=1` is the ONE per-case opt-in -- the
# `PROFILE_SELFTEST_GENERATOR` precedent and for the same reason: 57 child runs would each pay a cmake
# start for a limb that is a gate, not a fixture. A child run that does not opt in prints the DECLARED
# `not-asserted` shape, so the merged line's grammar never depends on the depth.
#
# The two figures are SPLICED immediately after the class pin's `deferred=` (below) and the
# measurement line is PASSED THROUGH unchanged (I14: a per-run measurement is printed, never implied).
# Every parsed figure is guarded with `[ -n ]`, so a renamed token is exit 1 and never an empty
# comparison that reads as agreement (T-29-03).
dn=not-asserted
lr=not-asserted
if [ "${PROFILE_SELFTEST_DEPTH:-0}" -lt 1 ] || [ "${PROFILE_SELFTEST_RETARGET:-0}" = 1 ]; then
  rout=$(cmake -DROOT="$ROOT" -DCHECK_DIR="$CHECK_DIR" -DSTATE="$pstate" \
    -DCLASSES="$tmp/classes.ids" -P "$CHECK_DIR/profile-retarget.cmake" 2>&1) || rc=1
  printf '%s\n' "$rout" | grep -v -e '^lookup-rows='
  rline=$(printf '%s\n' "$rout" | grep -e '^lookup-rows=' | tail -n 1)
  [ -n "$rline" ] || rc=1
  if [ "$pstate" = closed ]; then
    lr=$(printf '%s\n' "$rline" | sed -n 's/^lookup-rows=\([0-9][0-9]*\).*/\1/p')
    [ -n "$lr" ] || { lr=not-asserted; rc=1; }
    dn=$(printf '%s\n' "$rline" | sed -n 's/.*deferred-named=\([0-9][0-9]*\).*/\1/p')
    [ -n "$dn" ] || { dn=not-asserted; rc=1; }
  fi
fi

# ---- the separability sweep limb (plan 30-01, TOOL-14, D-76, W11, W19, W23) --------------------
# One script, ONE value line (`sweep=<n> families=<n> measured=<n> differed=<n>`), one
# `-- profile-sweep` summary line plus one `-- profile-sweep-family` line per family, and seven named
# refusal tokens (see the header of tools/check/profile-sweep.cmake). It READS this tree's committed
# census -- the kind's measurable set, the 29 committed predictions and the 29 committed measurements --
# by FAMILY and regenerates the table on every run, so a hand-edited row is a red gate and not an
# update. No generator runs, no probe is built: TOOL-14's claim is separability, and a second census
# would be a second measurement rather than a reading of the one this tree carries (D-75).
#
# `sweep=` on the pass line is read from the COMMITTED table and never from the regeneration (W11): the
# regeneration is what the compare used, so reading the figure from it would let the number agree with
# itself (T-30-03). The three figures on the sweep line are parsed and guarded with `[ -n ]` and are NOT
# spliced -- `families`/`measured`/`differed` are the limb's own measurement (I14), and a renamed token
# is exit 1 rather than an empty comparison.
#
# Depth-0 only, with `PROFILE_SELFTEST_SWEEP=1` as the ONE per-case opt-in -- the
# `PROFILE_SELFTEST_RETARGET` precedent and for the same reason: 66 child runs must not each pay a
# `cmake -P` start for a limb that is a gate, not a fixture. A child run that does not opt in prints the
# DECLARED `not-asserted` shape, so the merged line's grammar never depends on the depth.
sw=not-asserted
if [ "${PROFILE_SELFTEST_DEPTH:-0}" -lt 1 ] || [ "${PROFILE_SELFTEST_SWEEP:-0}" = 1 ]; then
  sout=$(cmake -DROOT="$ROOT" -DCHECK_DIR="$CHECK_DIR" -DSTATE="$pstate" \
    -DCLASSES="$tmp/classes.ids" -P "$CHECK_DIR/profile-sweep.cmake" 2>&1) || rc=1
  printf '%s\n' "$sout" | grep -v -e '^sweep='
  sline=$(printf '%s\n' "$sout" | grep -e '^sweep=' | tail -n 1)
  [ -n "$sline" ] || rc=1
  if [ "$pstate" = closed ]; then
    sw_fam=$(printf '%s\n' "$sline" | sed -n 's/.*families=\([0-9][0-9]*\).*/\1/p')
    [ -n "$sw_fam" ] || rc=1
    sw_meas=$(printf '%s\n' "$sline" | sed -n 's/.*measured=\([0-9][0-9]*\).*/\1/p')
    [ -n "$sw_meas" ] || rc=1
    sw_dif=$(printf '%s\n' "$sline" | sed -n 's/.*differed=\([0-9][0-9]*\).*/\1/p')
    [ -n "$sw_dif" ] || rc=1
    # The COMMITTED table's data-row count, read from the file a reader can open (W11).
    sw=$(awk '!/^#/ && NF' "$ROOT/data/expected/profile-sweep.ids" 2> /dev/null | wc -l | tr -d ' ')
    [ -n "$sw" ] || { sw=not-asserted; rc=1; }
  fi
fi

if [ "$pstate" = open ]; then
  clsseg="classified=open predicted=$predicted partition=open deferred-named=$dn lookup-rows=$lr"
else
  # ONE sed, two expressions: the class pin's `deferred=<n>` gains its two neighbours and `predicted=`
  # keeps its own insertion point, so the frozen exit suffix never moves (A-25-04) and the two figures
  # land adjacent to `deferred=0` -- the whole reason they cannot be read for each other.
  clsseg=$(printf '%s\n' "$csuffix" | sed -e "s/ deferred=\([0-9][0-9]*\)/ deferred=\1 deferred-named=$dn lookup-rows=$lr/" \
    -e "s/ partition=/ predicted=$predicted partition=/")
  # The join: two counters from TWO files (the ledger's classification and the profile record's own
  # unknown-tag count), so the denominator has a different source from the numerator. Asserted only
  # when the partition closed; otherwise the skip is printed by name.
  # The join is a SET comparison and the kind owns it (26-REVIEW.md H-2): `classified` against
  # `unknown-fields` was a COUNT join, so a same-size substitution of a ledger id -- a field rename
  # whose ledger follow-up was missed -- stayed green. The kind compares the ledger's id set to the
  # profile record's `unknown-default-chosen` id set by list equality and prints the two SET SIZES;
  # this token carries that figure. `nunk` above stays parsed and guarded so a renamed profile-kind
  # stat is still a failure rather than an empty comparison.
  if [ "$pstate" = closed ] && [ -n "$pd_field_set" ]; then
    clsseg="$clsseg class-join=$pd_field_set"
  else
    clsseg="$clsseg class-join=not-asserted"
  fi
fi

[ "$rc" -eq 0 ] || exit 1

# ---- the variant limb (plan 27-02, TOOL-11's gate half, W20.1, W21, W23, C6/D-75) --------------
# What it is: the canary's DECLARED state, the two-substrate `covered` figure, the run path's refusals,
# the recomputed `live` count pin and the deviation count pin -- in that order, before the harness runs
# so a refusal is printed even when a case is slow.
#
# Why the state is a committed DECLARATION and never a measurement: D-75 measured the canary at 4.12
# hosted cpu-s against the 1.94 of room the 5.6 ceiling leaves and took C6's pre-committed debt row, so
# the gate must not pay that 4.12. The file says `not-run`, this limb obeys it and prints the debt row
# with its reason as `not-asserted`, and it refuses NOTHING about the canary in that state. A blank or
# unknown state is refused by name, because a blank is a refusal and never agreement (W23).
#
# Every path here is $ROOT-relative and never cwd-relative: run-controls.sh:run_step keeps the CALLER's
# cwd and only sets ROOT=<tree>, and the harness runs its child as `ROOT=$_t sh steps/profile.sh`, so a
# bare `data/expected/...` would read the real tree while ROOT pointed at a scratch one. On the real
# tree ROOT=$PWD, so `$ROOT/build/dev/...` is byte-for-byte the path the builds use.
pv_state=none
pv_covered=not-asserted
pv_live=not-asserted
# The live inventory's row count, initialised here so the LOG limb below can read it even on a path
# where limb (d) refused before assigning it: a tree whose live pin is absent has no live row, and the
# log limb must not read an unset variable as "this tree claims measurements".
pv_rows=0
pv_canary_live=not-asserted
pv_canary_field=
pv_canary_vid=
pv_canary_reason=
pv_manifest=data/expected/profile-variant-canary.ids
pv_live_inv=data/expected/profile-live.ids
pv_live_cnt=data/expected/profile-live-count.ids
pv_dev_pin=data/expected/profile-deviations.ids

# (a) the manifest's declared state. Stat before open (W21): an absent path and a non-regular entry are
# two different refusals by name, never one skip.
if [ ! -e "$ROOT/$pv_manifest" ]; then
  printf -- '-- FAIL profile-variant-canary: %s (missing)\n' "$pv_manifest"
  rc=1
elif [ ! -f "$ROOT/$pv_manifest" ]; then
  printf -- '-- FAIL profile-variant-canary: %s (not a regular file)\n' "$pv_manifest"
  rc=1
else
  pv_n=$(awk '!/^#/ && NF' "$ROOT/$pv_manifest" | wc -l | tr -d ' ')
  if [ "$pv_n" -eq 0 ]; then
    # A tree that declares no canary at all is a STATE, not a blank (W23). It refuses nothing, and it
    # short-circuits every probe path below: no state read, no base-include read, no pin-row lookup, no
    # probe. That is what keeps the toy tree and every scratch tree that planted a header-only manifest
    # from refusing for a reason none of them means to test.
    printf -- '-- profile-variant not-asserted canary=none\n'
    pv_state=none
  elif [ "$pv_n" -gt 1 ]; then
    printf -- '-- FAIL profile-variant-canary: %s fields (the canary is one)\n' "$pv_n"
    rc=1
  else
    pv_line=$(awk '!/^#/ && NF' "$ROOT/$pv_manifest" | sed -n 1p)
    pv_nf=$(printf '%s\n' "$pv_line" | awk '{ print NF }')
    if [ "$pv_nf" -eq 3 ]; then
      pv_canary_field=$(printf '%s\n' "$pv_line" | awk '{ print $1 }')
      pv_canary_vid=$(printf '%s\n' "$pv_line" | awk '{ print $2 }')
      pv_decl=$(printf '%s\n' "$pv_line" | awk '{ print $3 }')
      if [ "$pv_decl" != run ] && [ "$pv_decl" != not-run ]; then
        printf -- '-- FAIL profile-variant-canary-state: %s/%s\n' "$pv_canary_field" "$pv_decl"
        rc=1
      else
        pv_state=$pv_decl
      fi
    elif [ "$pv_nf" -eq 2 ] && printf '%s\n' "$pv_line" | grep -q '[[:blank:]]$'; then
      # Three columns with the last one EMPTY is invisible to awk's whitespace split, so it is detected
      # by the line's own trailing blank. It is the case W23 exists for: a blank is a refusal.
      pv_canary_field=$(printf '%s\n' "$pv_line" | awk '{ print $1 }')
      printf -- '-- FAIL profile-variant-canary-state: %s/(blank)\n' "$pv_canary_field"
      rc=1
    else
      printf -- "-- FAIL profile-variant-canary: %s (not '<field> <variant-id> <run|not-run>')\n" "$pv_line"
      rc=1
    fi
  fi
fi

# (b) the declared-not-run branch: the debt row, printed with its reason, and a REAL two-substrate
# `covered` read from the four base includes so the figure can still fail in this state.
if [ "$pv_state" = not-run ]; then
  pv_canary_reason=$(awk '/^#[[:blank:]]*reason:/ { sub(/^#[[:blank:]]*reason:[[:blank:]]*/, ""); print; exit }' \
    "$ROOT/$pv_manifest")
  if [ -z "$pv_canary_reason" ]; then
    printf -- '-- FAIL profile-variant-canary-reason: %s (absent)\n' "$pv_canary_field"
    rc=1
  fi
  # The base root's own profile glob, stat-ed entry by entry so a non-regular `.json` is a refusal by
  # name and never a silent count (W21).
  pv_glob=0
  for pv_pf in "$ROOT"/data/profiles/*.json; do
    [ -e "$pv_pf" ] || continue
    if [ ! -f "$pv_pf" ]; then
      printf -- '-- FAIL profile-variant-covered: data/profiles/%s (not a regular file)\n' "${pv_pf##*/}"
      rc=1
    else
      pv_glob=$((pv_glob + 1))
    fi
  done
  pv_matched=0
  pv_inc_ok=1
  for pv_pair in profiles:MM psg_params:PSG ctrl_lines:CTRL stic_params:STIC; do
    pv_inc="build/dev/core/gen/ivs_${pv_pair%%:*}.inc"
    pv_macro="IVS_${pv_pair##*:}_PROFILE_COUNT"
    if [ ! -e "$ROOT/$pv_inc" ] || [ ! -f "$ROOT/$pv_inc" ]; then
      printf -- '-- FAIL profile-variant-covered-include: %s (missing)\n' "$pv_inc"
      rc=1
      pv_inc_ok=0
      continue
    fi
    pv_cnt=$(sed -n "s/^#define ${pv_macro} \([0-9][0-9]*\)u.*/\1/p" "$ROOT/$pv_inc" | sed -n 1p)
    if [ -z "$pv_cnt" ]; then
      printf -- '-- FAIL profile-variant-covered-include: %s (missing)\n' "$pv_inc"
      rc=1
      pv_inc_ok=0
      continue
    fi
    if [ "$pv_cnt" -eq "$pv_glob" ]; then
      pv_matched=$((pv_matched + 1))
    fi
  done
  pv_covered="$pv_matched/4"
  if [ "$pv_inc_ok" -eq 1 ] && [ "$pv_matched" -ne 4 ]; then
    # NOT vacuous on a healthy base tree: its failure mode is a STALE generated include -- a root whose
    # glob count moved after the include was generated -- which reads 3/4 (or 0/4) here and refuses.
    printf -- '-- FAIL profile-variant-covered: %s\n' "$pv_covered"
    rc=1
  fi
  if [ -n "$pv_canary_reason" ]; then
    printf -- '-- profile-variant not-asserted canary=%s (not run: %s) covered=%s\n' \
      "$pv_canary_vid" "$pv_canary_reason" "$pv_covered"
  fi
fi

# (c) the run branch. Unreachable on this tree while the manifest declares `not-run` (D-75), and kept
# live and falsifiable by the two in-step cases, which plant their OWN `run` manifest in their own
# scratch tree -- that is the whole reason they exist.
if [ "$pv_state" = run ]; then
  pv_member=
  pv_pinlive=
  if [ -f "$ROOT/$pv_live_inv" ]; then
    pv_pinrow=$(awk -v f="$pv_canary_field" '!/^#/ && NF && $1 == f { print; exit }' "$ROOT/$pv_live_inv")
    if [ -n "$pv_pinrow" ]; then
      pv_member=$(printf '%s\n' "$pv_pinrow" | awk '{ print $3 }')
      pv_pinlive=$(printf '%s\n' "$pv_pinrow" | awk '{ print $4 }')
    fi
  fi
  if [ -z "$pv_member" ]; then
    printf -- '-- FAIL profile-variant-member-absent: %s/%s\n' "$pv_canary_field" "$pv_member"
    rc=1
  else
    pv_probe="build/dev/tests/ivs_pv_probe_canary"
    if [ ! -f "$ROOT/$pv_probe" ] || [ ! -x "$ROOT/$pv_probe" ]; then
      printf -- '-- FAIL profile-variant-not-live: %s (probe absent)\n' "$pv_canary_vid"
      rc=1
    else
      # The base profile id is derived from the variant id and refused by name when the separator is
      # absent, because `${vid%%-variant-*}` returns the id UNCHANGED in that case and a probe run on
      # the variant as its own base would report `live=0` for the right answer for the wrong reason.
      pv_base="${pv_canary_vid%%-variant-*}"
      if [ -z "$pv_base" ] || [ "$pv_base" = "$pv_canary_vid" ]; then
        printf -- '-- FAIL profile-variant-canary-base: %s\n' "$pv_canary_vid"
        rc=1
      else
        pv_probe_out=$("$ROOT/$pv_probe" "$pv_canary_vid" "$pv_base" \
          "$ROOT/build/dev/profile-variant/canary" "$ROOT/build/dev/core/gen" 2>&1)
        pv_probe_rc=$?
        printf '%s\n' "$pv_probe_out"
        pv_probe_covered=$(printf '%s\n' "$pv_probe_out" | \
          sed -n 's/.*covered=\([0-9][0-9]*\)\/4.*/\1/p' | sed -n 1p)
        pv_probe_row=$(printf '%s\n' "$pv_probe_out" | \
          awk -v k="field=$pv_canary_field" '$1 == k { print; exit }')
        pv_probe_live=$(printf '%s\n' "$pv_probe_row" | \
          awk '{ for (i = 1; i <= NF; i++) if ($i ~ /^live=/) { sub(/^live=/, "", $i); print $i; exit } }')
        if [ "$pv_probe_rc" -ne 0 ] || [ -z "$pv_probe_covered" ]; then
          printf -- '-- FAIL profile-variant-not-live: %s (probe failed)\n' "$pv_canary_vid"
          rc=1
        fi
        if [ -n "$pv_probe_covered" ] && [ "$pv_probe_covered" != 4 ]; then
          printf -- '-- FAIL profile-variant-covered: %s/4\n' "$pv_probe_covered"
          rc=1
        fi
        if [ -z "$pv_probe_row" ]; then
          printf -- '-- FAIL profile-variant-member-absent: %s/%s\n' "$pv_canary_field" "$pv_member"
          rc=1
        elif [ -z "$pv_probe_live" ]; then
          # A row whose `live=` token is ABSENT is a refusal, never agreement (W23, 27-REVIEW H-3).
          # The comparison below used to be guarded by `[ -n "$pv_probe_live" ]`, so a probe row with
          # no `live=` at all short-circuited the very comparison `profile-variant-not-live` exists
          # for and the run continued with `canary-live=not-asserted` beside a green pass line
          # (measured: `canary=run live=29` at rc 0 with nothing compared). A blank is not a pass.
          printf -- '-- FAIL profile-variant-not-live: %s/%s (no live token)\n' \
            "$pv_canary_vid" "$pv_member"
          rc=1
        elif [ "$pv_probe_live" != "$pv_pinlive" ]; then
          # The pin said the mutation would be found; the probe says it was not. The mutation is not in
          # the generated table, so the row is not a measurement of this variant.
          printf -- '-- FAIL profile-variant-not-live: %s/%s\n' "$pv_canary_vid" "$pv_member"
          rc=1
        fi
        # 27-REVIEW L-5: `${x:-not-asserted}/4` produced the token `not-asserted/4`, which neither of
        # the header's two documented shapes is. The figure is absent only on a path that has already
        # set rc=1, so this is the printed shape and not a verdict -- `not-asserted` with no `/4`.
        if [ -n "$pv_probe_covered" ]; then
          pv_covered="$pv_probe_covered/4"
        else
          pv_covered=not-asserted
        fi
        pv_canary_live=${pv_probe_live:-not-asserted}
        printf -- '-- profile-variant covered=%s live=%s canary-live=%s canary=%s\n' \
          "$pv_covered" "$pv_pinlive" "$pv_canary_live" "$pv_canary_vid"
      fi
    fi
  fi
fi

# (d) the live count pin, recomputed from its own file in BOTH declared states. 27-04's exit reads
# `live=` from this pin, so a pin nothing recomputes would be a count read from nothing (T-27-12). It is
# deliberately NOT the canary's pin-row lookup: the `not-run` branch never looks up that row, so the two
# questions stay two limbs and the declared state cannot be laundered into a pass.
if [ ! -e "$ROOT/$pv_live_inv" ]; then
  printf -- '-- FAIL profile-live-inventory-missing: %s\n' "$pv_live_inv"
  rc=1
elif [ ! -f "$ROOT/$pv_live_inv" ]; then
  printf -- '-- FAIL profile-live-inventory-missing: %s\n' "$pv_live_inv"
  rc=1
elif [ ! -e "$ROOT/$pv_live_cnt" ] || [ ! -f "$ROOT/$pv_live_cnt" ]; then
  printf -- '-- FAIL profile-live-inventory-missing: %s\n' "$pv_live_cnt"
  rc=1
else
  pv_rows=$(awk '!/^#/ && NF' "$ROOT/$pv_live_inv" | wc -l | tr -d ' ')
  pv_lives=$(awk '!/^#/ && NF && $4 == 1' "$ROOT/$pv_live_inv" | wc -l | tr -d ' ')
  pv_pin_rows=$(awk '!/^#/ && NF && $1 == "rows" { print $2; exit }' "$ROOT/$pv_live_cnt")
  pv_pin_live=$(awk '!/^#/ && NF && $1 == "live" { print $2; exit }' "$ROOT/$pv_live_cnt")
  if [ -z "$pv_pin_rows" ] || [ -z "$pv_pin_live" ]; then
    printf -- '-- FAIL profile-live-inventory-missing: %s\n' "$pv_live_cnt"
    rc=1
  else
    if [ "$pv_rows" != "$pv_pin_rows" ]; then
      printf -- '-- FAIL profile-live-count-stale: rows (printed %s, expected %s)\n' \
        "$pv_rows" "$pv_pin_rows"
      rc=1
    fi
    if [ "$pv_lives" != "$pv_pin_live" ]; then
      printf -- '-- FAIL profile-live-count-stale: live (printed %s, expected %s)\n' \
        "$pv_lives" "$pv_pin_live"
      rc=1
    fi
    pv_live="$pv_lives"
  fi
fi

# (e) the deviation limb: the falsifier's own `differed` against the recorded figure, in BOTH
# directions, so an unrecorded `differ=1` is a refusal and a phantom recorded deviation is too
# (W19/A10). Silent when the prediction limb did not run (an open ledger prints no `differed`).
if [ ! -e "$ROOT/$pv_dev_pin" ] || [ ! -f "$ROOT/$pv_dev_pin" ]; then
  printf -- '-- FAIL profile-deviations-stale: no pin\n'
  rc=1
else
  pv_dev_rows=$(awk '!/^#/ && NF && $1 == "rows" { print $2; exit }' "$ROOT/$pv_dev_pin")
  if [ -z "$pv_dev_rows" ]; then
    printf -- '-- FAIL profile-deviations-stale: no pin\n'
    rc=1
  elif [ -n "${pdiffered:-}" ] && [ "$pdiffered" != "$pv_dev_rows" ]; then
    printf -- '-- FAIL profile-deviations-stale: differed (printed %s, expected %s)\n' \
      "$pdiffered" "$pv_dev_rows"
    rc=1
  fi
fi

# ---- the measured limb (plan 27-04, I14, TOOL-11's gate half, W11, W21) ------------------------
# The exit splices SIX figures. Four are the VARIANT limb's own exports -- never re-derived here and
# never a literal, because each answers a question this limb has no business re-asking (T-27-22):
# `covered` is the two-substrate figure computed in the tree's DECLARED state, `live` is the count pin
# limb (d) recomputes in BOTH states, `canary` is the manifest's DECLARED state itself (`run` /
# `not-run` / `none`), and `canary-live` (the probe's runtime row, `not-asserted` in the `not-run`
# state) travels on the variant limb's own line, never on this one. Two sources for two questions.
x_covered=$pv_covered
x_live=$pv_live
x_canary=$pv_state
# SHAPE checks, not presence checks (27-REVIEW L-1): all three sources are initialised to non-empty
# literals and every assignment site keeps them non-empty, so `[ -n "$x_..." ]` could never be false --
# three dead guards that read as a shape check and were not one. These refuse a malformed splice, which
# is the failure the presence checks were reaching for.
case $x_covered in not-asserted | [0-9]*/4) ;; *) rc=1 ;; esac
case $x_live in not-asserted | [0-9]*) ;; *) rc=1 ;; esac
case $x_canary in run | not-run | none) ;; *) rc=1 ;; esac

# `measured` is a SET INTERSECTION and `unmeasured` its complement in the SAME set, both taken from
# files: the measurable set the profile-dependents kind derived (the `field=<id> class=measurable`
# lines, already on disk as $tmp/measurable.ids for the prediction limb -- ONE derivation, so the two
# figures cannot drift), and the `field` cell of every regular file under data/profiles/measurements/.
# `measured + unmeasured = measurable` closes on the line, which is what stops `measured=29` from being
# a restatement of the falsifier's `compared=31`.
#
# The `field` cell is read by `string(JSON)`, the SAME parser the falsifier uses, in ONE cmake start for
# the whole directory (27-REVIEW M-1). A line-anchored `sed` was a second parser for one question and
# diverged both ways: it refused a one-line document the falsifier accepted (`-- FAIL
# profile-measured-entry: ... (no field)` on a file the falsifier counted), and `sed -n 1p` took the
# FIRST `"field"` anywhere in the file, so a document whose `rows` came first would have been
# attributed to a ROW's field and `measured` would have counted a field the falsifier never measured --
# silently, with nothing refusing. The reader also stats before it opens (W21): `IS_DIRECTORY` plus
# `file(SIZE)`, so a FIFO is a named refusal in under a second and never a hang.
#
# The three refusals below it are UNREACHABLE BY CONSTRUCTION and are kept as defence in depth, not
# counted as checks (27-REVIEW M-6): `profile-measured-directory` cannot fire because the falsifier's
# own `file(GLOB)` over the same path is empty for a non-directory, so `profile-dependents-compared-zero`
# refuses and the `[ "$rc" -eq 0 ] || exit 1` above ends the run first (measured); `(not a regular
# file)` cannot fire for the same reason (the falsifier refuses the entry itself by name first, measured
# with a subdirectory). Both are kept because deleting them would turn a future reordering into a
# silent agreement (0 measured, or a FIFO opened), and neither is registered as a check in
# data/expected/important-gates.ids. The third, `profile-measured-exceeds`, is DELETED: the membership
# `grep -qxF` below already forces `measured` to be a subset of the measurable set, so the complement
# cannot go negative and the refusal was arithmetic that could not happen. The two conditions the
# falsifier owns are named here so a reader meets them, not so they count as checks.
x_measured=not-asserted
x_unmeasured=not-asserted
x_differed=not-asserted
x_of=not-asserted
if [ "$pstate" = closed ]; then
  # The falsifier's own figure, spliced and never recomputed: limb (e) has already compared it to the
  # deviation pin in BOTH directions, so a second comparison here would be a second mechanism for one
  # question (W19/A10).
  x_differed=${pdiffered:-}
  [ -n "$x_differed" ] || { x_differed=not-asserted; rc=1; }
  # `of=` is the profile kind's own `unknown-fields` figure -- the partition's denominator -- parsed and
  # guarded above into $nunk. It is `not-asserted` in the declared-open state because an unclosed
  # partition has no denominator to divide, and printing 48 there would assert a partition that did not
  # close.
  x_of=$nunk
  x_msize=$(awk 'NF' "$tmp/measurable.ids" | sort -u | wc -l | tr -d ' ')
  [ -n "$x_msize" ] || rc=1
  x_mdir=data/profiles/measurements
  : > "$tmp/measured.fields"
  # The ROWS, for the log limb's row->log join (Nyquist V-1): `field<TAB>id<TAB>observed` per row,
  # written by the SAME cmake start and the same `string(JSON)` parser that reads the `field` cell, so
  # the join cannot become a second parser for one question (the defect 27-REVIEW M-1 fixed). A row
  # whose id or observed is absent is left to the falsifier's own `(row <i> shape)` refusal, which
  # fires first; nothing here re-refuses it.
  : > "$tmp/mrows.tsv"
  if [ ! -e "$ROOT/$x_mdir" ]; then
    # No measurement directory is ZERO measured rows, not a refusal: the toy tree and every scratch
    # tree carrying no census is in exactly this state, and `unmeasured` then equals the whole
    # measurable set -- a figure that says so out loud rather than a skip.
    x_measured=0
  elif [ ! -d "$ROOT/$x_mdir" ]; then
    printf -- '-- FAIL profile-measured-directory: %s (not a directory)\n' "$x_mdir"
    rc=1
  else
    # ONE reader of the directory: the parser, the stat-before-open and the classification travel in
    # one cmake script (see the header above), and this shell only turns its lines into tokens.
    cat > "$tmp/measured-fields.cmake" <<'CM'
cmake_minimum_required(VERSION 3.25)
file(GLOB cands "${DIR}/*")
foreach(c IN LISTS cands)
  if(IS_DIRECTORY "${c}")
    message(STATUS "mf\t${c}\tnonregular")
    continue()
  endif()
  file(SIZE "${c}" sz)
  if(NOT sz GREATER 0)
    message(STATUS "mf\t${c}\tnonregular")
    continue()
  endif()
  file(READ "${c}" doc)
  set(f "")
  string(JSON f ERROR_VARIABLE ferr GET "${doc}" field)
  if(ferr OR f STREQUAL "")
    message(STATUS "mf\t${c}\tnofield")
    continue()
  endif()
  message(STATUS "mf\t${c}\t${f}")
  # The document's rows, for the log limb (Nyquist V-1). One parser for the whole directory.
  set(nrows "")
  string(JSON nrows ERROR_VARIABLE nrowerr LENGTH "${doc}" rows)
  if(NOT nrowerr)
    set(ri 0)
    while(ri LESS nrows)
      set(rid "")
      set(robs "")
      string(JSON rid ERROR_VARIABLE riderr GET "${doc}" rows ${ri} id)
      string(JSON robs ERROR_VARIABLE roberr GET "${doc}" rows ${ri} observed)
      if(NOT riderr AND NOT roberr)
        message(STATUS "mrow\t${f}\t${rid}\t${robs}")
      endif()
      math(EXPR ri "${ri} + 1")
    endwhile()
  endif()
endforeach()
CM
    x_mout=$(cmake -DDIR="$ROOT/$x_mdir" -P "$tmp/measured-fields.cmake" 2>&1) || rc=1
    printf '%s\n' "$x_mout" | awk -F'\t' '$1 == "-- mf" { print $2 "\t" $3 }' > "$tmp/measured.tsv"
    printf '%s\n' "$x_mout" | awk -F'\t' '$1 == "-- mrow" { print $2 "\t" $3 "\t" $4 }' \
      > "$tmp/mrows.tsv"
    while IFS="$(printf '\t')" read -r x_mf x_field; do
      [ -n "$x_mf" ] || continue
      case $x_field in
        nonregular)
          # W21: stat before open, and a non-regular entry is refused BY NAME and never counted.
          printf -- '-- FAIL profile-measured-entry: %s (not a regular file)\n' "$x_mdir/${x_mf##*/}"
          rc=1 ;;
        nofield)
          printf -- '-- FAIL profile-measured-entry: %s (no field)\n' "$x_mdir/${x_mf##*/}"
          rc=1 ;;
        *)
          if grep -qxF -e "$x_field" "$tmp/measurable.ids"; then
            printf '%s\n' "$x_field" >> "$tmp/measured.fields"
          else
            # Counted by NEITHER figure (T-27-20): the complement is taken in the measurable set, so a
            # row for a field the classification does not call measurable can only be an orphan --
            # printed, so it is visible, and never folded into `measured` to make the arithmetic look
            # closed.
            printf -- '-- profile-measured-extra: %s (not in the measurable set)\n' "$x_field"
          fi ;;
      esac
    done < "$tmp/measured.tsv"
    x_measured=$(sort -u "$tmp/measured.fields" | awk 'NF' | wc -l | tr -d ' ')
    [ -n "$x_measured" ] || rc=1
  fi
  if [ -n "$x_measured" ] && [ -n "$x_msize" ]; then
    x_unmeasured=$((x_msize - x_measured))
  fi
fi

# ---- the log limb (Nyquist audit V-1/V-2/V-3: the evidence substrate, W21, W11, I14) ------------
# WHAT IT IS FOR. Every committed measurement row's `observed` token equals its frozen prediction's
# `observable_expected` (29/29, measured), so at gate time a tree of 29 hand-typed rows and no logs was
# INDISTINGUISHABLE from the phase's deliverable: the audit deleted all 29 logs and the gate stayed
# green with every exit token unchanged (27-VALIDATION.md T1). This limb reads the 29 raw probe logs on
# EVERY run, pins them by digest, joins them to the pin, the manifest and the measurement rows, and
# recomputes the `live` inventory from the logs themselves -- so `live=29` stops being a
# self-consistent pair with data/expected/profile-live-count.ids (the audit's T11: flip one pin cell to
# `live 0` with the count pin at 28 and the old gate printed `live=28` at rc 0).
# COST, measured on this tree: the one hasher start over the 29 logs 0.007 s, the log read 0.009 s, the
# join 0.005 s -- 0.021 s of work, plus 29 builtin `[ -f ]` stats and no new process per log. The whole
# step's depth-1 wall time (which also carries the measured limb's new per-row reads) moved 0.94 s to
# 1.00 s over five alternating runs, against the 1.81 hosted cpu-s D-75 left under the ceiling. No new
# step (`steps=38`), no new control directory (`controls=420`).
# W21: every path is stat-ed BEFORE it is opened, and only regular files reach the hasher, because
# `cmake -E sha256sum` and any content read BLOCK on a FIFO. A non-regular entry is refused by name.
# THE DECLARED STATE is keyed on the tree's OWN substrates (the live pin, the log pin, the measurement
# rows) and never on this file's absence, so deleting the pin on the real tree cannot reach it: the
# real tree's live pin claims 29 rows, which arms the limb whatever the pin file says.
pv_logs_dir=data/expected/profile-measurement-logs
pv_logs_inv=data/expected/profile-measurement-logs.ids
# ONE tab, not one `printf` per loop iteration: the two 29-row loops below would otherwise pay 58
# command substitutions for the same byte on every run.
l_tab=$(printf '\t')
l_files=0
l_rows=0
l_live=0
if [ "${pv_rows:-0}" -eq 0 ] && [ ! -e "$ROOT/$pv_logs_inv" ] && [ ! -s "$tmp/mrows.tsv" ]; then
  printf -- '-- profile-logs not-asserted (this tree pins no live row and carries no measurement)\n'
else
  # (a) the pin itself: stat before read (W21), and an absent, non-regular or rowless pin is a named
  # refusal -- never an empty comparison that reads as agreement (W23).
  : > "$tmp/logs.inv"
  if [ ! -e "$ROOT/$pv_logs_inv" ]; then
    printf -- '-- FAIL profile-logs-inventory-missing: %s\n' "$pv_logs_inv"
    rc=1
  elif [ ! -f "$ROOT/$pv_logs_inv" ]; then
    printf -- '-- FAIL profile-logs-inventory-missing: %s (not a regular file)\n' "$pv_logs_inv"
    rc=1
  else
    awk '!/^#/ && NF >= 2 { print $1 "\t" $2 }' "$ROOT/$pv_logs_inv" > "$tmp/logs.inv"
    if [ ! -s "$tmp/logs.inv" ]; then
      printf -- '-- FAIL profile-logs-inventory-missing: %s (no row)\n' "$pv_logs_inv"
      rc=1
    fi
  fi
  # (b) every PINNED log: absent and non-regular are two refusals BY NAME (W21), and only the regular
  # ones are collected -- for the hasher, the awk read and the join alike.
  : > "$tmp/logs.rel"
  : > "$tmp/logs.abs"
  : > "$tmp/logs.want"
  while IFS="$l_tab" read -r l_p l_h; do
    [ -n "$l_p" ] || continue
    if [ ! -e "$ROOT/$l_p" ]; then
      printf -- '-- FAIL profile-logs: %s (missing)\n' "$l_p"
      rc=1
    elif [ ! -f "$ROOT/$l_p" ]; then
      printf -- '-- FAIL profile-logs: %s (not a regular file)\n' "$l_p"
      rc=1
    else
      printf '%s\n' "$l_p" >> "$tmp/logs.rel"
      printf '%s\n' "$ROOT/$l_p" >> "$tmp/logs.abs"
      printf '%s\t%s\n' "$l_p" "$l_h" >> "$tmp/logs.want"
    fi
  done < "$tmp/logs.inv"
  # (c) ONE hasher start for the whole set, then the digest comparison. The relative paths are passed
  # from $ROOT so the tool's own `<hex>  <path>` output names the path the pin names -- one string, so
  # no second spelling can drift (V-3). The pin's paths are repo-relative and space-free by
  # construction (data/expected/profile-measurement-logs/<variant-id>.log), which is what makes the
  # word-split below safe; a path with a space would be refused by the join, not silently mis-hashed.
  if [ -s "$tmp/logs.rel" ]; then
    # shellcheck disable=SC2046
    ( cd "$ROOT" && cmake -E sha256sum $(cat "$tmp/logs.rel") ) > "$tmp/logs.sha" 2>&1 || rc=1
    awk 'FILENAME == ARGV[1] { want[$1] = $2; next }
         { got[$2] = $1 }
         END {
           for (p in want)
             if (!(p in got) || got[p] != want[p])
               printf "%s\t%s\t%s\n", p, (p in got ? got[p] : "(unreadable)"), want[p]
         }' "$tmp/logs.want" "$tmp/logs.sha" > "$tmp/logs.stale"
    while IFS="$l_tab" read -r l_p l_got l_want; do
      [ -n "$l_p" ] || continue
      printf -- '-- FAIL profile-logs-stale: %s (printed %s, expected %s)\n' "$l_p" "$l_got" "$l_want"
      rc=1
    done < "$tmp/logs.stale"
  fi
  # (d) the DIRECTORY's reverse direction: a log the pin does not name is refused by name, so the pin
  # is an exact inventory and not a subset that an edited log could hide behind. A non-regular entry
  # is refused here too (W21) and never counted.
  if [ -d "$ROOT/$pv_logs_dir" ]; then
    : > "$tmp/logs.dir"
    for l_f in "$ROOT/$pv_logs_dir"/*; do
      [ -e "$l_f" ] || continue
      l_rel=${l_f#"$ROOT"/}
      if [ ! -f "$l_f" ]; then
        printf -- '-- FAIL profile-logs: %s (not a regular file)\n' "$l_rel"
        rc=1
        continue
      fi
      printf '%s\n' "$l_rel" >> "$tmp/logs.dir"
    done
    awk 'FILENAME == ARGV[1] { inv[$1] = 1; next } !($1 in inv) { print $1 }' \
      "$tmp/logs.inv" "$tmp/logs.dir" > "$tmp/logs.extra"
    while IFS= read -r l_x; do
      [ -n "$l_x" ] || continue
      printf -- '-- FAIL profile-logs-extra: %s\n' "$l_x"
      rc=1
    done < "$tmp/logs.extra"
  fi
  # (e) ONE read of the logs into a tab-separated table: `log-id<TAB>field<TAB>variant<TAB>member<
  # TAB>observed<TAB>live`. The log id is the FILE NAME's stem, so the four spellings V-3 joins are the
  # argv (pin column 2), the file name, the log's own `variant=` column and the manifest's id. A token's
  # value keeps its own `=` (`observed=span_row.lo=$4100`), which is why the split is on the FIRST `=`.
  : > "$tmp/logs.tsv"
  if [ -s "$tmp/logs.abs" ]; then
    # shellcheck disable=SC2046
    awk '
      FNR == 1 {
        n = split(FILENAME, part, "/")
        own = part[n]
        sub(/[.]log$/, "", own)
      }
      /^field=/ {
        fld = ""; var = ""; mem = ""; obs = ""; liv = ""
        for (i = 1; i <= NF; i++) {
          k = $i; sub(/=.*/, "", k)
          v = $i; sub(/^[^=]*=/, "", v)
          if (k == "field") fld = v
          else if (k == "variant") var = v
          else if (k == "member") mem = v
          else if (k == "observed") obs = v
          else if (k == "live") liv = v
        }
        if (fld != "") printf "%s\t%s\t%s\t%s\t%s\t%s\n", own, fld, var, mem, obs, liv
      }
    ' $(cat "$tmp/logs.abs") > "$tmp/logs.tsv"
  fi
  # (f) the pin's own rows, and the falsifier's APPENDED DEVIATIONS. `differed` counts BOTH of the
  # falsifier's difference shapes -- a key present on both sides with a different token (`differ=1`) and
  # a measured key the prediction never named (`prediction-missing`) -- and the deviation pin records
  # that figure in both directions (W19/A10). Every key the falsifier counts is therefore a RECORDED
  # deviation, legal and not expected to equal any single log line; every other measured row must be a
  # row the probe produced. Exempting the falsifier's own two shapes is what keeps `predictions-differ-one`
  # -- W19's liveness half, a case that MUST pass -- green while the join still covers the 31 rows that
  # claim agreement (measured: `rows=31` on this tree, 0 refusals).
  : > "$tmp/logs.pin"
  : > "$tmp/logs.exempt"
  if [ -f "$ROOT/$pv_live_inv" ]; then
    awk '!/^#/ && NF >= 4 { print $1 "\t" $2 "\t" $3 "\t" $4 }' "$ROOT/$pv_live_inv" \
      > "$tmp/logs.pin"
  fi
  printf '%s\n' "$pout" | awk '
    $1 == "--" && $2 == "prediction-missing:" { print $3; next }
    $1 == "--" && $2 ~ /^field=/ && $NF == "differ=1" {
      f = substr($2, 7)
      for (i = 3; i <= NF; i++)
        if ($i ~ /^variant=/) { print f "/" substr($i, 9); exit }
    }' > "$tmp/logs.exempt"
  # (g) the join, in ONE awk pass: pin column 2/3 against the log's own line (V-3), the `live`
  # inventory recomputed from the logs' `live=1` rows in BOTH directions (V-2), and every non-exempt
  # measurement row's `observed` token against the line it claims to have been copied from (V-1).
  awk -v pinf="$tmp/logs.pin" -v rowf="$tmp/mrows.tsv" -v excf="$tmp/logs.exempt" '
    BEGIN {
      pn = 0
      while ((getline l < pinf) > 0) {
        split(l, a, "\t")
        if (a[1] == "") continue
        pn++
        pf[pn] = a[1]; pv[pn] = a[2]; pm[pn] = a[3]; pl[pn] = a[4]
        pidx[a[1]] = pn
      }
      close(pinf)
      nr = 0
      while ((getline l < rowf) > 0) {
        split(l, a, "\t")
        if (a[1] == "") continue
        nr++
        rf[nr] = a[1]; rid[nr] = a[2]; robs[nr] = a[3]
      }
      close(rowf)
      while ((getline l < excf) > 0) if (l != "") ex[l] = 1
      close(excf)
    }
    {
      split($0, a, "\t")
      if (a[1] == "") next
      logseen[a[1]] = 1
      lg[a[1] SUBSEP a[2]] = a[3] SUBSEP a[4] SUBSEP a[5] SUBSEP a[6]
      if (a[6] == "1") loglive[a[2]] = 1
    }
    END {
      for (i = 1; i <= pn; i++) {
        if (pl[i] == "1") pinlive[pf[i]] = 1
        k = pv[i] SUBSEP pf[i]
        if (!(k in lg)) { printf "row\t%s/%s\n", pf[i], pv[i]; continue }
        split(lg[k], g, SUBSEP)
        if (g[1] != pv[i]) printf "variant\t%s\t%s\t%s\n", pf[i], pv[i], g[1]
        if (g[2] != pm[i]) printf "member\t%s\t%s\t%s\n", pf[i], pm[i], g[2]
      }
      for (f in pinlive) if (!(f in loglive)) printf "live\t%s\t1\t0\n", f
      for (f in loglive) if (!(f in pinlive)) printf "live\t%s\t0\t1\n", f
      njoin = 0
      for (i = 1; i <= nr; i++) {
        if ((rf[i] "/" rid[i]) in ex) continue
        njoin++
        if (!(rf[i] in pidx)) { printf "row\t%s/(no pin row)\n", rf[i]; continue }
        p = pidx[rf[i]]
        k = pv[p] SUBSEP rf[i]
        if (!(k in lg)) { printf "row\t%s/%s\n", rf[i], pv[p]; continue }
        split(lg[k], g, SUBSEP)
        if (g[3] != robs[i]) printf "obs\t%s\t%s\t%s\n", rf[i], robs[i], g[3]
      }
      nl = 0
      for (f in loglive) nl++
      nf = 0
      for (v in logseen) nf++
      printf "counts\t%d\t%d\t%d\n", nf, njoin, nl
    }
  ' "$tmp/logs.tsv" > "$tmp/logs.join"
  while IFS="$l_tab" read -r l_k l_a l_b l_c; do
    [ -n "$l_k" ] || continue
    case $l_k in
      row)
        printf -- '-- FAIL profile-logs-row: %s\n' "$l_a"
        rc=1 ;;
      variant)
        printf -- '-- FAIL profile-logs-variant: %s/%s (log %s)\n' "$l_a" "$l_b" "$l_c"
        rc=1 ;;
      member)
        printf -- '-- FAIL profile-logs-member: %s (pin %s, log %s)\n' "$l_a" "$l_b" "$l_c"
        rc=1 ;;
      live)
        printf -- '-- FAIL profile-live-log-disagree: %s (pin %s, log %s)\n' "$l_a" "$l_b" "$l_c"
        rc=1 ;;
      obs)
        printf -- '-- FAIL profile-row-not-from-log: %s (measured %s, log %s)\n' "$l_a" "$l_b" "$l_c"
        rc=1 ;;
      counts)
        l_files=$l_a
        l_rows=$l_b
        l_live=$l_c ;;
    esac
  done < "$tmp/logs.join"
  # (h) V-3's fourth spelling: the MANIFEST's variant id must name a log this pin also names. The
  # shipped state is `not-run` (D-75) and it still DECLARES the variant the census ran, so the join is
  # available in both declared states -- the state says whether the GATE runs the probe, never whether
  # the id it names exists.
  if [ -n "$pv_canary_vid" ]; then
    if ! awk -F"\t" -v v="$pv_canary_vid" '$1 == v { f = 1 } END { exit(f ? 0 : 1) }' "$tmp/logs.tsv"; then
      printf -- '-- FAIL profile-logs-row: %s/%s (the manifest names no pinned log)\n' \
        "$pv_canary_field" "$pv_canary_vid"
      rc=1
    fi
  fi
  printf -- '-- profile-logs files=%s rows=%s live=%s\n' "$l_files" "$l_rows" "$l_live"
fi

# ---- the in-step selftest (the steps/sources.sh selftest_case idiom, lesson 34) ----------------
# The five refusal branches the phase-25 code review recorded as ACCEPTED gaps -- they did not fit the
# two profile control directories' eight-token EXPECT cap, and a third control directory is refused by
# the phase's own cap -- get their stand-in here instead of in a control directory. Each case builds a
# here-document scratch tree holding only the files this step reads, runs THIS step on it, and asserts
# the token the branch prints; the step count and the control count do not move.
# A sixth refusal (discharge-rules-id-missing) is here for the same reason and not the review's: the
# control that proves the missing-derivation branch deletes the prose that branch needs, and the
# derivation limb refuses that deletion ONCE and then skips the both-way comparison, so the two
# branches cannot share one run. The case keeps the branch proved; the control keeps its deletion.
# The case names come from data/expected/profile-selftests.ids, so the inventory and the harness cannot
# disagree: a name this step does not implement is refused by name (profile-selftest-missing).
#
# The child guard is a DEPTH and not a flag. A case runs this step, so the child must not run the loop
# again; a depth means a guard that is lost by a future edit produces one refused level rather than
# unbounded recursion, and the bound below stops even that from hanging the gate.

# _pd_row <id> <discharge> <pointer> [<reversal>]: one discharge row, no trailing comma. The writer
# owns the envelope, so a case changes exactly the one cell it means to change and cannot be refused
# for a shape it did not mean to write.
_pd_row() {
  if [ -n "$4" ]; then
    printf '    { "id": "%s", "discharge": "%s", "pointer": "%s", "reversal": "%s", "note": "Selftest fixture row." }' \
      "$1" "$2" "$3" "$4"
  else
    printf '    { "id": "%s", "discharge": "%s", "pointer": "%s", "note": "Selftest fixture row." }' \
      "$1" "$2" "$3"
  fi
}

# _pd_fields <id>...: rewrite the scratch profile record's `fields` object AND
# data/expected/profile-fields.ids to exactly these ids, all tagged `unknown-default-chosen`. The
# kind's set limbs (26-REVIEW.md H-2) compare the ledger's id set to the record's unknown-tagged set
# and to the field inventory, so a fixture whose ledger names ids the record does not hold would be
# refused for a tree the case did not mean to build. The writer keeps the two files in step, exactly
# as the real tree keeps them.
_pd_fields() {
  : > "$_t/data/expected/profile-fields.ids"
  {
    printf '{\n  "schema_version": 1,\n  "id": "selftest-profile",\n'
    printf '  "selected_by": "D3, a delegated decision recorded in the Decision Register",\n'
    printf '  "note": "Selftest profile fixture.",\n  "fields": {\n'
    _pf_i=0
    for _pf in "$@"; do
      [ "$_pf_i" -gt 0 ] && printf ',\n'
      printf '    "%s": {\n      "value": "Example %s",\n      "tag": "unknown-default-chosen",\n      "cite": "none: no primary document pins this field (D3)",\n      "conflict": null,\n      "resolving_evidence": "pending: a primary document for this field",\n      "revisit_trigger": "when a primary document for the field is available",\n      "decision": null\n    }' \
        "$_pf" "$_pf"
      printf '%s\n' "$_pf" >> "$_t/data/expected/profile-fields.ids"
      _pf_i=$((_pf_i + 1))
    done
    printf '\n  }\n}\n'
  } > "$_t/data/profiles/intv-2609-ntsc-family-p1.json"
}

# _pd_ledger <reason> [<evidence>] [<applies>]: ONE profile-dependents row and the open pin flipped
# to `rows 1`. The flip is part of the writer because a row under a `rows 0` pin is
# profile-dependents-open-stale and the kind is never dispatched -- a case that wrote only the record
# would never reach the branch it exists to prove. The optional <evidence> and <applies> are what
# plan 26-02's two cases need: a policy row owes a POINTER in its evidence cell, and the inert-read
# case needs a row the derivation calls inert. Defaults keep every 26-01 caller byte-identical.
_pd_ledger() {
  _pd_ev=${2:-"the selftest row states this tree's state"}
  _pd_ap=${3:-generator-read}
  _pd_fields model
  printf 'model\n' > "$_t/data/expected/profile-dependents.ids"
  printf 'rows 1\n' > "$_t/data/expected/profile-dependents-open.ids"
  cat > "$_t/data/profile-dependents.json" <<JSON
{
  "schema_version": "1",
  "note": "Selftest dependents fixture.",
  "dependents": [
    { "id": "model", "field": "model", "applies": "$_pd_ap", "discharge": "gate",
      "reason": "$1", "evidence": "$_pd_ev",
      "note": "Selftest fixture row." }
  ]
}
JSON
}

# _pd_ledger_inert: TWO rows -- `model` is measurable and `other` is inert-gated -- with the pin
# flipped to `rows 2`. This is the only closed fixture that closes partition=2/2 WITHOUT firing
# profile-dependents-inert-zero, so it is the one every pass-branch case uses.
_pd_ledger_inert() {
  _pd_fields model other
  printf 'model\nother\n' > "$_t/data/expected/profile-dependents.ids"
  printf 'rows 2\n' > "$_t/data/expected/profile-dependents-open.ids"
  cat > "$_t/data/profile-dependents.json" <<'JSON'
{
  "schema_version": "1",
  "note": "Selftest dependents fixture.",
  "dependents": [
    { "id": "model", "field": "model", "applies": "generator-read", "discharge": "gate",
      "reason": "none", "evidence": "the selftest row states this tree's state",
      "note": "Selftest fixture row." },
    { "id": "other", "field": "other", "applies": "generator-unread", "discharge": "gate",
      "reason": "none", "evidence": "not-applicable: generator-unread",
      "note": "Selftest fixture row." }
  ]
}
JSON
}

# _pd_ledger_multi <n>: `n` MEASURABLE rows (`m1`..`mn`) and the pin flipped to `rows n`. Plan
# 26-03's `predictions-stale` case needs three measurable fields so ONE run can carry the pin limb's
# three shapes; the inert row is not needed there because that case is a REFUSAL case, so
# profile-dependents-inert-zero firing beside it is the honest consequence and not a second finding.
_pd_ledger_multi() {
  _pm_fids=
  _pm_j=1
  while [ "$_pm_j" -le "$1" ]; do
    _pm_fids="$_pm_fids m$_pm_j"
    _pm_j=$((_pm_j + 1))
  done
  # shellcheck disable=SC2086
  _pd_fields $_pm_fids zz
  : > "$_t/data/expected/profile-dependents.ids"
  _pm_i=1
  {
    printf '{\n  "schema_version": "1",\n  "note": "Selftest dependents fixture.",\n  "dependents": [\n'
    while [ "$_pm_i" -le "$1" ]; do
      [ "$_pm_i" -gt 1 ] && printf ',\n'
      printf '    { "id": "m%s", "field": "m%s", "applies": "generator-read", "discharge": "gate",\n      "reason": "none", "evidence": "the selftest row states this tree state",\n      "note": "Selftest fixture row." }' \
        "$_pm_i" "$_pm_i"
      printf 'm%s\n' "$_pm_i" >> "$_t/data/expected/profile-dependents.ids"
      _pm_i=$((_pm_i + 1))
    done
    # ONE inert row, always: a measurable-only ledger fires the kind's own
    # profile-dependents-inert-zero in hook_finish, and a KIND refusal exits the step BEFORE the
    # prediction limb (measured) -- so the fixture would never reach the shapes it exists to prove.
    printf ',\n    { "id": "zz", "field": "zz", "applies": "generator-unread", "discharge": "gate",\n      "reason": "none", "evidence": "not-applicable: generator-unread",\n      "note": "Selftest fixture row." }'
    printf '\n  ]\n}\n'
  } > "$_t/data/profile-dependents.json"
  printf 'zz\n' >> "$_t/data/expected/profile-dependents.ids"
  printf 'rows %s\n' "$(( $1 + 1 ))" > "$_t/data/expected/profile-dependents-open.ids"
}

# _pd_prediction <id> <dependent id> <expected token> [<member>]: ONE valid prediction file, so a
# case changes only the cell it means to break. The default member is `.moved`, which names no table
# body digest and no profile-count macro, so the decorative refusal is silent unless a case asks.
_pd_prediction() {
  mkdir -p "$_t/data/profiles/predictions"
  _pmem=${4:-.moved}
  # The `-` dependent id is the sentinel the falsifier joins on, and its legal declaration is the
  # STRING token `none-predicted`, never a one-element list (26-REVIEW.md H-1).
  if [ "$2" = "-" ]; then
    _pd_dep='"none-predicted"'
  else
    _pd_dep="[\"$2\"]"
  fi
  cat > "$_t/data/profiles/predictions/$1.json" <<JSON
{
  "field": "$1",
  "variant_value": 1,
  "generated_member": ["ivs_stic_params.inc $_pmem"],
  "observable": ".moved",
  "observable_expected": "$3",
  "dependents": $_pd_dep
}
JSON
}

# _pd_pin <id>: append the file's OWN recomputed digest to the scratch pin, the way the real pin is
# built (`cmake -E sha256sum`, swapped to `<path> <hex>`). A case that mutates a file AFTER this call
# is stale by construction, which is the shape the -stale case needs.
_pd_pin() {
  _pp="data/profiles/predictions/$1.json"
  printf '%s %s\n' "$_pp" "$(cmake -E sha256sum "$_t/$_pp" | awk '{print $1}')" \
    >> "$_t/data/expected/profile-predictions.ids"
}

# _pd_measurement <field> <id> <observed> [<id2> <observed2>]: one measurement file in the minimum
# shape data/expected/profile-measurements-open.ids's header pre-registers. The optional second row is
# what makes the falsifier's pair reachable: one row agrees, two rows differ.
_pd_measurement() {
  mkdir -p "$_t/data/profiles/measurements"
  if [ -n "$4" ]; then
    _mrow2=$(printf ', { "id": "%s", "observed": "%s" }' "$4" "$5")
  else
    _mrow2=
  fi
  cat > "$_t/data/profiles/measurements/$1.json" <<JSON
{
  "field": "$1",
  "rows": [
    { "id": "$2", "observed": "$3" }$_mrow2
  ]
}
JSON
}

# _pd_measopen <rows>: the measurement directory's declared state. `rows 0` DECLARES the directory
# empty (the falsifier prints its open line and refuses a live directory); anything else ARMS it.
_pd_measopen() {
  printf 'rows %s\nuntil selftest\n' "$1" > "$_t/data/expected/profile-measurements-open.ids"
}

# _pd_retarget <field>:<class> ...: write the FOUR generated retarget files into $_t/data/expected by
# running the REAL generator with `-DOUT`, never by hand. That is the point: a fixture that typed a row
# itself could carry a row the generator would not produce, and the case would then be proving the
# fixture rather than the limb. The `<field>:<class>` pairs are FIXTURE SCAFFOLDING exactly as
# _pd_classpin's figures are -- on the real tree the class column is the KIND's own derivation, which
# the child run hands in as `$tmp/classes.ids`; here the fixture has to state what its own two rows are,
# because the generator refuses to derive a class word itself (T-26-01).
_pd_retarget() {
  : > "$_d/classes.ids"
  for _rt in "$@"; do
    printf '%s\n' "$(printf '%s' "$_rt" | tr ':' ' ')" >> "$_d/classes.ids"
  done
  if ! cmake -DROOT="$_t" -DCHECK_DIR="$CHECK_DIR" -DSTATE=closed \
      -DCLASSES="$_d/classes.ids" -DOUT="$_t/data/expected" \
      -P "$CHECK_DIR/profile-retarget.cmake" > "$_d/retarget.gen" 2>&1; then
    printf -- '-- FAIL profile-selftest-%s: %s\n' "$_c" \
      'the retarget fixture did not generate (the generator printed its own refusal above)'
    cat "$_d/retarget.gen"
    return 1
  fi
  return 0
}

# _pd_sweep <field>:<class> ...: write the TWO generated sweep files into $_t/data/expected by running
# the REAL generator with `-DOUT`, never by hand. That is the point, exactly as it is for _pd_retarget: a
# fixture that typed a row itself could carry a row the generator would not produce, and the case would
# then be proving the fixture rather than the limb. The `<field>:<class>` pairs are FIXTURE SCAFFOLDING
# as _pd_classpin's figures are -- on the real tree the class column is the KIND's own derivation, which
# the child run hands in as `$tmp/classes.ids`; here the fixture has to state what its own rows are,
# because the generator refuses to derive a class word itself (T-26-01).
# The call always comes BEFORE the arm's own mutation: a mutation made first would be overwritten by the
# generation, and every case would then silently prove nothing.
_pd_sweep() {
  : > "$_d/sweep-classes.ids"
  for _swf in "$@"; do
    printf '%s\n' "$(printf '%s' "$_swf" | tr ':' ' ')" >> "$_d/sweep-classes.ids"
  done
  if ! cmake -DROOT="$_t" -DCHECK_DIR="$CHECK_DIR" -DSTATE=closed \
      -DCLASSES="$_d/sweep-classes.ids" -DOUT="$_t/data/expected" \
      -P "$CHECK_DIR/profile-sweep.cmake" > "$_d/sweep.gen" 2>&1; then
    printf -- '-- FAIL profile-selftest-%s: %s\n' "$_c" \
      'the sweep fixture did not generate (the generator printed its own refusal above)'
    cat "$_d/sweep.gen"
    return 1
  fi
  return 0
}

# _pv_base: predictions-differ-zero's tree -- a closed partition 2/2, one agreeing prediction and one
# measurement -- so a case that adds ONE line adds exactly ONE refusal and the baseline itself is green.
# The 27-REVIEW-FIX cases use it; the four earlier run-path cases keep their inline fixtures byte for
# byte, so a helper refactor cannot quietly change a case that already passed.
_pv_base() {
  _pd_ledger_inert
  _pd_classpin 2 2 1 1 0 0 1
  _pd_prediction model d-1 X
  _pd_pin model
  _pd_measurement model d-1 X
  _pd_measopen 1
}

# _pv_run_fixture <variant-id>: _pv_base plus a `run` manifest naming <variant-id>, its pinned live row
# and its count pin -- and NO probe, so a case adds the probe only when it means to. The shipped tree
# declares `not-run` (D-75), so every run-path refusal has to be reached from a planted manifest.
_pv_run_fixture() {
  _pv_base
  printf 'model %s run\n# reason: selftest stand-in\n' "$1" \
    > "$_t/data/expected/profile-variant-canary.ids"
  printf 'model %s .moved 1\n' "$1" > "$_t/data/expected/profile-live.ids"
  printf 'rows 1\nlive 1\n' > "$_t/data/expected/profile-live-count.ids"
}

# _pd_classpin <rows> <classified> <inert-gated> <measurable> <floor> [<policy-refused>] [<predicted>]: the scratch
# class count pin, with inert-adjudicated, deferred and predicted at 0, so the baseline is consistent
# by construction and only the figure a case names is wrong. The sixth argument is plan 26-02's: the
# policy case's one row is policy-refused, and a pin left at 0 would make the count pin refuse FIRST
# and steal the token the case exists to print.
_pd_classpin() {
  cat > "$_t/data/expected/profile-classes-count.ids" <<IDS
rows $1
classified $2
inert-gated $3
inert-adjudicated 0
policy-refused ${6:-0}
measurable $4
deferred 0
predicted ${7:-0}
measurable-floor $5
IDS
}

# _pd_discharge <file> <mixed|all-none|mixed-extra-id>: the scratch rule-discharge record. `mixed`
# carries two `gate` rows that resolve against this tree's own one-triple registry and two `none` rows
# that name a debt id the scratch ledger holds, so `discharge-resolved=2/2` is satisfiable and the four
# ids are exactly the set the scratch derivation yields. `all-none` is the same four rows with no `gate`
# row at all, which is the only shape that reaches -resolved-zero. `mixed-extra-id` adds a fifth row the
# prose does NOT derive, which is the only shape that reaches discharge-rules-id-missing.
_pd_discharge() {
  if [ "$2" = all-none ]; then
    _pd_r1=$(_pd_row W11.2 none "M-99" the_selftest_row_is_reversed)
    _pd_r2=$(_pd_row W99 none "M-99" the_selftest_row_is_reversed)
  else
    _pd_r1=$(_pd_row W11.2 gate "selftest-gate control toy-control" "")
    _pd_r2=$(_pd_row W99 gate "selftest-gate control toy-control" "")
  fi
  _pd_r3=$(_pd_row I9 none "M-99" the_selftest_row_is_reversed)
  _pd_r4=$(_pd_row ci-runs.tsv none "M-99" the_selftest_row_is_reversed)
  {
    printf '{\n'
    printf '  "schema_version": "1",\n'
    printf '  "note": "Selftest discharge fixture; every pointer resolves inside this tree.",\n'
    printf '  "rules": [\n'
    printf '    %s,\n' "$_pd_r1"
    printf '    %s,\n' "$_pd_r2"
    printf '    %s,\n' "$_pd_r3"
    if [ "$2" = mixed-extra-id ]; then
      printf '    %s,\n' "$_pd_r4"
      printf '    %s\n' "$(_pd_row ZZZ-99 none "M-99" the_selftest_row_is_reversed)"
    else
      printf '    %s\n' "$_pd_r4"
    fi
    printf '  ]\n}\n'
  } > "$1"
}

# rb_wd <seconds> <pid> <marker>: the watchdog run_bounded backgrounds. Same shape and same arming
# rule as c-faults.sh's wd_body and steps/sources.sh: the TERM trap is installed BEFORE the sleep
# starts and <marker>.armed is created only afterwards, because a stop that arrives before the trap
# exists is dropped by dash and the watchdog would then sleep its whole limit and report a finished
# run as stopped.
rb_wd() {
  _bs=
  trap 'if [ -n "$_bs" ]; then kill "$_bs" 2> /dev/null; fi; exit 0' TERM
  sleep "$1" &
  _bs=$!
  : > "$3.armed"
  wait "$_bs"
  : > "$3"
  kill -TERM "$2" 2> /dev/null
}

# _all_present <log> <listfile>: every newline-separated entry of <listfile> appears literally in
# <log>. The list is newline-separated (and not word-split) so an expectation may carry a SPACE --
# `prediction-missing: model/d-2` and `-- FAIL ... (printed 1, expected 0)` both do. Sets _missing to
# the first entry that did not appear.
_all_present() {
  _missing=
  while IFS= read -r _ln; do
    [ -n "$_ln" ] || continue
    if ! grep -q -F -e "$_ln" "$1"; then
      _missing=$_ln
      return 1
    fi
  done < "$2"
  return 0
}

# _any_present <log> <listfile>: sets _found to the first entry of <listfile> that DOES appear. The
# forbidden half of the three-part contract.
_any_present() {
  _found=
  while IFS= read -r _ln; do
    [ -n "$_ln" ] || continue
    if grep -q -F -e "$_ln" "$1"; then
      _found=$_ln
      return 0
    fi
  done < "$2"
  return 1
}

# run_bounded <seconds> <marker> <log> <command...>: runs the command with stdin /dev/null and its
# output in <log>, and stops it with TERM if it is still running after <seconds>. The wait for the
# arming marker is bounded (at once, then every 0.01 s, for at most rb_polls polls, never past the
# death of the watchdog); a watchdog that is dead or silent by then is a finding, so <marker>.unarmed
# is written and the command is stopped rather than left to hang. Sets rb_timed_out=1 when the
# watchdog fired and returns the command's own status. timeout(1) is refused on purpose: it is not
# macOS base.
rb_polls=500
rb_timed_out=0
run_bounded() {
  _bl=$1; _bm=$2; _blg=$3; shift 3
  rb_timed_out=0
  rm -f "$_bm" "$_bm.armed" "$_bm.unarmed"
  "$@" > "$_blg" 2>&1 < /dev/null &
  _bpid=$!
  ( rb_wd "$_bl" "$_bpid" "$_bm" ) > /dev/null 2>&1 < /dev/null &
  _bwd=$!
  _bn=0
  while [ ! -e "$_bm.armed" ]; do
    if [ "$_bn" -ge "$rb_polls" ] || ! kill -0 "$_bwd" 2> /dev/null; then
      if [ ! -e "$_bm.armed" ]; then
        : > "$_bm.unarmed"
        kill -TERM "$_bpid" 2> /dev/null
      fi
      break
    fi
    _bn=$((_bn + 1))
    sleep 0.01
  done
  wait "$_bpid"
  _brc=$?
  kill -TERM "$_bwd" 2> /dev/null
  wait "$_bwd" 2> /dev/null || :
  rm -f "$_bm.armed"
  [ -e "$_bm" ] && rb_timed_out=1
  return "$_brc"
}

# ---- the generator's own refusal selftest (M-2/M-3, W21, R10) ---------------------------------
# IvsProfileVariant.cmake is not run by the gate (C6/D-75: the canary is `not-run`), so its
# stat-before-open (W21) and its scratch-root refusal (R10/M-3) would ship with NOTHING exercising them
# -- exactly the defect class H-2 names. This limb runs the REAL script on scratch inputs, one refusal
# at a time, in the sources-ledger.cmake `fifo-refused=` shape: a printed figure riding THIS step, no
# new step, no control directory, no inventory entry (the generator is not a selftest case of the step,
# so it must not inflate `profile-selftest=`). Depth 0 only: a child run is a selftest fixture, not a
# gate, and the 33 child runs would each pay it.
# The third run is the LIVENESS GUARD: a real non-empty profile must PASS the W21 probe and fail at the
# NEXT named refusal (the prediction file is absent), so a probe that refused every file -- the check
# that cannot fail -- is itself refused. The first run is bounded, so a reader that opened the FIFO
# would be a named selftest failure in 20 s rather than a stuck gate. CMake wraps `message()` text, so
# every assertion flattens the log to one line before it greps.
# The script is located under ROOT, not under CHECK_DIR, because it is a BUILD script of the checkout
# this tree is, not one of this step's own checkers: the toy tree and every control copy carry no
# `cmake/` at all, and runner-selftest's checkcopy fixture depends on that (`memmap-generator-missing`).
# So a tree with no `cmake/` prints a DECLARED not-asserted row with its reason -- the check is not
# applicable there and says so, never silently -- while a tree that HAS a `cmake/` and has lost the
# committed script is refused by name.
# The depth guard is the cost guard, not a correctness guard: the three cmake starts below are paid
# once per gate run, and a child run is a selftest fixture rather than a gate. `PROFILE_SELFTEST_GENERATOR=1`
# is the ONE opt-in that lets a case prove this limb's own refusal branch (the case plants a tree whose
# `cmake/` exists and has lost the committed script, so the limb refuses on its FIRST stat and pays no
# cmake start at all). Without it, deleting this limb would leave no case failing and no registry row
# unsatisfied -- the audit's gap V-4, which is why `variant-generator-refusals` exists.
if [ "${PROFILE_SELFTEST_DEPTH:-0}" -lt 1 ] || [ "${PROFILE_SELFTEST_GENERATOR:-0}" = 1 ]; then
  pv_gen_script="$ROOT/cmake/IvsProfileVariant.cmake"
  pv_gen_refused=0
  pv_gen_guard=0
  pv_gt="$tmp/generator"
  if [ ! -d "$ROOT/cmake" ]; then
    printf -- '-- profile-variant-generator not-asserted (this tree carries no cmake/)\n'
  elif [ ! -f "$pv_gen_script" ]; then
    printf -- '-- FAIL profile-variant-generator: cmake/IvsProfileVariant.cmake (missing)\n'
    rc=1
  elif mkdir -p "$pv_gt/fifo/data/profiles" "$pv_gt/fifo/data/expected" \
      "$pv_gt/scratch/data/profiles" "$pv_gt/scratch/data/expected" 2> /dev/null; then
    printf 'model intv-2609-ntsc-family-p1-variant-model run\n' > "$pv_gt/manifest.ids"
    printf '{ "schema_version": 1, "id": "selftest-base", "fields": {} }\n' \
      > "$pv_gt/scratch/data/profiles/intv-2609-ntsc-family-p1.json"
    if mkfifo "$pv_gt/fifo/data/profiles/intv-2609-ntsc-family-p1.json" 2> /dev/null; then
      run_bounded 20 "$pv_gt/wd1" "$pv_gt/log1" cmake \
        "-DROOT=$pv_gt/fifo" "-DFIELDS=$pv_gt/manifest.ids" \
        "-DBASE=intv-2609-ntsc-family-p1" "-DOUT=$pv_gt/fifo/out" -P "$pv_gen_script"
      if [ "$rb_timed_out" -ne 0 ] || \
        ! tr '\n' ' ' < "$pv_gt/log1" | grep -q -F -e 'base profile is empty or not a regular file'; then
        printf -- '-- FAIL profile-variant-generator: fifo-base (no named refusal)\n'
        rc=1
      else
        pv_gen_refused=$((pv_gen_refused + 1))
      fi
    else
      printf -- '-- FAIL profile-variant-generator: fifo-base (mkfifo failed)\n'
      rc=1
    fi
    run_bounded 20 "$pv_gt/wd2" "$pv_gt/log2" cmake \
      "-DROOT=$pv_gt/scratch" "-DFIELDS=$pv_gt/manifest.ids" \
      "-DBASE=intv-2609-ntsc-family-p1" "-DOUT=$pv_gt/scratch/data/profiles" -P "$pv_gen_script"
    if [ "$rb_timed_out" -ne 0 ] || \
      ! tr '\n' ' ' < "$pv_gt/log2" | grep -q -F -e 'is not a scratch root'; then
      printf -- '-- FAIL profile-variant-generator: out-not-scratch\n'
      rc=1
    else
      pv_gen_refused=$((pv_gen_refused + 1))
    fi
    run_bounded 20 "$pv_gt/wd3" "$pv_gt/log3" cmake \
      "-DROOT=$pv_gt/scratch" "-DFIELDS=$pv_gt/manifest.ids" \
      "-DBASE=intv-2609-ntsc-family-p1" "-DOUT=$pv_gt/scratch/out" -P "$pv_gen_script"
    if [ "$rb_timed_out" -ne 0 ] || \
      ! tr '\n' ' ' < "$pv_gt/log3" | grep -q -F -e "prediction file for field 'model' is missing"; then
      printf -- '-- FAIL profile-variant-generator: guard (a real profile did not pass the W21 probe)\n'
      rc=1
    else
      pv_gen_guard=1
    fi
    printf -- '-- profile-variant-generator refused=%s/2 guard=%s\n' "$pv_gen_refused" "$pv_gen_guard"
  else
    printf -- '-- FAIL profile-variant-generator: scratch tree\n'
    rc=1
  fi
fi

profile_selftest_case() {
  _c=$1
  _d="$tmp/self/$_c"
  _t="$_d/tree"
  mkdir -p "$_t/data/profiles/predictions" "$_t/data/profiles/measurements" \
    "$_t/data/expected" "$_t/.planning/ops" "$_t/cmake" || return 1
  # The four generator sources, planted in the BASE tree (plan 26-02). Both new limbs read all four:
  # the policy limb opens a cited one and the inert tripwire scans all four and refuses an absent one
  # BY NAME (profile-dependents-inert-source), so a case that planted only the file it mutates would
  # go red on the other three for a reason it did not mean to test. No line names a field id, so the
  # tripwire is silent here by construction and a case that wants it to fire writes the id itself.
  for _g in Memmap Psg Stic Ctrl; do
    printf '# The %s generator stand-in (selftest fixture, plan 26-02).\n# Three lines, no field id, so the\n# inert tripwire reads a real file and finds nothing.\n' "$_g" \
      > "$_t/cmake/Ivs${_g}Table.cmake"
  done
  # Only the files this step reads, and every one of them minimal: three words per vocabulary, one
  # pinned count per vocabulary, one profile field, one registry triple, four discharge rows. The
  # derivation prose is a here-document with the SAME shape the real guardrail has (a `### 1.3`
  # section holding `**W...` tops and `*W...:` provisions, closed by `### 1.4`), so the scratch
  # derivation yields exactly the four ids the scratch inventory holds and no case is refused for a
  # derivation it did not mean to change.
  cat > "$_t/data/expected/profile-applicability.ids" <<'IDS'
# The applicability vocabulary (selftest fixture).
generator-read generator-read-the-field-before-any-measurement
generator-unread no-generator-reads-the-field
core-read the-core-reads-the-field-at-runtime
IDS
  cat > "$_t/data/expected/profile-discharge.ids" <<'IDS'
# The discharge vocabulary (selftest fixture).
gate the-word-that-names-a-registered-gate-triple
review the-word-that-names-a-committed-record-and-a-dated-line
none the-word-that-names-a-debt-id-and-a-reversal
IDS
  cat > "$_t/data/expected/profile-classes.ids" <<'IDS'
# The classification vocabulary (selftest fixture): the five words the derivation can yield.
inert-gated no-generator-reads-the-field-and-a-gate-proves-it-inert
inert-adjudicated a-mechanism-cannot-decide-the-field-so-a-dated-adjudication-does
policy-refused the-generator-compares-the-value-against-a-closed-set-and-refuses-any-other-member
measurable the-value-is-accepted-and-moves-a-designated-initializer-member
deferred no-prediction-can-be-written-for-the-field-before-the-freeze
IDS
  cat > "$_t/data/expected/profile-deferral.ids" <<'IDS'
# The deferral-reason vocabulary (selftest fixture).
no-params-injection the-generator-takes-no-parameters-here
no-capability-in-this-tree the-mechanism-that-would-move-the-field-is-not-built-in-this-tree
policy-refused a-closed-set-in-the-generator-refuses-every-alternate-value
owner-hard-stop the-owner-has-stopped-work-on-the-field
IDS
  cat > "$_t/data/expected/profile-vocab-count.ids" <<'IDS'
# The vocabulary counts (selftest fixture).
applicable-vocab 3
discharge-vocab 3
class-vocab 5
deferral-vocab 4
IDS
  # The class count pin: all zeros is the honest state of an OPEN ledger, which the base tree is.
  cat > "$_t/data/expected/profile-classes-count.ids" <<'IDS'
# The classification counts (selftest fixture).
rows 0
classified 0
inert-gated 0
inert-adjudicated 0
policy-refused 0
measurable 0
deferred 0
predicted 0
measurable-floor 0
IDS
  cat > "$_t/data/expected/profile-dependents-open.ids" <<'IDS'
# The ledger's declared opening state (selftest fixture).
rows 0
until selftest
IDS
  # The variant limb's four declared-empty pins (plan 27-02). They land in the BASE tree, in the same
  # commit as the limbs that read them, because the step's `_want`-empty cases (vocab-good,
  # predictions-differ-zero, predictions-differ-one) must still exit 0 AND print `-- profile pass`, and
  # an absent pin is a refusal by name (W21/W23). The base tree declares NO canary rather than the real
  # tree's `not-run`, and that is structural, not tidiness: it has no build/dev/core/gen, so the
  # declared-not-run branch's base-include read would refuse in every pre-existing case for a reason
  # none of them means to test. Zero lines is the state that refuses nothing, so each case keeps its
  # expectation and the limb prints `not-asserted canary=none` there.
  cat > "$_t/data/expected/profile-variant-canary.ids" <<'IDS'
# The variant-profile canary's declared state (selftest fixture): this tree declares NO canary, which
# the step prints as `not-asserted canary=none` and refuses nothing for (plan 27-02, W23).
IDS
  # ONE pinned live row and ONE pinned log (Nyquist V-1/V-2/V-3). The row and the log are the SAME
  # evidence chain the real tree carries, in the smallest shape that closes it: pin column 2 is the log
  # file's stem, column 3 is the log's `member=`, the log's `observed=` is the token the base fixture's
  # measurement reports (`_pd_measurement model d-1 X`), and the log's single `live=1` row is the pin's
  # `live 1`. A fixture whose pin claimed a row the log did not back would make EVERY case red for the
  # limb's own reason, so the two move together here exactly as they do on the real tree.
  cat > "$_t/data/expected/profile-live.ids" <<'IDS'
# The pinned live inventory (selftest fixture): ONE row, backed by the one pinned log below.
model intv-selftest-variant-model .moved 1
IDS
  cat > "$_t/data/expected/profile-live-count.ids" <<'IDS'
# The live inventory's counts (selftest fixture).
rows 1
live 1
IDS
  mkdir -p "$_t/data/expected/profile-measurement-logs"
  cp "$tmp/pvlog/intv-selftest-variant-model.log" "$_t/data/expected/profile-measurement-logs/"
  printf '%s %s\n' "data/expected/profile-measurement-logs/intv-selftest-variant-model.log" \
    "$_pv_log_sha" > "$_t/data/expected/profile-measurement-logs.ids"
  cat > "$_t/data/expected/profile-deviations.ids" <<'IDS'
# The deviation count (selftest fixture).
rows 0
IDS
  cat > "$_t/data/expected/profile-fields.ids" <<'IDS'
model
other
IDS
  cat > "$_t/data/expected/important-gates.ids" <<'IDS'
# The registry (selftest fixture): one triple, which the two `gate` rows point at.
selftest-gate control toy-control TOOL-12
IDS
  cat > "$_t/data/expected/discharge-rules.ids" <<'IDS'
# The rule-discharge inventory (selftest fixture): the two tops the scratch prose derives, the one
# worked conversion it does not, and the one provision it does.
W11.2
W99
I9
ci-runs.tsv
IDS
  _pd_discharge "$_t/data/discharge.json" mixed
  cat > "$_t/data/tiers.json" <<'JSON'
{
  "schema_version": 1,
  "note": "Selftest tiers fixture.",
  "source_authority_tags": [
    { "id": "tier1-primary-doc", "meaning": "Manufacturer primary document.", "where_allowed": "profile fields" },
    { "id": "unknown-default-chosen", "meaning": "The truth is unknown; a default was chosen.", "where_allowed": "profile fields, discrepancy defaults" }
  ]
}
JSON
  # TWO fields, BOTH unknown-default-chosen, so `unknown-fields=2`: the only shape in which a closed
  # ledger can be fully clean, and the shape plan 26-03's pass-branch cases need. Nothing else in the
  # scratch tree pins either tag and no existing case asserts a `fields=` figure, so this edit cannot
  # silently change an existing case's expectation.
  cat > "$_t/data/profiles/intv-2609-ntsc-family-p1.json" <<'JSON'
{
  "schema_version": 1,
  "id": "selftest-profile",
  "selected_by": "D3, a delegated decision recorded in the Decision Register",
  "note": "Selftest profile fixture.",
  "fields": {
    "model": {
      "value": "Example model",
      "tag": "unknown-default-chosen",
      "cite": "none: no primary document pins this field (D3)",
      "conflict": null,
      "resolving_evidence": "pending: a primary document for this field",
      "revisit_trigger": "when a primary document for the field is available",
      "decision": null
    },
    "other": {
      "value": "Example other",
      "tag": "unknown-default-chosen",
      "cite": "none: no primary document pins this field (D3)",
      "conflict": null,
      "resolving_evidence": "pending: a primary document for this field",
      "revisit_trigger": "when a primary document for the field is available",
      "decision": null
    }
  }
}
JSON
  cat > "$_t/.planning/ops/GUARDRAILS-v0.6.md" <<'MD'
# Guardrails (selftest fixture)

### 1.3 The rule rows

**W11.2** the selftest row.
**W99** the selftest row.

*I9: the selftest row.

### 1.4 Not the rule rows
MD
  cat > "$_t/.planning/STATE.md" <<'MD'
# State (selftest fixture)

Open debt: M-99.
MD
  # The one mutation each case means to make, and the token it must therefore print. The contract is
  # three-part: `_want` (a -- FAIL token a FAILING run must print), `_ok` (a newline-separated list a
  # PASSING run must print) and `_forbid` (a list the run must not print, on either branch). All three
  # default empty; a case sets exactly the parts it means.
  _want=
  _ok=
  _forbid=
  # `_gen` is the per-case opt-in to the generator limb in the CHILD run. That limb is depth-0 only
  # (each child run would otherwise pay its three cmake starts), so a case that wants to prove the
  # limb's own `(missing)` branch must ask for it by name; `variant-generator-refusals` is the one that
  # does. Reset here, not defaulted at the call site, because this function is called once per case in
  # one shell and a leaked 1 would run the limb in every later case.
  _gen=0
  # `_ret` is the same per-case opt-in for the RETARGET limb, which is depth-0 only for the same cost
  # reason: a child run would otherwise pay a `cmake -P` start for a limb that is a gate, not a fixture.
  # Reset here, not defaulted at the call site, because a leaked 1 would run the limb in every later case.
  _ret=0
  # `_swp` is the same per-case opt-in for the SEPARABILITY SWEEP limb (plan 30-01), depth-0 only for the
  # same cost reason. Reset beside `_ret` and for the same reason: a leaked 1 would run the limb in every
  # later case and quietly change 57 pre-existing runs.
  _swp=0
  case $_c in
    vocab-good)
      # The LIVENESS limb. The three new tokens are asserted beside the six existing ones, so a scratch
      # tree that never passes cannot make the refusal cases vacuous (lesson 20).
      _ok='discharge-rows=4
 discharge-resolved=2/2
 debt-rows=1
 applicable-vocab=3
 discharge-vocab=3
 denotation=3/3
 class-vocab=5
 deferral-vocab=4
 unknown-fields=2' ;;
    vocab-word-missing)
      # A pinned word the file no longer carries: the pair list is what names it, so the token names
      # the LOST word. The count pin still says 3, so -count-stale fires too -- that is the honest
      # consequence of the same loss and not a second finding.
      grep -v '^core-read ' "$_t/data/expected/profile-applicability.ids" \
        > "$_d/app.new" && mv "$_d/app.new" "$_t/data/expected/profile-applicability.ids"
      _want='-- FAIL profile-vocab-missing: core-read' ;;
    vocab-count-missing)
      # The count pin exists and holds rows, but names no `discharge-vocab` token: an absent token is
      # refused by name and never read as agreement.
      grep -v '^discharge-vocab ' "$_t/data/expected/profile-vocab-count.ids" \
        > "$_d/cnt.new" && mv "$_d/cnt.new" "$_t/data/expected/profile-vocab-count.ids"
      _want='-- FAIL profile-vocab-count-missing: discharge-vocab' ;;
    vocab-count-inventory-missing)
      rm -f "$_t/data/expected/profile-vocab-count.ids"
      _want='-- FAIL profile-vocab-count-inventory-missing: data/expected/profile-vocab-count.ids' ;;
    dependents-open-stale)
      # The pin declares zero rows and the record holds one. The row is a valid one, so the kind
      # PASSES and the comparison the step owns is the only thing that can refuse: that branch
      # suppresses the kind, which is why this token cannot share a control with the kind's own.
      # The record's unknown set is rewritten to this ledger's ONE id so the kind's set limb (H-2)
      # cannot be what refuses: this case exists to reach the step's own open-stale comparison.
      _pd_fields model
      printf 'model\n' > "$_t/data/expected/profile-dependents.ids"
      cat > "$_t/data/profile-dependents.json" <<'JSON'
{
  "schema_version": "1",
  "note": "Selftest dependents fixture.",
  "dependents": [
    { "id": "model", "field": "model", "applies": "generator-unread", "discharge": "gate",
      "reason": "none", "evidence": "not-applicable: generator-unread",
      "note": "Selftest fixture row." }
  ]
}
JSON
      # The class pin describes the LEDGER's rows, and this ledger holds one inert row, so the pin
      # must say so: the OPEN pin above is the only thing that is stale. A pin left at `rows 0`
      # would make the kind's own partition limb refuse first and the open-stale comparison would
      # never be reached (measured: the token became unreachable until this line was added).
      cat > "$_t/data/expected/profile-classes-count.ids" <<'IDS'
rows 1
classified 1
inert-gated 1
inert-adjudicated 0
policy-refused 0
measurable 0
deferred 0
predicted 0
measurable-floor 0
IDS
      _want='-- FAIL profile-dependents-open-stale: rows (printed 1, expected 0)' ;;
    discharge-resolved-zero)
      # No `gate` row at all: the denominator is 0, so the resolver had nothing to resolve.
      _pd_discharge "$_t/data/discharge.json" all-none
      _want='-- FAIL profile-discharge-resolved-zero: 0/0' ;;
    discharge-rules-id-missing)
      # An inventory id the prose does not derive. The row exists and the id is in the inventory, so
      # records.cmake's own two directions are satisfied and the DERIVED-set comparison is the only
      # limb that can refuse: the prose is left intact on purpose, which is what makes this branch
      # reachable at all (deleting the prose instead is -derivation-missing, and the two are
      # mutually exclusive in one run -- which is why this token moved out of the control that
      # carries the deletion).
      printf 'ZZZ-99\n' >> "$_t/data/expected/discharge-rules.ids"
      _pd_discharge "$_t/data/discharge.json" mixed-extra-id
      _want='-- FAIL discharge-rules-id-missing: ZZZ-99' ;;
    classes-vocab-missing)
      # A class word the file no longer carries. The pair list is what names it, so the token names the
      # LOST word. The count pin still says 5, so -count-stale fires too -- the honest consequence of
      # the same loss, stated here and NOT a second finding to chase.
      grep -v '^inert-adjudicated ' "$_t/data/expected/profile-classes.ids" \
        > "$_d/cls.new" && mv "$_d/cls.new" "$_t/data/expected/profile-classes.ids"
      _want='-- FAIL profile-vocab-missing: inert-adjudicated' ;;
    classes-reason)
      # A `reason` that is neither a deferral word nor the sentinel `none`. The row classifies nothing,
      # so the pin says so; the same tree also prints -partition: 0/1 and -inert-zero: 0, the honest
      # consequence of a one-row refused ledger (the -inert-zero half is separately proved below).
      _pd_ledger because
      _pd_classpin 1 0 0 0 0
      _want='-- FAIL profile-dependents-reason: model/because' ;;
    classes-partition)
      # The pin claims three rows, the ledger holds two: the denominator is the PIN (P6).
      _pd_ledger_inert
      _pd_classpin 3 2 1 1 0
      _want='-- FAIL profile-dependents-partition: 2/3' ;;
    classes-floor)
      # One measurable row against a floor of two.
      _pd_ledger_inert
      _pd_classpin 2 2 1 1 2
      _want='-- FAIL profile-dependents-measurable-floor: 1/2' ;;
    classes-count-stale)
      # Two shapes of one limb in one run: a token the pin omits AND a figure that disagrees, both
      # named. The absent-token refusal suppresses nothing, so this case proves both.
      _pd_ledger_inert
      printf 'rows 2\nclassified 2\ninert-gated 1\ninert-adjudicated 0\npolicy-refused 0\nmeasurable 2\npredicted 0\nmeasurable-floor 0\n' \
        > "$_t/data/expected/profile-classes-count.ids"
      _want='-- FAIL profile-classes-count-missing: deferred' ;;
    classes-count-inventory-missing)
      # An absent pin must never read as agreement. Separate from classes-count-stale because an absent
      # pin suppresses the token comparison, so the two shapes cannot be reached in one run.
      _pd_ledger_inert
      rm -f "$_t/data/expected/profile-classes-count.ids"
      _want='-- FAIL profile-classes-count-inventory-missing: data/expected/profile-classes-count.ids' ;;
    classes-unjoined)
      # A closed partition whose classified count disagrees with the profile record's own
      # unknown-tag figure: `other` is re-tagged back so unknown-fields=1 against classified=2.
      _pd_ledger_inert
      _pd_classpin 2 2 1 1 0
      awk 'BEGIN { n = 0 }
           /"tag": "unknown-default-chosen",/ { n++; if (n == 2) { sub(/unknown-default-chosen/, "tier1-primary-doc") } }
           { print }' "$_t/data/profiles/intv-2609-ntsc-family-p1.json" \
        > "$_d/prof.new" && mv "$_d/prof.new" "$_t/data/profiles/intv-2609-ntsc-family-p1.json"
      _want='-- FAIL profile-dependents-class-unjoined: 2/1' ;;
    classes-inert-zero)
      # A closed one-row measurable-only ledger: inert-keys=0 makes every later inert scan vacuous.
      _pd_ledger none
      _pd_classpin 1 1 0 1 0
      _want='-- FAIL profile-dependents-inert-zero: 0' ;;
    classes-policy)
      # A `policy-refused` row whose pointer names a line PAST THE END of a real generator. The file
      # exists, so the `(no such file)` guard is not what fires; the line does not, so `list(GET)`
      # would be an out-of-range CMake FATAL_ERROR if the length were not checked first -- the case
      # asserts the REFUSAL by name, which is why it proves the guard and not the crash (measured).
      _pd_ledger policy-refused 'cmake/IvsPsgTable.cmake:9999 value=down-reload' generator-read
      _pd_classpin 1 1 0 0 0 1
      _want='-- FAIL profile-dependents-policy: model/cmake/IvsPsgTable.cmake:9999 (no such line)' ;;
    classes-inert-read)
      # An inert row whose field id appears LITERALLY on a read line of one generator: the tripwire's
      # hit shape. The planted stand-in carries no field id, so the one line this case appends is the
      # only occurrence and the reported line number is that line's own.
      _pd_ledger none 'not-applicable: generator-unread' generator-unread
      _pd_classpin 1 1 1 0 0
      printf 'model\n' >> "$_t/cmake/IvsMemmapTable.cmake"
      _want='-- FAIL profile-dependents-inert-read: model/IvsMemmapTable.cmake:4' ;;
    predictions-stale)
      # The pin limb's THREE shapes in ONE run, on three measurable rows so one case can carry them:
      # m1's file deleted (its pin line stays), m2 edited after pinning, m3 pinned with a
      # `generated_member` naming the table BODY DIGEST. The three are mutually independent, so one
      # run reaches all three; -inert-zero and -class-unjoined also fire because this fixture has no
      # inert row and a two-field profile record, which is the honest consequence of the tree this
      # case needs and not three findings to chase.
      _pd_ledger_multi 3
      _pd_classpin 4 4 1 3 0 0 3
      _pd_prediction m1 d-1 X
      _pd_pin m1
      rm -f "$_t/data/profiles/predictions/m1.json"
      _pd_prediction m2 d-2 Y
      _pd_pin m2
      printf '\n' >> "$_t/data/profiles/predictions/m2.json"
      _pd_prediction m3 d-3 Z ivs_stic_params_body_digest
      _pd_pin m3
      _pd_measopen 1
      _want='-- FAIL profile-predictions-stale: data/profiles/predictions/m1.json (missing)
-- FAIL profile-predictions-stale: data/profiles/predictions/m2.json
-- FAIL profile-predictions-decorative: m3/ivs_stic_params_body_digest' ;;
    predictions-extra)
      # BOTH directions of `extra` in one run: a pin line for a field the ledger does not call
      # measurable (the pin limb's reverse direction), and a measurement that omits the predicted
      # result while reporting one the prediction never named (the row diff's other direction).
      _pd_ledger_inert
      _pd_classpin 2 2 1 1 0 0 1
      _pd_prediction model d-1 X
      _pd_pin model
      printf 'data/profiles/predictions/ghost.json 0000000000000000000000000000000000000000000000000000000000000000\n' \
        >> "$_t/data/expected/profile-predictions.ids"
      _pd_measurement model d-9 Z
      _pd_measopen 1
      _want='-- FAIL profile-predictions-extra: data/profiles/predictions/ghost.json
prediction-extra: model/d-1' ;;
    predictions-open-stale)
      # The declared-empty pin and a LIVE directory: the pin cannot be used to silence a measurement.
      _pd_ledger_inert
      _pd_classpin 2 2 1 1 0 0 1
      _pd_prediction model d-1 X
      _pd_pin model
      _pd_measurement model d-1 X
      _pd_measopen 0
      _want='-- FAIL profile-predictions-open-stale: rows (printed 1, expected 0)' ;;
    predictions-compared-zero)
      # ARMED and nothing measured: `compared=0` is a refusal once the pin says rows N>0.
      _pd_ledger_inert
      _pd_classpin 2 2 1 1 0 0 1
      _pd_prediction model d-1 X
      _pd_pin model
      _pd_measopen 1
      _want='-- FAIL profile-dependents-compared-zero: 0' ;;
    predictions-differ-zero)
      # THE PAIR's liveness half (W19): a prediction and a measurement that AGREE must print
      # `differed=0` and no `prediction-` line at all, on the two-row/two-field fixture that closes
      # partition=2/2 without firing -inert-zero, so nothing but the falsifier's own figures can make
      # this case fail. A falsifier with only this half would be the check that cannot fail.
      _pd_ledger_inert
      _pd_classpin 2 2 1 1 0 0 1
      _pd_prediction model d-1 X
      _pd_pin model
      _pd_measurement model d-1 X
      _pd_measopen 1
      _ok='partition=2/2
inert-keys=1
class-join=2/2
predicted=1
-- profile-dependents-prediction compared=1 differed=0'
      _forbid='prediction-' ;;
    predictions-differ-one)
      # THE PAIR's other half: the same tree with one extra measured result must print `differed=1`
      # AND the per-row `prediction-missing`, and the run must still PASS -- a difference is legal
      # both ways and is never a refusal.
      _pd_ledger_inert
      _pd_classpin 2 2 1 1 0 0 1
      _pd_prediction model d-1 X
      _pd_pin model
      _pd_measurement model d-1 X d-2 Y
      _pd_measopen 1
      # This tree's own limb reports exactly ONE difference, so the deviation pin must record one: the
      # both-directions comparison would otherwise read `differed=1` against the base tree's `rows 0`
      # and refuse `profile-deviations-stale: differed (printed 1, expected 0)`, which would make this
      # case red for the very property it exists to keep printable (W19/A10: a difference is legal when
      # it is RECORDED). The shipped pin and the base tree both stay at `rows 0` -- this tree has
      # recorded no deviation yet.
      printf 'rows 1\n' > "$_t/data/expected/profile-deviations.ids"
      _ok='partition=2/2
-- profile-dependents-prediction compared=2 differed=1
prediction-missing: model/d-2' ;;
    predictions-content)
      # The content limb's four refusals in ONE file, because they are mutually independent: a
      # required key dropped, a `field` that is not the file's own id, a `generated_member` with no
      # member name, and the empty `dependents` array that is agreement dressed as a prediction.
      _pd_ledger_inert
      _pd_classpin 2 2 1 1 0 0 1
      cat > "$_t/data/profiles/predictions/model.json" <<'JSON'
{
  "field": "other",
  "variant_value": 1,
  "generated_member": ["ivs_stic_params.inc"],
  "observable": ".moved",
  "dependents": []
}
JSON
      _pd_pin model
      _pd_measopen 1
      _want='-- FAIL profile-predictions-empty: model/observable_expected
-- FAIL profile-predictions-field: other/data/profiles/predictions/model.json
-- FAIL profile-predictions-member: model/ivs_stic_params.inc
-- FAIL profile-predictions-dependents: model' ;;
    predictions-measured-fifo)
      # W21: the falsifier reads a DIRECTORY, and `file(READ)` / `cmake -E sha256sum` both BLOCK on a
      # FIFO. The size is the stat-before-open probe, so the entry is refused BY NAME -- and because
      # the run is bounded, a reader that did open it would be a named selftest failure rather than a
      # stuck gate.
      _pd_ledger_inert
      _pd_classpin 2 2 1 1 0 0 1
      _pd_prediction model d-1 X
      _pd_pin model
      _pd_measopen 1
      mkdir -p "$_t/data/profiles/measurements"
      mkfifo "$_t/data/profiles/measurements/model.json"
      _want='-- FAIL profile-predictions-measured: model.json (not a regular file)' ;;
    variant-not-live)
      # THE RUN PATH's liveness half (plan 27-02). The shipped tree declares the canary `not-run`
      # (D-75), so the gate never runs the probe -- which means a case that wants the RUN path must
      # plant a `run` manifest, a pinned `live` row and a stand-in probe in ITS OWN scratch tree. That
      # is exactly what keeps every refusal below live and falsifiable while the shipped tree pays
      # nothing for the canary.
      # The base fixture is predictions-differ-zero's tree (a clean closed partition, one agreeing
      # prediction, one measurement), so the ONLY refusals in this run are the two the case means.
      _pd_ledger_inert
      _pd_classpin 2 2 1 1 0 0 1
      _pd_prediction model d-1 X
      _pd_pin model
      _pd_measurement model d-1 X
      _pd_measopen 1
      # The fixture variant id is DASHED, and that is load-bearing rather than cosmetic: the run branch
      # derives the base id with `${vid%%-variant-*}`, which returns the id UNCHANGED when the separator
      # is a dot, so a dotted id would refuse profile-variant-canary-base before the stand-in probe was
      # ever executed and neither of this case's tokens would print. The shipped canary id is dashed
      # for the same underlying reason (cmake/IvsMemmapTable.cmake:241).
      printf 'model intv-selftest-variant-model run\n# reason: selftest stand-in\n' \
        > "$_t/data/expected/profile-variant-canary.ids"
      printf 'model intv-selftest-variant-model .moved 1\n' > "$_t/data/expected/profile-live.ids"
      printf 'rows 1\nlive 1\n' > "$_t/data/expected/profile-live-count.ids"
      mkdir -p "$_t/build/dev/tests"
      # The stand-in's row is the REAL row's shape: `member=` carries the prediction's `observable`
      # label WITH its dot, and `observed=`/`base=` carry the token label WITHOUT it, because the
      # frozen `observable_expected` token is `<token-label>=<token>` (measured: `.video_mob_line_sample`
      # -> `video_mob_line_sample=1`). A stand-in printing `observed=.moved=0` would not exercise the
      # parser the real probe feeds. `covered=3/4` is the short-table shape.
      cat > "$_t/build/dev/tests/ivs_pv_probe_canary" <<'SH'
#!/bin/sh
printf '%s\n' 'covered=3/4'
printf '%s\n' 'field=model variant=intv-selftest-variant-model member=.moved observed=moved=0 base=moved=1 live=0'
exit 0
SH
      chmod +x "$_t/build/dev/tests/ivs_pv_probe_canary"
      _want='-- FAIL profile-variant-covered: 3/4
-- FAIL profile-variant-not-live: intv-selftest-variant-model/.moved
live=0' ;;
    probe-member-absent)
      # The same tree and the same `run` manifest, but the planted probe's output omits the pinned
      # field: a member the variant table does not carry is refused BY NAME rather than left as a
      # compile error, a crash, or a silent zero (plan 27-02, 27-RESEARCH Pitfall 2).
      _pd_ledger_inert
      _pd_classpin 2 2 1 1 0 0 1
      _pd_prediction model d-1 X
      _pd_pin model
      _pd_measurement model d-1 X
      _pd_measopen 1
      printf 'model intv-selftest-variant-model run\n# reason: selftest stand-in\n' \
        > "$_t/data/expected/profile-variant-canary.ids"
      printf 'model intv-selftest-variant-model .moved 1\n' > "$_t/data/expected/profile-live.ids"
      printf 'rows 1\nlive 1\n' > "$_t/data/expected/profile-live-count.ids"
      mkdir -p "$_t/build/dev/tests"
      cat > "$_t/build/dev/tests/ivs_pv_probe_canary" <<'SH'
#!/bin/sh
printf '%s\n' 'covered=4/4'
printf '%s\n' 'field=other variant=intv-selftest-variant-model member=.moved observed=moved=0 base=moved=1 live=0'
exit 0
SH
      chmod +x "$_t/build/dev/tests/ivs_pv_probe_canary"
      _want='-- FAIL profile-variant-member-absent: model/.moved' ;;
    variant-live-token-absent)
      # W23 on the RUN path (27-REVIEW H-3): a probe row that carries NO `live=` token at all must be
      # refused by name, never read as agreement. Before the fix the comparison was guarded by
      # `[ -n "$pv_probe_live" ]`, so this exact tree printed `-- profile pass ... canary=run` at rc 0
      # with nothing compared -- a blank treated as a pass. The row is otherwise well formed
      # (`covered=4/4`, the pinned field, both tokens) so the ONLY thing this case changes is the
      # missing verdict, and the token names it.
      _pd_ledger_inert
      _pd_classpin 2 2 1 1 0 0 1
      _pd_prediction model d-1 X
      _pd_pin model
      _pd_measurement model d-1 X
      _pd_measopen 1
      printf 'model intv-selftest-variant-model run\n# reason: selftest stand-in\n' \
        > "$_t/data/expected/profile-variant-canary.ids"
      printf 'model intv-selftest-variant-model .moved 1\n' > "$_t/data/expected/profile-live.ids"
      printf 'rows 1\nlive 1\n' > "$_t/data/expected/profile-live-count.ids"
      mkdir -p "$_t/build/dev/tests"
      cat > "$_t/build/dev/tests/ivs_pv_probe_canary" <<'SH'
#!/bin/sh
printf '%s\n' 'covered=4/4'
printf '%s\n' 'field=model variant=intv-selftest-variant-model member=.moved observed=moved=0 base=moved=1'
exit 0
SH
      chmod +x "$_t/build/dev/tests/ivs_pv_probe_canary"
      _want='-- FAIL profile-variant-not-live: intv-selftest-variant-model/.moved (no live token)'
      _forbid='-- profile pass ' ;;
    variant-deviation-unrecorded)
      # THE DEVIATION PIN's REFUSING direction (W19/A10, 27-REVIEW H-2). `predictions-differ-one` proves
      # the LEGAL direction -- a difference that is RECORDED (`rows 1`) passes -- and it writes that pin
      # first precisely so it does, so until this case existed NOTHING proved an unrecorded difference is
      # refused. This is that clone with the pin left at the base tree's `rows 0`: the falsifier still
      # reports `differed=1` and limb (e) refuses it by name. The two cases are the pair W19 asks for.
      _pd_ledger_inert
      _pd_classpin 2 2 1 1 0 0 1
      _pd_prediction model d-1 X
      _pd_pin model
      _pd_measurement model d-1 X d-2 Y
      _pd_measopen 1
      _want='-- FAIL profile-deviations-stale: differed (printed 1, expected 0)' ;;
    live-count-stale)
      # Limb (d)'s own count pin (I14, 27-REVIEW H-2): a pin that disagrees with the inventory it counts
      # is refused by name. The base fixture's inventory holds ONE row (the Nyquist log limb's fixture
      # row), so the pin says two.
      _pd_ledger_inert
      _pd_classpin 2 2 1 1 0 0 1
      _pd_prediction model d-1 X
      _pd_pin model
      _pd_measurement model d-1 X
      _pd_measopen 1
      printf 'rows 2\nlive 1\n' > "$_t/data/expected/profile-live-count.ids"
      _want='-- FAIL profile-live-count-stale: rows (printed 1, expected 2)' ;;
    live-inventory-missing)
      # An ABSENT live inventory is a refusal by name, never a zero read (W21/W23, 27-REVIEW H-2).
      _pd_ledger_inert
      _pd_classpin 2 2 1 1 0 0 1
      _pd_prediction model d-1 X
      _pd_pin model
      _pd_measurement model d-1 X
      _pd_measopen 1
      rm -f "$_t/data/expected/profile-live.ids"
      _want='-- FAIL profile-live-inventory-missing: data/expected/profile-live.ids' ;;
    canary-state-blank)
      # W23 on the MANIFEST (27-REVIEW H-2): a third column that is present but BLANK is invisible to
      # awk's whitespace split, so it is detected by the line's own trailing blank and refused by name.
      # One line beyond the base fixture.
      _pd_ledger_inert
      _pd_classpin 2 2 1 1 0 0 1
      _pd_prediction model d-1 X
      _pd_pin model
      _pd_measurement model d-1 X
      _pd_measopen 1
      printf 'model intv-selftest-variant-model \n' \
        > "$_t/data/expected/profile-variant-canary.ids"
      _want='-- FAIL profile-variant-canary-state: model/(blank)' ;;
    measured-field-one-line)
      # THE MEASURED LIMB's reader (27-REVIEW M-1), and a PASSING case on purpose: the fix is that the
      # `field` cell is read by `string(JSON)`, the same parser the falsifier uses, so the figure and
      # the falsifier cannot disagree. This document is written on ONE line with its `rows` FIRST and a
      # ROW carrying its own `"field"` key, which is exactly the shape a line-anchored `sed` got wrong
      # in both directions: it found no `field` at a line start (so it refused a file the falsifier
      # accepted -- measured) and, on a multi-line form of this document, `sed -n 1p` would have
      # attributed the document to the ROW's `other` and counted a field the falsifier never measured.
      # The falsifier accepts this document, so the ONLY thing that can make the case red is the
      # reader; `_forbid` names both wrong answers.
      _pd_ledger_inert
      _pd_classpin 2 2 1 1 0 0 1
      _pd_prediction model d-1 X
      _pd_pin model
      _pd_measopen 1
      mkdir -p "$_t/data/profiles/measurements"
      printf '%s\n' '{"rows": [{"field": "other", "id": "d-1", "observed": "X"}], "field": "model"}' \
        > "$_t/data/profiles/measurements/model.json"
      _ok='-- profile-measured measured=1 unmeasured=0 of=2
measured=1 differed=0'
      _forbid='profile-measured-entry
profile-measured-extra' ;;
    # ---- the Nyquist audit's stand-ins (V-1/V-2/V-3/V-4) ----------------------------------------
    logs-missing)
      # V-1's mandatory negative control: the phase's only substrate that distinguishes a measurement
      # from a transcription of its prediction, deleted. ONE log gone from a tree whose pin still names
      # it is THREE refusals, all honest consequences of one deletion and each naming a different limb:
      # the pin's own stat (`(missing)`), the pin-row->log join, and the `live` inventory recomputed
      # from the logs (the deleted log was the only one naming `model` with `live=1`, so the pin's
      # `live 1` loses its substrate -- V-2's `pin 1, log 0` direction). Before this limb, deleting all
      # 29 logs printed every exit token unchanged (27-VALIDATION.md T1).
      _pv_base
      rm -f "$_t/data/expected/profile-measurement-logs/intv-selftest-variant-model.log"
      _want='-- FAIL profile-logs: data/expected/profile-measurement-logs/intv-selftest-variant-model.log (missing)
-- FAIL profile-logs-row: model/intv-selftest-variant-model
-- FAIL profile-live-log-disagree: model (pin 1, log 0)' ;;
    logs-stale)
      # V-1's edited-log half AND V-3's four-place spelling, in ONE run: the log is rewritten so its
      # digest no longer matches the pin (`-stale`), its `variant=` column disagrees with the pin's
      # column 2 and its own file name, its `member=` disagrees with the pin's column 3, and its
      # `observed=` token disagrees with the measurement row that claims to have been copied from it.
      # Four refusals, four different limbs, one edited line -- the shapes a log edited to match an
      # edited row would have to carry.
      _pv_base
      cat > "$_t/data/expected/profile-measurement-logs/intv-selftest-variant-model.log" <<'LOG'
field=model variant=intv-selftest-variant-other member=.elsewhere observed=Z live=1 table=ivs_stic_params.inc
LOG
      _want='-- FAIL profile-logs-stale: data/expected/profile-measurement-logs/intv-selftest-variant-model.log (printed
-- FAIL profile-logs-variant: model/intv-selftest-variant-model (log intv-selftest-variant-other)
-- FAIL profile-logs-member: model (pin .moved, log .elsewhere)
-- FAIL profile-row-not-from-log: model (measured X, log Z)' ;;
    live-pin-log-disagree)
      # V-2's mandatory negative control, and the audit's T11 exactly: one pin cell flipped to `live 0`
      # AND the count pin flipped to `live 0`, which is the self-consistent PAIR the old gate printed as
      # `live=28` at rc 0. The logs are untouched and still say `live=1`, so the recompute from the logs
      # contradicts the pair by name -- the second substrate V-2 was missing.
      _pv_base
      printf 'model intv-selftest-variant-model .moved 0\n' > "$_t/data/expected/profile-live.ids"
      printf 'rows 1\nlive 0\n' > "$_t/data/expected/profile-live-count.ids"
      _want='-- FAIL profile-live-log-disagree: model (pin 0, log 1)'
      _forbid='-- FAIL profile-live-count-stale' ;;
    logs-inventory-missing)
      # The pin itself, deleted, PLUS a log the pin never named: the two directions of the inventory.
      # An absent pin is refused by name (W21/W23) and never read as "no logs in this tree"; the
      # leftover log is `-extra`, so the pin is an exact inventory and not a subset. Both in one run
      # because neither suppresses the other: the extra scan does not need the pin to be readable.
      _pv_base
      rm -f "$_t/data/expected/profile-measurement-logs.ids"
      printf 'machine=ok profile-index=3\nfield=model variant=intv-selftest-variant-stray member=.moved observed=moved=X live=1 table=ivs_stic_params.inc\n' \
        > "$_t/data/expected/profile-measurement-logs/intv-selftest-variant-stray.log"
      _want='-- FAIL profile-logs-inventory-missing: data/expected/profile-measurement-logs.ids
-- FAIL profile-logs-extra: data/expected/profile-measurement-logs/intv-selftest-variant-stray.log' ;;
    variant-generator-refusals)
      # V-4's anti-deletion guard. The generator limb is the one gate-time limb with no registry row and
      # no case of its own (`grep -c profile-variant-generator data/expected/important-gates.ids` was 0),
      # so deleting it left nothing red. The base fixture's `cmake/` carries the four table stand-ins and
      # NOT the committed script, which is exactly the tree the limb's FIRST branch exists for -- a tree
      # that HAS a `cmake/` and has lost the script is refused by name, and it pays no cmake start.
      # `_gen=1` is the opt-in the depth guard needs; the other two refusals and the liveness guard are
      # planted live on the real tree on every run and are not re-proved here.
      _pv_base
      _gen=1
      _want='-- FAIL profile-variant-generator: cmake/IvsProfileVariant.cmake (missing)' ;;
    canary-missing)
      # W21/W23 on the manifest path: absent evidence is refused BY NAME, never read as "no canary".
      _pv_base
      rm -f "$_t/data/expected/profile-variant-canary.ids"
      _want='-- FAIL profile-variant-canary: data/expected/profile-variant-canary.ids (missing)' ;;
    canary-not-regular)
      # The other W21 shape: a directory where the manifest belongs.
      _pv_base
      rm -f "$_t/data/expected/profile-variant-canary.ids"
      mkdir -p "$_t/data/expected/profile-variant-canary.ids"
      _want='-- FAIL profile-variant-canary: data/expected/profile-variant-canary.ids (not a regular file)' ;;
    canary-fields-two)
      # W20.1's cap is ONE variant and the manifest is where it is enforced: two lines refuse.
      _pv_base
      printf 'model intv-selftest-variant-model run\nother intv-selftest-variant-other run\n' \
        > "$_t/data/expected/profile-variant-canary.ids"
      _want='-- FAIL profile-variant-canary: 2 fields (the canary is one)' ;;
    canary-shape)
      # A line that is not the three-column grammar, refused with the grammar in the token.
      _pv_base
      printf 'model\n' > "$_t/data/expected/profile-variant-canary.ids"
      _want="-- FAIL profile-variant-canary: model (not '<field> <variant-id> <run|not-run>')" ;;
    canary-reason-absent)
      # C6's debt row must carry its reason: `not-run` without a `# reason:` line is refused, so the
      # debt can never be a bare "not run".
      _pv_base
      printf 'model intv-selftest-variant-model not-run\n' \
        > "$_t/data/expected/profile-variant-canary.ids"
      _want='-- FAIL profile-variant-canary-reason: model (absent)' ;;
    covered-include-missing)
      # The declared-not-run branch reads the four REAL base includes; an absent one is refused by name
      # and `covered` cannot be printed as agreement.
      _pv_base
      printf 'model intv-selftest-variant-model not-run\n# reason: selftest stand-in\n' \
        > "$_t/data/expected/profile-variant-canary.ids"
      _want='-- FAIL profile-variant-covered-include: build/dev/core/gen/ivs_profiles.inc (missing)' ;;
    deviations-no-pin)
      # An absent deviation pin is a refusal by name (W19/A10), never `rows 0`.
      _pv_base
      rm -f "$_t/data/expected/profile-deviations.ids"
      _want='-- FAIL profile-deviations-stale: no pin' ;;
    probe-absent)
      # The run path's other half: a `run` manifest whose probe binary is absent is refused by name
      # rather than skipped, so a declared run cannot silently do nothing.
      _pv_run_fixture intv-selftest-variant-model
      _want='-- FAIL profile-variant-not-live: intv-selftest-variant-model (probe absent)' ;;
    canary-base)
      # The DOTTED id the run branch's own comment warns about: `${vid%%-variant-*}` returns the id
      # UNCHANGED when the separator is a dot, so a probe run on the variant as its own base would
      # report `live=0` for the right answer for the wrong reason. Refused by name before the probe runs.
      _pv_run_fixture intv.selftest.variant.model
      mkdir -p "$_t/build/dev/tests"
      printf '#!/bin/sh\nexit 0\n' > "$_t/build/dev/tests/ivs_pv_probe_canary"
      chmod +x "$_t/build/dev/tests/ivs_pv_probe_canary"
      _want='-- FAIL profile-variant-canary-base: intv.selftest.variant.model' ;;
    # ---- the RETARGET limb's stand-ins (plan 29-01, EV-10, W18, W19, W21, W23, I13) -----------
    # Each case builds predictions-differ-zero's CLEAN base tree, lets the REAL generator write the four
    # files from that tree's own two-row ledger, and then makes exactly ONE change -- so the refusal it
    # asserts is the only difference between the tree that passes (`retarget-live`) and the tree that
    # fails. `_ret=1` is the depth guard's per-case opt-in; without it the child would not run the limb
    # at all and every one of these cases would pass vacuously.
    retarget-stale-missing)
      # The forward direction of the lookup compare: a ledger row with no committed lookup row. This is
      # what makes a SHORT lookup reachable -- a limb that only checked "every committed row is valid"
      # would print a smaller `lookup-rows` that agrees with itself.
      _pv_base
      _ret=1
      _pd_retarget model:measurable other:inert-gated || return 1
      grep -v '^other ' "$_t/data/expected/profile-retarget.ids" > "$_d/lk.new"
      mv "$_d/lk.new" "$_t/data/expected/profile-retarget.ids"
      _want='-- FAIL profile-retarget-stale: other (no lookup row)' ;;
    retarget-extra)
      # The reverse direction: a committed row naming a field the ledger does not hold. The two
      # directions are separate limbs because one alone leaves the other unreachable.
      _pv_base
      _ret=1
      _pd_retarget model:measurable other:inert-gated || return 1
      printf 'zz.not.a.field generator-read gate none-measured\n' \
        >> "$_t/data/expected/profile-retarget.ids"
      _want='-- FAIL profile-retarget-stale: zz.not.a.field (no ledger row)' ;;
    retarget-blank)
      # W23 on the fourth column: `none-measured` is a TOKEN and a blank is a refusal, never an absence.
      # A blank cell is invisible to a whitespace split as a fourth FIELD, so it is detected by the
      # row's own cell count -- which is why this case blanks the cell rather than deleting the row.
      _pv_base
      _ret=1
      _pd_retarget model:measurable other:inert-gated || return 1
      awk '!/^#/ && NF && !done && $1 == "other" { $4 = ""; done = 1 } { print }' \
        "$_t/data/expected/profile-retarget.ids" > "$_d/lk.new"
      mv "$_d/lk.new" "$_t/data/expected/profile-retarget.ids"
      _want='-- FAIL profile-retarget-stale: other/4 (blank)' ;;
    retarget-cell)
      # One CELL of one row, with both sides named: `printed` is the REGENERATION (what the run
      # derived from the ledger) and `expected` is the committed file. A per-cell pass that printed only
      # the field name would leave a reader unable to tell which side is wrong.
      _pv_base
      _ret=1
      _pd_retarget model:measurable other:inert-gated || return 1
      awk '!/^#/ && NF && !done && $1 == "other" { $2 = "generator-read"; done = 1 } { print }' \
        "$_t/data/expected/profile-retarget.ids" > "$_d/lk.new"
      mv "$_d/lk.new" "$_t/data/expected/profile-retarget.ids"
      _want='-- FAIL profile-retarget-stale: other/2 (printed generator-unread, expected generator-read)' ;;
    retarget-inventory-missing)
      # An ABSENT lookup is refused by name, never read as "this tree has no rows" (W21/W23).
      _pv_base
      _ret=1
      _pd_retarget model:measurable other:inert-gated || return 1
      rm -f "$_t/data/expected/profile-retarget.ids"
      _want='-- FAIL profile-retarget-inventory-missing: data/expected/profile-retarget.ids' ;;
    retarget-count-stale)
      # `lookup-rows` is the COMMITTED file's data-row count, so a pin that disagrees with it is the
      # finding. This is the shape that makes `lookup-rows=48` a comparison and not a number.
      _pv_base
      _ret=1
      _pd_retarget model:measurable other:inert-gated || return 1
      sed 's/^lookup-rows 2$/lookup-rows 3/' "$_t/data/expected/profile-retarget-count.ids" \
        > "$_d/cnt.new"
      mv "$_d/cnt.new" "$_t/data/expected/profile-retarget-count.ids"
      _want='-- FAIL profile-retarget-count-stale: lookup-rows (printed 2, expected 3)' ;;
    retarget-live)
      # THE LIVENESS CASE (lesson 20). The base tree's ledger holds TWO rows -- one measurable with one
      # dependent id, one inert-gated -- so the correct figures are `lookup-rows=2 deferred-named=1`
      # with `none-measured=1 dependents=1 reversal-words=1`, and the figures are READ from the
      # fixture's own ledger rather than transcribed. Without this case the nine refusals above would
      # all be satisfied by a limb that refused every input, which is the check that cannot fail.
      # `deferred=0 deferred-named=1` is asserted as ONE substring: the two figures sit adjacent on the
      # real tree's line for exactly this reason, and this case proves the adjacency here too.
      _pv_base
      _ret=1
      _pd_retarget model:measurable other:inert-gated || return 1
      _ok='deferred=0 deferred-named=1 lookup-rows=2
-- profile-retarget rows=2 named=1 none-measured=1 dependents=1 reversal-words=1'
      _forbid='profile-retarget-stale
profile-deferred-stale
profile-deferred-reversal' ;;
    deferred-stale-missing)
      # The deferred list's forward direction: a non-measurable ledger field with no committed row.
      _pv_base
      _ret=1
      _pd_retarget model:measurable other:inert-gated || return 1
      grep -v '^other ' "$_t/data/expected/profile-deferred.ids" > "$_d/df.new"
      mv "$_d/df.new" "$_t/data/expected/profile-deferred.ids"
      _want='-- FAIL profile-deferred-stale: other (no deferred row)' ;;
    deferred-extra)
      # The reverse direction: a deferred row naming a field the ledger classes MEASURABLE. This is a
      # different shape from the lookup's `(no ledger row)` on purpose -- the field IS in the ledger, and
      # the finding is that it is not deferred at all.
      _pv_base
      _ret=1
      _pd_retarget model:measurable other:inert-gated || return 1
      printf 'model inert-gated generator-unread generator-unread-gate\n' \
        >> "$_t/data/expected/profile-deferred.ids"
      _want='-- FAIL profile-deferred-stale: model (measurable in the ledger)' ;;
    deferred-reversal)
      # A deferred row whose reversal KEY the vocabulary does not hold: a deferral that names no
      # condition under which it ends is a permanent silence, so the key must resolve by name. The
      # key is changed rather than the vocabulary shortened, so the case proves the row-side limb.
      _pv_base
      _ret=1
      _pd_retarget model:measurable other:inert-gated || return 1
      awk '!/^#/ && NF && !done && $1 == "other" { $4 = "zz-not-a-reversal"; done = 1 } { print }' \
        "$_t/data/expected/profile-deferred.ids" > "$_d/df.new"
      mv "$_d/df.new" "$_t/data/expected/profile-deferred.ids"
      _want='-- FAIL profile-deferred-reversal: other/zz-not-a-reversal' ;;
    # ---- the SEPARABILITY SWEEP limb's stand-ins (plan 30-01, TOOL-14, W19, W23) ------------------
    # Each case builds predictions-differ-zero's CLEAN base tree, lets the REAL generator write the two
    # sweep files from that tree's own ledger + prediction + measurement, and THEN makes exactly ONE
    # change -- so the refusal it asserts is the only difference between the tree that passes
    # (`sweep-live`) and the tree that fails. `_swp=1` is the depth guard's per-case opt-in; without it
    # the child would not run the limb at all and every one of these cases would pass vacuously.
    # The generation comes FIRST and the mutation SECOND in every arm: a mutation made before the call
    # would be overwritten by it, so every case would silently prove nothing.
    sweep-stale-missing)
      # The forward direction of the table compare: a measurable field with no committed sweep row. This
      # is what makes a SHORT table reachable -- a limb that only checked "every committed row is valid"
      # would print a smaller `sweep=` that agrees with itself.
      _pv_base
      _swp=1
      _pd_sweep model:measurable other:inert-gated || return 1
      grep -v '^model ' "$_t/data/expected/profile-sweep.ids" > "$_d/sw.new"
      mv "$_d/sw.new" "$_t/data/expected/profile-sweep.ids"
      _want='-- FAIL profile-sweep-stale: model (no sweep row)' ;;
    sweep-extra)
      # The reverse direction: a committed row naming a field the kind's derivation does not class
      # measurable. Separate from the forward walk because one direction alone leaves the other
      # unreachable.
      _pv_base
      _swp=1
      _pd_sweep model:measurable other:inert-gated || return 1
      printf 'zz.not.a.field ivs_stic_params.inc measured same ivs_stic_params.inc .zz\n' \
        >> "$_t/data/expected/profile-sweep.ids"
      _want='-- FAIL profile-sweep-stale: zz.not.a.field (no measurable field)' ;;
    sweep-cell)
      # One CELL of one row, with both sides named: `printed` is the REGENERATION (what the run derived
      # from the census) and `expected` is the COMMITTED file. A per-cell pass that printed only the
      # field name would leave a reader unable to tell which side is wrong.
      _pv_base
      _swp=1
      _pd_sweep model:measurable other:inert-gated || return 1
      awk '!/^#/ && NF && !done && $1 == "model" { $4 = "moved"; done = 1 } { print }' \
        "$_t/data/expected/profile-sweep.ids" > "$_d/sw.new"
      mv "$_d/sw.new" "$_t/data/expected/profile-sweep.ids"
      _want='-- FAIL profile-sweep-stale: model/4 (printed same, expected moved)' ;;
    sweep-blank)
      # W23 on the measurement column: `not-measured` is a TOKEN and a blank is a refusal, never an
      # absence. A blank MIDDLE cell is invisible to a whitespace split as a missing field, so it is
      # detected by the row's own separator run -- which is why this case blanks the cell rather than
      # deleting the row.
      _pv_base
      _swp=1
      _pd_sweep model:measurable other:inert-gated || return 1
      awk '!/^#/ && NF && !done && $1 == "model" { $3 = ""; done = 1 } { print }' \
        "$_t/data/expected/profile-sweep.ids" > "$_d/sw.new"
      mv "$_d/sw.new" "$_t/data/expected/profile-sweep.ids"
      _want='-- FAIL profile-sweep-stale: model/3 (blank)' ;;
    sweep-inventory-missing)
      # An ABSENT table is refused by name, never read as "this tree has no rows" (W21/W23).
      _pv_base
      _swp=1
      _pd_sweep model:measurable other:inert-gated || return 1
      rm -f "$_t/data/expected/profile-sweep.ids"
      _want='-- FAIL profile-sweep-inventory-missing: data/expected/profile-sweep.ids' ;;
    sweep-count-stale)
      # `sweep` is the COMMITTED table's data-row count, so a pin that disagrees with it is the finding.
      # This is the shape that makes `sweep=1` a comparison and not a number.
      _pv_base
      _swp=1
      _pd_sweep model:measurable other:inert-gated || return 1
      sed 's/^sweep 1$/sweep 3/' "$_t/data/expected/profile-sweep-count.ids" > "$_d/sw.new"
      mv "$_d/sw.new" "$_t/data/expected/profile-sweep-count.ids"
      _want='-- FAIL profile-sweep-count-stale: sweep (printed 1, expected 3)' ;;
    sweep-differ)
      # W19's REACHABILITY half, in the `predictions-differ-one` shape: the fixture as generated agrees
      # (`differed=0`, which `sweep-live` proves), and moving ONE measurement's `observed` must make the
      # sweep line print `differed=1` with `moved=1` in ITS OWN family. A token that can only print 0 is
      # refused (W19) -- that is the defect `deferred` had.
      _pv_base
      _swp=1
      _pd_sweep model:measurable other:inert-gated || return 1
      _pd_measurement model d-1 Y
      _want='-- profile-sweep families=1 measured=1 differed=1
-- profile-sweep-family ivs_stic_params.inc fields=1 members=1 measured=1 moved=1
-- FAIL profile-sweep-stale: model/4 (printed moved, expected same)' ;;
    sweep-unreadable-prediction)
      # WR-02 (30-REVIEW): a prediction that is PRESENT but unreadable has its own name. `EXISTS` is a read
      # test, so the limb used to report this as `(no prediction file)` -- a false statement about the tree
      # that sends a reader looking for a deleted file instead of a permissions or ACL problem. The fixture
      # is a DANGLING SYMLINK rather than a mode-000 file on purpose: `test -e` follows the link and fails
      # and `IS_SYMLINK` sees the link, so the case fires for root and for an ordinary user alike, while a
      # mode-000 file is readable to root and would make the stand-in uid-dependent.
      _pv_base
      _swp=1
      _pd_sweep model:measurable other:inert-gated || return 1
      rm -f "$_t/data/profiles/predictions/model.json"
      ln -s nowhere.json "$_t/data/profiles/predictions/model.json"
      _want='-- FAIL profile-sweep-unreadable: data/profiles/predictions/model.json (not readable)' ;;
    sweep-unreadable-measurement)
      # WR-02's measurement half: the same shape at data/profiles/measurements/. The row is still emitted
      # with `not-measured`, so the cell's own `-stale` line may follow; the named refusal is the one that
      # says what is actually wrong, and it is what this case asserts.
      _pv_base
      _swp=1
      _pd_sweep model:measurable other:inert-gated || return 1
      rm -f "$_t/data/profiles/measurements/model.json"
      ln -s nowhere.json "$_t/data/profiles/measurements/model.json"
      _want='-- FAIL profile-sweep-unreadable: data/profiles/measurements/model.json (not readable)' ;;
    sweep-generate-refused)
      # WR-01 (30-REVIEW): the ONE generation path must VALIDATE BEFORE IT WRITES. A run whose census
      # already holds a refusal used to write the table and its count pin first, and the pair it produced
      # was SELF-CONSISTENT -- the pin was counted from the same truncated row list as the table -- so the
      # documented recovery ("regenerate with -DOUT and move the file in") would move in a short table
      # whose own pin agreed with it (T-30-02's hazard, one level down at the file). This case plants a
      # missing prediction, runs -DOUT into an EMPTY directory, and requires exit 1, the refusal by name
      # and NOTHING written. It then restores the prediction and generates the clean pair, so the child
      # run below is the liveness half: a limb that refused every -DOUT run fails HERE, not passes.
      _pv_base
      _swp=1
      printf 'model measurable\nother inert-gated\n' > "$_d/sweep-classes.ids"
      rm -f "$_t/data/profiles/predictions/model.json"
      mkdir -p "$_d/genout"
      _swgen=0
      cmake -DROOT="$_t" -DCHECK_DIR="$CHECK_DIR" -DSTATE=closed \
        -DCLASSES="$_d/sweep-classes.ids" -DOUT="$_d/genout" \
        -P "$CHECK_DIR/profile-sweep.cmake" > "$_d/gen.refused" 2>&1 || _swgen=$?
      if [ "$_swgen" -eq 0 ]; then
        printf -- '-- FAIL profile-selftest-%s: %s\n' "$_c" 'the refusing -DOUT run exited 0'
        return 1
      fi
      if ! grep -q -F -- '-- FAIL profile-sweep-prediction: model (no prediction file)' \
        "$_d/gen.refused"; then
        printf -- '-- FAIL profile-selftest-%s: %s\n' "$_c" 'the -DOUT run did not refuse by name'
        return 1
      fi
      if [ -n "$(find "$_d/genout" -mindepth 1 -print 2> /dev/null)" ]; then
        printf -- '-- FAIL profile-selftest-%s: %s\n' "$_c" 'the refusing -DOUT run wrote a file'
        return 1
      fi
      _pd_prediction model d-1 X
      _pd_sweep model:measurable other:inert-gated || return 1
      _ok='sweep=1'
      _forbid='-- FAIL profile-sweep-' ;;
    sweep-live)
      # THE LIVENESS CASE (lesson 20). A correct TWO-field fixture must GENERATE a consistent table and
      # the child run must PASS with the figures its own ledger yields -- `sweep=2` on the pass line and
      # `families=1 measured=2 differed=0` on the sweep line, both read from files this case wrote.
      # Without this case the seven refusals above would all be satisfied by a limb that refused every
      # input, which is the check that cannot fail.
      _pd_ledger_multi 2
      _pd_classpin 3 3 1 2 0 0 2
      _pd_prediction m1 d-1 X
      _pd_prediction m2 d-2 Y
      _pd_pin m1
      _pd_pin m2
      _pd_measurement m1 d-1 X
      _pd_measurement m2 d-2 Y
      _pd_measopen 2
      # The LOG chain for the two measured fields, in the base tree's own shape: the Nyquist limb refuses
      # a measured row with no pin row (`profile-logs-row: <field>/(no pin row)`), so a second measurable
      # field owes its pin row, its log and the log's own digest. The base tree's `model` chain stays, so
      # the pin's row count and the live count both move to three and are recomputed here rather than
      # transcribed.
      printf 'm1 intv-selftest-variant-m1 .moved 1\nm2 intv-selftest-variant-m2 .moved 1\n' \
        >> "$_t/data/expected/profile-live.ids"
      printf 'rows 3\nlive 3\n' > "$_t/data/expected/profile-live-count.ids"
      for _sf in m1 m2; do
        if [ "$_sf" = m1 ]; then _so=X; else _so=Y; fi
        _slog="$_t/data/expected/profile-measurement-logs/intv-selftest-variant-$_sf.log"
        printf 'machine=ok profile-index=2\nfield=%s variant=intv-selftest-variant-%s member=.moved observed=%s base=W live=1 table=ivs_stic_params.inc\ncovered=4/4 render=3/3 rows=1\n' \
          "$_sf" "$_sf" "$_so" > "$_slog"
        printf '%s %s\n' "data/expected/profile-measurement-logs/intv-selftest-variant-$_sf.log" \
          "$(cmake -E sha256sum "$_slog" | awk '{ print $1 }')" \
          >> "$_t/data/expected/profile-measurement-logs.ids"
      done
      _swp=1
      _pd_sweep m1:measurable m2:measurable zz:inert-gated || return 1
      _ok='-- profile-sweep families=1 measured=2 differed=0
sweep=2'
      _forbid='-- FAIL profile-sweep-' ;;
    *)
      printf -- '-- FAIL profile-selftest-missing: %s\n' "$_c"
      return 2 ;;
  esac
  # The file list the child sees, built the way run-controls.sh builds one, so the child's FILELIST
  # parameter is a real list of this tree's own files and not the real tree's.
  ( cd "$_t" && find . -type f | sed 's|^\./||' | sort ) > "$_d/filelist" || return 1
  # The child is THIS step, one level deeper, and it is bounded: a step that hung here would hang the
  # gate, and the child is the only place the open-stale branch is reachable at all.
  run_bounded 20 "$_d/wd" "$_d/out" env "PROFILE_SELFTEST_DEPTH=$(( ${PROFILE_SELFTEST_DEPTH:-0} + 1 ))" \
    "PROFILE_SELFTEST_GENERATOR=$_gen" "PROFILE_SELFTEST_RETARGET=$_ret" \
    "PROFILE_SELFTEST_SWEEP=${_swp:-0}" \
    ROOT="$_t" CHECK_DIR="$CHECK_DIR" FILELIST="$_d/filelist" \
    sh "$CHECK_DIR/steps/profile.sh"
  _rc=$?
  if [ "$rb_timed_out" -ne 0 ] || [ -e "$_d/wd.unarmed" ]; then
    printf -- '-- FAIL profile-selftest-%s: %s\n' "$_c" \
      "the bounded run of this step did not return in 20 s"
    return 1
  fi
  # The three parts of the contract, each a NEWLINE-separated list so an expectation may carry a
  # space (plan 26-03: `prediction-missing: model/d-2`). Every existing case's values are single
  # tokens or newline-separated tokens, so the split is byte-compatible with what they carried.
  printf '%s\n' "$_ok" > "$_d/ok.list"
  printf '%s\n' "$_forbid" > "$_d/forbid.list"
  printf '%s\n' "$_want" > "$_d/want.list"
  if [ -z "$_want" ]; then
    # The constructed correct example: it must pass, and passing is not enough -- the numbers on its
    # pass line must be the ones this tree holds, or a harness whose tree never passes would make
    # every other case vacuous while looking green.
    if [ "$_rc" -ne 0 ] || ! grep -q '^-- profile pass ' "$_d/out"; then
      printf -- '-- FAIL profile-selftest-%s: %s\n' "$_c" \
        "the constructed correct tree did not pass (rc=$_rc)"
      return 1
    fi
    if ! _all_present "$_d/out" "$_d/ok.list"; then
      printf -- '-- FAIL profile-selftest-%s: %s\n' "$_c" \
        "the constructed correct tree did not print '$_missing'"
      return 1
    fi
    if _any_present "$_d/out" "$_d/forbid.list"; then
      printf -- '-- FAIL profile-selftest-%s: %s\n' "$_c" \
        "the constructed correct tree printed the forbidden '$_found'"
      return 1
    fi
    return 0
  fi
  if [ "$_rc" -eq 0 ]; then
    printf -- '-- FAIL profile-selftest-%s: %s\n' "$_c" \
      "the mutated tree still passed (rc=0)"
    return 1
  fi
  if ! _all_present "$_d/out" "$_d/want.list"; then
    printf -- '-- FAIL profile-selftest-%s: %s\n' "$_c" "expected '$_missing' and it did not appear"
    return 1
  fi
  if _any_present "$_d/out" "$_d/forbid.list"; then
    printf -- '-- FAIL profile-selftest-%s: %s\n' "$_c" \
      "the mutated tree printed the forbidden '$_found'"
    return 1
  fi
  return 0
}

st_ok=0
st_total=0
# The child guard: at depth 1 the loop is skipped, so a case's run of this step cannot recurse. The
# child still prints the stat, as `0/0` -- it ran no case, which is the honest figure for its own
# scope -- so the merged line's SHAPE never depends on the depth and a reader of a failure dump is
# not looking at two different line grammars.
if [ "${PROFILE_SELFTEST_DEPTH:-0}" -lt 1 ]; then
  # ONE fixture log for every case's scratch tree, and its digest computed ONCE here: the per-case cost
  # is then one `cp` rather than one hasher start per case, and the pin can never be a literal that
  # drifts from the content it names -- the case that EDITS the log (`logs-stale`) is what proves the
  # pin bites. The log is the smallest shape the limb reads: one field line (the pin's column 2 is this
  # file's stem, its `member=` is the pin's column 3, its `observed=` is the base fixture's measurement
  # token, its single `live=1` row is the pin's `live 1`) plus the probe's own two summary lines.
  mkdir -p "$tmp/pvlog"
  cat > "$tmp/pvlog/intv-selftest-variant-model.log" <<'LOG'
machine=ok profile-index=2
field=model variant=intv-selftest-variant-model member=.moved observed=X base=W live=1 table=ivs_stic_params.inc
covered=4/4 render=3/3 rows=1
LOG
  _pv_log_sha=$(cmake -E sha256sum "$tmp/pvlog/intv-selftest-variant-model.log" | awk '{ print $1 }')
  [ -n "$_pv_log_sha" ] || rc=1
  if [ -f "$ROOT/data/expected/profile-selftests.ids" ]; then
    awk '/^#/ { next } NF { print $1 }' "$ROOT/data/expected/profile-selftests.ids" \
      > "$tmp/selftest.names"
  else
    : > "$tmp/selftest.names"
  fi
  if [ ! -s "$tmp/selftest.names" ]; then
    printf -- '-- FAIL profile-selftest-missing: %s\n' data/expected/profile-selftests.ids
    rc=1
  else
    while IFS= read -r _case; do
      st_total=$((st_total + 1))
      if profile_selftest_case "$_case"; then
        st_ok=$((st_ok + 1))
      else
        rc=1
      fi
    done < "$tmp/selftest.names"
  fi
  # The inventory's own count, PINNED (26-REVIEW.md M-5). The denominator used to be whatever the
  # file happened to hold, so deleting a case -- including W19's liveness half,
  # `predictions-differ-zero` -- left `profile-selftest=24/24` green. The pin file is
  # data/expected/profile-selftests-count.ids in the important-gates-count.ids shape; an ABSENT pin
  # is a refusal by name, and a deleted or added case is `-stale`. Read only at depth 0: a child run
  # executes no case and reports `0/0` by design.
  _pin_tot=$(awk '!/^#/ && NF && $1 == "selftests" { print $2; exit }' \
    "$ROOT/data/expected/profile-selftests-count.ids" 2> /dev/null)
  if [ -z "$_pin_tot" ]; then
    printf -- '-- FAIL profile-selftest-count-inventory-missing: %s\n' \
      data/expected/profile-selftests-count.ids
    rc=1
  elif [ "$st_total" != "$_pin_tot" ]; then
    printf -- '-- FAIL profile-selftest-count-stale: selftests (printed %s, expected %s)\n' \
      "$st_total" "$_pin_tot"
    rc=1
  fi
fi

[ "$rc" -eq 0 ] || exit 1
# THE I14 LINE, printed on its OWN line immediately before the pass line and never merged into it: the
# measurement is PRINTED, never implied (I14). `rows-taken-once-and-pinned` is the sentence's first
# half and `no-generated-variant-table-reread` is the half D-75 forces -- the gate reads NO generated
# variant table, so a later generator, value or range change can make a committed row false and the
# gate will not notice. That is stated on every run's output, not only in a phase record.
printf -- '-- profile-measured measured=%s unmeasured=%s of=%s rows-taken-once-and-pinned no-generated-variant-table-reread canary=%s\n' \
  "$x_measured" "$x_unmeasured" "$x_of" "$x_canary"
# ONE printf, so the merged line is a single byte string: frozen prefix, discharge middle, the
# selftest count, the six Phase 27 exit tokens, vocabulary suffix. The order is the header's # Stats:
# line, and it is not reordered here. A child run (depth >= 1) reports `0/0` for the reason the guard
# above states.
if [ "${PROFILE_SELFTEST_DEPTH:-0}" -ge 1 ]; then
  stline='profile-selftest=0/0'
else
  stline="profile-selftest=$st_ok/$st_total"
fi
printf -- '-- profile pass %s %s discharge-rows=%s discharge-resolved=%s debt-sources=%s debt-rows=%s %s covered=%s live=%s measured=%s differed=%s unmeasured=%s canary=%s class-vocab=%s deferral-vocab=%s applicable-vocab=%s discharge-vocab=%s denotation=%s sweep=%s\n' \
  "$kstats" "$clsseg" "$drows" "$dres" "$dsrc" "$drow" "$stline" \
  "$x_covered" "$x_live" "$x_measured" "$x_differed" "$x_unmeasured" "$x_canary" \
  "$cls" "$def" "$app" "$dis" "$den" "$sw"
