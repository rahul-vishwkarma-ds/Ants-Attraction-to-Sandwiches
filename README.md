# Which Sandwiches Attract More Ants?

Course project "Case Studies I", TU Dortmund University, summer term 2024.
Rahul Vishwkarma, Md Jubirul Alam, Rafay Maqsood and Syed Hassan Saqlain Tayyab.

A student put 48 small pieces of sandwich next to ants' nests and counted how many ants came to each piece within five minutes. The
sandwiches differ in bread, topping and butter. This project asks which of the three matters. One model with all three gives the answer:
ham and pickles attract the most ants, and butter attracts more ants than no butter. For bread, no difference is shown.

![Differences between toppings, butter and breads with 95 % intervals](report/figures/differences.png)

## Results

| Comparison | Difference in ants | p |
|---|---|---|
| Ham and pickles – peanut butter | **15.1 (4.8 to 25.5)** | 0.002 |
| Ham and pickles – yeast spread | **20.9 (10.5 to 31.2)** | 0.00003 |
| Peanut butter – yeast spread | 5.8 (−4.6 to 16.1) | 0.52 |
| With butter – without butter | **10.8 (3.9 to 17.6)** | 0.003 |
| White – rye | 2.2 (−11.0 to 15.5) | 1.00 |

Difference: how many more ants came to the first sandwich than to the second, on average, with a 95 % interval. White and rye: the largest
difference between two breads, and still not shown. The p-values and intervals are corrected for comparing several pairs (Bonferroni).

- **Ham and pickles attract the most ants:** 55.5 on average, against 40.4 with peanut butter and 34.6 with yeast spread.
- **Butter brings more ants:** 48.9 with butter, 38.1 without.
- **For bread, no difference is shown.** The averages lie between 42.2 and 44.5 ants. This is no proof that all breads are the same for ants:
  the data also allow differences of up to 16 ants.
- **Weak point: the effects may not simply add up.** The smallest of four tests for this has p = 0.006, or 0.022 after Bonferroni. So butter
  may work differently from sandwich to sandwich ([details](notebooks/02_results.md#do-bread-topping-and-butter-work-together)). With two
  pieces per sandwich, this cannot be described reliably. All results are averages over all combinations.

![All 48 counts by topping and butter](report/figures/counts.png)

**The answer does not depend on the method or on the version of the data.** These are the p-values of the three tests:

| Analysis | Bread | Topping | Butter |
|---|---|---|---|
| **One model** | 0.96 | 0.00003 | 0.003 |
| *First report: separate tests* | 0.98 | 0.00007 | 0.012 |
| Published counts, without two failed measurements | 0.82 | 0.000006 | 0.001 |
| Published counts, all 48 | 0.43 | 0.000002 | 0.004 |

**Two measurements in the course file are not the original ones.** The experiment was published in 1994. In that article, two of the 48
measurements failed: 97 ants, because a piece of the previous sandwich was still there, and 2 ants, because the piece was too far away from
the nest. The course file has 41 and 48 instead, and it is not known who replaced them. Two more counts differ a little. The course file
stays the main data, because the assignment uses it; the published counts are a check ([all four counts](data/raw/README.md)).

### Why the p-values are corrected

A test with the limit 5 % gives a false alarm in 5 % of the cases without a real difference. Three toppings give three pairs, so three tests.
Then the chance of at least one false alarm is about 14 % if the tests are independent, and never above 15 %. The method of
**Bonferroni** multiplies every p-value by the number of tests, and the chance is at most 5 % again. The method of **Holm** gives the same
protection with p-values that are never larger. Here both lead to the same decisions
([step by step](notebooks/02_results.md#many-tests-at-once)).

**What the data cannot show.** This is one small experiment at two nests of one kind of ant. The file does not say which piece lay at which
nest.

On two pages: [report on this analysis](report/01_sandwiches/01_sandwiches_report.pdf)
([Markdown](report/01_sandwiches/01_sandwiches_report.md)).
All tables and figures: [`notebooks/01_data.md`](notebooks/01_data.md) and [`notebooks/02_results.md`](notebooks/02_results.md).

### Changes since the first report

The [first report](archive/output/Report_Project_2_Comparison_of_K_distributions_corrected.pdf) and the original code are in
[`archive/`](archive/README.md). Its tables are reproduced here by tests, and its conclusions stay the same. Eight things were wrong or missing:

1. **Three of the four breads had a wrong name.** The code used the order of the assignment instead of the names in the SPSS file. The report's
   "wholegrain" is white bread, "rye" is wholegrain, and "white bread" is rye. Now the names are read from the file.
2. **Four p-values in the text did not match the table of the report.** The table is right.
3. **The formula of the pooled variance had a minus** instead of a plus. The results are not affected.
4. **Bread, topping and butter were tested separately.** Then the effects of the other two count as noise. The one model takes them out: for
   butter, the p-value falls from 0.012 to 0.003.
5. **Whether the three work together was not looked at**, see the weak point above.
6. **The summary gave 0.5 as the limit** instead of 0.05, and one sentence referred to the wrong table.
7. **QQ plots were read as a proof** of a normal distribution. They only show no strong contradiction. A test that only uses the random order of
   the trials gives the same answers ([checks](notebooks/02_results.md#checks-of-the-model)).
8. **The experiment and the data were described incompletely.** Two ant hills were used, and the rows of the file are in the order of the
   trials. The report says that the file is the data set `SandwichAnts2` of the R package `Lock5Data`, but six counts differ.

## Method

| Step | Choice | Where |
|---|---|---|
| Data | 48 pieces; names from the SPSS file; every sandwich must be there twice | `R/data.R` |
| Main result | linear model with bread, topping and butter; one F-test for each, limit 0.05 | `R/models.R` |
| Pairs | differences in the model; intervals and p-values corrected with Bonferroni within each factor, Holm as a check | `R/models.R` |
| First report | one-way ANOVA for each factor, t-tests for the pairs | `configs/analysis.yaml` |
| Published counts | the same model with the counts of the article, with and without the two failed measurements | `experiments/01_sandwiches/` |
| Checks | normal and equally strong noise, order of the trials, shuffled counts, a model for counts, all interactions | `notebooks/02_results.Rmd` |

All results were known when the plan of the runs was written. This is a corrected analysis, not a prediction.

## Setup

R 4.3 or newer, with the exact package versions of the results. Start R in the project folder; the first start installs `renv`:

```bash
Rscript -e 'renv::restore()'
```

## Use the functions

```r
pkgload::load_all()

result <- analyze_files(read_settings("analysis"))
result$tests         # bread, topping, butter
result$differences   # all pairs, with intervals and corrected p-values
```

## Reproduce

```bash
# all four runs again, into a new folder (seconds)
Rscript scripts/run_hypothesis.R experiments/01_sandwiches --out repeat

# one analysis with other settings
Rscript scripts/analyze.R --name course_without_failed --set leave_out_failed=true

# figures, notebooks and report from the records of the runs (the PDF needs pdflatex)
Rscript scripts/make_figures.R
Rscript scripts/render_notebooks.R
Rscript scripts/make_report.R
```

`run_hypothesis.R` skips finished runs and stops if existing results were made with other settings or data than the plan. Every run
folder holds its settings, metrics, figure, git commit and package versions.

## Repository

```
R/                the package sandwichants
  config.R          YAML files <-> read-only settings
  data.R            SPSS file -> checked table; the counts of the article
  models.R          one model or separate tests; differences, corrections for several tests, checks
  experiments.R     plan, runs, records
  plotting.R        all figures
  format.R          numbers as text
  report.R          text and tables of the report
configs/          paths and default settings of the analysis
scripts/          run_hypothesis.R (all runs), analyze.R (one run), make_figures.R, render_notebooks.R, make_report.R
experiments/      one folder per plan (hypothesis.yaml), one run folder per analysis
notebooks/        01 data, 02 results: source (.Rmd) and page (.md)
tests/            unit tests; regression tests against the first report
data/raw/         the data and their description
docs/             the assignment; the guidelines of the department for reports
report/           one short report per experiment; figures/: the figures of this page and the report
archive/          the original analysis and report
```

A variant is a change on the command line or in a plan, not a new file: `--set KEY=VALUE`.

## Tests

```bash
Rscript -e 'testthat::test_local()'
```

The tests take less than a minute. They compare the package with the tables of the first report, with a table made by hand, and with the
functions of R for the same tests. They also check that the names of the breads follow the SPSS file, that the report is made from the
records, and that the numbers of the results above are in it.

## Credits

Experiment: Dominic Kelly, published by M. Mackisack (1994), *Favourite Experiments*, Journal of Statistics Education 2(1),
[supplement](http://jse.amstat.org/v2n1/mackisack.supp.html).

Course: Prof. Dr. Paul Bürkner, Dr. Daniel Habermann and Lars Kühmichel, TU Dortmund University. They provided the task and the data.
