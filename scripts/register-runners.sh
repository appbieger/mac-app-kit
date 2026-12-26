#!/bin/bash
# Registriert diesen Mac als selbst gehosteten GitHub-Actions-Runner für jedes übergebene Repo.
# Aufruf: ./register-runners.sh owner/repo1 owner/repo2 ...
# Voraussetzung: gh ist installiert und angemeldet (gh auth login), mit Admin-Recht auf die Repos.
# Ein Runner pro Repo, alle mit den Labels "self-hosted,macOS,pool".

set -euo pipefail

if [ "$#" -eq 0 ]; then
  echo "Aufruf: $0 owner/repo [owner/repo ...]" >&2
  exit 1
fi

BASE="$HOME/actions-runners"
MACHINE="$(hostname -s)"
LABELS="self-hosted,macOS,pool"

case "$(uname -m)" in
  arm64) ARCH="arm64" ;;
  x86_64) ARCH="x64" ;;
  *) echo "Unbekannte Architektur: $(uname -m)" >&2; exit 1 ;;
esac

VER="$(gh api repos/actions/runner/releases/latest --jq .tag_name | sed 's/^v//')"
PKG="actions-runner-osx-$ARCH-$VER.tar.gz"
mkdir -p "$BASE"
cd "$BASE"
if [ ! -f "$PKG" ]; then
  curl -fsSL -o "$PKG" "https://github.com/actions/runner/releases/download/v$VER/$PKG"
fi

for REPO in "$@"; do
  NAME="${REPO#*/}"
  DIR="$BASE/$NAME"
  echo "== $REPO -> $DIR"

  # Alten Runner dieses Repos sauber entfernen, falls vorhanden.
  if [ -f "$DIR/svc.sh" ]; then
    (cd "$DIR" && ./svc.sh stop >/dev/null 2>&1 || true && ./svc.sh uninstall >/dev/null 2>&1 || true)
  fi
  rm -rf "$DIR"
  mkdir -p "$DIR"
  tar -xzf "$BASE/$PKG" -C "$DIR"

  TOKEN="$(gh api -X POST "repos/$REPO/actions/runners/registration-token" --jq .token)"
  cd "$DIR"
  ./config.sh --unattended --replace \
    --url "https://github.com/$REPO" \
    --token "$TOKEN" \
    --name "$MACHINE-$NAME" \
    --labels "$LABELS" \
    --work _work
  ./svc.sh install
  ./svc.sh start
  cd "$BASE"
done

echo "Fertig. Prüfen unter: Settings > Actions > Runners in jedem Repo."
