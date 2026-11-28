# SPDX-License-Identifier: MIT
# The exit's recorded negative, re-derived and compared (SECURITY.md F-01, the audit's T-22-13,
# VID-09, ORACLE-01 clause 7). Run as a script from the `discrepancies` step:
#   cmake -DROOT=<tree> -DCHECK_DIR=tools/check -DSTEP_OUT=<kind output file> -P tools/check/exit-negative.cmake
#
# Why this file exists: the phase's exit rests on a BOUNDED FINAL NEGATIVE -- six `resolver` rows whose
# `open` status and whose appended `closed-negative:` sentence are the record that the document class
# was searched and none prints the figure. The audit retired that negative with two one-line edits and
# the gate green (measured: `C81` `open` -> `withdrawn` printed `open=100` at rc 0, and the same row's
# appended sentence retracted in place with the `pending:` anchor kept printed `open=101` at rc 0),
# because the kind's `open=` count is printed by `kinds/discrepancy.cmake` and compared to NOTHING,
# and the sentence is compared to NOTHING. This is Phase 21's F-03 shape (an underived printed count)
# on a new surface, and the plan's "a python3 check asserts all six ids are still open" is a one-off
# `<verify>`, not a mechanism.
#
# The rule is two-limbed and both limbs are refusals:
#   (1) THE COUNTS. `discrepancies`, `pending-resolvers` and `open` are re-derived from
#       data/discrepancies.json by THIS file, which shares no counter with the kind, and compared to
#       the values on the kind's own pass line -- the line the step merges into `-- discrepancies
#       pass`. A token that vanished is refused by name and a value the record does not hold is
#       refused by name, so a deleted or literal `gate_stat` call at the print site is a finding and
#       not a number that simply moved. This is the `sources-stats.cmake` idiom (REVIEW.md CR-02)
#       applied to the one count this phase's exit reads.
#   (2) THE RECORDED CLAIM. Every row `data/expected/exit-negative.ids` names must still exist in the
#       record with the status that file states, and its `resolver` must still carry the dated
#       append `Appended 2026-11-28: closed-negative:`. An APPEND is accepted -- a later legitimate
#       re-open writes another dated line after this one and the prefix still matches -- while a
#       RETRACTION (the sentence replaced in place) and a STATUS FLIP are refused. The sentence is
#       not sacred; the point is that retiring the negative is VISIBLE. The inventory is compared
#       one way (each of its rows must be present and agree) because the record holds 110 rows and
#       only six of them carry the negative; the other direction is the kind's own id inventory.
# An absent, empty or unparseable record yields negative counts (-1), which no pass line can equal,
# so the three count tokens are then refused as underived rather than compared to zero.
#
# Failure tokens: exit-negative-inventory-missing: <path> (the six-row inventory is absent or holds
#   no row), exit-negative-inventory-format: <line> (a line that is not `<id> <status>`),
#   exit-negative-status: <id> (<record status>, expected <status>) or <id> (no row),
#   exit-negative-retracted: <id> (the row's resolver no longer carries the dated append),
#   exit-negative-count-missing: <token> (the kind's pass line carries no such token, or there is no
#   such line at all), exit-negative-count-underived: <token> (printed <p>, derived <d>).
# Stats: exit-negative=<rows matched>/<rows named>, exit-negative-derived=<total>/<pending>/<open>
#   (this file's own arithmetic, printed so a run that compared nothing is visible).
cmake_minimum_required(VERSION 3.25)

foreach(required ROOT CHECK_DIR STEP_OUT)
  if(NOT DEFINED ${required} OR "${${required}}" STREQUAL "")
    message(FATAL_ERROR "exit-negative.cmake is missing ${required}")
  endif()
endforeach()
include("${CHECK_DIR}/lib.cmake")

set(RECORD "data/discrepancies.json")
set(INVENTORY "data/expected/exit-negative.ids")
# The recorded claim, as the literal every inventory row must still carry. A later re-open appends
# another dated line after this one, so the prefix keeps matching; a retraction replaces the claim,
# so it stops matching. The date is the phase's own append date and is part of the claim's identity.
set(MARKER "Appended 2026-11-28: closed-negative:")

# ---- limb 1: the record's own three counts, re-derived here --------------------------------
set(ndisc -1)
set(npend -1)
set(nopen -1)
set(rec_ids "")
set(rec_status "")
set(rec_resolver "")
if(EXISTS "${ROOT}/${RECORD}")
  file(SIZE "${ROOT}/${RECORD}" rsz)
  if(NOT rsz EQUAL 0)
    file(READ "${ROOT}/${RECORD}" rdoc)
    string(JSON rt ERROR_VARIABLE rerr TYPE "${rdoc}")
    if("${rerr}" STREQUAL "NOTFOUND" AND rt STREQUAL "OBJECT")
      json_type(dt "${rdoc}" discrepancies)
      if(dt STREQUAL "ARRAY")
        string(JSON ndisc LENGTH "${rdoc}" discrepancies)
        set(npend 0)
        set(nopen 0)
        if(ndisc GREATER 0)
          math(EXPR rlast "${ndisc} - 1")
          foreach(i RANGE 0 ${rlast})
            string(JSON rec GET "${rdoc}" discrepancies ${i})
            set(rid "")
            json_type(it "${rec}" id)
            if(it STREQUAL "STRING")
              string(JSON rid GET "${rec}" id)
            endif()
            set(rst "")
            json_type(st "${rec}" status)
            if(st STREQUAL "STRING")
              string(JSON rst GET "${rec}" status)
            endif()
            set(rres "")
            json_type(rt2 "${rec}" resolver)
            if(rt2 STREQUAL "STRING")
              string(JSON rres GET "${rec}" resolver)
            endif()
            if("${rres}" MATCHES "^pending:")
              math(EXPR npend "${npend} + 1")
            endif()
            if(rst STREQUAL "open")
              math(EXPR nopen "${nopen} + 1")
            endif()
            # The resolver is a sentence and carries semicolons, which CMake lists treat as
            # separators: protected here and unprotected after the parallel lookup below, so the
            # three columns stay aligned with the record's row order.
            string(REPLACE ";" "<SC>" rres "${rres}")
            list(APPEND rec_ids "${rid}")
            list(APPEND rec_status "${rst}")
            list(APPEND rec_resolver "${rres}")
          endforeach()
        endif()
      endif()
    endif()
  endif()
endif()

# ---- limb 2: the six rows the negative names, and the claim each must still carry ----------
set(inv "")
if(NOT EXISTS "${ROOT}/${INVENTORY}")
  gate_fail(exit-negative-inventory-missing "${INVENTORY}")
else()
  file(READ "${ROOT}/${INVENTORY}" itxt)
  gate_lines(ilines "${itxt}")
  foreach(l IN LISTS ilines)
    gate_unprotect(l "${l}")
    string(STRIP "${l}" l)
    if(l STREQUAL "" OR l MATCHES "^#")
      continue()
    endif()
    string(REGEX REPLACE "[ \t]+" ";" f "${l}")
    list(LENGTH f nf)
    if(NOT nf EQUAL 2)
      gate_fail(exit-negative-inventory-format "${l}")
      continue()
    endif()
    list(GET f 0 iid)
    list(GET f 1 ist)
    list(APPEND inv "${iid}|${ist}")
  endforeach()
  list(LENGTH inv ninv)
  if(ninv EQUAL 0)
    gate_fail(exit-negative-inventory-missing "${INVENTORY} (no row)")
  endif()
endif()

list(LENGTH inv ninv)
set(nmatched 0)
foreach(pr IN LISTS inv)
  string(FIND "${pr}" "|" bar)
  string(SUBSTRING "${pr}" 0 ${bar} iid)
  math(EXPR boff "${bar} + 1")
  string(SUBSTRING "${pr}" ${boff} -1 ist)
  list(FIND rec_ids "${iid}" ri)
  if(ri LESS 0)
    gate_fail(exit-negative-status "${iid} (no row)")
    continue()
  endif()
  list(GET rec_status ${ri} rst)
  if(NOT rst STREQUAL ist)
    gate_fail(exit-negative-status "${iid} (${rst}, expected ${ist})")
  else()
    math(EXPR nmatched "${nmatched} + 1")
  endif()
  list(GET rec_resolver ${ri} rres)
  gate_unprotect(rres "${rres}")
  string(FIND "${rres}" "${MARKER}" mk)
  if(mk EQUAL -1)
    gate_fail(exit-negative-retracted "${iid}")
  endif()
endforeach()

# ---- limb 1, continued: the kind's own pass line ------------------------------------------
# The LAST `-- discrepancy pass ` line of the kind's output, which is the line the step merges into
# `-- discrepancies pass`. A file with none leaves the text empty and every token is then refused as
# missing -- the shape a removed print produces.
set(inner "")
if(EXISTS "${STEP_OUT}")
  file(READ "${STEP_OUT}" otxt)
  gate_lines(olines "${otxt}")
  foreach(l IN LISTS olines)
    gate_unprotect(l "${l}")
    string(STRIP "${l}" l)
    if(l MATCHES "^-- discrepancy pass ")
      set(inner "${l}")
    endif()
  endforeach()
endif()

function(neg_token line name expected)
  set(printed "MISSING")
  if(NOT line STREQUAL "")
    string(REGEX MATCH "(^| )${name}=([0-9]+)( |$)" mt "${line}")
    if(NOT mt STREQUAL "")
      set(printed "${CMAKE_MATCH_2}")
    endif()
  endif()
  if(printed STREQUAL "MISSING")
    gate_fail(exit-negative-count-missing "${name}")
  elseif(NOT printed STREQUAL "${expected}")
    gate_fail(exit-negative-count-underived "${name} (printed ${printed}, derived ${expected})")
  endif()
endfunction()

neg_token("${inner}" discrepancies "${ndisc}")
neg_token("${inner}" pending-resolvers "${npend}")
neg_token("${inner}" open "${nopen}")

gate_stat(exit-negative "${nmatched}/${ninv}")
gate_stat(exit-negative-derived "${ndisc}/${npend}/${nopen}")
gate_finish(exit-negative)
