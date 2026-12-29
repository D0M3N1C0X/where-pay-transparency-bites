# The data dictionary describes every table and every column that exists, and nothing else.
withr::local_dir(testthat::test_path("..", ".."))

test_that("outputs/README.md covers every column of every table", {
  doc <- readLines("outputs/README.md")
  files <- list.files("outputs", pattern = "[.]csv$")
  rows <- grep("^\\| `[a-z0-9_]+[.]csv`", doc, value = TRUE)
  expect_setequal(sub("^\\| `([^`]+)`.*", "\\1", rows), files)
  for (file in files) {
    row <- rows[startsWith(rows, paste0("| `", file, "`"))]
    columns <- names(utils::read.csv(file.path("outputs", file), nrows = 1))
    for (column in columns) expect_true(grepl(paste0("`", column, "`"), row, fixed = TRUE), info = paste(file, column))
  }
})
