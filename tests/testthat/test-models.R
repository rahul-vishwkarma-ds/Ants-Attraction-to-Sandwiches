# The model, the tests and the differences, against tables made by hand and against R.

data <- load_data()
article <- load_article()
settings <- function(...) read_settings("analysis", list(...))
main <- analyze(data, settings())
separate <- analyze(data, settings(model = "separate"))
row_of <- function(result, first, second) {
  result$differences[result$differences$first == first & result$differences$second == second, ]
}

# ants = 20, + 0/1/2/3 for the breads, + 10/5/0 for the toppings, + 4 with butter, and +1/-1 for the two pieces
exact <- data
exact$Ants <- 20 + (as.integer(data$Bread) - 1) + c(10, 5, 0)[data$Topping] + 4 * (data$Butter == "With") +
  ifelse(duplicated(data[c("Bread", "Topping", "Butter")]), 1, -1)

test_that("the differences of a table made by hand are found, in one model and separately", {
  for (model in c("together", "separate")) {
    result <- analyze(exact, settings(model = model))
    expect_equal(row_of(result, "Ham and pickles", "Yeast spread")$estimate, 10)
    expect_equal(row_of(result, "Peanut butter", "Yeast spread")$estimate, 5)
    expect_equal(row_of(result, "With", "Without")$estimate, 4)
    expect_equal(row_of(result, "White", "Rye")$estimate, -3)
    expect_equal(result$means$mean[result$means$level == "With"] - result$means$mean[result$means$level == "Without"], 4)
  }
})

test_that("there is one row for every pair, first minus second", {
  expect_identical(c(table(main$differences$factor)), c(Bread = 6L, Butter = 1L, Topping = 3L))
  expect_identical(main$tests$factor, c("Bread", "Topping", "Butter"))
  expect_equal(main$tests$df, c(3, 2, 1))
  expect_equal(main$tests$df_residual, c(41, 41, 41))
})

test_that("the tests of one model equal those of R", {
  r <- stats::anova(stats::lm(Ants ~ Bread + Topping + Butter, data))
  expect_equal(main$tests$f, r$`F value`[1:3])
  expect_equal(main$tests$p, r$`Pr(>F)`[1:3])
  expect_equal(main$tests$spread, rep(sqrt(r$`Mean Sq`[4]), 3))
})

test_that("the intervals of one model equal the formula for equal numbers", {
  topping <- row_of(main, "Ham and pickles", "Peanut butter")
  width <- qt(1 - 0.05 / 3 / 2, 41) * main$tests$spread[1] * sqrt(1 / 16 + 1 / 16)
  expect_equal(c(topping$low, topping$high), topping$estimate + c(-width, width))
  butter <- row_of(main, "With", "Without")
  width <- qt(0.975, 41) * main$tests$spread[1] * sqrt(1 / 24 + 1 / 24)      # one pair: nothing to correct
  expect_equal(c(butter$low, butter$high), butter$estimate + c(-width, width))
})

test_that("separate tests equal aov and t.test with pooled variance", {
  for (i in 1:3) {
    r <- summary(stats::aov(stats::reformulate(separate$tests$factor[i], "Ants"), data))[[1]]
    expect_equal(separate$tests$f[i], r$`F value`[1])
    expect_equal(separate$tests$p[i], r$`Pr(>F)`[1])
  }
  ants <- split(data$Ants, data$Topping)
  r <- stats::t.test(ants$`Ham and pickles`, ants$`Peanut butter`, var.equal = TRUE, conf.level = 1 - 0.05 / 3)
  ours <- row_of(separate, "Ham and pickles", "Peanut butter")
  expect_equal(c(ours$low, ours$high, ours$p), c(r$conf.int[1:2], r$p.value))
})

test_that("the corrections for several tests equal those of R, within each factor", {
  for (factor in c("Bread", "Topping", "Butter")) {
    rows <- main$differences[main$differences$factor == factor, ]
    expect_equal(rows$p_bonferroni, stats::p.adjust(rows$p, "bonferroni"))
    expect_equal(rows$p_holm, stats::p.adjust(rows$p, "holm"))
  }
  expect_equal(main$tests$p_bonferroni, pmin(1, 3 * main$tests$p))
})

test_that("an interval without zero and a corrected p-value below the limit are the same thing", {
  for (result in list(main, separate)) {
    rows <- result$differences
    expect_identical(rows$low > 0 | rows$high < 0, rows$significant)
  }
  strict <- analyze(data, settings(alpha = 0.001))
  expect_identical(strict$tests$significant, c(FALSE, TRUE, FALSE))
})

test_that("with unequal numbers, the order of the factors changes nothing", {
  left_out <- choose_data(data, article, settings(leave_out_failed = TRUE))
  result <- analyze(left_out, settings(leave_out_failed = TRUE))
  last <- function(formula) utils::tail(stats::anova(stats::lm(formula, left_out))$`Pr(>F)`, 2)[1]
  expect_equal(result$tests$p, c(last(Ants ~ Topping + Butter + Bread), last(Ants ~ Bread + Butter + Topping),
                                 last(Ants ~ Bread + Topping + Butter)))
  expect_equal(result$sandwiches, 46)
})

test_that("with unequal numbers, the means of the model weight every sandwich equally", {
  left_out <- choose_data(data, article, settings(leave_out_failed = TRUE))
  result <- analyze(left_out, settings(leave_out_failed = TRUE))
  fit <- stats::lm(Ants ~ Bread + Topping + Butter, left_out)
  all_sandwiches <- expand.grid(lapply(left_out[c("Bread", "Topping", "Butter")], levels))
  expected <- mean(stats::predict(fit, all_sandwiches)[all_sandwiches$Topping == "Yeast spread"])
  yeast <- result$means[result$means$level == "Yeast spread", ]
  expect_equal(yeast$mean, expected)
  expect_equal(yeast$n, 15)
  expect_gt(abs(expected - mean(left_out$Ants[left_out$Topping == "Yeast spread"])), 0.01)
  means <- stats::setNames(result$means$mean, result$means$level)
  expect_equal(row_of(result, "With", "Without")$estimate, means[["With"]] - means[["Without"]])
})

test_that("the checks belong to the one model", {
  fit <- stats::lm(Ants ~ Bread + Topping + Butter, data)
  expect_equal(main$checks$normality, stats::shapiro.test(stats::residuals(fit))$p.value)
  expect_equal(main$checks$equal_spread$Topping, stats::bartlett.test(Ants ~ Topping, data)$p.value)
  expect_equal(main$checks$trend, 0.4413838, tolerance = 1e-6)
  expect_equal(main$checks$interaction, 0.005596814, tolerance = 1e-6)
  expect_identical(separate$checks, main$checks)
})

test_that("the chance of a false alarm grows with the number of tests", {
  expect_equal(false_alarm(1, 0.05), list(independent = 0.05, at_most = 0.05))
  expect_equal(false_alarm(3, 0.05), list(independent = 0.142625, at_most = 0.15))
  expect_equal(false_alarm(40, 0.05)$at_most, 1)
})

test_that("an analysis from the files uses the version of the data that the settings ask for", {
  published <- analyze_files(settings(data = "article", leave_out_failed = TRUE))
  expect_equal(published$sandwiches, 46)
  expect_equal(signif(published$tests$p, 2), c(0.82, 5.9e-06, 0.0012))
  expect_equal(analyze_files(settings())$tests, main$tests)
})
