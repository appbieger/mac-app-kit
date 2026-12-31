# Mac app standards

The single source of truth for how appbieger builds, tests, and ships macOS apps. Every app repository links to this file from its `CLAUDE.md`. Change a rule here, not in an app.

Version: 1.8.1 (2026-12-31). Derived from XHome Menue.

## Principles

Two principles apply to every change in every app, new or old. If another rule in this file leaves a choice open, they decide.

**Keep it simple (KISS)**

- Choose the simplest solution that does what is needed today. Don't build for needs nobody has yet.
- Before adding code, check whether something can be removed, reused, or done with what Apple's frameworks already offer.
- Add an abstraction, a setting, or a layer only when a second real case needs it.
- Simple also means simple to use: fewer steps, fewer options, plain words.
- Simple never means leaving out error handling, protection against data loss, security, or accessibility.

**Test first (TDD)**

- For logic and data (calculations, parsing, storage, sync, state), write the test first and see it fail for the expected reason. Then write just enough code to pass it, and clean up while the tests stay green.
- A bug fix starts with a test that reproduces the bug.
- Views and layout may be built first. Cover them with UI and snapshot tests before the merge, and move logic out of views so it can be tested first.
- A throwaway experiment needs no tests. Delete it, then build the real version test first.
- A test checks behavior, not how the code is built inside.

**Existing code**

- Don't rewrite working code only to follow these principles. Apply them to the part you change: if its behavior has no test yet, write one that pins it down before changing it.
- Put larger simplifications in `IDEAS.md` or an issue instead of mixing them into another change.

## Product and business model

- The source code is public on GitHub under the MIT License from the first commit.
- A signed build is sold in the Mac App Store for a few euros. Anyone can build it from source for free.
- The app name and icon aren't covered by the MIT License. The README says so.
- No tracking and no analytics. Data goes only to the user's own devices and services.
- Build only what the MVP in `docs/roadmap.md` lists. Put extra ideas in `IDEAS.md`.

## Register the app

- Every public repository that uses this kit, through its standards, workflows, or Fastfile, has a line in [`APPS.md`](https://github.com/appbieger/mac-app-kit/blob/main/APPS.md) in this repository.
- Add the line when the app starts to use the kit. Update it when the repository is renamed, stops using the kit, or starts or stops using self-hosted runners.
- If a session finds that its app isn't listed, it adds the line itself.
- Only public repositories go into `APPS.md`, because everyone can read it. Private repositories go into the developer's private list. Never name them, or the place of that list, in this repository. If you don't know where the list is, ask the developer.
- Before a change to the kit that affects apps, go through both lists.

## Support

- Bugs and feature requests go to GitHub Issues, with the templates from this kit.
- Setup questions go to GitHub Discussions.
- There is no email support. The README, the App Store support page, and the website say so.
- The app has a **Give feedback** menu item that opens a prefilled GitHub issue (`Feedback.swift` from the template).
- Hardware or services the developer can't test are marked as community-supported, without warranty.

## Language

- Code, identifiers, comments, commit messages, ADRs, and developer docs are in English.
- UI strings never live in code. They go in a String Catalog (`Localizable.xcstrings`) with German and English from the first version.
- The user guide exists in English (`docs/user-guide.md`) and German (`docs/benutzerhandbuch.md`).
- Private notes (product concept, business) live in a separate private repository and may be in German.
- Follow the Swift API Design Guidelines.

## Technology

- Deployment target: macOS 14 Sonoma.
- Swift and SwiftUI, Apple frameworks only. A third-party dependency in the app needs an ADR. Test-only and build-only tools (swift-snapshot-testing, fastlane) are allowed exceptions.
- Menu bar apps use `MenuBarExtra` and have no Dock icon.
- App Sandbox on, only the entitlements the app needs.
- Credentials live in the Keychain, never in files, `UserDefaults`, or the repository.
- Every app has a built-in offline demo mode. See **Demo mode**.

## Demo mode

Every app has a demo mode with example content, from the first version. Users, App Review, UI tests, and all automatic screenshots use it.

- Users can start it in the app, without an account, a device, or the Terminal: on the first start and later from a menu. The app shows that it's a demo and has a way out.
- The launch argument `-demo` starts the app in the demo and keeps it there, for UI tests and screenshots.
- The demo works offline and has its own storage and settings. It never reads or changes the user's real data.
- Every demo starts with the same fresh example content.
- The example content is invented, in German and English, and shows every main feature. It never contains real names, addresses, prices, or files, not even the developer's own.
- Screenshots never show real data.
- Tests check that the demo leaves real data alone.

## Tests

- New or changed core logic starts with a failing unit test (XCTest or Swift Testing), see **Principles**.
- Main flows have UI tests that run in demo mode.
- The app's own views have snapshot tests in light and dark mode, German and English. Record reference images only for intended UI changes, on the CI runner's macOS version, and say so in the commit.
- No fixed coverage percentage. Coverage of the core logic must not drop.
- GitHub Actions runs all tests with coverage on every push to any branch (reusable workflow `tests.yml`). Only `main` commits screenshots.
- Run only unit and snapshot tests locally before a commit. UI tests run on GitHub Actions, because they take over the mouse and keyboard of the developer's Mac.
- Push the branch and wait until its run on GitHub Actions is green before merging into `main`.
- Never commit with failing tests.

## Self-hosted runners

A self-hosted GitHub Actions runner always runs in a virtual machine, never directly on a Mac. This applies to every Mac, also to one that does nothing else.

- UI tests take over the mouse and keyboard. In a virtual machine they don't disturb anyone, and nothing on the Mac disturbs them.
- A job can run any code. In a virtual machine it doesn't reach the files, the Keychain, or the accounts of the Mac.
- Runners for public and private repositories never share a virtual machine. Code from a pull request to a public repository must not reach a private one.
- `scripts/register-runners.sh` runs inside the virtual machine. It stops if it's started directly on a Mac. Don't work around that.
- macOS allows at most two running macOS virtual machines per Mac. Plan the repositories around that instead of falling back to a runner on the Mac itself.
- Before you add, move, or rename runners or their labels, check which workflows use them and whether another session is already working on it.
- This repository is public. Names of machines, addresses, and tokens don't belong here.

## Screenshots and user guide

- `ScreenshotUITests` captures every screen in demo mode, in both languages and appearances, with names like `en-light-02-setup-welcome`.
- CI exports them to `docs/screenshots/<language>-<appearance>/` and commits changes back with `docs: update screenshots [skip ci]`.
- App Store screenshots are composed locally on a Retina Mac into `fastlane/store/` and committed after a visual check. This takes over the screen, so ask for a good moment first.
- Every user-visible change updates both user guides and the screenshot list in the same commit.

## Release

- App Store texts live in `fastlane/metadata/<locale>/` for `de-DE` and `en-US`, plus `review_information/notes.txt` with demo-mode instructions for the reviewer.
- A tag `vX.Y.Z` starts the reusable `release.yml` workflow. It builds, signs, and uploads build, texts, and screenshots to App Store Connect through the shared Fastfile.
- Submitting for review stays a manual step in App Store Connect.
- Signing certificates and the App Store Connect API key are GitHub secrets in the `app-store` environment, never in the repository. `scripts/set-release-secrets.sh` sets them from the Keychain. The provisioning profile is fetched with the API key.

## Architecture decisions

- Write an ADR in `docs/adr/` before any change to architecture, dependencies, security, or distribution. Use `docs/adr/template.md`.
- New apps start with the standard ADRs 0001 to 0008 from the template. App-specific ADRs start at 0009.
- Never rewrite an accepted ADR. Supersede it and set the old one to `Superseded`.
- To deviate from these standards, write an ADR in the app first and ask for approval. If the deviation should apply to every app, change this file instead.

## Branches

Based on [GitHub Branching Name Best Practices](https://dev.to/jps27cse/github-branching-name-best-practices-49ei).

- `main` is the only long-lived branch. It always builds and its tests pass.
- Every change starts on its own branch from `main` and is deleted after it's merged.
- A branch name is a prefix, a slash, and a short description: `<prefix>/<description>`.
- The prefix says what the branch is for:

  | Prefix | For |
  |---|---|
  | `feature/` | New features |
  | `bugfix/` | Bug fixes |
  | `hotfix/` | Urgent fixes for a released version |
  | `design/` | UI and UX changes |
  | `refactor/` | Better code structure without a change in behavior |
  | `test/` | New or better tests |
  | `doc/` | Documentation only |

- The description has two to five words in lowercase English, separated by hyphens. Only `a-z`, `0-9`, and `-`.
- It names the main task: `feature/add-fritzbox-plugin`, `bugfix/fix-counter-reset`, `design/native-settings-window`.
- No generic words like `update`, `changes`, `stuff`, `misc`, or `wip`, and no names like `dev` or `test` alone.
- A branch for a GitHub issue starts its description with the issue number: `bugfix/42-crash-after-wake`.
- One branch has one purpose. If a change needs two prefixes, it's two branches.

## Working rules

- Work in small steps. The app builds after every step, then commit.
- Work on a short-lived branch named as in **Branches**, never directly on `main`. Once the unit and snapshot tests pass locally and all tests pass on GitHub Actions, merge it into `main` yourself and push, before and after the first App Store release. No pull requests for the developer's own changes.
- Never commit credentials, addresses, tokens, or other private data, not even temporarily.
- Ask before anything that costs money.
- Don't publish anything and don't upload to App Store Connect or TestFlight without approval.
- End every session with a short summary: what was built and how to try it.
