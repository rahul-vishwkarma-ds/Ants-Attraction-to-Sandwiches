# The SPSS file, its checks, the counts of the article and the description of the data.

data <- load_data()
article <- load_article()
raw <- read_spss(read_settings("paths")$data)
version <- function(...) choose_data(data, article, read_settings("analysis", list(...)))

test_that("the file has 24 sandwiches, each twice", {
  expect_identical(names(data), c("Trial", "Bread", "Topping", "Butter", "Ants"))
  expect_identical(data$Trial, 1:48)
  expect_true(all(table(data$Bread, data$Topping, data$Butter) == 2))
  expect_identical(levels(data$Bread), c("White", "Multigrain", "Wholegrain", "Rye"))
  expect_identical(levels(data$Topping), c("Ham and pickles", "Peanut butter", "Yeast spread"))
  expect_identical(levels(data$Butter), c("With", "Without"))
})

test_that("the breads have the names of the SPSS file, not those of the first report", {
  expect_equal(c(tapply(data$Ants, data$Bread, mean)),
               c(White = 44.5, Multigrain = 43, Wholegrain = 44.25, Rye = 42.25))
  first <- data[1, ]
  expect_identical(c(as.character(first$Bread), as.character(first$Topping), as.character(first$Butter)),
                   c("Wholegrain", "Ham and pickles", "Without"))
  expect_equal(first$Ants, 34)
})

test_that("the names follow the file: other codes for the same names give the same sandwiches", {
  changed <- raw
  changed$Brot <- 5 - raw$Brot                                                   # 1 2 3 4 -> 4 3 2 1
  attr(changed$Brot, "value.labels") <- 5 - attr(raw$Brot, "value.labels")
  expect_identical(as.character(check_table(changed)$Bread), as.character(data$Bread))
})

test_that("a name that is not known, or a code without a name, stops", {
  changed <- raw
  names(attr(changed$Brot, "value.labels"))[1] <- "Toast"
  expect_error(check_table(changed), "Brot.*Toast.*Roggen")
  changed <- raw
  changed$Belag[7] <- 9
  expect_error(check_table(changed), "Belag.*no name.*9")
})

test_that("a missing column stops and is named", {
  expect_error(check_table(raw[c("Ameisen", "Brot", "Butter")]), "columns are missing: Belag")
})

test_that("missing and negative counts stop with their row", {
  changed <- raw
  changed$Ameisen[5] <- NA
  expect_error(check_table(changed), "Ameisen.*row.*5")
  changed$Ameisen[5] <- -3
  expect_error(check_table(changed), "Ameisen.*row.*5")
})

test_that("a sandwich that was not tested twice stops and is named", {
  fewer <- lapply(raw, function(column) {
    structure(column[-1], value.labels = attr(column, "value.labels"))
  })
  expect_error(check_table(fewer), "twice.*Wholegrain, Ham and pickles, Without butter: 1")
  more <- raw
  more$Butter[1] <- 1
  expect_error(check_table(more), "Wholegrain, Ham and pickles, With butter: 3")
})

test_that("the article changes four counts and nothing else", {
  expect_identical(version(), data)
  published <- version(data = "article")
  expect_identical(published[-5], data[-5])
  changed <- published$Ants != data$Ants
  expect_equal(published$Trial[changed], c(3, 26, 42, 43))
  expect_equal(published$Ants[changed], c(67.5, 43, 2, 97))
})

test_that("the two failed measurements can be left out of both versions", {
  expect_identical(nrow(version(data = "article", leave_out_failed = TRUE)), 46L)
  expect_identical(setdiff(1:48, version(leave_out_failed = TRUE)$Trial), 42:43)
})

test_that("a file of the article that does not fit the course file stops with the trial", {
  changed <- article
  changed$Course[2] <- 47
  expect_error(choose_data(data, changed, read_settings("analysis")), "trial 26")
  changed <- article
  changed$Bread[4] <- "White"
  expect_error(choose_data(data, changed, read_settings("analysis")), "trial 43")
  changed <- article
  changed$Trial[1] <- 99
  expect_error(choose_data(data, changed, read_settings("analysis")), "trial 99")
})

test_that("the file of the article needs its columns, and yes or no", {
  file <- function(...) withr::local_tempfile(lines = c(...), .local_envir = parent.frame(2))
  expect_error(load_article(file("Trial;Bread", "3;Rye")), "columns are missing")
  header <- "Trial,Bread,Topping,Butter,Course,Article,Failed"
  expect_error(load_article(file(header, "3,Rye,Ham and pickles,With,67,67.5,maybe")), "Failed.*yes or no")
  expect_error(load_article(file(header, "3,Rye,Ham and pickles,With,67,,no")), "Article.*number")
})

test_that("the summary has the numbers of every level and the four counts", {
  summary <- data_summary(data, article)
  expect_equal(summary$sandwiches, 48)
  ham <- unlist(summary$by_topping$`Ham and pickles`)
  expect_equal(ham, c(n = 16, mean = 55.5, median = 58.5, sd = 12.055428, min = 34, max = 76), tolerance = 1e-5)
  expect_named(summary$by_bread, levels(data$Bread))
  expect_equal(summary$by_butter$With$n, 24)
  expect_equal(summary$different$Article, c(67.5, 43, 2, 97))
})
