# SPDX-License-Identifier: MIT
# The four counts the `sources` step's pass line prints, re-derived from the two record files and
# compared to what their kinds printed (SECURITY.md F-03, ORACLE-01 clause 7, 21-VALIDATION G-04,
# VID-09, GUARDRAILS-v0.5 W14.1). Run as a script:
#   cmake -DROOT=<tree> -DCHECK_DIR=tools/check -DSTEP_OUT=<file> -P tools/check/sources-stats.cmake
#
# Why this file exists: a kind counts its own tokens in hook_finish() and registers them through
# gate_stat(), so a DELETED gate_stat call is invisible to every reader of the pass line, and a
# literal in its place prints a number the record does not hold. Both were measured green on the real
# tree (deleting the call left `admissible=` absent at rc 0; replacing the arithmetic with `2` printed
# 2 while the record held 3 admissible rows). `tools/check/pass-line.sh` checks only that a pass line
# exists and is last, so nothing sampled the VALUE.
#
# The rule is therefore two-limbed for every count and both limbs are refusals, never a silent
# omission:
#   (1) the inner pass line of the kind that owns the count must carry the token -- a token that
#       vanished is refused by name;
#   (2) each token's value must equal a count taken from a record file by THIS file, which shares no
#       counter with the kind. `sources-candidates` and `admissible` come from
#       data/sources/candidates.json (the length of its `candidates` array, and the number of rows
#       whose `admissibility` is exactly `admissible`); `source-verdict-rows` and `prints-rule` come
#       from data/sources/verdict.json (the length of its `verdicts` array, and the number of rows
#       whose `disposition` is exactly `prints-rule`). Phase 22's exit is the pair
#       `admissible`/`prints-rule`, and both are printed from these two files and from nowhere else.
# The `sources` step prints the derivation this file produces, not either kind's line, so neither
# number can come from a literal even if both limbs were bypassed.
#
# Failure tokens: sources-stat-missing: <token> (the owning inner pass line carries no such token, or
#   there is no such inner pass line at all), sources-stat-underived: <token> (the token's value is
#   not the record's, or the record cannot be read at all).
# Success line: "sources-stats pass sources-candidates=<n> admissible=<k> source-verdict-rows=<m>
#   prints-rule=<p>".
cmake_minimum_required(VERSION 3.25)

foreach(required ROOT CHECK_DIR STEP_OUT)
  if(NOT DEFINED ${required} OR "${${required}}" STREQUAL "")
    message(FATAL_ERROR "sources-stats.cmake is missing ${required}")
  endif()
endforeach()
include("${CHECK_DIR}/lib.cmake")

set(LEDGER "data/sources/candidates.json")
set(VERDICT "data/sources/verdict.json")

# The candidate ledger's own counts. Fail-closed: a file that is absent, empty, unparseable or
# carries no `candidates` array yields a negative count, which no pass line can equal, so both tokens
# are then refused as underived rather than compared to zero.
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

# The verdict record's own counts, on the same fail-closed rule: -1 for both when the file is absent,
# empty or unparseable, which no pass line can equal.
set(m -1)
set(p -1)
if(EXISTS "${ROOT}/${VERDICT}")
  file(SIZE "${ROOT}/${VERDICT}" vsz)
  if(NOT vsz EQUAL 0)
    file(READ "${ROOT}/${VERDICT}" vdoc)
    string(JSON vt ERROR_VARIABLE verr TYPE "${vdoc}")
    if("${verr}" STREQUAL "NOTFOUND" AND vt STREQUAL "OBJECT")
      json_type(ct2 "${vdoc}" verdicts)
      if(ct2 STREQUAL "ARRAY")
        string(JSON m LENGTH "${vdoc}" verdicts)
        set(p 0)
        if(m GREATER 0)
          math(EXPR vlast "${m} - 1")
          foreach(i RANGE 0 ${vlast})
            string(JSON vrec GET "${vdoc}" verdicts ${i})
            set(disp "")
            json_type(dt "${vrec}" disposition)
            if(dt STREQUAL "STRING")
              string(JSON disp GET "${vrec}" disposition)
            endif()
            if(disp STREQUAL "prints-rule")
              math(EXPR p "${p} + 1")
            endif()
          endforeach()
        endif()
      endif()
    endif()
  endif()
endif()

# The inner pass lines: the LAST `-- source-candidates pass ` line and the LAST
# `-- source-verdict pass ` line, if any. A file with none leaves the text empty, and that kind's
# tokens are then refused as missing -- the shape a deleted gate_stat produces is exactly a line that
# lacks the token, and the shape a removed print produces is a file that lacks the line.
set(cand_inner "")
set(verd_inner "")
if(EXISTS "${STEP_OUT}")
  file(READ "${STEP_OUT}" otxt)
  gate_lines(olines "${otxt}")
  foreach(l IN LISTS olines)
    gate_unprotect(l "${l}")
    string(STRIP "${l}" l)
    if(l MATCHES "^-- source-candidates pass ")
      set(cand_inner "${l}")
    elseif(l MATCHES "^-- source-verdict pass ")
      set(verd_inner "${l}")
    endif()
  endforeach()
endif()

function(stat_token out line name expected)
  set(printed "MISSING")
  if(NOT line STREQUAL "")
    string(REGEX MATCH "(^| )${name}=([0-9]+)( |$)" mt "${line}")
    if(NOT mt STREQUAL "")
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

stat_token(nout "${cand_inner}" sources-candidates "${n}")
stat_token(kout "${cand_inner}" admissible "${k}")
stat_token(mout "${verd_inner}" source-verdict-rows "${m}")
stat_token(pout "${verd_inner}" prints-rule "${p}")
gate_stat(sources-candidates "${nout}")
gate_stat(admissible "${kout}")
gate_stat(source-verdict-rows "${mout}")
gate_stat(prints-rule "${pout}")
gate_finish(sources-stats)
