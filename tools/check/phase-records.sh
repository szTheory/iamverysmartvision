#!/bin/sh
# SPDX-License-Identifier: MIT
# phase-records: every phase record declares its validation and security state (GATE-03, GATE-04,
# D-121). Reads ROOT from the environment and $ROOT/data/expected/phase-declarations.ids. It only
# reads: record content is field-read by awk and never evaluated, and nothing is written.
#
# Ledger rows (comments and blank lines ignored, fields whitespace separated):
#   limit historical-draft <n>                       exactly one
#   <NN> validation validated
#   <NN> validation draft-declared <owner> <reversal>
#   <NN> validation historical-draft                 NN <= HIST_MAX, rows counted against <n>
#   <NN> validation not-applicable <reason>
#   <NN> security present
#   <NN> security accepted-risk <name>
#   <NN> security not-applicable <reason>
# NN is two or more digits with an optional .digits suffix; owner, reversal, reason and name are
# one token of letters, digits, dot, underscore and hyphen.
#
# A security row is held to its record. `present` needs threats_open 0 or an accepted_risk line with a
# value (none, n/a, false, [] and the like are no value). `accepted-risk` stands alone only while no
# record exists; once one does, the record itself needs that line.
#
# Full mode (.planning/milestones is a directory) compares the rows with the phase directories
# under .planning/phases/ and .planning/milestones/*-phases/. Without it (the public checkout)
# only the grammar, the limit and the cutoff are checked and no pass line is printed.
# Findings name phases by number only, never by directory name.
# NN comparisons happen in awk only: shell arithmetic reads a leading zero as octal.
# Lines: `-- FAIL <token>: <detail>` (exit 1), else `-- phase-records pass declared=<n>
# historical-draft=<h>` or `-- phase-records absent` (exit 0).
LC_ALL=C; export LC_ALL
: "${ROOT:?ROOT is not set}"
HIST_MAX=73
ledger="$ROOT/data/expected/phase-declarations.ids"
if [ ! -f "$ledger" ] || [ ! -r "$ledger" ]; then
  printf -- '-- FAIL phase-records-ledger-missing: data/expected/phase-declarations.ids\n'
  exit 1
fi
full=0
if [ -d "$ROOT/.planning/milestones" ]; then full=1; fi

# One tab-separated line per phase directory and per record file found in it.
discover() {
  [ "$full" -eq 1 ] || return 0
  for d in "$ROOT"/.planning/phases/*/ "$ROOT"/.planning/milestones/*-phases/*/; do
    [ -d "$d" ] || continue
    d=${d%/}
    parent=${d%/*}
    printf 'dir\t%s\t%s\n' "${d##*/}" "${parent##*/}"
    for f in "$d"/*VALIDATION.md; do
      if [ -f "$f" ]; then printf 'validation\t%s\n' "$f"; fi
    done
    for f in "$d"/*SECURITY.md; do
      if [ -f "$f" ]; then printf 'security\t%s\n' "$f"; fi
    done
    for f in "$d"/*-PLAN.md; do
      if [ -f "$f" ]; then printf 'plan\t%s\n' "$f"; fi
    done
    for f in "$d"/*VERIFICATION.md; do
      if [ -f "$f" ]; then printf 'verification\t%s\n' "$f"; fi
    done
  done
}

discover | awk -v max="$HIST_MAX" -v full="$full" '
  function fail(token, detail) { print "-- FAIL " token ": " detail; bad = 1 }
  function is_nn(s) { return s ~ /^[0-9][0-9]+(\.[0-9]+)?$/ }
  function is_token(s) { return s ~ /^[A-Za-z0-9._-]+$/ }
  function value(line) {
    sub(/^[^:]*:/, "", line)
    gsub(/["\047\r]/, "", line)
    sub(/^[ \t]+/, "", line)
    sub(/[ \t]+$/, "", line)
    return line
  }
  # A value that says there is no accepted risk is no acceptance.
  function is_none(s) { return tolower(s) ~ /^(none|n\/a|na|no|false|null|~|-|\[\])?$/ }
  # status and threats_open come from the first frontmatter block only; an accepted_risk line may
  # stand anywhere, the rule the claims step already applies to the retro security records.
  function read_record(path,    line, n, infm) {
    fm_status = ""; fm_open = ""; risk = ""
    while ((getline line < path) > 0) {
      n++
      sub(/\r$/, "", line)
      if (line == "---") {
        if (n == 1) infm = 1; else infm = 0
        continue
      }
      if (infm && line ~ /^status:/ && fm_status == "") fm_status = value(line)
      if (infm && line ~ /^threats_open:/ && fm_open == "") fm_open = value(line)
      if (line ~ /^accepted_risk:/ && risk == "" && !is_none(value(line))) risk = value(line)
    }
    close(path)
  }

  # The ledger.
  FILENAME != "-" {
    last = FNR
    if ($0 ~ /^[ \t]*#/ || NF == 0) next
    sub(/\r$/, "")
    if ($1 == "limit") {
      if (NF != 3 || $2 != "historical-draft" || $3 !~ /^[0-9]+$/ || limits > 0) {
        fail("phase-records-grammar", "line " FNR)
        next
      }
      limits++
      limit = $3 + 0
      next
    }
    ok = 0
    if (is_nn($1) && $2 == "validation") {
      if (NF == 3 && ($3 == "validated" || $3 == "historical-draft")) ok = 1
      if (NF == 4 && $3 == "not-applicable" && is_token($4)) ok = 1
      if (NF == 5 && $3 == "draft-declared" && is_token($4) && is_token($5)) ok = 1
    }
    if (is_nn($1) && $2 == "security") {
      if (NF == 3 && $3 == "present") ok = 1
      if (NF == 4 && ($3 == "accepted-risk" || $3 == "not-applicable") && is_token($4)) ok = 1
    }
    if (!ok || (($1, $2) in state)) {
      fail("phase-records-grammar", "line " FNR)
      next
    }
    state[$1, $2] = $3
    rnn[++rows] = $1
    rkind[rows] = $2
    if ($3 == "historical-draft") {
      hist++
      if ($1 + 0 > max + 0) fail("phase-records-stale-baseline", $1)
    }
    next
  }

  # The tree.
  {
    split($0, f, "\t")
    if (f[1] == "dir") {
      name = f[2]
      sub(/-.*/, "", name)
      cur = ""
      dirs++
      if (!is_nn(name)) {
        fail("phase-records-directory", "a directory under " f[3] " has no numeric prefix")
        next
      }
      cur = name
      if (cur in seen) { fail("phase-records-ambiguous", cur); next }
      seen[cur] = 1
      order[++phases] = cur
      next
    }
    if (cur == "") next
    if (f[1] == "validation" || f[1] == "security") {
      if ((cur, f[1]) in file) fail("phase-records-ambiguous", cur)
      else file[cur, f[1]] = f[2]
    } else has[cur, f[1]] = 1
  }

  END {
    if (limits != 1) fail("phase-records-grammar", "line " (last + 1) " (no limit row)")
    else if (hist + 0 != limit) fail("phase-records-stale-baseline", "count " (hist + 0) " limit " limit)
    if (full + 0 == 0) {
      if (bad) exit 1
      print "-- phase-records absent"
      exit 0
    }
    if (dirs == 0) fail("phase-records-none", "no phase directory under .planning")

    # Required rows.
    for (i = 1; i <= phases; i++) {
      nn = order[i]
      old = (nn + 0 <= max + 0)
      if ((old || (nn, "plan") in has || (nn, "validation") in file) && !((nn, "validation") in state))
        fail("phase-records-missing-row", nn " validation")
      if ((old || (nn, "verification") in has || (nn, "security") in file) && !((nn, "security") in state))
        fail("phase-records-missing-row", nn " security")
    }

    # Every row against the tree.
    for (i = 1; i <= rows; i++) {
      nn = rnn[i]
      kind = rkind[i]
      s = state[nn, kind]
      if (!(nn in seen)) { fail("phase-records-stale", nn " " kind); continue }
      present = ((nn, kind) in file)
      if (present) read_record(file[nn, kind])
      if (kind == "validation") {
        if (present && fm_status != "validated" && fm_status != "draft" && fm_status != "complete" && fm_status != "remediated") {
          fail("phase-records-status", nn)
          continue
        }
        if (s == "validated") {
          if (!present) fail("phase-records-stale", nn " " kind)
          else if (fm_status == "draft") fail("phase-records-complete-draft", nn)
          else if (fm_status != "validated" && nn + 0 > max + 0) fail("phase-records-status", nn)
        } else if (s == "draft-declared") {
          if (!present || fm_status != "draft") fail("phase-records-stale", nn " " kind)
        } else if (s == "historical-draft") {
          if (!present || fm_status != "draft") fail("phase-records-stale-baseline", nn)
        } else if (present) {
          if (fm_status == "draft") fail("phase-records-complete-draft", nn)
          else fail("phase-records-stale", nn " " kind)
        }
      } else {
        if (s == "present") {
          if (!present) fail("phase-records-stale", nn " " kind)
          else if (fm_open != "0" && risk == "") fail("phase-records-security-open", nn)
        } else if (s == "accepted-risk" && present) {
          # The record itself must carry the acceptance; a closed record is declared present.
          if (risk == "") {
            if (fm_open != "0") fail("phase-records-security-open", nn)
            else fail("phase-records-stale", nn " " kind)
          }
        } else if (s == "not-applicable" && present) fail("phase-records-stale", nn " " kind)
      }
    }
    if (bad) exit 1
    print "-- phase-records pass declared=" rows " historical-draft=" (hist + 0)
  }
' "$ledger" -
