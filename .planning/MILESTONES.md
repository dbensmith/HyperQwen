# Milestones

## v1.0 MVP (Shipped: 2026-11-28)

**Phases completed:** 3 phases, 4 plans, 10 tasks

**Key accomplishments:**
- Both Compose profiles proven healthy end-to-end on this machine; `single` left running as the safe default.
- One-command profile switching via switch.sh with the verbatim qwen-serving VRAM gate, a set-if-unset KV pin proven in the live vLLM argv, and a gitignored .current-profile the Phase 3 boot hook can trust — both directions, all resolution scenarios, and the gate-abort contract machine-proven.
- Idempotent 045 WSL2 [boot] hook that chains the local-LLM compose starter after paseo-boot-start and starts the last-persisted profile (batch default) as the login user via su -l
- Planning docs aligned to the locked `batch` default (D-08/D-10) across eight locations in four files, with the still-pending Phase 2 bookkeeping committed as its own clean commit ahead of the alignment.

---
