# data.R
# ======
# From the SPSS file of the course to a checked table, and to the version of the article.
#
#     data <- load_data()                                       # one row per piece of sandwich
#     data_summary(data, load_article())$by_topping             # number, mean, median, ... of every level
#     choose_data(data, load_article(), settings)               # the version that the settings ask for
#
# The names of bread, topping and butter come from the SPSS file. The first report typed them by hand and mixed up
# three breads.

COLUMNS <- c(Brot = "Bread", Belag = "Topping", Butter = "Butter")
NAMES <- list(
  Bread = c("Wei\u00df" = "White", Mehrkorn = "Multigrain", Vollkorn = "Wholegrain", Roggen = "Rye"),
  Topping = c("Schinken-Essiggurken" = "Ham and pickles", Erdnussbutter = "Peanut butter",
              "Hefe-Brotaufstrich" = "Yeast spread"),
  Butter = c(ja = "With", nein = "Without")
)
FACTORS <- names(NAMES)
ARTICLE_COLUMNS <- c("Trial", FACTORS, "Course", "Article", "Failed")

#' The table Trial, Bread, Topping, Butter, Ants. Trial is the row number: the rows are in the order of the trials.
load_data <- function(path = read_settings("paths")$data) check_table(read_spss(path))

#' The columns as numbers; the names of the numbers are in the attribute "value.labels".
read_spss <- function(path) {
  raw <- foreign::read.spss(path, use.value.labels = FALSE, reencode = FALSE)
  lapply(raw, function(column) {
    labels <- attr(column, "value.labels")
    if (!is.null(labels)) Encoding(names(labels)) <- "UTF-8"
    structure(as.vector(column), value.labels = labels)
  })
}

#' Translate the names and check that every sandwich was tested twice.
check_table <- function(raw) {
  missing <- setdiff(c("Ameisen", names(COLUMNS)), names(raw))
  if (length(missing) > 0) stop("columns are missing: ", toString(missing), call. = FALSE)
  wrong <- which(is.na(raw$Ameisen) | raw$Ameisen < 0)
  if (length(wrong) > 0) stop("Ameisen is missing or negative in row ", toString(wrong), call. = FALSE)
  data <- data.frame(Trial = seq_along(raw$Ameisen))
  for (column in names(COLUMNS)) data[[COLUMNS[[column]]]] <- translate(raw[[column]], column)
  data$Ants <- as.vector(raw$Ameisen)

  number <- as.data.frame(table(data[FACTORS]))
  wrong <- number[number$Freq != 2, ]
  if (nrow(wrong) > 0) {
    text <- paste0(wrong$Bread, ", ", wrong$Topping, ", ", wrong$Butter, " butter: ", wrong$Freq)
    stop("every sandwich must be in the data twice, but: ", paste(text, collapse = "; "), call. = FALSE)
  }
  data
}

#' Numbers -> English names, by the names that the file gives to its numbers.
translate <- function(codes, column) {
  english <- NAMES[[COLUMNS[[column]]]]
  labels <- attr(codes, "value.labels")
  unknown <- setdiff(names(labels), names(english))
  if (length(unknown) > 0) {
    stop(column, ": unknown names in the file: ", toString(unknown), "; known: ", toString(names(english)),
         call. = FALSE)
  }
  unnamed <- setdiff(codes, labels)
  if (length(unnamed) > 0) stop(column, ": the file has no name for ", toString(unnamed), call. = FALSE)
  factor(unname(english[names(labels)[match(codes, labels)]]), levels = unname(english))
}

#' The counts that differ in the article, with the counts of the course file and whether the measurement failed.
load_article <- function(path = read_settings("paths")$article) {
  article <- utils::read.csv(path)
  missing <- setdiff(ARTICLE_COLUMNS, names(article))
  if (length(missing) > 0) stop(path, ": columns are missing: ", toString(missing), call. = FALSE)
  if (!all(article$Failed %in% c("yes", "no"))) stop(path, ": Failed must be yes or no", call. = FALSE)
  for (column in c("Course", "Article")) {
    if (!is.numeric(article[[column]]) || anyNA(article[[column]])) {
      stop(path, ": ", column, " must be a number", call. = FALSE)
    }
  }
  article[ARTICLE_COLUMNS]
}

#' The data of the settings: with the counts of the course or of the article, with or without the failed measurements.
choose_data <- function(data, article, settings) {
  rows <- match(article$Trial, data$Trial)
  fits <- !is.na(rows) & data$Ants[rows] == article$Course
  for (name in FACTORS) fits <- fits & as.character(data[[name]][rows]) == article[[name]]
  if (!all(fits)) {
    stop("the counts of the article do not fit the course file: trial ", toString(article$Trial[!fits]), call. = FALSE)
  }
  if (settings$data == "article") data$Ants[rows] <- article$Article
  if (settings$leave_out_failed) data <- data[-rows[article$Failed == "yes"], ]
  data
}

#' The numbers that describe the data: every level of bread, topping and butter by itself, and the four counts.
data_summary <- function(data, article) {
  levels_of <- function(name) {
    lapply(split(data$Ants, data[[name]]), function(ants) {
      list(n = length(ants), mean = mean(ants), median = stats::median(ants), sd = stats::sd(ants),
           min = min(ants), max = max(ants))
    })
  }
  list(sandwiches = nrow(data), by_bread = levels_of("Bread"), by_topping = levels_of("Topping"),
       by_butter = levels_of("Butter"), different = article)
}
