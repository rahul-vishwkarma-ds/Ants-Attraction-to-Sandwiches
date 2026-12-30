# plotting.R
# ==========
# All figures. difference_rows() and count_means() give the numbers, the functions plot_... draw them.
#
#     plot_differences(difference_rows(metrics))     # every pair of toppings, butter and breads, with intervals
#     plot_counts(data)                              # all counts by topping and butter, with the averages

BLUE <- "#257de0"
ORANGE <- "#f47230"
INK <- "#191919"
GRAY <- "#666666"
GRID <- "#e4e4e4"

#' Fixed number of decimals, with a real minus sign. signif() removes the noise of the last digits: 10.75 is always
#' written 10.8.
number <- function(x, digits = 2) {
  gsub("-", "\u2212", formatC(round(signif(x, 12), digits), format = "f", digits = digits), fixed = TRUE)
}

#' One row per pair, in the order topping, butter, bread. clear: zero is not in the interval.
difference_rows <- function(metrics) {
  rows <- metrics$differences
  rows$factor <- factor(rows$factor, levels = c("Topping", "Butter", "Bread"))
  rows <- rows[order(rows$factor), ]
  second <- paste0(tolower(substr(rows$second, 1, 1)), substring(rows$second, 2))
  butter <- ifelse(rows$factor == "Butter", " butter", "")
  data.frame(factor = rows$factor, label = paste0(rows$first, butter, " \u2013 ", second, butter),
             estimate = rows$estimate, low = rows$low, high = rows$high, clear = rows$low > 0 | rows$high < 0)
}

count_means <- function(data) stats::aggregate(Ants ~ Topping + Butter, data, mean)

theme_report <- function() {
  ggplot2::theme_minimal(base_size = 11) +
    ggplot2::theme(
      text = ggplot2::element_text(color = INK), axis.text = ggplot2::element_text(color = GRAY),
      axis.title = ggplot2::element_text(color = GRAY, size = 10),
      panel.grid.minor = ggplot2::element_blank(), panel.grid.major = ggplot2::element_line(color = GRID, linewidth = 0.3),
      plot.background = ggplot2::element_rect(fill = "white", color = NA), legend.title = ggplot2::element_blank(),
      strip.text = ggplot2::element_text(color = INK, hjust = 0, size = 11), plot.margin = ggplot2::margin(6, 10, 6, 6)
    )
}

#' Differences with their intervals, one row each; blue if zero is not in the interval.
plot_differences <- function(rows) {
  rows$label <- factor(rows$label, levels = rev(rows$label))
  rows$text <- paste0(number(rows$estimate, 1), " (", number(rows$low, 1), " to ", number(rows$high, 1), ")")
  limits <- range(rows$low, rows$high, 0) + c(-1, 1)
  ggplot2::ggplot(rows, ggplot2::aes(x = .data$estimate, y = .data$label, color = .data$clear)) +
    ggplot2::geom_vline(xintercept = 0, color = GRAY, linewidth = 0.5, linetype = "dashed") +
    ggplot2::geom_segment(ggplot2::aes(x = .data$low, xend = .data$high, yend = .data$label), linewidth = 0.9) +
    ggplot2::geom_point(size = 3) +
    ggplot2::geom_text(ggplot2::aes(label = .data$text), x = limits[2] + 1.5, color = INK, hjust = 0, size = 3.4) +
    ggplot2::facet_grid(factor ~ ., scales = "free_y", space = "free_y", switch = "y") +
    ggplot2::scale_color_manual(values = c("TRUE" = BLUE, "FALSE" = GRAY), guide = "none") +
    ggplot2::scale_x_continuous(breaks = seq(-40, 60, 10)) +
    ggplot2::coord_cartesian(xlim = limits, clip = "off") +
    ggplot2::labs(x = "More ants on the first sandwich than on the second (0 = no difference)", y = NULL) +
    theme_report() +
    ggplot2::theme(panel.grid.major.y = ggplot2::element_blank(), plot.margin = ggplot2::margin(6, 125, 6, 6),
                   axis.text.y = ggplot2::element_text(color = INK, size = 10), strip.placement = "outside",
                   strip.text.y.left = ggplot2::element_text(angle = 0, face = "bold", vjust = 1, hjust = 0),
                   panel.spacing = grid::unit(9, "pt"))
}

#' Every count as a point: toppings side by side, with butter on the left, without on the right. Lines: averages.
plot_counts <- function(data) {
  place <- function(rows) as.integer(rows$Topping) + ifelse(rows$Butter == "With", -0.2, 0.2)
  data <- data[order(data$Topping, data$Butter, data$Ants), ]
  data$x <- place(data) + c(-0.05, 0.05)[1 + seq_len(nrow(data)) %% 2]      # neighbours do not cover each other
  means <- count_means(data)
  means$x <- place(means)
  labels <- c(With = "with butter", Without = "without butter")
  ggplot2::ggplot(data, ggplot2::aes(x = .data$x, y = .data$Ants, color = .data$Butter)) +
    ggplot2::geom_point(size = 2.4, alpha = 0.75) +
    ggplot2::geom_segment(ggplot2::aes(x = .data$x - 0.13, xend = .data$x + 0.13, yend = .data$Ants), data = means,
                          linewidth = 1.1) +
    ggplot2::geom_text(ggplot2::aes(x = .data$x + 0.15, label = number(.data$Ants, 1)), data = means, color = INK,
                       hjust = 0, size = 3.4) +
    ggplot2::scale_color_manual(values = c(With = BLUE, Without = ORANGE), labels = labels) +
    ggplot2::scale_x_continuous(breaks = seq_along(levels(data$Topping)), labels = levels(data$Topping)) +
    ggplot2::scale_y_continuous(limits = c(0, max(data$Ants) * 1.05), expand = c(0, 0)) +
    ggplot2::labs(x = NULL, y = "Ants per piece of sandwich") +
    theme_report() +
    ggplot2::theme(panel.grid.major.x = ggplot2::element_blank(), legend.position = "bottom",
                   axis.text.x = ggplot2::element_text(color = INK, size = 10.5))
}

save_figure <- function(figure, path, width, height) {
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  ggplot2::ggsave(path, figure, width = width, height = height, dpi = 160, bg = "white")
  invisible(path)
}
