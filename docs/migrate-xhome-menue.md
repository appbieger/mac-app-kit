# Move XHome Menue to the kit

XHome Menue keeps its own ADRs (0001 to 0017). It switches only its workflows and Fastfile to the kit and links `STANDARDS.md`. Do this after the kit is published and tagged `v1`.

1. Add `docs/adr/0018-use-the-shared-mac-app-kit.md`:

   ```markdown
   # 0018. Use the shared mac-app-kit for CI, release, and standards

   - Status: Accepted
   - Date: YYYY-MM-DD

   ## Context

   The rules and pipeline from ADRs 0009, 0011, 0015, and 0017 now serve several apps and live in appbieger/mac-app-kit.

   ## Decision

   CI and release call the kit's reusable workflows (`@v1`), the Fastfile imports the kit's release lane (`~> 1.0`), and `CLAUDE.md` links the kit's STANDARDS.md. The decisions in the earlier ADRs stay in force. Only the location of the implementation changes.

   ## Consequences

   - Pipeline fixes come from the kit. `.github/workflows/export-screenshots.sh` is removed.
   ```

2. Replace `.github/workflows/tests.yml` with:

   ```yaml
   name: Tests
   on:
     push:
       branches: [main]
   permissions:
     contents: write
   concurrency:
     group: tests-${{ github.ref }}
     cancel-in-progress: true
   jobs:
     tests:
       uses: appbieger/mac-app-kit/.github/workflows/tests.yml@v1
       with:
         project: XHomeMenue
   ```

3. Replace `.github/workflows/release.yml` with:

   ```yaml
   name: Release
   on:
     push:
       tags: ["v*"]
   permissions:
     contents: read
   jobs:
     release:
       uses: appbieger/mac-app-kit/.github/workflows/release.yml@v1
       with:
         project: XHomeMenue
       secrets: inherit
   ```

4. Replace `fastlane/Fastfile` with:

   ```ruby
   import_from_git(url: "https://github.com/appbieger/mac-app-kit", path: "fastlane/Fastfile", version: "~> 1.0")
   ```

5. Delete `.github/workflows/export-screenshots.sh` and add `.mac-app-kit/` to `.gitignore`.
6. Add this line below the first paragraph of `CLAUDE.md`, and remove the rules that `STANDARDS.md` already covers:

   ```markdown
   This app follows the appbieger Mac app standards: https://github.com/appbieger/mac-app-kit/blob/v1/STANDARDS.md (kit version 1).
   ```

7. Push to `main` and check that the **Tests** workflow passes before tagging the next release.
