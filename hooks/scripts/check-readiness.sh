#!/usr/bin/env bash
# check-readiness.sh
# Stop hook: block stop if relentless loop still has work.
# Exit 0 = allow stop. Exit 2 = block stop (stderr fed to Claude as reason).

set -euo pipefail

STATE_FILE=".relentless/state.json"

# No state file = not in relentless loop, allow stop.
if [[ ! -f "$STATE_FILE" ]]; then
  exit 0
fi

# Parse state with portable tools (no jq dependency required for basic read).
# Use python3 if available (macOS ships with it), else fall back to grep-based heuristic.
if command -v python3 >/dev/null 2>&1; then
  RESULT=$(python3 -c "
import json, sys
try:
    with open('$STATE_FILE') as f:
        s = json.load(f)
except Exception as e:
    print('allow')
    sys.exit(0)

if not s.get('active', False):
    print('allow')
    sys.exit(0)

checks = s.get('checks', {})
failing = [k for k, v in checks.items() if v == 'failing']
queue = s.get('scope_queue', [])
blockers = s.get('blockers', [])
round_n = s.get('round', 0)

if failing:
    print(f'block: checks failing: {failing}')
elif queue:
    print(f'block: {len(queue)} scope items remain')
elif blockers:
    print(f'block: {len(blockers)} blockers unresolved')
elif round_n < 5:
    print(f'block: only {round_n} rounds done, minimum 5 required')
else:
    print('allow')
" 2>/dev/null)
  REASON="$RESULT"
else
  # Fallback: grep-based heuristic. Less reliable, but works without python.
  if grep -q '"active": true' "$STATE_FILE" 2>/dev/null; then
    if grep -q '"failing"' "$STATE_FILE" 2>/dev/null; then
      REASON="block: failing checks detected"
    elif grep -q '"scope_queue"' "$STATE_FILE" 2>/dev/null && ! grep -q '"scope_queue": \[\]' "$STATE_FILE" 2>/dev/null; then
      REASON="block: scope queue not empty"
    else
      REASON="allow"
    fi
  else
    REASON="allow"
  fi
fi

if [[ "$REASON" == allow* ]]; then
  exit 0
else
  # Strip "block: " prefix for stderr message
  MSG="${REASON#block: }"
  echo "Relentless loop not done: $MSG. Continue working." >&2
  exit 2
fi