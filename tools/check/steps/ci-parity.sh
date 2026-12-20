#!/bin/sh
# SPDX-License-Identifier: MIT
# Step ci-parity: CI runs exactly the local gate, SHA-pinned and read-only (D-23), and the one
# release workflow is held to its own exemption table (plan 08-01, D-32).
# Reads ROOT, CHECK_DIR and FILELIST only. Every check runs before the step exits.
# Inspected files: every FILELIST path under .github/workflows/, not only gate.yml.
# Rules, line based (no YAML parser, no dependency); every line is read with comments and
# surrounding spaces removed, and keys are matched with or without spaces before the colon:
#   - gate.yml must exist and contain the step `run: sh tools/gate.sh --public`; no `run:` anywhere may
#     be anything but that step or `run: cmake --version`
#   - every `uses:` is pinned to a 40-hex commit SHA, and the only allowed action is
#     `actions/checkout` (no cache, upload, setup or any other action; D-43)
#   - no `secrets.` (or `secrets[`) reference and no `secrets` key; no `strategy` key (no matrix);
#     every `runs-on` is `ubuntu-24.04` outside platforms.yml and windows.yml (D-41, D-43), so no pull
#     request runs macOS or Windows
#   - no `shell`, `defaults` or `working-directory` override (a custom shell can skip the command);
#     platforms.yml and windows.yml alone may say `shell: bash`
#   - in gate.yml, the job `gate` has a job-level `timeout-minutes: 10`, and no `timeout-minutes`
#     anywhere in gate.yml has another value (D-41, A-07)
#   - no `continue-on-error`, no `if:`, no `pull_request_target`
#   - a top-level `permissions:` block holding only `contents: read` exists in every workflow
#     and any other `permissions` key (job level) is a block holding only `contents: read`
#   - no flow-style `{` mapping outside `${{ ... }}` expressions (it would hide keys from the scan)
# Per-file exemption table, keyed by file name (D-32): .github/workflows/release.yml (the `isrel`
# branch of the awk program) and .github/workflows/platforms.yml (`isplat`), windows.yml (`iswin`)
# and capture.yml (`iscap`) differ from the rules above; no other file gets any exemption. release.yml:
#   - trigger: `on` holds only `push:` holding only `tags:` holding exactly one item, the strict glob
#     `v[0-9]*.[0-9]*.[0-9]*` (D-31: a milestone label such as v1.0 must not match); any other key under
#     `on`, a wider or second tag item, or no tag item is `ci-parity-release-trigger`
#   - a job-level `permissions:` block holding only `contents: write` is allowed (the top-level block
#     must still hold only `contents: read`)
#   - the `run:` allowlist is `cmake --version` and `sh tools/release.sh --publish`; `sh tools/gate.sh --public`
#     is not required there (ci-parity-missing-gate stays gate.yml-only)
#   - the only secret reference allowed is `secrets.GITHUB_TOKEN`
#   - the job `release` has a job-level `timeout-minutes: 15`, and no `timeout-minutes` anywhere in the
#     file has another value
#   - the jobs are exactly `platforms` (it holds `uses: ./.github/workflows/platforms.yml`) and
#     `release` (it holds the job-level `needs: platforms`), so publishing depends on macOS and never on Windows;
#     `if:` is banned above, so a failed or skipped platform job also skips the publish
#   - in gate.yml, the `jobs` block holds exactly the job `gate` (D-134): any other job name there, or
#     a file with no `gate` job at all, is `ci-parity-gate-job-set`. The `run:` allowlist still bounds
#     every step of every job; this rule closes the job-set gap, it does not widen anything
# platforms.yml (required):
#   - `on` holds exactly `workflow_call`, `workflow_dispatch` and `schedule` (no pull request or push)
#   - the only job is `macos`, on `macos-26`, with `timeout-minutes: 20` (provisional) and the step
#     `run: sh tools/platform-gate.sh`; a `windows` job here would make Windows block a release again
#   - the `run:` allowlist is `cmake --version` and `sh tools/platform-gate.sh`
# windows.yml (required, manual only):
#   - `on` holds exactly `workflow_dispatch` (no schedule, call, pull request or push)
#   - the only job is `windows`, on `windows-2025`, with the same timeout, step and `run:` allowlist
# capture.yml (NOT required, dispatch plus one weekly schedule; plan 95-03, D-95-09; plan 96-04, D-96-01;
# review WR-01): `on` holds exactly ONE `workflow_dispatch` and exactly ONE `schedule` with exactly ONE
# `cron` child. A duplicate trigger key, a second `schedule`, a `schedule` with no `cron` child, a
# second `cron`, or any other key (a push or pull request trigger) is `ci-parity-capture-trigger`, and
# the END line names the quantity that was wrong (`dispatch=`, `schedule=`, `schedule-without-cron`,
# `cron=`).
#   - the only job is `capture`, on `ubuntu-24.04`, with `timeout-minutes: 15`; a missing timeout is
#     `ci-parity-timeout` and a missing or extra job is `ci-parity-capture-trigger`
#   - the `run:` allowlist is `cmake --version`, `sh tools/capture-lane.sh` and the one apt install of
#     the AppImage's five missing desktop libraries; anything else is `ci-parity-extra-run`
#   - capture.yml is never in the required-file loop: it is absent from the `gate platforms windows`
#     loop above, so deleting it cannot fail this step
# maintenance.yml (NOT required, dispatch plus one weekly schedule; plan 98-03, D-98-01, D-98-03;
# LAN-01, LAN-02): `on` holds exactly ONE `workflow_dispatch` and exactly ONE `schedule` with exactly
# ONE `cron` child. A duplicate trigger key, a second `schedule`, a `schedule` with no `cron` child, a
# second `cron`, or any other key (a push or pull request trigger) is `ci-parity-maintenance-trigger`,
# and the END line names the quantity that was wrong (`dispatch=`, `schedule=`,
# `schedule-without-cron`, `cron=`).
#   - the only job is `maintenance`, on `ubuntu-24.04`, with `timeout-minutes: 15`; a missing timeout
#     is `ci-parity-timeout` and a missing or extra job is `ci-parity-maintenance-trigger`
#   - the `run:` allowlist is `cmake --version`, `sh tools/maintenance-lane.sh` and the one apt install
#     of clang and the libFuzzer runtime; anything else is `ci-parity-extra-run`
#   - maintenance.yml is never in the required-file loop: it is absent from the `gate platforms windows`
#     loop above, so deleting it cannot fail this step
# Limits: anchors, multi-document YAML and block-scalar bodies are not interpreted; a line inside
# a `run: |` body that looks like a key is reported (fail closed).
# Tokens: ci-parity-missing-workflow, ci-parity-missing-gate, ci-parity-extra-run: <file>:<line>,
#   ci-unpinned-action: <file>:<line>, ci-permissions: <file>[:<line>],
#   ci-parity-continue-on-error, ci-parity-conditional, ci-parity-pull-request-target,
#   ci-parity-flow-style, ci-parity-action-not-allowed, ci-parity-secrets, ci-parity-matrix,
#   ci-parity-runs-on (each <file>:<line>), ci-parity-timeout: <file>[:<line>],
#   ci-parity-release-trigger: <file>:<line> (line 0: no tag item), ci-parity-release-platforms:
#   <file>[:<line>], ci-parity-platform-trigger: <file>:<line> (line 0: one is missing),
#   ci-parity-platform-job: <file>[:<line>], ci-parity-gate-job-set: <file>[:<line>] (line 0: no
#   `gate` job), ci-parity-capture-trigger: <file>:<line> (line 0: the dispatch count, schedule count,
#   cron count or capture job is wrong, or a schedule has no cron child),
#   ci-parity-maintenance-trigger: <file>:<line> (line 0: the dispatch count, schedule count, cron
#   count or maintenance job is wrong, or a schedule has no cron child), ci-parity-shell: <file>:<line>.
# Stats: ci-uses=<n> (count of pinned uses: lines), ci-workflows=<n>.
LC_ALL=C; export LC_ALL
: "${ROOT:?ROOT is not set}"
: "${CHECK_DIR:?CHECK_DIR is not set}"
: "${FILELIST:?FILELIST is not set}"
tmp=$(mktemp -d "${TMPDIR:-/tmp}/ciparity.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
rc=0
bad() { printf -- '-- FAIL %s: %s\n' "$1" "$2"; rc=1; }

grep -E '^[.]github/workflows/[^/]+$' "$FILELIST" | sort -u > "$tmp/wf"
for w in gate platforms windows; do
  if ! grep -q -x -F ".github/workflows/$w.yml" "$tmp/wf" || [ ! -f "$ROOT/.github/workflows/$w.yml" ]; then
    bad ci-parity-missing-workflow ".github/workflows/$w.yml"
  fi
done

uses=0
nwf=0
while IFS= read -r p; do
  [ -n "$p" ] || continue
  [ -f "$ROOT/$p" ] || continue
  nwf=$((nwf + 1))
  # awk prints "<token> <detail>" lines and a final "USES <n> GATE <n> TOPPERM <0|1>" line.
  awk -v file="$p" '
    function indent_of(s,   m) { match(s, /^ */); return RLENGTH }
    function emit(tok, n) { printf "%s %s:%d\n", tok, file, n }
    BEGIN { sq = sprintf("%c", 39); uses = 0; gate = 0; topperm = 0; inperm = 0; permind = -1; permtop = 0; permok = 1; permseen = 0
      isgate = (file == ".github/workflows/gate.yml"); isrel = (file == ".github/workflows/release.yml")
      isplat = (file == ".github/workflows/platforms.yml")
      iswin = (file == ".github/workflows/windows.yml"); ispg = (isplat || iswin)
      iscap = (file == ".github/workflows/capture.yml")
      ismaint = (file == ".github/workflows/maintenance.yml")
      wantos = iswin ? "windows" : "macos"; wantrun = iswin ? "windows-2025" : "macos-26"; relcall = 0; relneeds = 0; trig = ""
      injobs = 0; jobind = -1; curjob = ""; jkind = -1; gatetimeout = 0; badtimeout = 0
      gatejobs = 0; capjobs = 0; captimeout = 0; maintjobs = 0; mainttimeout = 0
      inon = 0; on1 = -1; on2 = -1; inpush = 0; intags = 0; ntags = 0
      capdispatch = 0; capsched = 0; capcron = 0; capnoschedcron = 0
      capschedopen = 0; capschedcrons = 0
      maintdispatch = 0; maintsched = 0; maintcron = 0; maintnoschedcron = 0
      maintschedopen = 0; maintschedcrons = 0 }
    {
      raw = $0
      ind = indent_of(raw)
      line = raw
      sub(/^[ \t]*#.*$/, "", line)
      sub(/[ \t]+#.*$/, "", line)
      sub(/[ \t]+$/, "", line)
      if (line ~ /^[ \t]*$/) next
      # Leave a permissions block when the indent drops back to the key line or less.
      if (inperm && ind <= permind) {
        if (permtop && permok && permseen) topperm = 1
        inperm = 0
      }
      body = line
      sub(/^[ \t]*-[ \t]+/, "", body)
      sub(/^[ \t]+/, "", body)
      tmpline = body
      gsub(/\$\{\{[^}]*\}\}/, "", tmpline)
      if (tmpline ~ /[{]/) emit("ci-parity-flow-style", NR)
      key = body
      val = ""
      p = index(body, ":")
      if (p > 0) {
        key = substr(body, 1, p - 1)
        val = substr(body, p + 1)
        sub(/^[ \t]+/, "", val)
      }
      gsub(/["\t ]/, "", key)
      gsub(sq, "", key)
      if (body ~ /pull_request_target/) emit("ci-parity-pull-request-target", NR)
      # In release.yml the one secret reference allowed is secrets.GITHUB_TOKEN (a trailing blank keeps
      # the match from reading a longer name such as GITHUB_TOKEN_X as the allowed one).
      sline = line " "
      if (isrel) gsub(/secrets[.]GITHUB_TOKEN[^A-Za-z0-9_]/, " ", sline)
      if (sline ~ /secrets[.[]/ || key == "secrets") emit("ci-parity-secrets", NR)
      # Job tracking: a top-level key resets; under jobs, the first indent is the job-name level and
      # the first deeper line of a job sets its job-level key indent.
      if (ind == 0) { injobs = (key == "jobs"); curjob = ""; jobind = -1 }
      else if (injobs) {
        if (jobind < 0) jobind = ind
        if (ind == jobind) { curjob = key; jkind = -1 }
        else if (curjob != "" && jkind < 0) jkind = ind
      }
      # gate.yml job set (D-134): exactly the job `gate`. Every job-name line is counted, so a
      # file with no `jobs` block or no `gate` job is a finding via the END liveness clause.
      if (isgate && injobs && ind == jobind) {
        if (key == "gate") gatejobs++
        else emit("ci-parity-gate-job-set", NR)
      }
      # capture.yml job set (plan 95-03): exactly the job `capture`.
      if (iscap && injobs && ind == jobind) {
        if (key == "capture") capjobs++
        else emit("ci-parity-capture-trigger", NR)
      }
      # maintenance.yml job set (plan 98-03): exactly the job `maintenance`.
      if (ismaint && injobs && ind == jobind) {
        if (key == "maintenance") maintjobs++
        else emit("ci-parity-maintenance-trigger", NR)
      }
      # release.yml trigger (D-31): on -> push -> tags -> exactly one item, the strict glob.
      if (isrel) {
        if (ind == 0) {
          inon = (key == "on"); on1 = -1; on2 = -1; inpush = 0; intags = 0
          if (inon && val != "") emit("ci-parity-release-trigger", NR)
        } else if (inon) {
          if (on1 < 0) on1 = ind
          if (ind == on1) {
            inpush = (key == "push"); intags = 0; on2 = -1
            if (!inpush || val != "") emit("ci-parity-release-trigger", NR)
          } else if (inpush) {
            if (on2 < 0) on2 = ind
            if (ind == on2) {
              intags = (key == "tags")
              if (!intags || val != "") emit("ci-parity-release-trigger", NR)
            } else if (intags) {
              if (line ~ /^[ \t]*-([ \t]|$)/ && key == "v[0-9]*.[0-9]*.[0-9]*") ntags++
              else emit("ci-parity-release-trigger", NR)
            }
          }
        }
      }
      # platforms.yml triggers: exactly workflow_call, workflow_dispatch and schedule; windows.yml:
      # exactly workflow_dispatch.
      if (ispg) {
        if (ind == 0) {
          inon = (key == "on"); on1 = -1
          if (inon && val != "") emit("ci-parity-platform-trigger", NR)
        } else if (inon) {
          if (on1 < 0) on1 = ind
          if (ind == on1) {
            intags = (key == "schedule" && isplat)
            if (val == "" && (key == "workflow_dispatch" || (isplat && (key == "workflow_call" || key == "schedule")))) trig = trig " " key
            else emit("ci-parity-platform-trigger", NR)
          } else if (!(intags && key == "cron")) emit("ci-parity-platform-trigger", NR)
        }
        if (injobs && ind == jobind && key != wantos) emit("ci-parity-platform-job", NR)
      }
      # capture.yml trigger (plan 95-03, extended by plan 96-04, D-96-01; review WR-01): exactly one
      # `workflow_dispatch`, exactly one `schedule`, and exactly one `cron` child in it. The keys are
      # counted by name (a duplicate key is not a second allowed key) and the cron children are counted,
      # so a duplicate dispatch, a second schedule, a schedule with no cron and a second cron each fail.
      if (iscap) {
        if (ind == 0) {
          # Leaving the on: block closes an open schedule; one with no cron child is a finding.
          if (inon && capschedopen && capschedcrons == 0) capnoschedcron++
          capschedopen = 0; capschedcrons = 0
          inon = (key == "on"); on1 = -1
          if (inon && val != "") emit("ci-parity-capture-trigger", NR)
        } else if (inon) {
          if (on1 < 0) on1 = ind
          if (ind == on1) {
            # A new trigger key closes the previous schedule block.
            if (capschedopen) {
              if (capschedcrons == 0) capnoschedcron++
              capschedopen = 0; capschedcrons = 0
            }
            if (val == "" && key == "workflow_dispatch") capdispatch++
            else if (val == "" && key == "schedule") {
              capsched++
              capschedopen = 1
              capschedcrons = 0
            } else emit("ci-parity-capture-trigger", NR)
          } else if (capschedopen && key == "cron") {
            capcron++
            capschedcrons++
          } else emit("ci-parity-capture-trigger", NR)
        }
      }
      # maintenance.yml trigger (plan 98-03, D-98-01): exactly one `workflow_dispatch`, exactly one
      # `schedule`, and exactly one `cron` child in it; same counting shape as capture.yml above.
      if (ismaint) {
        if (ind == 0) {
          if (inon && maintschedopen && maintschedcrons == 0) maintnoschedcron++
          maintschedopen = 0; maintschedcrons = 0
          inon = (key == "on"); on1 = -1
          if (inon && val != "") emit("ci-parity-maintenance-trigger", NR)
        } else if (inon) {
          if (on1 < 0) on1 = ind
          if (ind == on1) {
            if (maintschedopen) {
              if (maintschedcrons == 0) maintnoschedcron++
              maintschedopen = 0; maintschedcrons = 0
            }
            if (val == "" && key == "workflow_dispatch") maintdispatch++
            else if (val == "" && key == "schedule") {
              maintsched++
              maintschedopen = 1
              maintschedcrons = 0
            } else emit("ci-parity-maintenance-trigger", NR)
          } else if (maintschedopen && key == "cron") {
            maintcron++
            maintschedcrons++
          } else emit("ci-parity-maintenance-trigger", NR)
        }
      }
      if (isrel && injobs && ind == jobind && key != "platforms" && key != "release") emit("ci-parity-release-platforms", NR)
      if (key == "timeout-minutes" && ispg) {
        if (val != "20") emit("ci-parity-timeout", NR)
        else if (ind == jkind) timed[curjob] = 1
      }
      if (key == "timeout-minutes" && (isgate || isrel)) {
        tv = val
        gsub(/["\t ]/, "", tv)
        gsub(sq, "", tv)
        if (isgate) { wantt = "10"; wantjob = "gate" } else { wantt = "15"; wantjob = "release" }
        if (tv != wantt) { badtimeout = 1; emit("ci-parity-timeout", NR) }
        else if (injobs && curjob == wantjob && ind == jkind) gatetimeout = 1
      }
      if (key == "timeout-minutes" && iscap) {
        tv = val
        gsub(/["\t ]/, "", tv)
        gsub(sq, "", tv)
        if (tv != "15") emit("ci-parity-timeout", NR)
        else if (injobs && curjob == "capture" && ind == jkind) captimeout = 1
      }
      if (key == "timeout-minutes" && ismaint) {
        tv = val
        gsub(/["\t ]/, "", tv)
        gsub(sq, "", tv)
        if (tv != "15") emit("ci-parity-timeout", NR)
        else if (injobs && curjob == "maintenance" && ind == jkind) mainttimeout = 1
      }
      if (inperm) {
        # The top-level block holds only contents: read; in release.yml the job-level block holds only
        # contents: write; in every other file a job-level block holds only contents: read.
        okval = "read"
        if (isrel && !permtop) okval = "write"
        if (key == "contents" && val == okval) { permseen = 1 }
        else { permok = 0; emit("ci-permissions", NR) }
        next
      }
      if (key == "continue-on-error") emit("ci-parity-continue-on-error", NR)
      else if (key == "if") emit("ci-parity-conditional", NR)
      else if (key == "permissions") {
        if (val == "") { inperm = 1; permind = ind; permtop = (ind == 0); permok = 1; permseen = 0 }
        else emit("ci-permissions", NR)
      }
      else if (key == "run") {
        if (ispg) {
          if (val == "sh tools/platform-gate.sh") ran[curjob] = 1
          else if (val != "cmake --version") emit("ci-parity-extra-run", NR)
        }
        else if (isrel) {
          if (val == "sh tools/release.sh --publish" || val == "cmake --version") { }
          else emit("ci-parity-extra-run", NR)
        }
        else if (iscap) {
          if (val == "cmake --version" || val == "sh tools/capture-lane.sh" || val == "sudo apt-get update && sudo apt-get install -y --no-install-recommends libjack-jackd2-0 libpulse0 libegl1 libsdl2-2.0-0 libv4l-0") { }
          else emit("ci-parity-extra-run", NR)
        }
        else if (ismaint) {
          if (val == "cmake --version" || val == "sh tools/maintenance-lane.sh" || val == "sudo apt-get update && sudo apt-get install -y --no-install-recommends clang libclang-rt-18-dev") { }
          else emit("ci-parity-extra-run", NR)
        }
        else if (val == "sh tools/gate.sh --public") gate++
        else if (val == "cmake --version") { }
        else emit("ci-parity-extra-run", NR)
      }
      else if (key == "strategy") emit("ci-parity-matrix", NR)
      else if (key == "runs-on") {
        rv = val
        gsub(/["\t ]/, "", rv)
        gsub(sq, "", rv)
        if (ispg) {
          if (curjob == wantos && rv == wantrun) onrun[curjob] = 1
          else emit("ci-parity-runs-on", NR)
        }
        else if (rv != "ubuntu-24.04") emit("ci-parity-runs-on", NR)
      }
      else if (key == "shell" || key == "defaults" || key == "working-directory") {
        if (!(ispg && key == "shell" && val == "bash")) emit("ci-parity-shell", NR)
      }
      else if (key == "needs") {
        if (isrel && curjob == "release" && ind == jkind && val == "platforms") relneeds = 1
        else emit("ci-parity-release-platforms", NR)
      }
      else if (isrel && key == "uses" && curjob == "platforms" && ind == jkind && val == "./.github/workflows/platforms.yml") relcall = 1
      else if (key == "uses") {
        ref = ""
        name = val
        q = index(val, "@")
        if (q > 0) { ref = substr(val, q + 1); sub(/[ \t].*$/, "", ref); name = substr(val, 1, q - 1) }
        gsub(/["\t ]/, "", name)
        gsub(sq, "", name)
        if (name != "actions/checkout") emit("ci-parity-action-not-allowed", NR)
        if (length(ref) == 40 && ref ~ /^[0-9a-f]+$/) uses++
        else emit("ci-unpinned-action", NR)
      }
    }
    END {
      if (inperm && permtop && permok && permseen) topperm = 1
      if ((isgate || isrel) && !gatetimeout && !badtimeout) printf "ci-parity-timeout %s\n", file
      if (isgate && gatejobs == 0) printf "ci-parity-gate-job-set %s:0\n", file
      if (isrel && ntags != 1) printf "ci-parity-release-trigger %s:0\n", file
      if (isrel && !(relcall && relneeds)) printf "ci-parity-release-platforms %s\n", file
      if (ispg) {
        if (split(trig, seen, " ") != (iswin ? 1 : 3)) printf "ci-parity-platform-trigger %s:0\n", file
        if (!(ran[wantos] && onrun[wantos])) printf "ci-parity-platform-job %s\n", file
        if (!timed[wantos]) printf "ci-parity-timeout %s\n", file
      }
      if (iscap) {
        if (inon && capschedopen && capschedcrons == 0) capnoschedcron++
        if (capdispatch != 1) printf "ci-parity-capture-trigger %s:0 dispatch=%d\n", file, capdispatch
        if (capsched != 1) printf "ci-parity-capture-trigger %s:0 schedule=%d\n", file, capsched
        if (capnoschedcron > 0) printf "ci-parity-capture-trigger %s:0 schedule-without-cron\n", file
        if (capcron != 1) printf "ci-parity-capture-trigger %s:0 cron=%d\n", file, capcron
        if (capjobs == 0) printf "ci-parity-capture-trigger %s:0\n", file
        if (!captimeout) printf "ci-parity-timeout %s\n", file
      }
      if (ismaint) {
        if (inon && maintschedopen && maintschedcrons == 0) maintnoschedcron++
        if (maintdispatch != 1) printf "ci-parity-maintenance-trigger %s:0 dispatch=%d\n", file, maintdispatch
        if (maintsched != 1) printf "ci-parity-maintenance-trigger %s:0 schedule=%d\n", file, maintsched
        if (maintnoschedcron > 0) printf "ci-parity-maintenance-trigger %s:0 schedule-without-cron\n", file
        if (maintcron != 1) printf "ci-parity-maintenance-trigger %s:0 cron=%d\n", file, maintcron
        if (maintjobs == 0) printf "ci-parity-maintenance-trigger %s:0\n", file
        if (!mainttimeout) printf "ci-parity-timeout %s\n", file
      }
      printf "USES %d GATE %d TOPPERM %d\n", uses, gate, topperm
    }
  ' "$ROOT/$p" > "$tmp/awk.out"
  while IFS= read -r l; do
    case $l in
      'USES '*)
        u=$(printf '%s\n' "$l" | awk '{ print $2 }')
        g=$(printf '%s\n' "$l" | awk '{ print $4 }')
        t=$(printf '%s\n' "$l" | awk '{ print $6 }')
        uses=$((uses + u))
        if [ "$p" = ".github/workflows/gate.yml" ] && [ "$g" -eq 0 ]; then
          bad ci-parity-missing-gate "run: sh tools/gate.sh --public"
        fi
        if [ "$t" -eq 0 ]; then bad ci-permissions "$p top-level permissions contents: read"; fi
        ;;
      *) bad "${l%% *}" "${l#* }" ;;
    esac
  done < "$tmp/awk.out"
done < "$tmp/wf"

[ "$rc" -eq 0 ] || exit 1
printf -- '-- ci-parity pass ci-uses=%s ci-workflows=%s\n' "$uses" "$nwf"
