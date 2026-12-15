# The one-page brief quotes the same figures as the article, and no other.
withr::local_dir(testthat::test_path("..", ".."))

a <- run_analysis()
f <- facts(a)
b <- brief_facts(a)
page <- brief_typst(f, b)

test_that("the brief lists the countries the article names as reassuring but hidden", {
  expect_identical(paste0(paste(b$rows$name[-nrow(b$rows)], collapse = ", "), " and ", b$rows$name[nrow(b$rows)]),
                   f$low_but_hidden)
  expect_true(all(b$rows$within - b$rows$official >= 5 - RECONCILE_MAX))
  expect_true(all(diff(b$rows$hidden) <= 0))
})

test_that("every percentage on the page comes from the analysis", {
  # Lines that set a width or a length are layout (100%, 96%), not figures.
  text <- grep("width:|length:", strsplit(page, "\n", fixed = TRUE)[[1]], value = TRUE, invert = TRUE)
  found <- unique(unlist(regmatches(text, gregexpr("[0-9]+(\\.[0-9]+)?%", text))))
  rows <- dplyr::bind_rows(b$rows, b$eu)
  allowed <- c(
    unlist(f, use.names = FALSE),
    fmt_pct(abs(rows$official)), fmt_pct(rows$within), fmt_share(rows$share_250),
    "5%"                                  # the Directive's threshold for a joint pay assessment
  )
  expect_equal(setdiff(found, allowed), character())
})

test_that("the brief carries the headline figures", {
  for (x in c(f$eu_within, f$eu_2022, f$eu_250, f$it$gap, f$it$within, f$pl_large, f$pl_small, f$max_diff,
              paste(f$within_above, "of the", f$countries))) {
    expect_true(grepl(x, page, fixed = TRUE), info = x)
  }
})

test_that("the brief is plain ASCII, so the R locale cannot change it", {
  expect_false(grepl("[^\x01-\x7F]", page, perl = TRUE))
})

test_that("the README counts the brief's countries correctly", {
  readme <- paste(readLines("README.md"), collapse = " ")
  expect_true(grepl(paste("the", number_word(nrow(b$rows)), "countries where the headline hides most"), readme,
                    fixed = TRUE))
})
