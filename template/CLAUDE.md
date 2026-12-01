# {{APP_NAME}}

{{ONE_LINE_DESCRIPTION}}

This app follows the appbieger Mac app standards: https://github.com/appbieger/mac-app-kit/blob/v1/STANDARDS.md (kit version 1). Read them at the start of every session. They cover language, technology, tests, screenshots, release, ADRs, and working rules. Rules in this file only add to them or, with an ADR, deviate from them.

Roadmap and scope: `docs/roadmap.md`. Architecture: `docs/architecture.md`. Decisions: `docs/adr/`.

## App-specific rules

- Core logic that needs unit tests: {{CORE_LOGIC}}
- Test against the developer's own devices, with test addresses kept out of the repository.
