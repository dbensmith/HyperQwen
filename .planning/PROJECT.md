# Qwen3.8-27B Deployment (Single-3090)

## What This Is

This repo builds a patched-vLLM serving stack for Qwen3.8-27B on one
RTX 3090, with two mutually-exclusive serving modes (single-user low-latency
via MTP/DFlash2 speculative decoding, and batch high-throughput) exposed as
Docker Compose profiles (`single`, `batch`). Milestone v1.0 made that stack
the daily driver on this machine: `batch` is the default (and the profile
currently running), explicit switching is `make up-single` / `make up-batch`
(the original one-command `switch.sh` was removed when the upstream vLLM
0.33.0 alignment landed, `6c73792`), and whichever mode was last selected
comes back up automatically when the WSL2 distro reboots — via a
chezmoi-managed `/etc/wsl.conf [boot]` wrapper, not systemd units (this WSL
distro has no systemd as PID 1).

## Core Value

The 3090 always comes back serving requests after a reboot, in whichever mode
(single-user or batch) was last selected — with batch as the safe default
until a mode is explicitly chosen.

## Requirements

### Validated

- ✓ vLLM patched and containerized for Qwen3.8-27B on one RTX 3090 (0.28.0 era at project start; vLLM 0.33.0 series at v1.0) — v1.0
- ✓ `docker-compose.yml` with `prepare` / `single` / `batch` profiles, `restart: unless-stopped` — v1.0
- ✓ `single-user/` and `batch/` launcher scripts, READMEs, env knobs — v1.0
- ✓ `verify.sh` install/runtime correctness gate — v1.0
- ✓ Model downloaded/quantized; both profiles reach Compose `healthy` and pass `verify` on this machine (Phase 1; `single` re-attested 2026-11-28) — v1.0
- ✓ Explicit profile switching stops the other profile, starts the chosen one, and persists the choice (shipped as `make up-single`/`up-batch`; the original `switch.sh` form was removed by the 0.33.0 alignment, risk of the dropped VRAM gate accepted 2026-11-28) — v1.0
- ✓ WSL boot hook starts the last-persisted profile, defaulting to `batch` (reboot proof 2026-09-18; 15 successful boot-hook runs Nov 15–24) — v1.0
- ✓ Boot hook follows the existing chezmoi `/etc/wsl.conf [boot]` wrapper pattern, no systemd dependency (045 template; idempotent re-apply) — v1.0

### Active

- [ ] (none yet — v1.0 shipped 2026-11-28; the next milestone defines the active set)

### Out of Scope

- Bare-metal venv + `qwen-serving.service` systemd units as the primary path — this WSL distro has no systemd as PID 1; Compose + Docker's own restart policy is the deploy vehicle instead. The `.service` files stay in the repo as a reference/alternate path for systemd-capable hosts.
- Running both `single` and `batch` simultaneously — one GPU, one profile at a time.
- Automating the *initial* Docker daemon start inside an agent sandbox session — starting `dockerd` requires interactive sudo; the user runs that step manually.

## Context

- **Platform:** WSL2 (no systemd as PID 1 — confirmed `ps -p 1` is `init(WLinux)`), NVIDIA RTX 3090 (24GB), Docker via `service docker start`.
- **Existing WSL boot pattern:** `/etc/wsl.conf` `[boot] command = "/usr/local/bin/paseo-boot-start"`, managed by chezmoi (`~/.local/share/chezmoi/.chezmoiscripts/run_onchange_after_04-wsl-boot-paseo.sh.tmpl`). That wrapper already starts the Docker service on GPU hosts (`.has_nvidia_gpu`) before starting the Paseo daemon as the login user via `su -l`. The qwen boot hook should extend or follow this same wrapper convention rather than introducing a second, conflicting boot mechanism.
- **Sibling repo convention:** `agent-selfhosted` (`~/repos/agent-selfhosted`) runs its own model stack via plain `docker-compose.yml`, no systemd — confirms Compose + Docker restart policy is the established local convention for GPU-model serving on this machine, not systemd units.
- **Docker daemon note:** not running by default in a bare agent-sandbox shell. `sudo service docker start` now has passwordless sudo, but can still fail with `ulimit: error setting limit (Invalid argument)` on a fresh WSL2 session — see docs/docker.md WSL2 notes item 6 (a `/etc/security/limits.d/99-docker-nofile.conf` pin, applied once from a real terminal, fixes it).
- **Upstream docs checked (DeepWiki, syv-ai/qwen38-27b-rtx3090):** confirms no existing systemd/boot-autostart guidance is published upstream — this is genuinely new ground for the repo, not a documented-but-unused feature. Also surfaces WSL2 knobs worth setting in `.env` when bringing the stack up: `GPU_UTIL=0.93` (vs. default `0.972`, to account for WSL2 VRAM overhead) and disabling `expandable_segments:True` if CUDA allocation errors appear on this driver.
- **State after v1.0 (2026-11-28):** serving path is the upstream vLLM 0.33.0 series (merged 2026-11-25, `6f5dbce`); this host is container-only for the GPU (no host-side `nvidia-smi` — host helpers added `1f0a7f6`), so the 120s VRAM-release gate can only run on the systemd path (non-primary here); `batch` is the daily driver (45+ h continuous uptime at close); 15 successful boot-hook runs since Nov 15.

## Constraints

- **Platform:** No systemd as PID 1 on this WSL distro — any boot automation must use the `/etc/wsl.conf [boot]` mechanism, not `systemctl enable`.
- **Hardware:** Single RTX 3090 (24GB VRAM) — single and batch profiles are mutually exclusive, never run concurrently.
- **Sandbox:** `sudo service docker start` has passwordless sudo now (scoped to `service docker {start,stop,restart,status}`), but a fresh WSL2 session can still fail on a kernel-level `ulimit` rejection — see docs/docker.md WSL2 notes item 7. The PAM-limits fix for that needs unrestricted sudo + a real terminal + session restart, which an agent session cannot do; everything downstream of a fixed session is unblocked.

## Key Decisions

| Decision | Rationale | Outcome |
|----------|-----------|---------|
| Deploy via Docker Compose profiles, not bare-metal venv + systemd units | This WSL distro has no systemd; Compose + `restart: unless-stopped` + Docker's existing boot-start already covers most of the auto-restart behavior | ✓ Good |
| Explicit `make up-single\|batch` profile targets (`Makefile`), not "whatever was running wins" | User wants deliberate mode selection with a persisted choice, not implicit state inferred from container status. After the HyperQwen vLLM 0.32.0 merge, the old `switch.sh` and a temporary wrapper were removed: the upstream Makefile targets stop the other profile and persist `.current-profile`, and the stale 0.28-era `KV_MEM` pin is gone. Adopted and proven as the v1.0 switching surface (Phase 2, 9/9 verified 2026-11-28). | ✓ Good |
| Default profile is `batch` on first run | Quick task 260917-2fz (2026-09-17) made batch the current default; boot follows the same fallback (`make up-batch`) | ✓ Good |
| Boot autostart follows the existing chezmoi `/etc/wsl.conf [boot]` wrapper pattern | Consistency with the Paseo daemon boot hook already on this machine; avoids introducing systemd as a second, unsupported autostart mechanism. The wrapper now calls `make up-<profile>` so the Makefile is the single switch/start path. Proven in v1.0: reboot evidence 2026-09-18 plus 15 successful boot-hook runs Nov 15–24, idempotent re-apply. | ✓ Good |
| Qwen3.8-Flash-Next, if adopted, runs natively on Windows (Unsloth Desktop), not WSL | 64 GB host RAM and direct NVMe access avoid WSL's 56 GB cap and the VHDX/9p storage path for a 75+ GB disk-streamed MoE; Unsloth Desktop also enables MTP automatically. WSL remains the automation path for the 27B Docker stack. | ✓ Decided 2026-11-03 — not executed |
| Compose switch path runs without the 120s nvidia-smi VRAM-release gate (accepted 2026-11-28, v1.0 close) | The host is container-only for the GPU (no host-side nvidia-smi), so the old `switch.sh`/systemd `ExecStartPre` polling loop cannot run in its original form; the 30s `stop_grace_period` releases VRAM when the outgoing vLLM process dies, and a stuck stop surfaces as a health failure rather than silent dual-serve (the outgoing container simply keeps serving). The `qwen-serving.service` units remain the only gated path (non-primary on this distro). Residual risk accepted: a truly stuck outgoing profile could let the new profile size its KV pool against unreleased VRAM (the documented "permanently shrunk KV pool" failure mode); mitigations available later are a fail-loud stop or an in-container GPU check. | ✓ Risk accepted 2026-11-28 |

## Evolution

This document evolves at phase transitions and milestone boundaries.

**After each phase transition** (via `/gsd-transition`):
1. Requirements invalidated? → Move to Out of Scope with reason
2. Requirements validated? → Move to Validated with phase reference
3. New requirements emerged? → Add to Active
4. Decisions to log? → Add to Key Decisions
5. "What This Is" still accurate? → Update if drifted

**After each milestone** (via `/gsd-complete-milestone`):
1. Full review of all sections
2. Core Value check — still the right priority?
3. Audit Out of Scope — reasons still valid?
4. Update Context with current state

---
*Last updated: 2026-11-28 after v1.0 milestone*
