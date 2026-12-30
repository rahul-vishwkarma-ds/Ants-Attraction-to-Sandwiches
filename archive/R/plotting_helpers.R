library(ggplot2)

plot_boxplot <- function(data_set, x_var, title, fill_color, border_color, out_path = NULL) {
  p <- ggplot(data_set, aes_string(x = x_var, y = "Ants")) +
    geom_boxplot(fill = fill_color, color = border_color) +
    stat_summary(fun = mean, geom = "point", shape = 4, size = 3, color = "black") +
    labs(x = "", y = "Number of Ants", title = title) +
    theme_minimal()
  
  if(!is.null(out_path)) ggsave(out_path, plot = p, width = 6, height = 4)
  return(p)
}

plot_qq <- function(data_set, group_var, title, out_path = NULL) {
  p <- ggplot(data_set, aes_string(sample = "Ants", color = group_var)) +
    stat_qq() +
    stat_qq_line() +
    labs(title = title, x = "Theoretical Quantiles", y = "Sample Quantiles") +
    facet_wrap(as.formula(paste("~", group_var))) +
    theme_minimal() +
    theme(plot.title = element_text(size = 12), legend.position = "none")
    
  if(!is.null(out_path)) ggsave(out_path, plot = p, width = 6, height = 4)
  return(p)
}
