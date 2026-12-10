#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# One-time, per-user GNOME/KDE application-menu registration (Ubuntu).
# Does not need sudo, install R, or modify the application code.
set -euo pipefail
HERE="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd -- "$HERE/.." && pwd)"
LAUNCHER="$HERE/SeekNSee-Ubuntu.sh"
ICON="$ROOT/app/www/logo.png"
TARGET="$HOME/.local/share/applications/seeknsee.desktop"

if [[ ! -f "$ROOT/app/app.R" ]]; then
  echo 'ERROR: app/app.R not found; install from a complete SeekNSee checkout.' >&2
  exit 2
fi

# Double-quoted Exec path: escape the characters relevant to .desktop Exec values.
quote_exec() {
  local s="$1"
  s="${s//\\/\\\\}"
  s="${s//\"/\\\"}"
  s="${s//\$/\\\$}"
  s="${s//\`/\\\`}"
  printf '"%s"' "$s"
}

mkdir -p -- "$(dirname -- "$TARGET")"
{
  echo '[Desktop Entry]'
  echo 'Type=Application'
  echo 'Name=SeekNSee'
  echo 'Comment=Peptide prioritization for targeted proteomics'
  printf 'Exec=/usr/bin/env bash %s\n' "$(quote_exec "$LAUNCHER")"
  if [[ -f "$ICON" ]]; then
    printf 'Icon=%s\n' "$ICON"
  fi
  echo 'Terminal=true'
  echo 'Categories=Science;Education;'
  echo 'StartupNotify=false'
} > "$TARGET"
chmod 0644 "$TARGET"

echo "SeekNSee registered in your application menu: $TARGET"
echo 'Open your application launcher and search for SeekNSee.'
echo 'If you move or rename the repository folder, rerun this installer.'
