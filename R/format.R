# format.R
# ========
# Numbers as text, the same in figures, notebooks, README and report.
#
#     number(10.75, 1)                                  # "10.8"
#     interval(metrics$differences[7, ])                # "15.1 (4.8 to 25.5)"
#     p_value(c(0.9606, 0.0000308))                     # "0.96" "0.00003"

#' Fixed number of decimals, with a real minus sign. signif() removes the noise of the last digits.
number <- function(x, digits = 2) {
  x <- round(signif(x, 12), digits)
  gsub("-", "\u2212", formatC(ifelse(x == 0, 0, x), format = "f", digits = digits), fixed = TRUE)
}

interval <- function(rows, digits = 1) {
  paste0(number(rows$estimate, digits), " (", number(rows$low, digits), " to ", number(rows$high, digits), ")")
}

#' Two decimals above 0.1, three above 0.001, below only the first digit that is not zero.
p_value <- function(p) {
  vapply(p, function(p) {
    if (p < 0.001) return(format(signif(p, 1), scientific = FALSE))
    number(p, if (p < 0.1) 3 else 2)
  }, "")
}
