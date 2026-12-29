# Is the study still up to date? Compares the snapshots it is built on with what Eurostat publishes today.
#
# Eurostat's "last updated" stamp is not enough: in November 2026 it re-released the three pay gap tables and not
# one figure had changed, only the notes next to some of them. So the check compares the tables cell by cell, and
# when something did change it runs the whole analysis on the new tables to say which quoted figures move.

# From the least to the most serious. Only the last three ask for an update.
FRESHNESS <- c("same", "notes", "revised", "extended")
NEEDS_UPDATE <- c("revised", "extended", "new_survey")

# The next Structure of Earnings Survey (reference year 2026) will arrive as new tables, not as new figures in the
# ones used here, so it has to be looked for by name. The codes follow the 2018 and 2022 editions.
NEXT_SURVEY <- "earn_ses26_02"

# The published cells of a cube, one row each, keyed by their codes.
published_cells <- function(response) {
  d <- parse_jsonstat(response)
  d <- d[!is.na(d$value), ]
  dims <- setdiff(names(d), c("value", "flag"))
  tibble::tibble(
    key = do.call(paste, c(unname(as.list(d[dims])), sep = "|")),
    geo = if ("geo" %in% dims) d$geo else NA_character_,
    time = if ("time" %in% dims) d$time else NA_character_,
    value = d$value,
    flag = dplyr::coalesce(d$flag, "")
  )
}

same_cube <- function(ours, theirs) {
  parts <- c("id", "size", "dimension", "value", "status")
  identical(ours$response[parts], theirs$response[parts])
}

compare_dataset <- function(ours, theirs) {
  a <- published_cells(ours$response)
  b <- if (same_cube(ours, theirs)) a else published_cells(theirs$response)
  both <- dplyr::inner_join(a, b, by = c("key", "geo", "time"), suffix = c("_ours", "_theirs"))
  changed <- both[both$value_ours != both$value_theirs, ]
  notes <- both[both$value_ours == both$value_theirs & both$flag_ours != both$flag_theirs, ]
  added <- b[!b$key %in% a$key, ]
  removed <- a[!a$key %in% b$key, ]
  periods <- setdiff(unique(b$time), unique(a$time))
  touched <- c(changed$geo, added$geo, removed$geo)
  state <- if (length(periods)) "extended"
    else if (nrow(changed) + nrow(added) + nrow(removed)) "revised"
    else if (nrow(notes)) "notes"
    else "same"
  list(
    code = ours$code, label = ours$response$label, state = state,
    snapshot_updated = substr(ours$updated, 1, 10), eurostat_updated = substr(theirs$updated, 1, 10),
    changed = nrow(changed), added = nrow(added), removed = nrow(removed), notes = nrow(notes),
    periods = sort(periods), geos = sort(unique(touched))
  )
}

# The three pay gap tables come out on different days (24 February to 2 March in 2026). In between, the study cannot
# be rebuilt: the public, private and age breakdowns of the new year are not there yet.
SERIES_TABLES <- c("earn_gr_gpgr2", "earn_gr_gpgr2ct", "earn_gr_gpgr2ag")

tables_behind <- function(snapshots) {
  last <- vapply(SERIES_TABLES, \(code) {
    d <- published_cells(snapshots[[code]]$response)
    max(d$time)
  }, "")
  names(last)[last < max(last)]
}

# The figures the article, the paper and the brief quote, computed from the snapshots under `root`.
quoted_figures <- function(root = ".") {
  f <- withr::with_dir(root, facts(run_analysis()))
  f$retrieved <- NULL
  x <- unlist(f)
  stats::setNames(as.character(x), names(x))
}

moved_figures <- function(before, after) {
  keys <- union(names(before), names(after))
  old <- unname(before[keys]); new <- unname(after[keys])
  move <- is.na(old) | is.na(new) | old != new
  tibble::tibble(key = keys, figure = fact_label(keys), before = old, after = new)[move, ]
}

# Runs the check. `download` is a parameter so the tests can play Eurostat. Returns a list ready for JSON.
check_freshness <- function(root = ".", download = download_snapshot, survey_exists = next_survey_exists,
                            today = Sys.Date()) {
  ours <- lapply(stats::setNames(nm = names(DATASETS)), read_snapshot, root = root)
  status <- list(
    checked = format(today),
    retrieved = max(vapply(ours, \(s) s$retrieved, "")),
    state = "unreachable", datasets = list(), moves = list(), impact = "none", waiting = character(),
    next_survey = FALSE, error = NULL
  )
  theirs <- tryCatch(lapply(stats::setNames(nm = names(ours)), download), error = \(e) e)
  survey <- if (inherits(theirs, "error")) theirs else tryCatch(survey_exists(), error = \(e) e)
  if (inherits(survey, "error")) {
    status$error <- conditionMessage(survey)
    return(status)
  }
  results <- unname(Map(compare_dataset, ours, theirs))
  worst <- FRESHNESS[max(match(vapply(results, \(r) r$state, ""), FRESHNESS))]
  status$datasets <- results
  status$next_survey <- survey
  # The states only the reader of the study sees: "current" covers a new release with the same figures.
  status$state <- if (worst %in% c("same", "notes")) (if (survey) "new_survey" else "current") else worst

  if (worst == "extended") status$waiting <- tables_behind(theirs)
  if (length(status$waiting)) {
    status$impact <- "waiting"
  } else if (worst %in% c("revised", "extended")) {
    fresh <- withr::local_tempdir()
    dir.create(file.path(fresh, "data", "raw"), recursive = TRUE)
    for (code in names(theirs)) {
      if (same_cube(ours[[code]], theirs[[code]])) file.copy(raw_path(code, root), raw_path(code, fresh))
      else write_snapshot(theirs[[code]], fresh)
    }
    after <- tryCatch(quoted_figures(fresh), error = \(e) e)
    if (inherits(after, "error")) {
      # New tables the analysis cannot read are the most important thing to report, not a reason to stop.
      status$impact <- "failed"
      status$error <- conditionMessage(after)
    } else {
      moves <- moved_figures(quoted_figures(root), after)
      status$moves <- purrr::transpose(moves)
      status$impact <- if (nrow(moves)) "moved" else "none"
    }
  }
  status
}

# Eurostat answers 404 for a table that does not exist yet. Any other failure is an error, not a "no".
next_survey_exists <- function(code = NEXT_SURVEY) {
  resp <- httr2::request(paste0(EUROSTAT_API, code)) |>
    httr2::req_url_query(format = "JSON", geo = "IT", age = "TOTAL", sex = "T", sizeclas = "GE10") |>
    httr2::req_retry(max_tries = 4) |>
    httr2::req_timeout(60) |>
    httr2::req_error(is_error = \(r) httr2::resp_status(r) >= 400 && httr2::resp_status(r) != 404) |>
    httr2::req_perform()
  httr2::resp_status(resp) == 200
}

# The report -----------------------------------------------------------------------------------

STATE_TITLE <- c(
  current = "The study is up to date",
  revised = "Eurostat has revised figures the study uses",
  extended = "Eurostat has published new figures",
  new_survey = "The next Structure of Earnings Survey is out",
  unreachable = "The check could not be completed"
)

md_cell <- function(x) gsub("|", "\\|", gsub("[\r\n]+", " ", ifelse(is.na(x), "", x)), fixed = TRUE)

# Markdown for the issue and for the run's summary. It leaves out the date of the check, so the text changes only
# when the findings do: the alert uses that to stay quiet while nothing new has happened.
freshness_report <- function(status) {
  out <- c(paste0("## ", STATE_TITLE[[status$state]]), "")
  if (status$state == "unreachable") {
    return(c(out, "Eurostat did not answer as expected, so nothing is known about its figures today:", "",
             paste0("    ", strsplit(status$error, "\n", fixed = TRUE)[[1]])))
  }
  d <- status$datasets
  get <- function(field) vapply(d, \(r) as.character(r[[field]]), "")
  state_word <- c(same = "same", notes = "same figures, notes changed", revised = "**revised**", extended = "**new period**")
  out <- c(out, "| Table | In the study | At Eurostat | Result | Changed | Added | Withdrawn | Notes |",
           "|---|---|---|---|---:|---:|---:|---:|",
           sprintf("| `%s` | %s | %s | %s | %s | %s | %s | %s |", get("code"), get("snapshot_updated"),
                   get("eurostat_updated"), state_word[get("state")], get("changed"), get("added"), get("removed"),
                   get("notes")), "")
  periods <- sort(unique(unlist(lapply(d, \(r) r$periods))))
  geos <- sort(unique(unlist(lapply(d, \(r) r$geos))))
  if (length(periods)) out <- c(out, paste0("**New period:** ", paste(periods, collapse = ", "), "."), "")
  if (length(geos)) {
    out <- c(out, sprintf("**Countries with a changed, added or withdrawn figure:** %d (%s).", length(geos),
                          paste(geos, collapse = ", ")), "")
  }
  if (status$impact == "waiting") {
    out <- c(out, sprintf(paste0("**Eurostat is still publishing.** The new period is not yet in %s. Wait for it: the next ",
                                 "weekly check will say which quoted figures move."),
                          paste0("`", status$waiting, "`", collapse = " and ")), "")
  } else if (status$impact == "failed") {
    out <- c(out, "**The analysis does not run on the new tables.** It stops with:", "",
             paste0("    ", strsplit(status$error, "\n", fixed = TRUE)[[1]]), "")
  } else if (length(status$moves)) {
    out <- c(out, sprintf("### %d quoted figures move", length(status$moves)), "",
             "The article, the paper and the brief, rebuilt on Eurostat's current tables:", "",
             "| Figure | Now | After the update |", "|---|---|---|",
             vapply(status$moves, \(m) sprintf("| %s | %s | %s |", md_cell(m$figure), md_cell(m$before), md_cell(m$after)), ""),
             "")
  } else if (status$state %in% c("revised", "extended")) {
    out <- c(out, "None of the figures quoted in the article, the paper or the brief moves; some tables and the explorer do.", "")
  }
  if (status$next_survey) {
    out <- c(out, sprintf(paste0("**`%s` exists.** The sector split still rests on the 2022 survey. Moving to the new one ",
                                 "is a new edition of the study, not a refresh."), NEXT_SURVEY), "")
  }
  if (status$state %in% NEEDS_UPDATE && status$impact != "waiting") {
    out <- c(out, "How to update, step by step: [docs/updating.md](https://github.com/D0M3N1C0X/where-pay-transparency-bites/blob/main/docs/updating.md).")
  }
  out
}
