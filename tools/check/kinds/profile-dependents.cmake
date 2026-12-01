# SPDX-License-Identifier: MIT
# Hook for kind profile-dependents (plan 25-01, TOOL-12, W18, W18.1, W23; Q1 added by plan 25-02).
# A ledger row is a classification of THIS tree's state and never evidence (W14-prime.2), so the two
# rights refusals below are about what a cell may NOT be, and they landed before any ledger row
# existed: W18.1 requires them to be an ancestor of the first row, proved with
# `git merge-base --is-ancestor`. Plan 25-02 adds Q1 -- the `not-applicable: <reason>` grammar, the
# blank refusal and the consulted count -- in the same hook, because the schema DSL has no negation:
# a `match` regex that accepts the prefix also accepts a blank reason, so a `-format` token would
# prove the wrong half of the rule.
# Failure tokens:
#   profile-dependents-digest: <row>/<column>   a cell holds a token of 64 or more hex characters. The
#     frozen prediction's own `sha256` column is exempt, and the exemption is NAMED here rather than
#     implied: W19.1 pins a prediction by sha256, so that one column is a digest by design and no
#     other cell may carry one (R14: a hash establishes identity, never rights, and a digest in a
#     ledger cell is an owner-observable smuggled in as a machine fact).
#   profile-dependents-owner-observable: <row>  an `observable` cell names a picture, frame or pixel,
#     a .ppm/.wav/.vraw/.ivsn/.ivst artifact, or a path outside the work tree. An owner-observable is
#     not a machine observation and may not stand in for one (W18.1, R14).
#   profile-dependents-empty-evidence: <row>/<column>   a cell whose evidence is absent -- a blank, a
#     whitespace-only string, a bare `not-applicable` token, an empty array or an empty object. A
#     bare token is a blank with decoration: the row says nothing and must not read as agreement
#     (W23). This is why the refusal is here and not a `nonblank`/`match` rule in the schema.
#   profile-dependents-not-applicable: <row>/<column>   a `not-applicable: <reason>` whose reason is
#     not a word of data/expected/profile-applicability.ids. The vocabulary is closed, so an unknown
#     reason is refused BY NAME and a reason with whitespace in it is unknown by construction (the
#     vocabulary is single-word). A cell may not smuggle free text through the exemption (T-25-10).
#   profile-dependents-applies: <row>/<word>   the `applies` cell is not a word of the CLOSED
#     applicability vocabulary (data/expected/profile-applicability.ids, the file the cell cites).
#     The words are read from that file, never from a second hard-coded list, so a word added there
#     is a word here. An unknown word is refused BY NAME: a ledger row that cites a state the
#     vocabulary does not name states nothing (W18, W18.2, T-25-10).
#   profile-dependents-discharge: <row>/<word>   the `discharge` cell is not one of the three stored
#     words of the CLOSED discharge vocabulary (data/expected/profile-discharge.ids). The dead long
#     form `gated` is refused here by name, which is the spelling W22.1 exists to refuse.
#   profile-dependents-consulted: <n> (rows <rows>)   the rows whose cells were examined are fewer
#     than the rows read. The liveness guard: a kind that examined nothing prints `0/0` only when
#     there are no rows at all, so on any tree with rows the comparison is what makes an empty
#     examination a finding rather than a number (W18's consulted-count limb, W23). Every refusal
#     below increments the count BEFORE it returns: a row refused for a digest or an owner-observable
#     WAS examined, so the count reports an examination and never the refusal (LO-05).
#   profile-dependents-reason: <row>/<word>   the REQUIRED `reason` cell (plan 26-01, TOOL-13,
#     W18.2, W23) is blank, or holds neither a word of the CLOSED deferral vocabulary
#     (data/expected/profile-deferral.ids) nor the sentinel `none`. The sentinel is compared
#     literally and is a legal recorded answer, never a blank: a row that deferred nothing says so.
#     A `generator-unread` row carries `reason=none` or nothing at all: the shape
#     `<row>/<word> (inert row)` refuses a reason that names a mechanism on a row whose own evidence
#     says no generator reads the field (26-REVIEW.md M-3).
#   profile-dependents-field: <row>/<field>   the REQUIRED `field` cell is absent, is not a string, or
#     is not the row's own `id`. The column existed and was read by nothing, so a row could classify
#     one field and point at another (26-REVIEW.md L-5, closed by the set limbs below).
#   profile-dependents-field-unknown: <id>   a ledger id that is not a member of
#     data/expected/profile-fields.ids, the profile record's own field paths. A ledger id in no
#     inventory classifies a field the tree does not have (26-REVIEW.md H-2).
#   profile-dependents-class-unjoined: <ledger>/<unknown>   the ledger's id SET is not the profile
#     record's `unknown-default-chosen` id set. The two figures are the SET SIZES, so a same-size
#     substitution still reads as the mismatch it is; the comparison itself is list equality of two
#     sorted sets, never a count (H-2).
#   profile-classes-count-inventory-missing: <path>   the class count pin is absent or holds no row
#     (plan 26-01, T-26-02): an absent pin must never read as agreement.
#   profile-classes-count-missing: <token>            the pin names no such token.
#   profile-classes-count-stale: <token> (printed <p>, expected <e>)   a printed class figure that
#     disagrees with its pin. `classified` is in this compared set exactly like the five class
#     counts, because a printed figure nothing compares is F-05's defect wearing a different token.
#   profile-dependents-partition: <sum>/<rows>        the five class counts do not sum to the pin's
#     `rows`. The denominator is the PIN, never list(LENGTH) (P6), so a ledger that drops a row
#     prints 47/48 and one that prints 47/47 has shrunk its own denominator.
#   profile-dependents-measurable-floor: <measurable>/<floor>   fewer measurable rows than the pin's
#     floor. The floor exists because a ledger that deferred everything must not close its own
#     partition arithmetic.
#   profile-dependents-inert-zero: <n>                a CLOSED ledger with no inert row at all, which
#     makes every later inert scan vacuous. Asserted only when the partition closes.
#   profile-dependents-policy: <row>/<pointer> (shape | no such file | no such line | no refusal
#     call | value <token>)   ONE token with FIVE shapes (plan 26-02, T-26-07), the
#     `source-ledger-freeze-stale` precedent: a `policy-refused` row's `evidence` cell must parse as
#     `<path>:<line> value=<token>`, the cited file must exist, the cited line must exist, the line
#     must PERFORM a refusal (`mm_fail`/`pt_fail`/`st_fail`/`ct_fail`/`st_policy` call) and it must
#     contain the row's value token. A row therefore cannot assert a refusal no line performs.
#     The two guard shapes are why this is a refusal and not a crash: an unguarded `file(READ)` on an
#     absent generator is a CMake FATAL_ERROR and an out-of-range `list(GET)` is the same by another
#     route, so a stand-in would die instead of refusing and would prove nothing (measured).
#   profile-dependents-inert-read: <field>/<file>:<line>   a literal occurrence of an INERT field id
#     in one of the four generators (plan 26-02, T-26-08). This is a TRIPWIRE and not the proof: the
#     proof is the throwaway mutation probe recorded in 26-02-SUMMARY.md, which the gate cannot
#     afford (~42 s local, ~59x this phase's hosted line). The stated residual: a generator that
#     reads an inert field through a PREFIX branch (`elseif(k MATCHES "^<prefix>[.]")`, the
#     `power_on_fill` shape at cmake/IvsMemmapTable.cmake:280-289) reads it while no literal
#     occurrence exists, so the tripwire stays silent -- and the probe is why the class is still
#     right in that case.
#   profile-dependents-inert-source: <basename> (missing)   one of the four generators is absent from
#     the tree being scanned. Refused BY NAME and cached, so it fires once per file: a scan over a
#     missing file is vacuous, and a `file(READ)` FATAL is not a refusal.
# Stats: consulted=<n>/<rows>, the rows whose cells were examined against the rows read; then
#   classified=<n> inert-gated=<n> inert-adjudicated=<n> policy-refused=<n> measurable=<n>
#   deferred=<n> partition=<sum>/<rows> inert-keys=<n> policy-rows=<ok>/<rows> inert-reads=<n>.
#   A STATUS twin `profile-dependents-field-set=<ledger>/<unknown>` carries the set sizes the step
#   splices as `class-join=`; it is a STATUS line and not a gate_stat so the pass line's token set
#   does not move.
#   `policy-rows` prints BESIDE `inert-keys` so a limb that checked nothing cannot read as agreement
#   (the consulted-count idiom, applied to the policy set), and `inert-reads` prints beside
#   `inert-keys` so a scanner that read no file cannot read as zero reads.
#   WHAT `inert-reads` COVERS, stated rather than implied (26-REVIEW.md L-2): it scans FOUR of this
#   tree's seven `cmake/Ivs*Table.cmake` generators -- `IvsMemmapTable`, `IvsPsgTable`, `IvsSticTable`
#   and `IvsCtrlTable` -- because those are the four that take the profile record as parameters and
#   the four the mutation probe re-ran; the other three do not read the record's fields at all. The
#   figure counts HITS, so `inert-reads=0` reads the same whether four files were scanned clean or
#   the scan was skipped; the real guards for that are `inert-keys` (a closed ledger with no inert row
#   is refused) and `profile-dependents-inert-source` (a missing generator is refused by name).
#   The class figures are derived per row from `applies` + `reason` + `discharge` and printed per row
#   as `field=<id> class=<word>`, so a row cannot state a class that contradicts its own evidence
#   (T-26-01). The printed stat is named `inert-keys` because it counts the ledger's own inert ROWS;
#   the refusal that reads it stays profile-dependents-inert-zero -- one name for the figure, one for
#   the rule. When the partition does NOT close, the two closed-only limbs print their skip by name
#   (`inert-keys=not-asserted`, and the step's `class-join=not-asserted`) rather than passing
#   silently: a skipped limb that says so is not a hole.
# The count is printed TWICE on purpose. gate_stat() puts it on the pass line, and the STATUS line
# before gate_finish prints it on a FAILING run too: lib.cmake:35-44 emits the stats only on the pass
# branch, so without the second line the figure is unreachable exactly when it matters (measured).
cmake_minimum_required(VERSION 3.25)

# The applicability vocabulary's words, read ONCE and cached in a GLOBAL property with a `_SET`
# marker, so the `not-applicable: <reason>` limb and the vocabulary limb in profile-vocab.cmake share
# one list and one parse. First field of each non-comment line; read_ids()'s shape without its
# inventory tokens, because a missing vocabulary file must refuse every reason by name rather than
# print a second `-inventory-missing` for a file profile-vocab.cmake already owns.
function(pd_applicability_words out)
  get_property(isset GLOBAL PROPERTY "PD_APPLICABILITY_SET")
  if(NOT isset)
    set(words "")
    set(f "${ROOT}/data/expected/profile-applicability.ids")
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
        list(GET toks 0 w)
        list(APPEND words "${w}")
      endforeach()
    endif()
    set_property(GLOBAL PROPERTY "PD_APPLICABILITY_SET" "${words}")
  endif()
  get_property(words GLOBAL PROPERTY "PD_APPLICABILITY_SET")
  set(${out} "${words}" PARENT_SCOPE)
endfunction()

# The discharge vocabulary's words, read ONCE from the file the `discharge` cell cites and cached
# with a `_SET` marker, exactly like the applicability list above: the vocabulary is the FILE's, so
# this is a loader and not a second hard-coded list.
function(pd_discharge_words out)
  get_property(isset GLOBAL PROPERTY "PD_DISCHARGE_SET")
  if(NOT isset)
    set(words "")
    set(f "${ROOT}/data/expected/profile-discharge.ids")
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
        list(GET toks 0 w)
        list(APPEND words "${w}")
      endforeach()
    endif()
    set_property(GLOBAL PROPERTY "PD_DISCHARGE_SET" "${words}")
  endif()
  get_property(words GLOBAL PROPERTY "PD_DISCHARGE_SET")
  set(${out} "${words}" PARENT_SCOPE)
endfunction()

# The deferral vocabulary's words (plan 26-01), copied exactly from pd_discharge_words: the value
# the `reason` cell may hold comes from the FILE, never from a second hard-coded list.
function(pd_deferral_words out)
  get_property(isset GLOBAL PROPERTY "PD_DEFERRAL_SET")
  if(NOT isset)
    set(words "")
    set(f "${ROOT}/data/expected/profile-deferral.ids")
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
        list(GET toks 0 w)
        list(APPEND words "${w}")
      endforeach()
    endif()
    set_property(GLOBAL PROPERTY "PD_DEFERRAL_SET" "${words}")
  endif()
  get_property(words GLOBAL PROPERTY "PD_DEFERRAL_SET")
  set(${out} "${words}" PARENT_SCOPE)
endfunction()

# The class count pin, read ONCE into the GLOBAL property PD_CLASS_PIN as a "<token>=<n>;..." list
# (the profile-vocab.cmake:150-186 shape). Sets pd_pin_ok FALSE when the file is absent or holds no
# row, and the caller refuses ONCE by name and by its own path (A-25-03's rule, reused).
function(pd_class_pin acc_out ok_out)
  get_property(isset GLOBAL PROPERTY "PD_CLASS_PIN_SET")
  if(NOT isset)
    set(acc "")
    set(ok FALSE)
    set(f "${ROOT}/data/expected/profile-classes-count.ids")
    if(EXISTS "${f}")
      file(READ "${f}" txt)
      gate_lines(lines "${txt}")
      set(n 0)
      foreach(l IN LISTS lines)
        gate_unprotect(l "${l}")
        string(STRIP "${l}" l)
        if(l STREQUAL "" OR l MATCHES "^#")
          continue()
        endif()
        string(REGEX REPLACE "[ \t]+" ";" f2 "${l}")
        list(LENGTH f2 nf)
        if(nf LESS 2)
          continue()
        endif()
        list(GET f2 0 tok)
        list(GET f2 1 val)
        math(EXPR n "${n} + 1")
        list(APPEND acc "${tok}=${val}")
      endforeach()
      if(n GREATER 0)
        set(ok TRUE)
      endif()
    endif()
    set_property(GLOBAL PROPERTY "PD_CLASS_PIN" "${acc}")
    set_property(GLOBAL PROPERTY "PD_CLASS_PIN_OK" "${ok}")
  endif()
  get_property(acc GLOBAL PROPERTY "PD_CLASS_PIN")
  get_property(ok GLOBAL PROPERTY "PD_CLASS_PIN_OK")
  set_property(GLOBAL PROPERTY "PD_CLASS_PIN_SET" TRUE)
  set(${acc_out} "${acc}" PARENT_SCOPE)
  set(${ok_out} "${ok}" PARENT_SCOPE)
endfunction()

# TRUE when <s> holds a token of 64 or more hex characters: the digest shape W18.1 governs.
function(pd_digest_in out s)
  string(REGEX MATCHALL "[0-9a-fA-F]+" pd_toks "${s}")
  set(found FALSE)
  foreach(t IN LISTS pd_toks)
    string(LENGTH "${t}" pd_len)
    if(pd_len GREATER 63)
      set(found TRUE)
      break()
    endif()
  endforeach()
  set(${out} "${found}" PARENT_SCOPE)
endfunction()

# Walk ONE JSON value, recording the FIRST digest found and its path in the GLOBAL property
# PD_DIGEST_DETAIL. Recursive because `json_members` sees the top level only: W18.1 governs ANY cell,
# and a nested object (`{"evidence":{"sha":"a1b2..."}}`), an array element
# (`{"evidence":["a1b2..."]}`) and a KEY NAME (`{"a1b2...":"x"}`) each escaped a top-level-only
# scan (measured on a scratch copy of _good/tree: both rows were counted consulted and no refusal was
# raised). <expr> is the string(JSON) path as a CMake list; <disp> is the human spelling for the
# refusal, so the token names the cell the digest sits in.
function(pd_digest_walk json expr disp)
  get_property(done GLOBAL PROPERTY PD_DIGEST_DETAIL)
  if(NOT done STREQUAL "")
    return()
  endif()
  string(JSON vt TYPE "${json}" ${expr})
  if(vt STREQUAL "OBJECT" OR vt STREQUAL "ARRAY")
    string(JSON nm LENGTH "${json}" ${expr})
    if(nm GREATER 0)
      math(EXPR last "${nm} - 1")
      foreach(i RANGE 0 ${last})
        if(vt STREQUAL "OBJECT")
          string(JSON k MEMBER "${json}" ${expr} ${i})
          pd_digest_in(khit "${k}")
          if(khit)
            set_property(GLOBAL PROPERTY PD_DIGEST_DETAIL "${disp}/${k}")
            return()
          endif()
          pd_digest_walk("${json}" "${expr};${k}" "${disp}/${k}")
        else()
          pd_digest_walk("${json}" "${expr};${i}" "${disp}[${i}]")
        endif()
        get_property(done GLOBAL PROPERTY PD_DIGEST_DETAIL)
        if(NOT done STREQUAL "")
          return()
        endif()
      endforeach()
    endif()
  elseif(vt STREQUAL "STRING")
    string(JSON v GET "${json}" ${expr})
    pd_digest_in(hit "${v}")
    if(hit)
      set_property(GLOBAL PROPERTY PD_DIGEST_DETAIL "${disp}")
    endif()
  endif()
endfunction()

function(hook_record id rec)
  gate_incr(pd-rows)
  # The row's OWN identity, collected here so the set limbs in hook_finish compare the ledger's id SET
  # and never a count (H-2 in 26-REVIEW.md: two same-size sets used to pass every figure). The `field`
  # column is REQUIRED and was read by nothing; it is compared to `id` below, which is the only reason
  # a second copy of the identity is defensible.
  get_property(pd_row_ids GLOBAL PROPERTY PD_ROW_IDS)
  list(APPEND pd_row_ids "${id}")
  set_property(GLOBAL PROPERTY PD_ROW_IDS "${pd_row_ids}")
  # The `field` cell must BE the row's id. A row that names a different field classifies one field and
  # points at another, and the two joins below would compare the wrong one of them.
  json_type(pdt "${rec}" field)
  if(NOT pdt STREQUAL "STRING")
    gate_fail(profile-dependents-field "${id}/<not a string>")
    gate_incr(pd-consulted)
    return()
  endif()
  string(JSON pd_fld GET "${rec}" field)
  string(STRIP "${pd_fld}" pd_fld)
  if(NOT pd_fld STREQUAL id)
    gate_fail(profile-dependents-field "${id}/${pd_fld}")
    gate_incr(pd-consulted)
    return()
  endif()
  # W18.1's first refusal: a digest in any cell but the frozen prediction's own sha256 column. The
  # exemption is positional AND named: only the record's top-level `sha256` member is skipped, and
  # every other cell -- string, number, boolean, nested object, array, or key NAME -- is walked.
  set_property(GLOBAL PROPERTY PD_DIGEST_DETAIL "")
  json_members(pd_cells "${rec}")
  foreach(c IN LISTS pd_cells)
    if(c STREQUAL "sha256")
      continue()
    endif()
    pd_digest_in(key_hit "${c}")
    if(key_hit)
      gate_fail(profile-dependents-digest "${id}/${c}")
      gate_incr(pd-consulted)
      return()
    endif()
    pd_digest_walk("${rec}" "${c}" "${c}")
    get_property(pd_dd GLOBAL PROPERTY PD_DIGEST_DETAIL)
    if(NOT pd_dd STREQUAL "")
      gate_fail(profile-dependents-digest "${id}/${pd_dd}")
      gate_incr(pd-consulted)
      return()
    endif()
  endforeach()
  # W18.1's second refusal: an owner-observable in the `observable` column. The cell is lower-cased
  # before matching, because `Picture`/`Frame`/`Pixel` are ordinary prose capitalisations and the rule
  # is about the WORD, not its spelling. The boundary class is `[^a-z0-9]`: `-` is a separator and not
  # a word character, so a hyphen-joined spelling (`per-frame-hash`) fires too. The consequence is
  # stated rather than discovered: `frames-per-second` in prose FIRES (an observable naming a frame is
  # an owner-observable however it is spelled), so a row about the display rate must name the rate and
  # not the idiom. Path forms: a leading `/`, `~/`, a drive letter (`C:/`), `file:`, or a `..` segment.
  json_type(ot "${rec}" observable)
  if(ot STREQUAL "STRING")
    string(JSON obs GET "${rec}" observable)
    string(TOLOWER "${obs}" obs_l)
    set(pd_owner FALSE)
    if("${obs_l}" MATCHES "(^|[^a-z0-9])(picture|frame|pixel)s?([^a-z0-9]|$)")
      set(pd_owner TRUE)
    elseif("${obs_l}" MATCHES "[.](ppm|wav|vraw|ivsn|ivst)($|[^a-z0-9])")
      set(pd_owner TRUE)
    elseif("${obs_l}" MATCHES "^(/|~/|[a-z]:[/\\\\]|file:)")
      set(pd_owner TRUE)
    elseif("${obs_l}" MATCHES "(^|[/\\\\])[.][.](/|$)")
      set(pd_owner TRUE)
    endif()
    if(pd_owner)
      gate_fail(profile-dependents-owner-observable "${id}")
      gate_incr(pd-consulted)
      return()
    endif()
  endif()
  # Q2/W18. The two classification cells cite CLOSED vocabularies, so an unknown word is refused by
  # name. `enumfrom` cannot do this (it reads ids from a JSON record), and a hard-coded second list
  # would drift from the file the cell cites -- both lists are loaded from those files above.
  string(JSON ap GET "${rec}" applies)
  pd_applicability_words(ap_words)
  if(NOT "${ap}" IN_LIST ap_words)
    gate_fail(profile-dependents-applies "${id}/${ap}")
    gate_incr(pd-consulted)
    return()
  endif()
  string(JSON dch GET "${rec}" discharge)
  pd_discharge_words(dis_words)
  if(NOT "${dch}" IN_LIST dis_words)
    gate_fail(profile-dependents-discharge "${id}/${dch}")
    gate_incr(pd-consulted)
    return()
  endif()
  # The REQUIRED `reason` cell (plan 26-01, W18.2, W23). A blank is a refusal, never agreement, and
  # an unknown word is refused BY NAME from the deferral file. `none` is a legal recorded answer --
  # the sentinel is compared literally, so a row that deferred nothing says so rather than going
  # silent.
  string(JSON rsn GET "${rec}" reason)
  string(STRIP "${rsn}" rsn)
  pd_deferral_words(def_words)
  if(rsn STREQUAL "" OR (NOT "${rsn}" IN_LIST def_words AND NOT rsn STREQUAL "none"))
    gate_fail(profile-dependents-reason "${id}/${rsn}")
    gate_incr(pd-consulted)
    return()
  endif()
  # A `generator-unread` row says NO generator reads the field, so a reason that names a mechanism
  # contradicts the row's own evidence. The derivation below used to DISCARD the cell for that
  # branch, so a row could hold `reason=policy-refused` ("a closed set refuses every alternate
  # value") and still classify `inert-gated` with no pointer required and no count moved -- measured
  # in 26-REVIEW.md M-3. `owner-hard-stop` was the sharpest case: an owner stop silently became "a
  # gate discharges it". Refused here BY NAME, in the derivation's own branch, so the cell is
  # load-bearing rather than decorative. The five inert-gated rows and the one inert-adjudicated row
  # all carry `reason=none`, so this refusal costs no data change.
  if(ap STREQUAL "generator-unread" AND NOT rsn STREQUAL "none")
    gate_fail(profile-dependents-reason "${id}/${rsn} (inert row)")
    gate_incr(pd-consulted)
    return()
  endif()
  # Q1. The `evidence` cell. Absent, NULL, blank, whitespace-only, a bare `not-applicable`, or an
  # empty array/object is a REFUSAL, never agreement: the row says nothing about this tree's state,
  # and a ledger whose silence read as a pass would be the F-05 exploit wearing a vocabulary.
  json_type(et "${rec}" evidence)
  if(et STREQUAL "MISSING" OR et STREQUAL "NULL")
    gate_fail(profile-dependents-empty-evidence "${id}/evidence")
    gate_incr(pd-consulted)
    return()
  endif()
  if(et STREQUAL "ARRAY" OR et STREQUAL "OBJECT")
    string(JSON en LENGTH "${rec}" evidence)
    if(en EQUAL 0)
      gate_fail(profile-dependents-empty-evidence "${id}/evidence")
      gate_incr(pd-consulted)
      return()
    endif()
  endif()
  if(et STREQUAL "STRING")
    string(JSON ev GET "${rec}" evidence)
    string(STRIP "${ev}" ev)
    if(ev STREQUAL "")
      gate_fail(profile-dependents-empty-evidence "${id}/evidence")
      gate_incr(pd-consulted)
      return()
    endif()
    # A bare `not-applicable` is a blank with decoration: the token alone states no state.
    if(ev STREQUAL "not-applicable")
      gate_fail(profile-dependents-empty-evidence "${id}/evidence")
      gate_incr(pd-consulted)
      return()
    endif()
    if(ev MATCHES "^not-applicable:")
      string(REGEX REPLACE "^not-applicable:[ \t]*" "" reason "${ev}")
      string(STRIP "${reason}" reason)
      pd_applicability_words(words)
      if(NOT "${reason}" IN_LIST words)
        gate_fail(profile-dependents-not-applicable "${id}/evidence")
        gate_incr(pd-consulted)
        return()
      endif()
    endif()
  endif()
  # The class is DERIVED here from the three cells already validated above and is never stored
  # (T-26-01): a stored column could contradict its own evidence with every limb green. The table is
  # closed by construction -- five rules, the five words of data/expected/profile-classes.ids -- and
  # a rule that drifted off it would classify a row under a counter nothing pins, which is what the
  # partition comparison in hook_finish turns into a finding rather than a fact.
  if(ap STREQUAL "generator-unread")
    if(dch STREQUAL "review")
      set(cls "inert-adjudicated")
    else()
      set(cls "inert-gated")
    endif()
  elseif(rsn STREQUAL "policy-refused")
    set(cls "policy-refused")
  elseif(rsn STREQUAL "none")
    set(cls "measurable")
  else()
    set(cls "deferred")
  endif()
  gate_incr("pd-class-${cls}")
  gate_incr(pd-classified)
  # The inert rows are COLLECTED here, in the one place the class is derived, so the tripwire in
  # hook_finish scans exactly the rows this hook classified inert and never a second list that could
  # drift from them (plan 26-02).
  if(cls STREQUAL "inert-gated" OR cls STREQUAL "inert-adjudicated")
    get_property(pd_inert_list GLOBAL PROPERTY PD_INERT_FIELDS)
    list(APPEND pd_inert_list "${id}")
    set_property(GLOBAL PROPERTY PD_INERT_FIELDS "${pd_inert_list}")
  endif()
  # The per-row print is the liveness limb a reader checks a stranger's ledger with: one line per row
  # naming the field and the word the two cells imply.
  message(STATUS "field=${id} class=${cls}")
  # ---- the policy pointer limb (plan 26-02, T-26-07) ----
  # Fires only on rows the derivation above called `policy-refused`, so the class and the check can
  # never disagree about which rows owe a pointer.
  if(cls STREQUAL "policy-refused")
    gate_incr(pd-policy-rows)
    string(JSON ev GET "${rec}" evidence)
    string(STRIP "${ev}" ev)
    if(NOT ev MATCHES "^([^:]+):([0-9]+)[ \t]+value=(.+)$")
      gate_fail(profile-dependents-policy "${id}/${ev} (shape)")
      gate_incr(pd-consulted)
      return()
    endif()
    set(pd_path "${CMAKE_MATCH_1}")
    set(pd_line "${CMAKE_MATCH_2}")
    set(pd_tok "${CMAKE_MATCH_3}")
    set(pd_ptr "${pd_path}:${pd_line}")
    # Guarded BEFORE either read can FATAL: a stand-in that crashed would prove nothing.
    if(NOT EXISTS "${ROOT}/${pd_path}")
      gate_fail(profile-dependents-policy "${id}/${pd_ptr} (no such file)")
      gate_incr(pd-consulted)
      return()
    endif()
    file(READ "${ROOT}/${pd_path}" pd_txt)
    gate_lines(pd_lines "${pd_txt}")
    list(LENGTH pd_lines pd_nl)
    if(pd_line LESS 1 OR pd_line GREATER pd_nl)
      gate_fail(profile-dependents-policy "${id}/${pd_ptr} (no such line)")
      gate_incr(pd-consulted)
      return()
    endif()
    math(EXPR pd_idx "${pd_line} - 1")
    list(GET pd_lines ${pd_idx} pd_src)
    if(NOT pd_src MATCHES "(mm_fail|pt_fail|st_fail|ct_fail|st_policy)[ \t]*\\(")
      gate_fail(profile-dependents-policy "${id}/${pd_ptr} (no refusal call)")
      gate_incr(pd-consulted)
      return()
    endif()
    # BOTH halves on the ONE named line (26-REVIEW.md M-4): a refusal call, and the row's exact value
    # token INSIDE it -- either as a quoted literal (`"latch"`, `'held-0'`, the `st_policy(` shape) or
    # as the word the message says the value is not (`is not zero`, `is not 0`). Those are the two
    # spellings all 13 pointers use. A bare substring ANYWHERE on the line was satisfied by unrelated
    # lines for short tokens: measured on the real tree, `psg.clock_phase_ticks` (value `0`) had 17
    # interchangeable lines in its own file and a repoint at
    # `pt_fail("value must be an object {\"polarity\": 0, ...")` still printed `policy-rows=13/13`.
    # The delimited forms leave each row exactly one line, so the line number is bound to the field.
    if(NOT pd_src MATCHES "(mm_fail|pt_fail|st_fail|ct_fail|st_policy)[ \t]*\\([^)]*([\"']${pd_tok}[\"']|is not ${pd_tok}([^A-Za-z0-9_-]|$))")
      gate_fail(profile-dependents-policy "${id}/${pd_ptr} (value ${pd_tok})")
      gate_incr(pd-consulted)
      return()
    endif()
    gate_incr(pd-policy-ok)
  endif()
  # The row reached its evidence cell and states something this hook can name. The increment is also
  # on every refusal path above, so this one covers the success path only (LO-05).
  gate_incr(pd-consulted)
endfunction()

function(hook_finish)
  gate_count(pd_nr pd-rows)
  gate_count(pd_nc pd-consulted)
  gate_stat(consulted "${pd_nc}/${pd_nr}")
  # Printed before gate_finish, so the figure exists on a FAILING run as well as on the pass line.
  message(STATUS "profile-dependents-consulted=${pd_nc}/${pd_nr}")
  if(NOT pd_nc EQUAL pd_nr)
    gate_fail(profile-dependents-consulted "${pd_nc} (rows ${pd_nr})")
  endif()

  # The six class figures, in the order the step's pass line carries them, each a gate_stat read from
  # this kind's OWN counter and each with a STATUS twin: lib.cmake emits the stats on the pass branch
  # only, so without the twin a figure is unreachable exactly when it matters (LO-05).
  gate_count(pd_ncls pd-classified)
  gate_count(pd_ng pd-class-inert-gated)
  gate_count(pd_na pd-class-inert-adjudicated)
  gate_count(pd_np pd-class-policy-refused)
  gate_count(pd_nm pd-class-measurable)
  gate_count(pd_nd pd-class-deferred)
  foreach(pair "classified=${pd_ncls}" "inert-gated=${pd_ng}" "inert-adjudicated=${pd_na}"
                "policy-refused=${pd_np}" "measurable=${pd_nm}" "deferred=${pd_nd}")
    string(FIND "${pair}" "=" eq)
    string(SUBSTRING "${pair}" 0 ${eq} k)
    math(EXPR eq1 "${eq} + 1")
    string(SUBSTRING "${pair}" ${eq1} -1 v)
    gate_stat("${k}" "${v}")
    message(STATUS "profile-dependents-${k}=${v}")
  endforeach()

  # The partition's denominator is the PIN's `rows`, never list(LENGTH) (P6): a ledger that drops a
  # row prints 47/48, and a ledger that prints 47/47 has shrunk its own denominator.
  math(EXPR pd_sum "${pd_ng} + ${pd_na} + ${pd_np} + ${pd_nm} + ${pd_nd}")
  set(pd_closed FALSE)
  pd_class_pin(pd_pin pd_pin_ok)
  if(NOT pd_pin_ok)
    gate_fail(profile-classes-count-inventory-missing "data/expected/profile-classes-count.ids")
    set(pd_rows "0")
    set(pd_floor "")
  else()
    set(pd_rows "")
    set(pd_floor "")
    set(pd_pinvals
      "classified=${pd_ncls}" "inert-gated=${pd_ng}" "inert-adjudicated=${pd_na}"
      "policy-refused=${pd_np}" "measurable=${pd_nm}" "deferred=${pd_nd}")
    foreach(e IN LISTS pd_pin)
      string(FIND "${e}" "=" eq)
      string(SUBSTRING "${e}" 0 ${eq} tok)
      math(EXPR eq1 "${eq} + 1")
      string(SUBSTRING "${e}" ${eq1} -1 want)
      if(tok STREQUAL "rows")
        set(pd_rows "${want}")
      elseif(tok STREQUAL "measurable-floor")
        set(pd_floor "${want}")
      elseif(tok STREQUAL "predicted")
        # Carried and deliberately NOT compared by plan 26-01: the carrier arrives in 26-03 with the
        # comparison, and this pin file's header says so in one sentence.
      else()
        set(pd_have "")
        foreach(pv IN LISTS pd_pinvals)
          string(FIND "${pv}" "=" peq)
          string(SUBSTRING "${pv}" 0 ${peq} ptok)
          if(ptok STREQUAL tok)
            math(EXPR peq1 "${peq} + 1")
            string(SUBSTRING "${pv}" ${peq1} -1 pd_have)
          endif()
        endforeach()
        if(pd_have STREQUAL "")
          gate_fail(profile-classes-count-missing "${tok}")
        elseif(NOT "${pd_have}" STREQUAL "${want}")
          gate_fail(profile-classes-count-stale "${tok} (printed ${pd_have}, expected ${want})")
        endif()
      endif()
    endforeach()
    # A token the pin omits is refused by name, so a deleted line cannot silence a figure.
    # `predicted` is in this list because a DELETED line silenced the comparison the step owns
    # (26-REVIEW.md M-2: `grep -v '^predicted '` left `predicted=29` compared to nothing). A token the
    # pin omits is refused by name, so a deleted line cannot silence a figure.
    foreach(need rows classified inert-gated inert-adjudicated policy-refused measurable
                 deferred predicted measurable-floor)
      set(found FALSE)
      foreach(e IN LISTS pd_pin)
        string(FIND "${e}" "=" eq)
        string(SUBSTRING "${e}" 0 ${eq} tok)
        if(tok STREQUAL need)
          set(found TRUE)
        endif()
      endforeach()
      if(NOT found)
        gate_fail(profile-classes-count-missing "${need}")
      endif()
    endforeach()
  endif()
  if(pd_rows STREQUAL "")
    set(pd_rows "0")
  endif()
  if(NOT "${pd_sum}" STREQUAL "${pd_rows}")
    gate_fail(profile-dependents-partition "${pd_sum}/${pd_rows}")
  else()
    set(pd_closed TRUE)
  endif()
  gate_stat(partition "${pd_sum}/${pd_rows}")
  message(STATUS "profile-dependents-partition=${pd_sum}/${pd_rows}")
  # The measurable floor: a ledger that deferred everything must not close its own arithmetic.
  if(NOT pd_floor STREQUAL "" AND pd_nm LESS pd_floor)
    gate_fail(profile-dependents-measurable-floor "${pd_nm}/${pd_floor}")
  endif()

  # ---- the field SET (H-2 in 26-REVIEW.md) ----------------------------------------------------
  # `partition=48/48` and `class-join=48/48` were COUNT joins: replacing one real ledger id with an id
  # in no inventory -- a field rename whose ledger follow-up was missed, edited in the ledger AND in
  # data/expected/profile-dependents.ids -- kept every figure green (measured: `board_revision` ->
  # `bogus.not_a_field` printed `classified=48 partition=48/48 class-join=48/48` at rc 0). Both joins
  # are SET comparisons here, and the `field` column (required, read by nothing before this) is
  # compared to `id` in hook_record, so the identity is cross-checked rather than duplicated.
  #   (a) membership: every ledger id must be a member of data/expected/profile-fields.ids, the
  #       profile record's own 155 field paths -- refused BY NAME;
  #   (b) equality: the ledger's id set must equal the profile record's `unknown-default-chosen` id
  #       set, the 48 the class claim is about. The figure printed is the two SET SIZES, so a
  #       same-size substitution still reads as the mismatch it is.
  if(pd_closed)
    set(pd_members "")
    if(EXISTS "${ROOT}/data/expected/profile-fields.ids")
      file(READ "${ROOT}/data/expected/profile-fields.ids" pd_ftxt)
      gate_lines(pd_flines "${pd_ftxt}")
      foreach(l IN LISTS pd_flines)
        gate_unprotect(l "${l}")
        string(STRIP "${l}" l)
        if(NOT l STREQUAL "" AND NOT l MATCHES "^#")
          list(APPEND pd_members "${l}")
        endif()
      endforeach()
    endif()
    get_property(pd_ids GLOBAL PROPERTY PD_ROW_IDS)
    if(pd_ids STREQUAL "")
      set(pd_ids "")
    endif()
    # The record's unknown-tagged ids, read from the record itself: a second hand-written inventory
    # would be the very shape this limb exists to replace.
    set(pd_unknown "")
    file(GLOB pd_recs "${ROOT}/data/profiles/*.json")
    foreach(pd_rf IN LISTS pd_recs)
      file(READ "${pd_rf}" pd_rjs)
      string(JSON pd_fobj ERROR_VARIABLE pd_ferr GET "${pd_rjs}" fields)
      if(pd_ferr)
        continue()
      endif()
      json_members(pd_fnames "${pd_fobj}")
      foreach(pd_fn IN LISTS pd_fnames)
        string(JSON pd_tag ERROR_VARIABLE pd_terr GET "${pd_fobj}" "${pd_fn}" tag)
        if(NOT pd_terr AND pd_tag STREQUAL "unknown-default-chosen")
          list(APPEND pd_unknown "${pd_fn}")
        endif()
      endforeach()
    endforeach()
    foreach(pd_i IN LISTS pd_ids)
      list(FIND pd_members "${pd_i}" pd_mi)
      if(pd_mi LESS 0)
        gate_fail(profile-dependents-field-unknown "${pd_i}")
      endif()
    endforeach()
    list(LENGTH pd_ids pd_nids)
    list(LENGTH pd_unknown pd_nunk)
    list(SORT pd_ids)
    list(SORT pd_unknown)
    if(NOT "${pd_ids}" STREQUAL "${pd_unknown}")
      gate_fail(profile-dependents-class-unjoined "${pd_nids}/${pd_nunk}")
    endif()
    # Printed (not a gate_stat) so the pass line's token set does not move: the step reads this line
    # and splices it as `class-join=`, which is where the figure has always been.
    message(STATUS "profile-dependents-field-set=${pd_nids}/${pd_nunk}")
  else()
    message(STATUS "profile-dependents-field-set=not-asserted")
  endif()
  # The two closed-only limbs. `inert-keys` counts the ledger's own inert ROWS and the refusal that
  # reads it stays profile-dependents-inert-zero: one name for the figure, one for the rule. When the
  # partition does not close, the limb prints its skip BY NAME rather than passing silently -- the
  # partition refusal is the finding, and a skipped limb that says so is not a hole.
  if(pd_closed)
    math(EXPR pd_inert "${pd_ng} + ${pd_na}")
    gate_stat(inert-keys "${pd_inert}")
    message(STATUS "profile-dependents-inert-keys=${pd_inert}")
    if(pd_inert EQUAL 0)
      gate_fail(profile-dependents-inert-zero "${pd_inert}")
    endif()
  else()
    gate_stat(inert-keys "not-asserted")
    message(STATUS "profile-dependents-inert-keys=not-asserted")
  endif()

  # The policy pointer limb's own denominator, printed BESIDE `inert-keys`: a limb that resolved no
  # pointer must not read as agreement, and `0/0` is the honest figure for a ledger with no
  # policy-refused row.
  gate_count(pd_pok pd-policy-ok)
  gate_count(pd_prows pd-policy-rows)
  gate_stat(policy-rows "${pd_pok}/${pd_prows}")
  message(STATUS "profile-dependents-policy-rows=${pd_pok}/${pd_prows}")

  # ---- the inert-read tripwire (plan 26-02, T-26-08) ----
  # A TRIPWIRE, not the proof: the proof is the throwaway mutation probe in 26-02-SUMMARY.md. Each of
  # the four generators is read ONCE and cached in a GLOBAL property (its ABSENCE cached too), and
  # each inert row's field id is searched for LITERALLY. The residual is named in the header: a
  # prefix-branch read leaves no literal occurrence and the tripwire stays silent.
  get_property(pd_inert_list GLOBAL PROPERTY PD_INERT_FIELDS)
  set(pd_reads 0)
  if(NOT pd_inert_list STREQUAL "")
    foreach(pd_base Memmap Psg Stic Ctrl)
      get_property(pd_seen GLOBAL PROPERTY "PD_GEN_${pd_base}_SET")
      if(NOT pd_seen)
        set(pd_rel "cmake/Ivs${pd_base}Table.cmake")
        if(EXISTS "${ROOT}/${pd_rel}")
          file(READ "${ROOT}/${pd_rel}" pd_txt)
        else()
          set(pd_txt "")
          gate_fail(profile-dependents-inert-source "Ivs${pd_base}Table.cmake (missing)")
        endif()
        set_property(GLOBAL PROPERTY "PD_GEN_${pd_base}" "${pd_txt}")
        set_property(GLOBAL PROPERTY "PD_GEN_${pd_base}_SET" TRUE)
      endif()
      get_property(pd_txt GLOBAL PROPERTY "PD_GEN_${pd_base}")
      foreach(pd_f IN LISTS pd_inert_list)
        string(FIND "${pd_txt}" "${pd_f}" pd_hit)
        if(pd_hit GREATER -1)
          string(SUBSTRING "${pd_txt}" 0 ${pd_hit} pd_pre)
          string(REGEX MATCHALL "\n" pd_nls "${pd_pre}")
          list(LENGTH pd_nls pd_nnl)
          math(EXPR pd_ln "${pd_nnl} + 1")
          gate_fail(profile-dependents-inert-read "${pd_f}/Ivs${pd_base}Table.cmake:${pd_ln}")
          math(EXPR pd_reads "${pd_reads} + 1")
        endif()
      endforeach()
    endforeach()
  endif()
  gate_stat(inert-reads "${pd_reads}")
  message(STATUS "profile-dependents-inert-reads=${pd_reads}")
endfunction()
