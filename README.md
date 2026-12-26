# mac-app-kit

Shared standards, CI workflows, and release pipeline for appbieger's macOS apps. Apps reference this repository instead of copying files, so a fix here reaches every app.

## What's inside

| Path | Purpose |
| --- | --- |
| `STANDARDS.md` | The rules every app follows. Each app's `CLAUDE.md` links here. |
| `APPS.md` | All public apps that use the kit. Every app adds itself. |
| `.github/workflows/tests.yml` | Reusable workflow: build, all tests, coverage summary, screenshot export and commit. |
| `.github/workflows/release.yml` | Reusable workflow: build, sign, and upload a tagged version to App Store Connect. |
| `fastlane/Fastfile` | Shared `release` lane. Apps import it with `import_from_git`. |
| `scripts/export-screenshots.sh` | Exports named UI test attachments to `docs/screenshots/`. |
| `scripts/register-runners.sh` | Registers self-hosted runners for repositories. Only inside a virtual machine, see **Self-hosted runners** in `STANDARDS.md`. |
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

Then add the app to `APPS.md` once its repository is public, create the Xcode project with the same project and scheme name inside the new folder, and add the GitHub secrets listed below.

## Use the shared workflows

An app's `.github/workflows/tests.yml`:

```yaml
on:
  push:
    branches: ["**"]
permissions:
  contents: write
jobs:
  tests:
    uses: appbieger/mac-app-kit/.github/workflows/tests.yml@v1
    with:
      project: TrafficMonitor
      commit-screenshots: ${{ github.ref == 'refs/heads/main' }}
```

An app's `fastlane/Fastfile`:

```ruby
import_from_git(url: "https://github.com/appbieger/mac-app-kit", path: "fastlane/Fastfile", version: "~> 1.0")
```

## Secrets

The release workflow reads these from the app repository's `app-store` environment. They are the same for every app:

- `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_CONTENT` (base64 `.p8`; the key needs the Admin role to create profiles)
- `APP_CERTIFICATE`, `INSTALLER_CERTIFICATE` (base64 `.p12`), `CERTIFICATE_PASSWORD`
- `TEAM_ID`

Enter them once into the login Keychain, then set them per app with one command (needs admin rights on the repository):

```bash
scripts/set-release-secrets.sh store
scripts/set-release-secrets.sh OWNER/REPO
```

The Keychain service `appbieger-release` is the one central place for the values. This repository is public, so never commit the values here, only where to find them:

- `ASC_ISSUER_ID`: App Store Connect → Users and Access → Integrations → App Store Connect API, above the list of keys. `ASC_KEY_ID` is in that list and in the name of the key file, `AuthKey_<key ID>.p8`.
- `TEAM_ID`: the code in parentheses at the end of the certificate names.
- `APP_CERTIFICATE` and `INSTALLER_CERTIFICATE`: the "Apple Distribution" and "3rd Party Mac Developer Installer" identities of that team. Export only these two. `security export -t identities` exports every identity in the Keychain, also those of other companies.
- `CERTIFICATE_PASSWORD`: chosen when exporting the two `.p12` files, the same for both.

The App Store provisioning profile is fetched with the API key, named `<bundle id> AppStore`, and created if missing. An optional `PROVISIONING_PROFILE` secret (base64) overrides it.

## Versioning

Tag releases of this kit as `v1.0.0`, `v1.1.0`, and so on, and move the major tag `v1` to the newest compatible release. Apps pin `@v1` and `~> 1.0`. A breaking change gets `v2` and an ADR in `docs/adr/`.

## License

MIT. See [LICENSE](LICENSE).
