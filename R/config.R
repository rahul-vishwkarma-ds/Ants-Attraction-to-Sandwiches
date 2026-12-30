# config.R
# ========
# Settings live in configs/*.yaml. Each file is read into one read-only object:
#
#     settings <- read_settings("analysis")                      # configs/analysis.yaml
#     settings$model                                             # "together"
#     read_settings("analysis", list(model = "separate"))        # with a change
#     read_settings("analysis", parse_changes("alpha=0.01"))     # with a change from the command line

SETTING_KEYS <- list(
  paths = c("data", "article", "experiments", "figures"),
  analysis = c("model", "data", "leave_out_failed", "alpha", "level")
)
CHOICES <- list(model = c("together", "separate"), data = c("course", "article"))

#' The project folder: the next folder upwards with the DESCRIPTION of this package.
project_root <- function() {
  folder <- normalizePath(getwd())
  repeat {
    description <- file.path(folder, "DESCRIPTION")
    if (file.exists(description) && read.dcf(description, "Package")[1] == "sandwichants") return(folder)
    if (dirname(folder) == folder) {
      stop("start R inside the project folder: no DESCRIPTION of sandwichants found above ", getwd(), call. = FALSE)
    }
    folder <- dirname(folder)
  }
}

#' Read configs/<section>.yaml, or another file with the same keys. `changes` replace its values.
#' Unknown keys (typos), missing keys and impossible values are errors.
read_settings <- function(section, changes = list(), path = NULL) {
  if (is.null(path)) path <- file.path(project_root(), "configs", paste0(section, ".yaml"))
  values <- yaml::read_yaml(path)
  values[names(changes)] <- changes
  keys <- SETTING_KEYS[[section]]
  unknown <- setdiff(names(values), keys)
  missing <- setdiff(keys, names(values))
  if (length(unknown) > 0) stop(path, ": unknown settings: ", toString(unknown), call. = FALSE)
  if (length(missing) > 0) stop(path, ": missing settings: ", toString(missing), call. = FALSE)
  values <- switch(section, paths = absolute_paths(values[keys]), analysis = check_analysis(values[keys]))
  structure(values, class = "settings")
}

absolute_paths <- function(paths) {
  relative <- !startsWith(unlist(paths), "/")
  paths[relative] <- file.path(project_root(), paths[relative])
  paths
}

check_analysis <- function(values) {
  for (key in names(CHOICES)) {
    if (!isTRUE(values[[key]] %in% CHOICES[[key]])) {
      stop(key, " must be one of ", toString(CHOICES[[key]]), call. = FALSE)
    }
  }
  if (!isTRUE(values$leave_out_failed) && !isFALSE(values$leave_out_failed)) {
    stop("leave_out_failed must be true or false", call. = FALSE)
  }
  for (key in c("alpha", "level")) {
    value <- values[[key]]
    if (!is.numeric(value) || length(value) != 1 || value <= 0 || value >= 1) {
      stop(key, " must be a number between 0 and 1", call. = FALSE)
    }
  }
  values
}

#' Write the settings that were used, changes included; read_settings(path = ) gives them back.
write_settings <- function(settings, path) {
  yaml::write_yaml(unclass(settings), path, handlers = list(logical = yaml::verbatim_logical))
}

#' c("alpha=0.01", "model=separate") -> list(alpha = 0.01, model = "separate").
parse_changes <- function(items) {
  changes <- list()
  for (item in items) {
    key <- sub("=.*", "", item)
    if (!grepl("=", item, fixed = TRUE) || key == "") stop("expected KEY=VALUE, got ", item, call. = FALSE)
    value <- yaml::yaml.load(sub("^[^=]*=", "", item))
    if (is.null(value)) stop(key, " has no value", call. = FALSE)
    changes[[key]] <- value
  }
  changes
}

read_only <- function(x, name, value) stop("settings are read-only: use changes = list(...)", call. = FALSE)
`$<-.settings` <- read_only
`[[<-.settings` <- read_only
