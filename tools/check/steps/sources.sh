#!/bin/sh
# SPDX-License-Identifier: MIT
# Step sources: the reference-document registry (kind source) and SRC-token resolution (R5).
# Every SRC-<slug> token in data/**/*.json (except data/sources.json), docs/**/*.md and README.md
# must be an id in data/expected/sources.ids. Paths are anchored at the repository root, so control
# overlays and good-tree copies under tools/check/controls/ are never scanned on the real tree.
# Since plan 21-01 it also runs the closed candidate ledger: the source-candidates kind
# (kinds/source-candidates.cmake and schema/source-candidates.txt) and sources-ledger.cmake for the
# cross-file limbs the schema DSL cannot express. Each inner pass line is filtered out of stdout and
# its stats merged into this step's ONE pass line (the steps/video.sh idiom).
# Tokens: source-* (see kinds/source.cmake and schema/source.txt), source-unknown-ref: <id>, sources-no-files (no data/**/*.json to scan), source-candidates-* (kinds/source-candidates.cmake), source-ledger-* (sources-ledger.cmake), source-verdict-* (sources-ledger.cmake; `-candidate-disposition` and `-duplicate` are the phase-22 code review's CR-01 and WR-03, and `-disposition-vocab` is the phase-22 security audit's F-02 -- the record's disposition vocabulary, now named once), sources-stat-*/sources-stats-token-* (sources-stats.cmake; the `-token-*` pair is the review's CR-02 and judges that file's OWN pass line).
# Stats: sources=<n> refs-verified=<k>/<hashed count> sources-candidates=<n> admissible=<k> source-verdict-rows=<n> prints-rule=<k> ledger-ids=<ledger rows>/<frozen lines> verdict-ids=<verdict rows>/<frozen verdict lines> ledger-freeze=<matched>/<required> ledger-columns=<rows whose three columns were compared>/<ledger rows> rights-joined=<n> fifo-refused=<n> classes-covered=<covered>/<classes> ledger-vocab=<found>/7 forms=<question keys> corpus-no=<`no` verdicts> stic-read-rows=<n> stic-read-agree=<n> stic-read-resolved=<n> sources-selftest=<ok>/<total>.
# The list above is exactly what the pass line carries, in the same order, including the three
# `stic-read-*` numbers merged from the second-read invocation (review L-02: this header used to stop
# at sources-selftest while the line went on to print them).
# Plan 25-03 adds `fifo-refused=<n>` immediately after `rights-joined=<n>`: the spliced
# sources-ledger stats are part of the merged line, so a stat that is not listed here would make this
# header a lie. It is the count of non-regular `data/rights/` entries, from the ONE classification
# W21/F-12 lands (a stat per entry, then one `sh -c 'test -f'` over the zero-size candidates only),
# and `rights-joined` beside it is the liveness limb that stops the count being a reader that refuses
# everything.
# Since plan 21-03 the ledger limb also extracts the verdict block and the frozen forms block from the
# two prose pages, joins each form's basis to the verdict its question key carries under the loose
# grammar the ten committed lines satisfy, and compares data/expected/verdict-corpus.ids in both
# directions. docs/stic/source-forms.md is the third freeze-pin path, so its bytes are compared there
# and nowhere else (one comparison, one name: source-ledger-freeze-stale).
# Since plan 21-02 the ledger limb also joins the rights ledger by slug in both directions, counts the
# classes that hold both a candidate row and a joined rights row, and reads the seven-word mapping
# table out of docs/stic/source-ledger.md. A class short of the count prints one informational
# `source-classes-uncovered: <class>` line and the step still passes: that shortfall is kill
# condition K1, a reported terminal state, and the decision belongs to the plan that owns it.
LC_ALL=C; export LC_ALL
: "${ROOT:?ROOT is not set}"
: "${CHECK_DIR:?CHECK_DIR is not set}"
: "${FILELIST:?FILELIST is not set}"
tmp=$(mktemp -d "${TMPDIR:-/tmp}/sources.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
rc=0

out=$(cmake -DROOT="$ROOT" -DKIND=source -P "$CHECK_DIR/records.cmake" 2>&1) || rc=1
printf '%s\n' "$out" | grep -v '^-- source pass '
sstats=$(printf '%s\n' "$out" | sed -n 's/^-- source pass records=[0-9][0-9]* //p')

# The closed candidate ledger (ORACLE-01, D-59, W11): the kind prints sources-candidates=<n>
# admissible=<k>, both counted from data/sources/candidates.json and from nowhere else. Its whole
# output is kept, because the two counts are re-derived below and compared to this line.
out=$(cmake -DROOT="$ROOT" -DKIND=source-candidates -P "$CHECK_DIR/records.cmake" 2>&1) || rc=1
printf '%s\n' "$out" | grep -v '^-- source-candidates pass '
printf '%s\n' "$out" > "$tmp/cand.out"

# The read-disposition record (VID-09, W14): the source-verdict kind prints source-verdict-rows=<n>
# and prints-rule=<k>, both counted from data/sources/verdict.json and from nowhere else. Its whole
# output is APPENDED to the same temp file the derived-stats limb is handed, so that limb sees both
# kinds' lines and the step still has one -DSTEP_OUT parameter.
out=$(cmake -DROOT="$ROOT" -DKIND=source-verdict -P "$CHECK_DIR/records.cmake" 2>&1) || rc=1
printf '%s\n' "$out" | grep -v '^-- source-verdict pass '
printf '%s\n' "$out" >> "$tmp/cand.out"

# The derived-stats limb (SECURITY.md F-03, ORACLE-01 clause 7, 21-VALIDATION G-04): the counts above
# are re-derived from the two record files by sources-stats.cmake and compared to their kinds' lines,
# and THIS derivation is what the pass line carries. A deleted gate_stat call is refused as
# sources-stat-missing: <token> and a literal in its place as sources-stat-underived: <token>, so the
# phase's exit cannot read a number the records do not hold. The numbers are the step's own and not a
# second opinion printed beside the kinds': the merged line carries one value per count.
out=$(cmake -DROOT="$ROOT" -DCHECK_DIR="$CHECK_DIR" -DSTEP_OUT="$tmp/cand.out" \
  -P "$CHECK_DIR/sources-stats.cmake" 2>&1) || rc=1
printf '%s\n' "$out" | grep -v '^-- sources-stats pass '
cstats=$(printf '%s\n' "$out" | sed -n 's/^-- sources-stats pass //p')

# The cross-file limbs the schema DSL cannot express: the two directions of the set equality
# between the ledger and the frozen list, and the empty guards that stop it being vacuous.
out=$(cmake -DROOT="$ROOT" -DCHECK_DIR="$CHECK_DIR" -P "$CHECK_DIR/sources-ledger.cmake" 2>&1) || rc=1
printf '%s\n' "$out" | grep -v '^-- sources-ledger pass '
lstats=$(printf '%s\n' "$out" | sed -n 's/^-- sources-ledger pass //p')

# The second-read family (21-03, W12), registered as a schema INSTANCE inside this step and not as a
# step of its own: a new schema, a new instance, a new one-column inventory and this third invocation.
# Its stat names carry the `stic-read-` prefix precisely so the CP-1610 family's agree/resolved are not
# shadowed on the one merged pass line.
out=$(cmake -DROOT="$ROOT" -DKIND=second-reader-stic -P "$CHECK_DIR/records.cmake" 2>&1) || rc=1
printf '%s\n' "$out" | grep -v '^-- second-reader-stic pass '
rstats=$(printf '%s\n' "$out" | sed -n 's/^-- second-reader-stic pass records=[0-9][0-9]* //p')

# Registered ids come from the inventory (the record check proves registry and inventory are equal).
: > "$tmp/ids"
if [ -f "$ROOT/data/expected/sources.ids" ]; then
  awk '/^#/ { next } NF { print $1 }' "$ROOT/data/expected/sources.ids" > "$tmp/ids"
fi

# Scanned files: anchored repository-root patterns, existing, sorted.
: > "$tmp/scan"
grep -E -e '^data/.*[.]json$' -e '^docs/.*[.]md$' -e '^README[.]md$' "$FILELIST" | grep -v -x -F 'data/sources.json' | sort -u > "$tmp/cand"
while IFS= read -r f; do
  [ -f "$ROOT/$f" ] && printf '%s\n' "$f" >> "$tmp/scan"
done < "$tmp/cand"
if ! grep -q '^data/' "$tmp/scan"; then
  printf -- '-- FAIL sources-no-files: data/\n'
  exit 1
fi

: > "$tmp/refs"
# Whole-token extraction (EV-03 item 1). The class is [A-Za-z0-9_-] and carries NO dot, and the
# quantifier is +, so the match ends only where the token ends: a truncating class silently turns
# 'SRC-bsr-2609_nope' into the registered 'SRC-bsr-2609' (the step then exits zero) and a
# lowercase-only class ignores 'SRC-Nope-Doc' entirely. The dot is excluded on measurement, not
# taste: 'SRC-[A-Za-z0-9_.-]*[A-Za-z0-9]' swallows a trailing file extension and extracts three
# unregistered tokens from the real tree (SRC-gi-1980-catalog.pdf, SRC-gi-1982-catalog.pdf,
# SRC-gi-cp1600-um-1975.pdf), which would turn the gate red; no registry id contains a dot, and
# this class extracts the same 11 tokens the inventory lists, 0 unregistered.
while IFS= read -r f; do
  grep -a -o -E 'SRC-[A-Za-z0-9_-]+' "$ROOT/$f" >> "$tmp/refs"
done < "$tmp/scan"
sort -u "$tmp/refs" | while IFS= read -r id; do
  grep -q -x -F -e "$id" "$tmp/ids" || printf -- '-- FAIL source-unknown-ref: %s\n' "$id"
done > "$tmp/unknown"
cat "$tmp/unknown"
[ -s "$tmp/unknown" ] && rc=1

# ---- the in-step selftest (lesson 34) --------------------------------------------------------
# A constructed CORRECT tree must pass (limb 1) and four constructed wrong ones must each fail for
# their own stated reason (limb 2). The tree is built here from here-documents and only the two limbs
# are run on it - never this step, which would recurse. The case names come from
# data/expected/sources-selftests.ids, so the inventory and the harness cannot disagree: a name this
# step does not implement is refused by name (sources-selftest-missing).
# Write a scratch verdict record from one or two row lines (each a JSON object, no trailing comma).
# The record is written by a writer rather than by a here-document per case because the cases below
# change one cell at a time: a row is a shell string, and the writer owns the envelope so no case can
# change the top level by accident and be refused for a reason it did not mean.
_verdict_write() {
  _vt=$1
  _vr1=$2
  _vr2=$3
  {
    printf '{\n'
    printf '  "schema_version": 1,\n'
    printf '  "note": "Selftest verdict fixture; no page was opened.",\n'
    printf '  "read_date": "2026-11-28",\n'
    printf '  "verdicts": [\n'
    printf '    %s' "$_vr1"
    if [ -n "$_vr2" ]; then
      printf ',\n    %s' "$_vr2"
    fi
    printf '\n  ]\n}\n'
  } > "$_vt/data/sources/verdict.json"
}

# rb_wd <seconds> <pid> <marker>: the watchdog run_bounded backgrounds. Same shape and same arming
# rule as c-faults.sh's wd_body (review WR-03, lesson 10): the TERM trap is installed BEFORE the sleep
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

# run_bounded <seconds> <marker> <log> <command...>: runs the command with stdin /dev/null and its
# output in <log>, and stops it with TERM if it is still running after <seconds>. The wait for the
# arming marker is bounded (at once, then every 0.01 s, for at most rb_polls polls, never past the
# death of the watchdog); a watchdog that is dead or silent by then is a finding, so <marker>.unarmed
# is written and the command is stopped rather than left to hang. Sets rb_timed_out=1 when the
# watchdog fired and returns the command's own status.
# This is the bound the two W21 cases run under: this step has no timeout anywhere, so a regression in
# the bounded read would hang the gate and the only backstop would be CI's `timeout-minutes`. timeout(1)
# is refused on purpose -- it is not macOS base (it exists only under /opt/homebrew/bin on this host).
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

selftest_case() {
  _c=$1
  _d="$tmp/self/$_c"
  _t="$_d/tree"
  mkdir -p "$_t/data/sources" "$_t/data/expected" "$_t/data/rights" "$_t/data/stic" \
    "$_t/docs/stic" || return 1
  cat > "$_t/data/sources.json" <<'JSON'
{ "sources": [
  { "id": "SRC-scratch-candidate",
    "capture": "hashed",
    "sha256": "0000000000000000000000000000000000000000000000000000000000000000",
    "local_path": "refs/SRC-scratch-candidate.pdf",
    "authority_tier": "tier1-primary-doc" }
] }
JSON
  # TWO candidates: the admissible one the deciding-source rules exercise, and an unreachable one the
  # verdict record needs. A one-row ledger cannot show both directions of the verdict record's id-set
  # equality -- deleting the only record row empties the record (source-verdict-empty) instead of
  # leaving a frozen line with no row -- so the second row is what makes ledger-verdict-id-missing a
  # check rather than an empty-record case. It is `unreachable`, so the deciding-source rules and the
  # admissible count are unmoved.
  # The admissible row's `read_disposition` is `read-allowed-local-cache`, because its verdict row is a
  # READING row and the review's CR-01 join now requires a reading row's candidate to be readable; the
  # `unreachable` row is `not-held` and `not-read`, which is the shape the same join permits. A fixture
  # that kept `not-held` here would be refused for a disagreement the harness itself created.
  cat > "$_t/data/sources/candidates.json" <<'JSON'
{ "schema_version": 1,
  "note": "Selftest ledger fixture; no page was opened.",
  "candidates": [
    { "id": "scratch-candidate", "class": "datasheet", "title": "Selftest candidate document",
      "src_id": "SRC-scratch-candidate", "admissibility": "admissible",
      "read_disposition": "read-allowed-local-cache", "note": "Selftest fixture; no page was opened." },
    { "id": "scratch-second", "class": "datasheet", "title": "Selftest second candidate document",
      "src_id": "SRC-scratch-second", "admissibility": "unreachable",
      "read_disposition": "not-held", "note": "Selftest fixture; no page was opened." }
  ] }
JSON
  printf 'scratch-candidate SRC-scratch-candidate admissible\nscratch-second SRC-scratch-second unreachable\n' \
    > "$_t/data/expected/source-candidates.ids"
  # The rights row and its inventory line, because the join 21-02 landed in sources-ledger.cmake is
  # the first limb that reads data/rights/: without them ledger-good refuses
  # source-ledger-rights-missing: scratch-candidate on a tree this harness itself built. The slug IS
  # the candidate's slug and the source IS its src_id, so the reverse limb prints no orphan either:
  # both directions are quiet on the constructed correct example.
  cat > "$_t/data/rights/scratch-candidate.json" <<'JSON'
{ "id": "scratch-candidate",
  "item": "a selftest candidate document",
  "disposition": "owner-local-only",
  "source": "SRC-scratch-candidate",
  "taken": "nothing",
  "tokens": [],
  "note": "Selftest fixture row, written before any page is opened; owner-local-only because no rights review was performed, and nothing was taken." }
JSON
  cat > "$_t/data/rights/scratch-second.json" <<'JSON'
{ "id": "scratch-second",
  "item": "a selftest second candidate document",
  "disposition": "owner-local-only",
  "source": "SRC-scratch-second",
  "taken": "nothing",
  "tokens": [],
  "note": "Selftest fixture row, written before any page is opened; owner-local-only because no rights review was performed, and nothing was taken." }
JSON
  printf 'scratch-candidate\nscratch-second\n' > "$_t/data/expected/rights.ids"
  # The ledger page the disposition-word limb reads: all seven W11.3 words, so ledger-good passes and
  # ledger-vocab-missing has exactly one word to delete.
  cat > "$_t/docs/stic/source-ledger.md" <<'MD'
# The closed source ledger (selftest tree)

## Disposition words

```
refused-tier: inadmissible-tier
refused-project-own: not-a-document
refused-rights: inadmissible-rights
not-held: unreachable + not-held
held-unread: admissible + not-held
read-partial: admissible + read-allowed-local-cache
read-decides: admissible + read-allowed-local-cache
```

## The read rule

A cleared row admits a citable read, an owner-local-only row admits a local read only, and a refused
row admits no read at all.
MD
  # The two pages 21-03's limbs read, and the corpus pin. The `ledger-sha256:` line is written as a
  # placeholder here and filled with THIS tree's ledger digest after the case block below, so no case
  # is refused for a digest it did not change. The one form names the key the verdict block carries
  # and a slug that is on this tree's frozen list; the pin names the one `no` key.
  cat > "$_t/docs/stic/source-forms.md" <<'MD'
# Selftest extraction forms

One form, written before the page it names was opened.

## Forms

ledger-sha256: PLACEHOLDER
scratch-candidate: rows-per-frame-printed basis=unread pages=1 accept=scratch-accept reject=scratch-reject

## Read order

Read the form before the page that would answer it.

## What is never written

No page text and no verdict.
MD
  # Three answers on three keys, one per verdict the joins distinguish: `no` (the corpus and the
  # not-printed basis), `yes` (the rule's basis) and `partial` (the near-miss a rule may never be
  # upgraded from). The `partial` line is what makes ledger-verdict-partial-upgrade reachable.
  cat > "$_t/docs/stic/reference-notes.md" <<'MD'
# Selftest reference notes

## Page-reading verdict

registers-printed: no (pdf 1)
rows-per-frame-printed: yes (pdf 1)
backtab-format-printed: partial (pdf 1)

## Sources and method

Nothing was read to write this fixture.
MD
  cat > "$_t/data/expected/verdict-corpus.ids" <<'IDS'
registers-printed
IDS
  # The second-read instance and its own one-column inventory, because the third records.cmake
  # invocation runs on this scratch tree too: the row cites the scratch candidate, which is
  # `admissible`, so the constructed correct tree is quiet and one case has one note to change.
  cat > "$_t/data/stic/second-reader.json" <<'JSON'
{ "schema_version": 1,
  "reader": "selftest fixture; no reader ran and no page was opened",
  "method": "selftest fixture; no render and no diff",
  "rows": [
    { "id": "selftest-family", "verdict": "agree", "fields_checked": [ "field" ],
      "pdf": "pdf 1",
      "note": "selftest fixture citing SRC-scratch-candidate" }
  ] }
JSON
  printf 'selftest-family\n' > "$_t/data/expected/stic-second-read-rows.ids"
  # The read-disposition record and its two-column frozen copy (22-01, VID-09). Both are needed by the
  # constructed correct tree: the verdict id-set limb refuses an absent record or an absent copy by
  # name, so without them every case below would fail for a reason it did not mean to change. The two
  # rows are one reading row (`not-printed` on the block's one `no` key, every unused field `-`) and
  # one `not-read` row, so both shapes the kind distinguishes are present in the base tree.
  # The reading row names the one reader row this tree carries (`selftest-family`, written above and
  # present in its own inventory), because 22-02's second-read join refuses a `-` on a row that is not
  # `not-read`: a scratch row left at `-` would turn the constructed CORRECT tree red the moment that
  # join lands, and the case that must pass is the one that proves the join is satisfiable at all.
  _vr_cand='{ "id": "scratch-candidate", "src_id": "SRC-scratch-candidate", "question": "registers-printed", "disposition": "not-printed", "pdf_page": "pdf 1", "paraphrase": "-", "second_read": "selftest-family" }'
  _vr_second='{ "id": "scratch-second", "src_id": "SRC-scratch-second", "question": "-", "disposition": "not-read", "pdf_page": "-", "paraphrase": "-", "second_read": "-" }'
  _verdict_write "$_t" "$_vr_cand" "$_vr_second"
  printf 'scratch-candidate not-printed\nscratch-second not-read\n' \
    > "$_t/data/expected/source-verdict-rows.ids"
  cat > "$_t/data/expected/source-classes.ids" <<'IDS'
application-note
datasheet
part-number-cross-reference
patent
service-manual
trade-press-teardown
IDS
  cat > "$_t/data/expected/source-deciding-tiers.ids" <<'IDS'
tier1-primary-doc
tier2-first-party-adjacent
tier3-service-hw
IDS
  # The authority-tag vocabulary the ceiling is checked against: without it every ceiling line would
  # be refused as an invented tag and the constructed correct tree could not pass.
  cat > "$_t/data/expected/source-authority-tags.ids" <<'IDS'
tier1-primary-doc
tier2-first-party-adjacent
tier3-service-hw
unknown-default-chosen
IDS
  _want=""
  case $_c in
    ledger-good) ;;
    ledger-empty-ids)
      : > "$_t/data/expected/source-candidates.ids"
      _want="-- FAIL source-ledger-empty: data/expected/source-candidates.ids" ;;
    ledger-empty-classes)
      : > "$_t/data/expected/source-classes.ids"
      _want="-- FAIL source-ledger-empty: data/expected/source-classes.ids" ;;
    ledger-class-unknown)
      cat > "$_t/data/sources/candidates.json" <<'JSON'
{ "schema_version": 1,
  "note": "Selftest ledger fixture with one row whose class the vocabulary does not hold.",
  "candidates": [
    { "id": "self-candidate", "class": "datasheet", "title": "Selftest candidate document",
      "src_id": "SRC-self-candidate", "admissibility": "admissible",
      "read_disposition": "read-allowed-local-cache", "note": "Selftest fixture; no page was opened." },
    { "id": "self-unknown", "class": "not-a-class", "title": "Selftest unknown-class row",
      "src_id": "-", "admissibility": "unreachable",
      "read_disposition": "not-held", "note": "Selftest fixture; no page was opened." }
  ] }
JSON
      printf 'scratch-candidate SRC-scratch-candidate admissible\nself-unknown - unreachable\n' \
        > "$_t/data/expected/source-candidates.ids"
      _want="-- FAIL source-candidates-unknown-class:" ;;
    ledger-vocab-missing)
      # One word of the mapping table deleted: the limb must refuse it BY NAME, because a word that
      # quietly vanishes from the table is a W9 surface narrowed without a diff.
      grep -v '^read-decides:' "$_t/docs/stic/source-ledger.md" \
        > "$_t/docs/stic/source-ledger.md.new"
      mv "$_t/docs/stic/source-ledger.md.new" "$_t/docs/stic/source-ledger.md"
      _want="-- FAIL source-ledger-vocab: read-decides" ;;
    ledger-form-stale)
      # Nothing to change here: the forms file is mutated AFTER the pin is re-taken below, so the pin
      # is stale by exactly the byte this case adds. That is the one case where the pin must not be
      # re-taken over the mutated bytes (A3's exception). One comparison, one name: the freeze limb's.
      _want="-- FAIL source-ledger-freeze-stale: docs/stic/source-forms.md" ;;
    ledger-corpus-stale)
      # One `no` verdict line removed from the scratch block while the corpus pin still names it: the
      # pin has a line with no `no` verdict behind it.
      grep -v '^registers-printed: no ' "$_t/docs/stic/reference-notes.md" \
        > "$_t/docs/stic/reference-notes.md.new"
      mv "$_t/docs/stic/reference-notes.md.new" "$_t/docs/stic/reference-notes.md"
      _want="-- FAIL verdict-corpus-stale: registers-printed" ;;
    ledger-second-read-nonadmissible)
      # The one reader row re-cited to a document the closed list does not hold at all: a second read
      # of an unreachable document is refused by name, and the token carries the row and the cite.
      sed 's|SRC-scratch-candidate|SRC-gi-1980-catalog|' "$_t/data/stic/second-reader.json" \
        > "$_t/data/stic/second-reader.json.new"
      mv "$_t/data/stic/second-reader.json.new" "$_t/data/stic/second-reader.json"
      _want="-- FAIL second-reader-stic-non-admissible: selftest-family/SRC-gi-1980-catalog" ;;
    ledger-src-mismatch)
      # Review H-01, the direction the review did NOT demonstrate: the RECORD's `src_id` is moved and
      # the frozen list keeps the committed value, so the two files disagree about one id. A second
      # registry row is written for the new id so the deciding-source rules stay quiet (an id that
      # resolved nowhere would fire source-ledger-src-unresolved first), and the rights row keeps the
      # list's value, so the rights join is quiet too: the column equality is the only reason.
      cat > "$_t/data/sources.json" <<'JSON'
{ "sources": [
  { "id": "SRC-scratch-candidate",
    "capture": "hashed",
    "sha256": "0000000000000000000000000000000000000000000000000000000000000000",
    "local_path": "refs/SRC-scratch-candidate.pdf",
    "authority_tier": "tier1-primary-doc" },
  { "id": "SRC-scratch-other",
    "capture": "hashed",
    "sha256": "0000000000000000000000000000000000000000000000000000000000000000",
    "local_path": "refs/SRC-scratch-other.pdf",
    "authority_tier": "tier1-primary-doc" }
] }
JSON
      sed 's|"src_id": "SRC-scratch-candidate"|"src_id": "SRC-scratch-other"|' \
        "$_t/data/sources/candidates.json" > "$_t/data/sources/candidates.json.new"
      mv "$_t/data/sources/candidates.json.new" "$_t/data/sources/candidates.json"
      _want="-- FAIL source-ledger-src-mismatch: scratch-candidate" ;;
    ledger-admissibility-mismatch)
      # Review H-01, the demonstrated direction: one candidate's `admissibility` is moved in the
      # RECORD while the frozen list keeps the committed value. Nothing else reads the record's
      # admissibility on this tree (the second-read gate reads the list, and the row is no longer
      # `admissible` so the deciding-source rules are skipped), so the column equality is alone.
      sed 's|"admissibility": "admissible"|"admissibility": "unreachable"|' \
        "$_t/data/sources/candidates.json" > "$_t/data/sources/candidates.json.new"
      mv "$_t/data/sources/candidates.json.new" "$_t/data/sources/candidates.json"
      _want="-- FAIL source-ledger-admissibility-mismatch: scratch-candidate" ;;
    ledger-freeze-missing)
      # The pin FILE is deleted after the pin is re-taken (the post-pin hook below), so the limb must
      # refuse the absence by name instead of reading a denominator out of nothing.
      _want="-- FAIL source-ledger-freeze-missing: data/expected/source-ledger-freeze.ids" ;;
    ledger-vocab-page-missing)
      # The page that carries the seven-word mapping table is deleted: the limb must refuse the
      # missing page, not report seven words missing from a page that is not there.
      rm -f "$_t/docs/stic/source-ledger.md"
      _want="-- FAIL source-ledger-vocab-missing: docs/stic/source-ledger.md" ;;
    ledger-vocab-pair)
      # One table line's stored pair names a read_disposition outside the closed vocabulary: the word
      # is present and its pair is not, so the pair limb must refuse it by its WORD.
      sed 's|^held-unread: admissible + not-held$|held-unread: admissible + invented-read|' \
        "$_t/docs/stic/source-ledger.md" > "$_t/docs/stic/source-ledger.md.new"
      mv "$_t/docs/stic/source-ledger.md.new" "$_t/docs/stic/source-ledger.md"
      _want="-- FAIL source-ledger-vocab-pair: held-unread" ;;
    ledger-vocab-denotation)
      # SECURITY.md F-05 (REVIEW L-06), the exploit re-run as a stand-in: `read-decides` is re-pointed at
      # `held-unread`'s pair. Both values stay inside the two closed vocabularies and the word is still
      # present, so the pair limb and the word limb are quiet and the denotation is the only reason.
      sed 's|^read-decides: admissible + read-allowed-local-cache$|read-decides: admissible + not-held|' \
        "$_t/docs/stic/source-ledger.md" > "$_t/docs/stic/source-ledger.md.new"
      mv "$_t/docs/stic/source-ledger.md.new" "$_t/docs/stic/source-ledger.md"
      _want="-- FAIL source-ledger-vocab-denotation: read-decides" ;;
    ledger-form-block-empty)
      # The block's heading is renamed, so the extraction finds no form at all: a renamed delimiter
      # must empty the block and be refused, never quietly match nothing.
      sed 's|^## Forms$|## Frozen forms|' "$_t/docs/stic/source-forms.md" \
        > "$_t/docs/stic/source-forms.md.new"
      mv "$_t/docs/stic/source-forms.md.new" "$_t/docs/stic/source-forms.md"
      _want="-- FAIL source-form-block-empty: docs/stic/source-forms.md" ;;
    ledger-form-format)
      # A block line that is not the digest and not a form: refused by the slug it carries.
      awk '/^## Read order/ && !done { print "scratch-candidate: this line is not a form"; done = 1 } { print }' \
        "$_t/docs/stic/source-forms.md" > "$_t/docs/stic/source-forms.md.new"
      mv "$_t/docs/stic/source-forms.md.new" "$_t/docs/stic/source-forms.md"
      _want="-- FAIL source-form-format: scratch-candidate" ;;
    ledger-form-off-list)
      # A well-formed form on a slug the frozen list does not hold: a form about a document the closed
      # list never named is refused by name.
      awk '/^## Read order/ && !done { print "not-on-the-list: rows-per-frame-printed basis=unread pages=1 accept=x reject=y"; done = 1 } { print }' \
        "$_t/docs/stic/source-forms.md" > "$_t/docs/stic/source-forms.md.new"
      mv "$_t/docs/stic/source-forms.md.new" "$_t/docs/stic/source-forms.md"
      _want="-- FAIL source-form-candidate: not-on-the-list" ;;
    ledger-form-question)
      # A well-formed form on a question key the verdict block does not carry: the join would have
      # nothing to answer, so the key is refused by name.
      awk '/^## Read order/ && !done { print "scratch-candidate: not-a-question-key basis=unread pages=1 accept=x reject=y"; done = 1 } { print }' \
        "$_t/docs/stic/source-forms.md" > "$_t/docs/stic/source-forms.md.new"
      mv "$_t/docs/stic/source-forms.md.new" "$_t/docs/stic/source-forms.md"
      _want="-- FAIL source-form-question: scratch-candidate/not-a-question-key" ;;
    ledger-form-words)
      # A block line over 40 words. The page-text guard runs BEFORE the shape rule, which is the only
      # order in which it can fire: a line that satisfies the shape has seven tokens.
      awk '/^## Read order/ && !done { printf "scratch-candidate:"; for (i = 0; i < 40; i++) printf " word"; printf "\n"; done = 1 } { print }' \
        "$_t/docs/stic/source-forms.md" > "$_t/docs/stic/source-forms.md.new"
      mv "$_t/docs/stic/source-forms.md.new" "$_t/docs/stic/source-forms.md"
      _want="-- FAIL source-form-words: scratch-candidate" ;;
    ledger-form-duplicate)
      # A second form on a question key already in the map: one key, one form, refused by name.
      awk '/^scratch-candidate: rows-per-frame-printed / && !done { print; print "scratch-candidate: rows-per-frame-printed basis=unread pages=1 accept=x reject=y"; done = 1; next } { print }' \
        "$_t/docs/stic/source-forms.md" > "$_t/docs/stic/source-forms.md.new"
      mv "$_t/docs/stic/source-forms.md.new" "$_t/docs/stic/source-forms.md"
      _want="-- FAIL source-form-duplicate: scratch-candidate/rows-per-frame-printed" ;;
    ledger-corpus-missing)
      # No corpus pin at all: a missing pin is a named refusal and never an empty comparison.
      rm -f "$_t/data/expected/verdict-corpus.ids"
      _want="-- FAIL verdict-corpus-missing: data/expected/verdict-corpus.ids" ;;
    ledger-corpus-extra)
      # A `no` verdict with no pin line: the other direction of the corpus equality.
      awk '/^rows-per-frame-printed: yes / && !done { print "extra-printed: no (pdf 1)"; done = 1 } { print }' \
        "$_t/docs/stic/reference-notes.md" > "$_t/docs/stic/reference-notes.md.new"
      mv "$_t/docs/stic/reference-notes.md.new" "$_t/docs/stic/reference-notes.md"
      _want="-- FAIL verdict-corpus-extra: extra-printed" ;;
    ledger-candidate-unhashed)
      # The admissible row's registry entry stops being capture: hashed, so the deciding-source digest
      # rule must refuse it by name even though the id resolves and the tier is inside the ceiling.
      sed 's|"capture": "hashed"|"capture": "fetched"|' "$_t/data/sources.json" \
        > "$_t/data/sources.json.new"
      mv "$_t/data/sources.json.new" "$_t/data/sources.json"
      _want="-- FAIL source-candidates-unhashed: scratch-candidate/SRC-scratch-candidate" ;;
    ledger-tier-vocab)
      # The deciding-tier ceiling names an authority tag the vocabulary does not hold: a ceiling that
      # invented a tag would refuse every real row for the wrong reason.
      printf 'tier9-invented\n' >> "$_t/data/expected/source-deciding-tiers.ids"
      _want="-- FAIL source-ledger-tier-vocab: tier9-invented" ;;
    ledger-tier-ceiling-stale)
      # SECURITY.md F-01, the exploit re-run as a stand-in: a fourth tier is appended to the ceiling, and
      # the tag vocabulary is widened with it so the ceiling's own vocabulary limb stays quiet -- the
      # byte is appended AFTER the pin is re-taken (the post-pin block below), because the finding is
      # the pin. On the real tree the tag already exists, so the pin is the only reason there too.
      printf 'tier4-community\n' >> "$_t/data/expected/source-authority-tags.ids"
      _want="-- FAIL source-ledger-freeze-stale: data/expected/source-deciding-tiers.ids" ;;
    ledger-class-vocab-stale)
      # SECURITY.md F-04, the exploit re-run as a stand-in: the one uncovered class is deleted from the
      # vocabulary after the pin is taken, so the pin is stale by exactly that byte and the limb refuses
      # the file by name. Nothing else reads the deleted line on this tree.
      _want="-- FAIL source-ledger-freeze-stale: data/expected/source-classes.ids" ;;
    ledger-stat-missing)
      # SECURITY.md F-03, limb 2a: the kind's line has `admissible=<k>` deleted, which is the exact
      # shape a deleted gate_stat call produces. The tree is the correct one; the doctoring happens in
      # the stats block below, on the real kind's own output.
      _want="-- FAIL sources-stat-missing: admissible" ;;
    ledger-stat-underived)
      # SECURITY.md F-03, limb 2b: the kind's line carries a value the ledger does not hold, which is
      # what a literal in place of the arithmetic produces. The scratch tree holds one admissible row,
      # so 99 is a number it cannot hold whatever else changes.
      _want="-- FAIL sources-stat-underived: admissible (printed 99, ledger 1)" ;;
    ledger-second-read-stale)
      # Nothing to change here: the second-read instance is mutated AFTER the pin is re-taken below, so
      # the pin is stale by exactly the byte this case adds (the A3 exception shape ledger-form-stale
      # uses). This is the stand-in for the third path 22-01 added to the pin set.
      _want="-- FAIL source-ledger-freeze-stale: data/stic/second-reader.json" ;;
    ledger-verdict-empty)
      # The record emptied: the equality of two empty sets must not pass as agreement, so the limb
      # refuses the absence by name.
      : > "$_t/data/sources/verdict.json"
      _want="-- FAIL source-verdict-empty: data/sources/verdict.json" ;;
    ledger-verdict-id-missing)
      # One record row deleted while its frozen line stays: the direction the frozen copy covers.
      _verdict_write "$_t" "$_vr_cand" ""
      _want="-- FAIL source-verdict-id-missing: scratch-second" ;;
    ledger-verdict-id-extra)
      # The mirrored direction: the frozen line removed while the record row stays. One line out of a
      # two-file equality, which is the same limb as a record row added with no frozen line -- the limb
      # sees the two sets and not which file moved.
      printf 'scratch-candidate not-printed\n' > "$_t/data/expected/source-verdict-rows.ids"
      _want="-- FAIL source-verdict-id-extra: scratch-second" ;;
    ledger-verdict-disposition-mismatch)
      # One cell moved in the record only. `prints-other-part` on a `no` key is a legal pair, so the
      # contradiction join is quiet and the column equality is the only reason.
      sed 's|"disposition": "not-printed"|"disposition": "prints-other-part"|' \
        "$_t/data/sources/verdict.json" > "$_t/data/sources/verdict.json.new"
      mv "$_t/data/sources/verdict.json.new" "$_t/data/sources/verdict.json"
      _want="-- FAIL source-verdict-disposition-mismatch: scratch-candidate" ;;
    ledger-verdict-candidate)
      # A record row for a slug the closed list does not hold, with its frozen line so the id sets stay
      # equal: the candidate join is the only reason.
      _verdict_write "$_t" "$_vr_cand" \
        '{ "id": "scratch-not-a-candidate", "src_id": "SRC-gi-1980-catalog", "question": "-", "disposition": "not-read", "pdf_page": "-", "paraphrase": "-", "second_read": "-" }'
      printf 'scratch-candidate not-printed\nscratch-not-a-candidate not-read\n' \
        > "$_t/data/expected/source-verdict-rows.ids"
      _want="-- FAIL source-verdict-candidate: scratch-not-a-candidate" ;;
    ledger-verdict-question)
      # A key the committed block does not carry: the join would have nothing to answer.
      sed 's|"question": "registers-printed"|"question": "not-a-question-key"|' \
        "$_t/data/sources/verdict.json" > "$_t/data/sources/verdict.json.new"
      mv "$_t/data/sources/verdict.json.new" "$_t/data/sources/verdict.json"
      _want="-- FAIL source-verdict-question: scratch-candidate/not-a-question-key" ;;
    ledger-verdict-contradicts)
      # A `not-printed` row on the block's `yes` key: the answer cannot support the disposition.
      sed 's|"question": "registers-printed"|"question": "rows-per-frame-printed"|' \
        "$_t/data/sources/verdict.json" > "$_t/data/sources/verdict.json.new"
      mv "$_t/data/sources/verdict.json.new" "$_t/data/sources/verdict.json"
      _want="-- FAIL source-verdict-contradicts-record: scratch-candidate/rows-per-frame-printed" ;;
    ledger-verdict-partial-upgrade)
      # A `prints-rule` row on the block's `partial` key: a partial is never upgraded to a rule. The
      # frozen copy moves with the record so the column equality stays quiet.
      _verdict_write "$_t" \
        '{ "id": "scratch-candidate", "src_id": "SRC-scratch-candidate", "question": "backtab-format-printed", "disposition": "prints-rule", "pdf_page": "pdf 1", "paraphrase": "-", "second_read": "selftest-family" }' \
        "$_vr_second"
      printf 'scratch-candidate prints-rule\nscratch-second not-read\n' \
        > "$_t/data/expected/source-verdict-rows.ids"
      _want="-- FAIL source-verdict-partial-upgrade: scratch-candidate/backtab-format-printed" ;;
    ledger-verdict-paraphrase-words)
      # A paraphrase over the frozen 40-word bound. This branch is reachable ONLY here: every real row
      # of this phase carries `-`, so the bound is proved on a constructed row and not on emptiness.
      _p41=$(awk 'BEGIN { printf "one"; for (i = 2; i <= 41; i++) printf " word%d", i }')
      _verdict_write "$_t" \
        "{ \"id\": \"scratch-candidate\", \"src_id\": \"SRC-scratch-candidate\", \"question\": \"registers-printed\", \"disposition\": \"not-printed\", \"pdf_page\": \"pdf 1\", \"paraphrase\": \"$_p41\", \"second_read\": \"-\" }" \
        "$_vr_second"
      _want="-- FAIL source-verdict-paraphrase: scratch-candidate" ;;
    ledger-verdict-paraphrase-quote)
      # A quotation mark in the paraphrase: the other half of the same bound, a different detail. The
      # row is short, so only the mark can be the reason.
      _verdict_write "$_t" \
        '{ "id": "scratch-candidate", "src_id": "SRC-scratch-candidate", "question": "registers-printed", "disposition": "not-printed", "pdf_page": "pdf 1", "paraphrase": "a paraphrase with a \" mark", "second_read": "-" }' \
        "$_vr_second"
      _want="-- FAIL source-verdict-paraphrase: scratch-candidate" ;;
    ledger-verdict-format)
      # A `not-read` row carrying a page number: a row that was never read has no page, refused by
      # field. The frozen copy moves with it so the column equality is quiet.
      _verdict_write "$_t" \
        '{ "id": "scratch-candidate", "src_id": "SRC-scratch-candidate", "question": "-", "disposition": "not-read", "pdf_page": "pdf 1", "paraphrase": "-", "second_read": "-" }' \
        "$_vr_second"
      printf 'scratch-candidate not-read\nscratch-second not-read\n' \
        > "$_t/data/expected/source-verdict-rows.ids"
      _want="-- FAIL source-verdict-format: scratch-candidate/pdf_page" ;;
    ledger-verdict-second-read-missing)
      # A reference that is not a line of the second-read inventory: a reading row claiming a check
      # nothing performed. The count stays one to one, so the unresolvable reference is the only
      # reason this tree is refused.
      sed 's|"second_read": "selftest-family"|"second_read": "not-a-reader-row"|' \
        "$_t/data/sources/verdict.json" > "$_t/data/sources/verdict.json.new"
      mv "$_t/data/sources/verdict.json.new" "$_t/data/sources/verdict.json"
      _want="-- FAIL source-verdict-second-read-missing: scratch-candidate/not-a-reader-row" ;;
    ledger-verdict-second-read-count)
      # Two references against one question: a row may not claim two checks for one field, and the
      # parity is what refuses four questions checked by one row as well.
      sed 's|"second_read": "selftest-family"|"second_read": "selftest-family,selftest-family"|' \
        "$_t/data/sources/verdict.json" > "$_t/data/sources/verdict.json.new"
      mv "$_t/data/sources/verdict.json.new" "$_t/data/sources/verdict.json"
      _want="-- FAIL source-verdict-second-read-count: scratch-candidate" ;;
    ledger-verdict-second-read-disagrees)
      # A `prints-rule` row on the scratch block's `yes` key whose referenced reader row is
      # `resolved`: a disagreement blocks the rule for that field and for no other field, so the token
      # names the key taken from the question list at the reference's own position. The reader row is
      # built from the same here-document the tree already carries, never from a second one.
      _verdict_write "$_t" \
        '{ "id": "scratch-candidate", "src_id": "SRC-scratch-candidate", "question": "rows-per-frame-printed", "disposition": "prints-rule", "pdf_page": "pdf 1", "paraphrase": "-", "second_read": "selftest-family" }' \
        "$_vr_second"
      printf 'scratch-candidate prints-rule\nscratch-second not-read\n' \
        > "$_t/data/expected/source-verdict-rows.ids"
      sed 's|"verdict": "agree"|"verdict": "resolved"|' "$_t/data/stic/second-reader.json" \
        > "$_t/data/stic/second-reader.json.new"
      mv "$_t/data/stic/second-reader.json.new" "$_t/data/stic/second-reader.json"
      _want="-- FAIL source-verdict-second-read-disagrees: scratch-candidate/rows-per-frame-printed" ;;
    verdict-prints-rule-stat)
      # The constructed CORRECT example for the new count: one `prints-rule` row on the block's `yes`
      # key, so sources-stats.cmake derives prints-rule=1 and PASSES. This is the proof that the count
      # is not pinned at zero by construction; the pass branch below requires both the pass and the
      # value, so a count that silently stopped counting cannot satisfy it. Its reference is the
      # tree's one reader row at `agree`, so 22-02's disagreement clause is quiet here and the row is
      # a rule the join permits.
      _verdict_write "$_t" \
        '{ "id": "scratch-candidate", "src_id": "SRC-scratch-candidate", "question": "rows-per-frame-printed", "disposition": "prints-rule", "pdf_page": "pdf 1", "paraphrase": "-", "second_read": "selftest-family" }' \
        "$_vr_second"
      printf 'scratch-candidate prints-rule\nscratch-second not-read\n' \
        > "$_t/data/expected/source-verdict-rows.ids"
      _want="" ;;
    verdict-stat-underived)
      # The same tree, with the kind's line doctored in the stats block below to a value the record
      # does not hold: the shape a literal in place of the arithmetic produces, on the new count.
      _verdict_write "$_t" \
        '{ "id": "scratch-candidate", "src_id": "SRC-scratch-candidate", "question": "rows-per-frame-printed", "disposition": "prints-rule", "pdf_page": "pdf 1", "paraphrase": "-", "second_read": "selftest-family" }' \
        "$_vr_second"
      printf 'scratch-candidate prints-rule\nscratch-second not-read\n' \
        > "$_t/data/expected/source-verdict-rows.ids"
      _want="-- FAIL sources-stat-underived: prints-rule (printed 9, ledger 1)" ;;
    ledger-second-read-bad-pdf)
      # The reader row's page field is not the `pdf <n>` form the schema cannot express, so the hook
      # must refuse it by name.
      sed 's|"pdf": "pdf 1"|"pdf": "page 1"|' "$_t/data/stic/second-reader.json" \
        > "$_t/data/stic/second-reader.json.new"
      mv "$_t/data/stic/second-reader.json.new" "$_t/data/stic/second-reader.json"
      _want="-- FAIL second-reader-stic-format: selftest-family/pdf" ;;
    ledger-second-read-mixed-cite)
      # Review M-05: the one reader row cites the admissible scratch candidate AND a document the
      # closed list does not hold at all. The rule the record states is that the document the row is
      # evidence about must be admissible, so every cite must be; an any-one-cite rule accepted this.
      sed 's|SRC-scratch-candidate|SRC-scratch-candidate and also SRC-gi-1980-catalog|' \
        "$_t/data/stic/second-reader.json" > "$_t/data/stic/second-reader.json.new"
      mv "$_t/data/stic/second-reader.json.new" "$_t/data/stic/second-reader.json"
      _want="-- FAIL second-reader-stic-non-admissible: selftest-family/SRC-gi-1980-catalog" ;;
    ledger-verdict-duplicate)
      # Review H-02: a SECOND line for a question key, placed after the committed one so the corpus
      # pin still sees the first value (an inserted `no` before it would also move the pin, and the
      # case would no longer fail for the duplicate alone). Both the corpus pin and the form join
      # resolve a key to one value, so without the duplicate guard the second line is invisible.
      awk '/^rows-per-frame-printed: yes / && !done { print; print "rows-per-frame-printed: no (pdf 1)"; done = 1; next } { print }' \
        "$_t/docs/stic/reference-notes.md" > "$_t/docs/stic/reference-notes.md.new"
      mv "$_t/docs/stic/reference-notes.md.new" "$_t/docs/stic/reference-notes.md"
      _want="-- FAIL verdict-duplicate: rows-per-frame-printed" ;;
    ledger-verdict-not-read-admissible)
      # Review CR-01, the exploit re-run as a stand-in: a candidate the closed list CAN read --
      # `admissible` + `read-allowed-local-cache` -- recorded as one it never reached. Every reading
      # field is cleared and the frozen copy moves with the record, so every join that reads a
      # `not-read` row is skipped; before the fix this tree passed with every limb green.
      _verdict_write "$_t" \
        '{ "id": "scratch-candidate", "src_id": "SRC-scratch-candidate", "question": "-", "disposition": "not-read", "pdf_page": "-", "paraphrase": "-", "second_read": "-" }' \
        "$_vr_second"
      printf 'scratch-candidate not-read\nscratch-second not-read\n' \
        > "$_t/data/expected/source-verdict-rows.ids"
      _want="-- FAIL source-verdict-candidate-disposition: scratch-candidate" ;;
    ledger-verdict-read-unreachable)
      # Review CR-01, the other direction: a READING row about a document the list cannot reach. The
      # unreachable row is given a question, a page and a resolving second read, so every other limb
      # is quiet and the candidate-disposition comparison is the only reason the tree is refused.
      _verdict_write "$_t" "$_vr_cand" \
        '{ "id": "scratch-second", "src_id": "SRC-scratch-second", "question": "registers-printed", "disposition": "not-printed", "pdf_page": "pdf 1", "paraphrase": "-", "second_read": "selftest-family" }'
      printf 'scratch-candidate not-printed\nscratch-second not-printed\n' \
        > "$_t/data/expected/source-verdict-rows.ids"
      _want="-- FAIL source-verdict-candidate-disposition: scratch-second" ;;
    sources-stats-token-missing)
      # Review CR-02, limb 1: one gate_stat call deleted from sources-stats.cmake's own pass line --
      # the exact exploit, run against a copy of the real checker with exactly that line removed. The
      # tree is the constructed correct one, so the deleted token is the only reason.
      _want="-- FAIL sources-stats-token-missing: source-verdict-rows" ;;
    sources-stats-token-underived)
      # Review CR-02, limb 2: the same call replaced by a literal, so the file's own line would carry
      # a number the records do not hold. The scratch tree holds two verdict rows, so 9 cannot be its
      # derivation whatever else changes.
      _want="-- FAIL sources-stats-token-underived: source-verdict-rows (printed 9, derived 2)" ;;
    ledger-verdict-page-stale)
      # Review WR-01: the page three joins machine-read is now a pin path. Nothing is changed here;
      # the byte is appended AFTER the pin is re-taken (the post-pin block below), so the pin is stale
      # by exactly that byte and the freeze limb names the newly pinned page.
      _want="-- FAIL source-ledger-freeze-stale: docs/stic/reference-notes.md" ;;
    ledger-verdict-copy-duplicate)
      # Review WR-03: a SECOND line for a slug in the frozen verdict copy. The id sets are set
      # comparisons in both directions and the disposition column takes the FIRST match, so this line
      # used to be invisible while the stat read 2/3 and passed; the copy now refuses it by name. The
      # second line carries a different disposition, so only the duplicate guard can be the reason.
      printf 'scratch-candidate not-printed\nscratch-candidate not-read\nscratch-second not-read\n' \
        > "$_t/data/expected/source-verdict-rows.ids"
      _want="-- FAIL source-verdict-duplicate: scratch-candidate" ;;
    ledger-verdict-disposition-vocab)
      # SECURITY.md F-02, the audit's exploit re-run as a stand-in: a disposition word outside the five
      # the joins branch on. The schema no longer lists the words (one source of truth), so this row
      # reaches the join, which refuses it BY NAME instead of falling through every `if/elseif` branch
      # and joining the row to nothing while `prints-rule=0` stayed green. The frozen copy moves with
      # the record, so the column equality is quiet and the vocabulary is the only reason.
      _verdict_write "$_t" \
        '{ "id": "scratch-candidate", "src_id": "SRC-scratch-candidate", "question": "registers-printed", "disposition": "prints-rule-claimed", "pdf_page": "pdf 1", "paraphrase": "-", "second_read": "selftest-family" }' \
        "$_vr_second"
      printf 'scratch-candidate prints-rule-claimed\nscratch-second not-read\n' \
        > "$_t/data/expected/source-verdict-rows.ids"
      _want="-- FAIL source-verdict-disposition-vocab: scratch-candidate" ;;
    sources-ledger-fifo-refused)
      # W21/F-12, the accept half: a FIFO at a slug that is neither a rights row nor a candidate slug
      # (A-25-07), so the named refusal and the count are the only lines it owes. mkfifo, never a
      # write through it -- the write would block, which is the very defect the reader fixes.
      mkfifo "$_t/data/rights/planted.json" || return 1 ;;
    sources-ledger-fifo-regular-not-refused)
      # W21/F-12, the specificity half: the same name as a REGULAR file. A name test would fire here;
      # the classification is a stat plus one `sh -c 'test -f'`, so nothing may fire.
      printf '{}\n' > "$_t/data/rights/planted.json" ;;
    *)
      printf -- '-- FAIL sources-selftest-missing: %s\n' "$_c"
      return 2 ;;
  esac
  # The forms page cites the ledger it was registered against, so its digest line is re-filled from
  # this tree's own bytes after the case mutation: a case is refused for its own finding, not for a
  # digest it did not mean to change.
  _h_led=$(cmake -E sha256sum "$_t/data/sources/candidates.json" | awk '{print $1}')
  awk -v h="$_h_led" '/^ledger-sha256:/ { print "ledger-sha256: " h; next } { print }' \
    "$_t/docs/stic/source-forms.md" > "$_t/docs/stic/source-forms.md.new"
  mv "$_t/docs/stic/source-forms.md.new" "$_t/docs/stic/source-forms.md"
  # Re-take the pin over this case's own bytes, so the freeze is quiet and the case's own finding is
  # the only reason the limb refuses (A3). EIGHT paths, the same eight the real tree pins: the security
  # audit (SECURITY.md F-01, F-04) added the deciding-tier ceiling and the class vocabulary, and 22-01
  # added the verdict record, its frozen copy and the second-read instance. A scratch pin that still
  # named five paths would make every case refuse 5/8 for a reason it did not mean to change.
  # NINE paths since the phase-22 code review (REVIEW.md WR-01): the verdict page three joins read is
  # now pinned, so a scratch pin that named eight would make every case refuse 8/9 for a reason it did
  # not mean to change.
  : > "$_t/data/expected/source-ledger-freeze.ids"
  for _p in data/sources/candidates.json data/expected/source-candidates.ids \
    docs/stic/source-forms.md data/expected/source-deciding-tiers.ids \
    data/expected/source-classes.ids data/sources/verdict.json \
    data/expected/source-verdict-rows.ids data/stic/second-reader.json \
    docs/stic/reference-notes.md; do
    _h=$(cmake -E sha256sum "$_t/$_p" | awk '{print $1}')
    printf '%s %s\n' "$_p" "$_h" >> "$_t/data/expected/source-ledger-freeze.ids"
  done
  # The post-pin mutations: the cases whose finding IS the pin, so the byte is changed after the pin
  # is taken and the pin is deliberately not re-taken (A3's stated exception).
  case $_c in
    ledger-form-stale) printf '# stale byte\n' >> "$_t/docs/stic/source-forms.md" ;;
    ledger-freeze-missing) rm -f "$_t/data/expected/source-ledger-freeze.ids" ;;
    ledger-tier-ceiling-stale)
      printf 'tier4-community\n' >> "$_t/data/expected/source-deciding-tiers.ids" ;;
    ledger-class-vocab-stale)
      grep -v '^trade-press-teardown$' "$_t/data/expected/source-classes.ids" \
        > "$_t/data/expected/source-classes.ids.new"
      mv "$_t/data/expected/source-classes.ids.new" "$_t/data/expected/source-classes.ids" ;;
    ledger-second-read-stale)
      # The third path 22-01 added to the pin, proved live rather than assumed: one byte appended to
      # the second-read instance AFTER its pin is taken, so the freeze limb refuses that path by name
      # and a `verdict` cell flipped without re-taking the line is a finding and not an invisible edit.
      printf '# stale byte\n' >> "$_t/data/stic/second-reader.json" ;;
    ledger-verdict-page-stale)
      # Review WR-01, the exploit re-run: one byte appended to the verdict page AFTER its pin is
      # taken, so a non-`no` answer flipped without re-taking the line is a finding and not an
      # invisible edit. The corpus pin cannot see it -- it covers only the `no` keys.
      printf '# stale byte\n' >> "$_t/docs/stic/reference-notes.md" ;;
  esac
  # The two W21 cases run the same checker under a committed POSIX bound, because a reader that
  # regressed into opening the FIFO would hang HERE and the gate has no timeout anywhere. Every other
  # case keeps its unbounded invocation: only the two cases whose input is a non-regular file need it.
  case $_c in
    sources-ledger-fifo-refused|sources-ledger-fifo-regular-not-refused)
      run_bounded 20 "$_d/wd" "$_d/ledger.out" \
        cmake -DROOT="$_t" -DCHECK_DIR="$CHECK_DIR" -P "$CHECK_DIR/sources-ledger.cmake"
      _lrc=$?
      if [ "$rb_timed_out" -ne 0 ] || [ -e "$_d/wd.unarmed" ]; then
        printf -- '-- FAIL sources-selftest-%s: the bounded read did not return in %s s\n' \
          "$_c" 20
        return 1
      fi
      ;;
    *)
      cmake -DROOT="$_t" -DCHECK_DIR="$CHECK_DIR" -P "$CHECK_DIR/sources-ledger.cmake" \
        > "$_d/ledger.out" 2>&1
      _lrc=$?
      ;;
  esac
  cmake -DROOT="$_t" -DKIND=source-candidates -P "$CHECK_DIR/records.cmake" \
    > "$_d/records.out" 2>&1
  _rrc=$?
  cmake -DROOT="$_t" -DKIND=source-verdict -P "$CHECK_DIR/records.cmake" \
    > "$_d/verdict.out" 2>&1
  _vrc=$?
  cmake -DROOT="$_t" -DKIND=second-reader-stic -P "$CHECK_DIR/records.cmake" \
    > "$_d/second.out" 2>&1
  _src=$?
  # The derived-stats limb (SECURITY.md F-03). Three cases exercise it: the correct tree, where both
  # counts agree with the ledger (the liveness limb), a line with one token deleted -- exactly the
  # shape a deleted gate_stat call produces -- and a line carrying a value the ledger does not hold,
  # which is what a literal in place of the arithmetic produces. The checker is the real one and the
  # input is the real kind's own output doctored by the one byte each exploit changes, so a case is
  # refused for its own reason and not for a tree it did not mean to change.
  _stc=0
  case $_c in
    ledger-good|ledger-stat-missing|ledger-stat-underived|verdict-prints-rule-stat|verdict-stat-underived|sources-stats-token-missing|sources-stats-token-underived)
      # Both kinds' output, concatenated, because sources-stats.cmake reads one inner pass line per
      # kind: a file holding only the candidate line would refuse both verdict tokens as missing.
      cat "$_d/records.out" "$_d/verdict.out" > "$_d/cand.out"
      case $_c in
        ledger-stat-missing) sed 's/ admissible=[0-9][0-9]*//' "$_d/cand.out" > "$_d/cand.new" ;;
        ledger-stat-underived) sed 's/ admissible=[0-9][0-9]*/ admissible=99/' "$_d/cand.out" \
          > "$_d/cand.new" ;;
        verdict-stat-underived) sed 's/ prints-rule=[0-9][0-9]*/ prints-rule=9/' "$_d/cand.out" \
          > "$_d/cand.new" ;;
        # Review CR-02: the checker itself is doctored, because the finding is a deleted (or
        # literal-replaced) gate_stat call in THIS file and no tree input can reproduce it. The copy
        # lives under the case's own temp dir and is run with the same parameters, so the case fails
        # for the one line it removed and for no tree it meant to change.
        sources-stats-token-missing)
          grep -v -F 'gate_stat(source-verdict-rows ' "$CHECK_DIR/sources-stats.cmake" \
            > "$_d/stats.mut.cmake" ;;
        sources-stats-token-underived)
          sed 's|gate_stat(source-verdict-rows "${mout}")|gate_stat(source-verdict-rows "9")|' \
            "$CHECK_DIR/sources-stats.cmake" > "$_d/stats.mut.cmake" ;;
      esac
      [ -f "$_d/cand.new" ] && mv "$_d/cand.new" "$_d/cand.out"
      _stats_script="$CHECK_DIR/sources-stats.cmake"
      [ -f "$_d/stats.mut.cmake" ] && _stats_script="$_d/stats.mut.cmake"
      cmake -DROOT="$_t" -DCHECK_DIR="$CHECK_DIR" -DSTEP_OUT="$_d/cand.out" \
        -P "$_stats_script" > "$_d/stats.out" 2>&1
      _stc=$?
      ;;
    *) : > "$_d/stats.out" ;;
  esac
  cat "$_d/ledger.out" "$_d/records.out" "$_d/verdict.out" "$_d/second.out" "$_d/stats.out" \
    > "$_d/out"
  case $_c in
    ledger-good|verdict-prints-rule-stat|sources-ledger-fifo-refused|sources-ledger-fifo-regular-not-refused)
    if [ "$_lrc" -eq 0 ] && [ "$_rrc" -eq 0 ] && [ "$_vrc" -eq 0 ] && [ "$_src" -eq 0 ] \
      && [ "$_stc" -eq 0 ] && grep -q '^-- sources-ledger pass ' "$_d/out"; then
      # verdict-prints-rule-stat is the constructed correct example for the NEW count: passing is not
      # enough, the derived number must be the one the tree holds.
      if [ "$_c" = verdict-prints-rule-stat ] \
        && ! grep -q -E '^-- sources-stats pass .*prints-rule=1' "$_d/out"; then
        printf -- '-- FAIL sources-selftest-%s: %s\n' "$_c" \
          "the derived prints-rule count was not 1 on a tree holding one"
        return 1
      fi
      # W21/F-12's two stand-ins. Both are pass-branch cases -- the run they judge exits 0 -- so each
      # assertion is its own grep and a missing assertion is a named failure, never a silent pass.
      # `fifo-refused` and `rights-joined` are grepped INDEPENDENTLY: gate_stat appends in call order,
      # so one order-dependent regex would be a different check from the two the plan states.
      case $_c in
        sources-ledger-fifo-refused)
          if ! grep -q -F -e 'source-ledger-fifo-refused: data/rights/planted.json' "$_d/out"; then
            printf -- '-- FAIL sources-selftest-%s: %s\n' "$_c" "the planted FIFO was not named"
            return 1
          fi
          if ! grep -q 'fifo-refused=1' "$_d/out"; then
            printf -- '-- FAIL sources-selftest-%s: %s\n' "$_c" "the planted FIFO was not counted"
            return 1
          fi
          if ! grep -q 'rights-joined=2' "$_d/out"; then
            printf -- '-- FAIL sources-selftest-%s: %s\n' "$_c" \
              "rights-joined moved on the run that refused the FIFO (a reader that refuses everything)"
            return 1
          fi
          # The planted value must reach the gate log: the case's own ledger output is captured in
          # $_d/out and discarded with the temp dir, so on a committed artifact the clean tree's 0
          # would be the only `fifo-refused` a run ever printed. This line lands before the step's own
          # pass line (printed after the case loop), so the gate log carries fifo-refused=1 too. It is
          # a `sources-selftest-` prefixed informational line, not a stat: gate.sh extracts tokens only
          # from `^-- <step> pass `, so it cannot be mistaken for one.
          printf -- 'sources-selftest-fifo-refused: fifo-refused=1 rights-joined=2\n'
          ;;
        sources-ledger-fifo-regular-not-refused)
          if [ "$(grep -c 'fifo-refused:' "$_d/out")" -ne 0 ]; then
            printf -- '-- FAIL sources-selftest-%s: %s\n' "$_c" \
              "a regular file with the planted name was refused (a name test, not a stat)"
            return 1
          fi
          if ! grep -q 'fifo-refused=0' "$_d/out"; then
            printf -- '-- FAIL sources-selftest-%s: %s\n' "$_c" "fifo-refused was not 0"
            return 1
          fi
          ;;
      esac
      return 0
    fi
    printf -- '-- FAIL sources-selftest-%s: %s\n' "$_c" \
      "the constructed correct tree did not pass (ledger rc=$_lrc records rc=$_rrc verdict rc=$_vrc second rc=$_src)"
    return 1
    ;;
  esac
  if [ "$_lrc" -eq 0 ] && [ "$_rrc" -eq 0 ] && [ "$_vrc" -eq 0 ] && [ "$_src" -eq 0 ] \
    && [ "$_stc" -eq 0 ]; then
    printf -- '-- FAIL sources-selftest-%s: %s\n' "$_c" \
      "the mutated tree still passed (ledger rc=$_lrc records rc=$_rrc verdict rc=$_vrc stats rc=$_stc)"
    return 1
  fi
  if grep -q -F -e "$_want" "$_d/out"; then
    return 0
  fi
  printf -- '-- FAIL sources-selftest-%s: %s\n' "$_c" "expected '$_want' and it did not appear"
  return 1
}

st_ok=0
st_total=0
if [ -f "$ROOT/data/expected/sources-selftests.ids" ]; then
  awk '/^#/ { next } NF { print $1 }' "$ROOT/data/expected/sources-selftests.ids" \
    > "$tmp/selftest.names"
else
  : > "$tmp/selftest.names"
fi
if [ ! -s "$tmp/selftest.names" ]; then
  printf -- '-- FAIL sources-selftest-missing: %s\n' data/expected/sources-selftests.ids
  rc=1
else
  while IFS= read -r _case; do
    st_total=$((st_total + 1))
    if selftest_case "$_case"; then
      st_ok=$((st_ok + 1))
    else
      rc=1
    fi
  done < "$tmp/selftest.names"
fi

[ "$rc" -eq 0 ] || exit 1
[ -n "$sstats" ] && [ -n "$cstats" ] && [ -n "$lstats" ] && [ -n "$rstats" ] || exit 1
printf -- '-- sources pass %s %s %s %s sources-selftest=%s/%s\n' \
  "$sstats" "$cstats" "$lstats" "$rstats" "$st_ok" "$st_total"
