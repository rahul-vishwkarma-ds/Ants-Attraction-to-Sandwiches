# Archive

The original project of the course Case Studies I (May 2024) and its first clean-up (September 2026). Nothing here is needed to
use the project; the regression tests compare the package with the numbers of the report.

| File | What it is |
|---|---|
| `output/Report_Project_2_Comparison_of_K_distributions_corrected.pdf` | The first report; the file is a corrected version of October 2024 |
| `output/Project_2_Report_Comparison_of_K_distributions_corrected.zip` | The same report, packed |
| `manuscript/` | Its LaTeX source |
| `Rmd/exploratory_analysis.Rmd` | The notebook of the report |
| `R/`, `scripts/`, `output/figures/` | The analysis as a script, with its figures (September 2026) |
| `cleaned_ants_data.csv` | The data with English names. **Three of the four bread names are wrong**, see below |
| `dataset_description.md`, `README_original.md`, `references.bib` | The first descriptions of the data and the repository; the literature |

The scripts look for the data in `data/raw_data/`; the file is now in `data/raw/`.

## What is wrong or missing in the report

1. **Three of the four bread names are wrong.** The code gives the breads 1 to 4 the names of the assignment in the order in which it
   lists them: wholegrain, multigrain, rye, white. In the SPSS file, they are white, multigrain, wholegrain and rye. So "wholegrain" in
   the report is white bread, "rye" is wholegrain, and "white bread" is rye. No conclusion changes, because no difference between the
   breads is found.
2. **Four p-values in the text do not match Table 2**: 0.02933, 0.00052, 0.85308 and 0.015 in the text; 0.00853, 0.00005, 0.63687 and
   0.01232 in the table. The table is right.
3. **The formula of the pooled variance has a minus** where a plus belongs. The results were calculated by R and are right.
4. **Every factor is tested by itself.** The effects of the other two then count as noise, which makes the tests less exact.
5. **Whether bread, topping and butter work together (interaction) is not looked at.**
6. **The summary gives α = 0.5** instead of 0.05, and "60 % more ants" refers to Table 1 instead of Table 3.
7. **The QQ plots are read as proof** of a normal distribution. They only show no strong contradiction.
8. **The experiment and the data are described incompletely.** There were two ant hills, and the rows of the file are in the random order
   of the trials. The report says that the file is the data set `SandwichAnts2` of the R package `Lock5Data`. The sandwiches are the same,
   but six of the 48 counts differ.
