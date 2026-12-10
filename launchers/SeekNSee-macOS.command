#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Double-click this .command file from Finder to start SeekNSee locally.
# R and the four application packages must already be installed.
set -uo pipefail
HERE="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd -- "$HERE/.." && pwd)"

if command -v Rscript >/dev/null 2>&1; then
  RSCRIPT="$(command -v Rscript)"
elif [[ -x /Library/Frameworks/R.framework/Resources/bin/Rscript ]]; then
  RSCRIPT=/Library/Frameworks/R.framework/Resources/bin/Rscript
elif [[ -x /usr/local/bin/Rscript ]]; then
  RSCRIPT=/usr/local/bin/Rscript
elif [[ -x /opt/homebrew/bin/Rscript ]]; then
  RSCRIPT=/opt/homebrew/bin/Rscript
else
  RSCRIPT=""
fi

if [[ -z "$RSCRIPT" ]]; then
  printf '\nSeekNSee needs R installed on this Mac.\n'
  printf 'Install a compatible R release from CRAN and read docs/LAUNCHERS.md.\n'
  status=2
else
  cd -- "$ROOT" || exit 2
  "$RSCRIPT" "$HERE/start_seeknsee.R"
  status=$?
  if (( status == 3 )) && [[ -t 0 ]]; then
    printf '\nSome R packages are missing. Install them from CRAN now? [y/N] '
    read -r answer || answer=''
    case "$answer" in
      [yY]|[yY][eE][sS])
        "$RSCRIPT" "$HERE/setup_dependencies.R" --install-missing-from-cran
        install_status=$?
        if (( install_status == 0 )); then
          Rscript "$HERE/start_seeknsee.R"
          status=$?
        else
          status=$install_status
        fi
        ;;
    esac
  fi
fi

if (( status != 0 )); then
  printf '\nSeekNSee could not start (exit code %s).\n' "$status"
  printf 'Open docs/LAUNCHERS.md for instructions.\n'
fi
if [[ -t 0 ]]; then
  printf '\nPress Return to close this window... '
  read -r _ || true
fi
exit "$status"
