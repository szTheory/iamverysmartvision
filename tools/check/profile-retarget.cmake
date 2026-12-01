# SPDX-License-Identifier: MIT
# The retarget lookup and the deferred list, GENERATED from the ledger and pinned (plan 29-01, EV-10,
# W18, W18.2, W11, W11.3, W19, W21, W23, I13, C7).
# A SCRIPT, not a kind, in profile-predictions.cmake's shape: tools/check/steps/profile.sh invokes it
# once per gate run and splices its TWO exit figures into the step's one pass line. It reads three
# committed substrates and never re-derives one of them:
#   data/profile-dependents.json            the 48-row ledger (A8 froze it; TOOL-13 classifies it).
#   data/profiles/predictions/*.json        each measurable field's `dependents` key, whose grammar and
#                                           bytes data/expected/profile-predictions.ids already pins.
#   the kind's own class words              handed in as -DCLASSES, a FILE of `<id> <class>` lines the
#                                           STEP derives from kinds/profile-dependents.cmake's per-row
#                                           `-- field=<id> class=<word>` output. A second derivation of
#                                           the class word here would be a second source of truth for
#                                           the same classification (T-26-01), so it is an INPUT.
# Inputs (passed with -D):
#   ROOT        the tree under test.
#   CHECK_DIR   this directory (for lib.cmake).
#   STATE       `closed` | anything else. Decided by the STEP from the partition's closure, exactly as
#               the prediction limb's is: an OPEN ledger has no class counter and no measurable set, so
#               nothing here can be asserted and the declared state is PRINTED, never implied (W23).
#               The toy trees under tools/check/controls/ pin `rows 0`, so they need no new fixture file
#               for this limb -- they print the `not-asserted` shape and move nothing.
#   CLASSES     a FILE of `<id> <class>` lines (see above). Absent or empty under STATE=closed is a
#               contradiction the partition limb already names, and every ledger field then reports
#               `profile-retarget-stale: <field> (no class row)` rather than a silent skip.
#   OUT         OPTIONAL. A directory this script WRITES the four files into. This is the ONE
#               generation path: it is used to create the committed files once and by the in-step
#               selftest's fixtures, and NEVER by the gate (the gate's mode is compare). Writing and
#               comparing in one invocation would let a wrong regeneration bless itself.
# Failure tokens -- SEVEN names, and every shape is stated here because a token whose shapes are not
# written down is a token a reader has to reconstruct:
#   profile-retarget-stale: <detail>        the lookup disagrees with the ledger it is derived from.
#     <field> (no lookup row)               a ledger field with no committed lookup row.
#     <field> (no ledger row)               a committed lookup row naming a field the ledger does not
#                                           hold, OR a class row naming such a field.
#     <field> (no class row)                a ledger field the kind's own class derivation did not name.
#     <field>/<n> (blank)                   a committed row with fewer than four cells: `none-measured`
#                                           is a TOKEN and a blank is a refusal, never an absence (W23).
#     <field>/<n> (printed <p>, expected <e>)  one cell disagrees. `printed` is the REGENERATION (what
#                                           this run derived); `expected` is the committed file.
#     <path> (not a regular file)           a pinned path that is a directory or is empty. Stat before
#                                           open (W21): `file(READ)` and `cmake -E sha256sum` BOTH block
#                                           on a FIFO, so the size is the probe.
#     data/expected/profile-retarget.ids (regenerated <sha>, committed <sha>)
#                                           the WHOLE-FILE digest disagrees, compared LAST, so a stray
#                                           comment, a reordering or a duplicate field cannot pass the
#                                           per-cell pass. This is the limb that makes hand-editing a
#                                           red gate rather than an update.
#     <ledger path> (no dependents array) / (row <i> shape)   the ledger itself is not the pinned shape.
#   profile-deferred-stale: <detail>        the deferred list disagrees with the ledger.
#     <field> (no deferred row)             a non-measurable ledger field with no committed deferred
#                                           row. This shape ALSO covers the non-measurable row whose
#                                           class is `deferred`: that word names no missing mechanism
#                                           and no reversal condition these vocabularies can spell, so
#                                           the row is refused by name rather than dropped silently.
#     <field> (measurable in the ledger)    a deferred row naming a field the ledger classes measurable.
#     <field>/<n> (blank) / <field>/<n> (printed <p>, expected <e>)   as above.
#     <field>/<word> (not a deferral word)  a row's `reason` that neither data/expected/profile-
#                                           deferral.ids nor the sentinel `none` holds.
#     <field>/<word> (not an applicability word)   the `generator-unread` mechanism is a word of
#                                           data/expected/profile-applicability.ids, read from that
#                                           file and never hard-coded here.
#     <field>/<key> (no reversal meaning)   a (class, discharge) pair this script has no condition for.
#   profile-deferred-reversal: <field>/<key>  a deferred row whose reversal key data/expected/
#                                           profile-reversals.ids does not hold. Deleting a condition
#                                           from that vocabulary is therefore a finding, not a smaller
#                                           file that agrees with itself.
#   profile-deferred-count-stale: deferred-named (ledger <a>, classes <b>)
#                                           the deferred file's own row count against the class pin's
#                                           arithmetic (`policy-refused + inert-gated +
#                                           inert-adjudicated`, read from data/expected/
#                                           profile-classes-count.ids). TWO substrates, so the figure
#                                           cannot be a count that agrees with itself (T-29-02).
#   profile-retarget-count-stale: <token> (printed <p>, expected <e>)   a count pin line disagrees.
#   profile-retarget-count-missing: <token>  the count pin exists and names no such line. An absent
#                                           token is a refusal, never agreement.
#   profile-retarget-inventory-missing: <path>   a pinned substrate is absent. Deleting a pin file
#                                           cannot silence a limb.
#   profile-retarget-classes-missing: <detail>   STATE=closed with no usable CLASSES file.
# `lookup-rows`, `deferred-named` and `reversal-words` are read from the COMMITTED files -- the files a
# retarget consults -- never from the in-memory regeneration, so the figure a reader checks is the
# figure the tree holds (W11: a printed count names the file it counts).
# Stats: one measurement line, then exactly one value line, last of all and unprefixed so a
# `s/^lookup-rows=.../` parse sees it:
#   -- profile-retarget rows=<n> named=<n> none-measured=<n> dependents=<n> reversal-words=<n>
#   lookup-rows=<n> deferred-named=<n> reversal-words=<n>                      (STATE=closed)
#   lookup-rows=not-asserted deferred-named=not-asserted                       (any other state)
# The measurement line spells the ledger's 19 as `named=`, never `deferred=`: the class pin's
# `deferred=0` and this limb's `deferred-named=19` print ADJACENT on the step's one pass line, and
# reusing one token for two different quantities would undercut the reason they are adjacent at all.
cmake_minimum_required(VERSION 3.25)

foreach(required ROOT CHECK_DIR)
  if(NOT DEFINED ${required} OR "${${required}}" STREQUAL "")
    message(FATAL_ERROR "profile-retarget.cmake is missing ${required}")
  endif()
endforeach()
include("${CHECK_DIR}/lib.cmake")

if(NOT DEFINED STATE OR "${STATE}" STREQUAL "")
  set(STATE "closed")
endif()

set(LEDGER "data/profile-dependents.json")
set(LOOKUP "data/expected/profile-retarget.ids")
set(DEFERRED "data/expected/profile-deferred.ids")
set(REVERSALS "data/expected/profile-reversals.ids")
set(COUNTS "data/expected/profile-retarget-count.ids")
set(CLASS_PIN "data/expected/profile-classes-count.ids")
set(DEFER_VOCAB "data/expected/profile-deferral.ids")
set(APPLY_VOCAB "data/expected/profile-applicability.ids")
set(PRED_DIR "data/profiles/predictions")

if(NOT STATE STREQUAL "closed")
  message("lookup-rows=not-asserted deferred-named=not-asserted")
  return()
endif()

# stat before open (W21). Returns `regular`, `missing` or `notregular`; every caller turns the last two
# into a refusal BY NAME, so a FIFO at a pinned path is a named finding in under a second.
function(ret_state rel out)
  if(NOT EXISTS "${ROOT}/${rel}")
    set(${out} "missing" PARENT_SCOPE)
    return()
  endif()
  if(IS_DIRECTORY "${ROOT}/${rel}")
    set(${out} "notregular" PARENT_SCOPE)
    return()
  endif()
  file(SIZE "${ROOT}/${rel}" rsz)
  if(NOT rsz GREATER 0)
    set(${out} "notregular" PARENT_SCOPE)
    return()
  endif()
  set(${out} "regular" PARENT_SCOPE)
endfunction()

# A pinned substrate that MUST be readable: absent is `-inventory-missing`, a non-regular file is
# `-stale ... (not a regular file)`. Sets ret_ok so a caller can skip the read without a second refusal.
function(ret_need rel)
  ret_state("${rel}" rns)
  if(rns STREQUAL "missing")
    gate_fail(profile-retarget-inventory-missing "${rel}")
    set(ret_ok 0 PARENT_SCOPE)
  elseif(rns STREQUAL "notregular")
    gate_fail(profile-retarget-stale "${rel} (not a regular file)")
    set(ret_ok 0 PARENT_SCOPE)
  else()
    set(ret_ok 1 PARENT_SCOPE)
  endif()
endfunction()

# One vocabulary word list, read from its own file (never a second hard-coded list).
function(ret_words rel out)
  set(words "")
  if(EXISTS "${ROOT}/${rel}")
    file(READ "${ROOT}/${rel}" wtxt)
    gate_lines(wlines "${wtxt}")
    foreach(wl IN LISTS wlines)
      gate_unprotect(wl "${wl}")
      string(STRIP "${wl}" wl)
      if(wl STREQUAL "" OR wl MATCHES "^#")
        continue()
      endif()
      string(REGEX REPLACE "[ \t]+" ";" wf "${wl}")
      list(GET wf 0 w0)
      list(APPEND words "${w0}")
    endforeach()
  endif()
  set(${out} "${words}" PARENT_SCOPE)
endfunction()

# The data rows of a committed `.ids` file, as a LIST of raw lines (order preserved). A `#` line and a
# blank line are skipped, exactly as every other reader of a `.ids` file in this tree does.
function(ret_rows rel out)
  set(rows "")
  if(EXISTS "${ROOT}/${rel}")
    file(READ "${ROOT}/${rel}" rtxt)
    gate_lines(rlines "${rtxt}")
    foreach(rl IN LISTS rlines)
      gate_unprotect(rl "${rl}")
      string(STRIP "${rl}" rl)
      if(rl STREQUAL "" OR rl MATCHES "^#")
        continue()
      endif()
      list(APPEND rows "${rl}")
    endforeach()
  endif()
  set(${out} "${rows}" PARENT_SCOPE)
endfunction()

# The text a generated file holds: a header and one line per row. `|` is the in-memory cell separator
# so a row can be carried in a CMake list without `;` protection games; the file itself is
# space-separated, which is the grammar its own header states.
function(ret_text out header rows)
  set(txt "${header}")
  foreach(r IN LISTS rows)
    string(REPLACE "|" " " l "${r}")
    string(APPEND txt "${l}\n")
  endforeach()
  set(${out} "${txt}" PARENT_SCOPE)
endfunction()

# ------------------------------------------------------------------------------------------------
# The three headers. They are part of the GENERATED text on purpose: the whole-file digest comparison
# then covers them, so a hand-edited comment is the same finding as a hand-edited row.
# ------------------------------------------------------------------------------------------------
set(HDR_LOOKUP "\
# The retarget lookup (plan 29-01, EV-10, W18, W11, W23, I13, C7). GENERATED, never hand-written.
# tools/check/profile-retarget.cmake derives every row below from data/profile-dependents.json joined
# to the committed prediction files under data/profiles/predictions/, and the gate REGENERATES this
# file on every run and compares it cell by cell in BOTH directions AND by whole-file sha256
# (profile-retarget-stale). Editing a row here by hand is therefore a red gate, not an update:
# regenerate with the -DOUT path and move the file in.
# Columns: <field> <applies> <discharge> <dependents...>
#   field       the ledger's field id, in LEDGER ORDER (the order data/profile-dependents.json holds),
#               so a diff of this file against a regenerated one reads as a ledger diff.
#   applies     the ledger's own applicability word (data/expected/profile-applicability.ids).
#   discharge   the ledger's own discharge word (data/expected/profile-discharge.ids).
#   dependents  the ids the field's committed prediction declares, space separated; the single token
#               `-` when the prediction declares the STRING token `none-predicted` (its own declaration
#               that the field has no dependent id); the single token `none-measured` when this tree
#               has no committed prediction for the field at all. A BLANK fourth column is refused by
#               name -- profile-retarget-stale: <field>/4 (blank) -- because `none-measured` is a TOKEN
#               and never an absence (W23): a row that measured nothing says so.
# `lookup-rows=` on the profile step's pass line is THIS file's data-row count, read from this file and
# not from the regeneration (W11). It is the figure that retires W1's hand-written per-field retarget
# search (C7): a retarget reads a row from here instead of searching the tree.
# Recompute the figures with the commands in data/expected/profile-retarget-count.ids's header.
")

set(HDR_DEFERRED "\
# The deferred list (plan 29-01, EV-10, W23, A11). GENERATED, never hand-written, and refused -stale in
# both directions by tools/check/profile-retarget.cmake exactly as the lookup beside it is.
# One row per field this tree cannot measure -- the 13 policy-refused rows and the 6 inert rows
# (5 inert-gated + 1 inert-adjudicated) the class pin counts, and no others.
# Columns: <field> <class> <missing-mechanism> <reversal-key>
#   field              the ledger's field id, in LEDGER ORDER.
#   class              the word kinds/profile-dependents.cmake DERIVED for the row, handed in to the
#                      generator as an input: this column is never a second derivation (T-26-01).
#   missing-mechanism  the ledger's own `reason` when it is not the sentinel `none` (so
#                      `policy-refused`, a word of data/expected/profile-deferral.ids), and
#                      `generator-unread` -- a word of data/expected/profile-applicability.ids --
#                      when it is. An unknown word in either vocabulary is refused by name, so this
#                      column can never hold a word nothing defines.
#   reversal-key       the condition under which the field stops being deferred, derived from
#                      (class, discharge) and RESOLVED in data/expected/profile-reversals.ids. A key
#                      that vocabulary does not hold is refused by name (profile-deferred-reversal),
#                      so deleting a condition cannot leave a row pointing at nothing.
# `deferred-named=` on the profile step's pass line is THIS file's data-row count, and it prints
# immediately after the class pin's unchanged `deferred=0`. The two figures answer different questions
# -- `deferred=0` is the class vocabulary's own count of rows classified `deferred`, `deferred-named=19`
# is the number of fields this tree cannot measure -- and they are adjacent precisely so neither can be
# read for the other.
")

set(HDR_REVERSALS "\
# The reversal conditions (plan 29-01, EV-10, W11.3, W18.2). One row per (class, discharge) pair the
# deferred list's 19 rows hold: <key> <meaning>. GENERATED, never hand-written, and its own row count
# is pinned in data/expected/profile-retarget-count.ids, so deleting a condition is a finding.
# Why it exists: a deferral that states no condition under which it ends is a permanent silence dressed
# as a decision. Each key is the (class, discharge) pair the ledger row already carries, spelled once,
# and each meaning says what would have to be measured for the row to stop being deferred.
# The three meanings are pinned HERE and nowhere else; tools/check/profile-retarget.cmake reads the key
# set from this file's first column, so a fourth pair with no condition is refused by name.
")

set(HDR_COUNTS "\
# The retarget lookup's and the deferred list's own counts, pinned (plan 29-01, EV-10, W11, I13, T-29-02).
# Columns: <token> <n>, one line per token the profile step prints.
# Why it exists: `lookup-rows=` and `deferred-named=` are spliced into the step's ONE pass line, and a
# printed figure nothing compares is F-05's defect wearing a different token. Each is compared to its
# line here by tools/check/profile-retarget.cmake, which refuses a token this file omits
# (profile-retarget-count-missing: <token>) and a figure that disagrees
# (profile-retarget-count-stale: <token> (printed <p>, expected <e>)).
# `deferred-named` has a SECOND substrate: the class pin's own arithmetic
# (policy-refused + inert-gated + inert-adjudicated in data/expected/profile-classes-count.ids), so the
# two must agree or the run prints
# profile-deferred-count-stale: deferred-named (ledger <a>, classes <b>).
# RECOMPUTE these figures from the files, never increment them by hand:
#   awk '!/^#/ && NF' data/expected/profile-retarget.ids | wc -l
#   awk '!/^#/ && NF' data/expected/profile-deferred.ids | wc -l
#   awk '!/^#/ && NF' data/expected/profile-reversals.ids | wc -l
")

# ------------------------------------------------------------------------------------------------
# The vocabularies, each read from its own file.
# ------------------------------------------------------------------------------------------------
ret_words("${DEFER_VOCAB}" defer_words)
ret_words("${APPLY_VOCAB}" apply_words)

# The class words the STEP derived, as two aligned lists.
set(cls_ids "")
set(cls_words "")
set(classes_ok 0)
if(DEFINED CLASSES AND NOT "${CLASSES}" STREQUAL "" AND EXISTS "${CLASSES}")
  file(SIZE "${CLASSES}" csize)
  if(csize GREATER 0)
    file(READ "${CLASSES}" ctext)
    gate_lines(clines "${ctext}")
    foreach(cl IN LISTS clines)
      gate_unprotect(cl "${cl}")
      string(STRIP "${cl}" cl)
      if(cl STREQUAL "" OR cl MATCHES "^#")
        continue()
      endif()
      string(REGEX REPLACE "[ \t]+" ";" cf "${cl}")
      list(LENGTH cf ncf)
      if(ncf LESS 2)
        continue()
      endif()
      list(GET cf 0 cid)
      list(GET cf 1 cword)
      list(APPEND cls_ids "${cid}")
      list(APPEND cls_words "${cword}")
    endforeach()
  endif()
endif()
list(LENGTH cls_ids ncls)
if(ncls GREATER 0)
  set(classes_ok 1)
else()
  gate_fail(profile-retarget-classes-missing "no class rows (the kind's own -- field=<id> class=<word> derivation is empty)")
endif()

# A class row naming a field the ledger does not hold is the reverse direction of the class join: the
# derivation and the ledger cannot disagree about which rows exist.
set(led_fields "")

# ------------------------------------------------------------------------------------------------
# The lookup rows and the deferred rows, both in LEDGER ORDER.
# ------------------------------------------------------------------------------------------------
set(lk_rows "")
set(df_rows "")
set(df_keys "")
set(n_none_measured 0)
set(n_dependents 0)
set(n_nonmeasurable 0)
set(unselected "")

ret_need("${LEDGER}")
if(ret_ok)
  file(READ "${ROOT}/${LEDGER}" led_doc)
  string(JSON nrows ERROR_VARIABLE lederr LENGTH "${led_doc}" dependents)
  if(lederr)
    gate_fail(profile-retarget-stale "${LEDGER} (no dependents array)")
    set(nrows 0)
  endif()
  if(nrows GREATER 0)
    math(EXPR led_last "${nrows} - 1")
    foreach(i RANGE 0 ${led_last})
      string(JSON fld ERROR_VARIABLE e1 GET "${led_doc}" dependents ${i} field)
      string(JSON app ERROR_VARIABLE e2 GET "${led_doc}" dependents ${i} applies)
      string(JSON dis ERROR_VARIABLE e3 GET "${led_doc}" dependents ${i} discharge)
      string(JSON rsn ERROR_VARIABLE e4 GET "${led_doc}" dependents ${i} reason)
      if(e1 OR e2 OR e3 OR e4)
        gate_fail(profile-retarget-stale "${LEDGER} (row ${i} shape)")
        continue()
      endif()
      list(APPEND led_fields "${fld}")

      set(cw "")
      set(ci 0)
      foreach(cid IN LISTS cls_ids)
        if(cid STREQUAL fld)
          list(GET cls_words ${ci} cw)
        endif()
        math(EXPR ci "${ci} + 1")
      endforeach()
      if(cw STREQUAL "")
        gate_fail(profile-retarget-stale "${fld} (no class row)")
        continue()
      endif()

      # The dependents column. Read ONLY the `dependents` key of a committed prediction: its grammar
      # and its bytes are already pinned by data/expected/profile-predictions.ids, so a second grammar
      # here would be a second source of truth. A measurable field with no regular, non-empty
      # prediction file reads `none-measured`; the prediction limb owns that refusal by its own name
      # (`profile-predictions-stale`), and this column never invents a dependent id.
      set(deps "")
      if(cw STREQUAL "measurable")
        set(prel "${PRED_DIR}/${fld}.json")
        ret_state("${prel}" pst)
        if(pst STREQUAL "regular")
          file(READ "${ROOT}/${prel}" pdoc)
          string(JSON ptype ERROR_VARIABLE pterr TYPE "${pdoc}" dependents)
          if(NOT pterr AND ptype STREQUAL "STRING")
            string(JSON pval ERROR_VARIABLE pverr GET "${pdoc}" dependents)
            string(STRIP "${pval}" pval)
            if(NOT pverr AND pval STREQUAL "none-predicted")
              list(APPEND deps "-")
            endif()
          elseif(NOT pterr AND ptype STREQUAL "ARRAY")
            string(JSON pn ERROR_VARIABLE pnerr LENGTH "${pdoc}" dependents)
            if(NOT pnerr AND pn GREATER 0)
              math(EXPR p_last "${pn} - 1")
              foreach(pi RANGE 0 ${p_last})
                string(JSON pv ERROR_VARIABLE pverr2 GET "${pdoc}" dependents ${pi})
                string(STRIP "${pv}" pv)
                if(NOT pverr2 AND NOT pv STREQUAL "")
                  list(APPEND deps "${pv}")
                endif()
              endforeach()
            endif()
          endif()
        endif()
      endif()
      if(deps STREQUAL "")
        list(APPEND deps "none-measured")
      endif()
      string(REPLACE ";" " " depstr "${deps}")
      list(APPEND lk_rows "${fld}|${app}|${dis}|${depstr}")
      if(depstr STREQUAL "none-measured")
        math(EXPR n_none_measured "${n_none_measured} + 1")
      else()
        foreach(d IN LISTS deps)
          if(NOT d STREQUAL "-")
            math(EXPR n_dependents "${n_dependents} + 1")
          endif()
        endforeach()
      endif()

      # The deferred list: the rows the class pin counts as policy-refused or inert, and no others.
      if(cw STREQUAL "measurable")
        continue()
      endif()
      math(EXPR n_nonmeasurable "${n_nonmeasurable} + 1")
      if(NOT (cw STREQUAL "policy-refused" OR cw STREQUAL "inert-gated" OR cw STREQUAL "inert-adjudicated"))
        list(APPEND unselected "${fld}|${cw}")
        continue()
      endif()
      set(mech "")
      if(NOT rsn STREQUAL "none")
        set(mech "${rsn}")
        list(FIND defer_words "${mech}" mfi)
        if(mfi LESS 0)
          gate_fail(profile-deferred-stale "${fld}/${mech} (not a deferral word)")
          set(mech "")
        endif()
      else()
        set(mech "generator-unread")
        list(FIND apply_words "${mech}" mai)
        if(mai LESS 0)
          gate_fail(profile-deferred-stale "${fld}/${mech} (not an applicability word)")
          set(mech "")
        endif()
      endif()
      if(cw STREQUAL "policy-refused")
        set(cbase "policy-refused")
      else()
        set(cbase "generator-unread")
      endif()
      set(rkey "${cbase}-${dis}")
      if(NOT mech STREQUAL "")
        list(APPEND df_rows "${fld}|${cw}|${mech}|${rkey}")
        list(FIND df_keys "${rkey}" kfi)
        if(kfi LESS 0)
          list(APPEND df_keys "${rkey}")
        endif()
      endif()
    endforeach()
  endif()
endif()

# The reverse direction of the class join: a class row naming a field the ledger does not hold. Printed
# with the same shape as the lookup's reverse direction, so one token covers both.
foreach(cid IN LISTS cls_ids)
  list(FIND led_fields "${cid}" lfi)
  if(lfi LESS 0)
    gate_fail(profile-retarget-stale "${cid} (no ledger row)")
  endif()
endforeach()

# A non-measurable row whose class is not one of the three the deferred list can spell: refused BY NAME
# with the missing-row shape, never dropped (a silently shorter deferred file is the F-05 defect).
foreach(us IN LISTS unselected)
  string(REPLACE "|" ";" usf "${us}")
  list(GET usf 0 usf_id)
  gate_fail(profile-deferred-stale "${usf_id} (no deferred row)")
endforeach()

# ------------------------------------------------------------------------------------------------
# The reversal conditions: the fixed meanings, one per key the deferred rows hold.
# ------------------------------------------------------------------------------------------------
set(REV_MEANING_policy-refused-gate "a-measurement-that-moves-the-field-reverses-the-closed-sets-refusal")
set(REV_MEANING_generator-unread-gate "a-generator-that-reads-the-field-reverses-the-inert-gated-finding")
set(REV_MEANING_generator-unread-review "a-measured-mechanism-replaces-the-dated-adjudication")
set(rv_rows "")
foreach(k IN LISTS df_keys)
  set(mv "REV_MEANING_${k}")
  if(NOT DEFINED ${mv})
    gate_fail(profile-deferred-stale "${k} (no reversal meaning)")
    continue()
  endif()
  list(APPEND rv_rows "${k}|${${mv}}")
endforeach()

# ------------------------------------------------------------------------------------------------
# The generated texts, and the one generation path.
# ------------------------------------------------------------------------------------------------
ret_text(lk_text "${HDR_LOOKUP}" "${lk_rows}")
ret_text(df_text "${HDR_DEFERRED}" "${df_rows}")
ret_text(rv_text "${HDR_REVERSALS}" "${rv_rows}")

list(LENGTH lk_rows n_lk)
list(LENGTH df_rows n_df)
list(LENGTH rv_rows n_rv)
string(APPEND cnt_text "${HDR_COUNTS}")
string(APPEND cnt_text "lookup-rows ${n_lk}\n")
string(APPEND cnt_text "deferred-named ${n_df}\n")
string(APPEND cnt_text "reversal-words ${n_rv}\n")

message(STATUS "profile-retarget rows=${n_lk} named=${n_df} none-measured=${n_none_measured} dependents=${n_dependents} reversal-words=${n_rv}")

if(DEFINED OUT AND NOT "${OUT}" STREQUAL "")
  file(MAKE_DIRECTORY "${OUT}")
  file(WRITE "${OUT}/profile-retarget.ids" "${lk_text}")
  file(WRITE "${OUT}/profile-deferred.ids" "${df_text}")
  file(WRITE "${OUT}/profile-reversals.ids" "${rv_text}")
  file(WRITE "${OUT}/profile-retarget-count.ids" "${cnt_text}")
  message("lookup-rows=${n_lk} deferred-named=${n_df} reversal-words=${n_rv}")
  get_property(gen_failures GLOBAL PROPERTY GATE_FAILURES)
  list(LENGTH gen_failures gen_nf)
  if(gen_nf GREATER 0)
    message(FATAL_ERROR "profile-retarget: ${gen_nf} failure(s)")
  endif()
  return()
endif()

# ------------------------------------------------------------------------------------------------
# The compare: the three fixed leading cells one by one, the VARIABLE-LENGTH remainder as ONE unit, in
# BOTH directions, then the whole-file digest LAST.
# Why the remainder is one unit: the fourth column holds one or MORE dependents (`video.delay_exposed_fill`
# declares two), so a positional walk to the last cell of each row would report a false finding at column
# 5 for every two-dependent field -- measured before this shape was chosen. The blank probe still runs at
# column 4, because that is the cell W23 is about.
# ------------------------------------------------------------------------------------------------
function(ret_forward rel expected_rows token missingword)
  ret_rows("${rel}" committed)
  # A committed row with fewer cells than the grammar needs: a BLANK is a refusal, never an absence (W23).
  foreach(cr IN LISTS committed)
    string(REGEX REPLACE "[ \t]+" ";" ccf "${cr}")
    list(LENGTH ccf ncc)
    list(GET ccf 0 cfid)
    if(ncc LESS 4)
      gate_fail(${token} "${cfid}/4 (blank)")
    endif()
  endforeach()
  foreach(er IN LISTS expected_rows)
    string(REPLACE "|" ";" ecells "${er}")
    list(GET ecells 0 efid)
    set(found "")
    foreach(cr IN LISTS committed)
      string(REGEX REPLACE "[ \t]+" ";" ccf "${cr}")
      list(GET ccf 0 cfid)
      if(cfid STREQUAL efid)
        set(found "${cr}")
      endif()
    endforeach()
    if(found STREQUAL "")
      gate_fail(${token} "${efid} (no ${missingword} row)")
      continue()
    endif()
    string(REGEX REPLACE "[ \t]+" ";" ccf "${found}")
    # The three fixed cells: field, applies, discharge.
    set(cj 1)
    while(cj LESS 3)
      list(GET ecells ${cj} ewant)
      set(chave "")
      list(LENGTH ccf ncc)
      if(cj LESS ncc)
        list(GET ccf ${cj} chave)
      endif()
      if(NOT chave STREQUAL ewant)
        math(EXPR cj1 "${cj} + 1")
        gate_fail(${token} "${efid}/${cj1} (printed ${ewant}, expected ${chave})")
      endif()
      math(EXPR cj "${cj} + 1")
    endwhile()
    # The remainder (the dependents column onward), as one space-joined unit.
    list(LENGTH ecells nec)
    list(LENGTH ccf ncc)
    set(erest "")
    set(crest "")
    set(rj 3)
    while(rj LESS nec)
      list(GET ecells ${rj} ecell)
      string(APPEND erest "${ecell} ")
      math(EXPR rj "${rj} + 1")
    endwhile()
    set(rj 3)
    while(rj LESS ncc)
      list(GET ccf ${rj} ccell)
      string(APPEND crest "${ccell} ")
      math(EXPR rj "${rj} + 1")
    endwhile()
    string(STRIP "${erest}" erest)
    string(STRIP "${crest}" crest)
    # A committed row that is SHORT of the grammar is already named by the `(blank)` refusal above; the
    # remainder walk would only report the same absence a second time with an empty `expected`.
    list(LENGTH ccf ncc_last)
    if(ncc_last GREATER 3 AND NOT crest STREQUAL erest)
      gate_fail(${token} "${efid}/4 (printed ${erest}, expected ${crest})")
    endif()
  endforeach()
endfunction()

# The lookup: the forward walk, then the reverse direction (a committed row naming a field the ledger
# does not hold), then the whole-file digest.
ret_need("${LOOKUP}")
set(lookup_readable 0)
if(ret_ok)
  set(lookup_readable 1)
  ret_forward("${LOOKUP}" "${lk_rows}" profile-retarget-stale lookup)
  ret_rows("${LOOKUP}" lk_committed)
  foreach(cr IN LISTS lk_committed)
    string(REGEX REPLACE "[ \t]+" ";" ccf "${cr}")
    list(GET ccf 0 cfid)
    set(known 0)
    foreach(er IN LISTS lk_rows)
      string(REPLACE "|" ";" ecells "${er}")
      list(GET ecells 0 efid)
      if(efid STREQUAL cfid)
        set(known 1)
      endif()
    endforeach()
    if(NOT known)
      gate_fail(profile-retarget-stale "${cfid} (no ledger row)")
    endif()
  endforeach()
endif()

# The deferred list: the forward walk with its own missing-row shape, then the two directions only it
# has (a row naming a measurable field, and a reversal key the vocabulary does not hold).
ret_need("${DEFERRED}")
set(deferred_readable 0)
if(ret_ok)
  set(deferred_readable 1)
  ret_forward("${DEFERRED}" "${df_rows}" profile-deferred-stale deferred)
  ret_rows("${DEFERRED}" df_committed)
  foreach(cr IN LISTS df_committed)
    string(REGEX REPLACE "[ \t]+" ";" ccf "${cr}")
    list(GET ccf 0 cfid)
    list(FIND led_fields "${cfid}" lfi)
    set(is_measurable 0)
    if(lfi GREATER -1)
      set(ci 0)
      foreach(cid IN LISTS cls_ids)
        if(cid STREQUAL cfid)
          list(GET cls_words ${ci} ccw)
          if(ccw STREQUAL "measurable")
            set(is_measurable 1)
          endif()
        endif()
        math(EXPR ci "${ci} + 1")
      endforeach()
    endif()
    if(is_measurable)
      gate_fail(profile-deferred-stale "${cfid} (measurable in the ledger)")
    endif()
  endforeach()
  # Every deferred row's reversal key must RESOLVE in the vocabulary file. This is the limb that makes
  # deleting a condition a finding rather than a shorter file that agrees with itself.
  ret_need("${REVERSALS}")
  if(ret_ok)
    ret_rows("${REVERSALS}" rv_committed)
    set(rv_keys "")
    foreach(rr IN LISTS rv_committed)
      string(REGEX REPLACE "[ \t]+" ";" rrf "${rr}")
      list(GET rrf 0 rk)
      list(APPEND rv_keys "${rk}")
    endforeach()
    # BOTH directions, because they fail differently: a DERIVED key the vocabulary lost is a deleted
    # condition (the vocabulary shrank), and a COMMITTED row whose key the vocabulary does not hold is a
    # row pointing at nothing (the row was edited or the condition was renamed). One token, two shapes,
    # and neither is reachable by satisfying the other.
    foreach(er IN LISTS df_rows)
      string(REPLACE "|" ";" ecells "${er}")
      list(GET ecells 0 efid)
      list(GET ecells 3 ekey)
      list(FIND rv_keys "${ekey}" eki)
      if(eki LESS 0)
        gate_fail(profile-deferred-reversal "${efid}/${ekey}")
      endif()
    endforeach()
    foreach(cr IN LISTS df_committed)
      string(REGEX REPLACE "[ \t]+" ";" ccf "${cr}")
      list(LENGTH ccf ncc)
      if(ncc LESS 4)
        continue()
      endif()
      list(GET ccf 0 cfid)
      list(GET ccf 3 ckey)
      # A committed key that IS the derived key was validated by the loop above; reporting it again
      # would turn one deleted condition into two identical findings per field.
      set(dkey "")
      foreach(er IN LISTS df_rows)
        string(REPLACE "|" ";" ecells "${er}")
        list(GET ecells 0 efid)
        if(efid STREQUAL cfid)
          list(GET ecells 3 dkey)
        endif()
      endforeach()
      if(ckey STREQUAL dkey)
        continue()
      endif()
      list(FIND rv_keys "${ckey}" cki)
      if(cki LESS 0)
        gate_fail(profile-deferred-reversal "${cfid}/${ckey}")
      endif()
    endforeach()
  endif()
endif()

# The whole-file digest, compared LAST: a stray comment, a reordering or a duplicate field cannot pass
# the per-cell pass above.
if(lookup_readable)
  file(READ "${ROOT}/${LOOKUP}" lk_committed_text)
  string(SHA256 lk_regen_sha "${lk_text}")
  string(SHA256 lk_commit_sha "${lk_committed_text}")
  if(NOT lk_regen_sha STREQUAL lk_commit_sha)
    gate_fail(profile-retarget-stale "${LOOKUP} (regenerated ${lk_regen_sha}, committed ${lk_commit_sha})")
  endif()
endif()


# ------------------------------------------------------------------------------------------------
# The counts: each figure read from the COMMITTED file it counts (W11).
# ------------------------------------------------------------------------------------------------
set(n_lk_committed 0)
if(lookup_readable)
  ret_rows("${LOOKUP}" lk_committed)
  list(LENGTH lk_committed n_lk_committed)
endif()
set(n_df_committed 0)
if(deferred_readable)
  list(LENGTH df_committed n_df_committed)
endif()
set(n_rv_committed 0)
set(reversals_readable 0)
ret_state("${REVERSALS}" rvs)
if(rvs STREQUAL "regular")
  set(reversals_readable 1)
  ret_rows("${REVERSALS}" rv_committed_all)
  list(LENGTH rv_committed_all n_rv_committed)
endif()

ret_need("${COUNTS}")
set(pin_lk "")
set(pin_df "")
set(pin_rv "")
if(ret_ok)
  ret_rows("${COUNTS}" cnt_rows)
  foreach(cr IN LISTS cnt_rows)
    string(REGEX REPLACE "[ \t]+" ";" ctf "${cr}")
    list(LENGTH ctf nct)
    if(nct LESS 2)
      continue()
    endif()
    list(GET ctf 0 ctk)
    list(GET ctf 1 ctv)
    if(ctk STREQUAL "lookup-rows")
      set(pin_lk "${ctv}")
    elseif(ctk STREQUAL "deferred-named")
      set(pin_df "${ctv}")
    elseif(ctk STREQUAL "reversal-words")
      set(pin_rv "${ctv}")
    endif()
  endforeach()
  foreach(tk lookup-rows deferred-named reversal-words)
    if(tk STREQUAL "lookup-rows")
      set(tv "${pin_lk}")
    elseif(tk STREQUAL "deferred-named")
      set(tv "${pin_df}")
    else()
      set(tv "${pin_rv}")
    endif()
    if(tv STREQUAL "")
      gate_fail(profile-retarget-count-missing "${tk}")
    endif()
  endforeach()
  # Each comparison is skipped when the file it counts was not readable: the `-inventory-missing`
  # refusal above is the finding, and a `printed 0` beside it would be a second consequence of one
  # defect rather than a second finding.
  if(lookup_readable AND NOT pin_lk STREQUAL "" AND NOT pin_lk STREQUAL "${n_lk_committed}")
    gate_fail(profile-retarget-count-stale "lookup-rows (printed ${n_lk_committed}, expected ${pin_lk})")
  endif()
  if(reversals_readable AND NOT pin_rv STREQUAL "" AND NOT pin_rv STREQUAL "${n_rv_committed}")
    gate_fail(profile-retarget-count-stale "reversal-words (printed ${n_rv_committed}, expected ${pin_rv})")
  endif()
  if(deferred_readable AND NOT pin_df STREQUAL "" AND NOT pin_df STREQUAL "${n_df_committed}")
    gate_fail(profile-retarget-count-stale "deferred-named (printed ${n_df_committed}, expected ${pin_df})")
  endif()
endif()

# The SECOND substrate for `deferred-named`: the class pin's own arithmetic. Two files, so the figure
# cannot be a count that agrees with itself.
set(cls_pr "")
set(cls_ig "")
set(cls_ia "")
ret_state("${CLASS_PIN}" cps)
if(cps STREQUAL "regular")
  ret_rows("${CLASS_PIN}" cls_rows)
  foreach(cr IN LISTS cls_rows)
    string(REGEX REPLACE "[ \t]+" ";" ctf "${cr}")
    list(LENGTH ctf nct)
    if(nct LESS 2)
      continue()
    endif()
    list(GET ctf 0 ctk)
    list(GET ctf 1 ctv)
    if(ctk STREQUAL "policy-refused")
      set(cls_pr "${ctv}")
    elseif(ctk STREQUAL "inert-gated")
      set(cls_ig "${ctv}")
    elseif(ctk STREQUAL "inert-adjudicated")
      set(cls_ia "${ctv}")
    endif()
  endforeach()
endif()
if(NOT cls_pr STREQUAL "" AND NOT cls_ig STREQUAL "" AND NOT cls_ia STREQUAL "")
  math(EXPR cls_sum "${cls_pr} + ${cls_ig} + ${cls_ia}")
  if(NOT cls_sum EQUAL n_df_committed)
    gate_fail(profile-deferred-count-stale "deferred-named (ledger ${n_df_committed}, classes ${cls_sum})")
  endif()
endif()

message("lookup-rows=${n_lk_committed} deferred-named=${n_df_committed} reversal-words=${n_rv_committed}")

get_property(pr_failures GLOBAL PROPERTY GATE_FAILURES)
list(LENGTH pr_failures pr_nf)
if(pr_nf GREATER 0)
  message(FATAL_ERROR "profile-retarget: ${pr_nf} failure(s)")
endif()
