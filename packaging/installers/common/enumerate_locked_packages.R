#!/usr/bin/env Rscript
# SPDX-License-Identifier: GPL-3.0-or-later
# Builder-only inventory. Each emitted line: package<TAB>installed-directory<TAB>version.
# Run with an R environment restored from SeekNSee's renv.lock.
args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 2L) stop('Usage: enumerate_locked_packages.R LOCKFILE R_HOME', call. = FALSE)
if (!identical(as.character(getRversion()), '4.5.0')) {
  stop('Installer build requires exactly R 4.5.0, found ', getRversion(), call. = FALSE)
}
if (!requireNamespace('jsonlite', quietly = TRUE)) stop('jsonlite missing in build environment', call. = FALSE)
lock <- jsonlite::fromJSON(args[[1]], simplifyVector = FALSE)
if (!identical(lock$R$Version, '4.5.0')) stop('Lockfile does not target R 4.5.0')
root <- normalizePath(args[[2]], winslash = '/', mustWork = TRUE)
core <- normalizePath(file.path(root, 'library'), winslash = '/', mustWork = TRUE)
installed <- utils::installed.packages(fields = c('Package', 'Version', 'LibPath'))
for (pkg in sort(names(lock$Packages))) {
  wanted <- lock$Packages[[pkg]]$Version
  rows <- which(installed[, 'Package'] == pkg & installed[, 'Version'] == wanted)
  if (!length(rows)) stop(sprintf('LOCK MISMATCH: %s version %s is not installed', pkg, wanted), call. = FALSE)
  idx <- rows[[1L]]
  src <- normalizePath(file.path(installed[idx, 'LibPath'], pkg), winslash = '/', mustWork = TRUE)
  if (grepl('[\t\r\n]', src)) stop('Unsupported control character in package path')
  # These packages are already inside the copied R_HOME directory.
  if (startsWith(src, paste0(core, '/'))) next
  cat(pkg, src, wanted, sep = '\t'); cat('\n')
}
