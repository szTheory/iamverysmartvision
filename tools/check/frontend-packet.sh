#!/bin/sh
# SPDX-License-Identifier: MIT
# The lane result packet's checker (plan 76-02, LANE-02, T-76-07, T-76-10). Not a gate step: called by the release-assets
# case `packet` and by tools/frontend-report.sh before a packet file appears.
# Usage: sh frontend-packet.sh <pin> <lane-pin> <packet>
#   <pin>       data/expected/frontend-capture-packet.ids - the field rows (and coherence rows)
#   <lane-pin>  data/expected/frontend-lane.ids - the rows an enum member `@name` expands from
#   <packet>    flat `key value` lines
#   Any other argument count is a usage error (exit 2).
#
# THE PINS ARE THE ONLY SPELLING SOURCE: no field name, enum member or bound is typed here. The only words typed here are
# the three privacy classes below, which are about what must never appear, not about what the packet carries.
#
# WHAT IT CHECKS (one `-- FAIL <token>: <detail>` line per defect; a finding NEVER echoes a value, and never echoes a key
# the pin does not list, because either may be private):
#   an input is not a regular file, or the pin has a malformed row  -> frontend-packet-inventory-missing: <role>  (exit 2)
#     (a `when` row naming an unpinned field, or an enum value outside its set, is a malformed pin row)
#   a value that is a home path                                      -> frontend-packet-home-path: <field>
#   a value that is a digest or names a digest algorithm             -> frontend-packet-digest: <field>
#   a value that is an owner-media name                              -> frontend-packet-owner-media: <field>
#   a key the pin does not list                                      -> frontend-packet-unknown-field: line <n>
#   a pin field with no line                                         -> frontend-packet-missing-field: <field>
#   a key that occurs twice                                          -> frontend-packet-duplicate-field: <field>
#   a value outside its set, a malformed line, a broken coherence row -> frontend-packet-value: <field> | line <n>
# The three privacy classes are judged first, in that order, on the VALUE of every line, so the specific reason wins over
# the value verdict. `role` is pin, lane-pin or packet, never a path. Stat before open: a folder is refused by role.
# Pass: -- frontend-packet fields=<n>, n the count of pin field rows (coherence rows are not counted).
# Exit: 0 pass, 1 a finding, 2 a usage error or a missing or malformed input.
LC_ALL=C; export LC_ALL
if [ "$#" -ne 3 ]; then
  printf 'usage: sh frontend-packet.sh <pin> <lane-pin> <packet>\n' >&2
  exit 2
fi
pin=$1
lanepin=$2
packet=$3
if [ ! -f "$pin" ]; then printf -- '-- FAIL frontend-packet-inventory-missing: pin\n'; exit 2; fi
if [ ! -f "$lanepin" ]; then printf -- '-- FAIL frontend-packet-inventory-missing: lane-pin\n'; exit 2; fi
if [ ! -f "$packet" ]; then printf -- '-- FAIL frontend-packet-inventory-missing: packet\n'; exit 2; fi

awk -v pinf="$pin" -v lanef="$lanepin" -v pktf="$packet" '
function role_fail(r) { printf "-- FAIL frontend-packet-inventory-missing: %s\n", r; rc = 2 }
function hexrun(s,   i, c, run) {
  run = 0
  for (i = 1; i <= length(s); i++) {
    c = substr(s, i, 1)
    if (index("0123456789abcdefABCDEF", c) > 0) { run++; if (run >= 32) return 1 } else run = 0
  }
  return 0
}
function ends(s, suf) { return length(s) >= length(suf) && substr(s, length(s) - length(suf) + 1) == suf }
function privacy(v,   lo, i, n) {
  lo = tolower(v)
  if (v ~ /^[\/~]/ || index(v, "\\") > 0 || v ~ /[$]\{?[Hh][Oo][Mm][Ee]/ || v ~ /(^|[\/])[Uu]sers[\/]/ || v ~ /(^|[\/])[Hh]ome[\/]/) return "home-path"
  if (hexrun(v) || index(lo, "sha256") > 0 || index(lo, "crc32") > 0 || index(lo, "md5") > 0) return "digest"
  n = split(".ivsc .bin .rom .int .state .ivsn .png .wav .log", sf, " ")
  for (i = 1; i <= n; i++) if (ends(lo, sf[i])) return "owner-media"
  if (index(lo, "exec") > 0 || index(lo, "grom") > 0 || index(lo, "cartridge") > 0) return "owner-media"
  return ""
}
function allnum(s) { return s != "" && s ~ /^[0-9]+$/ }
BEGIN {
  rc = 0
  # the lane pin rows
  nl = 0
  while ((getline ln < lanef) > 0) {
    if (ln ~ /^[ \t]*#/ || ln ~ /^[ \t]*$/) continue
    $0 = ln
    if (NF < 2) continue
    nl++; lk[nl] = $1; lv[nl] = $2
  }
  close(lanef)
  # the packet pin
  nfld = 0; nwhen = 0; bad = 0
  while ((getline ln < pinf) > 0) {
    if (ln ~ /^[ \t]*#/ || ln ~ /^[ \t]*$/) continue
    $0 = ln
    if ($1 == "when") {
      if (NF != 3) { bad = 1; continue }
      for (k = 2; k <= 3; k++) {
        op = index($k, "!=") > 0 ? "!=" : "="
        p = index($k, op)
        if (p < 2) { bad = 1; break }
        lhs[k] = substr($k, 1, p - 1); rhs[k] = substr($k, p + length(op)); ops[k] = op
        if (rhs[k] == "") { bad = 1; break }
      }
      if (bad) continue
      nwhen++
      wf[nwhen] = lhs[2]; wv[nwhen] = rhs[2]; tg[nwhen] = lhs[3]; tw[nwhen] = rhs[3]; tneg[nwhen] = (ops[3] == "!=")
      continue
    }
    if (NF < 2 || ($1 in pinned)) { bad = 1; continue }
    kind = $2
    if (kind == "enum" && NF == 3) {
      nm = split($3, ms, "|")
      cnt = 0
      for (i = 1; i <= nm; i++) {
        if (ms[i] == "") { bad = 1; continue }
        if (substr(ms[i], 1, 1) == "@") {
          want = substr(ms[i], 2); got = 0
          for (j = 1; j <= nl; j++) if (lk[j] == want) { cnt++; mem[$1, cnt] = lv[j]; got++ }
          if (got == 0) lanebad = 1
        } else { cnt++; mem[$1, cnt] = ms[i] }
      }
      nmem[$1] = cnt
      if (cnt == 0) bad = 1
      for (i = 1; i <= cnt; i++) inset[$1, mem[$1, i]] = 1
    } else if (kind == "int" && NF == 4 && allnum($3) && allnum($4) && length($3) < 10 && length($4) < 10) {
      lo[$1] = $3 + 0; hi[$1] = $4 + 0
    } else if (kind == "version-or-dash" && NF == 2) {
      ;
    } else { bad = 1; continue }
    nfld++; fname[nfld] = $1; fkind[$1] = kind; pinned[$1] = nfld
  }
  close(pinf)
  # a coherence row must name pinned fields and, for an enum field, a member of its set: a misspelled row would otherwise be skipped
  # silently (its field never has a value verdict), so it is a malformed pin
  for (i = 1; i <= nwhen; i++) {
    if (!(wf[i] in pinned) || !(tg[i] in pinned)) { bad = 1; continue }
    if (fkind[wf[i]] == "enum" && !((wf[i], wv[i]) in inset)) bad = 1
    if (fkind[tg[i]] == "enum" && !((tg[i], tw[i]) in inset)) bad = 1
  }
  if (bad || nfld == 0) { role_fail("pin"); exit 2 }
  if (lanebad) { role_fail("lane-pin"); exit 2 }
  # the packet
  n = 0
  while ((getline line < pktf) > 0) {
    n++
    sp = index(line, " ")
    key = ""; val = ""; wellformed = 0
    if (sp > 1) {
      key = substr(line, 1, sp - 1); val = substr(line, sp + 1)
      if (val != "" && index(val, " ") == 0 && index(key, "\t") == 0 && index(val, "\t") == 0) wellformed = 1
    }
    known = (key in pinned)
    where = known ? key : "line " n
    if (sp > 0 && sp < length(line)) {
      pc = privacy(val)
      if (pc != "") { printf "-- FAIL frontend-packet-%s: %s\n", pc, where; rc = 1; if (known) { seen[key]++; if (seen[key] == 1) badv[key] = 1 } ; continue }
    }
    if (!wellformed) { printf "-- FAIL frontend-packet-value: line %d\n", n; rc = 1; continue }
    if (!known) { printf "-- FAIL frontend-packet-unknown-field: line %d\n", n; rc = 1; continue }
    seen[key]++
    if (seen[key] > 1) {
      if (seen[key] == 2) { printf "-- FAIL frontend-packet-duplicate-field: %s\n", key; rc = 1 }
      continue
    }
    ok = 0; k = fkind[key]
    if (k == "enum") ok = ((key, val) in inset)
    else if (k == "int") ok = (allnum(val) && length(val) < 10 && val + 0 >= lo[key] && val + 0 <= hi[key])
    else {
      if (val == "-") ok = 1
      else {
        np = split(val, vp, ".")
        ok = (np == 3 && allnum(vp[1]) && allnum(vp[2]) && allnum(vp[3]) && length(vp[1]) <= 4 && length(vp[2]) <= 4 && length(vp[3]) <= 4)
      }
    }
    if (ok) { pv[key] = val; okv[key] = 1 } else { printf "-- FAIL frontend-packet-value: %s\n", key; rc = 1; badv[key] = 1 }
  }
  close(pktf)
  for (i = 1; i <= nfld; i++) if (!(fname[i] in seen)) { printf "-- FAIL frontend-packet-missing-field: %s\n", fname[i]; rc = 1 }
  # coherence rows, after the value verdicts, only on values that passed them
  for (i = 1; i <= nwhen; i++) {
    if (!okv[wf[i]] || pv[wf[i]] != wv[i] || !okv[tg[i]] || reported[tg[i]]) continue
    hit = (pv[tg[i]] == tw[i])
    if (tneg[i] ? hit : !hit) { printf "-- FAIL frontend-packet-value: %s\n", tg[i]; rc = 1; reported[tg[i]] = 1 }
  }
  if (rc == 0) printf "-- frontend-packet fields=%d\n", nfld
  exit rc
}
' < /dev/null
exit $?
