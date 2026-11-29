# SPDX-License-Identifier: MIT
# The applicability, discharge, classification and deferral vocabularies (plan 25-01, TOOL-12,
# W22.1, W23; the last two added by plan 26-01, TOOL-13).
# A SCRIPT, not a kind: tools/check/steps/profile.sh invokes it BEFORE any kind dispatch, because
# records.cmake returns through gate_finish when the record file is absent or empty, so a vocabulary
# limb hosted in a hook_finish would silently not run (measured: an emptied ledger prints
# `-- FAIL profile-file-empty: ...` and exits 1 with no stats at all).
# Inputs (passed with -D): ROOT (the tree under test), CHECK_DIR (this directory).
# Failure tokens:
#   profile-vocab-pair: <word>                      a stored row's word is in no pair (a fourth word)
#   profile-vocab-denotation: <word>                the stored meaning is not the meaning that word
#                                                   denotes (a re-pointed word, both words still legal)
#   profile-vocab-missing: <word>                   a word the pair list holds is absent from the file
#   profile-vocab-count-inventory-missing: <path>    the count pin is absent or holds no row (A-25-03)
#   profile-vocab-count-missing: <token>            the count pin names no such token
#   profile-vocab-count-stale: <token> (printed <p>, expected <e>)   printed count != its pin
# Stats: exactly one value line, and NO pass line (only steps/profile.sh prints one):
#   applicable-vocab=<n> discharge-vocab=<n> denotation=<n>/<d> class-vocab=<n> deferral-vocab=<n>
#   The two new tokens are appended at the END of that line on purpose: steps/profile.sh anchors its
#   `applicable-vocab` parse at `^` and reads `denotation` with a leading `.*`, so a new LEADING token
#   would make a CORRECT tree exit 1 (the 25-01 lesson). `denotation`'s numerator and denominator stay
#   APP_PAIRS/DIS_PAIRS and the stored applicable-vocab pin (P13): feeding the two new vocabularies in
#   would print denotation=5/5 and move a completed requirement's frozen token.
#   `applicable-vocab`/`discharge-vocab` are the two files' data-row counts, which is what the count
#   pin pins. `denotation`'s numerator is the weaker vocabulary's PINNED count -- rows whose stored
#   meaning resolved to the meaning their word denotes -- and its denominator is the STORED
#   applicable-vocab pin, never list(LENGTH), so a lost word prints 2/3 and never 2/2.
# This tree's `math(EXPR r "3 < 4")` is a hard syntax error, so every comparison below is `if()`;
# `math(EXPR)` appears only for `+` and `-`.
cmake_minimum_required(VERSION 3.25)

foreach(required ROOT CHECK_DIR)
  if(NOT DEFINED ${required} OR "${${required}}" STREQUAL "")
    message(FATAL_ERROR "profile-vocab.cmake is missing ${required}")
  endif()
endforeach()
include("${CHECK_DIR}/lib.cmake")

set(APP_FILE "data/expected/profile-applicability.ids")
set(DIS_FILE "data/expected/profile-discharge.ids")
set(CLASS_FILE "data/expected/profile-classes.ids")
set(DEF_FILE "data/expected/profile-deferral.ids")
set(CNT_FILE "data/expected/profile-vocab-count.ids")

# The canonical word -> meaning pin, one list per vocabulary, each entry "<word>|<meaning>" (the
# sources-ledger.cmake:1003 VOCAB_PAIRS shape, reused and not copied: those seven words are the
# source ledger's disposition vocabulary, these three plus three are this phase's).
# Membership alone cannot see a word re-pointed at ANOTHER word's meaning -- the F-05 exploit -- so
# the pair list is what turns a silent re-pointing into a finding.
set(APP_PAIRS
  "generator-read|generator-read-the-field-before-any-measurement"
  "generator-unread|no-generator-reads-the-field"
  "core-read|the-core-reads-the-field-at-runtime")
set(DIS_PAIRS
  "gate|the-word-that-names-a-registered-gate-triple"
  "review|the-word-that-names-a-committed-record-and-a-dated-line"
  "none|the-word-that-names-a-debt-id-and-a-reversal")
# Plan 26-01's two closed vocabularies, same shape and same refusals. The class words are the ones
# tools/check/kinds/profile-dependents.cmake DERIVES from a row's cells; the deferral words are the
# values its required `reason` key may hold, beside the sentinel `none`.
set(CLASS_PAIRS
  "inert-gated|no-generator-reads-the-field-and-a-gate-proves-it-inert"
  "inert-adjudicated|a-mechanism-cannot-decide-the-field-so-a-dated-adjudication-does"
  "policy-refused|the-generator-compares-the-value-against-a-closed-set-and-refuses-any-other-member"
  "measurable|the-value-is-accepted-and-moves-a-designated-initializer-member"
  "deferred|no-prediction-can-be-written-for-the-field-before-the-freeze")
set(DEF_PAIRS
  "no-params-injection|the-generator-takes-no-parameters-here"
  "no-capability-in-this-tree|the-mechanism-that-would-move-the-field-is-not-built-in-this-tree"
  "policy-refused|a-closed-set-in-the-generator-refuses-every-alternate-value"
  "owner-hard-stop|the-owner-has-stopped-work-on-the-field")

# The two-column reader (the kinds/source-candidates.cmake:23-42 shape). read_ids() appends whole
# lines (lib.cmake), so a "<word> <meaning>" file cannot be read with it and lib.cmake is left alone
# rather than gaining a second variant. Each file is parsed once per run: the result is cached in a
# GLOBAL property with its own _SET marker.
function(pv_rows out relpath)
  get_property(isset GLOBAL PROPERTY "PV:${relpath}:SET")
  if(NOT isset)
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
        # One canonical single-space separator, so the word/meaning split below is the file's own.
        string(REGEX REPLACE "[ \t]+" " " l "${l}")
        list(APPEND vals "${l}")
      endforeach()
    endif()
    set_property(GLOBAL PROPERTY "PV:${relpath}" "${vals}")
    set_property(GLOBAL PROPERTY "PV:${relpath}:SET" TRUE)
  endif()
  get_property(vals GLOBAL PROPERTY "PV:${relpath}")
  set(${out} "${vals}" PARENT_SCOPE)
endfunction()

# Resolve one vocabulary. Three refusals, in this order, each followed by continue() so one word
# fires one token: a word in no pair (-pair), a meaning that is not the meaning that word denotes
# (-denotation), and a pinned word the file does not carry (-missing). Rows are counted as the file
# holds them, because that is the number the count pin pins.
function(pv_resolve relpath pairs out_rows out_pinned)
  pv_rows(rows "${relpath}")
  set(seen "")
  set(nrows 0)
  set(npinned 0)
  foreach(row IN LISTS rows)
    math(EXPR nrows "${nrows} + 1")
    string(FIND "${row}" " " sp)
    if(sp LESS 1)
      # A row with no second field denotes nothing; it is named as a pair defect, not skipped.
      gate_fail(profile-vocab-pair "${row}")
      continue()
    endif()
    string(SUBSTRING "${row}" 0 ${sp} w)
    math(EXPR sp1 "${sp} + 1")
    string(SUBSTRING "${row}" ${sp1} -1 m)
    list(APPEND seen "${w}")
    set(want "")
    set(known FALSE)
    foreach(p IN LISTS pairs)
      string(FIND "${p}" "|" b1)
      string(SUBSTRING "${p}" 0 ${b1} pw)
      if(pw STREQUAL w)
        set(known TRUE)
        math(EXPR b2 "${b1} + 1")
        string(SUBSTRING "${p}" ${b2} -1 want)
        break()
      endif()
    endforeach()
    if(NOT known)
      gate_fail(profile-vocab-pair "${w}")
      continue()
    endif()
    if(NOT m STREQUAL want)
      gate_fail(profile-vocab-denotation "${w}")
      continue()
    endif()
    math(EXPR npinned "${npinned} + 1")
  endforeach()
  # A word the pair list holds and the file does not carry is refused by name. The loop runs over the
  # PAIR list, so a file that lost every row still names the three words it owes.
  foreach(p IN LISTS pairs)
    string(FIND "${p}" "|" b1)
    string(SUBSTRING "${p}" 0 ${b1} pw)
    if(NOT "${pw}" IN_LIST seen)
      gate_fail(profile-vocab-missing "${pw}")
    endif()
  endforeach()
  set(${out_rows} "${nrows}" PARENT_SCOPE)
  set(${out_pinned} "${npinned}" PARENT_SCOPE)
endfunction()

pv_resolve("${APP_FILE}" "${APP_PAIRS}" app_rows app_pinned)
pv_resolve("${DIS_FILE}" "${DIS_PAIRS}" dis_rows dis_pinned)
pv_resolve("${CLASS_FILE}" "${CLASS_PAIRS}" cls_rows cls_pinned)
pv_resolve("${DEF_FILE}" "${DEF_PAIRS}" def_rows def_pinned)

# The count pin (the steps/important-gates.sh:249-262 limb). An absent pin, or one holding no row, is
# refused ONCE by name and by its own path: an absent pin must never read as agreement (A-25-03).
set(pin_app "")
set(pin_dis "")
set(pin_cls "")
set(pin_def "")
set(cntok FALSE)
if(NOT EXISTS "${ROOT}/${CNT_FILE}")
  gate_fail(profile-vocab-count-inventory-missing "${CNT_FILE}")
else()
  file(READ "${ROOT}/${CNT_FILE}" ctxt)
  gate_lines(clines "${ctxt}")
  set(npinrows 0)
  foreach(l IN LISTS clines)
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
    list(GET f 0 tok)
    list(GET f 1 val)
    math(EXPR npinrows "${npinrows} + 1")
    if(tok STREQUAL "applicable-vocab")
      set(pin_app "${val}")
    elseif(tok STREQUAL "discharge-vocab")
      set(pin_dis "${val}")
    elseif(tok STREQUAL "class-vocab")
      set(pin_cls "${val}")
    elseif(tok STREQUAL "deferral-vocab")
      set(pin_def "${val}")
    endif()
  endforeach()
  if(npinrows EQUAL 0)
    gate_fail(profile-vocab-count-inventory-missing "${CNT_FILE}")
  else()
    set(cntok TRUE)
  endif()
endif()

# One refusal per token, both numbers printed when they disagree (important-gates.sh:303-310).
if(cntok)
  if(pin_app STREQUAL "")
    gate_fail(profile-vocab-count-missing "applicable-vocab")
  elseif(NOT "${app_rows}" STREQUAL "${pin_app}")
    gate_fail(profile-vocab-count-stale "applicable-vocab (printed ${app_rows}, expected ${pin_app})")
  endif()
  if(pin_dis STREQUAL "")
    gate_fail(profile-vocab-count-missing "discharge-vocab")
  elseif(NOT "${dis_rows}" STREQUAL "${pin_dis}")
    gate_fail(profile-vocab-count-stale "discharge-vocab (printed ${dis_rows}, expected ${pin_dis})")
  endif()
  if(pin_cls STREQUAL "")
    gate_fail(profile-vocab-count-missing "class-vocab")
  elseif(NOT "${cls_rows}" STREQUAL "${pin_cls}")
    gate_fail(profile-vocab-count-stale "class-vocab (printed ${cls_rows}, expected ${pin_cls})")
  endif()
  if(pin_def STREQUAL "")
    gate_fail(profile-vocab-count-missing "deferral-vocab")
  elseif(NOT "${def_rows}" STREQUAL "${pin_def}")
    gate_fail(profile-vocab-count-stale "deferral-vocab (printed ${def_rows}, expected ${pin_def})")
  endif()
endif()

# The denotation. Numerator: the weaker vocabulary's pinned count, so 3/3 can only print when both
# vocabularies are fully pinned. Denominator: the STORED pin, never list(LENGTH), so a lost word
# prints 2/3 rather than shrinking quietly. if() comparisons only -- math(EXPR) has no comparison.
set(den_n ${app_pinned})
if(dis_pinned LESS den_n)
  set(den_n ${dis_pinned})
endif()
if(pin_app STREQUAL "")
  set(den_d 0)
else()
  set(den_d ${pin_app})
endif()

# The value line, last of all and unprefixed so a `s/^applicable-vocab=.../` parse sees it. It is
# emitted on every run, including a failing one, because profile.sh must be able to tell a renamed
# stat (empty, and therefore a failure) from a count that legitimately moved.
message("applicable-vocab=${app_rows} discharge-vocab=${dis_rows} denotation=${den_n}/${den_d} class-vocab=${cls_rows} deferral-vocab=${def_rows}")

get_property(pv_failures GLOBAL PROPERTY GATE_FAILURES)
list(LENGTH pv_failures pv_nf)
if(pv_nf GREATER 0)
  message(FATAL_ERROR "profile-vocab: ${pv_nf} failure(s)")
endif()
