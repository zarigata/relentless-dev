---
name: expand-scope
description: Use when finding the next adjacent feature to build after current task completes. Triggers on "what's next", "expand", "1000x more", "scope expansion", "next feature". Invoked by relentless-builder on each loop iteration.
version: 1.0.0
---

# Scope Expansion Protocol

Goal: build 1000x more of the project base. Each scope item must deliver real user value, not decoration.

## Adjacency Categories

Find next items from these categories:

### 1. User-Facing Adjacency
What would the user do IMMEDIATELY after current feature? Trace the journey:
- Onboard (signup, first-run, tutorial)
- Configure (settings, preferences, customization)
- Recover (password reset, account recovery, undo)
- Share (export, invite, publish)

### 2. Failure-Mode Adjacency
What breaks when current feature used wrong?
- Invalid input handling
- Network failure
- Concurrent access
- Resource exhaustion
- Timeout
- Permission denied
- Rate limit hit

### 3. Integration Adjacency
What does this connect to?
- Other modules in the project
- External services (auth, payment, email, analytics)
- Import/export formats
- Webhooks/events

### 4. Observability Adjacency
How do we know it works?
- Logging (structured, with context)
- Metrics (counters, histograms)
- Tracing (request flow across services)
- Alerting (when bad thing happens)
- Audit log (who did what when)

### 5. Operational Adjacency
How do we ship + maintain?
- CI/CD pipeline
- Deploy script
- Rollback procedure
- Migration path
- Feature flag
- Backup/restore

### 6. Documentation Adjacency
Who needs to understand this?
- README quickstart (5 min to working state)
- API reference (every public function)
- Architecture decision record (why, not just what)
- Troubleshooting guide
- Example code

## Selection Criteria

For each candidate, score 0-3 on:
- **User value** (does it unblock real work?)
- **Prevents pain** (does it stop known failure mode?)
- **Buildable now** (is the foundation ready?)
- **Cost** (effort vs. value)

Sum score. Pick top item. Reject items scoring <4 total.

## Scope Queue Format

Append to state file:
```json
"scope_queue": [
  {"item": "...", "category": "user-facing|failure|integration|observability|operational|docs", "score": N, "reason": "..."}
]
```

Max 20 items. Beyond cap, surface to user via AskUserQuestion.

## Anti-Patterns

- **No pure decoration.** "Add gradient to button" = reject unless UI is core deliverable.
- **No premature optimization.** "Add caching layer" before measuring bottleneck = reject.
- **No speculative generality.** "Support 10 user roles" before validating 1 role is used = reject.
- **No yak-shaving.** "Refactor this dep" when not blocking = reject unless triggered by real pain.
- **No scope creep without user gate.** If new requirement emerges from build, surface to user, do not silently expand.

## When To Stop Expanding

Stop when ANY of:
- Scope queue reaches 20 items
- All adjacency categories covered at score >=6
- 100x line/code coverage of original ask achieved
- Token pressure detected
- User explicitly says stop expanding

Surface `done` condition to user, do not silently declare.
