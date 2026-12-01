# SPDX-License-Identifier: MIT
# The per-family separability sweep (plan 30-01, TOOL-14, D-76, W11, W19, W21, W23, I12, I15).
# A SCRIPT, not a kind, in profile-retarget.cmake's shape: tools/check/steps/profile.sh invokes it once
# per gate run, passes its measurement lines through unchanged and takes `sweep=` for the step's one
# pass line from the COMMITTED table (W11), never from this script's regeneration.
#
# What the claim is. `TOOL-14`'s claim is SEPARABILITY, not measurement: two fields in one family can be
# told apart, so a later change to one does not require re-measuring both. The evidence is the census
# this tree already carries -- 29 committed predictions, 29 committed measurements and their pinned
# logs -- read BY FAMILY. No generator runs here, no probe is built, no census is re-taken (D-75's
# throwaway local act stays throwaway): every byte read below is a committed file, and the pin limbs
# that already own those bytes run beside this one.
#
# The family key. Each field's family is the include basename of the FIRST token of its prediction's
# `generated_member` array -- the same `generated_member` grammar
# data/expected/profile-predictions.ids already pins, so a second grammar here would be a second source
# of truth. Recomputed at this plan's start commit the 29 measurable fields fall into THREE families
# (`ivs_stic_params.inc` 18, `ivs_profiles.inc` 7, `ivs_psg_params.inc` 4), not the four
# `30-CONTEXT.md` and `ROADMAP.md` say in prose: their enumeration (`18 + 7 + 4`) is right and the word
# is wrong, so the figure is CORRECTED here and in the SUMMARY rather than quoted (INDEX rule 3).
# A field whose members name TWO different includes is refused by name, never guessed at.
#
# Inputs (passed with -D):
#   ROOT        the tree under test.
#   CHECK_DIR   this directory (for lib.cmake).
#   STATE       `closed` | anything else. Decided by the STEP from the partition's closure, exactly as
#               the prediction limb's and the retarget limb's are. An OPEN ledger has no class counter
#               and no measurable set, so nothing here can be asserted and the declared state is
#               PRINTED, never implied (W23).
#   CLASSES     a FILE of `<id> <class>` lines, the kind's OWN derivation (the step's `$tmp/classes.ids`).
#               The measurable set is that derivation and never a second one (T-26-01). Absent or empty
#               under STATE=closed is a contradiction the retarget limb already names
#               (`profile-retarget-classes-missing`); here it makes every committed row
#               `(no measurable field)`, so the shrink is still a finding by name.
#   OUT         OPTIONAL. A directory this script WRITES the table and its count pin into. This is the
#               ONE generation path: it created the committed files once and it is what the in-step
#               selftest's fixtures use, and the gate NEVER passes it. Writing and comparing in one
#               invocation would let a wrong regeneration bless itself (T-30-02). The failure count is
#               checked BEFORE anything is written (WR-01, 30-REVIEW): a run that has already recorded a
#               refusal writes NOTHING, because writing the table and its count pin first produced a
#               SELF-CONSISTENT pair -- the pin was counted from the same truncated row list as the table
#               -- which is exactly the shape the documented `-DOUT` recovery would then move in.
#
# Failure tokens -- EIGHT names, and every shape is stated here because a token whose shapes are not
# written down is a token a reader has to reconstruct:
#   profile-sweep-stale: <detail>            the table disagrees with the census it is derived from.
#     <field> (no sweep row)                 a measurable field with no committed table row. This is
#                                            what makes a SHORT table reachable: a limb that only
#                                            checked "every committed row is valid" would print a
#                                            smaller `sweep=` that agrees with itself.
#     <field> (no measurable field)          a committed row naming a field the kind's own derivation
#                                            does not class measurable -- the reverse direction, which
#                                            the forward walk alone leaves unreachable.
#     <field>/<n> (blank)                    a committed row with a blank cell. A blank is a refusal and
#                                            never agreement (W23), and it is detected by the row's own
#                                            separator runs because a blank MIDDLE cell is invisible to a
#                                            whitespace split as a missing field.
#     <field>/<n> (printed <p>, expected <e>)  one cell disagrees. `printed` is the REGENERATION (what
#                                            this run derived from the census); `expected` is the
#                                            COMMITTED file. Columns 2..4 are the fixed cells and
#                                            column 5 onward (the member tokens) is compared as ONE
#                                            unit, because a member token carries an internal space.
#     <path> (regenerated <sha>, committed <sha>)   the WHOLE-FILE digest disagrees, compared LAST, so
#                                            a stray comment, a reordering or a duplicate field cannot
#                                            pass the per-cell pass. This is the limb that makes
#                                            hand-editing a row a red gate rather than an update.
#   profile-sweep-inventory-missing: <path>  the committed table is absent. Deleting a pin cannot silence
#                                            a limb.
#   profile-sweep-count-inventory-missing: <path>   the count pin is absent.
#   profile-sweep-count-missing: <token>     the count pin exists and names no such line. An absent token
#                                            is a refusal, never agreement.
#   profile-sweep-count-stale: <token> (printed <p>, expected <e>)   a count pin line disagrees. The
#                                            printed figure is counted from the COMMITTED table -- the
#                                            file a reader checks -- so the pin and the table are two
#                                            substrates and neither agrees with itself (T-30-03).
#   profile-sweep-prediction: <detail>       a pinned prediction file cannot carry the join.
#     <field> (no prediction file)           a measurable field with no prediction file at all.
#     <field> (not a regular file)           a directory or an empty file at a pinned path. Stat before
#                                            open (W21): `file(READ)` blocks on a FIFO, so the size is
#                                            the probe and a FIFO is a named finding in under a second
#                                            (T-30-05).
#     <field> (no generated_member array)    the prediction's `generated_member` is not the ARRAY of
#                                            `<include> <member>` strings the family key needs.
#   profile-sweep-unreadable: <path>         a pinned prediction or measurement file is PRESENT but this
#                                            process cannot read it (a mode-000 file, an ACL, or a link
#                                            whose target does not resolve). CMake's `EXISTS` is a READ
#                                            test, so the shape is asked separately -- `test -e` for
#                                            presence, `test -r` for readability -- and named here
#                                            rather than collapsed into `missing`, which is a false
#                                            statement about the tree and sends a reader looking for a
#                                            deleted file instead of a permission problem (WR-02). The
#                                            file is never opened, so a FIFO cannot block the probe.
#   profile-sweep-family: <detail>           a family-level finding.
#     <field> (two families: <a>, <b>)       one field's members name two different includes. A guess
#                                            here would put the field in one family and hide the other.
#     <family> (no fields)                   a family the committed table names for which this run
#                                            derived NO field -- a family that lost every field. It
#                                            fails by name rather than shrinking quietly.
#
# The table (`data/expected/profile-sweep.ids`), GENERATED, never hand-written:
#   Columns: <field> <family> <measurement> <delta> <members...>
#     field        the measurable field id, in the kind's derivation order within its family.
#     family       the include basename carrying the field's generated member.
#     measurement  `measured` when data/profiles/measurements/<field>.json is a regular file, else the
#                  TOKEN `not-measured` -- never a blank (W23).
#     delta        `moved` when ANY measurement row's `observed` differs from the prediction's
#                  `observable_expected`, else `same`. The word is `moved` and not `differed` on purpose:
#                  the sweep LINE's `differed=` counts FAMILIES carrying a moved field, the pass line's
#                  `differed=` is Phase 27's ROW count, and one spelling must not carry two quantities
#                  (the `named=`-not-`deferred=` precedent).
#     members      the prediction's `generated_member` tokens joined by commas. A token carries one
#                  internal space, so the comma is the separator and this column is VARIABLE LENGTH.
# Rows are emitted in family order then field order, so a diff against a regenerated file reads as a
# census diff.
#
# Stats: one measurement line per family (sorted by family name) preceded by one summary line, then
# exactly one value line, last of all and unprefixed so a `s/^sweep=.../` parse sees it:
#   -- profile-sweep families=<n> measured=<n> differed=<k>
#   -- profile-sweep-family <family> fields=<n> members=<n> measured=<n> moved=<n>
#   sweep=<n> families=<n> measured=<n> differed=<k>                        (STATE=closed)
#   -- profile-sweep not-asserted (this tree pins no prediction and carries no measurement)
#   sweep=not-asserted families=not-asserted measured=not-asserted differed=not-asserted
#
# The `not-asserted` shape is keyed on THIS tree's OWN substrates -- `STATE` not `closed`, or no
# `data/profiles/predictions/` directory -- so deleting the real tree's pin cannot reach the toy state,
# and deleting the real tree's predictions cannot reach it either (the prediction limb refuses first,
# `predictions=0/29`).
cmake_minimum_required(VERSION 3.25)

foreach(required ROOT CHECK_DIR)
  if(NOT DEFINED ${required} OR "${${required}}" STREQUAL "")
    message(FATAL_ERROR "profile-sweep.cmake is missing ${required}")
  endif()
endforeach()
include("${CHECK_DIR}/lib.cmake")

if(NOT DEFINED STATE OR "${STATE}" STREQUAL "")
  set(STATE "closed")
endif()

set(PRED_DIR "data/profiles/predictions")
set(MEAS_DIR "data/profiles/measurements")
set(SWEEP "data/expected/profile-sweep.ids")
set(COUNTS "data/expected/profile-sweep-count.ids")

if(NOT STATE STREQUAL "closed" OR NOT IS_DIRECTORY "${ROOT}/${PRED_DIR}")
  message(STATUS "profile-sweep not-asserted (this tree pins no prediction and carries no measurement)")
  message("sweep=not-asserted families=not-asserted measured=not-asserted differed=not-asserted")
  return()
endif()

# stat before open (W21). Returns `regular`, `missing`, `notregular` or `unreadable`; every caller turns
# the last three into a refusal BY NAME, so a FIFO at a pinned path is a named finding in under a second.
#
# `EXISTS` is a READ test, not a stat: it is false for a path this process may not read and true for one
# it can (a privileged process reads a mode-000 file), so asking it alone collapses "absent" and
# "present but unreadable" into `missing` (WR-02, 30-REVIEW). Presence is asked with `test -e` (a stat,
# which needs only search permission on the directory) and readability with `test -r` (an access check);
# neither opens the file, so a FIFO at the path cannot block them. A symlink whose target does not
# resolve is present and unreadable: `test -e` follows the link and fails, and `IS_SYMLINK` sees the link.
function(sw_state rel out)
  set(swp "${ROOT}/${rel}")
  execute_process(COMMAND test -e "${swp}" RESULT_VARIABLE sw_present OUTPUT_QUIET ERROR_QUIET)
  if(NOT sw_present EQUAL 0)
    if(IS_SYMLINK "${swp}")
      set(${out} "unreadable" PARENT_SCOPE)
      return()
    endif()
    set(${out} "missing" PARENT_SCOPE)
    return()
  endif()
  if(IS_DIRECTORY "${swp}")
    set(${out} "notregular" PARENT_SCOPE)
    return()
  endif()
  execute_process(COMMAND test -r "${swp}" RESULT_VARIABLE sw_readable OUTPUT_QUIET ERROR_QUIET)
  if(NOT sw_readable EQUAL 0)
    set(${out} "unreadable" PARENT_SCOPE)
    return()
  endif()
  file(SIZE "${swp}" rsz)
  if(NOT rsz GREATER 0)
    set(${out} "notregular" PARENT_SCOPE)
    return()
  endif()
  set(${out} "regular" PARENT_SCOPE)
endfunction()

# The data rows of a committed `.ids` file, as a LIST of raw lines (order preserved). A `#` line and a
# blank line are skipped, exactly as every other reader of an `.ids` file in this tree does.
function(sw_rows rel out)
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

# The class words the STEP derived, as two aligned lists.
set(cls_ids "")
set(cls_words "")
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

# ------------------------------------------------------------------------------------------------
# The join: one row per MEASURABLE field, in the kind's derivation order.
# ------------------------------------------------------------------------------------------------
set(f_fields "")
set(f_fams "")
set(f_meas "")
set(f_delta "")
set(f_memcount "")
set(f_memstr "")
set(derived_fams "")

set(ci 0)
foreach(cid IN LISTS cls_ids)
  list(GET cls_words ${ci} cw)
  math(EXPR ci "${ci} + 1")
  if(NOT cw STREQUAL "measurable")
    continue()
  endif()

  set(prel "${PRED_DIR}/${cid}.json")
  sw_state("${prel}" pst)
  if(pst STREQUAL "missing")
    gate_fail(profile-sweep-prediction "${cid} (no prediction file)")
    continue()
  elseif(pst STREQUAL "notregular")
    gate_fail(profile-sweep-prediction "${cid} (not a regular file)")
    continue()
  elseif(pst STREQUAL "unreadable")
    gate_fail(profile-sweep-unreadable "${prel} (not readable)")
    continue()
  endif()
  file(READ "${ROOT}/${prel}" pdoc)

  string(JSON gmt ERROR_VARIABLE gterr TYPE "${pdoc}" generated_member)
  if(gterr OR NOT gmt STREQUAL "ARRAY")
    gate_fail(profile-sweep-prediction "${cid} (no generated_member array)")
    continue()
  endif()
  string(JSON gmn ERROR_VARIABLE gnerr LENGTH "${pdoc}" generated_member)
  if(gnerr OR gmn EQUAL 0)
    gate_fail(profile-sweep-prediction "${cid} (no generated_member array)")
    continue()
  endif()

  # The family key: the include basename of the FIRST member token, and a field whose members name two
  # DIFFERENT includes is refused by name rather than guessed into one of them.
  set(fam "")
  set(fam2 "")
  set(memstr "")
  set(nmem 0)
  set(gidx 0)
  while(gidx LESS gmn)
    string(JSON gme ERROR_VARIABLE gmeerr GET "${pdoc}" generated_member ${gidx})
    math(EXPR gidx "${gidx} + 1")
    if(gmeerr)
      continue()
    endif()
    string(STRIP "${gme}" gme)
    if(gme STREQUAL "")
      continue()
    endif()
    string(REGEX REPLACE "[ \t]+.*$" "" ginc "${gme}")
    get_filename_component(gbase "${ginc}" NAME)
    if(fam STREQUAL "")
      set(fam "${gbase}")
    elseif(NOT gbase STREQUAL fam AND fam2 STREQUAL "")
      set(fam2 "${gbase}")
    endif()
    if(memstr STREQUAL "")
      set(memstr "${gme}")
    else()
      string(APPEND memstr ",${gme}")
    endif()
    math(EXPR nmem "${nmem} + 1")
  endwhile()
  if(fam STREQUAL "")
    gate_fail(profile-sweep-prediction "${cid} (no generated_member array)")
    continue()
  endif()
  if(NOT fam2 STREQUAL "")
    if(fam2 STRLESS fam)
      gate_fail(profile-sweep-family "${cid} (two families: ${fam2}, ${fam})")
    else()
      gate_fail(profile-sweep-family "${cid} (two families: ${fam}, ${fam2})")
    endif()
    continue()
  endif()

  # The measurement column and the delta column. `not-measured` is a TOKEN, never a blank (W23); a
  # measurement file whose shape the falsifier already refuses (`profile-predictions-measured`) is read
  # as `same` here rather than refused a second time for one defect.
  set(meas "not-measured")
  set(delta "same")
  sw_state("${MEAS_DIR}/${cid}.json" mst)
  if(mst STREQUAL "unreadable")
    # A present-but-unreadable measurement is named, never read as `not-measured`: that token diagnoses a
    # stale table for what is a permissions or ACL problem (WR-02). The row is still emitted with
    # `not-measured`, so the reverse walk does not add a second, more misleading `(no measurable field)`
    # finding; the cell's own `-stale` line may follow this one, which is the honest consequence.
    gate_fail(profile-sweep-unreadable "${MEAS_DIR}/${cid}.json (not readable)")
  elseif(mst STREQUAL "regular")
    set(meas "measured")
    file(READ "${ROOT}/${MEAS_DIR}/${cid}.json" mdoc)
    string(JSON mrt ERROR_VARIABLE mrterr TYPE "${mdoc}" rows)
    if(NOT mrterr AND mrt STREQUAL "ARRAY")
      string(JSON mrn ERROR_VARIABLE mrnerr LENGTH "${mdoc}" rows)
      if(NOT mrnerr AND mrn GREATER 0)
        string(JSON pexp ERROR_VARIABLE pexperr GET "${pdoc}" observable_expected)
        if(NOT pexperr)
          string(STRIP "${pexp}" pexp)
          math(EXPR m_last "${mrn} - 1")
          foreach(mi RANGE 0 ${m_last})
            string(JSON mobs ERROR_VARIABLE moberr GET "${mdoc}" rows ${mi} observed)
            if(moberr)
              continue()
            endif()
            string(STRIP "${mobs}" mobs)
            if(NOT mobs STREQUAL pexp)
              set(delta "moved")
            endif()
          endforeach()
        endif()
      endif()
    endif()
  endif()

  list(APPEND f_fields "${cid}")
  list(APPEND f_fams "${fam}")
  list(APPEND f_meas "${meas}")
  list(APPEND f_delta "${delta}")
  list(APPEND f_memcount "${nmem}")
  list(APPEND f_memstr "${memstr}")
  list(FIND derived_fams "${fam}" dfi)
  if(dfi LESS 0)
    list(APPEND derived_fams "${fam}")
  endif()
endforeach()

# ------------------------------------------------------------------------------------------------
# The rows, in FAMILY order then FIELD order.
# ------------------------------------------------------------------------------------------------
set(fams_sorted "${derived_fams}")
list(SORT fams_sorted)
list(LENGTH f_fields nfields)
set(rows "")
set(fam_lines "")
set(n_measured 0)
set(n_differed 0)
foreach(fam IN LISTS fams_sorted)
  set(fam_fields 0)
  set(fam_members 0)
  set(fam_measured 0)
  set(fam_moved 0)
  set(fi 0)
  while(fi LESS nfields)
    list(GET f_fields ${fi} ff)
    list(GET f_fams ${fi} ffam)
    list(GET f_meas ${fi} fmeas)
    list(GET f_delta ${fi} fdelta)
    list(GET f_memcount ${fi} fmem)
    list(GET f_memstr ${fi} fmemstr)
    math(EXPR fi "${fi} + 1")
    if(NOT ffam STREQUAL fam)
      continue()
    endif()
    list(APPEND rows "${ff}|${ffam}|${fmeas}|${fdelta}|${fmemstr}")
    math(EXPR fam_fields "${fam_fields} + 1")
    math(EXPR fam_members "${fam_members} + ${fmem}")
    if(fmeas STREQUAL "measured")
      math(EXPR fam_measured "${fam_measured} + 1")
      math(EXPR n_measured "${n_measured} + 1")
    endif()
    if(fdelta STREQUAL "moved")
      math(EXPR fam_moved "${fam_moved} + 1")
    endif()
  endwhile()
  if(fam_moved GREATER 0)
    math(EXPR n_differed "${n_differed} + 1")
  endif()
  list(APPEND fam_lines "${fam} fields=${fam_fields} members=${fam_members} measured=${fam_measured} moved=${fam_moved}")
endforeach()

list(LENGTH rows n_rows)
list(LENGTH fams_sorted n_fams)

# ------------------------------------------------------------------------------------------------
# The generated texts, and the one generation path.
# ------------------------------------------------------------------------------------------------
set(HDR_SWEEP "\
# The per-family separability sweep (plan 30-01, TOOL-14, D-76, W11, W23, I12). GENERATED, never
# hand-written. tools/check/profile-sweep.cmake derives every row below from this tree's own committed
# census -- the kind's measurable set, data/profiles/predictions/<field>.json and
# data/profiles/measurements/<field>.json -- and the gate REGENERATES this file on every run and
# compares it cell by cell in BOTH directions AND by whole-file sha256 (profile-sweep-stale). Editing a
# row here by hand is therefore a red gate, not an update: regenerate with the -DOUT path and move the
# file in. No generator runs and no probe is built for this file: it is a READING of the census, not a
# second measurement (D-75's throwaway local act stays throwaway).
# Columns: <field> <family> <measurement> <delta> <members...>
#   field        the measurable field id, in the kind's own derivation order within its family.
#   family       the include basename carrying the field's generated member -- the family key
#                TOOL-14's separability claim is about.
#   measurement  `measured` when data/profiles/measurements/<field>.json is a regular file, else the
#                TOKEN `not-measured`. A BLANK cell is refused by name, because a blank is a refusal and
#                never agreement (W23).
#   delta        `moved` when any measurement row's `observed` differs from the prediction's
#                `observable_expected`, else `same`. `moved` and NOT `differed`: the sweep line's
#                `differed=` counts FAMILIES carrying a moved field, the profile pass line's
#                `differed=` is Phase 27's ROW count, and one spelling never carries two quantities.
#   members      the prediction's `generated_member` tokens, comma separated. A token carries one
#                internal space, so the comma is the separator and this column is VARIABLE LENGTH.
# `sweep=` on the profile step's pass line is THIS file's data-row count, read from THIS file and never
# from the regeneration (W11).
# Recompute the figures with the commands in data/expected/profile-sweep-count.ids's header.
")

set(HDR_COUNTS "\
# The separability sweep's own counts, pinned (plan 30-01, TOOL-14, W11, T-30-03). Columns: <token> <n>,
# one line per token this limb prints.
# Why it exists: `sweep=`, `families=`, `measured=` and `differed=` are figures a reader checks, and a
# printed figure nothing compares is F-05's defect wearing a different token. Each is counted from the
# COMMITTED table (the file a reader can open) by tools/check/profile-sweep.cmake and compared to its
# line here; that script refuses a token this file omits (profile-sweep-count-missing: <token>) and a
# figure that disagrees (profile-sweep-count-stale: <token> (printed <p>, expected <e>)).
# The two substrates are therefore different files -- the pin below and the table beside it -- so
# neither can be a count that agrees with itself.
# RECOMPUTE these figures from the committed table, never increment them by hand:
#   awk '!/^#/ && NF' data/expected/profile-sweep.ids | wc -l                          # sweep
#   awk '!/^#/ && NF { print $2 }' data/expected/profile-sweep.ids | sort -u | wc -l   # families
#   awk '!/^#/ && NF && $3 == \"measured\"' data/expected/profile-sweep.ids | wc -l      # measured
#   awk '!/^#/ && NF && $4 == \"moved\" { print $2 }' data/expected/profile-sweep.ids | sort -u | wc -l   # differed
")

set(sw_text "${HDR_SWEEP}")
foreach(r IN LISTS rows)
  string(REPLACE "|" " " l "${r}")
  string(APPEND sw_text "${l}\n")
endforeach()

set(cnt_text "${HDR_COUNTS}")
string(APPEND cnt_text "sweep ${n_rows}\n")
string(APPEND cnt_text "families ${n_fams}\n")
string(APPEND cnt_text "measured ${n_measured}\n")
string(APPEND cnt_text "differed ${n_differed}\n")

if(DEFINED OUT AND NOT "${OUT}" STREQUAL "")
  # Validate BEFORE writing (WR-01): a refusing run must leave the destination untouched, so the two
  # files it would write cannot be a pair that agrees with itself about a census the run already
  # refused. The check is above `file(MAKE_DIRECTORY)` as well, so a refused run does not even create
  # the directory.
  get_property(gen_failures GLOBAL PROPERTY GATE_FAILURES)
  list(LENGTH gen_failures gen_nf)
  if(gen_nf GREATER 0)
    message(FATAL_ERROR "profile-sweep: ${gen_nf} failure(s); nothing written")
  endif()
  file(MAKE_DIRECTORY "${OUT}")
  file(WRITE "${OUT}/profile-sweep.ids" "${sw_text}")
  file(WRITE "${OUT}/profile-sweep-count.ids" "${cnt_text}")
  message("sweep=${n_rows} families=${n_fams} measured=${n_measured} differed=${n_differed}")
  return()
endif()

# ------------------------------------------------------------------------------------------------
# The compare: the four fixed cells one by one, the VARIABLE-LENGTH member column as ONE unit, in BOTH
# directions, then the whole-file digest LAST.
# ------------------------------------------------------------------------------------------------
set(sweep_readable 0)
sw_state("${SWEEP}" sst)
if(sst STREQUAL "missing")
  gate_fail(profile-sweep-inventory-missing "${SWEEP}")
elseif(sst STREQUAL "notregular")
  gate_fail(profile-sweep-stale "${SWEEP} (not a regular file)")
else()
  set(sweep_readable 1)
endif()

set(committed_rows "")
if(sweep_readable)
  sw_rows("${SWEEP}" committed_rows)

  # A committed row with a blank cell: a BLANK is a refusal, never an absence (W23). Detected on the
  # row's own single-space separators, because a blank MIDDLE cell is invisible to a whitespace split
  # as a missing field. Runs BEFORE the cell walk so the blank is named by its own shape.
  # A blanked row is refused ONCE, by the blank's own column, and then skipped by the cell walk below:
  # a blank MIDDLE cell shifts every later cell, so walking it would report three consequences of one
  # blank with the wrong column names.
  set(blank_ids "")
  foreach(cr IN LISTS committed_rows)
    string(REPLACE " " ";" ccells "${cr}")
    list(LENGTH ccells ncc)
    set(cid "")
    if(ncc GREATER 0)
      list(GET ccells 0 cid)
    endif()
    set(bl 0)
    set(bi 1)
    foreach(cc IN LISTS ccells)
      if(cc STREQUAL "")
        set(bl "${bi}")
        break()
      endif()
      math(EXPR bi "${bi} + 1")
    endforeach()
    if(bl GREATER 0)
      gate_fail(profile-sweep-stale "${cid}/${bl} (blank)")
      list(APPEND blank_ids "${cid}")
    elseif(ncc LESS 5)
      math(EXPR bl "${ncc} + 1")
      gate_fail(profile-sweep-stale "${cid}/${bl} (blank)")
      list(APPEND blank_ids "${cid}")
    endif()
  endforeach()

  # The forward direction: every derived row must be present and agree.
  foreach(er IN LISTS rows)
    string(REPLACE "|" ";" ecells "${er}")
    list(GET ecells 0 efid)
    list(FIND blank_ids "${efid}" bfi)
    if(bfi GREATER -1)
      continue()
    endif()
    set(found "")
    foreach(cr IN LISTS committed_rows)
      string(REGEX REPLACE "[ \t]+" ";" ccf "${cr}")
      list(GET ccf 0 cfid)
      if(cfid STREQUAL efid)
        set(found "${cr}")
      endif()
    endforeach()
    if(found STREQUAL "")
      gate_fail(profile-sweep-stale "${efid} (no sweep row)")
      continue()
    endif()
    string(REGEX REPLACE "[ \t]+" ";" ccf "${found}")
    set(cj 1)
    while(cj LESS 4)
      list(GET ecells ${cj} ewant)
      set(chave "")
      list(LENGTH ccf ncc)
      if(cj LESS ncc)
        list(GET ccf ${cj} chave)
      endif()
      if(NOT chave STREQUAL ewant)
        math(EXPR cj1 "${cj} + 1")
        gate_fail(profile-sweep-stale "${efid}/${cj1} (printed ${ewant}, expected ${chave})")
      endif()
      math(EXPR cj "${cj} + 1")
    endwhile()
    # The member column (column 5 onward), as one space-joined unit.
    list(LENGTH ecells nec)
    list(LENGTH ccf ncc)
    set(erest "")
    set(crest "")
    set(rj 4)
    while(rj LESS nec)
      list(GET ecells ${rj} ecell)
      string(APPEND erest "${ecell} ")
      math(EXPR rj "${rj} + 1")
    endwhile()
    set(rj 4)
    while(rj LESS ncc)
      list(GET ccf ${rj} ccell)
      string(APPEND crest "${ccell} ")
      math(EXPR rj "${rj} + 1")
    endwhile()
    string(STRIP "${erest}" erest)
    string(STRIP "${crest}" crest)
    if(ncc GREATER 4 AND NOT crest STREQUAL erest)
      gate_fail(profile-sweep-stale "${efid}/5 (printed ${erest}, expected ${crest})")
    endif()
  endforeach()

  # The reverse direction: a committed row naming a field the kind's derivation does not class
  # measurable. Separate from the forward walk because one direction alone leaves the other unreachable.
  foreach(cr IN LISTS committed_rows)
    string(REGEX REPLACE "[ \t]+" ";" ccf "${cr}")
    list(GET ccf 0 cfid)
    list(FIND f_fields "${cfid}" ffi)
    if(ffi LESS 0)
      gate_fail(profile-sweep-stale "${cfid} (no measurable field)")
    endif()
  endforeach()

  # A family the COMMITTED table names for which this run derived no field: a family that lost every
  # field fails by name rather than shrinking quietly.
  set(committed_fams "")
  foreach(cr IN LISTS committed_rows)
    string(REGEX REPLACE "[ \t]+" ";" ccf "${cr}")
    list(LENGTH ccf ncc)
    if(ncc LESS 2)
      continue()
    endif()
    list(GET ccf 1 cfam)
    list(FIND committed_fams "${cfam}" cfi)
    if(cfi LESS 0)
      list(APPEND committed_fams "${cfam}")
    endif()
  endforeach()
  foreach(cfam IN LISTS committed_fams)
    list(FIND derived_fams "${cfam}" dfi)
    if(dfi LESS 0)
      gate_fail(profile-sweep-family "${cfam} (no fields)")
    endif()
  endforeach()

  # The whole-file digest, compared LAST: a stray comment, a reordering or a duplicate field cannot
  # pass the per-cell pass above.
  file(READ "${ROOT}/${SWEEP}" sw_committed_text)
  string(SHA256 sw_regen_sha "${sw_text}")
  string(SHA256 sw_commit_sha "${sw_committed_text}")
  if(NOT sw_regen_sha STREQUAL sw_commit_sha)
    gate_fail(profile-sweep-stale "${SWEEP} (regenerated ${sw_regen_sha}, committed ${sw_commit_sha})")
  endif()
endif()

# ------------------------------------------------------------------------------------------------
# The counts: each figure counted from the COMMITTED table it names (W11).
# ------------------------------------------------------------------------------------------------
set(c_sweep 0)
set(c_families 0)
set(c_measured 0)
set(c_differed 0)
if(sweep_readable)
  list(LENGTH committed_rows c_sweep)
  set(seen_fams "")
  set(moved_fams "")
  foreach(cr IN LISTS committed_rows)
    string(REGEX REPLACE "[ \t]+" ";" ccf "${cr}")
    list(LENGTH ccf ncc)
    if(ncc LESS 2)
      continue()
    endif()
    list(GET ccf 1 cfam)
    list(FIND seen_fams "${cfam}" sfi)
    if(sfi LESS 0)
      list(APPEND seen_fams "${cfam}")
    endif()
    if(ncc GREATER 2)
      list(GET ccf 2 cmeas)
      if(cmeas STREQUAL "measured")
        math(EXPR c_measured "${c_measured} + 1")
      endif()
    endif()
    if(ncc GREATER 3)
      list(GET ccf 3 cdelta)
      if(cdelta STREQUAL "moved")
        list(FIND moved_fams "${cfam}" mfi)
        if(mfi LESS 0)
          list(APPEND moved_fams "${cfam}")
        endif()
      endif()
    endif()
  endforeach()
  list(LENGTH seen_fams c_families)
  list(LENGTH moved_fams c_differed)
endif()

set(pin_sweep "")
set(pin_families "")
set(pin_measured "")
set(pin_differed "")
sw_state("${COUNTS}" pinst)
if(pinst STREQUAL "missing")
  gate_fail(profile-sweep-count-inventory-missing "${COUNTS}")
elseif(pinst STREQUAL "notregular")
  gate_fail(profile-sweep-count-inventory-missing "${COUNTS} (not a regular file)")
else()
  sw_rows("${COUNTS}" cnt_rows)
  foreach(cr IN LISTS cnt_rows)
    string(REGEX REPLACE "[ \t]+" ";" ctf "${cr}")
    list(LENGTH ctf nct)
    if(nct LESS 2)
      continue()
    endif()
    list(GET ctf 0 ctk)
    list(GET ctf 1 ctv)
    if(ctk STREQUAL "sweep")
      set(pin_sweep "${ctv}")
    elseif(ctk STREQUAL "families")
      set(pin_families "${ctv}")
    elseif(ctk STREQUAL "measured")
      set(pin_measured "${ctv}")
    elseif(ctk STREQUAL "differed")
      set(pin_differed "${ctv}")
    endif()
  endforeach()
  foreach(tk sweep families measured differed)
    if(tk STREQUAL "sweep")
      set(tv "${pin_sweep}")
    elseif(tk STREQUAL "families")
      set(tv "${pin_families}")
    elseif(tk STREQUAL "measured")
      set(tv "${pin_measured}")
    else()
      set(tv "${pin_differed}")
    endif()
    if(tv STREQUAL "")
      gate_fail(profile-sweep-count-missing "${tk}")
    endif()
  endforeach()
  # Each comparison is skipped when the file it counts was not readable: the `-inventory-missing`
  # refusal above is the finding, and a `printed 0` beside it would be a second consequence of one
  # defect rather than a second finding.
  if(sweep_readable AND NOT pin_sweep STREQUAL "" AND NOT pin_sweep STREQUAL "${c_sweep}")
    gate_fail(profile-sweep-count-stale "sweep (printed ${c_sweep}, expected ${pin_sweep})")
  endif()
  if(sweep_readable AND NOT pin_families STREQUAL "" AND NOT pin_families STREQUAL "${c_families}")
    gate_fail(profile-sweep-count-stale "families (printed ${c_families}, expected ${pin_families})")
  endif()
  if(sweep_readable AND NOT pin_measured STREQUAL "" AND NOT pin_measured STREQUAL "${c_measured}")
    gate_fail(profile-sweep-count-stale "measured (printed ${c_measured}, expected ${pin_measured})")
  endif()
  if(sweep_readable AND NOT pin_differed STREQUAL "" AND NOT pin_differed STREQUAL "${c_differed}")
    gate_fail(profile-sweep-count-stale "differed (printed ${c_differed}, expected ${pin_differed})")
  endif()
endif()

# ------------------------------------------------------------------------------------------------
# The measurement lines: the figures the comparison above used, never the committed file's cells.
# ------------------------------------------------------------------------------------------------
message(STATUS "profile-sweep families=${n_fams} measured=${n_measured} differed=${n_differed}")
foreach(fl IN LISTS fam_lines)
  message(STATUS "profile-sweep-family ${fl}")
endforeach()

message("sweep=${n_rows} families=${n_fams} measured=${n_measured} differed=${n_differed}")

get_property(sw_failures GLOBAL PROPERTY GATE_FAILURES)
list(LENGTH sw_failures sw_nf)
if(sw_nf GREATER 0)
  message(FATAL_ERROR "profile-sweep: ${sw_nf} failure(s)")
endif()
