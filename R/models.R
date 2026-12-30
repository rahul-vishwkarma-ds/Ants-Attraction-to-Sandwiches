# models.R
# ========
# Do bread, topping and butter change the number of ants?
#
#     result <- analyze_files(read_settings("analysis"))
#     result$tests                  # one test each for bread, topping and butter
#     result$differences            # every pair of levels, with intervals and corrected p-values
#
# Two ways (setting `model`):
#
#   together   one linear model, Ants ~ Bread + Topping + Butter. Every factor is tested while the other two are in the
#              model, so their effects do not count as noise.
#   separate   one model per factor, and for a pair only the pieces with these two levels: the ANOVA and the t-tests of
#              the first report.
#
# A factor with several levels gives several pairs. Their p-values are corrected with the methods of Bonferroni and of
# Holm (1979), Scandinavian Journal of Statistics 6, 65-70. The intervals are those of Bonferroni: an interval of 95 %
# means that all intervals of one factor hold their true values together in at least 95 % of repeated experiments.

#' The whole analysis of the version of the data that the settings ask for (course or article, all or without the failed
#' measurements).
analyze_files <- function(settings) analyze(choose_data(load_data(), load_article(), settings), settings)

#' The same for a table that is already chosen: `data` and `leave_out_failed` of the settings are not looked at.
analyze <- function(data, settings) {
  together <- settings$model == "together"
  models <- lapply(stats::setNames(FACTORS, FACTORS), function(name) fit(data, if (together) FACTORS else name))
  tests <- do.call(rbind, lapply(FACTORS, function(name) factor_test(models[[name]], name)))
  tests$p_bonferroni <- stats::p.adjust(tests$p, "bonferroni")
  tests$significant <- tests$p < settings$alpha
  list(
    sandwiches = nrow(data),
    tests = tests,
    means = do.call(rbind, lapply(FACTORS, function(name) level_means(models[[name]], data, name))),
    differences = do.call(rbind, lapply(FACTORS, function(name) {
      differences(data, name, models[[name]], pairs_only = !together, settings$alpha, settings$level)
    })),
    checks = model_checks(data)
  )
}

fit <- function(data, factors) stats::lm(stats::reformulate(factors, "Ants"), data)

#' The model with the factor against the model without it. `spread` is the standard deviation of the noise, in ants.
factor_test <- function(model, name) {
  comparison <- stats::drop1(model, scope = stats::reformulate(name), test = "F")[name, ]
  data.frame(factor = name, df = comparison$Df, df_residual = stats::df.residual(model), f = comparison$`F value`,
             p = comparison$`Pr(>F)`, spread = stats::sigma(model))
}

#' The mean of every level if all sandwiches were tested equally often. n counts the pieces that were used.
level_means <- function(model, data, name) {
  every <- expand.grid(lapply(data[FACTORS], levels))
  expected <- stats::predict(model, every)
  data.frame(factor = name, level = levels(data[[name]]), n = as.vector(table(data[[name]])),
             mean = as.vector(tapply(expected, every[[name]], mean)))
}

#' Every pair of levels, first minus second. With pairs_only, a pair is compared without the pieces of other levels.
differences <- function(data, name, model, pairs_only, alpha, level) {
  pairs <- utils::combn(levels(data[[name]]), 2)
  rows <- lapply(seq_len(ncol(pairs)), function(i) {
    pair <- pairs[, i]
    if (pairs_only) model <- fit(droplevels(data[data[[name]] %in% pair, ]), name)
    data.frame(factor = name, first = pair[1], second = pair[2],
               difference(model, data, name, pair, 1 - (1 - level) / ncol(pairs)))
  })
  rows <- do.call(rbind, rows)
  rows$p_bonferroni <- stats::p.adjust(rows$p, "bonferroni")
  rows$p_holm <- stats::p.adjust(rows$p, "holm")
  rows$significant <- rows$p_bonferroni < alpha
  rows
}

#' Two sandwiches that differ only in this factor: difference, interval and p-value of the t-test in the model.
difference <- function(model, data, name, pair, level) {
  two <- data[c(1, 1), FACTORS]
  two[[name]] <- factor(pair, levels = levels(data[[name]]))
  x <- stats::model.matrix(stats::delete.response(stats::terms(model)), two, xlev = model$xlevels)
  contrast <- x[1, ] - x[2, ]
  estimate <- sum(contrast * stats::coef(model))
  error <- sqrt(sum(contrast * stats::vcov(model) %*% contrast))
  df <- stats::df.residual(model)
  width <- stats::qt(1 - (1 - level) / 2, df) * error
  data.frame(estimate = estimate, low = estimate - width, high = estimate + width,
             p = 2 * stats::pt(-abs(estimate / error), df))
}

#' p-values of the checks of the one model; a small one speaks against the assumption.
#' normality: Shapiro-Wilk test of the residuals. equal_spread: Bartlett's test for every factor. trend: do the counts
#' change with the number of the trial? interaction: does the effect of one factor depend on the other two together?
model_checks <- function(data) {
  model <- fit(data, FACTORS)
  every_term <- stats::anova(fit(data, paste(FACTORS, collapse = "*")))
  list(
    normality = stats::shapiro.test(stats::residuals(model))$p.value,
    equal_spread = lapply(stats::setNames(FACTORS, FACTORS), function(name) {
      stats::bartlett.test(stats::reformulate(name, "Ants"), data)$p.value
    }),
    trend = factor_test(fit(data, c(FACTORS, "Trial")), "Trial")$p,
    interaction = every_term[paste(FACTORS, collapse = ":"), "Pr(>F)"]
  )
}

#' How likely is at least one false alarm in several tests with the limit alpha, if there is no difference at all?
#' Exact for independent tests, and the largest possible value for any tests.
false_alarm <- function(tests, alpha) list(independent = 1 - (1 - alpha)^tests, at_most = min(1, tests * alpha))
