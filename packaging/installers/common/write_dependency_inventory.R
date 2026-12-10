#!/usr/bin/env Rscript
# SPDX-License-Identifier: GPL-3.0-or-later
# Inventory for review; does not substitute for third-party license clearance.
args <- commandArgs(trailingOnly = TRUE)
if(length(args) != 2L) stop('Usage: write_dependency_inventory.R LOCKFILE OUTFILE')
if(!requireNamespace('jsonlite', quietly = TRUE)) stop('jsonlite required')
lock <- jsonlite::fromJSON(args[[1L]], simplifyVector = FALSE)
clean <- function(x) gsub('[\r\n\t]', ' ', if(is.null(x)) '' else x, perl = TRUE)
lines <- c('Package\tVersion\tDeclaredLicense\tRepositoryOrSource')
for(pkg in sort(names(lock$Packages))) {
  d <- lock$Packages[[pkg]]
  lines <- c(lines, paste(clean(pkg), clean(d$Version), clean(d$License), clean(d$Source), sep = '\t'))
}
writeLines(lines, args[[2L]], useBytes = TRUE)
cat('WROTE package license inventory for manual review: ', args[[2L]], '\n', sep='')
