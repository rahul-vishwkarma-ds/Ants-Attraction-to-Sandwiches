# Restructure Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Turn the repository into the R package `sandwichants` with the structure of the Aspirin project: one model with bread, topping and
butter as the main result, the report's separate tests as a second block, the original project in `archive/`.

**Architecture:** SPSS file -> checked table with the file's own labels (`data.R`) -> linear model, tests and differences (`models.R`) -> records
(`experiments.R`). One function makes all runs; only the settings differ. Thin scripts, one plan, one folder per run.

**Tech Stack:** R 4.3.3, foreign, ggplot2, yaml, jsonlite, knitr, testthat, pkgload, withr, renv; pdflatex.

**Spec:** `docs/superpowers/specs/2026-12-30-restructure-design.md`. **Template:** `../Aspirin-s-Effect-on-Heart-Attacks` (branch `restructure`).

## Global Constraints

- Only branch `restructure`; `master` and the unrelated `main` on GitHub stay as they are; nothing is pushed.
- Package versions: Posit Package Manager snapshot 2026-12-29, fixed in `renv.lock` with `"snapshot.dev": true`. No `haven`, `dplyr`, `rstatix`.
- Conventions of the Aspirin project: header comment with usage in every file, lines up to 110 characters, plain English.
- Limit 0.05, two-sided; intervals 95 %, Bonferroni within each factor. `r01_one_model` decides.
- Never "bread does not matter", only "no difference is shown". No copy of the article's text or data, except the four counts.
- No matriculation number outside `archive/`. Every number in README and report comes from a committed record or from `false_alarm()`.

## Review Focus

- The SPSS file has the same names under other codes: the names must still be right; an unknown name or a code without a name stops (Task 2).
- A sandwich is missing or was entered three times: stop and name it (Task 2).
- `article_counts.csv` does not fit the course file (trial, sandwich or count): stop and name the trial (Task 2).
- Two measurements left out: tests and means may not depend on the order of the factors or on the unequal numbers (Task 3).
- `--out --dry-run`, or a run name with a slash: stop instead of writing into a strange folder (Task 5).

---

### Task 1: Archive, package, settings

**Files:** `git mv` to `archive/`: `R/`, `Rmd/`, `scripts/`, `manuscript/`, `output/` (its two missing files first from the last commit),
`references/references.bib`, `data/metadata/dataset_description.md`, `data/processed_data/cleaned_ants_data.csv`, `README.md` (as
`README_original.md`). `data/raw_data/Sandwich.sav` -> `data/raw/`; `references/assignment_prompt.pdf` -> `docs/assignment.pdf`;
`Guidelines_for_reports.pdf` from the Aspirin project. Create `archive/README.md`, `DESCRIPTION`, `NAMESPACE`, `.Rbuildignore`, `.gitignore`,
`.gitattributes`, `.Rprofile`, `renv.lock`, `R/config.R`, `configs/{paths,analysis}.yaml`, `tests/testthat.R`, `tests/testthat/test-config.R`.

**Produces:** `project_root()`; `read_settings(section, changes = list(), path = NULL)` (class `settings`, read-only); `write_settings(settings,
path)`; `parse_changes(c("KEY=VALUE")) -> list`.

- [ ] Every file in `analysis/`, `reports/`, `data/raw/` is in the history (`git hash-object`); then delete them (approved)
- [ ] `git mv`; `git rm --cached .Rhistory` (the file stays); commit alone, so that git shows pure renames
- [ ] Settings: `paths`: `data: data/raw/Sandwich.sav`, `article: data/raw/article_counts.csv`, `experiments: experiments`, `figures:
  report/figures`; `analysis`: `model: together` (or `separate`), `data: course` (or `article`), `leave_out_failed: false`, `alpha: 0.05`,
  `level: 0.95`
- [ ] Tests first: defaults; YAML round trip; unknown and missing keys stop and are named; `model=both`, `data=lock5`, `leave_out_failed=maybe`,
  `alpha=5` stop and name what is possible; `parse_changes("leave_out_failed=true")$leave_out_failed` is `TRUE`; `KEY=` stops; settings are
  read-only; the lock file has every package of `DESCRIPTION`
- [ ] `renv` library from the snapshot; `archive/README.md` with files and the eight errors; tests pass; commit

### Task 2: Data

**Files:** `R/data.R`, `data/raw/article_counts.csv`, `data/raw/README.md`, `tests/testthat/test-data.R`.

**Produces:** `load_data(path)` -> data.frame[Trial, Bread, Topping, Butter, Ants], 48 rows, factors in the order of the file's codes: `Bread` White,
Multigrain, Wholegrain, Rye; `Topping` Ham and pickles, Peanut butter, Yeast spread; `Butter` With, Without. `check_table(raw)`: the same from
the list of `foreign::read.spss(use.value.labels = FALSE)`, for tests. `load_article(path)` -> data.frame[Trial, Bread, Topping, Butter, Course,
Article, Failed]. `choose_data(data, article, settings)` -> data in the version of the settings. `data_summary(data, article)` ->
list(sandwiches, by_bread, by_topping, by_butter, different); `by_*`: n, mean, median, sd, min, max per level.

- The names come from the value labels of the file: `Weiß` White, `Mehrkorn` Multigrain, `Vollkorn` Wholegrain, `Roggen` Rye,
  `Schinken-Essiggurken`, `Erdnussbutter`, `Hefe-Brotaufstrich`, `ja`, `nein`. `Trial` is the row number.
- `article_counts.csv`: trials 3 (67 / 67.5), 26 (48 / 43), 42 (48 / 2, failed), 43 (41 / 97, failed).

- [ ] Tests, real file: 48 rows, 24 combinations twice; trial 1 is wholegrain, ham and pickles, without butter, 34 ants; bread means 44.5, 43,
  44.25, 42.25 for White, Multigrain, Wholegrain, Rye
- [ ] Tests, wrong data (changed `raw`): other codes for the same names give the same table; unknown name, code without name, missing column, missing
  or negative count, combination missing or three times: each stops and names it
- [ ] Tests, article: the four counts are changed, nothing else; without the failed ones 46 rows; a wrong count or sandwich stops with its trial
- [ ] Implement; tests pass; commit

### Task 3: Models

**Files:** `R/models.R`, `tests/testthat/{test-models,test-original-report}.R`.

**Produces:** `analyze(data, settings)` -> list(sandwiches, tests, means, differences, checks).
`tests`: data.frame[factor, df, df_residual, f, p, p_bonferroni, significant, spread], rows Bread, Topping, Butter; `significant` is `p < alpha`.
`means`: [factor, level, n, mean]. `differences`: [factor, first, second, estimate, low, high, p, p_bonferroni, p_holm, significant], 6 + 3 + 1 rows,
first minus second. `checks`: list(normality, equal_spread, trend, interaction), p-values. `false_alarm(tests, alpha)` -> list(independent, at_most).

- `together`: `lm(Ants ~ Bread + Topping + Butter)`; a test compares the model with and without the factor (`drop1`). `separate`: one model per
  factor, and for a pair only the pieces of these two levels, as in the report.
- A difference is a contrast of the coefficients; interval with `1 - (1 - level) / m`, m = number of pairs of the factor. Means of the model:
  averages over all 24 combinations with equal weight.
- `checks` always belong to the one model: Shapiro-Wilk on its residuals, Bartlett for each factor, `Trial` as an additional variable, and the
  interaction of all three factors.

- [ ] Tests by hand: a table without noise (bread +0/1/2/3, topping +10/5/0, butter +4) gives exactly these differences; `p.adjust` gives the same
  corrected p-values; `separate` equals `t.test(var.equal = TRUE)` and `aov`; one factor's intervals equal `t.test` at level `1 - 0.05 / 3`
- [ ] Tests, 46 pieces: tests, means and differences equal for every order of the factors in the formula; means differ from the plain averages
- [ ] Tests, `false_alarm(3, 0.05)`: 0.142625 and 0.15; `false_alarm(40, 0.05)$at_most` is 1
- [ ] Regression, report: Table 1 (F 0.055, 11.85; p 0.983, 7.35e-05), Table 2 (0.00853, 0.00005, 0.63687, 0.01232), Table 3 (n, median, mean, sd,
  with the right names of the breads)
- [ ] Regression, one model: p 0.96, 3.08e-05, 0.0028; differences and corrected p-values of the spec; interaction 0.0056. Article: 0.816, 5.9e-06,
  0.0012 without the failed ones; 0.432, 2.2e-06, 0.0045 with all
- [ ] Implement; tests pass; commit

### Task 4: Figures

**Files:** `R/plotting.R`, `tests/testthat/test-plotting.R`.

**Produces:** `difference_rows(metrics)` -> data.frame[factor, label, estimate, low, high, clear]; `plot_differences(rows)`; `count_means(data)`;
`plot_counts(data)`; `save_figure(figure, path, width, height)`.

- `plot_differences`: ten rows in three parts (topping, butter, bread), zero line; intervals without zero in blue, others gray.
- `plot_counts`: all counts by topping, with and without butter side by side, short lines for the averages; axis from 0.

- [ ] Tests: order and labels of the rows; `clear` for three rows of the main result; both figures are drawn without warnings
- [ ] Validate colors as in the `dataviz` skill; look at both images; commit

### Task 5: Plan, runs, scripts

**Files:** `R/experiments.R`, `scripts/{analyze,run_hypothesis,make_figures}.R`, `experiments/01_sandwiches/`, `report/figures/{differences,counts}.png`,
`tests/testthat/test-experiments.R`.

**Produces:** as in the Aspirin project: `read_plan`, `run_plan`, `run_analysis(folder, settings)`, `read_run`, `is_finished`, `check_run`,
`next_run_folder`, `read_arguments`, `read_json`, `write_json`. `run_info.json` names both data files with their checksums.

- Runs: `r01_one_model: {}`, `r02_report: {model: separate}`, `r03_article: {data: article, leave_out_failed: true}`, `r04_article_all: {data:
  article}`, all with every setting written out. The plan says that the results were known when it was written.

- [ ] Tests as in the Aspirin project; new: a changed `article_counts.csv` stops the plan; `--out --dry-run` stops; the name `a/b` stops
- [ ] Implement; commit the code; run the plan; commit the results, so that the records name a clean commit

### Task 6: Notebooks

**Files:** `notebooks/{01_data,02_results}.Rmd`, `.md`, `figures/`, `scripts/render_notebooks.R`.

- [ ] `01_data`: the experiment, variables, names from the file, quality, the four counts of the article, tables and figure, limits
- [ ] `02_results`: the four runs; why one model is more exact; differences; the multiple testing problem step by step, Bonferroni and Holm by
  hand; checks (residuals, trend, neighbouring trials, all interactions, Poisson with extra variation, test that only uses the random order)
- [ ] Render; look at every image; commit

### Task 7: Report and README

**Files:** `R/report.R`, `scripts/make_report.R`, `report/01_sandwiches/01_sandwiches_report.{md,tex,pdf}`, `README.md`,
`tests/testthat/test-report.R`.

- [ ] Two pages: question, data, result tables, figure, findings; page 2: many tests at once, the article's data, what changed, limits, sources
- [ ] README in the order of the Aspirin project, with the eight corrections; one short section on many tests at once
- [ ] Tests: committed `.md` and `.tex` equal the generated ones; every decimal number of the README's results is in the report; the README's
  tables equal the records; neither text says that bread has no effect
- [ ] Look at both PDF pages; commit

### Task 8: Final check

- [ ] Fresh clone, `renv::restore()` with an empty cache, all tests, `run_hypothesis.R --out`: metrics equal; figures, notebooks, report the same
- [ ] Fresh reviewer on the whole branch; fix what is right
- [ ] Remove `docs/superpowers/`; `git status` clean; `master` unchanged; nothing pushed
