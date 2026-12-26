#!/bin/bash
# Registriert diese virtuelle Maschine als selbst gehosteten GitHub-Actions-Runner für jedes übergebene Repo.
# Aufruf: ./register-runners.sh owner/repo1 owner/repo2 ...
# Läuft nur in einer virtuellen Maschine, nie direkt auf einem Mac (STANDARDS.md, „Self-hosted runners“).
# Voraussetzung: gh ist installiert und angemeldet (gh auth login), mit Admin-Recht auf die Repos.
# Ein Runner pro Repo, alle mit den Labels "self-hosted,macOS,pool".

set -euo pipefail

if [ "$#" -eq 0 ]; then
  echo "Aufruf: $0 owner/repo [owner/repo ...]" >&2
  exit 1
fi

if [ "$(sysctl -n kern.hv_vmm_present 2>/dev/null || echo 0)" != "1" ]; then
  echo "Abbruch: Das hier ist keine virtuelle Maschine. Runner laufen nie direkt auf einem Mac." >&2
  echo "Siehe „Self-hosted runners“ in STANDARDS.md." >&2
  exit 1
fi

# Öffentliche und private Repos teilen sich keine virtuelle Maschine.
VISIBILITY="$(for REPO in "$@"; do gh api "repos/$REPO" --jq .private; done | sort -u)"
if [ "$(echo "$VISIBILITY" | wc -l)" -ne 1 ]; then
  echo "Abbruch: Öffentliche und private Repos brauchen getrennte virtuelle Maschinen." >&2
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
