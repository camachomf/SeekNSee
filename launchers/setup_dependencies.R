#!/usr/bin/env Rscript
# SPDX-License-Identifier: GPL-3.0-or-later
# Explicit, opt-in installation helper, run only when directed by the user.
# For publication-grade reproduction, prefer the project's renv.lock workflow.
args <- commandArgs(trailingOnly = TRUE)
if (!identical(args, "--install-missing-from-cran")) {
  cat("Nothing was installed.\n",
      "To install missing R dependencies from CRAN, run:\n",
      "Rscript launchers/setup_dependencies.R --install-missing-from-cran\n",
      "For version-locked scientific reproduction, follow docs/ENVIRONMENT.md.\n",
      sep = "")
  quit(save = "no", status = 0L)
}
needed <- c("shiny", "dplyr", "stringr", "writexl")
missing <- needed[!vapply(needed, requireNamespace, logical(1L), quietly = TRUE)]
if (!length(missing)) {
  cat("PASS: all SeekNSee application packages are installed.\n")
  quit(save = "no", status = 0L)
}
# Prefer the first writable library; otherwise initialize the normal user library.
lib <- .libPaths()[1L]
if (file.access(lib, mode = 2L) != 0L) {
  user_lib <- Sys.getenv("R_LIBS_USER")
  if (!nzchar(user_lib)) {
    cat("ERROR: no writable R library; configure R_LIBS_USER.\n", file = stderr())
    quit(save = "no", status = 1L)
  }
  if (!dir.exists(user_lib)) dir.create(user_lib, recursive = TRUE, showWarnings = FALSE)
  if (file.access(user_lib, mode = 2L) != 0L) {
    cat("ERROR: user R library is not writable: ", user_lib, "\n", file = stderr(), sep = "")
    quit(save = "no", status = 1L)
  }
  lib <- user_lib
}
cat("Installing missing packages from CRAN: ", paste(missing, collapse = ", "), "\n", sep = "")
install.packages(missing, repos = "https://cloud.r-project.org", lib = lib)
still_missing <- missing[!vapply(missing, requireNamespace, logical(1L), quietly = TRUE)]
if (length(still_missing)) {
  cat("ERROR: packages still unavailable: ", paste(still_missing, collapse = ", "), "\n", file = stderr())
  quit(save = "no", status = 1L)
}
cat("PASS: all required R packages are available.\n")
