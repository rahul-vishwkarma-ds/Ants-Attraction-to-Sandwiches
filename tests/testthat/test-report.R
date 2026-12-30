# The report is made from the records, and the README has no number that is not in it.

report_file <- function(ending) {
  file.path(project_root(), "report/01_sandwiches", paste0("01_sandwiches_report.", ending))
}
read_text <- function(path) paste(readLines(path, encoding = "UTF-8"), collapse = "\n")
experiment <- file.path(read_settings("paths")$experiments, "01_sandwiches")
readme <- read_text(file.path(project_root(), "README.md"))
# the cells of the row of the README that starts with this name
readme_row <- function(name) {
  lines <- gsub("*", "", strsplit(readme, "\n")[[1]], fixed = TRUE)
  row <- lines[startsWith(lines, paste0("| ", name, " |"))]
  trimws(strsplit(row, "|", fixed = TRUE)[[1]])[-1]
}

test_that("plain text becomes LaTeX", {
  expect_equal(to_tex("**a** 5 %"), "\\textbf{a} 5\\,\\%")
  expect_equal(to_tex("p = 0.003"), "p~=~0.003")
  expect_equal(to_tex("A & B"), "A \\& B")
  expect_equal(to_tex("4 \u00d7 3, \u22124.6, a \u2013 b"), "4 $\\times$ 3, $-$4.6, a -- b")
})

test_that("a block looks the same in both formats", {
  table <- block_table(c("Run", "p"), list(c("main", "0.5 %")), note = "A note.")
  expect_equal(as_markdown(list(table)), "| Run | p |\n| --- | ---: |\n| main | 0.5 % |\n\nA note.\n")
  expect_match(as_latex(list(table)), "main & 0.5\\,\\% \\\\", fixed = TRUE)
  findings <- block_findings(list(c("Title.", "Text.")))
  expect_equal(as_markdown(list(findings)), "**Title.** Text.\n")
})

test_that("the committed report is made from the committed records", {
  blocks <- report_blocks(experiment)
  expect_equal(paste0(read_text(report_file("md")), "\n"), as_markdown(blocks))
  expect_equal(paste0(read_text(report_file("tex")), "\n"), as_latex(blocks))
})

test_that("every number with a decimal point in the results of the README is in the report", {
  results <- sub("\n## Method.*", "", sub(".*\n## Results\n", "", readme))
  numbers <- function(text) unique(regmatches(text, gregexpr("[0-9]+\\.[0-9]+", text))[[1]])
  expect_gt(length(numbers(results)), 20)
  expect_equal(setdiff(numbers(results), numbers(read_text(report_file("md")))), character(0))
})

test_that("the first table of the README shows the differences of the main run", {
  rows <- difference_rows(read_run(file.path(experiment, "r01_one_model"))$metrics)
  for (i in c(1:4, 7)) {
    expect_equal(readme_row(rows$label[i]), c(rows$label[i], interval(rows[i, ]), p_value(rows$p_bonferroni[i])))
  }
  expect_equal(which.max(abs(rows$estimate[5:10])), 3)       # row 7 is the largest difference between two breads
})

test_that("the second table of the README shows the tests of the four runs", {
  names <- c(r01_one_model = "One model", r02_report = "First report: separate tests",
             r03_article = "Published counts, without two failed measurements", r04_article_all = "Published counts, all 48")
  for (run in names(names)) {
    tests <- read_run(file.path(experiment, run))$metrics$tests
    expect_equal(readme_row(names[[run]]), c(names[[run]], p_value(tests$p)), info = run)
  }
})

test_that("a test without a result is not sold as a proof", {
  for (text in c(readme, read_text(report_file("md")))) {
    expect_match(text, "For bread, no difference is shown", fixed = TRUE)
    expect_no_match(text, "bread (does not|doesn't) matter|bread has no effect", ignore.case = TRUE)
  }
})

test_that("the example of the README respects changed settings", {
  code <- sub("\n```.*", "", sub(".*```r\n", "", readme))
  code <- gsub("pkgload::load_all()", "", code, fixed = TRUE)
  run <- function(code) {
    place <- new.env(parent = environment(analyze))
    eval(parse(text = code), place)
    place$result
  }
  main <- read_run(file.path(experiment, "r01_one_model"))$metrics
  expect_equal(run(code)$tests$p, main$tests$p)
  changed <- sub('read_settings("analysis")', 'read_settings("analysis", list(leave_out_failed = TRUE))', code, fixed = TRUE)
  expect_equal(run(changed)$sandwiches, 46)
})

test_that("the weak point is shown with the correction for four tests", {
  interaction <- read_run(file.path(experiment, "r01_one_model"))$metrics$checks$interaction
  for (text in c(readme, read_text(report_file("md")))) {
    expect_match(gsub("\\s+", " ", text), paste0("four tests .{0,40}p = ", p_value(interaction), ", or ", p_value(4 * interaction)))
  }
})
