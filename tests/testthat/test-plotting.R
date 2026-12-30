# The numbers behind the figures, and that the figures can be drawn.

data <- load_data()
metrics <- analyze(data, read_settings("analysis"))

test_that("numbers are rounded without the noise of the last digits", {
  expect_identical(number(10.75 - 1e-14, 1), "10.8")
  expect_identical(number(c(2, -4.26), 1), c("2.0", "\u22124.3"))
  expect_identical(number(0.4, 0), "0")
})

test_that("the rows of the main figure are all pairs: toppings, butter, breads", {
  rows <- difference_rows(metrics)
  expect_identical(levels(rows$factor), c("Topping", "Butter", "Bread"))
  expect_identical(as.character(rows$factor), rep(c("Topping", "Butter", "Bread"), c(3, 1, 6)))
  expect_identical(rows$label[1:4], c("Ham and pickles – peanut butter", "Ham and pickles – yeast spread",
                                      "Peanut butter – yeast spread", "With butter – without butter"))
  expect_identical(rows$label[10], "Wholegrain – rye")
  expect_equal(rows$estimate[1:4], c(15.125, 20.875, 5.75, 10.75))
})

test_that("only intervals without zero are marked", {
  expect_identical(difference_rows(metrics)$clear, c(TRUE, TRUE, FALSE, TRUE, rep(FALSE, 6)))
})

test_that("the averages in the second figure are those of eight pieces", {
  means <- count_means(data)
  expect_identical(nrow(means), 6L)
  ham <- means[means$Topping == "Ham and pickles" & means$Butter == "With", ]
  expect_equal(ham$Ants, mean(c(66, 59, 63, 76, 58, 41, 67, 65)))
})

test_that("the figures are drawn without warnings", {
  file <- withr::local_tempfile(fileext = ".png")
  expect_no_warning(save_figure(plot_differences(difference_rows(metrics)), file, width = 8, height = 4))
  expect_gt(file.size(file), 5000)
  expect_no_warning(save_figure(plot_counts(data), file, width = 8, height = 4))
  expect_gt(file.size(file), 5000)
})
