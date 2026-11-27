# SPDX-License-Identifier: MIT
# The closed source ledger's cross-file limbs (ORACLE-01, D-59, GUARDRAILS-v0.5 W11), run as a script:
#   cmake -DROOT=<tree> -DCHECK_DIR=tools/check -P tools/check/sources-ledger.cmake
# Two directions of set equality between the ledger's id set and the frozen list, each with its own
# token, plus the empty guards that stop the equality being the equality of two empty sets.
# Failure tokens: source-ledger-empty: <path> (a ledger, an ids file or a classes file that is absent
#   or holds no data line), source-ledger-id-missing: <id> (a frozen line the ledger does not hold),
#   source-ledger-id-extra: <id> (a ledger row the frozen list does not hold),
#   source-ledger-freeze-missing: <path> (no pin file, or a pin file with no pin line),
#   source-ledger-freeze-stale: <path> (a required file whose recomputed digest does not match its
#   pin line, or which has no pin line at all).
# Stats: ledger-ids=<ledger rows>/<frozen lines>, ledger-freeze=<matched>/<required>.
# Success line: "sources-ledger pass <stats>".
# The frozen list is three columns ("<slug> <SRC-id-or-dash> <admissibility>") and read_ids appends
# whole lines, so every reader here takes the FIRST field of a line and lib.cmake is left alone.
cmake_minimum_required(VERSION 3.25)

foreach(required ROOT CHECK_DIR)
  if(NOT DEFINED ${required} OR "${${required}}" STREQUAL "")
    message(FATAL_ERROR "sources-ledger.cmake is missing ${required}")
  endif()
endforeach()
include("${CHECK_DIR}/lib.cmake")

set(LEDGER "data/sources/candidates.json")
set(IDS "data/expected/source-candidates.ids")
set(CLASSES "data/expected/source-classes.ids")

# First field of every non-comment, non-blank line. An absent file yields the empty list, which the
# caller refuses by name; a line whose first field is empty is skipped.
function(ledger_first_fields out relpath)
  set(vals "")
  if(EXISTS "${ROOT}/${relpath}")
    file(READ "${ROOT}/${relpath}" txt)
    gate_lines(lines "${txt}")
    foreach(l IN LISTS lines)
      gate_unprotect(l "${l}")
      string(STRIP "${l}" l)
      if(l STREQUAL "" OR l MATCHES "^#")
        continue()
      endif()
      string(REGEX REPLACE "[ \t]+" ";" f "${l}")
      list(GET f 0 v)
      if(NOT v STREQUAL "")
        list(APPEND vals "${v}")
      endif()
    endforeach()
  endif()
  set(${out} "${vals}" PARENT_SCOPE)
endfunction()

# The ledger's id set, in document order. A file that is absent, empty or unparseable yields the
# empty list and is refused by name below rather than skipped.
set(row_ids "")
set(ledger_ok TRUE)
if(NOT EXISTS "${ROOT}/${LEDGER}")
  set(ledger_ok FALSE)
else()
  file(SIZE "${ROOT}/${LEDGER}" lsz)
  if(lsz EQUAL 0)
    set(ledger_ok FALSE)
  else()
    file(READ "${ROOT}/${LEDGER}" doc)
    string(JSON rt ERROR_VARIABLE lerr TYPE "${doc}")
    if(NOT "${lerr}" STREQUAL "NOTFOUND")
      set(ledger_ok FALSE)
    else()
      json_type(ct "${doc}" candidates)
      if(NOT ct STREQUAL "ARRAY")
        set(ledger_ok FALSE)
      else()
        string(JSON n LENGTH "${doc}" candidates)
        if(n GREATER 0)
          math(EXPR last "${n} - 1")
          foreach(i RANGE 0 ${last})
            string(JSON rec GET "${doc}" candidates ${i})
            json_type(it "${rec}" id)
            if(it STREQUAL "STRING")
              string(JSON rid GET "${rec}" id)
              list(APPEND row_ids "${rid}")
            endif()
          endforeach()
        endif()
        if(row_ids STREQUAL "")
          set(ledger_ok FALSE)
        endif()
      endif()
    endif()
  endif()
endif()
if(NOT ledger_ok)
  gate_fail(source-ledger-empty "${LEDGER}")
endif()

# The frozen list's slugs, and the class vocabulary's members.
ledger_first_fields(frozen "${IDS}")
if(frozen STREQUAL "")
  gate_fail(source-ledger-empty "${IDS}")
endif()
ledger_first_fields(classes "${CLASSES}")
if(classes STREQUAL "")
  gate_fail(source-ledger-empty "${CLASSES}")
endif()

# Both directions. A line the ledger does not hold, then a row the frozen list does not hold.
foreach(x IN LISTS frozen)
  if(NOT "${x}" IN_LIST row_ids)
    gate_fail(source-ledger-id-missing "${x}")
  endif()
endforeach()
foreach(x IN LISTS row_ids)
  if(NOT "${x}" IN_LIST frozen)
    gate_fail(source-ledger-id-extra "${x}")
  endif()
endforeach()

list(LENGTH row_ids nrows)
list(LENGTH frozen nfrozen)
gate_stat(ledger-ids "${nrows}/${nfrozen}")

# ---- the freeze pin -------------------------------------------------------------------------
# One "<path> <sha256>" line per pinned ledger file, recomputed here with cmake -E sha256sum. The
# REQUIRED set is named in this script and never read out of the pin file: a denominator counted by
# the same loop that counts the numerator would read n/n after a deleted pin line and hide the
# shortfall, so the numerator alone moves (1/2). 21-03 widens the set with docs/stic/source-forms.md.
set(FREEZE "data/expected/source-ledger-freeze.ids")
set(FREEZE_REQUIRED
  "data/sources/candidates.json"
  "data/expected/source-candidates.ids")
list(LENGTH FREEZE_REQUIRED nrequired)
set(pin_pairs "")
if(NOT EXISTS "${ROOT}/${FREEZE}")
  gate_fail(source-ledger-freeze-missing "${FREEZE}")
else()
  file(SIZE "${ROOT}/${FREEZE}" fsz)
  if(fsz EQUAL 0)
    gate_fail(source-ledger-freeze-missing "${FREEZE} (empty)")
  else()
    file(READ "${ROOT}/${FREEZE}" ptxt)
    gate_lines(plines "${ptxt}")
    foreach(l IN LISTS plines)
      gate_unprotect(l "${l}")
      string(STRIP "${l}" l)
      if(l STREQUAL "" OR l MATCHES "^#")
        continue()
      endif()
      string(REGEX REPLACE "[ \t]+" ";" f "${l}")
      list(LENGTH f nf)
      if(nf LESS 2)
        continue()
      endif()
      list(GET f 0 pp)
      list(GET f 1 psha)
      list(APPEND pin_pairs "${pp}|${psha}")
    endforeach()
    if(pin_pairs STREQUAL "")
      gate_fail(source-ledger-freeze-missing "${FREEZE} (no pin line)")
    endif()
  endif()
endif()

set(freeze_matched 0)
foreach(req IN LISTS FREEZE_REQUIRED)
  set(want "")
  foreach(pair IN LISTS pin_pairs)
    string(FIND "${pair}" "${req}|" pos)
    if(pos EQUAL 0)
      string(LENGTH "${req}" rlen)
      math(EXPR off "${rlen} + 1")
      string(SUBSTRING "${pair}" ${off} -1 w)
      set(want "${w}")
      break()
    endif()
  endforeach()
  if(want STREQUAL "")
    gate_fail(source-ledger-freeze-stale "${req} (no pin line)")
    continue()
  endif()
  if(NOT EXISTS "${ROOT}/${req}")
    gate_fail(source-ledger-freeze-stale "${req} (missing)")
    continue()
  endif()
  # cmake -E sha256sum prints "<hex>  <path>" with two spaces; take the leading hex run.
  execute_process(COMMAND "${CMAKE_COMMAND}" -E sha256sum "${ROOT}/${req}"
                  OUTPUT_VARIABLE hsum ERROR_QUIET RESULT_VARIABLE hrc)
  if(NOT hrc EQUAL 0)
    gate_fail(source-ledger-freeze-stale "${req} (hash failed)")
    continue()
  endif()
  string(STRIP "${hsum}" hsum)
  string(REGEX MATCH "^[0-9a-fA-F]+" got "${hsum}")
  if(got STREQUAL "")
    gate_fail(source-ledger-freeze-stale "${req} (hash failed)")
    continue()
  endif()
  if(got STREQUAL want)
    math(EXPR freeze_matched "${freeze_matched} + 1")
  else()
    gate_fail(source-ledger-freeze-stale "${req}")
  endif()
endforeach()
gate_stat(ledger-freeze "${freeze_matched}/${nrequired}")

gate_finish(sources-ledger)
