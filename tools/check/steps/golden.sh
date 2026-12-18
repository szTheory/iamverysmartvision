#!/bin/sh
# SPDX-License-Identifier: MIT
# Step golden: goldens and the dev versus release judge (RUN-05; D-11, D-19, D-21, A-01; plan
# 04-21). A pure checker: it reads only FILELIST paths under data/ and the results dir that suite
# runner-process filled during c-tests (build/gate/<preset>/runner/<id>.report, plan 04-20), and
# writes nothing outside its temp dir. It never writes a golden: only `ivs-run --update-golden`,
# run by a person, does (docs/runner.md). Results dir: IVS_GATE_DIR (set by tools/gate.sh, and by
# the control runner to its tree's build/gate), else $ROOT/build/gate.
# Goldens: every FILELIST path data/golden/<name>.expect (predicates), .digests (repeatability
# digests) or, since plan 05-10 (D7 decided as D-21), .refpcm (the reference PCM converter's repeatability
# record); any other file there is golden-mismatch (the single-name `.golden` was withdrawn, A-01).
# Rules, per golden:
#   - exactly one `# tier:` naming an id of data/expected/evidence-tiers.ids
#     (golden-header-missing-tier) and exactly one non-empty `# oracle:`
#     (golden-header-missing-oracle);
#   - oracle `self-recorded` needs tier `deterministic-repeatability`, and a .digests golden is
#     always self-recorded (golden-self-recorded-wrong-tier);
#   - exactly one `# scenario: <id>` naming a FILELIST file data/scenarios/<id>.ivss whose id is
#     in data/expected/runner-scenarios.ids; a `# profile:` line, when present, equals the
#     scenario's profile (golden-mismatch); a scenario of class `host-dependent` (column 4) has no
#     golden (golden-host-dependent: the wall watchdog and signals are never golden, D-21); a
#     scenario with `content <role> user` has no golden (golden-user-scenario-tracked);
#   - the dev report build/gate/dev/runner/<id>.report exists (golden-mismatch);
#   - .expect: its `assert` lines equal the scenario's `assert` lines in order, at least one, and
#     its body holds nothing else (golden-expect-drift);
#   - .expect with the header tier playable-guest-progress (plan 07-02, D-24, A-16): the scenario must have the
#     shape of a progress predicate, not a title screen or a hash alone (golden-shape; the detail starts with
#     one keyword): no-input (no `input` line), input-after-bound (the last input tick is not below the last
#     `run-to` bound; the units must correspond: at_tick with ticks, at_cycle with cpu-cycles, else this keyword
#     too), no-progress (no `assert mem` or `assert reg` in a step whose `run-to` bound is above the first input
#     tick), no-frame (no `assert frame`), no-psglog (no `assert psglog`). The rule keys on the tier text of the
#     header, not on the tier inventory; other tiers are not linted.
#   - .digests: one `# domains:` line `cpu=observed mem=observed images=observed
#     instance=observed video=<v> audio=<v> input=<v> psglog=<v>` with v `observed` or `none`
#     (golden-mismatch when missing or malformed); a live domain is observed exactly when its
#     report count (output.video.bytes, output.audio.bytes, input.events, output.psglog.bytes) is
#     a decimal other than 0, the one count-based rule (a delivered but silent audio stream has
#     nonzero bytes and is a real observation of silence; a run with no PSG write has an empty log
#     and psglog=none): an observed domain without content, or a digest line of a domain marked
#     none, is golden-empty-domain-observed (no hash of nothing is a recorded fact), a domain with
#     content marked none is golden-mismatch; the body (lines not starting with `#`) equals the
#     dev report filtered to the golden key list (golden-mismatch); a body line whose key starts
#     `refpcm.`, or an `output.` or `audio.` key outside the allowed list (below), is
#     golden-mismatch with its own message (audio.chain.check and the refpcm.* keys are never
#     written to a golden; video.chain.check is a live key of the video row and is written while video is observed).
# Golden key list (the same list ivs-run --update-golden writes; docs/runner.md): scenario.id,
#   scenario.profile, outcome, outcome.detail, exit.code, slot.*, step.*, cpu.*, input.*,
#   digest.cpu, digest.mem, digest.images, digest.instance, digest.composite,
#   output.video.bytes, output.audio.bytes, and for each observed live domain its keys: video
#   digest.video, output.video.frames, video.geometry, video.row_lines, video.frame.last_tick,
#   video.chain.check (plan 06-12, ivsr 3); audio digest.audio, output.audio.samples, output.audio.changes,
#   audio.sample_ticks; input digest.input; psglog digest.psglog, output.psglog.records,
#   output.psglog.bytes; in report order.
# .refpcm (plan 05-10): its own grammar. Header: `# tier: deterministic-repeatability`, `# oracle:
#   self-recorded`, exactly one `# label: reference conversion v1, converter repeatability only` and one
#   `# scenario: <id>` (the scenario rules above apply: a FILELIST scenario, class deterministic, no
#   `content ... user` line); body: exactly the lines `refpcm.rate` (44100 or 48000), `refpcm.frames` (a
#   decimal) and `refpcm.sha256` (64 lower-case hex digits), in that order, and nothing else: any other key is
#   golden-mismatch. Comparison (plan 05-11, D-21): the scenario must be a line `<id> <rate>` of
#   data/expected/refpcm-scenarios.ids (golden-mismatch otherwise, and a line without a golden is
#   golden-mismatch too), the golden's refpcm.rate equals that rate, and its three body lines equal the
#   refpcm.* lines of build/gate/dev/runner/<id>.refpcm.report AND of the release report written by suite
#   runner-process (a missing report or a differing value is golden-mismatch). The converter is outside the
#   raw-audio evidence path: no digest, claim or gate row depends on a .refpcm golden, and the .refpcm
#   reports are not scenario reports (the dev versus release comparison below skips them).
# User content versus skip (plan 07-10, D-31, T-07-24): over every data/scenarios/*.ivss in FILELIST and every row of
#   the inventory, a scenario with a `content <role> user` line must have column 5 `skip-ok`
#   (golden-user-content-not-skip-ok: it would otherwise be an ordinary test needing an image the gate never has),
#   and a `skip-ok` row must name a scenario with such a line (golden-skip-ok-without-user-content: a skip that
#   hides an ordinary test). A row that is absent from the inventory counts as not skip-ok.
# Dev versus release (Pitfall 11: one ctest run sees one tree): the union of report names in
#   build/gate/dev/runner and build/gate/release/runner; an id absent from the inventory is
#   golden-mismatch; an id of class `host-dependent` is skipped and counted; an id whose column 5 is
#   `release-only` (plan 09-01, D-09, D-09-01) is skipped, because such a scenario runs on the release
#   preset only and has no dev report by construction; every other id needs both reports, byte-equal
#   once the `host.calls` lines are removed (golden-dev-release-diff). The `release-only` stat is
#   derived from the INVENTORY rows, not from the reports found (review WR-03): every row the
#   inventory marks `release-only` must have its release report, so a lost report is that same
#   refusal and the count cannot silently shrink.
#   No dev report at all is golden-mismatch (the producer did not run), never a vacuous pass. A
#   `release-only` id is not counted in host-dependent: the two stats answer different questions.
# Audio non-silence rule (plan 94-02, D-141): every .digests golden whose domains line marks
#   audio=observed is classified by data/expected/audio-sounding.ids or audio-silent.ids, keyed by
#   the golden file basename (not the `# scenario:` header). Both inventories are read with the same
#   FILELIST+existence guard as the tiers file; a missing or empty list, an id in neither or both
#   lists, or a union that does not equal the observed set is golden-mismatch. A sounding golden
#   must show output.audio.peak above 0 (a zero peak is audio-silent-on-sounding) and a silent
#   golden must show output.audio.peak and output.audio.changes at 0 (a nonzero either is
#   audio-sounding-on-silent). output.audio.peak and output.audio.full_scale are read from the
#   report and a missing or non-decimal value is golden-mismatch; full_scale is reported but not
#   guarded, because the summed level reaching 45 is normal for this profile (owner decision,
#   option A). The authored scenario (data/scenarios/<# scenario id>.ivss) is the independent
#   expectation WHERE it carries `assert audio at` lines: a sounding row's lines must carry a
#   nonzero component and a silent row's must carry none (golden-mismatch), with no core or report
#   read for that check. A scenario with no such line (bench-lamp-input and diag-ctrl-psg-pass are
#   the committed sounding examples) has no independent expectation, so its classification rests on
#   the report peak alone; the pass-line stats `audio-acc=none:<n>` (every audio-observed golden
#   whose scenario has no `assert audio at` line) and `audio-acc-none-sounding=<m>` (the sounding
#   subset) make that skip visible rather than silent (review WR-03).
# Tokens: golden-header-missing-tier, golden-header-missing-oracle,
#   golden-self-recorded-wrong-tier, golden-empty-domain-observed, golden-mismatch,
#   golden-expect-drift, golden-dev-release-diff, golden-user-scenario-tracked,
#   golden-host-dependent, golden-shape, golden-user-content-not-skip-ok,
#   golden-skip-ok-without-user-content, audio-silent-on-sounding, audio-sounding-on-silent.
# Stats: goldens=<golden files> reports=<dev reports> host-dependent=<skipped report ids>
#   release-only=<inventory rows whose column 5 is release-only, each required to have its release
#   report> audio-sounding=<ids in data/expected/audio-sounding.ids> audio-silent=<ids in
#   data/expected/audio-silent.ids> audio-acc=none:<audio-observed goldens whose scenario has no
#   `assert audio at` line> audio-acc-none-sounding=<of those, the rows classified sounding>.
LC_ALL=C; export LC_ALL
: "${ROOT:?ROOT is not set}"
: "${CHECK_DIR:?CHECK_DIR is not set}"
: "${FILELIST:?FILELIST is not set}"
tmp=$(mktemp -d "${TMPDIR:-/tmp}/golden.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
find="$tmp/findings"
: > "$find"
bad() { printf '%s %s\n' "$1" "$2" >> "$find"; }

gate=${IVS_GATE_DIR:-$ROOT/build/gate}
inv=data/expected/runner-scenarios.ids
tiers=data/expected/evidence-tiers.ids

# Inventory: `<id> <class>`; six columns, class deterministic or host-dependent.
: > "$tmp/inv"
: > "$tmp/invskip"
if grep -q -x -F -e "$inv" "$FILELIST" && [ -f "$ROOT/$inv" ]; then
  awk -v f="$inv" '
    /^#/ || NF == 0 { next }
    NF != 6 || ($4 != "deterministic" && $4 != "host-dependent") {
      print "BAD " f " line " FNR; next
    }
    { print $1 " " $4 }' "$ROOT/$inv" > "$tmp/inv.raw"
  grep '^BAD ' "$tmp/inv.raw" | while IFS= read -r l; do printf 'golden-mismatch %s\n' "${l#BAD }"; done >> "$find"
  grep -v '^BAD ' "$tmp/inv.raw" | sort -u > "$tmp/inv"
  # `<id> <skip>` (column 5) of the rows that pass the six-column check, for the user-content rule below.
  awk '
    /^#/ || NF == 0 { next }
    NF != 6 || ($4 != "deterministic" && $4 != "host-dependent") { next }
    { print $1 " " $5 }' "$ROOT/$inv" | sort -u > "$tmp/invskip"
else
  bad golden-mismatch "$inv missing"
fi
: > "$tmp/tiers"
if grep -q -x -F -e "$tiers" "$FILELIST" && [ -f "$ROOT/$tiers" ]; then
  awk '/^#/ || NF == 0 { next } { print $1 }' "$ROOT/$tiers" > "$tmp/tiers"
fi
[ -s "$tmp/tiers" ] || bad golden-header-missing-tier "$tiers missing or empty"

# Audio classification inventories (plan 94-02, D-141): one id per non-comment line, keyed by the
# .digests golden basename. Read with the same FILELIST+existence guard as the tiers file.
audio_sound=data/expected/audio-sounding.ids
audio_silent=data/expected/audio-silent.ids
: > "$tmp/audsound"
: > "$tmp/audsilent"
for al in "$audio_sound" "$audio_silent"; do
  : > "$tmp/aud.raw"
  if grep -q -x -F -e "$al" "$FILELIST" && [ -f "$ROOT/$al" ]; then
    awk '/^#/ || NF == 0 { next } { print $1 }' "$ROOT/$al" | sort -u > "$tmp/aud.raw"
  else
    bad golden-mismatch "$al missing"
  fi
  case $al in
    "$audio_sound") cp "$tmp/aud.raw" "$tmp/audsound" ;;
    *) cp "$tmp/aud.raw" "$tmp/audsilent" ;;
  esac
done
in_sound() { grep -q -x -F -e "$1" "$tmp/audsound"; }
in_silent() { grep -q -x -F -e "$1" "$tmp/audsilent"; }

# Reference PCM inventory (plan 05-11): `<id> <rate>` lines.
: > "$tmp/refinv"
refinv=data/expected/refpcm-scenarios.ids
if grep -q -x -F -e "$refinv" "$FILELIST" && [ -f "$ROOT/$refinv" ]; then
  awk -v f="$refinv" '/^#/ || NF == 0 { next } NF != 2 || ($2 != "44100" && $2 != "48000") { print "BAD " f " line " FNR; next } { print $1 " " $2 }' "$ROOT/$refinv" > "$tmp/refinv.raw"
  grep '^BAD ' "$tmp/refinv.raw" | while IFS= read -r l; do printf 'golden-mismatch %s\n' "${l#BAD }"; done >> "$find"
  grep -v '^BAD ' "$tmp/refinv.raw" | sort -u > "$tmp/refinv"
fi

class_of() { awk -v id="$1" '$1 == id { print $2; exit }' "$tmp/inv"; }
# skip_of <id>: column 5 of the inventory row ('' when the id is absent or its row is malformed).
skip_of() { awk -v id="$1" '$1 == id { print $2; exit }' "$tmp/invskip"; }
in_list() { grep -q -x -F -e "$1" "$FILELIST"; }

# The golden key list, applied to a report on stdin; v, a, i and p are 1 for observed live domains
# (video, audio, input, psglog).
filter_report() {
  awk -v v="$1" -v a="$2" -v i="$3" -v p="$4" '
    $1 ~ /^(slot|step|cpu|input)\./ { print; next }
    $1 ~ /^(scenario\.id|scenario\.profile|outcome|outcome\.detail|exit\.code)$/ { print; next }
    $1 ~ /^digest\.(cpu|mem|images|instance|composite)$/ { print; next }
    $1 ~ /^output\.(video|audio)\.bytes$/ { print; next }
    ($1 ~ /^(digest\.video|output\.video\.frames|video\.geometry|video\.row_lines|video\.frame\.last_tick|video\.chain\.check)$/ && v == 1) { print; next }
    ($1 ~ /^(digest\.audio|output\.audio\.samples|output\.audio\.changes|audio\.sample_ticks)$/ && a == 1) { print; next }
    ($1 == "digest.input" && i == 1) { print; next }
    ($1 ~ /^(digest\.psglog|output\.psglog\.records|output\.psglog\.bytes)$/ && p == 1) { print }'
}

# A live count from a report: 1 when the key has a decimal value other than 0.
live_count() {
  awk -v k="$1" '$1 == k { v = $2; n++ } END { print (n == 1 && v ~ /^[0-9]+$/ && v !~ /^0+$/) ? 1 : 0 }' "$2"
}

goldens=0
: > "$tmp/audioobs"
# The independent-expectation coverage (review WR-03): an audio-observed golden whose authored
# scenario carries no `assert audio at` line has no independent expectation, so its classification
# rests on the delivered report's peak alone. That is reported, never silent: acc_none counts every
# such row and acc_none_snd the sounding subset, both on the pass line.
acc_none=0
acc_none_snd=0
grep -E '^data/golden/[^/]+$' "$FILELIST" > "$tmp/goldens" || :
while IFS= read -r g; do
  case $g in
    *.expect) kind=expect ;;
    *.digests) kind=digests ;;
    *.refpcm) kind=refpcm ;;
    *) bad golden-mismatch "$g (not a .expect, .digests or .refpcm golden)"; continue ;;
  esac
  [ -f "$ROOT/$g" ] || { bad golden-mismatch "$g (unreadable)"; continue; }
  goldens=$((goldens + 1))
  # Header: findings as `F <token> <detail>`, values as `V <name> <value>`.
  awk -v g="$g" -v kind="$kind" -v tiers="$tmp/tiers" '
    BEGIN { while ((getline l < tiers) > 0) ok[l] = 1; close(tiers) }
    function trim(x) { sub(/^[ \t]+/, "", x); sub(/[ \t]+$/, "", x); return x }
    /^# tier:/ { nt++; t = trim(substr($0, 8)); next }
    /^# oracle:/ { no++; o = trim(substr($0, 10)); next }
    /^# scenario:/ { ns++; s = trim(substr($0, 12)); next }
    /^# profile:/ { np++; p = trim(substr($0, 11)); next }
    /^# domains:/ { nd++; d = trim(substr($0, 11)); next }
    /^# label:/ { nl++; lb = trim(substr($0, 9)); next }
    END {
      tier_ok = (nt == 1 && (t in ok))
      oracle_ok = (no == 1 && o != "")
      if (!tier_ok) print "F golden-header-missing-tier " g
      if (!oracle_ok) print "F golden-header-missing-oracle " g
      if (tier_ok && oracle_ok && o == "self-recorded" && t != "deterministic-repeatability")
        print "F golden-self-recorded-wrong-tier " g " (oracle self-recorded, tier " t ")"
      if ((kind == "digests" || kind == "refpcm") && oracle_ok && o != "self-recorded")
        print "F golden-self-recorded-wrong-tier " g " (a ." kind " golden is self-recorded, oracle " o ")"
      if (kind == "refpcm" && tier_ok && t != "deterministic-repeatability")
        print "F golden-self-recorded-wrong-tier " g " (a .refpcm golden has tier deterministic-repeatability, tier " t ")"
      if (kind == "refpcm" && (nl != 1 || lb != "reference conversion v1, converter repeatability only"))
        print "F golden-mismatch " g " (label header missing or wrong)"
      if (ns != 1 || s !~ /^[a-z0-9-]+$/) print "F golden-mismatch " g " (scenario header missing or malformed)"
      else print "V scenario " s
      if (np > 1 || (np == 1 && p !~ /^[a-z0-9-]+$/)) print "F golden-mismatch " g " (profile header malformed)"
      else if (np == 1) print "V profile " p
      if (kind == "digests") {
        live = "^cpu=observed mem=observed images=observed instance=observed video=(observed|none) audio=(observed|none) input=(observed|none) psglog=(observed|none)$"
        if (nd != 1 || d !~ live) print "F golden-mismatch " g " (domains header missing or malformed)"
        else {
          split(d, w, " ")
          print "V domains " substr(w[5], 7) " " substr(w[6], 7) " " substr(w[7], 7) " " substr(w[8], 8)
        }
      }
    }' "$ROOT/$g" > "$tmp/head"
  sed -n 's/^F //p' "$tmp/head" >> "$find"
  scn=$(sed -n 's/^V scenario //p' "$tmp/head")
  prof=$(sed -n 's/^V profile //p' "$tmp/head")
  doms=$(sed -n 's/^V domains //p' "$tmp/head")
  [ -n "$scn" ] || continue

  sf=data/scenarios/$scn.ivss
  if ! in_list "$sf" || [ ! -f "$ROOT/$sf" ]; then
    bad golden-mismatch "$g (scenario $sf missing)"
    continue
  fi
  cls=$(class_of "$scn")
  case $cls in
    deterministic) ;;
    host-dependent) bad golden-host-dependent "$g (scenario $scn is host-dependent: never golden)" ;;
    *) bad golden-mismatch "$g (scenario $scn not in $inv)" ;;
  esac
  if awk '$1 == "content" && $3 == "user" { f = 1 } END { exit !f }' "$ROOT/$sf"; then
    bad golden-user-scenario-tracked "$g (scenario $scn has user content)"
  fi
  if [ -n "$prof" ]; then
    sprof=$(awk '$1 == "profile" { print $2; exit }' "$ROOT/$sf")
    [ "$prof" = "$sprof" ] || bad golden-mismatch "$g (profile $prof, scenario profile $sprof)"
  fi

  if [ "$kind" = expect ]; then
    awk '$1 == "assert" { $1 = $1; print }' "$ROOT/$sf" > "$tmp/want"
    awk '/^#/ || NF == 0 { next } $1 == "assert" { $1 = $1; print; next } { print "STRAY " $0 }' \
      "$ROOT/$g" > "$tmp/have"
    if [ ! -s "$tmp/want" ] || ! cmp -s "$tmp/want" "$tmp/have"; then
      bad golden-expect-drift "$g (assert lines differ from $sf)"
    fi
    tier_h=$(awk '/^# tier:/ { sub(/^# tier:[ \t]*/, ""); sub(/[ \t]+$/, ""); print; exit }' "$ROOT/$g")
    if [ "$tier_h" = playable-guest-progress ]; then
      awk -v g="$g" -v sf="$sf" '
        function emit(kw, why) { print kw " " g " (scenario " sf ": " why ")" }
        $1 == "input" {
          if ($2 ~ /^at_tick=[0-9]+$/) { u = "ticks"; v = substr($2, 9) + 0 }
          else if ($2 ~ /^at_cycle=[0-9]+$/) { u = "cpu-cycles"; v = substr($2, 10) + 0 }
          else next
          if (nin == 0) { iu = u; first = v; last = v }
          else { if (u != iu) mixed = 1; if (v < first) first = v; if (v > last) last = v }
          nin++; next
        }
        $1 == "run-to" {
          nstep++; bound[nstep] = $2 + 0
          if (nstep == 1) su = $3; else if ($3 != su) mixed = 1
          next
        }
        $1 == "assert" {
          if (nstep > 0 && ($2 == "mem" || $2 == "reg")) prog[nstep] = 1
          if ($2 == "frame") fr = 1
          if ($2 == "psglog") pl = 1
        }
        END {
          if (nin == 0) emit("no-input", "no input line")
          else {
            ok = (!mixed && nstep > 0 && ((iu == "ticks" && su == "ticks") || (iu == "cpu-cycles" && su == "cpu-cycles")))
            if (!ok) emit("input-after-bound", "the input and run-to units do not correspond, so the last input tick is not shown below the last bound")
            else if (last >= bound[nstep]) emit("input-after-bound", "the last input " last " is not below the last run-to bound " bound[nstep])
            else {
              got = 0
              for (i = 1; i <= nstep; i++) if (bound[i] > first && prog[i]) got = 1
              if (!got) emit("no-progress", "no assert mem or assert reg in a step that ends after the first input " first)
            }
          }
          if (!fr) emit("no-frame", "no assert frame")
          if (!pl) emit("no-psglog", "no assert psglog")
        }' "$ROOT/$sf" | while IFS= read -r shape_line; do bad golden-shape "$shape_line"; done
    fi
  fi

  if [ "$kind" = refpcm ]; then
    # Body grammar: exactly refpcm.rate, refpcm.frames, refpcm.sha256 in that order and nothing else.
    awk -v g="$g" '
      /^#/ { next }
      NF == 0 { next }
      { n++; k = $1
        if ($1 !~ /^refpcm\./) { print "golden-mismatch " g " (body key " $1 " is not a refpcm key)"; next }
        if (n == 1 && !($1 == "refpcm.rate" && NF == 2 && ($2 == "44100" || $2 == "48000"))) bad1 = 1
        if (n == 2 && !($1 == "refpcm.frames" && NF == 2 && $2 ~ /^[0-9]+$/)) bad2 = 1
        if (n == 3 && !($1 == "refpcm.sha256" && NF == 2 && $2 ~ /^[0-9a-f]+$/ && length($2) == 64)) bad3 = 1
      }
      END {
        if (n != 3 || bad1 || bad2 || bad3)
          print "golden-mismatch " g " (body must be refpcm.rate 44100|48000, refpcm.frames <n>, refpcm.sha256 <64 hex>)"
      }' "$ROOT/$g" > "$tmp/refgram"
    cat "$tmp/refgram" >> "$find"
    # The comparison with the runner's reports runs only on a golden whose grammar held.
    if [ ! -s "$tmp/refgram" ]; then
      ra=$(awk -v s="$scn" '$1 == s { print $2; exit }' "$tmp/refinv")
      if [ -z "$ra" ]; then
        bad golden-mismatch "$g (scenario $scn is not in data/expected/refpcm-scenarios.ids)"
      else
        awk '!/^#/ && NF' "$ROOT/$g" > "$tmp/refgold"
        [ "$(sed -n 's/^refpcm\.rate //p' "$tmp/refgold")" = "$ra" ] \
          || bad golden-mismatch "$g (refpcm.rate differs from the inventory rate $ra)"
        for pr in dev release; do
          rr="$gate/$pr/runner/$scn.refpcm.report"
          if [ ! -f "$rr" ]; then
            bad golden-mismatch "$g (no $pr report build/gate/$pr/runner/$scn.refpcm.report)"
            continue
          fi
          awk '$1 ~ /^refpcm\./' "$rr" > "$tmp/refrep"
          cmp -s "$tmp/refgold" "$tmp/refrep" \
            || bad golden-mismatch "$g (body differs from the $pr refpcm report)"
        done
      fi
    fi
    continue
  fi
  rep="$gate/dev/runner/$scn.report"
  if [ ! -f "$rep" ]; then
    bad golden-mismatch "$g (no report build/gate/dev/runner/$scn.report)"
    continue
  fi
  [ "$kind" = digests ] || continue
  [ -n "$doms" ] || continue
  # shellcheck disable=SC2086
  set -- $doms
  hv=$1 ha=$2 hi=$3 hp=$4
  lv=$(live_count output.video.bytes "$rep")
  la=$(live_count output.audio.bytes "$rep")
  li=$(live_count input.events "$rep")
  lp=$(live_count output.psglog.bytes "$rep")
  # Keys no golden may hold: the refpcm.* keys, and an output. or audio. key outside the list.
  awk -v g="$g" '
    /^#/ { next }
    $1 ~ /^refpcm\./ { print "golden-mismatch " g " (refpcm key " $1 " in a .digests golden)"; next }
    $1 ~ /^(output|audio|video)\./ && $1 !~ /^(output\.video\.bytes|output\.video\.frames|output\.audio\.bytes|output\.audio\.samples|output\.audio\.changes|output\.psglog\.records|output\.psglog\.bytes|audio\.sample_ticks|video\.geometry|video\.row_lines|video\.frame\.last_tick|video\.chain\.check)$/ {
      print "golden-mismatch " g " (output key " $1 " is not in the golden key list)" }' "$ROOT/$g" >> "$find"
  for d in video:$hv:$lv audio:$ha:$la input:$hi:$li psglog:$hp:$lp; do
    name=${d%%:*}; rest=${d#*:}; mark=${rest%%:*}; have=${rest#*:}
    if [ "$mark" = observed ] && [ "$have" -eq 0 ]; then
      bad golden-empty-domain-observed "$g ($name marked observed, the report has no $name content)"
    fi
    if [ "$mark" = none ] && grep -q "^digest\.$name " "$ROOT/$g"; then
      bad golden-empty-domain-observed "$g (digest.$name recorded for a domain marked none)"
    fi
    if [ "$mark" = none ] && [ "$have" -eq 1 ]; then
      bad golden-mismatch "$g ($name has content but is marked none)"
    fi
  done
  # Audio non-silence rule (plan 94-02, D-141): only an audio-observed golden is classified.
  if [ "$la" -eq 1 ]; then
    gid=${g#data/golden/}; gid=${gid%.digests}
    printf '%s\n' "$gid" >> "$tmp/audioobs"
    peak=$(awk '$1 == "output.audio.peak" { print $2; exit }' "$rep")
    fscale=$(awk '$1 == "output.audio.full_scale" { print $2; exit }' "$rep")
    pk_bad=0
    case $peak in ''|*[!0-9]*) bad golden-mismatch "$g (output.audio.peak missing or not a decimal)"; pk_bad=1 ;; esac
    case $fscale in
      ''|*[!0-9]*) bad golden-mismatch "$g (output.audio.full_scale missing or not a decimal)" ;;
    esac
    snd=0 sil=0
    in_sound "$gid" && snd=1
    in_silent "$gid" && sil=1
    if [ "$snd" -eq 0 ] && [ "$sil" -eq 0 ]; then
      bad golden-mismatch "$g ($gid is in neither $audio_sound nor $audio_silent)"
    elif [ "$snd" -eq 1 ] && [ "$sil" -eq 1 ]; then
      bad golden-mismatch "$g ($gid is in both $audio_sound and $audio_silent)"
    elif [ "$pk_bad" -eq 0 ]; then
      if [ "$snd" -eq 1 ] && [ "$peak" -eq 0 ]; then
        bad audio-silent-on-sounding "$g ($gid is sounding but output.audio.peak is 0)"
      fi
      if [ "$sil" -eq 1 ]; then
        chg=$(awk '$1 == "output.audio.changes" { print $2; exit }' "$rep")
        case $chg in ''|*[!0-9]*) chg=1 ;; esac
        if [ "$peak" -gt 0 ]; then
          bad audio-sounding-on-silent "$g ($gid is silent but output.audio.peak is $peak)"
        elif [ "$chg" -gt 0 ]; then
          bad audio-sounding-on-silent "$g ($gid is silent but output.audio.changes is $chg)"
        fi
      fi
    fi
    # Independent expectation: the authored scenario, never the core or a report.
    acc=$(awk '
      $1 == "assert" && $2 == "audio" && $3 == "at" {
        found = 1
        for (i = 4; i <= NF; i++) {
          if ($i ~ /^[ABC]=[0-9]+$/ && substr($i, 3) + 0 > 0) nz = 1
        }
      }
      END { if (!found) print "none"; else print (nz ? "nonzero" : "zero") }' "$ROOT/$sf")
    case $acc in
      none)
        acc_none=$((acc_none + 1))
        if [ "$snd" -eq 1 ]; then acc_none_snd=$((acc_none_snd + 1)); fi
        ;;
      zero) [ "$snd" -eq 1 ] && bad golden-mismatch "$g (classified sounding, but $sf has no nonzero audio assert component)" ;;
      nonzero) [ "$sil" -eq 1 ] && bad golden-mismatch "$g (classified silent, but $sf has a nonzero audio assert component)" ;;
    esac
  fi
  filter_report "$lv" "$la" "$li" "$lp" < "$rep" > "$tmp/want"
  awk '/^#/ { next } { print }' "$ROOT/$g" > "$tmp/have"
  cmp -s "$tmp/want" "$tmp/have" || bad golden-mismatch "$g (body differs from build/gate/dev/runner/$scn.report)"
done < "$tmp/goldens"

# The two inventories must classify exactly the audio-observed set: non-empty, disjoint, and with a
# union equal to the ids collected in the loop above (plan 94-02, D-141, T-94-03).
sort -u "$tmp/audioobs" -o "$tmp/audioobs"
[ -s "$tmp/audsound" ] || bad golden-mismatch "$audio_sound missing or empty"
[ -s "$tmp/audsilent" ] || bad golden-mismatch "$audio_silent missing or empty"
while IFS= read -r id; do
  [ -n "$id" ] || continue
  in_silent "$id" && bad golden-mismatch "$id (in both $audio_sound and $audio_silent)"
  grep -q -x -F -e "$id" "$tmp/audioobs" || bad golden-mismatch "$id (in $audio_sound but no audio-observed golden)"
done < "$tmp/audsound"
while IFS= read -r id; do
  [ -n "$id" ] || continue
  grep -q -x -F -e "$id" "$tmp/audioobs" || bad golden-mismatch "$id (in $audio_silent but no audio-observed golden)"
done < "$tmp/audsilent"
while IFS= read -r id; do
  [ -n "$id" ] || continue
  in_sound "$id" || in_silent "$id" || bad golden-mismatch "$id (audio-observed but in neither $audio_sound nor $audio_silent)"
done < "$tmp/audioobs"

# User-content consistency (plan 07-10, D-31, T-07-24): a scenario with a `content <role> user` line needs an
# operator image the gate never has, so its inventory row must be `skip-ok` (column 5), and every `skip-ok` row
# must name a scenario with such a line. Both directions, over every FILELIST scenario and every inventory row.
: > "$tmp/useroc"
grep -E '^data/scenarios/[^/]+[.]ivss$' "$FILELIST" | while IFS= read -r sf; do
  [ -f "$ROOT/$sf" ] || continue
  sid=${sf#data/scenarios/}; sid=${sid%.ivss}
  if awk '$1 == "content" && $3 == "user" { f = 1 } END { exit !f }' "$ROOT/$sf"; then
    printf '%s\n' "$sid" >> "$tmp/useroc"
  fi
done
sort -u "$tmp/useroc" -o "$tmp/useroc"
while IFS= read -r sid; do
  [ -n "$sid" ] || continue
  sk=$(awk -v id="$sid" '$1 == id { print $2; exit }' "$tmp/invskip")
  [ "$sk" = skip-ok ] \
    || bad golden-user-content-not-skip-ok "$sid (data/scenarios/$sid.ivss has a content ... user line, its row in $inv has column 5 '${sk:-absent}', not skip-ok)"
done < "$tmp/useroc"
while read -r sid sk; do
  [ "$sk" = skip-ok ] || continue
  grep -q -x -F -e "$sid" "$tmp/useroc" \
    || bad golden-skip-ok-without-user-content "$sid (its row in $inv is skip-ok, data/scenarios/$sid.ivss has no content ... user line)"
done < "$tmp/invskip"

# Every reference PCM inventory line has its golden (plan 05-11).
while read -r rid rrate; do
  [ -n "$rid" ] || continue
  in_list "data/golden/$rid.refpcm" || bad golden-mismatch "data/golden/$rid.refpcm (listed in $refinv, no golden)"
done < "$tmp/refinv"

# Dev versus release.
: > "$tmp/ids"
reports=0
for p in dev release; do
  for f in "$gate/$p/runner/"*.report; do
    [ -f "$f" ] || continue
    n=${f##*/}
    # The reports of the --audio-wav runs (plan 05-11) are compared with their .refpcm golden above.
    case $n in *.refpcm.report) continue ;; esac
    [ "$p" = dev ] && reports=$((reports + 1))
    printf '%s\n' "${n%.report}" >> "$tmp/ids"
  done
done
sort -u "$tmp/ids" -o "$tmp/ids"
[ "$reports" -gt 0 ] || bad golden-mismatch "no report in build/gate/dev/runner (suite runner-process did not run)"
hostdep=0
while IFS= read -r id; do
  cls=$(class_of "$id")
  case $cls in
    host-dependent) hostdep=$((hostdep + 1)); continue ;;
    deterministic) ;;
    *) bad golden-mismatch "report $id not in $inv"; continue ;;
  esac
  # A `release-only` scenario runs on the release preset only (plan 09-01, D-09, D-09-01): it has no dev
  # report by construction, so it is skipped before the report-pair refusal. The refusal itself is
  # untouched for every other id, so a silently missing report is still golden-dev-release-diff. The
  # id is NOT counted here: relonly comes from the inventory below (review WR-03), so a report that
  # went missing cannot shrink the count instead of refusing.
  if [ "$(skip_of "$id")" = release-only ]; then
    continue
  fi
  dv="$gate/dev/runner/$id.report"
  rl="$gate/release/runner/$id.report"
  if [ ! -f "$dv" ] || [ ! -f "$rl" ]; then
    bad golden-dev-release-diff "$id (a report of one preset is missing)"
    continue
  fi
  awk '$1 != "host.calls"' "$dv" > "$tmp/dv"
  awk '$1 != "host.calls"' "$rl" > "$tmp/rl"
  cmp -s "$tmp/dv" "$tmp/rl" || bad golden-dev-release-diff "$id (dev and release reports differ apart from host.calls)"
done < "$tmp/ids"

# The release-only count is derived from the INVENTORY, not from the reports that happen to exist
# (review WR-03): $tmp/ids only holds ids with a report somewhere, so counting there made a lost
# release report print `release-only=1` and pass, and the report `release-only=` counted was read by
# nothing. Here every row the inventory marks `release-only` must have its release report, and
# relonly counts the rows, so the stat cannot silently shrink and the refusal that guards a missing
# report is the same golden-dev-release-diff every other id gets.
relonly=0
while read -r rid rskip; do
  [ "$rskip" = release-only ] || continue
  relonly=$((relonly + 1))
  [ -f "$gate/release/runner/$rid.report" ] \
    || bad golden-dev-release-diff "$rid (a release-only scenario has no release report)"
done < "$tmp/invskip"

if [ -s "$find" ]; then
  sort -u "$find" | while IFS= read -r l; do
    printf -- '-- FAIL %s: %s\n' "${l%% *}" "${l#* }"
  done
  exit 1
fi
printf -- '-- golden pass goldens=%s reports=%s host-dependent=%s release-only=%s audio-sounding=%s audio-silent=%s audio-acc=none:%s audio-acc-none-sounding=%s\n' "$goldens" "$reports" "$hostdep" "$relonly" "$(wc -l < "$tmp/audsound" | tr -d ' ')" "$(wc -l < "$tmp/audsilent" | tr -d ' ')" "$acc_none" "$acc_none_snd"
