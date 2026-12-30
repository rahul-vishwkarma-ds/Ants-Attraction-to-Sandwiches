# The plan, the run folders and the scripts.

plan_folder <- file.path(project_root(), "experiments", "01_sandwiches")
plan <- read_plan(plan_folder)

times <- function(folder) {
  files <- list.files(folder, recursive = TRUE, full.names = TRUE)
  stats::setNames(tools::md5sum(files), files)
}
small_plan <- function(...) {
  folder <- withr::local_tempdir(.local_envir = parent.frame())
  writeLines(c("statement: s", "runs:", ...), file.path(folder, "hypothesis.yaml"))
  read_plan(folder)
}

test_that("the plan has the main result, the report and the two checks with the article", {
  expect_named(plan$runs, c("r01_one_model", "r02_report", "r03_article", "r04_article_all"))
  expect_match(plan$statement, "Topping and butter")
  expect_identical(plan$runs$r01_one_model, read_settings("analysis"))
  expect_identical(plan$runs$r02_report$model, "separate")
  expect_identical(plan$runs$r03_article$leave_out_failed, TRUE)
  expect_identical(plan$runs$r04_article_all$leave_out_failed, FALSE)
})

test_that("a plan with a wrong label or an unknown key stops", {
  expect_error(small_plan("  main: {model: separate}"), "r01_name.*main")
  folder <- withr::local_tempdir()
  writeLines(c("statement: s", "seed: 1", "runs: {r01_a: {}}"), file.path(folder, "hypothesis.yaml"))
  expect_error(read_plan(folder), "seed")
})

test_that("a plan runs completely, and a second time changes nothing", {
  small <- small_plan("  r01_a: {}", "  r02_b: {model: separate}")
  out <- withr::local_tempdir()
  expect_message(run_plan(small, out), "r02_b")
  expect_true(all(is_finished(file.path(out, c("r01_a", "r02_b")))))
  expect_true(file.exists(file.path(out, "data_summary.json")))
  before <- times(out)
  expect_message(run_plan(small, out), "nothing to do")
  expect_identical(times(out), before)
})

test_that("a run records settings, results, data, code and versions", {
  folder <- file.path(withr::local_tempdir(), "r01_a")
  metrics <- run_analysis(folder, read_settings("analysis", list(data = "article", leave_out_failed = TRUE)))
  run <- read_run(folder)
  expect_identical(run$settings$data, "article")
  expect_equal(run$metrics$sandwiches, 46)
  expect_equal(run$metrics$tests$p, metrics$tests$p)
  expect_equal(run$metrics$differences$low, metrics$differences$low)
  expect_named(run$info$data, c("data/raw/Sandwich.sav", "data/raw/article_counts.csv"))
  expect_identical(run$info$data[["data/raw/Sandwich.sav"]], unname(tools::md5sum(read_settings("paths")$data)))
  expect_match(run$info$git, "^[0-9a-f]{7,}(-dirty)?$|^unknown$")
  expect_true(all(c("R", "foreign", "jsonlite", "yaml") %in% names(run$info$versions)))
  expect_true(file.exists(file.path(folder, "differences.png")))
})

test_that("results with other settings stop the plan and are not overwritten", {
  small <- small_plan("  r01_a: {}")
  run_analysis(file.path(small$folder, "r01_a"), read_settings("analysis", list(alpha = 0.01)))
  before <- times(small$folder)
  expect_error(run_plan(small), "r01_a.*alpha.*0.01.*0.05")
  expect_identical(times(small$folder), before)
})

test_that("results from other data stop the plan, for each of the two files", {
  small <- small_plan("  r01_a: {}")
  folder <- file.path(small$folder, "r01_a")
  run_analysis(folder, small$runs$r01_a)
  original <- read_json(file.path(folder, "run_info.json"))
  for (file in names(original$data)) {
    changed <- original
    changed$data[[file]] <- "0"
    write_json(changed, file.path(folder, "run_info.json"))
    expect_error(run_plan(small), paste0("r01_a.*other data.*", basename(file)))
  }
})

test_that("a run that was stopped halfway is repeated", {
  small <- small_plan("  r01_a: {}")
  folder <- file.path(small$folder, "r01_a")
  run_analysis(folder, small$runs$r01_a)
  file.remove(file.path(folder, "run_info.json"))
  expect_false(is_finished(folder))
  expect_message(run_plan(small), "r01_a")
  expect_true(is_finished(folder))
})

test_that("a dry run only says what it would do", {
  out <- withr::local_tempdir()
  expect_message(run_plan(plan, out, dry_run = TRUE), "would run r01_one_model")
  expect_identical(list.files(out), character())
})

test_that("a new run gets the next free number, and a name that is no folder name stops", {
  base <- withr::local_tempdir()
  expect_identical(basename(next_run_folder(base, "strict")), "r01_strict")
  dir.create(file.path(base, "r07_other"))
  expect_identical(basename(next_run_folder(base, "strict")), "r08_strict")
  expect_error(next_run_folder(base, "a/b"), "a/b.*letters, digits")
  expect_error(next_run_folder(base, ""), "letters, digits")
})

test_that("arguments of the scripts are read, and unknown or incomplete ones stop", {
  args <- read_arguments(c("plan", "--out", "x", "--set", "a=1", "--set", "b=2", "--dry-run"),
                         values = c("out", "set"), flags = "dry-run")
  expect_identical(args, list(positional = "plan", out = "x", set = c("a=1", "b=2"), "dry-run" = TRUE))
  expect_error(read_arguments("--ouy", values = "out"), "--ouy.*--out")
  expect_error(read_arguments("--out", values = "out"), "--out needs a value")
  expect_error(read_arguments(c("--out", "--dry-run"), values = "out", flags = "dry-run"), "--out needs a value")
})

test_that("the committed results are those of the current code and data", {
  out <- withr::local_tempdir()
  suppressMessages(run_plan(plan, out))
  for (file in c("data_summary.json", file.path(names(plan$runs), "metrics.json"))) {
    expect_equal(read_json(file.path(plan_folder, file)), read_json(file.path(out, file)), tolerance = 1e-10)
  }
})

test_that("the scripts work from the command line", {
  withr::local_dir(project_root())
  out <- withr::local_tempdir()
  output <- system2("Rscript", c("scripts/run_hypothesis.R", "experiments/01_sandwiches", "--out", out, "--dry-run"),
                    stdout = TRUE, stderr = TRUE)
  expect_match(paste(output, collapse = "\n"), "would run r02_report")
  expect_identical(list.files(out), character())
})
