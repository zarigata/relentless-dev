---
name: security-audit
description: Use when reviewing code for security vulnerabilities, before declaring a round "secure", or when delegate security-reviewer sub-agent runs. Triggers on "security check", "audit", "non-hackable review", "vulnerability scan".
version: 1.0.0
---

# Security Audit Protocol

Code MUST be non-hackable. Apply this protocol every round before marking `security` check as passing.

## Mandatory Review Checklist

For every changed file, verify:

### Input Validation
- All external input (user, network, file, env) validated at trust boundary
- Type checks + range checks + format checks (whitelist over blacklist)
- Length limits enforced BEFORE parse
- Encoding specified (UTF-8 explicit)

### Injection Prevention
- SQL: parameterized queries only, no string concat
- Shell: argv arrays, no `eval`, no unquoted variable expansion
- HTML/JS: context-appropriate escaping, no `innerHTML` with user data
- Path: no `..` traversal, resolve + check is within allowed root
- Template: auto-escape on, manual escape only for known-safe contexts

### Secret Hygiene
- No hardcoded credentials, API keys, tokens in source
- `.env` in `.gitignore`, example file (`.env.example`) with placeholders only
- Secrets loaded via env var or secret manager, never logged
- Error messages must not leak secrets

### Auth & Authz
- Auth check on every protected endpoint, not just at router level
- Default deny: missing permission = reject
- IDOR: every object access checks owner/permission
- Session: regenerate ID on login, expire on logout, httpOnly + secure + sameSite cookies

### Dependency Safety
- No new dep without checking: maintenance status, known CVEs, license, size
- Pin versions (lockfile committed)
- `npm audit` / `pip-audit` / equivalent clean before declaring pass

### Cryptography
- TLS for all network (no plaintext secrets on wire)
- Modern algorithms only (AES-GCM, not AES-CBC; Argon2/scrypt/bscrypt, not MD5 for password)
- Random via crypto-safe source, never `Math.random` for security

### Error Handling
- Fail closed: error path = deny/deny-by-default
- No stack trace to client
- Errors logged with enough context to debug, not enough to leak

### Concurrency
- No race on shared mutable state
- Locks around file/network/auth state
- TOCTOU: check-then-use guarded by atomic op where possible

## Output Format

When invoked, return:
```json
{
  "verdict": "pass|fail",
  "critical": [{"file": "path", "issue": "..."}],
  "high": [...],
  "medium": [...],
  "low": [...]
}
```

`fail` if any critical or high present. `pass` only when all critical/high resolved.

## Adversarial Mode

Run by `security-reviewer` sub-agent. The sub-agent MUST:
- Attempt to break the code, not just verify it works
- Look for what author missed, not what author wrote
- Assume hostile input on every entry point
- Test auth bypass, injection, race, secret leak paths explicitly

If sub-agent finds nothing, run a second sub-agent with different prompt to avoid single-lens blind spot. Two passes required before `pass` verdict.
