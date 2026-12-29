# Compares the snapshots with what Eurostat publishes today and writes three files to the folder given (default
# _check/): data-status.json, which the site shows; report.md, which the alert posts; badge.json, for the README.
# It changes nothing in the repository, and it says "unreachable" when it could not find out.
#
#   Rscript scripts/check.R [folder]

suppressPackageStartupMessages(library(dplyr))
for (f in list.files("R", pattern = "[.]R$", full.names = TRUE)) source(f)

folder <- c(commandArgs(trailingOnly = TRUE), "_check")[1]
dir.create(folder, recursive = TRUE, showWarnings = FALSE)

status <- check_freshness()
report <- freshness_report(status)
write_json <- function(x, name) {
  jsonlite::write_json(x, file.path(folder, name), auto_unbox = TRUE, null = "null", digits = NA, pretty = TRUE)
}
# I() keeps lists of one element as lists.
status$datasets <- lapply(status$datasets, \(r) { r$periods <- I(r$periods); r$geos <- I(r$geos); r })
status$waiting <- I(status$waiting)
write_json(status, "data-status.json")
write_json(list(
  schemaVersion = 1, label = "Eurostat data",
  message = switch(status$state, current = "up to date", unreachable = "last check failed", "update due"),
  color = switch(status$state, current = "248a3d", unreachable = "6e6e73", "c93400")
), "badge.json")
writeLines(report, file.path(folder, "report.md"), useBytes = TRUE)
writeLines(report)
