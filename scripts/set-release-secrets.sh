#!/bin/bash
# Sets the release secrets of an app repository from the login Keychain, so they are entered only once.
# Usage: scripts/set-release-secrets.sh store        # once: asks for each value, saves it in the Keychain
#        scripts/set-release-secrets.sh OWNER/REPO   # per app: creates the app-store environment and sets the secrets
set -euo pipefail
service=appbieger-release
files="ASC_KEY_CONTENT APP_CERTIFICATE INSTALLER_CERTIFICATE"   # stored as base64 of the file
values="ASC_KEY_ID ASC_ISSUER_ID CERTIFICATE_PASSWORD TEAM_ID"

case ${1:-} in
  "") sed -n '3,4p' "$0" >&2; exit 1 ;;
  store)
    for name in $files; do
      read -r -p "$name – path to the file (.p8 or .p12): " path
      path=${path/#\~/$HOME}
      security add-generic-password -U -s "$service" -a "$name" -w "$(base64 -i "$path")"
    done
    for name in $values; do
      read -r -s -p "$name: " value; echo
      security add-generic-password -U -s "$service" -a "$name" -w "$value"
    done
    echo "Saved in the Keychain as \"$service\"." ;;
  *)
    repo=$1
    gh api -X PUT "repos/$repo/environments/app-store" --silent
    for name in $files $values; do
      printf %s "$(security find-generic-password -s "$service" -a "$name" -w)" | gh secret set "$name" --env app-store -R "$repo"
    done ;;
esac
