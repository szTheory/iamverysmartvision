# SPDX-License-Identifier: MIT
# The prediction freeze's pin limb, its content limb and the falsifier (plan 26-03, TOOL-13,
# TOOL-11's Phase 26 half, W19/W19.1/W19.2/W11/W21, A9).
# A SCRIPT, not a kind, in profile-vocab.cmake's shape: tools/check/steps/profile.sh invokes it once
# per run and merges its ONE value line into the step's pass line.
# Inputs (passed with -D):
#   ROOT        the tree under test.
#   CHECK_DIR   this directory (for lib.cmake).
#   STATE       `closed` | `open` | `unclosed` -- decided by the STEP, never by this script, because
#               the partition's closure is the kind's figure and this script must not re-derive it.
#                 open      the dependents pin says `rows 0`: the ledger is not dispatched, so no
#                           measurable set exists and nothing here can be asserted.
#                 unclosed  the ledger IS dispatched but its partition does not close: the partition
#                           refusal is the finding, and a prediction limb firing beside it would
#                           report a second consequence of one defect.
#                 closed    the measurable set is real: all three limbs run.
#   MEASURABLE  a FILE of FIELD IDS, one per line -- never the pin's `<path> <sha256>` lines and
#               never a path. The step derives it from the kind's own `field=<id> class=measurable`
#               lines, so ONE derivation feeds the required set. A caller that feeds the pin's path
#               column verbatim would make every required id `data/profiles/predictions/x.json`, no
#               file would match, and a correctly pinned tree would print `predictions=0/29` (a
#               green-looking zero) -- stated here because it is the easiest way to prove nothing.
# Failure tokens:
#   profile-predictions-stale: <path>                  ONE token, FOUR shapes (the
#     <path> (no pin line)                             source-ledger-freeze-stale precedent):
#     <path> (missing)                                 a pin line missing, a file missing, a digest
#     <path> (not a regular file)                      that disagrees, and a non-regular or empty
#     <path>                                           file at a pinned path (W21, 26-REVIEW.md L-3:
#                                                      `file(READ)` and `cmake -E sha256sum` both
#                                                      BLOCK on a FIFO, so the size is the probe).
#   profile-predictions-extra: <path>                  a pin line for a field the ledger does not
#                                                      call measurable, OR a file in
#                                                      data/profiles/predictions/ whose stem is not a
#                                                      measurable field id -- an orphan prediction no
#                                                      pin line asks for and nothing would ever read
#                                                      (26-REVIEW.md L-1).
#   profile-predictions-empty: <field>/<key>           a required key absent, null or blank.
#   profile-predictions-field: <field>/<path>          the file's `field` is not its own id.
#   profile-predictions-member: <field>/<entry>        a `generated_member` entry that does not parse
#                                                      as `<include> <member>`, or a `generated_member`
#                                                      that is not an ARRAY of such strings at all
#                                                      (`<field>/<not an array>`), which used to skip
#                                                      the grammar and the decorative refusal alike.
#   profile-predictions-decorative: <field>/<member>   a member naming the table BODY DIGEST or a
#                                                      profile-count macro. The body digest moves on
#                                                      EVERY accepted mutation (measured on
#                                                      `stic.bus.count` 13->12: `.bus_count` AND the
#                                                      digest row change), so a prediction naming it
#                                                      is satisfied by any field at all.
#   profile-predictions-dependents: <field>            `dependents` is neither of its TWO legal
#     <field>/none-predicted (a list holding the token) shapes: the exact STRING token
#                                                      `none-predicted` (W19.2's declaration that
#                                                      the field has no dependent id), or a NON-EMPTY
#                                                      ARRAY of committed ids. `[]` is refused (an
#                                                      empty array compared to an empty array is
#                                                      agreement) and so is an array CONTAINING the
#                                                      token: the token is a declaration, never a
#                                                      member, and a list holding it would silently
#                                                      drop the field's key (H-1, 26-REVIEW.md).
#   profile-predictions-open-stale: rows (printed <n>, expected 0)
#                                                      a measurement file present under `rows 0`.
#   profile-dependents-compared-zero: <n>              ARMED and nothing measured.
#   profile-predictions-measured: <name> (not a regular file)
#                                                      a candidate whose `file(SIZE)` is 0. `file(READ)`
#                                                      and `cmake -E sha256sum` BOTH block on a FIFO,
#                                                      so the size is the stat-before-open probe (W21)
#                                                      and the entry is refused by name instead.
# Non-failing lines (a difference is the point, never a refusal):
#   prediction-missing: <field>/<id>    measured, not predicted.
#   prediction-extra: <field>/<id>      predicted, not measured.
#   field=<id> variant=<id> member=<name> predicted=<token> observed=<token> differ=<0|1>
#                                       the GUARDRAILS 4.2 item-6 shape, one line per agreed key.
#   -- profile-dependents-prediction compared=<c> differed=<k>          the falsifier's own line.
#   -- profile-dependents-prediction open compared=0 differed=0 until=<until>
#                                       the DECLARED-empty line (I14: the state is printed, never
#                                       implied).
# Stats: exactly one value line, last of all and unprefixed so a `s/^predictions=.../` parse sees it:
#   predictions=<matched>/<n> compared=<c> differed=<k>      (STATE=closed)
#   predictions=open compared=not-asserted differed=not-asserted          (STATE=open)
#   predictions=not-asserted compared=not-asserted differed=not-asserted  (STATE=unclosed)
# `compared` is RE-DERIVED from data/profiles/measurements/ and counts distinct `<field>/<id>` KEYS,
# not result lines (26-REVIEW.md L-4), never the pin's `rows`. `differed` counts every key that did not agree, in BOTH directions, and is never a
# refusal: a falsifier that could only report agreement would be the check that cannot fail.
cmake_minimum_required(VERSION 3.25)

foreach(required ROOT CHECK_DIR)
  if(NOT DEFINED ${required} OR "${${required}}" STREQUAL "")
    message(FATAL_ERROR "profile-predictions.cmake is missing ${required}")
  endif()
endforeach()
include("${CHECK_DIR}/lib.cmake")

if(NOT DEFINED STATE OR "${STATE}" STREQUAL "")
  set(STATE "closed")
endif()

set(PIN_FILE "data/expected/profile-predictions.ids")
set(MEAS_FILE "data/expected/profile-measurements-open.ids")
set(PRED_DIR "data/profiles/predictions")
set(MEAS_DIR "data/profiles/measurements")

if(STATE STREQUAL "open")
  message("predictions=open compared=not-asserted differed=not-asserted")
  return()
endif()
if(STATE STREQUAL "unclosed")
  message("predictions=not-asserted compared=not-asserted differed=not-asserted")
  return()
endif()

# The required set: the ledger's own measurable ids, handed in by the step.
set(ids "")
if(DEFINED MEASURABLE AND NOT "${MEASURABLE}" STREQUAL "" AND EXISTS "${MEASURABLE}")
  file(READ "${MEASURABLE}" mraw)
  gate_lines(mlines "${mraw}")
  foreach(l IN LISTS mlines)
    string(STRIP "${l}" l)
    if(NOT l STREQUAL "")
      list(APPEND ids "${l}")
    endif()
  endforeach()
endif()
list(LENGTH ids nids)
if(nids EQUAL 0)
  # A closed ledger with no measurable row is a contradiction the partition limb already names; the
  # honest report here is `not-asserted`, never a division by zero or a green 0/0.
  message("predictions=not-asserted compared=not-asserted differed=not-asserted")
  return()
endif()

# ---- the pin limb -----------------------------------------------------------------------------
# The pin file is read into two parallel lists; a missing pin file leaves both empty, so every
# required id then reports `(no pin line)` -- an absent pin is never agreement.
set(pin_paths "")
set(pin_shas "")
if(EXISTS "${ROOT}/${PIN_FILE}")
  file(READ "${ROOT}/${PIN_FILE}" praw)
  gate_lines(plines "${praw}")
  foreach(l IN LISTS plines)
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
    list(GET f 1 ps)
    list(APPEND pin_paths "${pp}")
    list(APPEND pin_shas "${ps}")
  endforeach()
endif()

set(matched 0)
set(req_paths "")
foreach(id IN LISTS ids)
  set(rel "${PRED_DIR}/${id}.json")
  list(APPEND req_paths "${rel}")
  set(have "")
  set(pidx -1)
  set(i 0)
  foreach(pp IN LISTS pin_paths)
    if(pp STREQUAL rel)
      list(GET pin_shas ${i} have)
      set(pidx ${i})
    endif()
    math(EXPR i "${i} + 1")
  endforeach()
  if(pidx LESS 0)
    gate_fail(profile-predictions-stale "${rel} (no pin line)")
    continue()
  endif()
  if(NOT EXISTS "${ROOT}/${rel}")
    gate_fail(profile-predictions-stale "${rel} (missing)")
    continue()
  endif()
  # W21's stat-before-open probe, reused here (26-REVIEW.md L-3): the prediction paths come from the
  # ledger and are not globbed, and BOTH reads below block on a FIFO, so a non-regular (or empty)
  # file at a pinned path would HANG the gate instead of refusing. `file(SIZE)` returns 0 on a FIFO
  # without blocking (measured on cmake 4.4.3), and the same token refuses it by name.
  if(IS_DIRECTORY "${ROOT}/${rel}")
    gate_fail(profile-predictions-stale "${rel} (not a regular file)")
    continue()
  endif()
  file(SIZE "${ROOT}/${rel}" fsize)
  if(NOT fsize GREATER 0)
    gate_fail(profile-predictions-stale "${rel} (not a regular file)")
    continue()
  endif()
  execute_process(COMMAND "${CMAKE_COMMAND}" -E sha256sum "${ROOT}/${rel}"
                  OUTPUT_VARIABLE sh OUTPUT_STRIP_TRAILING_WHITESPACE RESULT_VARIABLE shtrc)
  string(REGEX REPLACE "[ \t].*" "" got "${sh}")
  if(NOT shtrc EQUAL 0 OR got STREQUAL "")
    gate_fail(profile-predictions-stale "${rel} (unreadable)")
    continue()
  endif()
  if(NOT got STREQUAL have)
    gate_fail(profile-predictions-stale "${rel}")
    continue()
  endif()
  math(EXPR matched "${matched} + 1")
endforeach()

# The reverse direction of the PIN: a pin line whose path the derivation did not ask for.
foreach(pp IN LISTS pin_paths)
  list(FIND req_paths "${pp}" found)
  if(found LESS 0)
    gate_fail(profile-predictions-extra "${pp}")
  endif()
endforeach()

# The reverse direction of the DIRECTORY (26-REVIEW.md L-1): a file in the prediction directory whose
# stem is not a measurable field id is an ORPHAN -- no pin line asks for it, the content limb never
# reads it, and it would sit in the tree looking like a frozen prediction. The pin comparison above
# covers pin lines, never files.
file(GLOB pred_cands "${ROOT}/${PRED_DIR}/*")
foreach(pc IN LISTS pred_cands)
  # NAME_WE would strip at the LAST dot, and a field id contains dots (`stic.bus.count`), so the
  # stem is the file name with its own `.json` suffix removed and nothing else.
  get_filename_component(pcname "${pc}" NAME)
  string(REGEX REPLACE "[.]json$" "" pcstem "${pcname}")
  list(FIND ids "${pcstem}" pcfound)
  if(pcfound LESS 0)
    gate_fail(profile-predictions-extra "${PRED_DIR}/${pcname}")
  endif()
endforeach()

# ---- the content limb -------------------------------------------------------------------------
# Per required file: the six keys, the field's own id, the member grammar, the decorative refusal and
# the `dependents` token. The dependents are also COLLECTED here, so the falsifier's key set comes
# from the same read that validated it.
set(KEYS field variant_value generated_member observable observable_expected dependents)
set(pkeys "")
set(pinfo "")
foreach(id IN LISTS ids)
  set(rel "${PRED_DIR}/${id}.json")
  if(NOT EXISTS "${ROOT}/${rel}")
    continue()
  endif()
  # The SAME stat-before-open probe as the pin limb: `file(READ)` blocks on a FIFO, and this loop is
  # the second place a pinned path is opened (26-REVIEW.md L-3, measured: without it a FIFO at
  # `data/profiles/predictions/<field>.json` hung the step for 90 s instead of refusing).
  if(IS_DIRECTORY "${ROOT}/${rel}")
    gate_fail(profile-predictions-stale "${rel} (not a regular file)")
    continue()
  endif()
  file(SIZE "${ROOT}/${rel}" csize0)
  if(NOT csize0 GREATER 0)
    gate_fail(profile-predictions-stale "${rel} (not a regular file)")
    continue()
  endif()
  file(READ "${ROOT}/${rel}" js)
  foreach(k IN LISTS KEYS)
    string(JSON kt ERROR_VARIABLE kerr TYPE "${js}" "${k}")
    if(kerr)
      gate_fail(profile-predictions-empty "${id}/${k}")
      continue()
    endif()
    if(kt STREQUAL "NULL")
      gate_fail(profile-predictions-empty "${id}/${k}")
      continue()
    endif()
    if(kt STREQUAL "ARRAY" OR kt STREQUAL "OBJECT")
      string(JSON klen ERROR_VARIABLE klerr LENGTH "${js}" "${k}")
      if(klerr OR klen EQUAL 0)
        gate_fail(profile-predictions-empty "${id}/${k}")
      endif()
    else()
      string(JSON kv ERROR_VARIABLE kverr GET "${js}" "${k}")
      string(STRIP "${kv}" kv)
      if(kverr OR kv STREQUAL "")
        gate_fail(profile-predictions-empty "${id}/${k}")
      endif()
    endif()
  endforeach()

  set(fv "")
  string(JSON fv ERROR_VARIABLE ferr GET "${js}" field)
  if(ferr OR NOT fv STREQUAL id)
    gate_fail(profile-predictions-field "${fv}/${rel}")
  endif()

  set(exp "")
  string(JSON exp ERROR_VARIABLE eerr GET "${js}" observable_expected)
  string(STRIP "${exp}" exp)

  # The members: `<include> <member>` pairs, and the member may be neither the body digest nor a
  # profile-count macro. The FIRST member is what a per-row print names.
  set(mem0 "")
  string(JSON gmt ERROR_VARIABLE gterr TYPE "${js}" generated_member)
  # An ARRAY of `<include> <member>` strings is the ONLY legal shape (26-REVIEW.md M-1). A
  # string-typed `generated_member` passed the non-empty key check above, skipped the member grammar
  # AND the decorative refusal, and left `mem0` empty -- so a prediction could name the table body
  # digest (satisfied by any field at all) and the log said nothing. Measured before this refusal:
  # `"generated_member": "ivs_stic_params.inc ivs_stic_params_body_digest"` with a recomputed pin
  # printed `predicted=29` at rc 0.
  if(gterr OR NOT gmt STREQUAL "ARRAY")
    gate_fail(profile-predictions-member "${id}/<not an array>")
  else()
    string(JSON gmn ERROR_VARIABLE gnerr LENGTH "${js}" generated_member)
    set(gi 0)
    while(gi LESS gmn)
      string(JSON gme ERROR_VARIABLE gmeerr GET "${js}" generated_member ${gi})
      if(gmeerr)
        gate_fail(profile-predictions-member "${id}/?")
      else()
        string(STRIP "${gme}" gme)
        if(NOT gme MATCHES "^[^ \t]+[ \t]+[^ \t]+$")
          gate_fail(profile-predictions-member "${id}/${gme}")
        else()
          string(REGEX REPLACE "^[^ \t]+[ \t]+" "" gmm "${gme}")
          if(gmm MATCHES "ivs_.*_body_digest" OR gmm MATCHES "IVS_.*_PROFILE_COUNT")
            gate_fail(profile-predictions-decorative "${id}/${gmm}")
          endif()
          if(mem0 STREQUAL "")
            set(mem0 "${gmm}")
          endif()
        endif()
      endif()
      math(EXPR gi "${gi} + 1")
    endwhile()
  endif()

  # `dependents`: TWO legal shapes and nothing else. The exact STRING token `none-predicted` is the
  # pre-registered declaration that the field has no dependent id (W19.2), and it becomes the sentinel
  # key `<field>/-` -- `-` is the id data/expected/profile-measurements-open.ids tells Phase 27 to
  # write for "no dependent". A NON-EMPTY ARRAY of committed ids is the other shape. `[]` is refused
  # (an empty array compared to an empty array is agreement) and so is an array CONTAINING the token:
  # the token is a declaration of its own, never a member of a list, because a list holding it used to
  # be dropped silently and the field then had NO key -- so a CORRECT measurement printed
  # `prediction-missing` (measured, H-1 in 26-REVIEW.md).
  set(deps "")
  string(JSON dpt ERROR_VARIABLE dterr TYPE "${js}" dependents)
  if(NOT dterr AND dpt STREQUAL "ARRAY")
    string(JSON dpn ERROR_VARIABLE dpnerr LENGTH "${js}" dependents)
    if(dpnerr OR dpn EQUAL 0)
      gate_fail(profile-predictions-dependents "${id}")
    endif()
    set(di 0)
    while(di LESS dpn)
      string(JSON dpe ERROR_VARIABLE dpeerr GET "${js}" dependents ${di})
      string(STRIP "${dpe}" dpe)
      if(dpeerr OR dpe STREQUAL "")
        gate_fail(profile-predictions-dependents "${id}")
      elseif(dpe STREQUAL "none-predicted")
        gate_fail(profile-predictions-dependents "${id}/none-predicted (a list holding the token)")
      else()
        list(APPEND deps "${dpe}")
      endif()
      math(EXPR di "${di} + 1")
    endwhile()
  elseif(NOT dterr AND dpt STREQUAL "STRING")
    string(JSON dpe ERROR_VARIABLE dpeerr GET "${js}" dependents)
    string(STRIP "${dpe}" dpe)
    if(dpeerr OR NOT dpe STREQUAL "none-predicted")
      gate_fail(profile-predictions-dependents "${id}")
    else()
      list(APPEND deps "-")
    endif()
  else()
    gate_fail(profile-predictions-dependents "${id}")
  endif()

  # The prediction side, kept as two ALIGNED LISTS (`pkeys` and `pinfo`) rather than GLOBAL
  # properties: `get_property` on an absent property leaves the out-variable UNSET, so a lookup loop
  # would read the PREVIOUS iteration's value and a missing key would print a wrong per-row line
  # instead of `prediction-missing` (measured: `list GET given empty list`).
  foreach(d IN LISTS deps)
    set(mk "${id}/${d}")
    list(FIND pkeys "${mk}" seen)
    if(seen LESS 0)
      list(APPEND pkeys "${mk}")
      list(APPEND pinfo "${id}|${d}|${mem0}|${exp}")
    endif()
  endforeach()
endforeach()

# ---- the falsifier: profile-dependents-prediction ----------------------------------------------
# The declared state, read from its own pin. `rows 0` declares the directory empty; anything else --
# including the pin's ABSENCE -- ARMS the comparison, so deleting the pin cannot silence the check.
set(meas_rows "")
set(meas_until "")
if(EXISTS "${ROOT}/${MEAS_FILE}")
  file(READ "${ROOT}/${MEAS_FILE}" meraw)
  gate_lines(melines "${meraw}")
  foreach(l IN LISTS melines)
    string(STRIP "${l}" l)
    if(l STREQUAL "" OR l MATCHES "^#")
      continue()
    endif()
    string(REGEX REPLACE "[ \t]+" ";" f "${l}")
    list(LENGTH f nf)
    if(nf LESS 2)
      continue()
    endif()
    list(GET f 0 tk)
    list(GET f 1 vl)
    if(tk STREQUAL "rows")
      set(meas_rows "${vl}")
    elseif(tk STREQUAL "until")
      set(meas_until "${vl}")
    endif()
  endforeach()
endif()

set(ncmp 0)
set(ndif 0)
file(GLOB cands "${ROOT}/${MEAS_DIR}/*")

if(meas_rows STREQUAL "0")
  # The declared-empty state: print it, and refuse a directory that is not empty.
  list(LENGTH cands nfound)
  if(nfound GREATER 0)
    gate_fail(profile-predictions-open-stale "rows (printed ${nfound}, expected 0)")
  endif()
  message(STATUS "profile-dependents-prediction open compared=0 differed=0 until=${meas_until}")
  message("predictions=${matched}/${nids} compared=0 differed=0")
else()
  set(mkeys "")
  set(mobs "")
  foreach(c IN LISTS cands)
    get_filename_component(cname "${c}" NAME)
    if(IS_DIRECTORY "${c}")
      gate_fail(profile-predictions-measured "${cname} (not a regular file)")
      continue()
    endif()
    file(SIZE "${c}" csize)
    if(NOT csize GREATER 0)
      gate_fail(profile-predictions-measured "${cname} (not a regular file)")
      continue()
    endif()
    file(READ "${c}" mjs)
    set(mfield "")
    string(JSON mfield ERROR_VARIABLE mferr GET "${mjs}" field)
    if(mferr OR mfield STREQUAL "")
      gate_fail(profile-predictions-measured "${cname} (no field)")
      continue()
    endif()
    string(JSON mrows ERROR_VARIABLE mrerr LENGTH "${mjs}" rows)
    if(mrerr)
      gate_fail(profile-predictions-measured "${cname} (no rows)")
      continue()
    endif()
    set(ri 0)
    while(ri LESS mrows)
      string(JSON rid ERROR_VARIABLE rerr GET "${mjs}" rows ${ri} id)
      string(JSON robs ERROR_VARIABLE rberr GET "${mjs}" rows ${ri} observed)
      if(rerr OR rberr)
        gate_fail(profile-predictions-measured "${cname} (row ${ri} shape)")
        math(EXPR ri "${ri} + 1")
        continue()
      endif()
      set(mk "${mfield}/${rid}")
      list(FIND mkeys "${mk}" mseen)
      if(mseen LESS 0)
        # `compared` counts KEYS, not result rows (26-REVIEW.md L-4): two measurement files (or two
        # rows) reporting the same `<field>/<id>` used to print `compared=2` for ONE comparison, and
        # `compared` is one of Phase 27's exit tokens. The increment belongs inside the deduplicating
        # branch, beside the two list appends it counts.
        list(APPEND mkeys "${mk}")
        list(APPEND mobs "${robs}")
        math(EXPR ncmp "${ncmp} + 1")
      endif()
      math(EXPR ri "${ri} + 1")
    endwhile()
  endforeach()

  if(ncmp EQUAL 0)
    gate_fail(profile-dependents-compared-zero "0")
  endif()

  # Measured keys, in the order the directory listed them: a key the prediction did not name is
  # `prediction-missing`, and one on both sides prints the GUARDRAILS 4.2 item-6 shape.
  list(LENGTH mkeys nmk)
  set(mi 0)
  while(mi LESS nmk)
    list(GET mkeys ${mi} k)
    list(GET mobs ${mi} mv)
    list(FIND pkeys "${k}" pi)
    if(pi LESS 0)
      message(STATUS "prediction-missing: ${k}")
      math(EXPR ndif "${ndif} + 1")
    else()
      list(GET pinfo ${pi} info)
      string(REPLACE "|" ";" parts "${info}")
      list(GET parts 0 pfield)
      list(GET parts 1 pvar)
      list(GET parts 2 pmem)
      list(GET parts 3 pv)
      set(differ 0)
      if(NOT pv STREQUAL mv)
        set(differ 1)
        math(EXPR ndif "${ndif} + 1")
      endif()
      message(STATUS "field=${pfield} variant=${pvar} member=${pmem} predicted=${pv} observed=${mv} differ=${differ}")
    endif()
    math(EXPR mi "${mi} + 1")
  endwhile()
  # The other direction: a predicted key the measurement did not report.
  list(LENGTH pkeys npk)
  set(pi 0)
  while(pi LESS npk)
    list(GET pkeys ${pi} k)
    list(FIND mkeys "${k}" mfound)
    if(mfound LESS 0)
      message(STATUS "prediction-extra: ${k}")
      math(EXPR ndif "${ndif} + 1")
    endif()
    math(EXPR pi "${pi} + 1")
  endwhile()
  message(STATUS "profile-dependents-prediction compared=${ncmp} differed=${ndif}")
  message("predictions=${matched}/${nids} compared=${ncmp} differed=${ndif}")
endif()

get_property(pp_failures GLOBAL PROPERTY GATE_FAILURES)
list(LENGTH pp_failures pp_nf)
if(pp_nf GREATER 0)
  message(FATAL_ERROR "profile-predictions: ${pp_nf} failure(s)")
endif()
