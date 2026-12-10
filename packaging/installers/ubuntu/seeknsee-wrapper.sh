#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Installed SeekNSee binary entrypoint. All R code runs locally.
set -euo pipefail
APP=/opt/seeknsee
export R_HOME="$APP/runtime/R"
export R_LIBS="$APP/runtime/library"
export R_LIBS_USER="$APP/runtime/library"
export R_LIBS_SITE="$APP/runtime/library"
export R_ENVIRON_USER=/dev/null
export R_PROFILE_USER=/dev/null
export PATH="$R_HOME/bin:$PATH"
export LD_LIBRARY_PATH="$R_HOME/lib:${LD_LIBRARY_PATH:-}"
cd -- "$APP"
if [[ ! -x "$R_HOME/bin/Rscript" ]]; then
  echo 'SeekNSee: bundled R runtime is unavailable. Please reinstall the application.' >&2
  exit 2
fi
exec "$R_HOME/bin/Rscript" launchers/start_seeknsee.R
