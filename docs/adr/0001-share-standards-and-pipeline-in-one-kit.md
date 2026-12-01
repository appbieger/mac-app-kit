# 0001. Share standards and the release pipeline in one kit repository

- Status: Accepted
- Date: 2026-12-01

## Context

XHome Menue established guidelines, a test workflow, and a fastlane release pipeline. The next apps, starting with a traffic monitor for UniFi and FRITZ!Box, need the same setup. Copying it creates diverging versions.

## Decision

- `mac-app-kit` is a public repository that holds `STANDARDS.md`, reusable GitHub Actions workflows, a shared Fastfile, and a template for new apps.
- Apps call the workflows with `uses: appbieger/mac-app-kit/.github/workflows/<name>.yml@v1` and import the Fastfile with `import_from_git`.
- Apps copy only the template files that must live in the app (caller workflows, issue templates, `CLAUDE.md`, standard ADRs, metadata).
- The kit uses semantic versioning. The major tag `v1` moves to the newest compatible release.
- A Claude skill (`mac-app-standard`) points sessions to this repository and its rules.

## Consequences

- One place to fix the pipeline for all apps.
- The kit must stay public, because apps load it during CI.
- Changes to the kit can break every app at once, so test them on one app before moving `v1`.
