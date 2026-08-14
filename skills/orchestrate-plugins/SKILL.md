---
name: orchestrate-plugins
description: Use when invoking other installed Claude Code plugins from within the relentless loop. Triggers on "use other plugin", "delegate to plugin", "plugin-coordinator", "/relentless-dev:plugin-coordinator". Lists installed plugins and dispatches via Agent tool.
version: 1.0.0
---

# Plugin Orchestration Protocol

Use other installed plugins to leverage their specialized capabilities. Never reimplement what another plugin already provides.

## Discovery

Find installed plugins via:
1. Check `~/.claude/plugins/` directory for plugin folders
2. Read each plugin's `.claude-plugin/plugin.json` for name + description
3. Read each plugin's `commands/`, `agents/`, `skills/` for callable units

Build mental index: `{plugin-name: {description, callable: [...]}}`

## Invocation Patterns

### Slash Command
If target plugin has slash command: invoke directly as if user typed it.
Example: `/plugin-name:command-name args`

### Agent
If target plugin has agent: use `Agent` tool with `subagent_type: "plugin-name:agent-name"`.

### Skill
Skills auto-activate based on context. To force-activate, mention trigger phrases from skill description in current prompt.

## Coordination Strategy

When to delegate to other plugin:
- Specialized domain (DB migration, deploy, code review)
- Already-installed capability (don't reinvent)
- Parallelizable work (delegate, continue main work)

When NOT to delegate:
- Core loop logic (own it)
- Cross-cutting concern (state, check orchestration)
- Tight integration with main work (coupling cost > value)

## Invocation Example

```
User wants: "Add auth to webapp, then deploy to staging"

Step 1: Main loop builds auth feature, runs tests.
Step 2: Delegate deploy to deploy-plugin via Agent tool:
  Agent(subagent_type="deploy-plugin:staging-deployer", prompt="Deploy ./dist to staging with env from .env.staging")
Step 3: Verify deploy result, continue loop or mark done.
```

## State Coordination

When delegating:
1. Write clear, complete prompt with all context (delegate has no main session memory)
2. Specify output format expected
3. Merge result into main state file on return
4. If delegate fails, retry with refined prompt OR fall back to own implementation (do not block forever)

## Anti-Patterns

- **No "while I'm at it" delegation.** Delegate only when needed.
- **No circular delegation.** Plugin A delegates to Plugin B which delegates back to A. Detect, break cycle.
- **No silent fallback.** If delegate fails, surface to user, do not silently reimplement.
- **No scope explosion via plugins.** Each delegation must serve main loop goal.
