# Numbers as text.

test_that("numbers are rounded without the noise of the last digits", {
  expect_identical(number(10.75 - 1e-14, 1), "10.8")
  expect_identical(number(c(2, -4.26), 1), c("2.0", "\u22124.3"))
  expect_identical(number(0.4, 0), "0")
  expect_identical(number(-0.04, 1), "0.0")
})

test_that("an interval is written behind its estimate", {
  expect_identical(interval(data.frame(estimate = c(5.75, 2), low = c(-4.6, 1), high = c(16.1, 3))),
                   c("5.8 (\u22124.6 to 16.1)", "2.0 (1.0 to 3.0)"))
})

test_that("p-values are written without powers of ten", {
  expect_identical(p_value(c(0.9606, 0.0123, 0.00284, 3.08e-05, 5.9e-06, 1)),
                   c("0.96", "0.012", "0.003", "0.00003", "0.000006", "1.00"))
  expect_identical(p_value(0.0999), "0.100")
})
