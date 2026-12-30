# make_figures.R
# ==============
# The figures of the README and the report, from the main run and the data. Start it in the project folder:
#
#     Rscript scripts/make_figures.R      # -> report/figures/{differences,counts}.png

pkgload::load_all(quiet = TRUE)

paths <- read_settings("paths")
main <- read_run(file.path(paths$experiments, "01_sandwiches", "r01_one_model"))$metrics

figure <- function(name) file.path(paths$figures, paste0(name, ".png"))
save_figure(plot_differences(difference_rows(main)), figure("differences"), width = 8.5, height = 3.6)
save_figure(plot_counts(load_data(paths$data)), figure("counts"), width = 8.5, height = 3.4)
cat("written to ", paths$figures, "\n", sep = "")
