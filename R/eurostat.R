# Eurostat dissemination API (JSON-stat 2.0), with a local snapshot of every response.
#
# download_snapshot() is the only function here that touches the network. write_snapshot() keeps the raw
# response in data/raw/<code>.json with the URL and the retrieval date, and the analysis reads those
# snapshots only, so every figure can be rebuilt from the repository, offline.

EUROSTAT_API <- "https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/"

EU27 <- c("BE", "BG", "CZ", "DK", "DE", "EE", "IE", "EL", "ES", "FR", "HR", "IT", "CY", "LV",
          "LT", "LU", "HU", "MT", "NL", "AT", "PL", "PT", "RO", "SI", "SK", "FI", "SE")

# Every table the study reads, with the filters that keep the snapshots small. scripts/fetch.R downloads them and
# scripts/check.R compares them with what Eurostat publishes today, so the two can never look at different tables.
DATASETS <- local({
  geo <- c(EU27, "EU27_2020")
  list(
    # Gender pay gap in unadjusted form, 2010 onwards (Structure of Earnings Survey methodology)
    earn_gr_gpgr2   = list(geo = geo, unit = "PC"),                 # by economic activity
    earn_gr_gpgr2ct = list(geo = geo, unit = "PC"),                 # by public / private control
    earn_gr_gpgr2ag = list(geo = geo, unit = "PC"),                 # by age
    # Structure of Earnings Survey 2022
    earn_ses22_02   = list(geo = geo, age = "TOTAL"),               # employees by sex and activity
    earn_ses22_13   = list(geo = geo, age = "TOTAL", indic_se = "ERN", unit = "EUR"),  # hourly earnings
    earn_ses22_54   = list(geo = geo),                              # employees by sex, activity, occupation
    earn_ses22_47   = list(geo = geo, indic_se = "ERN", unit = "EUR"),                 # hourly earnings
    earn_ses22_53   = list(geo = geo),                              # employees by sex, occupation, size
    earn_ses22_18   = list(geo = geo, indic_se = "ERN", unit = "EUR")                  # hourly earnings
  )
})

raw_path <- function(code, root = ".") file.path(root, "data", "raw", paste0(code, ".json"))

# One table as Eurostat serves it now, in memory. An answer without figures is an error, never an empty table.
download_snapshot <- function(code, filters = DATASETS[[code]]) {
  req <- httr2::request(paste0(EUROSTAT_API, code)) |>
    httr2::req_url_query(format = "JSON", lang = "EN") |>
    httr2::req_url_query(!!!filters, .multi = "explode") |>
    httr2::req_retry(max_tries = 4) |>
    httr2::req_timeout(120)
  resp <- httr2::req_perform(req)
  parsed <- jsonlite::fromJSON(httr2::resp_body_string(resp), simplifyVector = FALSE)
  if (length(parsed$value) == 0) stop("Eurostat answered for ", code, " without any figure")
  list(
    code = code,
    url = req$url,
    retrieved = format(Sys.Date()),
    updated = parsed$updated,
    response = parsed
  )
}

write_snapshot <- function(snapshot, root = ".") {
  path <- raw_path(snapshot$code, root)
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  jsonlite::write_json(snapshot, path, auto_unbox = TRUE, digits = NA, pretty = FALSE)
  invisible(path)
}

read_snapshot <- function(code, root = ".") {
  path <- raw_path(code, root)
  if (!file.exists(path)) stop("No snapshot for ", code, ": run scripts/fetch.R first")
  jsonlite::fromJSON(path, simplifyVector = FALSE)
}

# JSON-stat stores a cube as one flat vector in row-major order: the last dimension varies
# fastest. expand.grid() varies its first argument fastest, so the dimensions go in reversed.
parse_jsonstat <- function(j) {
  dims <- unlist(j$id)
  codes <- lapply(dims, function(d) {
    index <- unlist(j$dimension[[d]]$category$index)
    names(sort(index))
  })
  names(codes) <- dims
  grid <- expand.grid(rev(codes), KEEP.OUT.ATTRS = FALSE, stringsAsFactors = FALSE)[dims]
  n <- nrow(grid)
  pick <- function(x) {
    out <- rep(NA, n)
    if (length(x) == 0) return(out)
    if (is.null(names(x))) {
      out[seq_along(x)] <- unlist(lapply(x, function(v) if (is.null(v)) NA else v))
    } else {
      out[as.integer(names(x)) + 1] <- unlist(x)
    }
    out
  }
  grid$value <- as.numeric(pick(j$value))
  grid$flag <- as.character(pick(j$status))
  tibble::as_tibble(grid)
}

read_dataset <- function(code, root = ".") {
  snapshot <- read_snapshot(code, root)
  data <- parse_jsonstat(snapshot$response)
  attr(data, "source") <- snapshot[c("code", "url", "retrieved", "updated")]
  data
}

dataset_label <- function(code, root = ".") {
  jsonlite::fromJSON(raw_path(code, root), simplifyVector = FALSE)$response$label
}
