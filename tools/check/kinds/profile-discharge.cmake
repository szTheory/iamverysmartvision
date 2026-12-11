# SPDX-License-Identifier: MIT
# Hook for kind profile-discharge (plan 25-01 skeleton, plan 25-02's Q2/W22 bodies, TOOL-12).
# Every rule row states one of W22.1's three stored tokens -- `gate`, `review` or `none` -- with a
# pointer that RESOLVES, and the inventory is DERIVED at gate time from the guardrail prose rather
# than hand-picked, so a subset cannot pass. Plan 25-01 landed the schema, the record and the
# dispatch; this file is where the three values become checks that can fail.
#
# The one named mapping `ascii-render`, defined here and named in data/expected/discharge-rules.ids'
# header: a rule id's U+2032 prime becomes `-prime`, then any other non-ASCII byte becomes `-`. It is
# applied to the guardrail prose this hook reads and to every `.planning` mirror under
# tools/check/controls/_good/tree/, because tools/check/integrity.cmake refuses a non-ASCII byte in a
# path under tools/ (measured: 71 non-ASCII lines in the guardrail, 94 in STATE.md, 191 in the audit
# record, 48 in the close record). It is a SPELLING normalization, not a filter: the derivation's two
# halves stay 7 and 11 either way. No literal prime byte appears in this file -- the byte is built
# with string(ASCII 226 128 178) -- because integrity would refuse it.
#
# Failure tokens:
#   profile-discharge-unregistered: <rule>/<value>   the `discharge` cell is not one of the three
#     stored tokens, or a `gate` row's pointer is not a `<gate> <kind> <id>` triple the registry
#     holds. One token for both, because both mean "this row names a mechanism that is not there";
#     the dead long form `gated` is refused by name rather than silently accepted (W22.1, T-25-06).
#   profile-discharge-review-missing: <rule>/<path>   a `review` row's pointer does not locate a
#     `## <heading>` section by the stated grammar `^## <heading>([.]|$)`, or the located section
#     carries no `YYYY-MM-DD` line, OR the path is not a committed record INSIDE this tree (an
#     absolute path, a `..` escape, or a path that is not a FILELIST member -- measured escapes:
#     `build/scratch.md#1` resolved an untracked scratch file and `../../../../tmp/evil.md#1`
#     resolved a file outside ROOT). Measured trap: the v0.5.0 close's section 8 has zero dates and
#     section 5 has one, so "the file contains any date" would make `review` the polite word for
#     `none` (T-25-07). A dated line is a PLAUSIBLE date -- `(19|20)YY-(0[1-9]|1[0-2])-(0[1-9]|[12]N|3[01])`
#     -- because `1234-56-78` and `0000-00-00` are shapes, not dates (LO-06).
#   profile-discharge-none-unrecorded: <rule>   a `none` row names a debt id that NEITHER ledger holds
#     as a WHOLE token, or names no id at all, or carries no `reversal` of at least three
#     underscore-joined words. EVERY non-`-` id in the pointer must be found, so a two-ledger pointer
#     cannot resolve on one of its two (LO-06).
#   profile-discharge-none-unrecorded: <rule>   a `none` row names no debt id that either of the two
#     named ledgers holds as a WHOLE token, or carries no `reversal` of at least three
#     underscore-joined words. Measured: `M-09` lives in the audit record only, so a single-source
#     resolver would refuse the row it exists to bless (T-25-08).
#   discharge-rules-id-missing: <id>   the id is in data/expected/discharge-rules.ids and not in the
#     derived set.  discharge-rules-id-extra: <id>   the id is in the derived set and not in the
#     inventory. The records.cmake:318-330 direction, under its OWN prefix: the schema's
#     record-vs-inventory comparison (profile-discharge-id-*) is a different question (T-25-09).
#   discharge-rules-derivation-missing: <path>   the prose source is absent. Refused ONCE, never a
#     silently empty derived set.
#   profile-discharge-resolved-zero: <n>/<g>   no `gate` row resolved, so there was nothing to
#     resolve. A resolver with nothing to resolve is not a pass.
# Stats: discharge-rows=<n> discharge-resolved=<resolved gate rows>/<gate rows> debt-sources=2
#   debt-rows=<distinct debt ids found>. `debt-sources` is the literal size of the NAMED PAIR of
#   ledgers below; `debt-rows` counts the distinct debt ids the `none` rows named and a ledger
#   actually held.
# The derivation's own count is printed as `-- discharge-derived=<18>+<3>=<21>` BEFORE gate_finish:
# an informational line after the verdict is gate-step-no-pass-line, and lib.cmake:35-44 emits the
# stats only on the pass branch, so the figure has to be printed to exist on a failing run too.
cmake_minimum_required(VERSION 3.25)

# U+2032, assembled from its three UTF-8 bytes so that no non-ASCII byte enters this file.
string(ASCII 226 128 178 PD_PRIME)

# The NAMED PAIR of debt ledgers, and W22.2's three worked conversions. Both lists are literals here
# because they are the rule's content, not a tree fact: a fourth ledger or a fourth conversion is an
# amendment with its own commit, never a silent growth.
set(PD_DEBT_LEDGERS ".planning/STATE.md" ".planning/milestones/v0.5.0-MILESTONE-AUDIT.md")
set(PD_WORKED_CONVERSIONS "W11.2" "I9" "ci-runs.tsv")

# Raw text of <relpath>, read ONCE and cached in a GLOBAL property with a `_SET` marker (T-25-11: no
# directory is globbed and no file is read twice).
function(pd_text out relpath)
  set(prop "PD_TEXT:${relpath}")
  get_property(isset GLOBAL PROPERTY "${prop}.SET")
  if(NOT isset)
    set(txt "")
    if(EXISTS "${ROOT}/${relpath}")
      file(READ "${ROOT}/${relpath}" txt)
    endif()
    set_property(GLOBAL PROPERTY "${prop}" "${txt}")
    set_property(GLOBAL PROPERTY "${prop}.SET" TRUE)
  endif()
  get_property(txt GLOBAL PROPERTY "${prop}")
  set(${out} "${txt}" PARENT_SCOPE)
endfunction()

# The lines of <relpath> under the one named mapping `ascii-render`, applied PER LINE: a newline is
# outside `[ -~]`, so mapping the whole text at once would join every line into one. Elements stay
# protected by gate_lines() until the caller runs gate_unprotect().
function(pd_render_lines out relpath)
  pd_text(txt "${relpath}")
  string(REPLACE "${PD_PRIME}" "-prime" txt "${txt}")
  gate_lines(lines "${txt}")
  set(rendered "")
  foreach(l IN LISTS lines)
    string(REGEX REPLACE "[^ -~]" "-" l "${l}")
    list(APPEND rendered "${l}")
  endforeach()
  set(${out} "${rendered}" PARENT_SCOPE)
endfunction()

# The registry's `<gate> <kind> <id>` triples, read ONCE for all the `gate` rows -- never one read per
# row (the plan's key_links). A line that does not hold three fields contributes nothing.
function(pd_registry_triples out)
  get_property(isset GLOBAL PROPERTY "PD_TRIPLES.SET")
  if(NOT isset)
    set(trips "")
    set(f "${ROOT}/data/expected/important-gates.ids")
    if(EXISTS "${f}")
      file(READ "${f}" txt)
      gate_lines(lines "${txt}")
      foreach(l IN LISTS lines)
        gate_unprotect(l "${l}")
        string(STRIP "${l}" l)
        if(l STREQUAL "" OR l MATCHES "^#")
          continue()
        endif()
        string(REGEX REPLACE "[ \t]+" ";" toks "${l}")
        list(LENGTH toks nt)
        if(nt LESS 3)
          continue()
        endif()
        list(GET toks 0 a)
        list(GET toks 1 b)
        list(GET toks 2 c)
        list(APPEND trips "${a} ${b} ${c}")
      endforeach()
    endif()
    set_property(GLOBAL PROPERTY "PD_TRIPLES" "${trips}")
    set_property(GLOBAL PROPERTY "PD_TRIPLES.SET" TRUE)
  endif()
  get_property(trips GLOBAL PROPERTY "PD_TRIPLES")
  set(${out} "${trips}" PARENT_SCOPE)
endfunction()

# TRUE when <text> holds <id> as a WHOLE token: word characters are [A-Za-z0-9_], so `R-04` does not
# match inside `R-040` and `WR-04` does not read as `R-04` (measured: STATE.md holds one `WR-04`).
# The id is escaped by literal replacement, never by a hand-written regex, so an id that grows a
# metacharacter cannot silently become a pattern.
function(pd_has_token out id text)
  set(rid "${id}")
  foreach(ch IN ITEMS "[" "]" "+" "." "*" "?" "(" ")" "{" "}" "^" "$" "|" "\\")
    string(REPLACE "${ch}" "\\${ch}" rid "${rid}")
  endforeach()
  if("${text}" MATCHES "(^|[^A-Za-z0-9_])${rid}([^A-Za-z0-9_]|$)")
    set(${out} TRUE PARENT_SCOPE)
  else()
    set(${out} FALSE PARENT_SCOPE)
  endif()
endfunction()

# TRUE when <relpath> holds a `## <heading>` section -- located by the stated grammar
# `^## <heading>([.]|$)`, NOT by a prefix test: `^## 7` would also accept `## 7.1 ...` and `^## 7 `
# would accept neither committed heading -- and that section, running to the next `## ` line, carries
# at least one `YYYY-MM-DD` line.
function(pd_section_dated out relpath heading)
  set(${out} FALSE PARENT_SCOPE)
  pd_text(txt "${relpath}")
  if(txt STREQUAL "")
    return()
  endif()
  gate_lines(lines "${txt}")
  list(LENGTH lines nl)
  set(start -1)
  set(stop -1)
  set(i 0)
  while(i LESS nl)
    list(GET lines ${i} ln)
    gate_unprotect(ln "${ln}")
    if(ln MATCHES "^## ")
      if(start LESS 0)
        string(REGEX REPLACE "^## " "" h "${ln}")
        string(REGEX REPLACE "[ \t]+$" "" h "${h}")
        set(hit FALSE)
        if(h STREQUAL "${heading}")
          set(hit TRUE)
        else()
          string(LENGTH "${heading}" hl)
          string(LENGTH "${h}" hlen)
          if(hlen GREATER hl)
            string(SUBSTRING "${h}" 0 ${hl} hp)
            if(hp STREQUAL "${heading}")
              string(SUBSTRING "${h}" ${hl} 1 hn)
              if(hn STREQUAL ".")
                set(hit TRUE)
              endif()
            endif()
          endif()
        endif()
        if(hit)
          set(start ${i})
        endif()
      else()
        set(stop ${i})
        break()
      endif()
    endif()
    math(EXPR i "${i} + 1")
  endwhile()
  if(start LESS 0)
    return()
  endif()
  if(stop LESS 0)
    set(stop ${nl})
  endif()
  math(EXPR a "${start} + 1")
  math(EXPR b "${stop} - 1")
  if(b LESS a)
    return()
  endif()
  foreach(j RANGE ${a} ${b})
    list(GET lines ${j} ln)
    gate_unprotect(ln "${ln}")
    # A plausible calendar date, not the SHAPE of one: `1234-56-78` and `0000-00-00` are shapes, and a
    # shape test would let a version range or a stray number make a section look dated (LO-06).
    if(ln MATCHES "(19|20)[0-9][0-9]-(0[1-9]|1[0-2])-(0[1-9]|[12][0-9]|3[01])")
      set(${out} TRUE PARENT_SCOPE)
      return()
    endif()
  endforeach()
endfunction()

# The `reversal` cell: at least three words joined by underscores, with no empty word -- the
# important-gates.sh:194-206 rule, reused. Read and REQUIRED for `none` rows and for no other row:
# `req reversal` in the schema would fail the 13 gate/review rows for a column their value does not
# have (records.cmake:156-167), so the schema does not carry it and this function does.
function(pd_reversal_ok out rec)
  set(${out} FALSE PARENT_SCOPE)
  json_type(rt "${rec}" reversal)
  if(NOT rt STREQUAL "STRING")
    return()
  endif()
  string(JSON rev GET "${rec}" reversal)
  string(STRIP "${rev}" rev)
  if(rev STREQUAL "")
    return()
  endif()
  if(rev MATCHES "^_" OR rev MATCHES "_$" OR rev MATCHES "__")
    return()
  endif()
  string(REGEX MATCHALL "_" rus "${rev}")
  list(LENGTH rus nus)
  math(EXPR words "${nus} + 1")
  if(words GREATER 2)
    set(${out} TRUE PARENT_SCOPE)
  endif()
endfunction()

function(hook_record id rec)
  gate_incr(pd-discharge-rows)
  json_type(dt "${rec}" discharge)
  if(NOT dt STREQUAL "STRING")
    gate_fail(profile-discharge-unregistered "${id}/<absent>")
    return()
  endif()
  string(JSON dis GET "${rec}" discharge)
  # W22.1: the vocabulary is CLOSED. A fourth token or a dead long form is refused by name; the
  # registry row count is fixed, so no fourth token is minted for it.
  if(NOT (dis STREQUAL "gate" OR dis STREQUAL "review" OR dis STREQUAL "none"))
    gate_fail(profile-discharge-unregistered "${id}/${dis}")
    return()
  endif()
  json_type(pt "${rec}" pointer)
  set(ptr "")
  if(pt STREQUAL "STRING")
    string(JSON ptr GET "${rec}" pointer)
  endif()
  if(dis STREQUAL "gate")
    # The denominator counts EVERY gate row, resolved or not, so a record that resolved nothing
    # prints 0/<gate rows> and a record with no gate row at all prints 0/0 (-resolved-zero).
    gate_incr(pd-gate-rows)
    string(REGEX REPLACE "[ \t]+" " " norm "${ptr}")
    string(STRIP "${norm}" norm)
    string(REPLACE " " ";" gtoks "${norm}")
    list(LENGTH gtoks gnt)
    set(ok FALSE)
    if(gnt EQUAL 3)
      pd_registry_triples(trips)
      if("${norm}" IN_LIST trips)
        set(ok TRUE)
      endif()
    endif()
    if(ok)
      gate_incr(pd-resolved)
    else()
      gate_fail(profile-discharge-unregistered "${id}/${ptr}")
    endif()
    return()
  endif()
  if(dis STREQUAL "review")
    string(FIND "${ptr}" "#" hp REVERSE)
    set(ok FALSE)
    set(rdetail "${ptr}")
    if(hp GREATER 0)
      string(SUBSTRING "${ptr}" 0 ${hp} rpath)
      set(rdetail "${rpath}")
      math(EXPR h1 "${hp} + 1")
      string(SUBSTRING "${ptr}" ${h1} -1 rhead)
      string(STRIP "${rhead}" rhead)
      if(NOT rpath STREQUAL "" AND NOT rhead STREQUAL "")
        # A review pointer names a COMMITTED record INSIDE this tree (W22, CONTEXT): a relative path,
        # no `..` segment, and a FILELIST member -- the same list the manifests step trusts. An absent
        # FILELIST is a REFUSAL, never agreement: a check that cannot see the committed set cannot
        # certify that the pointer names a member of it.
        set(contained TRUE)
        if(rpath MATCHES "^/" OR rpath MATCHES "(^|/)[.][.](/|$)")
          set(contained FALSE)
        endif()
        if(contained AND rpath MATCHES "^\\.planning/")
          # A record in the private planning submodule is committed in that repository, so the
          # public FILELIST cannot name it. Its existence in the checked-out submodule is the
          # containment proof; the file is read by pd_section_dated below.
          if(NOT EXISTS "${ROOT}/${rpath}")
            set(contained FALSE)
          endif()
        elseif(contained)
          get_property(flset GLOBAL PROPERTY "PD_FILELIST_SET")
          if(NOT flset)
            # -DFILELIST from steps/profile.sh, else the environment the gate exports; a kind that
            # reads neither refuses rather than agreeing.
            set(pd_fl "")
            if(DEFINED FILELIST AND NOT "${FILELIST}" STREQUAL "")
              set(pd_fl "${FILELIST}")
            elseif(DEFINED ENV{FILELIST} AND NOT "$ENV{FILELIST}" STREQUAL "")
              set(pd_fl "$ENV{FILELIST}")
            endif()
            set(pd_files "")
            if(NOT pd_fl STREQUAL "")
              file(STRINGS "${pd_fl}" pd_files)
            endif()
            set_property(GLOBAL PROPERTY "PD_FILELIST" "${pd_files}")
            set_property(GLOBAL PROPERTY "PD_FILELIST_SET" TRUE)
          endif()
          get_property(pd_files GLOBAL PROPERTY "PD_FILELIST")
          if(NOT "${rpath}" IN_LIST pd_files)
            set(contained FALSE)
          endif()
        endif()
        if(contained)
          pd_section_dated(dated "${rpath}" "${rhead}")
          if(dated)
            set(ok TRUE)
          endif()
        endif()
      endif()
    endif()
    if(ok)
      # Not counted in discharge-resolved: that figure is the GATE resolver's (nres/<gate rows>),
      # and a record with no gate row must print 0/0 rather than a review resolution standing in
      # for a gate one.
      return()
    endif()
    # The detail names the PATH, not the whole pointer: the heading is the half that failed, and a
    # detail carrying `#8` would make the refusal read as a different path's.
    gate_fail(profile-discharge-review-missing "${id}/${rdetail}")
    return()
  endif()
  # `none`: EVERY debt id the pointer names, and at least one, is held as a whole token by either
  # named ledger, AND the row carries a real reversal. EVERY, not the first: W11.2's pointer names two
  # ledgers (`F-07 M-09`), and resolving on whichever id is located first would satisfy "the debt row
  # id" with half a pointer (LO-06).
  set(all_found TRUE)
  set(any_id FALSE)
  string(REGEX REPLACE "[ \t]+" ";" debts "${ptr}")
  foreach(d IN LISTS debts)
    if(d STREQUAL "" OR d STREQUAL "-")
      continue()
    endif()
    set(any_id TRUE)
    set(found FALSE)
    foreach(led IN LISTS PD_DEBT_LEDGERS)
      pd_text(ltxt "${led}")
      if(NOT ltxt STREQUAL "")
        pd_has_token(hit "${d}" "${ltxt}")
        if(hit)
          set(found TRUE)
          get_property(seen GLOBAL PROPERTY PD_DEBT_FOUND)
          if(NOT "${d}" IN_LIST seen)
            set_property(GLOBAL APPEND PROPERTY PD_DEBT_FOUND "${d}")
          endif()
          break()
        endif()
      endif()
    endforeach()
    if(NOT found)
      set(all_found FALSE)
    endif()
  endforeach()
  pd_reversal_ok(revok "${rec}")
  if(NOT (all_found AND any_id AND revok))
    gate_fail(profile-discharge-none-unrecorded "${id}")
    return()
  endif()
endfunction()

# The derived rule set, compared to the committed inventory BOTH WAYS. `derived` is
# |tops + provisions| (7 + 11 = 18 at this commit), `worked` is the three W22.2 names that the
# derivation's two halves do not already hold, and their sum is the 21 the inventory must equal.
function(pd_derivation out_derived out_worked out_sum)
  set(derived "")
  set(tops "")
  set(provs "")
  set(rel ".planning/ops/GUARDRAILS-v0.6.md")
  set(ntop 0)
  set(nprov 0)
  set(nwork 0)
  set(nsum 0)
  if(NOT EXISTS "${ROOT}/${rel}")
    # Refused ONCE, by name: a silent empty derived set would make the both-way comparison pass on
    # a tree that lost the prose it is derived from.
    gate_fail(discharge-rules-derivation-missing "${rel}")
  else()
    pd_render_lines(glines "${rel}")
    set(insec FALSE)
    foreach(l IN LISTS glines)
      if(l MATCHES "^### 1[.]3 ")
        set(insec TRUE)
        continue()
      endif()
      if(l MATCHES "^### 1[.]4")
        set(insec FALSE)
        continue()
      endif()
      if(NOT insec)
        continue()
      endif()
      if(l MATCHES "^\\*\\*(W[0-9]+(-prime)?([.][0-9]+)?)")
        list(APPEND tops "${CMAKE_MATCH_1}")
      elseif(l MATCHES "^\\*(W[0-9]+(-prime)?[.][0-9]+):")
        list(APPEND provs "${CMAKE_MATCH_1}")
      endif()
    endforeach()
    list(REMOVE_DUPLICATES tops)
    list(REMOVE_DUPLICATES provs)
    list(LENGTH tops ntop)
    list(LENGTH provs nprov)
    set(derived ${tops} ${provs})
    list(REMOVE_DUPLICATES derived)
    foreach(w IN LISTS PD_WORKED_CONVERSIONS)
      if(NOT "${w}" IN_LIST derived)
        list(APPEND derived "${w}")
        math(EXPR nwork "${nwork} + 1")
      endif()
    endforeach()
    list(SORT derived)
    list(LENGTH derived nsum)
    # Both directions, under this comparison's own prefix.
    read_ids(inv "data/expected/discharge-rules.ids" discharge-rules)
    foreach(x IN LISTS inv)
      if(NOT "${x}" IN_LIST derived)
        gate_fail(discharge-rules-id-missing "${x}")
      endif()
    endforeach()
    foreach(x IN LISTS derived)
      if(NOT "${x}" IN_LIST inv)
        gate_fail(discharge-rules-id-extra "${x}")
      endif()
    endforeach()
    # The two halves reach the line only as their sum plus the worked conversions, which is the shape
    # the plan's verify anchors on; the halves themselves are in this comment and in the SUMMARY
    # (7 top-level + 11 provisions = 18).
  endif()
  math(EXPR nderived "${ntop} + ${nprov}")
  set(${out_derived} "${nderived}" PARENT_SCOPE)
  set(${out_worked} "${nwork}" PARENT_SCOPE)
  set(${out_sum} "${nsum}" PARENT_SCOPE)
endfunction()

function(hook_finish)
  gate_count(pd_nr pd-discharge-rows)
  gate_count(pd_ng pd-gate-rows)
  gate_count(pd_nres pd-resolved)
  get_property(debt GLOBAL PROPERTY PD_DEBT_FOUND)
  list(LENGTH debt pd_nd)
  pd_derivation(nderived nworked nsum)
  gate_stat(discharge-rows "${pd_nr}")
  gate_stat(discharge-resolved "${pd_nres}/${pd_ng}")
  gate_stat(debt-sources 2)
  gate_stat(debt-rows "${pd_nd}")
  if(pd_ng EQUAL 0)
    gate_fail(profile-discharge-resolved-zero "${pd_nres}/${pd_ng}")
  endif()
  message(STATUS "discharge-derived=${nderived}+${nworked}=${nsum}")
endfunction()
