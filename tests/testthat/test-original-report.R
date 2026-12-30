# The numbers of the report that was handed in (archive/output/Report_Project_2_..._corrected.pdf), and those of the design.

data <- load_data()
article <- load_article()
result <- function(...) {
  settings <- read_settings("analysis", list(...))
  analyze(choose_data(data, article, settings), settings)
}
report <- result(model = "separate")
main <- result()

test_that("table 1: the tests of bread and topping", {
  tests <- report$tests[1:2, ]
  expect_equal(tests$df, c(3, 2))
  expect_equal(signif(tests$f, 4)[2], 11.85)
  expect_equal(round(tests$f[1], 3), 0.055)
  expect_equal(round(tests$p[1], 5), 0.98267)
  expect_equal(signif(tests$p[2], 3), 7.35e-05)
})

test_that("table 2: the pairs of toppings after Bonferroni, and butter", {
  toppings <- report$differences[report$differences$factor == "Topping", ]
  expect_equal(toppings$first, c("Ham and pickles", "Ham and pickles", "Peanut butter"))
  expect_equal(toppings$second, c("Peanut butter", "Yeast spread", "Yeast spread"))
  expect_lt(max(abs(toppings$p_bonferroni - c(0.00853, 0.00005, 0.63687))), 1e-5)
  expect_lt(abs(report$tests$p[3] - 0.01232), 1e-5)
})

test_that("table 3: the numbers of every level, with the right names of the breads", {
  summary <- data_summary(data, article)
  expect_level <- function(level, median, mean, sd) {
    expect_lte(abs(level$median - median), 0.51)     # the report prints 42. for 42.5
    expect_lt(abs(level$mean - mean), 0.06)
    expect_lt(abs(level$sd - sd), 0.06)
  }
  expect_level(summary$by_bread$White, 48, 44.5, 14.6)             # "wholegrain" in the report
  expect_level(summary$by_bread$Multigrain, 40, 43, 18.2)
  expect_level(summary$by_bread$Wholegrain, 42, 44.2, 13.4)        # "rye"
  expect_level(summary$by_bread$Rye, 44.5, 42.2, 15.9)             # "white bread"
  expect_level(summary$by_topping$`Ham and pickles`, 58.5, 55.5, 12.1)
  expect_level(summary$by_topping$`Peanut butter`, 44.5, 40.4, 14.2)
  expect_level(summary$by_topping$`Yeast spread`, 34.5, 34.6, 11.2)
  expect_level(summary$by_butter$With, 49, 48.9, 14.5)
  expect_level(summary$by_butter$Without, 37, 38.1, 14.1)
})

test_that("one model: topping and butter matter, for bread no difference is shown", {
  expect_equal(signif(main$tests$p, 3), c(0.961, 3.08e-05, 0.00284))
  expect_identical(main$tests$significant, c(FALSE, TRUE, TRUE))
  rows <- main$differences[main$differences$factor != "Bread", ]
  expect_equal(rows$estimate, c(15.125, 20.875, 5.75, 10.75))
  expect_equal(round(rows$low, 1), c(4.8, 10.5, -4.6, 3.9))
  expect_equal(round(rows$high, 1), c(25.5, 31.2, 16.1, 17.6))
  expect_equal(signif(rows$p_bonferroni[1:3], 2), c(0.0022, 0.00003, 0.52), tolerance = 0.02)
  expect_equal(signif(rows$p_holm[1:3], 2), c(0.0015, 0.00003, 0.17), tolerance = 0.02)
})

test_that("the counts of the article give the same answers", {
  expect_equal(signif(result(data = "article", leave_out_failed = TRUE)$tests$p, 2), c(0.82, 5.9e-06, 0.0012))
  expect_equal(signif(result(data = "article")$tests$p, 2), c(0.43, 2.2e-06, 0.0044))
})
