# analyze.R
# =========
# One analysis with other settings than the plan. A variant is a change on the command line, not a new file:
#
#     Rscript scripts/analyze.R --name course_without_failed --set leave_out_failed=true
#
# writes experiments/variants/r01_course_without_failed/ (the next free number). Settings: configs/analysis.yaml.

pkgload::load_all(quiet = TRUE)

args <- read_arguments(commandArgs(trailingOnly = TRUE), values = c("name", "set"))
if (length(args$positional) > 0 || length(args$name) != 1) {
  stop("usage: Rscript scripts/analyze.R --name NAME [--set KEY=VALUE ...]")
}
folder <- next_run_folder(file.path(read_settings("paths")$experiments, "variants"), args$name)
metrics <- run_analysis(folder, read_settings("analysis", parse_changes(args$set)))
cat(folder, "\n", describe(metrics), "\n", sep = "")
