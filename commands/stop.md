---
name: stop
description: Stop the relentless loop immediately. Sets state active=false, preserves progress for resume.
argument-hint: [optional reason]
allowed-tools: Read, Write, Bash
---

Stop the relentless autonomous build loop immediately.

## Behavior

1. Read `.relentless/state.json`.
2. Set `active=false`.
3. Preserve round, checks, scope_queue, scope_done, blockers — do NOT clear them.
4. Write state.
5. Give a brief summary: what's done, what remains (for next resume), how to resume (`/relentless-dev:relentless` picks up state automatically).

## Note

This is the only sanctioned way to stop the loop. The Stop hook will no longer block once active=false.
