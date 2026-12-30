# Restructure of Ants' Attraction to Sandwiches: design

Date: 2026-12-30. Branch: `restructure`, from `master`. Status: approved by the owner on 2026-12-30.

Items marked **(my call)** were decided by Claude while writing, not by the owner.

## Intent

The repository holds a finished course project (Case Studies I, TU Dortmund, May 2024): do some sandwiches attract more ants than
others? 48 pieces of sandwich, four breads, three toppings, with and without butter. The report tests each of the three by itself.
The owner wants the same structure as `Aspirin-s-Effect-on-Heart-Attacks` (restructured the same week), following the report and
the assignment.

Readers: people who browse the owner's GitHub profile. They should see within a minute what was done and what came out.

## Goals

1. Same structure and conventions as the Aspirin project; the parts that are the same (settings, runs, records) are taken from there.
2. Main result: one model with bread, topping and butter together. The report's separate tests are a second block.
3. The report's numbers are reproduced from the raw file by tests; what was wrong is corrected.
4. The multiple testing problem, a main point of the assignment, is explained and solved: Bonferroni as in the report, Holm next to it.

## Non-goals and anti-goals

- No new long course report, no portfolio page. Nothing is pushed or merged without the owner's word. The branch `main` on GitHub, an
  unrelated older upload, stays untouched.
- Not: "bread does not matter". The data only show no difference; differences of about 10 ants would be missed.
- Not more machinery than 48 numbers need.

## Decided by the owner (2026-12-30)

- The main result is one model with bread, topping and butter; the report's separate tests are the second block.
- Audience is GitHub only. Sources are the report, the assignment and the guidelines for reports.

## New: the original data, and four counts that differ

The report says that the data come from the R package Lock5Data. Its help page names the source: M. Mackisack (1994), *Favourite
Experiments*, Journal of Statistics Education 2(1), with all 48 counts and a description by the student, Dominic Kelly. Compared with
the course file:

| Sandwich | Course file | Article | What the student writes |
|---|---|---|---|
| wholemeal, ham and pickles, butter | 41 | 97 | failed: a piece of the previous sandwich was left there |
| white, yeast spread, butter | 48 | 2 | failed: the piece was too far away from the nest |
| rye, peanut butter, no butter | 48 | 43 | nothing |
| rye, ham and pickles, butter | 67 | 67.5 | the glass cut one ant in half |

The other 44 are equal, and the rows of the course file are in the order of the trials: all 48 sandwiches agree with the order in the article
(found after the approval). So somebody replaced the two failed measurements before the course. Who and how is not known.

**Proposal:** the course file stays the main data, because the report and the assignment use it. The data of the article are a check, with the
two failed measurements left out. The answer is the same with every version (next section). Only these four counts go into the repository, with
the source, because the article does not allow a copy of its text **(my call)**.

## What is wrong or missing in the report

1. **Three of the four bread names are wrong.** The code calls the breads 1 to 4 wholegrain, multigrain, rye and white. The SPSS file says
   white, multigrain, wholegrain, rye, and the article confirms it. The report's "wholegrain" (mean 44.5) is white bread, "rye" (44.2)
   is wholegrain, "white" (42.2) is rye. No conclusion changes, because no difference between breads is found.
2. **Four p-values in the text do not match Table 2**: 0.02933, 0.00052, 0.85308 and 0.015 in the text; 0.00854, 0.0000553, 0.637 and
   0.0123 in the table. The table is right.
3. **The formula of the pooled variance has a minus** where a plus belongs.
4. **Every factor is tested by itself.** The effects of the other two then count as noise. The averages stay the same, because every
   combination appears equally often, but the tests are less exact.
5. **Whether the factors work together (interaction) is not looked at.** See below.
6. **The summary gives α = 0.5** instead of 0.05, and "60 % more ants" refers to Table 1 instead of Table 3.
7. **The QQ plots are read as proof** of a normal distribution. They only show no strong contradiction.
8. **The experiment is described incompletely**: there were two ant hills, and the file does not say which piece lay at which one. The rows
   are in the random order of the trials, which nobody mentions. With it, the assumption of independent trials can be checked: there is no
   trend (p = 0.44), but neighbouring trials are slightly related (correlation −0.36). A test that only uses the random order gives the
   same three answers (0.95, below 0.001, 0.005). Both go into the notebook (corrected after the approval).

## Feasibility: checked

Run in throwaway scripts on 2026-12-30, so the results are known before the plan is written; the plan will say so.

| Run | Bread | Topping | Butter |
|---|---|---|---|
| **one model, course file (main)** | p = 0.96 | **p = 0.00003** | **p = 0.003** |
| report: separate tests | p = 0.98 | p = 0.00007 | p = 0.012 |
| one model, article without the two failed measurements | p = 0.82 | p = 0.000006 | p = 0.001 |
| one model, article, all 48 | p = 0.43 | p = 0.000002 | p = 0.004 |

Main run, differences in ants per sandwich with 95 % intervals (toppings: Bonferroni for three comparisons):

- ham and pickles against peanut butter: 15.1 more (4.8 to 25.5); against yeast spread: 20.9 more (10.5 to 31.2)
- peanut butter against yeast spread: 5.8 (−4.6 to 16.1), not shown
- with against without butter: 10.8 more (3.9 to 17.6)

Adjusted p-values of the three pairs: Bonferroni 0.002, 0.00003, 0.52; Holm 0.001, 0.00003, 0.17.

**Open point that the README will name.** With all interactions in the model, the one of all three factors is significant (p = 0.006).
So the effect of butter or topping may depend on the combination. With two pieces per combination this cannot be described reliably. The main
result is therefore an average over all combinations.

**Counts.** A model for counts (Poisson with extra variation) gives the same three answers. It goes into the notebook, not into the main table
**(my call)**.

## Approaches

| | What | Trade-off |
|---|---|---|
| **A (chosen with the Aspirin project)** | same structure, an R package that works by itself | matches; some helper code is repeated |
| B | shared helper package for the three course projects | no repetition, but no project runs alone |
| C | functions, one script, results, tests | quickest to read, does not match |

## Structure

```
README.md  DESCRIPTION  NAMESPACE  renv.lock  .Rbuildignore  .gitignore  *.Rproj
R/                    the package sandwichants
  config.R              YAML files <-> checked settings (from the Aspirin project)
  data.R                SPSS file -> checked table with the right labels; the four counts of the article
  models.R              one model or separate tests; means, differences, corrections for several tests
  experiments.R         plan, runs, records (from the Aspirin project)
  plotting.R            all figures
  report.R              text and tables of the report
configs/              paths.yaml, analysis.yaml
scripts/              analyze.R, run_hypothesis.R, make_figures.R, render_notebooks.R, make_report.R
experiments/01_sandwiches/
  hypothesis.yaml  r01_one_model/  r02_report/  r03_article/  r04_article_all/
data/raw/             Sandwich.sav, article_counts.csv, README
notebooks/            01_data, 02_results (.Rmd and .md)
tests/testthat/       unit and regression tests
report/               01_sandwiches/ (two pages: md, tex, pdf), figures/
docs/                 assignment.pdf, Guidelines_for_reports.pdf
archive/              the original project, with a README
```

## Behaviour

**Data.** The names of bread, topping and butter come from the SPSS file itself, not from a list in the code, so error 1 cannot come back.
`data.R` stops if a combination is missing or does not appear twice.

**Settings.** `model: together | separate`, `data: course | article`, `leave_out_failed: true | false`, `alpha`, `level`.

**Statement of the plan.** "Topping and butter change how many ants a sandwich attracts." Bread is tested in the same way. The three tests of
`r01_one_model` decide, limit 0.05 as in the report; the pairs of toppings are corrected with Bonferroni.

**Records.** Tests, means, differences with intervals, p-values without correction, after Bonferroni and after Holm, checks of the assumptions,
p-value of the interaction of all three factors, git commit, package versions.

**Figures (my call).** Main figure: the differences with their intervals (toppings, butter, breads). Second figure: all 48 counts by topping and
butter, with the averages.

## README and report

Same order as the Aspirin project. One short section explains the multiple testing problem with a simple example: with three tests at 5 %, the
chance of at least one false alarm is about 14 % if the tests are independent, and never above 15 %.

Limits: one experiment by one student near his house; two pieces per combination; ants were counted once; the course file has two replaced
counts.

Credits: as in the Aspirin project (the title page names the same group and lecturers), plus Dominic Kelly for the experiment and M. Mackisack
for the publication.

## Archive, and what needs the owner's approval

Moved with `git mv` to `archive/`: `R/`, `Rmd/`, `scripts/`, `manuscript/`, `output/`, `references/references.bib`, `data/metadata/`, the cleaned
data file, the old README. The two files that are missing in `output/` (report and its LaTeX zip) are taken from the last commit.

Deleted, only after approval:

- `analysis/`, `reports/` and `data/raw/Sandwich.sav`, which git does not track. Every file in them is also in the git history. The report, the
  assignment and the data are second copies.
- `.Rhistory` is taken out of git and stays on the disk.

## Tests

- Regression, against the report: Tables 1 to 3, with the right names of the breads.
- Unit: a small table calculated by hand; Bonferroni and Holm equal `p.adjust`; labels come from the file; wrong data and wrong settings stop;
  finished runs are skipped.

## Done when

- A fresh clone passes all tests after `renv::restore()`, and `run_hypothesis.R --out` gives the committed metrics.
- Notebooks and report are made by their scripts; every number in README and report is in a record.
- `git status` is clean, `master` and `main` are unchanged, nothing is pushed.

## Left to the builder

Names inside the modules, plot styling, order of the commits. This file and the plan are working notes; the last commit removes them.
