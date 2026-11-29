# Project Retrospective

*A living document updated after each milestone. Lessons feed forward into future planning.*

## Milestone: v1.0 — MVP

**Shipped:** 2026-11-28
**Phases:** 3 | **Plans:** 4 (01-01, 02-01, 03-01, 03-02) + 1 quick task | **Tasks:** 10

### What Was Built
- A Qwen3.8-27B serving stack on one RTX 3090 that is the daily driver on this machine: both Compose profiles (`single` low-latency, `batch` high-throughput) reach Compose `healthy` and pass `verify`; `batch` is the default and the running profile.
- Explicit profile switching shipped as `make up-single` / `make up-batch` (the original one-command `switch.sh` form was removed by the upstream vLLM 0.33.0 alignment, `6c73792`), carrying the verbatim qwen-serving VRAM-release gate and a set-if-unset `--kv-cache-memory` pin proven stable in the live vLLM argv; the choice persists to a gitignored `.current-profile`.
- A WSL2 boot-autostart hook (chezmoi-managed `/etc/wsl.conf [boot]` 045 wrapper, idempotent) that chains the local-LLM compose starter after `paseo-boot-start` and starts the last-persisted profile (`batch` default) as the login user — no systemd dependency.
- Serving aligned to the upstream vLLM 0.33.0 series (merged `6f5dbce`), with container-only host handling (no host-side `nvidia-smi` on this host).

### What Worked
- Carrying the verbatim qwen-serving VRAM gate and the set-if-unset KV pin across the upstream alignment: byte-identical KV lines between the 2026-09-17 proof tree and the current file, so restart-to-restart KV-pool sizing stayed stable without re-derivation.
- The idempotent 045 boot-hook wrapper: 15 successful boot-hook runs (Nov 15–24) with zero manual intervention, and the boot-hook installer itself stayed zero-pending in the live-session dotfiles.
- A clear GSD verification model: all three phases closed `passed` (7/7, 9/9, 8/8) with a documented accept-as-is / override-with-attestation path for the four deliberate divergences, keeping the close auditable.

### What Was Inefficient
- A ~2-month gap (Sep 6 → Nov 28) between build and close, driven by the upstream vLLM 0.33.0 alignment landing in Nov; it forced a full re-verification of all three phases before close rather than a lightweight confirm.
- The switch.sh → Makefile migration (upstream `6c73792`) made the Phase 2 switching surface stale, requiring a documented "accept as-is" for the VRAM-release gate on the compose path and a reword of SWITCH-03.
- Hitting the OpenCode Go weekly model limit mid-close forced a one-shot re-dispatch of the verifier on the self-hosted Qwen model.

### Patterns Established
- Compose `single`/`batch` profiles as the switching surface; `make up-*` as the single documented switch/start path; gitignored `.current-profile` as the state the boot hook trusts.
- chezmoi-managed `/etc/wsl.conf [boot]` wrapper (045, idempotent re-apply) as the WSL2 autostart pattern — no systemd on this distro.
- "Accept as-is" with the residual risk named and filed (PROJECT.md Key Decisions + SECURITY threat) plus override-with-attestation for live-system divergences, as the auditable way to close over a deliberate non-ideal state.

### Key Lessons
1. When an upstream dependency changes a core surface (switch.sh removed in the 0.33.0 alignment), re-verify every dependent phase before closing — the earlier build artifacts are no longer evidence.
2. A documented, explicit accept-as-is (with the residual risk named and filed) is cleaner than silently diverging; it made the v1.0 close fully auditable.
3. Live-system UAT (a live profile flip, `wsl --shutdown`) is not safely re-runnable inside a shared working session; attestation + source-verification is the right fallback, and it must be labeled an override, not a pass.

### Cost Observations
- Model mix: predominantly the self-hosted `qwen3.8-27b` (verifier re-dispatch after the OpenCode Go weekly limit); OpenCode Go models for earlier planning/execution. Exact split not tracked.
- Notable: the close was verification-bound, not build-bound — most of the Nov effort re-verified already-built behavior against the 0.33.0 tree rather than building new behavior.

---

## Cross-Milestone Trends

### Process Evolution

| Milestone | Sessions | Phases | Key Change |
|-----------|----------|--------|------------|
| v1.0 | 4 plans + 1 quick (Sep 6–18 build; Nov 15–28 re-verify/close) | 3 | First milestone: established the GSD SDD loop (discuss → plan → execute → verify) and the accept-as-is / override-attestation pattern for live-system divergences. |

### Cumulative Quality

| Milestone | Tests | Coverage | Zero-Dep Additions |
|-----------|-------|----------|-------------------|
| v1.0 | 24 verification checks passed (7/7, 9/9, 8/8) + the `verify` install/runtime gate | n/a (deployment/ops repo, not a code-coverage target) | 0 new runtime deps (compose / Makefile / scripts / docs only) |

### Top Lessons (Verified Across Milestones)

1. (Single milestone so far — not yet cross-verified. Carry forward into v1.1 planning: re-verify dependent phases after any upstream surface change; document accept-as-is divergences explicitly rather than silently diverging.)
