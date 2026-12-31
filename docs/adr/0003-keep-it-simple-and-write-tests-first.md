# 0003. Keep it simple and write tests first

- Status: Accepted
- Date: 2026-12-31

## Context

The developer wants every app to follow KISS and test-driven development, existing apps included. Until now, `STANDARDS.md` asked for tests with new logic but not before it, and said nothing general about simplicity.

## Decision

- `STANDARDS.md` starts with a **Principles** section that applies to every change in every app.
- Test first is required for logic, data, and bug fixes. Views may be built first and are covered by UI and snapshot tests before the merge.
- Existing code is brought in line when it's changed, not in one big rewrite.
- The `CLAUDE.md` of every app names both principles in one sentence and links to the details. The rules themselves live only in the kit.

## Consequences

- Apps that link to the `v1` tag get the rules, and later changes to them, once the tag moves.
- Nothing checks automatically that a test came first. Sessions and reviews have to pay attention to it.
- Apps that adopt only part of the standards have to list the principles as adopted.
