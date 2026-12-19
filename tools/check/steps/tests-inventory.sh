#!/bin/sh
# SPDX-License-Identifier: MIT
# Step tests-inventory: pure checker over the TAP result files the c-tests step wrote (D-17,
# RUN-03). Reads only the results dir and $ROOT/data/expected/; never builds. It also folds the
# in-step self-tests of the verify-targets, capture, capture-lane and owner-content sweep helpers:
# those run on synthetic fixtures in scratch trees and read no owner file, so the step stays
# hermetic and the control runner can still drive it with text overlays. Results dir: IVS_GATE_DIR (set
# by tools/gate.sh, and by the control runner to its tree's build/gate), else $ROOT/build/gate,
# the same default the producer c-tests uses (review IN-07); build/gate below names it.
# Presets: dev release. Suites: stems of data/expected/tests/*.ids (first token per non-#
# line is an expected id; a second token `skip-ok` permits that id to be skipped).
# Per preset: build/gate/NONCE must exist; the `Test #N: <name>` lines of
# build/gate/<preset>/ctest-list.txt must equal the suite set. Per suite and preset:
# build/gate/<preset>/<suite>.txt must exist, carry the header `# suite=<s> nonce=<NONCE>`,
# a `1..N` plan equal to its result lines and a trailer whose counts match; ids are unique,
# none failed, and the result id set equals the ids file; every `# source <path> <sha256>`
# line is re-hashed.
# Tokens: tests-missing, tests-unlisted, tests-duplicate, tests-unexpected-skip, tests-stale,
#   tests-truncated, tests-plan-mismatch, tests-failed, tests-suite-missing,
#   tests-inventory-empty, tests-ctest-drift, tests-vectors-digest, verify-targets-empty,
#   verify-targets-unrunnable, verify-targets-selftest-missing, verify-targets-selftest-inventory.
#   Plan 95-02 folds the capture helper in, so its tokens are this step's too: capture-selftest-unrunnable,
#   capture-selftest-missing, capture-selftest-inventory, and the case tokens capture-frame-format,
#   capture-frame-geometry, capture-frame-uniform, capture-pcm-header, capture-pcm-silent,
#   capture-content-path-refused, capture-media-missing, capture-stub-unreadable,
#   capture-decoder-unavailable, capture-zero-capture and capture-zero-capture-unmeasured.
#   Plan 95-03 (review WR-06) folds the lane's orchestration self-test in too, so its tokens are this
#   step's: capture-lane-selftest, capture-lane-selftest-missing, capture-lane-selftest-inventory and
#   capture-lane-selftest-unrunnable, plus the case token capture-lane-case.
#   Plan 97-02 folds the owner-content sweep's self-test in, so its tokens are this step's too:
#   sweep-selftest-unrunnable, sweep-selftest-missing, sweep-selftest-inventory and the case token
#   sweep-case.
# Stats: tests-expected=<ids x presets> tests-executed=<n> tests-skipped=<k> tests-missing=0.
# Output (plan 07-10, D-31): before the pass line (and before any FAIL line) one line
#   `-- SKIPPED <preset>/<suite>/<id>: <reason>` per skipped id and preset, the reason being the text
#   after `# SKIP` in the result line; the number of such lines equals `tests-skipped=`.
LC_ALL=C; export LC_ALL
: "${ROOT:?ROOT is not set}"
: "${CHECK_DIR:?CHECK_DIR is not set}"
: "${FILELIST:?FILELIST is not set}"
tmp=$(mktemp -d "${TMPDIR:-/tmp}/tests-inventory.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
find="$tmp/findings"
: > "$find"
bad() { printf '%s %s\n' "$1" "$2" >> "$find"; }

presets="dev release"
gate=${IVS_GATE_DIR:-$ROOT/build/gate}

# Suites and their expected ids.
: > "$tmp/suites"
for f in "$ROOT"/data/expected/tests/*.ids; do
  [ -f "$f" ] || continue
  basename "$f" .ids >> "$tmp/suites"
done
sort -u "$tmp/suites" -o "$tmp/suites"
[ -s "$tmp/suites" ] || bad tests-inventory-empty "data/expected/tests"
expected=0
for s in $(cat "$tmp/suites"); do
  awk '/^#/ { next } NF { print $1 }' "$ROOT/data/expected/tests/$s.ids" | sort -u > "$tmp/$s.want"
  awk '/^#/ { next } NF >= 2 && $2 == "skip-ok" { print $1 }' "$ROOT/data/expected/tests/$s.ids" \
    | sort -u > "$tmp/$s.skipok"
  n=$(grep -c . "$tmp/$s.want")
  [ "$n" -gt 0 ] || bad tests-inventory-empty "$s"
  for p in $presets; do expected=$((expected + n)); done
done

nonce=
if [ -f "$gate/NONCE" ]; then
  nonce=$(head -n 1 "$gate/NONCE")
fi
[ -n "$nonce" ] || bad tests-stale "NONCE"

executed=0
skipped=0
: > "$tmp/sources"
: > "$tmp/skipped.lines"
for p in $presets; do
  # ctest -N listing against the suite set.
  if [ -f "$gate/$p/ctest-list.txt" ]; then
    sed -n 's/^[[:space:]]*Test[[:space:]]*#[0-9][0-9]*:[[:space:]]*\([^[:space:]]*\).*$/\1/p' \
      "$gate/$p/ctest-list.txt" | sort -u > "$tmp/ctest.$p"
  else
    : > "$tmp/ctest.$p"
    bad tests-ctest-drift "$p/ctest-list.txt"
  fi
  for name in $(comm -3 "$tmp/suites" "$tmp/ctest.$p" | tr -d '\t'); do
    bad tests-ctest-drift "$p/$name"
  done

  for s in $(cat "$tmp/suites"); do
    f="$gate/$p/$s.txt"
    if [ ! -f "$f" ]; then
      bad tests-suite-missing "$p/$s"
      continue
    fi
    awk -v suite="$s" -v nonce="$nonce" -v tag="$p/$s" '
      function tok(t, d) { print t " " d }
      /^# suite=[^ ]* nonce=/ {
        if (header) { tok("tests-stale", tag " (second header)") }
        header = 1
        split($2, a, "="); split($3, b, "=")
        if (a[2] != suite || b[2] != nonce || NF != 3) { tok("tests-stale", tag) }
        next
      }
      /^# suite=[^ ]* executed=[0-9]* skipped=[0-9]* failed=[0-9]*$/ {
        trailer = 1
        split($3, e, "="); split($4, k, "="); split($5, x, "=")
        t_exec = e[2] + 0; t_skip = k[2] + 0; t_fail = x[2] + 0
        next
      }
      /^# source / {
        if (NF != 4) { tok("tests-vectors-digest", tag " (malformed source line)"); next }
        print "SOURCE " $3 " " $4
        next
      }
      /^#/ { next }
      /^1\.\.[0-9][0-9]*$/ {
        if (plan != "") { tok("tests-plan-mismatch", tag " (second plan)") }
        plan = substr($0, 4) + 0
        next
      }
      /^ok [0-9][0-9]* [^ ]/ || /^not ok [0-9][0-9]* [^ ]/ {
        if (trailer) { tok("tests-truncated", tag " (result after trailer)") }
        n++
        if ($1 == "ok") { num = $2; id = $3; skip = ($4 == "#" && $5 == "SKIP") }
        else { num = $3; id = $4; skip = 0; nfail++; tok("tests-failed", tag "/" id) }
        if (num + 0 != n) { tok("tests-plan-mismatch", tag " (result " num " out of sequence)") }
        if (id in seen) { tok("tests-duplicate", tag "/" id) }
        seen[id] = 1
        if (skip) {
          r = ""
          for (i = 6; i <= NF; i++) r = r (i > 6 ? " " : "") $i
          if (r == "") r = "no reason given"
          nskip++; print "SKIP " id " " r
        } else { nexec++; print "RUN " id }
        next
      }
      NF { tok("tests-truncated", tag " (unparsed line " NR ")") }
      END {
        if (!header) { tok("tests-stale", tag " (no header)") }
        if (!trailer) { tok("tests-truncated", tag) }
        if (plan == "" || plan + 0 != n) { tok("tests-plan-mismatch", tag " (plan " plan ", results " n ")") }
        else if (trailer && (t_exec != nexec || t_skip != nskip || t_fail != nfail)) {
          tok("tests-plan-mismatch", tag " (trailer counts)")
        }
        print "SUMMARY " nexec + 0 " " nskip + 0
      }' "$f" > "$tmp/awk.out"

    : > "$tmp/have"
    : > "$tmp/skips"
    while IFS= read -r l; do
      set -f
      # shellcheck disable=SC2086
      set -- $l
      set +f
      case $1 in
        RUN) printf '%s\n' "$2" >> "$tmp/have" ;;
        SKIP)
          printf '%s\n' "$2" >> "$tmp/have"
          printf '%s\n' "$2" >> "$tmp/skips"
          # The reason is everything after the id: the text after `# SKIP` in the result line.
          r=${l#SKIP }
          r=${r#* }
          printf '%s/%s/%s: %s\n' "$p" "$s" "$2" "$r" >> "$tmp/skipped.lines"
          ;;
        SOURCE) printf '%s %s\n' "$2" "$3" >> "$tmp/sources" ;;
        SUMMARY) executed=$((executed + $2)); skipped=$((skipped + $3)) ;;
        *) bad "$1" "${l#* }" ;;
      esac
    done < "$tmp/awk.out"
    sort -u "$tmp/have" -o "$tmp/have"
    sort -u "$tmp/skips" -o "$tmp/skips"
    for id in $(comm -23 "$tmp/$s.want" "$tmp/have"); do bad tests-missing "$p/$s/$id"; done
    for id in $(comm -13 "$tmp/$s.want" "$tmp/have"); do bad tests-unlisted "$p/$s/$id"; done
    for id in $(comm -23 "$tmp/skips" "$tmp/$s.skipok"); do bad tests-unexpected-skip "$p/$s/$id"; done
  done
done

# Re-hash every vector source named by a result file.
sort -u "$tmp/sources" -o "$tmp/sources"
while IFS= read -r l; do
  path=${l% *}
  want=${l#* }
  case $path in
    /*|*..*|*[!A-Za-z0-9._/-]*) bad tests-vectors-digest "$path (bad path)"; continue ;;
  esac
  if [ ! -f "$ROOT/$path" ]; then
    bad tests-vectors-digest "$path (missing)"
    continue
  fi
  got=$(cmake -E sha256sum "$ROOT/$path" 2> /dev/null) || { bad tests-vectors-digest "$path (hash failed)"; continue; }
  got=${got%% *}
  [ "$got" = "$want" ] || bad tests-vectors-digest "$path"
done < "$tmp/sources"

# One visible line per skipped id and preset (plan 07-10, D-31), in the order preset, suite, id of
# the loop above; not a finding and not a FAIL line, so the gate's FAIL summary ignores it. The
# `tests-skipped=` token below counts the same ids.
while IFS= read -r l; do
  printf -- '-- SKIPPED %s\n' "$l"
done < "$tmp/skipped.lines"

# The vacuity audit (VAC-01, plan 94-05). A verify is only an assertion if the target it selects
# exists: tools/check/verify-targets.sh reads data/expected/verify-targets.ids, evaluates every row
# in list mode and refuses a row whose count is zero. It rides inside this step so no new gate step
# id is added, and its findings are folded into $find so the step's pass line stays last.
# Fold a helper's `-- FAIL <token>: <detail>` lines into $find and print its informational
# `-- verify-targets ` lines. A non-zero exit with no FAIL line would be silent, so it becomes a
# verify-targets-unrunnable finding naming the exit code.
fold_verify_targets() {
  vt_out=$1
  vt_rc=$2
  awk '/^-- verify-targets /{ print }' "$vt_out"
  while IFS= read -r vt_l; do
    case $vt_l in
      '-- FAIL '*)
        vt_r=${vt_l#-- FAIL }
        vt_tok=${vt_r%%:*}
        vt_det=${vt_r#*:}
        vt_det=${vt_det# }
        printf '%s %s\n' "$vt_tok" "$vt_det" >> "$find"
        ;;
    esac
  done < "$vt_out"
  if [ "$vt_rc" -ne 0 ] && ! grep -q '^-- FAIL ' "$vt_out"; then
    bad verify-targets-unrunnable "helper exited $vt_rc"
  fi
}

# Committed stand-ins (VAC-01): in-step cases, not a control directory, because the phase's control
# delta is frozen at +2. Every case passes the helper a self-contained root under $tmp, so it
# resolves in the real tree and in the control good tree alike and never names a file the good tree
# does not carry. Each passing case records its name in $tmp/vt-ran; the --selftests call below
# refuses an inventory name this run did not pass, so a renamed or deleted case cannot leave an
# important-gates registry row resolving.
: > "$tmp/vt-ran"
mkdir -p "$tmp/vtroot/data/expected/tests"
printf 'x-one-token\n' > "$tmp/vtroot/data/expected/tests/case.ids"

# 1. An inventory with no rows is refused by name.
vt_ok=1
printf '# no rows\n' > "$tmp/vt-empty.ids"
if sh "$CHECK_DIR/verify-targets.sh" "$tmp/vt-empty.ids" "$tmp/vtroot" > "$tmp/vt-c1.out" 2>&1; then
  vt_ok=0
fi
grep -q -F -e "-- FAIL verify-targets-empty: $tmp/vt-empty.ids" "$tmp/vt-c1.out" || vt_ok=0
if [ "$vt_ok" -eq 1 ]; then
  printf '%s\n' verify-targets-inventory-empty >> "$tmp/vt-ran"
else
  bad verify-targets-inventory-empty "empty inventory not refused"
fi

# 2. A zero-match row is refused by name.
vt_ok=1
printf 'x-empty grep data/expected/tests/case.ids:no-such-id-phase94\n' > "$tmp/vt-zero.ids"
if sh "$CHECK_DIR/verify-targets.sh" "$tmp/vt-zero.ids" "$tmp/vtroot" > "$tmp/vt-c2.out" 2>&1; then
  vt_ok=0
fi
grep -q -F -e '-- FAIL verify-targets-empty: x-empty' "$tmp/vt-c2.out" || vt_ok=0
if [ "$vt_ok" -eq 1 ]; then
  printf '%s\n' verify-targets-empty >> "$tmp/vt-ran"
else
  bad verify-targets-empty "zero-match row not refused"
fi

# 3. A one-match row passes with count=1 (the boundary is not "reject everything").
vt_ok=1
printf 'x-one grep data/expected/tests/case.ids:x-one-token\n' > "$tmp/vt-one.ids"
sh "$CHECK_DIR/verify-targets.sh" "$tmp/vt-one.ids" "$tmp/vtroot" > "$tmp/vt-c3.out" 2>&1 || vt_ok=0
grep -q -F -e '-- verify-targets x-one kind=grep count=1' "$tmp/vt-c3.out" || vt_ok=0
if [ "$vt_ok" -eq 1 ]; then
  printf '%s\n' verify-targets-one-match >> "$tmp/vt-ran"
else
  bad verify-targets-empty "one-match row not accepted"
fi

# 4. A selector that escapes the tree is refused as unrunnable.
vt_ok=1
printf 'x-escape grep ../etc/passwd:x\n' > "$tmp/vt-bad.ids"
if sh "$CHECK_DIR/verify-targets.sh" "$tmp/vt-bad.ids" "$tmp/vtroot" > "$tmp/vt-c4.out" 2>&1; then
  vt_ok=0
fi
grep -q -F -e '-- FAIL verify-targets-unrunnable: x-escape' "$tmp/vt-c4.out" || vt_ok=0
if [ "$vt_ok" -eq 1 ]; then
  printf '%s\n' verify-targets-unrunnable >> "$tmp/vt-ran"
else
  bad verify-targets-unrunnable "escaping selector not refused"
fi

# 5. A grep selector whose literal is empty is refused as unrunnable: an empty `grep -F -e ""`
#    matches every line, so the row would pass with the file's line count instead of selecting
#    nothing (review WR-01).
vt_ok=1
printf 'x-literal grep data/expected/tests/case.ids:\n' > "$tmp/vt-lit.ids"
if sh "$CHECK_DIR/verify-targets.sh" "$tmp/vt-lit.ids" "$tmp/vtroot" > "$tmp/vt-c6.out" 2>&1; then
  vt_ok=0
fi
grep -q -F -e '-- FAIL verify-targets-unrunnable: x-literal empty literal' "$tmp/vt-c6.out" || vt_ok=0
if [ "$vt_ok" -eq 1 ]; then
  printf '%s\n' verify-targets-unrunnable-literal >> "$tmp/vt-ran"
else
  bad verify-targets-unrunnable-literal "empty grep literal not refused"
fi

# The inventory's own honesty: every name in data/expected/verify-targets-selftests.ids must be a
# case this run passed. This runs in the real tree and in the control good tree alike.
sh "$CHECK_DIR/verify-targets.sh" --selftests \
  "$ROOT/data/expected/verify-targets-selftests.ids" "$tmp/vt-ran" > "$tmp/vt-self.out" 2>&1
fold_verify_targets "$tmp/vt-self.out" "$?"

# 6. The refusal above is proved rather than assumed: a renamed inventory name is refused by name,
# and the real inventory against the complete ran list is accepted.
vt_ok=1
sed 's/^verify-targets-empty$/verify-targets-no-such-case/' \
  "$ROOT/data/expected/verify-targets-selftests.ids" > "$tmp/vt-bad-inv.ids"
grep -q -x -F -e 'verify-targets-no-such-case' "$tmp/vt-bad-inv.ids" || vt_ok=0
if sh "$CHECK_DIR/verify-targets.sh" --selftests "$tmp/vt-bad-inv.ids" "$tmp/vt-ran" \
  > "$tmp/vt-c5.out" 2>&1; then
  vt_ok=0
fi
grep -q -F -e '-- FAIL verify-targets-selftest-missing: verify-targets-no-such-case' \
  "$tmp/vt-c5.out" || vt_ok=0
sh "$CHECK_DIR/verify-targets.sh" --selftests \
  "$ROOT/data/expected/verify-targets-selftests.ids" "$tmp/vt-ran" > "$tmp/vt-c5g.out" 2>&1 || vt_ok=0
if [ "$vt_ok" -ne 1 ]; then
  bad verify-targets-selftest-missing "renamed inventory not refused"
fi

# The real inventory: every verify names a target that exists. Its four rows are the runner-process
# ids plans 94-03 and 94-04 added; a zero count is verify-targets-empty by name.
sh "$CHECK_DIR/verify-targets.sh" "$ROOT/data/expected/verify-targets.ids" "$ROOT" \
  > "$tmp/vt-real.out" 2>&1
fold_verify_targets "$tmp/vt-real.out" "$?"

# The capture self-tests (plan 95-02, CAP-01, CAP-02, D-95-11): the frontend-free helper rides inside
# this step so every guard the hosted capture lane relies on is re-run on every gate, not asserted once.
# fold_capture prints the helper's informational `-- capture-selftest ` lines and turns every
# `-- FAIL <token>: <detail>` line into a finding; a non-zero helper exit with no FAIL line would be
# silent, so it becomes capture-selftest-unrunnable naming the exit code.
fold_capture() {
  fc_out=$1
  fc_rc=$2
  awk '/^-- capture-selftest /{ print }' "$fc_out"
  while IFS= read -r fc_l; do
    case $fc_l in
      '-- FAIL '*)
        fc_r=${fc_l#-- FAIL }
        fc_tok=${fc_r%%:*}
        fc_det=${fc_r#*:}
        fc_det=${fc_det# }
        printf '%s %s\n' "$fc_tok" "$fc_det" >> "$find"
        ;;
    esac
  done < "$fc_out"
  if [ "$fc_rc" -ne 0 ] && ! grep -q '^-- FAIL ' "$fc_out"; then
    bad capture-selftest-unrunnable "helper exited $fc_rc"
  fi
}

# The lane's own orchestration self-test (plan 95-03, review WR-06): the one-line contract, the no-go
# reason vocabulary, the stub bound and the timeout handling are tested only here, so the lane's
# --selftest rides inside this step beside the helper fold. It is hermetic (a fake frontend, no
# download, no build), so it runs in the real tree and in the control good tree alike.
fold_lane() {
  fl_out=$1
  fl_rc=$2
  awk '/^-- capture-lane-selftest /{ print }' "$fl_out"
  while IFS= read -r fl_l; do
    case $fl_l in
      '-- FAIL '*)
        fl_r=${fl_l#-- FAIL }
        fl_tok=${fl_r%%:*}
        fl_det=${fl_r#*:}
        fl_det=${fl_det# }
        printf '%s %s\n' "$fl_tok" "$fl_det" >> "$find"
        ;;
    esac
  done < "$fl_out"
  if [ "$fl_rc" -ne 0 ] && ! grep -q '^-- FAIL ' "$fl_out"; then
    bad capture-lane-selftest-unrunnable "helper exited $fl_rc"
  fi
}

# The owner-content sweep's self-test (plan 97-02, SWP-01, SWP-02, D-97-03): the sweep itself never
# takes an owner image in CI, so its every refusal and every count is re-proved here on synthetic
# images in a scratch tree. fold_sweep prints the helper's `-- sweep-case ` lines and turns every
# `-- FAIL <token>: <detail>` line into a finding; a non-zero helper exit with no FAIL line would be
# silent, so it becomes sweep-selftest-unrunnable naming the exit code.
fold_sweep() {
  fs_out=$1
  fs_rc=$2
  awk '/^-- sweep-case /{ print }' "$fs_out"
  while IFS= read -r fs_l; do
    case $fs_l in
      '-- FAIL '*)
        fs_r=${fs_l#-- FAIL }
        fs_tok=${fs_r%%:*}
        fs_det=${fs_r#*:}
        fs_det=${fs_det# }
        printf '%s %s\n' "$fs_tok" "$fs_det" >> "$find"
        ;;
    esac
  done < "$fs_out"
  if [ "$fs_rc" -ne 0 ] && ! grep -q '^-- FAIL ' "$fs_out"; then
    bad sweep-selftest-unrunnable "helper exited $fs_rc"
  fi
}

# The cases: --cases decodes the committed synthetic fixtures, runs the seven cases against the root
# pin and records each PASSED case name in $tmp/cap-ran. The pin and the inventory resolve from
# $ROOT, so the real tree and the control good tree each use their own copies.
: > "$tmp/cap-ran"
sh "$CHECK_DIR/capture-selftest.sh" --cases "$ROOT" "$tmp/cap-ran" > "$tmp/cap-cases.out" 2>&1
fold_capture "$tmp/cap-cases.out" "$?"
# The inventory's own honesty: every name in data/expected/capture-selftests.ids must be a case this
# run passed, so a renamed or deleted case cannot leave an important-gates registry row resolving
# through nothing.
sh "$CHECK_DIR/capture-selftest.sh" --selftests \
  "$ROOT/data/expected/capture-selftests.ids" "$tmp/cap-ran" > "$tmp/cap-self.out" 2>&1
fold_capture "$tmp/cap-self.out" "$?"

# The capture lane's orchestration self-test (plan 95-03, review WR-06). The lane lives beside
# tools/check, so the step reaches it as $CHECK_DIR/../capture-lane.sh; the lane derives its own root
# and is hermetic. Every passed case name is recorded in $tmp/lane-ran, and the lane's --selftests mode
# refuses a name in data/expected/capture-lane-selftests.ids this run did not pass.
: > "$tmp/lane-ran"
sh "$CHECK_DIR/../capture-lane.sh" --selftest > "$tmp/lane.out" 2>&1
fold_lane "$tmp/lane.out" "$?"
awk '/^-- capture-lane-case .* ok$/{ print $3 }' "$tmp/lane.out" > "$tmp/lane-ran"
sh "$CHECK_DIR/../capture-lane.sh" --selftests \
  "$ROOT/data/expected/capture-lane-selftests.ids" "$tmp/lane-ran" > "$tmp/lane-self.out" 2>&1
fold_lane "$tmp/lane-self.out" "$?"

# The owner-content sweep's self-test (plan 97-02, SWP-01, SWP-02). The tool lives beside
# tools/check, so the step reaches it as $CHECK_DIR/../owner-sweep.sh; it derives its own root and
# its --selftest is hermetic (synthetic images in a scratch tree outside the work tree, no build, no
# owner file). Every passed case name is recorded in $tmp/sweep-ran, and the tool's --selftests mode
# refuses a name in data/expected/sweep-selftests.ids this run did not pass. The inventory path is
# $ROOT/..., so the real tree and the control good tree each read their own copy.
: > "$tmp/sweep-ran"
sh "$CHECK_DIR/../owner-sweep.sh" --selftest > "$tmp/sweep.out" 2>&1
fold_sweep "$tmp/sweep.out" "$?"
awk '/^-- sweep-case .* ok$/{ print $3 }' "$tmp/sweep.out" > "$tmp/sweep-ran"
sh "$CHECK_DIR/../owner-sweep.sh" --selftests \
  "$ROOT/data/expected/sweep-selftests.ids" "$tmp/sweep-ran" > "$tmp/sweep-self.out" 2>&1
fold_sweep "$tmp/sweep-self.out" "$?"

if [ -s "$find" ]; then
  sort -u "$find" | while IFS= read -r l; do
    printf -- '-- FAIL %s: %s\n' "${l%% *}" "${l#* }"
  done
  exit 1
fi
printf -- '-- tests-inventory pass tests-expected=%s tests-executed=%s tests-skipped=%s tests-missing=0\n' \
  "$expected" "$executed" "$skipped"
