#!/usr/bin/env Rscript
# SPDX-License-Identifier: GPL-3.0-or-later
# SeekNSee v0.2.5 -- platform-independent GUI bootstrap.
# No scientific algorithms, rules, scoring or outputs are modified here.

script_arg <- grep("^--file=", commandArgs(trailingOnly = FALSE), value = TRUE)
if (length(script_arg) != 1L) {
  cat("SeekNSee: please start this file using a platform launcher.\n", file = stderr())
  quit(save = "no", status = 2L)
}
script_file <- sub("^--file=", "", script_arg[[1L]])
script_file <- normalizePath(script_file, winslash = "/", mustWork = TRUE)
project_dir <- normalizePath(file.path(dirname(script_file), ".."),
                             winslash = "/", mustWork = TRUE)
app_dir <- file.path(project_dir, "app")
app_file <- file.path(app_dir, "app.R")

if (!file.exists(app_file)) {
  cat("SeekNSee: app/app.R was not found.\n",
      "Keep launchers/ and app/ in the same extracted repository folder.\n",
      file = stderr(), sep = "")
  quit(save = "no", status = 2L)
}

required <- c("shiny", "dplyr", "stringr", "writexl")
missing <- required[!vapply(required, requireNamespace, logical(1L), quietly = TRUE)]
if (length(missing) != 0L) {
  cat("\nSeekNSee requires additional R packages: ", paste(missing, collapse = ", "),
      "\nInstall them once using the setup command in docs/LAUNCHERS.md.\n",
      "The launcher does not silently install packages or modify the R library.\n\n",
      file = stderr(), sep = "")
  quit(save = "no", status = 3L)
}

if (getRversion() < "4.5.0") {
  cat("Warning: the published scientific validation used R 4.5.0; ",
      "your R version is ", as.character(getRversion()), ".\n", sep = "")
}

setwd(project_dir)
cat("\nSeekNSee v0.2.5 -- opening in your default browser.\n",
    "Keep the launcher window open while using the application.\n",
    "The application only listens on 127.0.0.1 (your computer).\n",
    "Close the window or press Ctrl+C to stop.\n\n", sep = "")

tryCatch(
  shiny::runApp(appDir = app_dir, host = "127.0.0.1", launch.browser = TRUE),
  error = function(e) {
    cat("\nSeekNSee failed to start: ", conditionMessage(e), "\n",
        "See docs/TROUBLESHOOTING.md and docs/LAUNCHERS.md.\n",
        file = stderr(), sep = "")
    quit(save = "no", status = 1L)
  }
)
