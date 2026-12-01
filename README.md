# mac-app-kit

Shared standards, CI workflows, and release pipeline for appbieger's macOS apps. Apps reference this repository instead of copying files, so a fix here reaches every app.

## What's inside

| Path | Purpose |
| --- | --- |
| `STANDARDS.md` | The rules every app follows. Each app's `CLAUDE.md` links here. |
| `.github/workflows/tests.yml` | Reusable workflow: build, all tests, coverage summary, screenshot export and commit. |
| `.github/workflows/release.yml` | Reusable workflow: build, sign, and upload a tagged version to App Store Connect. |
| `fastlane/Fastfile` | Shared `release` lane. Apps import it with `import_from_git`. |
| `scripts/export-screenshots.sh` | Exports named UI test attachments to `docs/screenshots/`. |
| `scripts/new-app.sh` | Creates a new app repository from `template/`. |
| `docs/migrate-xhome-menue.md` | Steps to move XHome Menue onto the kit. |
| `template/` | Starter files: `CLAUDE.md`, standard ADRs, issue templates, caller workflows, fastlane setup, `Feedback.swift`. |

## Start a new app

```sh
scripts/new-app.sh \
  --name "Traffic Monitor" \
  --repo appbieger/traffic-monitor-app \
  --bundle-id com.appbieger.TrafficMonitor \
  --project TrafficMonitor \
  --website https://example.com \
  ../traffic-monitor-app
```

Then create the Xcode project with the same project and scheme name inside the new folder, and add the GitHub secrets listed below.

## Use the shared workflows

An app's `.github/workflows/tests.yml`:

```yaml
on:
  push:
    branches: [main]
permissions:
  contents: write
jobs:
  tests:
    uses: appbieger/mac-app-kit/.github/workflows/tests.yml@v1
    with:
      project: TrafficMonitor
```

An app's `fastlane/Fastfile`:

```ruby
import_from_git(url: "https://github.com/appbieger/mac-app-kit", path: "fastlane/Fastfile", version: "~> 1.0")
```

## Secrets

Store these in the app repository's `app-store` environment:

- `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_CONTENT` (base64 `.p8`)
- `APP_CERTIFICATE`, `INSTALLER_CERTIFICATE` (base64 `.p12`), `CERTIFICATE_PASSWORD`
- `PROVISIONING_PROFILE` (base64), `TEAM_ID`

## Versioning

Tag releases of this kit as `v1.0.0`, `v1.1.0`, and so on, and move the major tag `v1` to the newest compatible release. Apps pin `@v1` and `~> 1.0`. A breaking change gets `v2` and an ADR in `docs/adr/`.

## License

MIT. See [LICENSE](LICENSE).
