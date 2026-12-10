#!/usr/bin/env Rscript
# Verify synthetic reviewer FASTA bytes agree with the immutable v0.2.5
# regression fixture, without running the Shiny application.
if (!file.exists('tests/scientific_regression/v0.2.5_full_outputs.rds')) {
  stop('Run from the SeekNSee repository root.', call. = FALSE)
}
baseline <- readRDS('tests/scientific_regression/v0.2.5_full_outputs.rds')
checks <- list(
  reference = list(path = 'example-data/reference.fasta', fixture = baseline$fixture_reference),
  external = list(path = 'example-data/external_targets.fasta', fixture = baseline$fixture_external)
)
for (name in names(checks)) {
  item <- checks[[name]]
  if (!file.exists(item$path)) stop('Missing example: ', item$path, call. = FALSE)
  observed <- readLines(item$path, warn = FALSE)
  if (!identical(observed, item$fixture)) {
    stop('Fixture differs from frozen snapshot: ', item$path, call. = FALSE)
  }
  cat('PASS reviewer fixture:', name, 'matches frozen scientific baseline\n')
}
counts <- c(reference_trypsin_m1 = 5L, external_trypsinp_m2_allow = 19L,
            external_aspn_m0_strict = 7L, external_trypsin_m0_custom = 8L)
for (name in names(counts)) {
  case <- baseline$scenarios[[name]]
  if (is.null(case)) stop('Missing frozen scenario: ', name, call. = FALSE)
  stopifnot(nrow(case$candidates) == counts[[name]],
            nrow(case$rule_trace) == counts[[name]] * 12L)
  cat('PASS frozen scenario counts:', name, '\n')
}
cat('PASS reviewer example fixtures and frozen scenario metadata verified.\n')
