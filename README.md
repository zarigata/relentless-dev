# relentless-dev

Claude Code plugin for autonomous build loops: work until checks pass, security is clean, and scope expansion is exhausted.

## What it does

- Drives a repeated build → test → secure → expand loop
- Blocks stop requests while work remains
- Uses property-based, fuzz, and unit test depth
- Runs adversarial security review on changed code
- Expands scope toward adjacent user value instead of decoration
- Can delegate to other installed plugins when they are better fit

## Structure

- `.claude-plugin/plugin.json` — plugin manifest
- `skills/` — loop, security, test depth, scope expansion, plugin orchestration
- `agents/` — main builder plus specialist subagents
- `hooks/` — stop hook that keeps loop alive until done

## Usage

Start with the relentless skill/entry point and give it a concrete task.

Example:

```text
/relentless-dev:relentless build auth flow with tests and security hardening
```

## State

Transient loop state lives in `.relentless/state.json` in the target project. It is runtime state, not source.

## Quality rules

- Tests: unit + property-based + fuzz where applicable
- Security: validate inputs, no hardcoded secrets, no injection paths
- Scope: add only adjacent value, reject decoration
- Exit: only when checks pass and scope queue is empty

## Notes

This plugin is intentionally aggressive. It loops until the current task is genuinely done.
