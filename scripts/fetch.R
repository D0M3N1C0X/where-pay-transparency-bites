# Refreshes every Eurostat snapshot in data/raw/, all together: nothing is written until every table has arrived,
# so a failed download never leaves the study on a mix of old and new figures. scripts/check.R says beforehand
# whether there is anything to refresh and which figures would move; docs/updating.md has the whole procedure.
#
#   Rscript scripts/fetch.R

source("R/eurostat.R")

snapshots <- lapply(names(DATASETS), download_snapshot)
for (s in snapshots) {
  path <- write_snapshot(s)
  message(sprintf("%-16s %6.0f KB  %s", s$code, file.size(path) / 1024, s$response$label))
}
