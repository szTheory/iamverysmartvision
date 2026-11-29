# SPDX-License-Identifier: MIT
# The closed source ledger's cross-file limbs (ORACLE-01, D-59, GUARDRAILS-v0.5 W11), run as a script:
#   cmake -DROOT=<tree> -DCHECK_DIR=tools/check -P tools/check/sources-ledger.cmake
# Two directions of set equality between the ledger's id set and the frozen list, each with its own
# token, plus the empty guards that stop the equality being the equality of two empty sets.
# Failure tokens: source-ledger-empty: <path> (a ledger, an ids file or a classes file that is absent
#   or holds no data line), source-ledger-id-missing: <id> (a frozen line the ledger does not hold),
#   source-ledger-id-extra: <id> (a ledger row the frozen list does not hold),
#   source-ledger-src-mismatch: <slug> (a frozen line's second column and the same id's record row
#   disagree about `src_id`; the equality is symmetric, so editing either file fires it once),
#   source-ledger-admissibility-mismatch: <slug> (a frozen line's third column and the same id's
#   record row disagree about `admissibility` -- the column two other limbs read as authority),
#   source-ledger-freeze-missing: <path> (no pin file, or a pin file with no pin line),
#   source-ledger-freeze-stale: <path> (a required file whose recomputed digest does not match its
#   pin line, or which has no pin line at all),
#   source-ledger-rights-missing: <slug> (a candidate whose slug is on no line of the rights
#   inventory), source-ledger-rights-not-clearable: <slug> (a candidate with no rights row, or a row
#   whose disposition is neither cleared nor owner-local-only),
#   source-ledger-rights-source-mismatch: <slug> (a rights row whose source is not the candidate's own
#   src_id; a candidate carrying - matches only a null source),
#   source-ledger-rights-orphan: <slug> (a rights row whose source is a document the closed list owns
#   while the row's own slug is on no line of that list),
#   source-ledger-vocab-missing: <path> (the ledger page that carries the seven-word mapping table is
#   absent), source-ledger-vocab: <word> (a word of GUARDRAILS-v0.5 W11.3's closed vocabulary that
#   the table does not carry), source-ledger-vocab-pair: <word> (a table line whose word or whose
#   stored pair is outside the two closed vocabularies), source-ledger-vocab-denotation: <word> (a
#   table line whose stored pair is legal but is not the pair that word denotes: the denotation is
#   pinned by word, so a word re-pointed at another word's pair is refused by name),
#   source-form-block-empty: <path> (the forms block extracted no form at all),
#   source-form-format: <slug> (a form line outside the frozen form grammar, or a basis word outside
#   the four), source-form-candidate: <slug> (a form whose candidate is not in the frozen list),
#   source-form-question: <slug>/<key> (a form whose question key the verdict block does not carry),
#   source-form-words: <slug> (a form line over 40 words or carrying a quotation mark),
#   source-form-duplicate: <slug>/<key> (a second form on a question key already in the map),
#   source-form-not-ancestor: <path> (the `ledger-sha256` line is absent or does not carry the
#   recomputed digest of data/sources/candidates.json -- a different question from the file's own
#   bytes, which the freeze limb alone compares),
#   verdict-contradicts-record: <slug>/<key> (a form whose basis claims a rule or a part while the
#   extracted verdict is `no`, or claims `not-printed` while it is `yes` or `partial`),
#   verdict-contradicts-partial: <slug>/<key> (a form whose basis claims the rule while the extracted
#   verdict is only `partial`: a partial is never upgraded to a rule),
#   verdict-duplicate: <key> (a question key the extracted verdict block carries more than once;
#   the corpus pin and the form-to-verdict join both resolve a key to ONE value, so a second line
#   silently overrides the first and no pin re-take is needed to hide it),
#   verdict-corpus-missing: <path> (no corpus pin), verdict-corpus-stale: <key> (a pin line with no
#   `no` verdict in the verdict block), verdict-corpus-extra: <key> (a `no` verdict with no pin line),
#   source-verdict-empty: <path> (a verdict record or a frozen verdict copy that is absent, empty or
#   carries no row), source-verdict-id-missing: <id> (a frozen verdict line the record does not
#   hold), source-verdict-id-extra: <id> (a record row the frozen verdict copy does not hold),
#   source-verdict-disposition-mismatch: <slug> (a frozen verdict line's second column and the same
#   id's record row disagree about `disposition`; symmetric, so editing either file fires it once),
#   source-verdict-duplicate: <slug> (a slug the frozen verdict copy carries on more than one line;
#   the id sets are set comparisons and the disposition column takes the FIRST match, so a second
#   line is invisible to every refusal while the stat's numerator and denominator disagree),
#   source-verdict-candidate: <id> (a verdict row whose id is not a slug on the closed candidate
#   list, or whose `src_id` is not that candidate's own),
#   source-verdict-candidate-disposition: <id> (a verdict row whose disposition disagrees with its
#   candidate's own `admissibility` and `read_disposition`: a `not-read` row on a candidate the list
#   can read -- `admissible` + `read-allowed-local-cache` -- or a reading row on one it cannot),
#   source-verdict-question: <id>/<key> (a key
#   a verdict row names that the committed verdict block does not carry),
#   source-verdict-contradicts-record: <id>/<key> (a verdict row whose disposition the block's
#   answer for that key cannot support), source-verdict-partial-upgrade: <id>/<key> (a `prints-rule`
#   row on a key the block answers `partial`: a partial is never upgraded to a rule),
#   source-verdict-second-read-missing: <id>/<ref> (a reading row whose `second_read` reference is not
#   a line of data/expected/stic-second-read-rows.ids, or a `-` on a row that is not `not-read`),
#   source-verdict-second-read-count: <id> (a reading row whose reference count differs from its
#   question count), source-verdict-second-read-disagrees: <id>/<key> (a `prints-rule` row whose
#   reader row for that field is `resolved`: a disagreement blocks the rule for that field only).
# Informational, unregistered: `source-ledger-fifo-unclassified: data/rights (sh rc <n>)` carries no
#   `FAIL` prefix and no registry row by choice -- it names the CAUSE when the one classifier process
#   fails, and the refusal itself stays on `source-ledger-rights-not-clearable` (an entry the
#   classifier could not read never enters the readable set, so a candidate slug among them draws that
#   registered token). W21/F-12.
# Stats: ledger-ids=<ledger rows>/<frozen lines>, verdict-ids=<verdict rows>/<frozen verdict lines>,
#   verdict-columns=<verdict rows whose disposition column was compared>/<verdict rows>,
#   verdict-second-read=<references that resolved>/<references the reading rows carry>,
#   ledger-freeze=<matched>/<required>,
#   ledger-columns=<rows whose three columns were compared>/<ledger rows>,
#   rights-joined=<n>, fifo-refused=<n> (non-regular entries of data/rights/, counted from the ONE
#   classification W21/F-12 lands: a stat per entry, then one `sh -c 'test -f'` over the zero-size
#   candidates only; `rights-joined` beside it is the liveness limb, so a reader that refuses
#   everything is itself refused), classes-covered=<covered>/<classes>, ledger-vocab=<found>/7 (a word whose
#   denotation is wrong still counts as found: the denotation has its own token, and a stat for it
#   would be a second name for one number),
#   forms=<question keys in the forms map>, corpus-no=<keys whose extracted verdict is `no`>.
# The row grammar, the token audit, the inventory parity and the docs/RIGHTS.md row stay in
# rights-lib.cmake. This file reads two cells -- `disposition` and `source` -- out of a row that the
# manifests step has already judged, so one defect is never reported by two steps.
# Success line: "sources-ledger pass <stats>".
# The frozen list is three columns ("<slug> <SRC-id-or-dash> <admissibility>") and read_ids appends
# whole lines, so every reader here takes the FIRST field of a line and lib.cmake is left alone. All
# three columns are compared to the record row of the same id: a copy that nothing compares is a
# second source of truth, and the rights join and the second-read gate both read the copy.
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
# The record's own `src_id` and `admissibility`, parallel to row_ids: the frozen list's second and
# third columns are compared to these and to nothing else.
set(row_src "")
set(row_adm "")
# The record's own `read_disposition`, parallel to the two above: the verdict record's disposition is
# joined to it as well as to `admissibility` (review CR-01), because `not-read` is the one verdict
# disposition that skips every join below and a candidate the list can read must never be recorded as
# one it never reached.
set(row_rd "")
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
              set(rsid "")
              json_type(st "${rec}" src_id)
              if(st STREQUAL "STRING")
                string(JSON rsid GET "${rec}" src_id)
              endif()
              set(radm "")
              json_type(at "${rec}" admissibility)
              if(at STREQUAL "STRING")
                string(JSON radm GET "${rec}" admissibility)
              endif()
              set(rrd "")
              json_type(rdt "${rec}" read_disposition)
              if(rdt STREQUAL "STRING")
                string(JSON rrd GET "${rec}" read_disposition)
              endif()
              list(APPEND row_src "${rsid}")
              list(APPEND row_adm "${radm}")
              list(APPEND row_rd "${rrd}")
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

# ---- the committed verdict block, extracted once (21-03, W11) ---------------------------------
# The block is judged under the LOOSE grammar its ten committed lines actually satisfy -- the key,
# then `: `, then yes/no/partial, then a parenthesised page list -- and never under the strict shape
# rules, which those lines cannot meet: none carries an SRC- id and each carries two page runs. It is
# extracted HERE and once, before the verdict record's joins below, because those joins read it and a
# second reader of the same block would be a second grammar; the corpus pin below counts `no_keys`
# from this same extraction and never from the pin. The delimiter is named, so a heading renamed
# empties the join and is refused by name instead of quietly matching nothing.
set(VERDICT_PAGE "docs/stic/reference-notes.md")
set(VERDICT_OPEN "## Page-reading verdict")
set(verdict_keys "")
set(verdict_vals "")
if(EXISTS "${ROOT}/${VERDICT_PAGE}")
  file(READ "${ROOT}/${VERDICT_PAGE}" vdtxt)
  gate_lines(vdlines "${vdtxt}")
  set(invd FALSE)
  foreach(l IN LISTS vdlines)
    gate_unprotect(l "${l}")
    string(STRIP "${l}" l)
    if(l MATCHES "^## ")
      if(l STREQUAL VERDICT_OPEN)
        set(invd TRUE)
      elseif(invd)
        set(invd FALSE)
      endif()
      continue()
    endif()
    if(NOT invd OR l STREQUAL "")
      continue()
    endif()
    string(REGEX MATCH "^([a-z0-9][a-z0-9-]*): (yes|no|partial) \\(" vm "${l}")
    if(vm STREQUAL "")
      continue()
    endif()
    # One key, one verdict (review H-02). Both readers of this block resolve a key to ONE value --
    # the corpus pin compares membership of `no_keys`, and the joins below take the FIRST match -- so
    # a second line for a key silently overrides the first while the pin still names it. The forms
    # map has its own duplicate guard; the verdict block needs the same one, and the duplicate is
    # refused instead of appended so no count downstream is decided by which line won.
    if("${CMAKE_MATCH_1}" IN_LIST verdict_keys)
      gate_fail(verdict-duplicate "${CMAKE_MATCH_1}")
      continue()
    endif()
    list(APPEND verdict_keys "${CMAKE_MATCH_1}")
    list(APPEND verdict_vals "${CMAKE_MATCH_2}")
  endforeach()
endif()

# ---- the verdict record: its id set, its frozen column, and the three joins (VID-09, W14) ------
# data/sources/verdict.json is the read-disposition record and data/expected/source-verdict-rows.ids
# is its two-column frozen copy ("<slug> <disposition>"). The copy is read by the joins below and is
# not a second source of truth, so (1) its id set is compared to the record's in BOTH directions with
# a distinct token per direction, and (2) its second column is compared to the record's `disposition`
# of the same id -- the phase-21 code review's H-01 lesson, applied before it can be found again.
# An absent or empty record and an absent or empty copy are refused by name, so the equality of two
# empty sets cannot pass as agreement. Both files are read here and not through read_ids, because a
# two-column file cannot be that reader's input (lib.cmake:99 appends whole lines).
# The record is then joined three ways and each join is a refusal, never a note: (3) the CANDIDATE
# join against the closed list already read above into `row_ids`/`row_src` -- one parse of the
# candidate ledger, shared with the id-set and column limbs -- so a verdict about a document the list
# does not hold, or about a different document than the candidate names, is refused; (4) the QUESTION
# join against the committed verdict block, so a key no page answered is refused; and (5) the
# CONTRADICTION join, so a disposition the block's answer cannot support is refused and a `partial`
# is never upgraded to a rule.
set(VREC "data/sources/verdict.json")
set(VROWS "data/expected/source-verdict-rows.ids")
# The second-read instance's row verdicts, read ONCE into a global property (22-02, VID-09). The join
# below asks "is this reader row's verdict `agree`?" once per reference, and a file re-read per
# reference would be one parse per question key. The cache is keyed on nothing else because each
# invocation of this script has one ROOT: the scratch trees are separate processes.
function(vr_reader_verdict out id)
  get_property(isset GLOBAL PROPERTY "VR-READER-VERDICTS" SET)
  if(NOT isset)
    set(ids "")
    set(vers "")
    if(EXISTS "${ROOT}/data/stic/second-reader.json")
      file(READ "${ROOT}/data/stic/second-reader.json" rdoc)
      string(JSON rtyp ERROR_VARIABLE rerr TYPE "${rdoc}")
      if("${rerr}" STREQUAL "NOTFOUND")
        json_type(rt "${rdoc}" rows)
        if(rt STREQUAL "ARRAY")
          string(JSON rn LENGTH "${rdoc}" rows)
          if(rn GREATER 0)
            math(EXPR rlast "${rn} - 1")
            foreach(j RANGE 0 ${rlast})
              string(JSON rrec GET "${rdoc}" rows ${j})
              json_type(jt "${rrec}" id)
              json_type(vt "${rrec}" verdict)
              if(jt STREQUAL "STRING" AND vt STREQUAL "STRING")
                string(JSON rid GET "${rrec}" id)
                string(JSON rv GET "${rrec}" verdict)
                list(APPEND ids "${rid}")
                list(APPEND vers "${rv}")
              endif()
            endforeach()
          endif()
        endif()
      endif()
    endif()
    set_property(GLOBAL PROPERTY "VR-READER-VERDICTS" "${ids}")
    set_property(GLOBAL PROPERTY "VR-READER-VERDICT-VALUES" "${vers}")
  endif()
  get_property(ids GLOBAL PROPERTY "VR-READER-VERDICTS")
  get_property(vers GLOBAL PROPERTY "VR-READER-VERDICT-VALUES")
  set(v "")
  list(FIND ids "${id}" vi)
  if(vi GREATER -1)
    list(GET vers ${vi} v)
  endif()
  set(${out} "${v}" PARENT_SCOPE)
endfunction()

set(v_ids "")
set(v_src "")
set(v_question "")
set(v_disp "")
set(v_second "")
set(verdict_ok TRUE)
if(NOT EXISTS "${ROOT}/${VREC}")
  gate_fail(source-verdict-empty "${VREC}")
  set(verdict_ok FALSE)
else()
  file(SIZE "${ROOT}/${VREC}" vrsz)
  if(vrsz EQUAL 0)
    gate_fail(source-verdict-empty "${VREC} (empty)")
    set(verdict_ok FALSE)
  else()
    file(READ "${ROOT}/${VREC}" vrdoc)
    string(JSON vrt ERROR_VARIABLE vre TYPE "${vrdoc}")
    if(NOT "${vre}" STREQUAL "NOTFOUND")
      gate_fail(source-verdict-empty "${VREC}")
      set(verdict_ok FALSE)
    else()
      json_type(vct "${vrdoc}" verdicts)
      if(NOT vct STREQUAL "ARRAY")
        gate_fail(source-verdict-empty "${VREC}")
        set(verdict_ok FALSE)
      else()
        string(JSON vrn LENGTH "${vrdoc}" verdicts)
        if(vrn GREATER 0)
          math(EXPR vrlast "${vrn} - 1")
          foreach(i RANGE 0 ${vrlast})
            string(JSON vrec GET "${vrdoc}" verdicts ${i})
            json_type(vit "${vrec}" id)
            if(vit STREQUAL "STRING")
              string(JSON vid GET "${vrec}" id)
              list(APPEND v_ids "${vid}")
              foreach(_k src_id question disposition second_read)
                set(_v "")
                json_type(_kt "${vrec}" ${_k})
                if(_kt STREQUAL "STRING")
                  string(JSON _v GET "${vrec}" ${_k})
                endif()
                if(_k STREQUAL "src_id")
                  list(APPEND v_src "${_v}")
                elseif(_k STREQUAL "question")
                  list(APPEND v_question "${_v}")
                elseif(_k STREQUAL "disposition")
                  list(APPEND v_disp "${_v}")
                else()
                  list(APPEND v_second "${_v}")
                endif()
              endforeach()
            endif()
          endforeach()
        endif()
        if(v_ids STREQUAL "")
          gate_fail(source-verdict-empty "${VREC}")
          set(verdict_ok FALSE)
        endif()
      endif()
    endif()
  endif()
endif()
# The frozen copy's two columns, as two parallel lists.
set(vf_slug "")
set(vf_disp "")
if(EXISTS "${ROOT}/${VROWS}")
  file(READ "${ROOT}/${VROWS}" vftxt)
  gate_lines(vflines "${vftxt}")
  foreach(l IN LISTS vflines)
    gate_unprotect(l "${l}")
    string(STRIP "${l}" l)
    if(l STREQUAL "" OR l MATCHES "^#")
      continue()
    endif()
    string(REGEX REPLACE "[ \t]+" ";" f "${l}")
    list(GET f 0 s)
    # One line per slug (review WR-03). The id-set equality below is a set comparison in both
    # directions and the disposition column is resolved with list(FIND), which takes the FIRST match,
    # so a second line for a slug is invisible to every refusal while the stat's numerator and
    # denominator disagree (measured: verdict-ids=9/10, green). The verdict block and the forms map
    # already refuse a duplicate by name; this copy is the third reader with the same rule.
    if("${s}" IN_LIST vf_slug)
      gate_fail(source-verdict-duplicate "${s}")
      continue()
    endif()
    set(sd "")
    list(LENGTH f nf)
    if(nf GREATER 1)
      list(GET f 1 sd)
    endif()
    list(APPEND vf_slug "${s}")
    list(APPEND vf_disp "${sd}")
  endforeach()
endif()
if(vf_slug STREQUAL "")
  gate_fail(source-verdict-empty "${VROWS}")
  set(verdict_ok FALSE)
endif()

# (1) both directions of the id-set equality.
if(verdict_ok)
  foreach(x IN LISTS vf_slug)
    if(NOT "${x}" IN_LIST v_ids)
      gate_fail(source-verdict-id-missing "${x}")
    endif()
  endforeach()
  foreach(x IN LISTS v_ids)
    if(NOT "${x}" IN_LIST vf_slug)
      gate_fail(source-verdict-id-extra "${x}")
    endif()
  endforeach()
endif()

# The disposition vocabulary: ONE source of truth (SECURITY.md F-02, the audit's T-22-03 gap).
# The five words the joins below branch on were written TWICE -- in this file's `if/elseif` chain and
# as `match disposition` in schema/source-verdict.txt -- with nothing tying the two together, so a
# sixth word added to the schema was accepted by every join and skipped all three: measured
# `prints-rule-claimed` on `gi-1980-catalog` over its four `no` keys left `-- sources pass ...
# prints-rule=0` green with the row joined to nothing. The schema no longer lists the words; this list
# is the vocabulary, and a record row outside it is refused by name instead of falling through the
# chain in silence. The words themselves are the five the joins distinguish, which is why the chain
# still names each one: the LIST is the vocabulary, the branches are its semantics.
set(VOCAB_DISP not-read not-printed prints-partial prints-other-part prints-rule)

# (2) the disposition column, and (3)-(5) the three joins, per record row in document order. The
# column equality is symmetric over one id, so editing either file fires it once and neither file is
# trusted over the other. The stat makes a vacuous pass visible: a run that compared no column at all
# prints 0/<n> instead of a denominator that silently vanished.
set(nvcol 0)
list(LENGTH v_ids nvid)
if(nvid GREATER 0)
  math(EXPR vidlast "${nvid} - 1")
  foreach(i RANGE 0 ${vidlast})
    list(GET v_ids ${i} vid)
    list(GET v_src ${i} vsrc)
    list(GET v_question ${i} vq)
    list(GET v_disp ${i} vd)

    # (2) the frozen copy's second column against this row's disposition.
    list(FIND vf_slug "${vid}" fi)
    if(fi GREATER -1)
      list(GET vf_disp ${fi} fdisp)
      if(NOT fdisp STREQUAL vd)
        gate_fail(source-verdict-disposition-mismatch "${vid} (copy ${fdisp}, record ${vd})")
      endif()
      math(EXPR nvcol "${nvcol} + 1")
    endif()

    # (2b) the vocabulary. A word outside the five the joins branch on has no defined join semantics,
    # so the row is refused by name and skipped rather than joined to nothing; the frozen-copy column
    # above has already been compared, so this refusal loses no other check.
    if(NOT "${vd}" IN_LIST VOCAB_DISP)
      gate_fail(source-verdict-disposition-vocab "${vid}")
      continue()
    endif()

    # (3) the candidate join: the row's id must be a slug on the closed list, its `src_id` must be
    # that candidate's own, and its disposition must agree with the candidate's `admissibility` and
    # `read_disposition` (review CR-01), so a verdict about a document the list does not hold, about a
    # different document than the candidate names, or about a document the list CAN read recorded as
    # one it never reached, is refused rather than believed. The last comparison is what closes the
    # free pass: `not-read` skips every join below, so without it an `admissible` +
    # `read-allowed-local-cache` candidate flipped to `not-read` left every limb green at
    # prints-rule=0, and the record silently stopped recording the reading the exit rests on.
    # The row is NOT skipped when its id is off the list: the joins below ask independent questions
    # about the same row, and one overlay must be able to prove several of them at once. Only the
    # `src_id` comparison needs the candidate row, so only that one is skipped.
    list(FIND row_ids "${vid}" ci)
    if(ci LESS 0)
      gate_fail(source-verdict-candidate "${vid} (id not on the closed list)")
    else()
      list(GET row_src ${ci} csid)
      if(NOT vsrc STREQUAL csid)
        gate_fail(source-verdict-candidate "${vid} (src_id ${vsrc}, ledger ${csid})")
      endif()
      # The disposition half of the same join. `read-allowed-local-cache` is the only read
      # disposition a reading row can rest on, and the two states that are not `admissible` cannot be
      # read at all; `not-read` is legal only on a candidate the list cannot read. Both directions are
      # one comparison over one row, refused by one token, so a copy of the record cannot disagree
      # with the list about whether a document was reachable.
      list(GET row_adm ${ci} cadm)
      list(GET row_rd ${ci} crd)
      if(vd STREQUAL "not-read")
        if(cadm STREQUAL "admissible" AND crd STREQUAL "read-allowed-local-cache")
          gate_fail(source-verdict-candidate-disposition "${vid} (not-read on ${cadm} + ${crd})")
        endif()
      elseif(NOT cadm STREQUAL "admissible" OR NOT crd STREQUAL "read-allowed-local-cache")
        gate_fail(source-verdict-candidate-disposition "${vid} (${vd} on ${cadm} + ${crd})")
      endif()
    endif()

    # A `not-read` row answered no question, so it is joined to nothing: there is no key to look up
    # and no answer it could contradict.
    if(vd STREQUAL "not-read")
      continue()
    endif()

    # (4) the question join and (5) the contradiction join, key by key. The `question` field is a
    # comma-joined list with NO space after a comma, so the split is exact.
    string(REPLACE "," ";" qkeys "${vq}")
    foreach(qk IN LISTS qkeys)
      list(FIND verdict_keys "${qk}" qi)
      if(qi LESS 0)
        gate_fail(source-verdict-question "${vid}/${qk}")
        continue()
      endif()
      list(GET verdict_vals ${qi} qv)
      if(vd STREQUAL "not-printed" OR vd STREQUAL "prints-other-part")
        if(NOT qv STREQUAL "no")
          gate_fail(source-verdict-contradicts-record "${vid}/${qk} (${vd} on ${qv})")
        endif()
      elseif(vd STREQUAL "prints-partial")
        if(NOT qv STREQUAL "yes" AND NOT qv STREQUAL "partial")
          gate_fail(source-verdict-contradicts-record "${vid}/${qk} (${vd} on ${qv})")
        endif()
      elseif(vd STREQUAL "prints-rule")
        if(qv STREQUAL "no")
          gate_fail(source-verdict-contradicts-record "${vid}/${qk} (prints-rule on no)")
        elseif(qv STREQUAL "partial")
          gate_fail(source-verdict-partial-upgrade "${vid}/${qk} (prints-rule on partial)")
        endif()
      endif()
    endforeach()
  endforeach()
endif()
# ---- the second-read join (22-02, VID-09, T-22-07 / T-22-08) --------------------------------
# A verdict row that answers a question claims a second read checked it, and this join is what makes
# that claim mechanical rather than declared: (1) every reference resolves to a row id in
# data/stic/second-read-rows.ids, which is the second-read family's OWN one-column inventory -- the
# kind already proves that inventory equals the instance's rows exactly, so one file is the reference
# set and there is no second copy to drift; (2) the number of references equals the number of question
# keys, so four questions checked by one row and one question checked by four rows are both refused;
# (3) a `prints-rule` row's every reference must be `agree`, because a `resolved` reader row is a
# disagreement and a disagreement blocks the rule for THAT field and for no other -- the clause is
# scoped to `prints-rule` rows, so `not-printed`, `prints-partial` and `prints-other-part` rows are not
# examined by it at all. The stat is the join's own arithmetic: a join that stops joining reads 0/8
# instead of printing nothing and looking healthy.
# The frozen 40-word/no-quotation bound belongs to `paraphrase` and is proved on constructed rows by
# 22-01's two paraphrase cases, and the kind refuses a reading row that carries a paraphrase as
# source-verdict-paraphrase; this join adds no second name for it. Every real row carries `-` there
# because a `not-printed` row has nothing to paraphrase.
set(SREAD "data/expected/stic-second-read-rows.ids")
ledger_first_fields(sread_refs "${SREAD}")
set(sr_joined 0)
set(sr_refs 0)
if(nvid GREATER 0)
  foreach(i RANGE 0 ${vidlast})
    list(GET v_ids ${i} vid)
    list(GET v_question ${i} vq)
    list(GET v_disp ${i} vd)
    list(GET v_second ${i} vsr)
    # A `not-read` row answered no question, so it is joined to nothing -- the same rule the question
    # and contradiction joins apply.
    if(vd STREQUAL "not-read")
      continue()
    endif()
    set(qkeys "")
    if(NOT vq STREQUAL "-" AND NOT vq STREQUAL "")
      string(REPLACE "," ";" qkeys "${vq}")
    endif()
    set(srefs "")
    if(NOT vsr STREQUAL "-" AND NOT vsr STREQUAL "")
      string(REPLACE "," ";" srefs "${vsr}")
    endif()
    list(LENGTH qkeys nq)
    list(LENGTH srefs nr)
    # A `-` on a row that is not `not-read` is a reference to nothing, and is refused by the same
    # token an unresolvable reference is: both say the reading row has no check behind it.
    if(nr EQUAL 0)
      gate_fail(source-verdict-second-read-missing "${vid}/-")
    endif()
    foreach(rf IN LISTS srefs)
      math(EXPR sr_refs "${sr_refs} + 1")
      if("${rf}" IN_LIST sread_refs)
        math(EXPR sr_joined "${sr_joined} + 1")
      else()
        gate_fail(source-verdict-second-read-missing "${vid}/${rf}")
      endif()
    endforeach()
    if(NOT nr EQUAL nq)
      gate_fail(source-verdict-second-read-count "${vid}")
    endif()
    if(vd STREQUAL "prints-rule")
      set(pos 0)
      foreach(rf IN LISTS srefs)
        vr_reader_verdict(rv "${rf}")
        if(rv STREQUAL "resolved")
          # The key is taken from the question list at the same position, so the finding names the
          # field the disagreement is about and not the reader row alone.
          set(qk "${rf}")
          if(pos LESS nq)
            list(GET qkeys ${pos} qk)
          endif()
          gate_fail(source-verdict-second-read-disagrees "${vid}/${qk}")
        endif()
        math(EXPR pos "${pos} + 1")
      endforeach()
    endif()
  endforeach()
endif()
gate_stat(verdict-second-read "${sr_joined}/${sr_refs}")
list(LENGTH vf_slug nvfrozen)
gate_stat(verdict-ids "${nvid}/${nvfrozen}")
gate_stat(verdict-columns "${nvcol}/${nvid}")

# ---- the freeze pin -------------------------------------------------------------------------
# One "<path> <sha256>" line per pinned ledger file, recomputed here with cmake -E sha256sum. The
# REQUIRED set is named in this script and never read out of the pin file: a denominator counted by
# the same loop that counts the numerator would read n/n after a deleted pin line and hide the
# shortfall, so the numerator alone moves (1/2). 21-03 widens the set with docs/stic/source-forms.md.
# The security audit (SECURITY.md F-01, F-04) widens it again, with the two POLICY files the ledger
# machine reads as authority inputs: the deciding-tier ceiling (F-01, T-21-03) and the document-class
# vocabulary (F-04, the denominator D-66's bounded negative rests on). Both were outside the pin, so
# appending a tier or deleting a class left every limb green; a pin is only as strong as the set of
# files named here, and this set is named in the script and never read out of the pin file.
# 22-01 (VID-09, W14) widens it to EIGHT with the three files the phase's exit number rests on: the
# verdict record and its frozen copy are the two files `prints-rule` is counted from, and
# data/stic/second-reader.json is the authority input the second-read join refuses a rule on, so
# freezing it here pins that authority before the join exists.
# The phase-22 code review (REVIEW.md WR-01) widens it to NINE with docs/stic/reference-notes.md, the
# page whose `## Page-reading verdict` block three joins machine-read: the corpus pin, the question
# join and the contradiction join. It was outside the pin while 22-01 added two more joins onto it, so
# `backtab-format-printed: partial` -> `yes` with the pin re-taken left every limb green -- and that
# `partial` is exactly the answer the page's own prose cites as moving CR-01/CR-02/STIC-R03 to tier 1.
# The corpus pin covers only the `no` keys, so every non-`no` answer was mutable without a finding.
set(FREEZE "data/expected/source-ledger-freeze.ids")
set(FREEZE_REQUIRED
  "data/sources/candidates.json"
  "data/expected/source-candidates.ids"
  "docs/stic/source-forms.md"
  "data/expected/source-deciding-tiers.ids"
  "data/expected/source-classes.ids"
  "data/sources/verdict.json"
  "data/expected/source-verdict-rows.ids"
  "data/stic/second-reader.json"
  "docs/stic/reference-notes.md")
list(LENGTH FREEZE_REQUIRED nrequired)
set(pin_pairs "")
# A pin file that is absent or carries no line is ONE finding (source-ledger-freeze-missing), so the
# per-path loop below is skipped in that state: reporting every required path as "no pin line" as
# well would name the same defect four times. The stat still prints 0/<required>, so the shortfall
# is visible rather than swallowed.
set(pin_file_ok TRUE)
if(NOT EXISTS "${ROOT}/${FREEZE}")
  gate_fail(source-ledger-freeze-missing "${FREEZE}")
  set(pin_file_ok FALSE)
else()
  file(SIZE "${ROOT}/${FREEZE}" fsz)
  if(fsz EQUAL 0)
    gate_fail(source-ledger-freeze-missing "${FREEZE} (empty)")
    set(pin_file_ok FALSE)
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
      set(pin_file_ok FALSE)
    endif()
  endif()
endif()

set(freeze_matched 0)
if(pin_file_ok)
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
endif()
gate_stat(ledger-freeze "${freeze_matched}/${nrequired}")

# ---- the rights join (W12.1) -----------------------------------------------------------------
# The candidate's slug IS the rights row's name, so the two ledgers join by name and the join is a
# check rather than a convention. Forward: the slug must be an inventory line, the row must exist and
# be clearable, and the row's `source` must be the candidate's own `src_id` (`-` matches only a null
# source). Reverse, because ROADMAP criterion 1 names both directions: a rights row whose `source` is
# a document the closed list owns, while the row's own slug is on no line of that list, is a document
# the ledger can read that the list does not own, and nothing else sees it.
function(ledger_json_field out path key)
  set(v "MISSING")
  if(EXISTS "${path}")
    file(READ "${path}" doc)
    string(JSON t ERROR_VARIABLE e TYPE "${doc}")
    if("${e}" STREQUAL "NOTFOUND" AND t STREQUAL "OBJECT")
      json_type(kt "${doc}" ${key})
      if(kt STREQUAL "STRING")
        string(JSON v GET "${doc}" ${key})
      elseif(kt STREQUAL "NULL")
        set(v "NULL")
      endif()
    endif()
  endif()
  set(${out} "${v}" PARENT_SCOPE)
endfunction()

# The frozen list's three columns, as three parallel lists. A second column of `-` is a candidate
# with no registry row yet, and it matches only a null rights source.
set(fr_slug "")
set(fr_src "")
set(fr_adm "")
if(EXISTS "${ROOT}/${IDS}")
  file(READ "${ROOT}/${IDS}" ftxt)
  gate_lines(flines "${ftxt}")
  foreach(l IN LISTS flines)
    gate_unprotect(l "${l}")
    string(STRIP "${l}" l)
    if(l STREQUAL "" OR l MATCHES "^#")
      continue()
    endif()
    string(REGEX REPLACE "[ \t]+" ";" f "${l}")
    list(GET f 0 s)
    set(sid "")
    set(sadm "")
    list(LENGTH f nf)
    if(nf GREATER 1)
      list(GET f 1 sid)
    endif()
    if(nf GREATER 2)
      list(GET f 2 sadm)
    endif()
    list(APPEND fr_slug "${s}")
    list(APPEND fr_src "${sid}")
    list(APPEND fr_adm "${sadm}")
  endforeach()
endif()

# ---- the frozen list's three columns against the record (review H-01) --------------------------
# The list is a three-column copy of the record, and two other limbs read its second and third
# columns as authority: the rights join's expected source, and the second-read admissibility gate.
# A copy that is compared to nothing is a second source of truth, so each line's `src_id` and
# `admissibility` are compared to the row of the SAME id and a disagreement is refused by name. The
# comparison is a symmetric equality over one id, so editing either file fires it once and neither
# file is trusted over the other; the id SETS are compared above (id-missing / id-extra), which is
# what covers a line or a row with no partner at all. The stat makes a vacuous pass visible: a run
# that compared no column at all prints 0/<n> instead of a denominator that silently vanished.
set(ncol 0)
list(LENGTH fr_slug nfrall)
if(nfrall GREATER 0)
  math(EXPR frall_last "${nfrall} - 1")
  foreach(i RANGE 0 ${frall_last})
    list(GET fr_slug ${i} cslug)
    list(FIND row_ids "${cslug}" ri)
    if(ri LESS 0)
      continue()
    endif()
    list(GET fr_src ${i} lsrc)
    list(GET fr_adm ${i} ladm)
    list(GET row_src ${ri} rsrc)
    list(GET row_adm ${ri} radm)
    if(NOT lsrc STREQUAL rsrc)
      gate_fail(source-ledger-src-mismatch "${cslug} (list ${lsrc}, record ${rsrc})")
    endif()
    if(NOT ladm STREQUAL radm)
      gate_fail(source-ledger-admissibility-mismatch "${cslug} (list ${ladm}, record ${radm})")
    endif()
    math(EXPR ncol "${ncol} + 1")
  endforeach()
endif()
gate_stat(ledger-columns "${ncol}/${nrows}")

ledger_first_fields(rights_ids "data/expected/rights.ids")

# ---- the one classification of data/rights/, consumed by BOTH limbs (W21, F-12) --------------
# The hang is at the READ, not at the glob: `file(GLOB)` lists a planted FIFO and `file(READ)` blocks
# on it (measured: a bound interrupts it with no output at all). So every entry is STATED first --
# `file(SIZE)` is a bare stat and returns 0 on a FIFO without blocking -- and only the zero-size
# candidates (a FIFO, or an empty regular file) reach ONE `sh -c 'test -f'`, which is true only for a
# regular file and follows symlinks (measured identical under sh and dash). A clean tree therefore
# spawns no process at all; a planted tree spawns exactly one.
#
# Both limbs below consume this classification and neither re-globs: the forward limb asks `IN_LIST
# right_readable` instead of `EXISTS` (which is TRUE for a FIFO and so proves nothing), and the
# reverse limb iterates `right_readable`. One glob, one stat pass, one classification, both limbs --
# so a non-regular entry can never be opened by one limb while the other refuses it.
#
# The refusal is a NAME plus a COUNT, never a silent skip: an `n` entry is refused by name on a
# STATUS line (no `FAIL` prefix -- it is informational and it must be emitted before gate_finish, so
# the pass line stays last: pass-line.sh) and counted into `fifo-refused`. The relative path comes
# from file(RELATIVE_PATH), never from a string prefix strip.
# LO-02: a name the line protocol cannot carry is refused BY NAME before anything else reads it.
# `;` is CMake's list separator, so a file named `a;b.json` arrives as TWO list elements, and a
# newline ends a record, so `h<newline>i.json` is emitted as two lines -- measured: the truncated
# first halves were counted readable while the second halves were reported as truncated refusals.
# The name is already destroyed by the time a list exists, so the COUNT is probed by reading the
# directory and a non-zero count is the refusal: one `sh` process, no open of any entry (a name is
# printed, never its contents), so a planted FIFO cannot hang it.
execute_process(
  COMMAND sh -c "n=0; for f in \"$1\"/*.json; do if [ -e \"$f\" ] || [ -L \"$f\" ]; then c=\$(printf '%s' \"\$f\" | wc -l); [ \"\$c\" -eq 0 ] || n=\$((n+1)); case \$f in *';'*) n=\$((n+1));; esac; fi; done; printf '%s' \"\$n\"" sh "${ROOT}/data/rights"
  OUTPUT_VARIABLE _rbadn ERROR_VARIABLE _rbadn_err RESULT_VARIABLE _rbadn_rc)
string(STRIP "${_rbadn}" _rbadn)
if(NOT "${_rbadn_rc}" STREQUAL "0" OR NOT "${_rbadn}" STREQUAL "0")
  if(_rbadn STREQUAL "")
    set(_rbadn "unknown")
  endif()
  gate_fail(source-ledger-fifo-unclassified "data/rights (${_rbadn} entry name(s) the protocol cannot carry)")
endif()
file(GLOB right_entries "${ROOT}/data/rights/*.json")
list(SORT right_entries)
set(right_readable "")
set(right_zero "")
foreach(rp IN LISTS right_entries)
  if(IS_DIRECTORY "${rp}" OR NOT EXISTS "${rp}")
    # A directory or a dangling symlink: `file(SIZE)` is a HARD error for both and aborts the whole
    # limb in `cmake -P` script mode (measured: "file SIZE requested of path that is not readable"),
    # taking every other finding with it. Both are classified BEFORE they are sized and routed to the
    # one classifier below, whose `test -f` is false for each (LO-01). IS_DIRECTORY and EXISTS follow
    # symlinks, so a symlink-to-directory and a symlink-to-nowhere are both caught.
    list(APPEND right_zero "${rp}")
  else()
    file(SIZE "${rp}" _rsz)
    if(_rsz GREATER 0)
      list(APPEND right_readable "${rp}")
    else()
      list(APPEND right_zero "${rp}")
    endif()
  endif()
endforeach()
set(right_refused "")
if(right_zero)
  execute_process(
    COMMAND sh -c "for f; do if test -f \"\$f\"; then printf 'r %s\\n' \"\$f\"; else printf 'n %s\\n' \"\$f\"; fi; done" sh ${right_zero}
    OUTPUT_VARIABLE _rcls ERROR_VARIABLE _rerr RESULT_VARIABLE _rrc)
  # A classifier that fails must never read as "nothing was refused" -- the blank-as-agreement
  # defect in a new place. It is a REFUSAL, not an informational line (LO-03): the old STATUS note
  # was justified by "the refusal stays on source-ledger-rights-not-clearable", which is true only
  # for a CANDIDATE slug. At a rights-only slug a failed classification left the entry neither
  # refused by name nor counted -- fifo-refused=0 and nothing else fired.
  if(NOT "${_rrc}" STREQUAL "0")
    gate_fail(source-ledger-fifo-unclassified "data/rights (sh rc ${_rrc})")
  endif()
  # The protocol's invariant, asserted rather than assumed (LO-02): every entry handed to the
  # classifier must come back as exactly one `r ` or `n ` record. A break is a NAMED finding instead
  # of a misreport -- a truncated path counted readable, or a phantom refused entry.
  list(LENGTH right_zero _nexp)
  set(_nseen 0)
  string(REPLACE "\n" ";" _rlines "${_rcls}")
  foreach(_rl IN LISTS _rlines)
    string(STRIP "${_rl}" _rl)
    if(_rl STREQUAL "")
      continue()
    endif()
    if(NOT (_rl MATCHES "^r " OR _rl MATCHES "^n "))
      gate_fail(source-ledger-fifo-unclassified "data/rights (record '${_rl}' is neither r nor n)")
      continue()
    endif()
    math(EXPR _nseen "${_nseen} + 1")
    string(SUBSTRING "${_rl}" 2 -1 _rpath)
    if(_rl MATCHES "^r ")
      list(APPEND right_readable "${_rpath}")
    else()
      list(APPEND right_refused "${_rpath}")
      # A record can carry a path the classifier did not emit as an absolute one only when the name
      # was split (LO-02); `file(RELATIVE_PATH)` is a hard error for a relative path, and a hard error
      # is exactly the un-named abort this limb is being fixed not to have.
      if(IS_ABSOLUTE "${_rpath}")
        file(RELATIVE_PATH _rrel "${ROOT}" "${_rpath}")
      else()
        set(_rrel "${_rpath}")
      endif()
      message(STATUS "source-ledger-fifo-refused: ${_rrel}")
    endif()
  endforeach()
  if(NOT _nseen EQUAL _nexp)
    gate_fail(source-ledger-fifo-unclassified "data/rights (${_nseen} of ${_nexp} entries classified)")
  endif()
endif()
list(SORT right_readable)
list(LENGTH right_refused _nref)

set(njoined 0)
set(joined_slugs "")
list(LENGTH fr_slug nfr)
if(nfr GREATER 0)
  math(EXPR frlast "${nfr} - 1")
  foreach(i RANGE 0 ${frlast})
    list(GET fr_slug ${i} slug)
    list(GET fr_src ${i} srcid)
    set(ok TRUE)
    if(NOT "${slug}" IN_LIST rights_ids)
      gate_fail(source-ledger-rights-missing "${slug}")
      set(ok FALSE)
    endif()
    set(rowp "data/rights/${slug}.json")
    # The classification, not EXISTS: `if(EXISTS)` is TRUE for a FIFO, so it proves nothing. A
    # candidate slug shadowed by a non-regular entry lands on this registered token (A-25-07); a
    # FIFO at a rights-only slug has no candidate row to shadow and is refused by name and counted
    # above, with no `-not-clearable` line owed.
    if(NOT EXISTS "${ROOT}/${rowp}" OR NOT "${ROOT}/${rowp}" IN_LIST right_readable)
      gate_fail(source-ledger-rights-not-clearable "${slug}")
      set(ok FALSE)
    else()
      ledger_json_field(disp "${ROOT}/${rowp}" disposition)
      if(NOT disp STREQUAL "cleared" AND NOT disp STREQUAL "owner-local-only")
        gate_fail(source-ledger-rights-not-clearable "${slug}")
        set(ok FALSE)
      endif()
      ledger_json_field(rsrc "${ROOT}/${rowp}" source)
      set(want "${srcid}")
      if(want STREQUAL "-" OR want STREQUAL "")
        set(want "NULL")
      endif()
      if(NOT rsrc STREQUAL want)
        gate_fail(source-ledger-rights-source-mismatch "${slug}")
        set(ok FALSE)
      endif()
    endif()
    if(ok)
      math(EXPR njoined "${njoined} + 1")
      list(APPEND joined_slugs "${slug}")
    endif()
  endforeach()
endif()

# The reverse direction. The rows are enumerated from the tree and not from FILELIST, because the
# control overlays plant rows in a copied tree and the question is about the rows that exist there.
set(owned_src "")
foreach(s IN LISTS fr_src)
  if(NOT s STREQUAL "-" AND NOT s STREQUAL "")
    list(APPEND owned_src "${s}")
  endif()
endforeach()
foreach(rp IN LISTS right_readable)
  ledger_json_field(rid "${rp}" id)
  if(rid STREQUAL "MISSING")
    get_filename_component(rbase "${rp}" NAME_WE)
    set(rid "${rbase}")
  endif()
  ledger_json_field(rsrc "${rp}" source)
  if(rsrc STREQUAL "MISSING" OR rsrc STREQUAL "NULL")
    continue()
  endif()
  if(NOT "${rsrc}" IN_LIST owned_src)
    continue()
  endif()
  if(NOT "${rid}" IN_LIST fr_slug)
    gate_fail(source-ledger-rights-orphan "${rid}")
  endif()
endforeach()
gate_stat(rights-joined "${njoined}")
# Beside rights-joined, in a fixed order, and emitted even when nothing was refused (fifo-refused=0),
# so the liveness limb and the refusal count always print on the same line.
gate_stat(fifo-refused "${_nref}")

# ---- the class coverage count (K1's measurement) ----------------------------------------------
# Per class: the candidate rows of that class, and how many of them have a joined rights row. A
# class short of either prints one informational line and the step still passes: a shortfall is kill
# condition K1, a reported terminal state, and a hard refusal here would make the tree red before the
# plan that owns the decision can record it.
set(cand_ids "")
set(cand_class "")
if(EXISTS "${ROOT}/${LEDGER}")
  file(READ "${ROOT}/${LEDGER}" cdoc)
  string(JSON ct ERROR_VARIABLE cerr TYPE "${cdoc}")
  if("${cerr}" STREQUAL "NOTFOUND" AND ct STREQUAL "OBJECT")
    json_type(carr "${cdoc}" candidates)
    if(carr STREQUAL "ARRAY")
      string(JSON cn LENGTH "${cdoc}" candidates)
      if(cn GREATER 0)
        math(EXPR clast "${cn} - 1")
        foreach(i RANGE 0 ${clast})
          string(JSON rec GET "${cdoc}" candidates ${i})
          set(cid "")
          json_type(cit "${rec}" id)
          if(cit STREQUAL "STRING")
            string(JSON cid GET "${rec}" id)
          endif()
          set(ccl "")
          json_type(cclt "${rec}" class)
          if(cclt STREQUAL "STRING")
            string(JSON ccl GET "${rec}" class)
          endif()
          if(NOT cid STREQUAL "")
            list(APPEND cand_ids "${cid}")
            list(APPEND cand_class "${ccl}")
          endif()
        endforeach()
      endif()
    endif()
  endif()
endif()

set(pairs "")
list(LENGTH cand_ids ncid)
if(ncid GREATER 0)
  math(EXPR cidlast "${ncid} - 1")
  foreach(i RANGE 0 ${cidlast})
    list(GET cand_ids ${i} cid)
    list(GET cand_class ${i} ccl)
    list(APPEND pairs "${ccl}|${cid}")
  endforeach()
endif()

set(ncov 0)
set(nclass 0)
foreach(cl IN LISTS classes)
  math(EXPR nclass "${nclass} + 1")
  set(k 0)
  set(j 0)
  foreach(pr IN LISTS pairs)
    string(FIND "${pr}" "|" bar)
    string(SUBSTRING "${pr}" 0 ${bar} pcl)
    math(EXPR b1 "${bar} + 1")
    string(SUBSTRING "${pr}" ${b1} -1 pid)
    if(pcl STREQUAL cl)
      math(EXPR k "${k} + 1")
      if("${pid}" IN_LIST joined_slugs)
        math(EXPR j "${j} + 1")
      endif()
    endif()
  endforeach()
  if(k GREATER 0 AND j GREATER 0)
    math(EXPR ncov "${ncov} + 1")
  else()
    message(STATUS "source-classes-uncovered: ${cl} (candidates=${k} rights=${j})")
  endif()
endforeach()
gate_stat(classes-covered "${ncov}/${nclass}")

# ---- the disposition-word mapping table --------------------------------------------------------
# GUARDRAILS-v0.5 W11.3's seven words survive only as the table in the ledger page, so the table is
# machine-read: a word dropped from it is refused by name, and a pair whose values are outside the
# two closed vocabularies is refused by its word. The block is delimited by its own heading and the
# next heading, the idiom the tree already uses for a frozen block inside prose.
set(VOCAB_PAGE "docs/stic/source-ledger.md")
set(VOCAB_WORDS refused-tier refused-project-own refused-rights not-held held-unread read-partial
  read-decides)
set(VOCAB_ADM admissible inadmissible-rights inadmissible-tier unreachable not-a-document)
set(VOCAB_RD read-allowed-local-cache read-refused not-held)
# Each word's DENOTATION, pinned as "<word>|<admissibility>|<read_disposition>", the second field
# empty for a word the table states as one value (REVIEW L-06, 21-VALIDATION G-05, SECURITY.md F-05).
# Membership in the two vocabularies cannot see a word re-pointed at ANOTHER WORD's legal pair:
# rewriting `read-decides: admissible + read-allowed-local-cache` to `admissible + not-held` left the
# limb green at ledger-vocab=7/7, so the CONTEXT decision's stated purpose -- "so no committed case
# citing an old word is silently re-pointed" -- was not sampled at all. The table lives here and not in
# a file because the seven words are a closed vocabulary this script already names, and a word with no
# line here is refused by name rather than skipped.
set(VOCAB_PAIRS
  "refused-tier|inadmissible-tier|"
  "refused-project-own|not-a-document|"
  "refused-rights|inadmissible-rights|"
  "not-held|unreachable|not-held"
  "held-unread|admissible|not-held"
  "read-partial|admissible|read-allowed-local-cache"
  "read-decides|admissible|read-allowed-local-cache")
set(vocab_seen "")
if(NOT EXISTS "${ROOT}/${VOCAB_PAGE}")
  gate_fail(source-ledger-vocab-missing "${VOCAB_PAGE}")
else()
  file(READ "${ROOT}/${VOCAB_PAGE}" vtxt)
  gate_lines(vlines "${vtxt}")
  set(inblock FALSE)
  foreach(l IN LISTS vlines)
    gate_unprotect(l "${l}")
    string(STRIP "${l}" l)
    if(l MATCHES "^## ")
      if(l STREQUAL "## Disposition words")
        set(inblock TRUE)
      elseif(inblock)
        set(inblock FALSE)
      endif()
      continue()
    endif()
    if(NOT inblock OR l STREQUAL "")
      continue()
    endif()
    if(NOT l MATCHES "^([a-z][a-z-]*): +([a-z][a-z-]*)( +\\+ +([a-z][a-z-]*))?$")
      continue()
    endif()
    set(w "${CMAKE_MATCH_1}")
    set(a "${CMAKE_MATCH_2}")
    set(r "${CMAKE_MATCH_4}")
    if(NOT "${w}" IN_LIST VOCAB_WORDS)
      gate_fail(source-ledger-vocab-pair "${w}")
      continue()
    endif()
    list(APPEND vocab_seen "${w}")
    if(NOT "${a}" IN_LIST VOCAB_ADM)
      gate_fail(source-ledger-vocab-pair "${w}")
      continue()
    endif()
    if(NOT r STREQUAL "" AND NOT "${r}" IN_LIST VOCAB_RD)
      gate_fail(source-ledger-vocab-pair "${w}")
      continue()
    endif()
    # The denotation. A word whose stored pair is legal but is not the pair the table states is refused
    # by its WORD, so a silent re-pointing is a finding and never a moved count.
    set(want_pair "")
    foreach(p IN LISTS VOCAB_PAIRS)
      string(FIND "${p}" "|" b1)
      string(SUBSTRING "${p}" 0 ${b1} pw)
      if(pw STREQUAL w)
        math(EXPR b2 "${b1} + 1")
        string(SUBSTRING "${p}" ${b2} -1 want_pair)
        break()
      endif()
    endforeach()
    if(want_pair STREQUAL "" OR NOT "${a}|${r}" STREQUAL "${want_pair}")
      gate_fail(source-ledger-vocab-denotation "${w}")
      continue()
    endif()
  endforeach()
endif()
set(nvocab 0)
# A missing page is refused once, by name (source-ledger-vocab-missing); reporting all seven words as
# absent from a page that is not there would name that one defect seven more times.
if(EXISTS "${ROOT}/${VOCAB_PAGE}")
  foreach(w IN LISTS VOCAB_WORDS)
    if("${w}" IN_LIST vocab_seen)
      math(EXPR nvocab "${nvocab} + 1")
    else()
      gate_fail(source-ledger-vocab "${w}")
    endif()
  endforeach()
endif()
gate_stat(ledger-vocab "${nvocab}/7")

# ---- the frozen forms block and the `no` corpus (21-03, W11) -----------------------------------
# The forms block is judged under its own grammar, keyed by QUESTION KEY and not by candidate slug:
# the frozen list's floor is five and ten forms over ten keys would collapse onto a candidate's single
# map entry, hiding the loss. Its delimiter is named here, so a heading renamed empties the join and
# is refused by name instead of quietly matching nothing. The verdict block this join reads was
# extracted ONCE near the top of this file, together with the verdict record's own joins.
set(FORMS_PAGE "docs/stic/source-forms.md")
set(CORPUS "data/expected/verdict-corpus.ids")
set(FORMS_OPEN "## Forms")

# The `no` set, which is the corpus. Counted from the extraction and never from the pin.
set(no_keys "")
list(LENGTH verdict_keys nvk)
if(nvk GREATER 0)
  math(EXPR vlast "${nvk} - 1")
  foreach(i RANGE 0 ${vlast})
    list(GET verdict_keys ${i} vk)
    list(GET verdict_vals ${i} vv)
    if(vv STREQUAL "no")
      list(APPEND no_keys "${vk}")
    endif()
  endforeach()
endif()
list(LENGTH no_keys ncorpus)
gate_stat(corpus-no "${ncorpus}")

# The corpus pin, both directions, with a missing pin refused by name.
if(NOT EXISTS "${ROOT}/${CORPUS}")
  gate_fail(verdict-corpus-missing "${CORPUS}")
else()
  ledger_first_fields(pinned "${CORPUS}")
  if(pinned STREQUAL "")
    gate_fail(verdict-corpus-missing "${CORPUS} (no pin line)")
  endif()
  foreach(k IN LISTS pinned)
    if(NOT "${k}" IN_LIST no_keys)
      gate_fail(verdict-corpus-stale "${k}")
    endif()
  endforeach()
  foreach(k IN LISTS no_keys)
    if(NOT "${k}" IN_LIST pinned)
      gate_fail(verdict-corpus-extra "${k}")
    endif()
  endforeach()
endif()

# The forms block: its own grammar, and the question-key map it builds.
set(form_keys "")
set(form_slug "")
set(form_basis "")
set(ledger_sha "")
if(NOT EXISTS "${ROOT}/${FORMS_PAGE}")
  gate_fail(source-form-block-empty "${FORMS_PAGE} (missing)")
else()
  file(READ "${ROOT}/${FORMS_PAGE}" fdtxt)
  gate_lines(fdlines "${fdtxt}")
  set(informs FALSE)
  set(nformlines 0)
  foreach(l IN LISTS fdlines)
    gate_unprotect(l "${l}")
    string(STRIP "${l}" l)
    if(l MATCHES "^## ")
      if(l STREQUAL FORMS_OPEN)
        set(informs TRUE)
      elseif(informs)
        set(informs FALSE)
      endif()
      continue()
    endif()
    if(NOT informs OR l STREQUAL "")
      continue()
    endif()
    if(l MATCHES "^ledger-sha256: ([0-9a-fA-F]+)$")
      set(ledger_sha "${CMAKE_MATCH_1}")
      continue()
    endif()
    # The slug the line carries, taken before any shape judgement so both refusals below can name it.
    set(line_slug "?")
    string(REGEX MATCH "^([a-z0-9][a-z0-9-]*):" bm "${l}")
    if(NOT bm STREQUAL "")
      set(line_slug "${CMAKE_MATCH_1}")
    endif()
    # The page-text guard runs BEFORE the shape rule, and that order is what makes it reachable: a
    # line that satisfies the shape carries exactly seven whitespace-separated tokens, so the 40-word
    # bound and the quotation-mark ban could never fire after it (an earlier order left both dead).
    # A block line too long, or carrying a quotation mark of either kind, is a page-text smell and is
    # refused as one, whatever else is wrong with it.
    string(FIND "${l}" "\"" q1)
    string(FIND "${l}" "'" q2)
    string(REGEX REPLACE "[ \t]+" ";" fwords "${l}")
    list(LENGTH fwords nwords)
    if(q1 GREATER -1 OR q2 GREATER -1 OR nwords GREATER 40)
      gate_fail(source-form-words "${line_slug}")
      continue()
    endif()
    string(REGEX MATCH "^([a-z0-9][a-z0-9-]*): ([a-z0-9][a-z0-9-]*) basis=([a-z][a-z-]*) pages=[0-9][0-9,]* accept=[A-Za-z0-9_-]+ reject=[A-Za-z0-9_-]+$" fm "${l}")
    if(fm STREQUAL "")
      # A block line that is neither the digest nor a form: refused by the slug it does carry, if any.
      gate_fail(source-form-format "${line_slug}")
      continue()
    endif()
    set(fsl "${CMAKE_MATCH_1}")
    set(fkey "${CMAKE_MATCH_2}")
    set(fbas "${CMAKE_MATCH_3}")
    math(EXPR nformlines "${nformlines} + 1")
    if(NOT "${fbas}" MATCHES "^(unread|prints-rule|prints-part|not-printed)$")
      gate_fail(source-form-format "${fsl}")
      continue()
    endif()
    if(NOT "${fsl}" IN_LIST frozen)
      gate_fail(source-form-candidate "${fsl}")
      continue()
    endif()
    if(NOT "${fkey}" IN_LIST verdict_keys)
      gate_fail(source-form-question "${fsl}/${fkey}")
      continue()
    endif()
    if("${fkey}" IN_LIST form_keys)
      gate_fail(source-form-duplicate "${fsl}/${fkey}")
      continue()
    endif()
    list(APPEND form_keys "${fkey}")
    list(APPEND form_slug "${fsl}")
    list(APPEND form_basis "${fbas}")
    # The join: the form's basis against the verdict the block holds for its key.
    list(FIND verdict_keys "${fkey}" vi)
    set(vv "")
    if(vi GREATER -1)
      list(GET verdict_vals ${vi} vv)
    endif()
    if(fbas STREQUAL "prints-rule")
      if(vv STREQUAL "no")
        gate_fail(verdict-contradicts-record "${fsl}/${fkey}")
      elseif(vv STREQUAL "partial")
        gate_fail(verdict-contradicts-partial "${fsl}/${fkey}")
      endif()
    elseif(fbas STREQUAL "prints-part")
      if(vv STREQUAL "no")
        gate_fail(verdict-contradicts-record "${fsl}/${fkey}")
      endif()
    elseif(fbas STREQUAL "not-printed")
      if(vv STREQUAL "yes" OR vv STREQUAL "partial")
        gate_fail(verdict-contradicts-record "${fsl}/${fkey}")
      endif()
    endif()
  endforeach()
  if(nformlines EQUAL 0)
    gate_fail(source-form-block-empty "${FORMS_PAGE}")
  endif()
endif()

# The `ledger-sha256` line: the form set cites the ledger freeze it was registered against. This is
# a different question from the file's own bytes, which the freeze limb above compares and names
# source-ledger-freeze-stale -- one comparison, one name.
# A block that extracted no form at all is refused once, by name (source-form-block-empty): the
# `ledger-sha256` line lives inside that block, so it is absent for the same reason and is not a
# second finding.
if(nformlines EQUAL 0)
  # nothing to compare: the empty block above is the finding
elseif(EXISTS "${ROOT}/${LEDGER}")
  execute_process(COMMAND "${CMAKE_COMMAND}" -E sha256sum "${ROOT}/${LEDGER}"
                  OUTPUT_VARIABLE lhsum ERROR_QUIET RESULT_VARIABLE lhrc)
  if(lhrc EQUAL 0)
    string(STRIP "${lhsum}" lhsum)
    string(REGEX MATCH "^[0-9a-fA-F]+" lhgot "${lhsum}")
    if(ledger_sha STREQUAL "" OR NOT lhgot STREQUAL ledger_sha)
      gate_fail(source-form-not-ancestor "${FORMS_PAGE}")
    endif()
  else()
    gate_fail(source-form-not-ancestor "${FORMS_PAGE}")
  endif()
else()
  gate_fail(source-form-not-ancestor "${FORMS_PAGE}")
endif()
list(LENGTH form_keys nforms)
gate_stat(forms "${nforms}")

gate_finish(sources-ledger)
