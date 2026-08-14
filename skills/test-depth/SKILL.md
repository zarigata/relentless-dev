---
name: test-depth
description: Use when generating tests with property-based + fuzz + unit coverage. Triggers on "deep test", "property test", "fuzz test", "test generation", "/relentless-dev:test-deepener".
version: 1.0.0
---

# Test Depth Protocol

Tests must catch real bugs. Apply three layers: unit, property-based, fuzz. Quality over count.

## Layer 1: Unit Tests

Per code change, write tests for:
- Happy path (1+ test)
- Each documented edge case (1 test per case)
- Each error path (1 test per case)
- Boundary conditions (0, 1, max, empty, null where type permits)

Naming: `test_<unit>_<scenario>_<expected>`. One assertion focus per test (multiple asserts OK if all on same outcome).

## Layer 2: Property-Based Tests

For functions that take input and produce output:
- Identify invariants that MUST hold for ALL valid input
- Generate random valid input, verify invariant
- Library: `fast-check` (JS/TS), `hypothesis` (Python), `quickcheck` (Haskell/Rust native)

Example invariants:
- `serialize(deserialize(x)) == x` (round-trip)
- `sort(sort(x)) == sort(x)` (idempotence)
- `f(f(x)) == f(x)` (idempotence for pure ops)
- Length/output relationship (e.g. `len(compress(x)) <= len(x)`)
- No exception for any valid input in domain

Minimum 100 generated cases per property. Failure = shrink to minimal counterexample, write as regression test.

## Layer 3: Fuzz Tests

For functions that parse/accept untrusted input:
- Generate random/malformed input
- Run target function
- Assert: no crash, no panic, no unhandled exception, no infinite loop (with timeout)
- Library: `afl++`, `libfuzzer` (C/C++/Rust), `atheris` (Python), `jazzer.js` (JS)

Run fuzz for minimum 10 seconds per target before declaring pass. Crashes = fix + add regression test from corpus.

## Anti-Patterns

- **No trivial assertions.** `assertTrue(x is not null)` adds no value. Test behavior, not type.
- **No copy-paste tests with different numbers.** If 5 tests only differ by input value, use property-based.
- **No snapshot tests for logic.** Snapshot OK for UI/serialization, NOT for pure logic.
- **No flaky tests.** If test relies on timing/network/order, fix the test or fix the code. Never `sleep()` to mask race.
- **No mocking what you don't own.** Wrap external dep behind interface, mock the interface.

## Test File Layout

Mirror source structure:
```
src/foo/bar.py  →  tests/foo/test_bar.py
src/foo/bar.ts  →  src/foo/bar.test.ts (co-located)
```

Co-located preferred for new TS/JSX. Mirrored preferred for Python/Go.

## Coverage Target

- 90% line coverage on changed files
- 100% branch coverage on auth, secret, payment, parsing code paths
- Coverage below target = fail test check, do not proceed to next round

## Failure Handling

Test fail = STOP. Do not "mark as expected" without fixing. Do not skip. Either:
- Fix code to match test (correct intent)
- Fix test to match code (if test was wrong)
- Document the disagreement explicitly, escalate to user

Never disable a failing test to make CI pass.
