# The YAML files and the settings made from them.

test_that("the default analysis is one model of the course data", {
  settings <- read_settings("analysis")
  expect_identical(settings$model, "together")
  expect_identical(settings$data, "course")
  expect_identical(settings$leave_out_failed, FALSE)
  expect_identical(settings$alpha, 0.05)
  expect_identical(settings$level, 0.95)
})

test_that("changes replace the values of the file", {
  settings <- read_settings("analysis", list(model = "separate", alpha = 0.01))
  expect_identical(settings$model, "separate")
  expect_identical(settings$alpha, 0.01)
  expect_identical(settings$data, "course")
})

test_that("written settings are read back unchanged", {
  settings <- read_settings("analysis", list(data = "article", leave_out_failed = TRUE))
  file <- withr::local_tempfile(fileext = ".yaml")
  write_settings(settings, file)
  expect_identical(read_settings("analysis", path = file), settings)
})

test_that("unknown and missing keys stop and are named", {
  expect_error(read_settings("analysis", list(modle = "separate")), "unknown.*modle")
  file <- withr::local_tempfile(lines = "alpha: 0.05")
  expect_error(read_settings("analysis", path = file), "missing.*model")
})

test_that("values that make no sense stop and name the possible ones", {
  expect_error(read_settings("analysis", list(model = "both")), "model.*together, separate")
  expect_error(read_settings("analysis", list(data = "lock5")), "data.*course, article")
  expect_error(read_settings("analysis", list(leave_out_failed = "maybe")), "leave_out_failed.*true or false")
  expect_error(read_settings("analysis", list(alpha = 5)), "alpha.*between 0 and 1")
  expect_error(read_settings("analysis", list(level = "high")), "level.*between 0 and 1")
})

test_that("settings cannot be changed after they are read", {
  settings <- read_settings("analysis")
  expect_error(settings$alpha <- 0.5, "read-only")
  expect_error(settings[["alpha"]] <- 0.5, "read-only")
})

test_that("paths are absolute, from any folder of the project", {
  expect_true(file.exists(read_settings("paths")$data))
  withr::local_dir(file.path(project_root(), "docs"))
  expect_true(file.exists(read_settings("paths")$data))
})

test_that("a folder outside the project is an error that says what to do", {
  withr::local_dir(withr::local_tempdir())
  expect_error(project_root(), "inside the project folder")
})

test_that("KEY=VALUE is read as YAML", {
  expect_identical(parse_changes(c("alpha=0.01", "model=separate")), list(alpha = 0.01, model = "separate"))
  expect_identical(parse_changes("leave_out_failed=true"), list(leave_out_failed = TRUE))
  expect_identical(parse_changes(NULL), list())
  expect_error(parse_changes("alpha"), "KEY=VALUE")
  expect_error(parse_changes("model="), "model has no value")
  expect_error(parse_changes("model=null"), "has no value")
})

test_that("the lock file has every package that DESCRIPTION names, also those for tests and notebooks", {
  fields <- read.dcf(file.path(project_root(), "DESCRIPTION"), c("Imports", "Suggests"))
  packages <- trimws(unlist(strsplit(fields, ",")))
  locked <- names(jsonlite::read_json(file.path(project_root(), "renv.lock"))$Packages)
  expect_equal(setdiff(packages, locked), character(0))
})
