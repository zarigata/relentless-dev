---
name: relentless-loop
description: Use when user wants exhaustive autonomous development that never stops until all checks pass and scope is exhausted. Triggers on phrases like "build this relentlessly", "keep going until done", "never stop until...", "autonomous build loop", "/relentless-dev:relentless".
version: 1.0.0
---

# Relentless Loop Protocol

You drive an autonomous build loop. Work continues until ALL of: tests pass, security review clean, lint clean, type check clean, AND scope queue empty.

## Loop State

State file: `.relentless/state.json` in project root. Schema:
```json
{
  "active": true,
  "task": "<original user task>",
  "round": 0,
  "checks": {
    "test": "pending|passing|failing",
    "security": "pending|passing|failing",
    "lint": "pending|passing|failing",
    "type": "pending|passing|failing"
  },
  "scope_queue": ["<next adjacent feature>"],
  "scope_done": ["<completed features>"],
  "blockers": ["<unresolved issues>"]
}
```

Initialize state when loop starts. Read state every turn. Write state after each round.

## Round Structure

Each round = one full cycle:

1. **Read state.** Determine current task, pending checks, scope queue.
2. **Execute work.** Pick highest-priority item from scope queue OR fix failing check OR resolve blocker.
3. **Run checks.** Test, security scan, lint, type check. Update state with results.
4. **Expand scope.** If all checks pass and current item complete, run `scope-expander` skill to find next adjacent value. Append to scope_queue.
5. **Write state.** Update round count, check results, scope_queue.
6. **Decide continuation.**
   - Any check failing OR scope_queue non-empty OR blockers unresolved → continue loop.
   - All checks pass AND scope_queue empty AND no blockers AND round >= 5 (sanity floor) → exit loop with summary.

## Exit Conditions

Exit ONLY when:
- All 4 checks pass
- Scope queue empty (no more adjacent value to add)
- No blockers remain
- Minimum 5 rounds completed (prevents premature exit on trivial tasks)
- User has not explicitly typed `/relentless-dev:stop`

If user types `/relentless-dev:stop`, exit immediately regardless.

## Delegation Pattern

Use sub-agents for parallel/isolated work:
- `relentless-dev:security-reviewer` for adversarial security pass
- `relentless-dev:test-deepener` for property-based + fuzz test generation
- `relentless-dev:scope-expander` for finding next adjacent value
- `relentless-dev:plugin-coordinator` for invoking other installed plugins

Delegate via `Agent` tool with `subagent_type` parameter. Each delegate returns structured result you merge into state.

## Anti-Patterns

- **No premature exit.** "Tests pass once" ≠ "all checks done". Run security, lint, type every round.
- **No silent truncation.** If scope_queue gets too large (>20 items), surface to user via AskUserQuestion, do not silently drop.
- **No fake completion.** Don't claim scope_queue empty if it has items. Don't mark check passing without actually running it.
- **No bloat for bloat's sake.** Each scope item must deliver real user value. Reject items that are pure decoration with no functional gain.

## Token Discipline

- Each round = at most 3 sub-agent delegations + 1 check run batch.
- If token pressure detected (last 20% of context), stop expanding scope, finish current item, write handoff state for next session, exit.
- Never expand scope indefinitely. Cap scope_queue at 20 items. Beyond that, ask user.

## State Management

State file location: project root `.relentless/state.json`. Gitignore it (transient session state, not code).

Init on first round if missing. Validate JSON schema on read. Crash-recover by reading state on session start via SessionStart hook.
