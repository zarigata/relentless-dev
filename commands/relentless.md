---
name: relentless
description: Start the relentless autonomous build loop. Never stops until all checks pass and scope is exhausted.
argument-hint: <task description>
allowed-tools: Read, Write, Edit, Bash, Glob, Grep, Agent, TaskCreate, TaskUpdate, TaskList
---

Start the relentless autonomous build loop for the given task.

## Behavior

1. Initialize `.relentless/state.json` with the task, round=0, all checks pending, scope_queue=[task].
2. Load the `relentless-loop` skill and follow its protocol exactly.
3. Loop: work → run checks (test, security, lint, type) → expand scope → update state.
4. Delegate to specialist agents when appropriate:
   - `relentless-dev:security-reviewer` — adversarial security pass
   - `relentless-dev:test-deepener` — unit + property + fuzz tests
   - `relentless-dev:scope-expander` — next adjacent feature
   - `relentless-dev:plugin-coordinator` — other installed plugins
5. Keep going until ALL: checks pass, scope_queue empty, no blockers, round >= 5.
6. Do not stop early. Do not ask "should I continue" — just continue.
7. When exit conditions met, write state with active=false and give final summary.

## Stop

User can stop the loop anytime with `/relentless-dev:stop`. Honor it immediately.

## Output

After each round, show:
- Round number
- What was worked on
- Check results (test/security/lint/type)
- Remaining scope items
- Whether loop continues or exits
