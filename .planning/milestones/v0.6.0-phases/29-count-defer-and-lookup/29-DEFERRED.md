# Phase 29: the 19 fields this tree cannot measure, named

**Written by:** plan 29-02 (EV-10), 2026-11-30.
**Derived at:** `e685c4e4dc318846ceeb26a7cb440d9f238a452a` — this plan's own start commit.
**Tier:** `none` (a classification of this tree, not evidence about the machine).
**Claims:** `claims=29 provisional=28   # no phase of v0.6.0 can mint: no tag moves, no source is read, no handoff resolves`.

This record derives its 19 rows from `data/profile-dependents.json` and the class pin alone. It
**reads nothing** from `data/expected/profile-deferred.ids` — plan 29-01's generated file, written in
the same wave — and cites it by path only. Two independent derivations of one set from one ledger is
deliberate: the close (29-03) compares this record's 19 against the generator's 19, so a row lost
between the two is a finding rather than a transcription error nobody can see.

---

## 1. The two figures, and why they are printed together

**`deferred=0` is the class pin's own count of rows classified `deferred`.** The word is one of the
five in `data/expected/profile-classes.ids`:

    deferred no-prediction-can-be-written-for-the-field-before-the-freeze

Its meaning is a *state of a field at the freeze*: no prediction could be written for it before the
freeze. It is a legal word that **no ledger row cites** — three of the four deferral words in
`data/expected/profile-deferral.ids` are committed with no row citing them, and `deferred` is one.
The figure is read from `data/expected/profile-classes-count.ids` (`deferred 0`), is pinned, and is
compared to the kind's own counter on every gate run.

**`deferred-named=19` is the ledger's own count of the fields this tree cannot measure** — the rows
whose derived class is `policy-refused` or `inert-gated` or `inert-adjudicated`, i.e. every row that
is not `measurable`. It is a **join**, not a restatement: the 19 comes from the ledger's 48 rows, and
the same 19 must equal the class pin's arithmetic `policy-refused 13 + inert-gated 5 +
inert-adjudicated 1`. Two files, one figure — which is what stops it being a count that agrees with
itself.

**The superseded clause, quoted verbatim.** `.planning/ROADMAP.md:447` (Phase 29, success criterion 1)
reads, as rendered:

    1. `deferred-named=<m>` equals Phase 26's `deferred` count, and each row carries its missing

A token that must equal a **constant** cannot fail: `deferred` is `0` by construction, so
`deferred-named=<m>` "equals Phase 26's `deferred` count" would be satisfied by printing `0`, which
is exactly the figure this phase exists to say is not the answer. That is the vacuous-check shape
W19 and `PLAN-LESSONS` 20 refuse — a check that cannot fail proves nothing. The measurement
supersedes the clause, and Task 2 of this plan appends the note that records the supersession **where
the clause lives** (`.planning/ROADMAP.md`), leaving the frozen sentence in place. The same clause
appears in `.planning/REQUIREMENTS.md:26` (EV-10) and is superseded there by the same idiom.

The two figures answer different questions, print adjacent on the profile step's one pass line
(`… measurable=29 deferred=0 deferred-named=19 lookup-rows=48 …`), and neither can be read for the
other. Section 4 proves that by measurement.

---

## 2. The 19, one row each

Columns: **field** — the ledger's own id, in the ledger's own order; **class** — derived by
`tools/check/kinds/profile-dependents.cmake:469-481` (quoted below); **missing mechanism** — the
ledger's own `reason` cell when it is not the sentinel `none` (`policy-refused`, a word of
`data/expected/profile-deferral.ids`), and `generator-unread`, a word of
`data/expected/profile-applicability.ids`, when it is; **reversal key** — the condition under which
the row stops being deferred, named from `data/expected/profile-reversals.ids`; **the ledger cells it
is derived from** — `applies`, `discharge`, `reason`, quoted so the row can be re-checked without
re-running anything.

**No reversal prose is written here.** Each key is stated once, in
`data/expected/profile-reversals.ids`, which `tools/check/profile-retarget.cmake` reads as its key
set; a key that vocabulary does not hold is refused at the gate by name
(`profile-deferred-reversal`). The three meanings, for a reader's convenience only — the file is the
single source:

    policy-refused-gate       a-measurement-that-moves-the-field-reverses-the-closed-sets-refusal
    generator-unread-review   a-measured-mechanism-replaces-the-dated-adjudication
    generator-unread-gate     a-generator-that-reads-the-field-reverses-the-inert-gated-finding

The class derivation, as the kind's own code states it (line references are to the file at this
plan's start commit):

```cmake
  if(ap STREQUAL "generator-unread")      # :469
    if(dch STREQUAL "review")
      set(cls "inert-adjudicated")        # :471
    else()
      set(cls "inert-gated")              # :473
    endif()
  elseif(rsn STREQUAL "policy-refused")
    set(cls "policy-refused")             # :476
  elseif(rsn STREQUAL "none")
    set(cls "measurable")                 # :478
  else()
    set(cls "deferred")                   # :480
  endif()
```

### The table

| field | class | missing mechanism | reversal key | the ledger cells it is derived from |
|---|---|---|---|---|
| `input.port_output_read` | policy-refused | policy-refused | policy-refused-gate | applies=generator-read discharge=gate reason=policy-refused |
| `power_on_fill.gram` | policy-refused | policy-refused | policy-refused-gate | applies=generator-read discharge=gate reason=policy-refused |
| `power_on_fill.psg` | policy-refused | policy-refused | policy-refused-gate | applies=generator-read discharge=gate reason=policy-refused |
| `power_on_fill.ram` | policy-refused | policy-refused | policy-refused-gate | applies=generator-read discharge=gate reason=policy-refused |
| `power_on_fill.stic` | policy-refused | policy-refused | policy-refused-gate | applies=generator-read discharge=gate reason=policy-refused |
| `psg.clock_phase_ticks` | policy-refused | policy-refused | policy-refused-gate | applies=generator-read discharge=gate reason=policy-refused |
| `psg.counter_model` | policy-refused | policy-refused | policy-refused-gate | applies=generator-read discharge=gate reason=policy-refused |
| `psg.mirrors` | policy-refused | policy-refused | policy-refused-gate | applies=generator-read discharge=gate reason=policy-refused |
| `psg.reset` | policy-refused | policy-refused | policy-refused-gate | applies=generator-read discharge=gate reason=policy-refused |
| `stic.access_gating_when_off` | policy-refused | policy-refused | policy-refused-gate | applies=generator-read discharge=gate reason=policy-refused |
| `stic.late_grant` | policy-refused | policy-refused | policy-refused-gate | applies=generator-read discharge=gate reason=policy-refused |
| `video.display_off_fill` | policy-refused | policy-refused | policy-refused-gate | applies=generator-read discharge=gate reason=policy-refused |
| `video.last_card_column_drop` | policy-refused | policy-refused | policy-refused-gate | applies=generator-read discharge=gate reason=policy-refused |
| `aliases` | inert-adjudicated | generator-unread | generator-unread-review | applies=generator-unread discharge=review reason=none evidence=not-applicable: generator-unread |
| `board_revision` | inert-gated | generator-unread | generator-unread-gate | applies=generator-unread discharge=gate reason=none evidence=not-applicable: generator-unread |
| `cartridge.slots` | inert-gated | generator-unread | generator-unread-gate | applies=generator-unread discharge=gate reason=none evidence=not-applicable: generator-unread |
| `cpu.ebci_default` | inert-gated | generator-unread | generator-unread-gate | applies=generator-unread discharge=gate reason=none evidence=not-applicable: generator-unread |
| `reset.flags` | inert-gated | generator-unread | generator-unread-gate | applies=generator-unread discharge=gate reason=none evidence=not-applicable: generator-unread |
| `reset.registers_other` | inert-gated | generator-unread | generator-unread-gate | applies=generator-unread discharge=gate reason=none evidence=not-applicable: generator-unread |

**No cell is blank** (W23). The six `generator-unread` rows carry `reason=none` — a legal recorded
answer, never an absence — and their evidence cell reads `not-applicable: generator-unread`, a word
of the closed three-word applicability vocabulary. The thirteen `policy-refused` rows carry the
`policy-refused` reason, which is shared with the class vocabulary on purpose: one word, two
vocabularies, no second spelling.

**Each row's next owner is its reversal key.** Thirteen wait on a measurement that moves the field
and so reverses a closed set's refusal (`policy-refused-gate`); five wait on a generator that reads
the field (`generator-unread-gate`); one waits on a measured mechanism that replaces its dated
adjudication (`generator-unread-review`). Nothing here is a permanent silence: each key names what
would have to be measured.

**W22 — what discharges each row.** The rows are `review`-discharged: this record is the committed
pointer, dated `2026-11-30`, and each row's reversal key resolves in the committed key file. The
gate half of the same surface is plan 29-01's `profile-deferred-reversal` refusal, which is
registered in `data/expected/important-gates.ids`.

---

## 3. The derivation, printed

Three commands regenerate this whole table. Their output, pasted from the run at this plan's start
commit `e685c4e4`:

**Command A — the class pin, read as a file.**

```sh
awk '!/^#/ && NF' data/expected/profile-classes-count.ids
```

```
rows 48
classified 48
inert-gated 5
inert-adjudicated 1
policy-refused 13
measurable 29
deferred 0
predicted 29
measurable-floor 12
```

**Command B — the ledger's 19, with class, mechanism and key.**

```sh
python3 - <<'PY'
import json, collections
d = json.load(open("data/profile-dependents.json"))["dependents"]
def cls(r):
    if r["applies"] == "generator-unread":
        return "inert-adjudicated" if r["discharge"] == "review" else "inert-gated"
    if r["reason"] == "policy-refused":
        return "policy-refused"
    return "measurable" if r["reason"] == "none" else "deferred"
named = [r for r in d if cls(r) != "measurable"]
print(len(d), len(named), collections.Counter(cls(r) for r in named))
for r in named:
    mech = r["reason"] if r["reason"] != "none" else "generator-unread"
    key = {"policy-refused":"policy-refused-gate","inert-gated":"generator-unread-gate",
           "inert-adjudicated":"generator-unread-review"}[cls(r)]
    print(f"| `{r['id']}` | {cls(r)} | {mech} | {key} |")
PY
```

```
48 19 Counter({'policy-refused': 13, 'inert-gated': 5, 'inert-adjudicated': 1})
| `input.port_output_read` | policy-refused | policy-refused | policy-refused-gate |
| `power_on_fill.gram` | policy-refused | policy-refused | policy-refused-gate |
| `power_on_fill.psg` | policy-refused | policy-refused | policy-refused-gate |
| `power_on_fill.ram` | policy-refused | policy-refused | policy-refused-gate |
| `power_on_fill.stic` | policy-refused | policy-refused | policy-refused-gate |
| `psg.clock_phase_ticks` | policy-refused | policy-refused | policy-refused-gate |
| `psg.counter_model` | policy-refused | policy-refused | policy-refused-gate |
| `psg.mirrors` | policy-refused | policy-refused | policy-refused-gate |
| `psg.reset` | policy-refused | policy-refused | policy-refused-gate |
| `stic.access_gating_when_off` | policy-refused | policy-refused | policy-refused-gate |
| `stic.late_grant` | policy-refused | policy-refused | policy-refused-gate |
| `video.display_off_fill` | policy-refused | policy-refused | policy-refused-gate |
| `video.last_card_column_drop` | policy-refused | policy-refused | policy-refused-gate |
| `aliases` | inert-adjudicated | generator-unread | generator-unread-review |
| `board_revision` | inert-gated | generator-unread | generator-unread-gate |
| `cartridge.slots` | inert-gated | generator-unread | generator-unread-gate |
| `cpu.ebci_default` | inert-gated | generator-unread | generator-unread-gate |
| `reset.flags` | inert-gated | generator-unread | generator-unread-gate |
| `reset.registers_other` | inert-gated | generator-unread | generator-unread-gate |
```

**Command C — the two vocabularies hold the two mechanism words.**

```sh
grep -c '^policy-refused ' data/expected/profile-deferral.ids     # 1
grep -c '^generator-unread ' data/expected/profile-applicability.ids   # 1
```

**The arithmetic agrees.** The class pin's own figures give `13 + 5 + 1 = 19`, and the ledger's own
count gives `19`. The two agree at this commit. Had they disagreed, this record would name which file
moved and would not proceed — a disagreement is a finding, never a number to average. Nothing moved:
`deferred 0` is unmoved, `rows 48` is unmoved, `classified 48` is unmoved.

---

## 4. The proof that the two figures move independently

An argument is not a measurement. This section records a **throwaway run** — not a gate step, not a
committed artifact — that flips one measurable ledger row to `policy-refused` in a scratch copy of
`data/` and shows the ledger's figure move while the class pin's does not.

**The commands, exactly as run at this plan's start commit:**

```sh
T=$(mktemp -d) && cp -R data "$T/data" && python3 - "$T" <<'PY'
import json, sys
t = sys.argv[1]
p = t + "/data/profile-dependents.json"
j = json.load(open(p))
for r in j["dependents"]:
    if r["reason"] == "none" and r["applies"] == "generator-read":
        r["reason"] = "policy-refused"
        r["evidence"] = "cmake/IvsSticTable.cmake:374 value=fetch-at-schedule"
        r["note"] = "scratch flip: this row was measurable and is now policy-refused"
        break
json.dump(j, open(p, "w"), indent=2)
PY
echo "scratch deferred-named=$(python3 -c 'import json;d=json.load(open("'"$T"'/data/profile-dependents.json"))["dependents"];print(sum(1 for r in d if r["reason"]!="none" or r["applies"]=="generator-unread"))')"
echo "real deferred-named=$(python3 -c 'import json;d=json.load(open("data/profile-dependents.json"))["dependents"];print(sum(1 for r in d if r["reason"]!="none" or r["applies"]=="generator-unread"))')"
echo "pin deferred=$(awk '!/^#/ && NF && $1=="deferred"{print $2}' data/expected/profile-classes-count.ids)"
echo "pin arithmetic=$(awk '!/^#/ && NF && $1=="policy-refused"{p=$2} $1=="inert-gated"{g=$2} $1=="inert-adjudicated"{a=$2} END{print p+g+a}' data/expected/profile-classes-count.ids)"
rm -rf "$T"; git status --porcelain
```

**The output, exactly as printed:**

```
scratch deferred-named=20
real deferred-named=19
pin deferred=0
pin arithmetic=19
```

and `git status --porcelain` printed nothing.

**What the run shows.** One row flipped from `none` to `policy-refused` in the scratch ledger moves
`deferred-named` from **19** to **20**. The class pin's `deferred` stays at **0** — it is a different
file, read by a different limb, counting a different thing. The pin's arithmetic (19) is the figure
that must agree with the ledger, and in the scratch tree it no longer would, which is exactly the
`profile-deferred-count-stale: deferred-named (ledger <a>, classes <b>)` refusal plan 29-01
registered. So:

- `deferred=0` and `deferred-named=19` have **different substrates** (the class pin's class counter
  versus the ledger's non-measurable row count);
- one can move while the other holds still;
- therefore neither figure can be read for the other, and the pair printed adjacent is a
  distinction, not a repetition.

**The run was throwaway.** It ran over a `$(mktemp -d)` copy, it is not a gate step, it added no file
to the tree, and `rm -rf "$T"` plus `git status --porcelain` (empty) confirm the tree was left clean.
The numbers above are pasted from the run, not narrated.

---

## 5. What this record does not do

- It **moves no count**: `rows 48`, `classified 48`, `deferred 0`, `measurable 29` and the five class
  counts are all unmoved, and `data/expected/profile-deferred.ids` — 29-01's file — is read by
  nothing here.
- It **touches no gate code and no `data/` file**: it is a `.planning/`-only record.
- It **mints no claim** (W14′, R12) and **flips no requirement**: EV-10 stays `Pending` until the
  close (29-03) owns the traceability row and the exit line.
- It **re-writes no reversal prose**: each condition is stated once, in
  `data/expected/profile-reversals.ids`, and this record names keys.

**Tier ceiling:** `none`. **Claims condition:** `claims=29 provisional=28   # no phase of v0.6.0 can
mint: no tag moves, no source is read, no handoff resolves`.
