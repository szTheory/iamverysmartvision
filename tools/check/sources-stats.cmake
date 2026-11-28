# SPDX-License-Identifier: MIT
# The two counts the `sources` step's pass line prints, re-derived from the ledger file and compared
# to what the source-candidates kind printed (SECURITY.md F-03, ORACLE-01 clause 7, 21-VALIDATION
# G-04). Run as a script:
#   cmake -DROOT=<tree> -DCHECK_DIR=tools/check -DSTEP_OUT=<file> -P tools/check/sources-stats.cmake
#
# Why this file exists: the kind counts `sources-candidates` and `admissible` in hook_finish() and
# registers them through gate_stat(), so a DELETED gate_stat call is invisible to every reader of the
# pass line, and a literal in its place prints a number the ledger does not hold. Both were measured
# green on the real tree (deleting the call left `admissible=` absent at rc 0; replacing the
# arithmetic with `2` printed 2 while the record held 3 admissible rows). `tools/check/pass-line.sh`
# checks only that a pass line exists and is last, so nothing sampled the VALUE.
#
# The rule is therefore two-limbed and both limbs are refusals, never a silent omission:
#   (1) the inner pass line must carry both tokens -- a token that vanished is refused by name;
#   (2) each token's value must equal a count taken from data/sources/candidates.json by THIS file,
#       which shares no counter with the kind: `sources-candidates` is the length of the `candidates`
#       array and `admissible` is the number of rows whose `admissibility` is exactly `admissible`.
# The `sources` step prints the derivation this file produces, not the kind's line, so the number
# Phase 22 reads cannot come from a literal even if both limbs were bypassed.
#
# Failure tokens: sources-stat-missing: <token> (the inner pass line carries no such token, or there
#   is no inner pass line at all), sources-stat-underived: <token> (the token's value is not the
#   ledger's, or the ledger cannot be read at all).
# Success line: "sources-stats pass sources-candidates=<n> admissible=<k>".
cmake_minimum_required(VERSION 3.25)

foreach(required ROOT CHECK_DIR STEP_OUT)
  if(NOT DEFINED ${required} OR "${${required}}" STREQUAL "")
    message(FATAL_ERROR "sources-stats.cmake is missing ${required}")
  endif()
endforeach()
include("${CHECK_DIR}/lib.cmake")

set(LEDGER "data/sources/candidates.json")

# The ledger's own counts. Fail-closed: a file that is absent, empty, unparseable or carries no
# `candidates` array yields a negative count, which no pass line can equal, so both tokens are then
# refused as underived rather than compared to zero.
set(n -1)
set(k -1)
if(EXISTS "${ROOT}/${LEDGER}")
  file(SIZE "${ROOT}/${LEDGER}" lsz)
  if(NOT lsz EQUAL 0)
    file(READ "${ROOT}/${LEDGER}" doc)
    string(JSON rt ERROR_VARIABLE lerr TYPE "${doc}")
    if("${lerr}" STREQUAL "NOTFOUND" AND rt STREQUAL "OBJECT")
      json_type(ct "${doc}" candidates)
      if(ct STREQUAL "ARRAY")
        string(JSON n LENGTH "${doc}" candidates)
        set(k 0)
        if(n GREATER 0)
          math(EXPR last "${n} - 1")
          foreach(i RANGE 0 ${last})
            string(JSON rec GET "${doc}" candidates ${i})
            set(adm "")
            json_type(at "${rec}" admissibility)
            if(at STREQUAL "STRING")
              string(JSON adm GET "${rec}" admissibility)
            endif()
            if(adm STREQUAL "admissible")
              math(EXPR k "${k} + 1")
            endif()
          endforeach()
        endif()
      endif()
    endif()
  endif()
endif()

# The inner pass line: the LAST `-- source-candidates pass ` line, if any. A file with none leaves the
# text empty, and both tokens below are then refused as missing -- the shape a deleted gate_stat
# produces is exactly a line that lacks the token, and the shape a removed print produces is a file
# that lacks the line.
set(inner "")
if(EXISTS "${STEP_OUT}")
  file(READ "${STEP_OUT}" otxt)
  gate_lines(olines "${otxt}")
  foreach(l IN LISTS olines)
    gate_unprotect(l "${l}")
    string(STRIP "${l}" l)
    if(l MATCHES "^-- source-candidates pass ")
      set(inner "${l}")
    endif()
  endforeach()
endif()

function(stat_token out name expected)
  set(printed "MISSING")
  if(NOT inner STREQUAL "")
    string(REGEX MATCH "(^| )${name}=([0-9]+)( |$)" m "${inner}")
    if(NOT m STREQUAL "")
      set(printed "${CMAKE_MATCH_2}")
    endif()
  endif()
  if(printed STREQUAL "MISSING")
    gate_fail(sources-stat-missing "${name}")
  elseif(NOT printed STREQUAL "${expected}")
    gate_fail(sources-stat-underived "${name} (printed ${printed}, ledger ${expected})")
  endif()
  set(${out} "${expected}" PARENT_SCOPE)
endfunction()

stat_token(nout sources-candidates "${n}")
stat_token(kout admissible "${k}")
gate_stat(sources-candidates "${nout}")
gate_stat(admissible "${kout}")
gate_finish(sources-stats)
