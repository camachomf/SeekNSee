#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# SeekNSee source launcher for Ubuntu and compatible Linux systems.
# R and the four application packages must already be installed.
set -uo pipefail
HERE="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd -- "$HERE/.." && pwd)"

if ! command -v Rscript >/dev/null 2>&1; then
  printf '\nSeekNSee needs R 4.5.0 (or a compatible installation).\n'
  printf 'Install R from CRAN, then see docs/LAUNCHERS.md.\n'
  status=2
else
  cd -- "$ROOT" || exit 2
  Rscript "$HERE/start_seeknsee.R"
  status=$?
  if (( status == 3 )) && [[ -t 0 ]]; then
    printf '\nSome R packages are missing. Install them from CRAN now? [y/N] '
    read -r answer || answer=''
    case "$answer" in
      [yY]|[yY][eE][sS])
        Rscript "$HERE/setup_dependencies.R" --install-missing-from-cran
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
  printf '\nPress Enter to close this window... '
  read -r _ || true
fi
exit "$status"
