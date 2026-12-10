#!/usr/bin/env Rscript
# SPDX-License-Identifier: GPL-3.0-or-later
# Can run using the bundled Rscript to verify the bundled package library.
args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 2L) stop('Usage: verify_runtime.R LOCKFILE BUNDLED_LIBRARY', call. = FALSE)
if (!identical(as.character(getRversion()), '4.5.0')) stop('Unexpected bundled R version')
lib <- normalizePath(args[[2]], winslash = '/', mustWork = TRUE)
.libPaths(c(lib, R.home('library')))
if (!requireNamespace('jsonlite', quietly = TRUE)) stop('jsonlite unavailable in bundled runtime')
lock <- jsonlite::fromJSON(args[[1]], simplifyVector = FALSE)
for (pkg in names(lock$Packages)) {
  expected <- lock$Packages[[pkg]]$Version
  actual <- tryCatch(as.character(utils::packageVersion(pkg)), error = function(e) NA_character_)
  if (!identical(actual, expected)) stop(sprintf('Package %s: expected %s, found %s', pkg, expected, actual))
}
for (pkg in c('shiny','dplyr','stringr','writexl')) {
  stopifnot(requireNamespace(pkg, quietly = TRUE))
}
cat('PASS: bundled R 4.5.0 and all lockfile package versions verified\n')
