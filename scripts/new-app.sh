#!/bin/bash
# Creates a new app repository from template/ and fills in the placeholders.
# Usage: scripts/new-app.sh --name NAME --repo OWNER/REPO --bundle-id ID --project PROJECT [--website URL] TARGET_DIR
set -euo pipefail
kit=$(cd "$(dirname "$0")/.." && pwd)
name="" repo="" bundle_id="" project="" website=""
while [[ $# -gt 1 ]]; do
  case $1 in
    --name) name=$2; shift 2 ;;
    --repo) repo=$2; shift 2 ;;
    --bundle-id) bundle_id=$2; shift 2 ;;
    --project) project=$2; shift 2 ;;
    --website) website=$2; shift 2 ;;
    *) echo "Unknown option: $1" >&2; exit 1 ;;
  esac
done
target=${1:-}
if [[ -z $name || -z $repo || -z $bundle_id || -z $project || -z $target ]]; then
  sed -n '2,3p' "$0" >&2; exit 1
fi
if [[ -e $target && -n $(ls -A "$target" 2>/dev/null) ]]; then
  echo "$target isn't empty." >&2; exit 1
fi
website=${website:-https://github.com/$repo}

mkdir -p "$target"
cp -R "$kit/template/." "$target/"
mv "$target/Sources" "$target/$project"

export NAME="$name" REPO="$repo" BUNDLE_ID="$bundle_id" PROJECT="$project" WEBSITE="$website"
export DATE=$(date +%F) YEAR=$(date +%Y)
find "$target" -type f \( -name '*.md' -o -name '*.yml' -o -name '*.txt' -o -name '*.swift' \
  -o -name 'Fastfile' -o -name 'Appfile' -o -name 'LICENSE' \) -print0 |
  xargs -0 perl -pi -e '
    s/\{\{APP_NAME\}\}/$ENV{NAME}/g; s/\{\{REPO\}\}/$ENV{REPO}/g; s/\{\{BUNDLE_ID\}\}/$ENV{BUNDLE_ID}/g;
    s/\{\{PROJECT\}\}/$ENV{PROJECT}/g; s/\{\{WEBSITE\}\}/$ENV{WEBSITE}/g; s/\{\{DATE\}\}/$ENV{DATE}/g;
    s/Copyright \(c\) \d{4}/Copyright (c) $ENV{YEAR}/'

echo "Created $target. Still to fill in:"
grep -rn '{{' "$target" --include='*.md' | sed 's/^/  /' || true
cat <<NEXT

Next steps:
  1. Create the Xcode project "$project" (SwiftUI, macOS 14, App Sandbox) in $target and add $project/Core/Feedback.swift.
  2. git init, commit, and create the public repository $repo.
  3. Add the secrets from the kit README to the app-store environment.
  4. Add the app to APPS.md in mac-app-kit if its repository is public.
NEXT
