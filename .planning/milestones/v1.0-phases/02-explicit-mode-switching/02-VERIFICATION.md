---
phase: 02-explicit-mode-switching
verified: 2026-11-28T23:31:31Z
status: passed
score: 9/9
covered_files:
  - ".current-profile"
  - ".gitignore"
  - ".planning/PROJECT.md"
  - ".planning/REQUIREMENTS.md"
  - ".planning/ROADMAP.md"
  - ".planning/phases/02-explicit-mode-switching/02-01-PLAN.md"
  - ".planning/phases/02-explicit-mode-switching/02-01-SUMMARY.md"
  - ".planning/phases/02-explicit-mode-switching/02-CONTEXT.md"
  - ".planning/phases/02-explicit-mode-switching/02-REVIEW.md"
  - ".planning/phases/02-explicit-mode-switching/02-SECURITY.md"
  - ".planning/phases/02-explicit-mode-switching/02-UAT.md"
  - "Makefile"
  - "README.md"
  - "batch/README.md"
  - "batch/qwen-serving.service"
  - "batch/start_qwen.sh"
  - "docker-compose.yml"
  - "docker/entrypoint.sh"
  - "scripts/wsl-host-nvidia.sh"
  - "single-user/README.md"
  - "single-user/qwen-serving.service"
  - "single-user/start_qwen.sh"
covered_digest: "v4:sha256:7dc9f2f5c59376d60e7dc3e0f469505f654b17f7ef97d6e80cd2dd1f2252d9fd"
behavior_unverified: 0
overrides_applied: 4
overrides:
  - must_have: "`./switch.sh single` and `./switch.sh batch` each stop the other profile, pass the VRAM-release gate, start the requested profile, and leave exactly one profile running when they exit 0 (SWITCH-01, D-07)."
    reason: "Gap 3 accepted: the operator accepted the command-surface migration. switch.sh was removed in 6c73792 (2026-11-03, 'refactor: align Compose project and switching with upstream') and re-merged by upstream 6f5dbce (2026-11-25); the Makefile up-single/up-batch targets are the documented successor (PROJECT.md Key Decisions). The stop-other -> up -d -> .current-profile mechanic is preserved, and the invalid-input edge is enforced by make itself (T8). The 'pass the VRAM-release gate' sub-claim is carried under the T6 risk acceptance below."
    accepted_by: "dbensmith (operator, milestone v1.0 close)"
    accepted_at: "2026-11-28T20:22:01Z"
  - must_have: "When `.current-profile` is absent, blank, or contains anything other than the single token `single` or `batch`, and neither profile is running, a no-arg `./switch.sh` resolves to `single` and starts it (SWITCH-03, D-01, D-03)."
    reason: "Gap 2 ruled (2026-11-28): the no-arg resolution was intentionally removed with switch.sh. The adopted contract is explicit-only switching (make up-single/up-batch) with a `batch` default for absent/corrupt state, per quick task 260917-2fz (960cca5, 2026-09-17). .planning/REQUIREMENTS.md SWITCH-03 was reworded to 'the boot default is `batch`' and is now consistent with BOOT-02 and the Core Value; a bare `make` is read-only (spot-checked). The locked single-default is superseded by the batch default."
    accepted_by: "dbensmith (operator, milestone v1.0 close)"
    accepted_at: "2026-11-28T20:22:01Z"
  - must_have: "No-arg `./switch.sh` targets the non-running profile when exactly one is running; an explicit request for the already-running profile is a no-op that changes no container ID, refreshes `.current-profile`, and exits 0 (D-03, D-04)."
    reason: "Gap 2 ruled (same ruling as the previous entry): the no-arg toggle is gone with the no-arg form of switch.sh. The D-04 half survives in the Makefile: an explicit `make up-<current>` re-runs `up -d` (compose no-op, no container recreation) and re-writes the token, exit 0."
    accepted_by: "dbensmith (operator, milestone v1.0 close)"
    accepted_at: "2026-11-28T20:22:01Z"
  - must_have: "switch.sh's VRAM gate mirrors `single-user/qwen-serving.service:10` exactly — poll `nvidia-smi --query-gpu=memory.used --format=csv,noheader,nounits` every 2s, up to 60 attempts, requiring < 1000 MiB before `up -d`; on exhaustion the script exits non-zero and the target is never started (SWITCH-04, D-05)."
    reason: "Gap 1 accepted as-is (risk, not code change): the compose switch path runs without the 120s nvidia-smi gate. Basis: the host is container-only (no host-side nvidia-smi on PATH; the WSL passthrough at /usr/lib/wsl/lib/nvidia-smi is in-container only), docker's 30s stop_grace_period releases VRAM on process death, and the verbatim 60x2s/<1000 MiB gate remains in both qwen-serving.service ExecStartPre units as the fail-loud path. Recorded in PROJECT.md Key Decisions ('Compose switch path runs without the 120s nvidia-smi VRAM-release gate (accepted 2026-11-28, v1.0 close)') and 02-SECURITY.md T-02-02 (disposition: accept, non-blocking) / R-02-07; future mitigation (in-container GPU check) is noted there."
    accepted_by: "dbensmith (operator, milestone v1.0 close)"
    accepted_at: "2026-11-28T20:22:01Z"
re_verification:
  previous_status: gaps_found
  previous_score: "4/9"
  gaps_closed:
    - "Gap 1 (T6/P1/P2) — the 120s nvidia-smi VRAM-release gate no longer enforces the compose switching path: closed as ACCEPTED RISK (2026-11-28 operator adjudication; recorded in PROJECT.md Key Decisions and 02-SECURITY.md T-02-02/R-02-07)"
    - "Gap 2 (T4/T5, SWITCH-03) — no-arg switch resolution gone and the corrupt/absent-state default flipped single -> batch, contradicting SWITCH-03's wording: closed by the 2026-11-28 ruling (explicit-only switching; batch boot default per quick task 260917-2fz) with REQUIREMENTS.md SWITCH-03 reworded to match BOOT-02"
    - "Gap 3 (T1, SWITCH-01) — switch.sh (the phase's only code artifact) removed in favor of make up-* with no accepted override on file and stale UAT/review entries: closed as an accepted verification override (this file's overrides block); 02-UAT.md/02-REVIEW.md/02-SECURITY.md carry 2026-11-28 re-marks coherent with this report"
  gaps_remaining: []
  regressions: []
---

# Phase 02: Explicit Mode Switching Verification Report (final, post-adjudication)

**Phase Goal:** A single command switches between single-user and batch mode safely and remembers the choice.
**Verified:** 2026-11-28T23:31:31Z
**Status:** passed — 9/9 must-haves (5 VERIFIED + 4 PASSED by operator override); 0 behavior-unverified; 0 open human items
**Re-verification:** Yes — final report after the 2026-11-28 operator adjudication of all three open gaps in the 2026-11-28T19:02:45Z report (gaps_found, 4/9).

## Adjudication Context

The 19:02:45Z report left three gaps, each blocked on a human decision. The operator (dbensmith) adjudicated all three on 2026-11-28; the earliest recorded evidence is the 02-UAT.md re-mark block (2026-11-28T20:22:01Z).

| Gap | Adjudication | Recorded in |
|-----|-------------|-------------|
| 1 — 120s VRAM-release gate no longer on the compose switch path (T6, P1/P2) | **Accept as-is**: `make up-*` keeps `stop … \|\| true` → `up -d`. Rationale: container-only host (no host-side nvidia-smi), 30s stop grace releases VRAM on process death, systemd `ExecStartPre` gate remains the fail-loud path, in-container GPU check noted as future mitigation | PROJECT.md Key Decisions; 02-SECURITY.md T-02-02 (accept, non-blocking) + R-02-07 |
| 2 — no-arg/default: no-arg `switch.sh` gone; default flipped single→batch; SWITCH-03 wording stale (T4/T5) | **Explicit-only switching** (`make up-single`/`up-batch`) with **`batch`** boot default (quick task 260917-2fz); no-arg resolution intentionally removed; the locked single-default is superseded | .planning/REQUIREMENTS.md SWITCH-03 reworded to 'the boot default is `batch`' — consistent with BOOT-02 and the Core Value; no single-default wording remains in the requirement set (scanned) |
| 3 — `switch.sh` (the phase's only code artifact) removed in favor of Makefile `up-*` (T1) | **Accepted as a verification override**: the Makefile targets (6c73792, re-merged upstream 6f5dbce; documented in PROJECT.md Key Decisions) are the documented successor of switch.sh | this report's `overrides:` block; 02-UAT.md / 02-REVIEW.md / 02-SECURITY.md re-marks |

The four regressions in the 19:02:45Z report map onto these three closed gaps (gate removal → gap 1; no-arg chain removal + default flip → gap 2; artifact removal + stale UAT → gap 3; T7 evidence staleness → resolved by the byte-stability proof and operator closure under T7 below). No residual regressions.

## Goal Achievement

### Observable Truths

Wording is the original PLAN `must_haves.truths` (abridged as in the 19:02:45Z report; it subsumes all 4 ROADMAP success criteria). Status reflects the post-adjudication state.

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 1 | `./switch.sh single`/`batch` each stop the other, gate, start the requested, leave exactly one running when exit 0 (SWITCH-01, D-07) | ✓ PASSED (override) | Gap 3 accepted: the command-surface migration is operator-accepted. The successor `make up-single`/`up-batch` (Makefile:10-20) preserves stop-other → `up -d` → persist; the "pass the VRAM-release gate" sub-claim is carried under the T6 risk acceptance (R-02-07). |
| 2 | After every successful switch, `.current-profile` holds exactly one token, written only after the target's `up -d` returned success (SWITCH-02, D-01, D-02) | ✓ VERIFIED | Makefile:13,19 — the `printf 'single\n'`/`'batch\n'` line is last in each recipe; make aborts on an earlier failing line, so the write happens only after `up -d` success; the token is a literal. Live file: exactly one token, `batch`, matching the running `hyperqwen-batch-1` (docker ps: Up, healthy). The D-04 no-op refresh survives as an *explicit* re-run. |
| 3 | A failed or aborted switch never updates `.current-profile` (SWITCH-02 interruption edge, D-05) | ✓ VERIFIED | Same write-after-success enforcer: no failed or aborted switch can reach the final `printf` line — spot-checked live (`make up-bogus` → exit 2, file unchanged). The specific *gate-timeout* exemplar no longer exists on the compose path (gate removed; counted under T6 / accepted risk R-02-07). |
| 4 | With no persisted state and neither profile running, the resolution starts the locked default (SWITCH-03, D-01, D-03) | ✓ PASSED (override) | Gap 2 ruled: the no-arg resolution was intentionally removed; the adopted contract is explicit-only switching with the **`batch`** boot default (260917-2fz). `.planning/REQUIREMENTS.md` line 18 now reads "With no persisted state, the boot default is `batch`" (2026-11-28 ruling text), agreeing with BOOT-02 ("starts `batch` by default") and the Core Value ("batch as the safe default"); no "defaults to single" wording remains anywhere in the requirement set (all 10 requirements [x]). |
| 5 | No-arg targets the non-running profile; explicit re-request of the running profile is a no-op refresh (D-03, D-04) | ✓ PASSED (override) | Gap 2 ruled (same ruling as #4): the no-arg toggle is gone — a bare `make` runs `help` (read-only; spot-checked). The D-04 half survives: `make up-<current>` re-runs `up -d` (no container recreation) and re-writes the token, exit 0. |
| 6 | The switching path enforces the VRAM-release gate (60×2s, <1000 MiB) before start; timeout aborts with the target never started (SWITCH-04, D-05) | ✓ PASSED (override) | Gap 1 accepted as-is: no `nvidia-smi` anywhere in the Makefile (all lines read); the operator accepted the removal as documented risk (R-02-07; PROJECT.md Key Decisions) on the container-only-host / 30s-stop-grace basis. The verbatim gate survives in both `qwen-serving.service` `ExecStartPre` units (line 10) as the fail-loud path; the recorded future mitigation is an in-container GPU check. |
| 7 | The running `single` container's vLLM argv carries `--kv-cache-memory=5583457484` byte-stable; a `.env` `KV_MEM` — including the empty escape hatch — always wins; `batch` stays stock (SWITCH-04, D-06) | ✓ VERIFIED | See the T7 note below: the pin is a pure function of source constants, its byte-stability is proven across the only post-observation change, the 2026-09-17 live argv observation stands, and the operator closed a live re-observation as physically impossible (UAT 16). |
| 8 | An invalid invocation prints usage and exits non-zero without touching any container or the state file (SWITCH-01 invalid-input edge) | ✓ VERIFIED | Spot-checked: `make up-bogus` → `make: *** No rule to make target 'up-bogus'.  Stop.`, exit 2; `.current-profile` unchanged (`batch`); no container touched. The make target namespace is the whitelist; `make help` is the usage surface. |
| 9 | `.current-profile` is gitignored, matching the `.env` precedent (D-01) | ✓ VERIFIED | `.gitignore:13` = `.current-profile` directly below `.env` (line 12); `git check-ignore .current-profile` exits 0; file is untracked. |

**T7 note (why this is VERIFIED now, not PRESENT_BEHAVIOR_UNVERIFIED):** the 19:02:45Z report held T7 as behavior-unverified because the 0.33.0 merge (`6f5dbce`, 2026-11-25) made the 2026-09-17 live argv proof stale. This re-verification closes that: (1) the KV lines of `single-user/start_qwen.sh` — set-if-unset defaults `KV_MEM=${KV_MEM-5261334938}` (:536) / `${KV_MEM-5583457484}` (:554/:561/:567), the `.env` guard with empty-value escape at :493-497, and the `EXTRA_ARGS="--kv-cache-memory=$KV_MEM …"` mapping at :732 — are byte-identical between the 960cca5-era tree (2026-09-17, the last live argv observation, `02-01-SUMMARY.md` "machine-proven KV pin") and the current file; (2) `6c73792` did not touch the file, and the `6f5dbce` merge diff (vs first parent) contains **zero** `KV_MEM`/`kv-cache-memory` lines (diff greped empty) — so the launcher's KV logic changed nothing between the live-observed tree and now; (3) live batch argv is confirmed free of `--kv-cache-memory` (stock, `--gpu-memory-utilization 0.93`); (4) the operator closed the remaining live re-observation as physically impossible — "you can't confirm the other one since it would end you" (a live switch would terminate the agent session this stack serves) — so no further observation can exist and none is required. The invariant (byte-stable constant, `.env` always wins, batch stock) therefore rests on observation + a proof of byte-stability, and the item is closed, not deferred.

**Score:** 9/9 — 5 VERIFIED (T2, T3, T7, T8, T9) + 4 PASSED by operator override (T1 → gap 3, T4/T5 → gap 2, T6 → gap 1). 0 behavior-unverified. ROADMAP success-criteria map: SC1→T1 (override), SC2→T6 (override, accepted risk), SC3→T7 (verified), SC4→T2 (verified) with the read-back leg carried by the boot hook (Key Link 3).

### Deferred Items

None — all three open gaps were resolved by the 2026-11-28 operator adjudication rather than deferred to later phases.

### Advisory (New Scope, Unevidenced)

| # | Finding | Category | Why advisory |
|---|---------|----------|--------------|
| 1 | PROJECT.md "What This Is" (lines 9-11; footer "Last updated: 2026-11-03") still says "single-user mode as the default" — drift vs the batch-default Core Value after the 2026-11-28 ruling | other | doc drift only; the ruling's rewording scope covered REQUIREMENTS.md SWITCH-03, not PROJECT.md's narrative section; no code impact |
| 2 | ROADMAP.md Phase 2 SC1/SC4 still name `./switch.sh` literally | other | subsumed by the gap-3 acceptance (the Makefile surface is the documented successor); ROADMAP phase text is the historical contract of a now-closed phase |
| 3 | 03-VERIFICATION.md do-not-touch / advisory entries cite "SWITCH-03 … defaults to single" | other | line 18 was intentionally reworded by the 2026-11-28 ruling; the Phase 3 report is outside this verification's modify scope and remains valid on its own evidence |

All three are documentation-drift notes, not code; none affects the phase's standing.

### Required Artifacts

| Artifact | Expected | Status | Details |
| -------- | -------- | ------ | ------- |
| `switch.sh` (repo root, executable bash) | The phase's only code artifact (as planned) | ✓ SUPERSEDED (override-accepted) | Removed in `6c73792` (198 lines, 2026-11-03); successor is the Makefile `up-single`/`up-batch` surface, documented in PROJECT.md Key Decisions. The 02-UAT.md (entries 1-14 retained verbatim as accepted pre-migration evidence; 15-16 current), 02-REVIEW.md (WR-01 moot; IN-01/02/04 about the removed script; IN-03 still applies) and 02-SECURITY.md (threats_open 0, status verified) re-marks are all coherent with this report. |
| `.gitignore` (modified) | new `.current-profile` line next to `.env` | ✓ VERIFIED | Line 13, directly below `.env` (line 12); `git check-ignore` exits 0. |
| `.current-profile` (runtime state file) | one token, gitignored, Phase-3 boot-hook interface | ✓ VERIFIED | Exists at repo root; exactly one token (`batch`, 6 bytes); untracked; consumed by `/usr/local/bin/local-llm-start`. |

### Key Link Verification

| From | To | Via | Status | Details |
| ---- | --- | --- | ------ | ------- |
| `make up-single`/`up-batch` (successor of `switch.sh`) | docker-compose `single`/`batch` services | stop the other `… \|\| true` → `docker compose --profile <target> up -d` | ✓ WIRED (override-accepted) | Mechanism preserved in the Makefile; `restart: unless-stopped` keeps the stopped profile down. |
| `switch.sh` VRAM gate | GPU state (nvidia-smi < 1000 MiB) | poll 60 attempts × 2s before `up -d` | ⚠️ NOT_WIRED — accepted risk | No gate on the compose path (gap 1 accepted as-is); the verbatim loop survives only in the `qwen-serving.service` `ExecStartPre` units (line 10, both) — the fail-loud path on this WSL distro. Recorded in R-02-07. |
| `up-*` `printf` → `.current-profile` → boot hook | `.current-profile` | write-after-success; `local-llm-start` tolerant read + whitelist + `batch` default | ✓ WIRED | Write side: Makefile:13,19 (last recipe line). Read side: boot hook only now — the no-arg self-reader is gone, so "reads on the next invocation" is the boot contract (wired and live: `.current-profile=batch` drives `make up-batch`). |
| `start_qwen.sh` set-if-unset `KV_MEM` → single vLLM argv | `--kv-cache-memory=5583457484` | defaults at :536/:554/:561/:567 → `EXTRA_ARGS` mapping at :732 → entrypoint exec | ✓ WIRED | The switch-level export is gone but the launcher-level default is self-sufficient (T7 byte-stability proof). |

> `verify.artifacts` / `verify.key-links` machine checks return `total: 0` (the PLAN declares must-haves as prose, not structured entries); the three-level checks above were done manually against the current tree. All four adjudication-referenced commit hashes (`6c73792`, `6f5dbce`, `960cca5`, `d746902`) validated via `verify.commits` (4/4 valid).

### Data-Flow Trace (Level 4)

| Artifact | Data Variable | Source | Produces Real Data | Status |
| -------- | ------------- | ------ | ------------------ | ------ |
| `.current-profile` | profile token | `make up-single`/`up-batch` `printf` literal | Yes — real operator choice, currently `batch` | ✓ FLOWING |
| boot hook `/usr/local/bin/local-llm-start` | profile to start at boot | reads `.current-profile`, whitelists `single`/`batch`, defaults `batch` | Yes — drives `make up-<profile>` | ✓ FLOWING |
| `single-user/start_qwen.sh` | `KV_MEM` | set-if-unset defaults (:536/:554/:561/:567) or `.env` | Yes — real constant / operator value | ✓ FLOWING |
| `batch/start_qwen.sh` | (no KV pin) | stock `GPU_UTIL` sizing only | N/A — correctly stock | ✓ FLOWING (live batch argv: no `--kv-cache-memory`) |

No rendered-UI artifacts in this phase; the only data values are the profile token and the KV-cache byte constant, both traced to real sources (no static/mock returns).

### Behavioral Spot-Checks

| Behavior | Command | Result | Status |
| -------- | ------- | ------ | ------ |
| Invalid target rejected without side effects | `make up-bogus` | exit 2, `No rule to make target 'up-bogus'`; `.current-profile` unchanged (`batch`); no container touched | ✓ PASS |
| Bare `make` is read-only (no no-arg switch) | `make` | prints the `help` target only; no state change | ✓ PASS |
| Switch targets exist and are documented | `make help` | lists `up-single`/`up-batch` with "stops …, persists choice" descriptions | ✓ PASS |
| Current profile state coherent with running container | `cat .current-profile` + `docker ps --filter name=hyperqwen` | file says `batch`; only `hyperqwen-batch-1` Up (healthy, ~45h); no `single` container | ✓ PASS |
| Launchers + entrypoint parse cleanly | `bash -n` on `single-user/start_qwen.sh`, `batch/start_qwen.sh`, `docker/entrypoint.sh` | all clean | ✓ PASS |
| Container-only-host premise (gap-1 acceptance basis) | `scripts/wsl-host-nvidia.sh --check` + PATH/passthrough probe | `nvidia-smi` not on the default PATH (only the WSL passthrough `/usr/lib/wsl/lib/nvidia-smi`, in-container); no `/usr/local/cuda*` on the host — consistent with the acceptance rationale | ✓ PASS |
| Live switch single↔batch | `make up-single` / `make up-batch` | not run — state-mutating; covered by operator attestation (UAT 15, below) | ? SKIP (operator-attested) |

### Probe Execution

Not applicable — no `scripts/**/tests/probe-*.sh` probes exist in the repo and none is declared in this phase's PLAN/SUMMARY (the phase predates the probe convention; its checks are Makefile/docker-based).

### Requirements Coverage

| Requirement | Source Plan | Description (abridged) | Status | Evidence |
| ----------- | ---------- | ---------------------- | ------ | -------- |
| SWITCH-01 | 02-01-PLAN | a single command explicitly switches profiles | ✓ SATISFIED (via override) | `make up-single`/`up-batch`: stop-other → `up -d` → persist; exactly one profile running (live: batch only); invalid input exits 2 without side effects (T8); the named-script removal is operator-accepted (gap 3). |
| SWITCH-02 | 02-01-PLAN | the chosen profile is persisted and read back | ✓ SATISFIED | Write-after-success persistence (T2/T3, P4); read-back is the boot hook's contract (`local-llm-start` case block, wired — Key Link 3); within-session re-invocation is explicit-only (the D-04 no-op refresh). |
| SWITCH-03 | 02-01-PLAN | no persisted state → the boot default | ✓ SATISFIED (as reworded) | "With no persisted state, the boot default is `batch`" (2026-11-28 ruling) — consistent with BOOT-02 and the Core Value; no single-default wording remains in the requirement set. |
| SWITCH-04 | 02-01-PLAN | VRAM-release gate before start + explicit-byte KV pin | ✓ SATISFIED (gate half = accepted risk; pin half verified) | Gate: accepted as-is (R-02-07; 30s stop grace releases VRAM on process death; fail-loud systemd gate remains; in-container GPU check is the recorded future mitigation). Pin: T7 byte-stability proof + `.env` escape hatch intact (P3). |

No orphaned requirements: all four SWITCH IDs appear in the PLAN's `requirements` list and in ROADMAP's Phase 2 mapping.

### Prohibition Audit

| # | Prohibition | Status | Evidence |
|---|-------------|--------|----------|
| P1 | MUST NOT leave both `single` and `batch` running after a successful switch (one GPU, one profile) | ⚠️ ACCEPTED RISK | Normal operation holds (one profile running, ~45h; `restart: unless-stopped` + `stop_grace_period: 30s`). Residual: the outgoing `stop … \|\| true` (Makefile:11,17) swallows a *failed* stop (stuck/exited-late container), so a pathologically stuck stop could bring the target up alongside it. The operator accepted this as-is (R-02-07); recorded future mitigation: a stop that tolerates not-running but fails loudly when the stop itself fails. |
| P2 | MUST NOT start the target while GPU memory is still held (gate timeout = abort) | ⚠️ ACCEPTED RISK | No gate on the compose path (T6); the 30s stop grace releases VRAM on process death in practice, and the systemd `ExecStartPre` gate (both units, line 10) is the remaining enforcer on the non-primary path. Accepted 2026-11-28 on the container-only-host basis (R-02-07). |
| P3 | MUST NOT clobber a user-supplied `KV_MEM` (value or the documented empty escape hatch) | ✓ VERIFIED | `start_qwen.sh` :493-497 (`[ -z "${KV_MEM+x}" ]` guard with the `KV_MEM=` empty-escape and TP>1 skip) plus set-if-unset defaults at :536/:554/:561/:567; a `.env` value — including empty — always wins. |
| P4 | MUST NOT persist a profile token for a switch that did not complete successfully | ✓ VERIFIED | `printf … > .current-profile` is the last line of both `up-*` recipes; make aborts on any earlier failing line, so no failed/aborted switch can reach the write (T3; spot-checked). |

P1/P2 are judgment-tier; the operator's acceptance is recorded in 02-SECURITY.md (T-02-02: disposition *accept*, non-blocking; R-02-07 with the acceptance rationale and future mitigations) — flagged here as accepted risk, not a silent pass.

### Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
| ---- | ---- | ------- | -------- | ------ |
| `Makefile` | 11, 17 | `… stop >/dev/null 2>&1 \|\| true` swallows a real stop failure before `up -d` proceeds | ⚠️ Accepted risk (not a blocker) | The 19:02:45Z report carried this as a blocker via gap 1; the operator accepted it as-is (R-02-07). Recorded here for auditability; the fail-loud-stop mitigation is noted in R-02-07. |
| — | — | TBD/FIXME/XXX/TODO/HACK/PLACEHOLDER debt markers in phase-touched files | none | Scanned Makefile, both `start_qwen.sh`, both service units, `docker-compose.yml`, `docker/entrypoint.sh`, READMEs, `.gitignore`, `.current-profile` — clean. |

### Human Verification (all closed by the operator — none outstanding)

| # | Item | Disposition |
|---|------|-------------|
| 1 | UAT 15 — live switch batch→single (health, one-at-a-time, state file) | **Closed by operator attestation** (02-UAT.md re-mark, 2026-11-28): "we confirmed single works a while ago. it's done" / "I already said single is fine confirmed." No re-test ordered. |
| 2 | UAT 16 — live argv re-observation of the KV pin (T7) | **Closed by operator deferral** (02-UAT.md re-mark): "you can't confirm the other one since it would end you" — a live switch would terminate the agent session this stack serves, so a re-observation is physically impossible, not merely inconvenient. T7 stands on the source chain (byte-stability proof above) with the 2026-09-17 live observation as the last observable evidence. |

No open human items remain — this is what permits `status: passed` (not `human_needed`).

### Gaps Summary

**No blocking gaps.** All three open gaps from the 19:02:45Z report were adjudicated by the operator on 2026-11-28 and are recorded in the project's decision ledger:

- **Gap 1** (VRAM-release gate off the compose path) — **accepted as-is** as a documented risk, not a code change: container-only host (no host-side `nvidia-smi`), 30s stop grace releasing VRAM on process death, the verbatim gate surviving in the systemd `ExecStartPre` units as the fail-loud path, and a recorded future mitigation (in-container GPU check). Recorded in PROJECT.md Key Decisions and 02-SECURITY.md T-02-02/R-02-07.
- **Gap 2** (no-arg/default contradiction) — **resolved by ruling**: explicit-only switching with the `batch` boot default (quick task 260917-2fz); the locked single-default is superseded; REQUIREMENTS.md SWITCH-03 was reworded so the requirement set (SWITCH-03, BOOT-02, Core Value) is now internally consistent, with no "defaults to single" wording remaining.
- **Gap 3** (`switch.sh` → Makefile surface) — **accepted as a verification override**: the Makefile `up-single`/`up-batch` targets (6c73792, re-merged upstream 6f5dbce; documented in PROJECT.md Key Decisions) are the documented successor of the removed script; the `overrides:` block in this file's frontmatter records the acceptance, and the 02-UAT/02-REVIEW/02-SECURITY re-marks are coherent with it.

The phase's final standing: the "remembers" half of the goal stands on verified persistence (T2/T3, P4, boot-hook read side wired and live). The "safely" half now stands on the accepted-risk record — one-profile-at-a-time in normal operation, the 30s stop grace releasing VRAM on process death, the fail-loud systemd gate as the remaining enforcer, and the in-container GPU check as the recorded future mitigation — rather than on the 120s `nvidia-smi` gate the pre-migration `switch.sh` carried. That residual is the operator's accepted risk, recorded where the milestone audit will find it.

**Milestone v1.0 close standing: passed, 9/9 (5 verified + 4 operator overrides), 0 behavior-unverified, 0 open human items.**

---

_Verified: 2026-11-28T23:31:31Z_
_Verifier: the agent (gsd-verifier)_
