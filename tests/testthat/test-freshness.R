# The check is tested against a Eurostat played by the test: the real tables, edited in memory.
withr::local_dir(testthat::test_path("..", ".."))

served <- lapply(stats::setNames(nm = names(DATASETS)), read_snapshot)
check <- function(edit = identity, survey = \() FALSE) {
  now <- edit(served)
  check_freshness(download = \(code) now[[code]], survey_exists = survey, today = as.Date("2027-03-01"))
}
result <- function(status, code) Filter(\(r) r$code == code, status$datasets)[[1]]
# Position of a cell in a cube's flat vector, counted from 0.
position <- function(response, ...) {
  d <- parse_jsonstat(response)
  want <- list(...)
  hit <- Reduce(`&`, Map(\(dim, code) d[[dim]] == code, names(want), want))
  stopifnot(sum(hit) == 1)
  as.character(which(hit) - 1)
}
GPG <- "earn_gr_gpgr2"

test_that("the same tables are up to date, whatever Eurostat's date says", {
  s <- check(\(x) { x[[GPG]]$updated <- "2027-02-26T23:00:00+0100"; x })
  expect_identical(s$state, "current")
  expect_identical(result(s, GPG)$state, "same")
  expect_length(s$moves, 0)
})

test_that("a changed note is reported but asks for no update", {
  at <- position(served[[GPG]]$response, nace_r2 = "B-S_X_O", geo = "FR", time = "2020")
  s <- check(\(x) { x[[GPG]]$response$status[[at]] <- "zz"; x })
  expect_identical(s$state, "current")
  expect_identical(result(s, GPG)$state, "notes")
  expect_equal(result(s, GPG)$notes, 1)
})

test_that("a revised headline asks for an update and names the figures that move", {
  at <- position(served[[GPG]]$response, nace_r2 = "B-S_X_O", geo = "IT", time = "2022")
  s <- check(\(x) { x[[GPG]]$response$value[[at]] <- 3.9; x })
  expect_identical(s$state, "revised")
  expect_equal(result(s, GPG)$changed, 1)
  expect_identical(result(s, GPG)$geos, "IT")
  move <- Filter(\(m) m$key == "it.gap", s$moves)[[1]]
  expect_identical(move[c("figure", "before", "after")],
                   list(figure = "Italy: published gap, 2022", before = "3.8%", after = "3.9%"))
  expect_true(any(grepl("| Italy: published gap, 2022 | 3.8% | 3.9% |", freshness_report(s), fixed = TRUE)))
})

test_that("a revision outside every quoted figure says so", {
  at <- position(served[[GPG]]$response, nace_r2 = "K", geo = "MT", time = "2012")
  s <- check(\(x) { x[[GPG]]$response$value[[at]] <- 77; x })
  expect_identical(s$state, "revised")
  expect_identical(s$impact, "none")
})

test_that("a withdrawn figure is a revision", {
  at <- position(served[[GPG]]$response, nace_r2 = "B-S_X_O", geo = "PL", time = "2015")
  s <- check(\(x) { x[[GPG]]$response$value[[at]] <- NULL; x })
  expect_identical(s$state, "revised")
  expect_equal(result(s, GPG)$removed, 1)
})

# Moves the last year on by one: the simplest cube that has a period the study does not.
next_year <- function(x, codes) {
  for (code in codes) {
    index <- x[[code]]$response$dimension$time$category$index
    last <- names(index)[which.max(unlist(index))]
    names(index)[names(index) == last] <- as.character(as.integer(last) + 1)
    x[[code]]$response$dimension$time$category$index <- index
  }
  x
}

test_that("a new year is new data, and says which quoted figures move", {
  s <- check(\(x) next_year(x, SERIES_TABLES))
  expect_identical(s$state, "extended")
  expect_identical(s$impact, "moved")
  expect_length(result(s, GPG)$periods, 1)
  expect_true(any(vapply(s$moves, \(m) m$key == "year", TRUE)))
  expect_true(any(grepl("New period", freshness_report(s))))
})

test_that("a new year still missing from one table asks to wait", {
  s <- check(\(x) next_year(x, GPG))
  expect_identical(s$state, "extended")
  expect_identical(s$impact, "waiting")
  expect_setequal(s$waiting, setdiff(SERIES_TABLES, GPG))
  report <- freshness_report(s)
  expect_true(any(grepl("still publishing", report)))
  expect_false(any(grepl("docs/updating.md", report)))
})

test_that("the next survey is announced even when nothing else changes", {
  s <- check(survey = \() TRUE)
  expect_identical(s$state, "new_survey")
  expect_true(any(grepl(NEXT_SURVEY, freshness_report(s), fixed = TRUE)))
})

test_that("no answer is never read as no change", {
  s <- check_freshness(download = \(code) stop("503 Service Unavailable"), survey_exists = \() FALSE)
  expect_identical(s$state, "unreachable")
  expect_true(any(grepl("503", freshness_report(s))))
  expect_identical(check(survey = \() stop("timeout"))$state, "unreachable")
})

test_that("tables the analysis cannot read are reported, not fatal", {
  s <- check(\(x) {
    lab <- x$earn_ses22_13$response$dimension$sizeclas$category$index
    names(lab)[names(lab) == "GE10"] <- "GE_10"
    x$earn_ses22_13$response$dimension$sizeclas$category$index <- lab
    x
  })
  expect_identical(s$state, "revised")
  expect_identical(s$impact, "failed")
  expect_true(any(grepl("does not run", freshness_report(s))))
})

test_that("the report does not depend on the day of the check", {
  s <- check(); later <- s; later$checked <- "2027-03-08"
  expect_identical(freshness_report(s), freshness_report(later))
})

test_that("every quoted figure has a readable name", {
  keys <- names(quoted_figures())
  expect_equal(keys[fact_label(keys) == keys], character())
})
