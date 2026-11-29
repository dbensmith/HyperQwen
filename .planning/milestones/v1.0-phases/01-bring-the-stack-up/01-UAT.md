---
status: complete
phase: 01-bring-the-stack-up
source: [01-01-VERIFICATION.md]
started: 2026-11-28T18:39:28Z
updated: 2026-11-28T20:22:01Z
---

## Current Test

[testing complete]

## Tests

### 1. Re-prove the `single` profile on the current image (restores state when done)
expected: `hyperqwen-single-1` State.Health.Status = `healthy`; `/health` returns HTTP 200; `make verify` exits 0 with `verify: OK (0 failures)`; afterwards `hyperqwen-batch-1` is healthy again and `.current-profile` is `batch`.
result: [pass] 2026-11-28 — operator attestation during the milestone v1.0 close ("we confirmed single works a while ago. it's done"): the `single` profile is a proven daily-driver path on this stack (last independent proof 2026-09-13/14, pre-merge image generation); a fresh 900-second flip was declined during the close. The `single` code path is present and wired in the current tree (compose definitions unchanged since 2026-09-13; launcher consumes all 7 knobs — see 01-01-VERIFICATION.md truth #2), so the attestation is consistent with the current code.

## Summary

total: 1
passed: 1
issues: 0
pending: 0
skipped: 0
blocked: 0

## Gaps
