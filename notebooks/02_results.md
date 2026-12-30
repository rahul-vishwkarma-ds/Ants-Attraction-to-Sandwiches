# 2. Results



All tables and figures of the four runs, read from the records in [`experiments/01_sandwiches`](../experiments/01_sandwiches/hypothesis.yaml),
and more checks. The data are described in [`01_data.md`](01_data.md). This page is made from [`02_results.Rmd`](02_results.Rmd) by
`Rscript scripts/render_notebooks.R`.


``` r
pkgload::load_all("..", quiet = TRUE)

folder <- file.path(read_settings("paths")$experiments, "01_sandwiches")
labels <- c(r01_one_model = "**One model (main result)**", r02_report = "Report of 2024: separate tests",
            r03_article = "One model, article without the two failed measurements", r04_article_all = "One model, article, all counts")
runs <- lapply(names(labels), function(label) read_run(file.path(folder, label))$metrics)
names(runs) <- names(labels)
main <- runs$r01_one_model
```

## The four runs

One test each for bread, topping and butter. The table has the p-values: how likely are differences of this size, or larger ones, if the
sandwich makes no difference? Below 0.05, chance is not accepted as an explanation.


``` r
overview <- do.call(rbind, lapply(names(runs), function(label) {
  tests <- runs[[label]]$tests
  data.frame(Run = labels[[label]], Pieces = runs[[label]]$sandwiches, t(stats::setNames(p_value(tests$p), tests$factor)))
}))
knitr::kable(overview, align = "lrrrr")
```



|Run                                                    | Pieces| Bread|  Topping| Butter|
|:------------------------------------------------------|------:|-----:|--------:|------:|
|**One model (main result)**                            |     48|  0.96|  0.00003|  0.003|
|Report of 2024: separate tests                         |     48|  0.98|  0.00007|  0.012|
|One model, article without the two failed measurements |     46|  0.82| 0.000006|  0.001|
|One model, article, all counts                         |     48|  0.43| 0.000002|  0.004|

All four say the same: topping and butter change the number of ants, and for bread no difference is shown.

## Which sandwiches attract more ants?


``` r
plot_differences(difference_rows(main))
```

![Differences between the levels, with 95 % intervals. Blue: the interval does not contain zero](figures/02_results_differences-1.png)


``` r
pairs <- difference_rows(main)
knitr::kable(data.frame(` ` = pairs$factor, Pair = pairs$label, `Difference in ants` = interval(pairs), p = p_value(pairs$p),
                        Bonferroni = p_value(pairs$p_bonferroni), Holm = p_value(pairs$p_holm), check.names = FALSE),
             align = "llrrrr")
```



|        |Pair                            |   Difference in ants|       p| Bonferroni|    Holm|
|:-------|:-------------------------------|--------------------:|-------:|----------:|-------:|
|Topping |Ham and pickles – peanut butter |   15.1 (4.8 to 25.5)|  0.0007|      0.002|   0.001|
|Topping |Ham and pickles – yeast spread  |  20.9 (10.5 to 31.2)| 0.00001|    0.00003| 0.00003|
|Topping |Peanut butter – yeast spread    |   5.8 (−4.6 to 16.1)|    0.17|       0.52|    0.17|
|Butter  |With butter – without butter    |   10.8 (3.9 to 17.6)|   0.003|      0.003|   0.003|
|Bread   |White – multigrain              |  1.5 (−11.8 to 14.8)|    0.76|       1.00|    1.00|
|Bread   |White – wholegrain              |  0.2 (−13.0 to 13.5)|    0.96|       1.00|    1.00|
|Bread   |White – rye                     |  2.2 (−11.0 to 15.5)|    0.64|       1.00|    1.00|
|Bread   |Multigrain – wholegrain         | −1.2 (−14.5 to 12.0)|    0.80|       1.00|    1.00|
|Bread   |Multigrain – rye                |  0.8 (−12.5 to 14.0)|    0.88|       1.00|    1.00|
|Bread   |Wholegrain – rye                |  2.0 (−11.3 to 15.3)|    0.68|       1.00|    1.00|

- **Topping:** ham and pickles attract the most ants. Between peanut butter and yeast spread, no difference is shown.
- **Butter:** more ants with butter.
- **Bread:** all four averages are close together (44.5, 43.0, 44.2, 42.2 ants). This does not prove
  that ants do not care about bread. The intervals also allow differences of up to 16 ants.

## Why one model instead of three separate tests?

A test compares the differences between the groups with the scatter within the groups. If only butter is looked at, the group "with butter"
contains ham, peanut butter and yeast spread, so the effect of the topping looks like scatter. The model with all three knows the topping and
takes its effect out. The scatter gets smaller, and the test gets more exact:


``` r
one <- main$tests
separate <- runs$r02_report$tests
knitr::kable(data.frame(Factor = one$factor, `Scatter, separate` = number(separate$spread, 1), `Scatter, one model` = number(one$spread, 1),
                        `p, separate` = p_value(separate$p), `p, one model` = p_value(one$p), check.names = FALSE), align = "lrrrr")
```



|Factor  | Scatter, separate| Scatter, one model| p, separate| p, one model|
|:-------|-----------------:|------------------:|-----------:|------------:|
|Bread   |              15.6|               11.7|        0.98|         0.96|
|Topping |              12.5|               11.7|     0.00007|      0.00003|
|Butter  |              14.3|               11.7|       0.012|        0.003|

Scatter: standard deviation of the part that the model does not explain, in ants. The averages are the same in both ways, because every
sandwich was tested equally often.

## Many tests at once

**The problem.** A test with the limit 0.05 gives a false alarm in 5 % of the cases in which there is no difference at all. With more tests,
it becomes more likely that at least one of them is a false alarm:


``` r
number_of_tests <- c(1, 3, 6, 10, 20)
alarms <- lapply(number_of_tests, false_alarm, alpha = 0.05)
percent <- function(x) paste(number(100 * x, 1), "%")
knitr::kable(data.frame(Tests = number_of_tests, `Independent tests` = percent(sapply(alarms, `[[`, "independent")),
                        `At most, for any tests` = percent(sapply(alarms, `[[`, "at_most")), check.names = FALSE), align = "rrr")
```



| Tests| Independent tests| At most, for any tests|
|-----:|-----------------:|----------------------:|
|     1|             5.0 %|                  5.0 %|
|     3|            14.3 %|                 15.0 %|
|     6|            26.5 %|                 30.0 %|
|    10|            40.1 %|                 50.0 %|
|    20|            64.2 %|                100.0 %|

Three toppings give three pairs, four breads give six. Whoever compares all pairs without a correction will sooner or later
report "differences" that do not exist.

**The solution of Bonferroni.** Multiply every p-value by the number of tests. Then the chance of at least one false alarm is at most 5 %.
For the three pairs of toppings:


``` r
toppings <- main$differences[main$differences$factor == "Topping", ]
p <- toppings$p
data.frame(pair = paste(toppings$first, "-", tolower(toppings$second)), p, bonferroni = pmin(1, p * 3))
```

```
                             pair            p   bonferroni
1 Ham and pickles - peanut butter 7.388604e-04 2.216581e-03
2  Ham and pickles - yeast spread 1.002408e-05 3.007223e-05
3    Peanut butter - yeast spread 1.729789e-01 5.189366e-01
```

**The solution of Holm.** Sort the p-values. Multiply the smallest by 3, the next by 2, the largest by 1. No result may be smaller than the one
before it. This gives the same protection, and the p-values are never larger than those of Bonferroni:


``` r
sorted <- sort(p)
cummax(pmin(1, sorted * c(3, 2, 1)))
```

```
[1] 3.007223e-05 1.477721e-03 1.729789e-01
```

``` r
all.equal(cummax(pmin(1, sorted * c(3, 2, 1))), sort(p.adjust(p, "holm")))
```

```
[1] TRUE
```

Both give the same decisions here. Bread, topping and butter are also three tests. Multiplied by three, topping
(p = 0.00009) and butter (p = 0.009) stay below 0.05.

## Do the published counts change the answer?

Four counts of the course file differ from the [article](01_data.md#quality). The two failed measurements were 97 ants (a piece of the previous
sandwich was still there) and 2 ants (too far away from the nest).


``` r
compare <- do.call(rbind, lapply(c("r01_one_model", "r03_article", "r04_article_all"), function(label) {
  rows <- difference_rows(runs[[label]])[1:4, ]
  data.frame(Run = labels[[label]], t(stats::setNames(interval(rows), rows$label)), check.names = FALSE)
}))
knitr::kable(compare, align = "lrrrr")
```



|Run                                                    | Ham and pickles – peanut butter| Ham and pickles – yeast spread| Peanut butter – yeast spread| With butter – without butter|
|:------------------------------------------------------|-------------------------------:|------------------------------:|----------------------------:|----------------------------:|
|**One model (main result)**                            |              15.1 (4.8 to 25.5)|            20.9 (10.5 to 31.2)|           5.8 (−4.6 to 16.1)|           10.8 (3.9 to 17.6)|
|One model, article without the two failed measurements |              17.0 (6.8 to 27.2)|            22.9 (12.6 to 33.3)|           5.9 (−4.2 to 16.1)|           11.7 (4.9 to 18.4)|
|One model, article, all counts                         |              19.0 (7.4 to 30.5)|            27.3 (15.7 to 38.9)|           8.3 (−3.3 to 19.9)|           11.4 (3.8 to 19.0)|

The answers stay the same. The failed measurements make the differences between the toppings look larger: the 97 ants were on a ham
sandwich, the 2 ants on one with yeast spread.

## Checks of the model

The model assumes that the noise is roughly normal, equally strong in every group, and independent from trial to trial, and that the
effects of bread, topping and butter simply add up.


``` r
data <- load_data()
model <- lm(Ants ~ Bread + Topping + Butter, data)
```

**Normal, equally strong noise.** There is no strong contradiction: Shapiro-Wilk test p = 0.23; Bartlett's tests
p = 0.77 (bread), 0.64 (topping) and
0.88 (butter). This is not a proof. With so few pieces, the tests only find large problems.

**Order of the trials.** No trend is shown over the experiment (p = 0.44). But neighbouring
trials are not quite independent. After a trial with more ants than expected, the next one tends to have fewer:


``` r
noise <- residuals(model)
neighbours <- function(noise) colSums(noise[-1, , drop = FALSE] * noise[-48, , drop = FALSE]) / colSums(noise^2)
observed <- neighbours(as.matrix(noise))
set.seed(1)
independent <- neighbours(qr.resid(model$qr, matrix(rnorm(48 * 5000), 48)))
c(correlation = observed, p = mean(abs(independent - mean(independent)) >= abs(observed - mean(independent))))
```

```
correlation           p 
 -0.3596168   0.0122000 
```

**A test that only needs the random order.** The student describes that the sandwiches were given to the trials at random. If the bread makes no
difference, the counts of all pieces with the same topping and butter could just as well belong to the other breads. So the counts are shuffled
5,000 times, but only among pieces with the same topping and butter. The p-value is the share of the shuffled tables in which the breads differ
at least as much as in the real one. For topping and butter, it works in the same way. This needs neither normal nor independent noise:


``` r
left_over <- function(formula, ants) colSums(qr.resid(qr(model.matrix(formula, data)), as.matrix(ants))^2)
f_value <- function(ants, without, df) {
  all_three <- left_over(~ Bread + Topping + Butter, ants)
  ((left_over(without, ants) - all_three) / df) / (all_three / 41)
}
set.seed(1)
p_shuffled <- function(name, df) {
  others <- setdiff(FACTORS, name)
  shuffled <- replicate(5000, ave(data$Ants, data[[others[1]]], data[[others[2]]], FUN = sample))
  without <- reformulate(others)
  (1 + sum(f_value(shuffled, without, df) >= f_value(data$Ants, without, df))) / 5001
}
round(c(Bread = p_shuffled("Bread", 3), Topping = p_shuffled("Topping", 2), Butter = p_shuffled("Butter", 1)), 4)
```

```
  Bread Topping  Butter 
 0.9580  0.0002  0.0056 
```

The same three answers as in the main result.

**Counts.** Ants are counted, and counts are often described with a Poisson model. With extra variation (quasi-Poisson), it also gives the same
answers:


``` r
counts <- glm(Ants ~ Bread + Topping + Butter, quasipoisson, data)
tests <- drop1(counts, test = "F")[-1, ]
round(setNames(tests$`Pr(>F)`, rownames(tests)), 5)
```

```
  Bread Topping  Butter 
0.96516 0.00007 0.00409 
```

## Do bread, topping and butter work together?

If the effects simply add up, butter brings the same number of additional ants on every sandwich. The model with all combinations tests this:


``` r
all_terms <- anova(lm(Ants ~ Bread * Topping * Butter, data))
knitr::kable(data.frame(Term = rownames(all_terms)[1:7], p = p_value(all_terms$`Pr(>F)`[1:7])), align = "lr")
```



|Term                 |        p|
|:--------------------|--------:|
|Bread                |     0.93|
|Topping              | 0.000009|
|Butter               |   0.0008|
|Bread:Topping        |     0.44|
|Bread:Butter         |     0.29|
|Topping:Butter       |     0.75|
|Bread:Topping:Butter |    0.006|

The smallest of these four tests is the one of all three together, with p = 0.006, or
0.022 after Bonferroni. So the effect of butter may depend on the bread and the topping together. One test
of all four terms at once is less clear, and it depends on the version of the data:


``` r
at_once <- vapply(c("r01_one_model", "r03_article", "r04_article_all"), function(label) {
  chosen <- choose_data(data, load_article(), read_run(file.path(folder, label))$settings)
  anova(lm(Ants ~ Bread + Topping + Butter, chosen), lm(Ants ~ Bread * Topping * Butter, chosen))$`Pr(>F)`[2]
}, 0)
knitr::kable(data.frame(Run = unlist(labels[names(at_once)]), p = p_value(at_once)), align = "lr", row.names = FALSE)
```



|Run                                                    |     p|
|:------------------------------------------------------|-----:|
|**One model (main result)**                            | 0.049|
|One model, article without the two failed measurements | 0.092|
|One model, article, all counts                         |  0.22|

This is the difference between with and without butter for every combination, in ants:


``` r
means <- tapply(data$Ants, data[c("Bread", "Topping", "Butter")], mean)
more <- means[, , "With"] - means[, , "Without"]
more[] <- number(more, 1)
knitr::kable(more, align = "rrr")
```



|           | Ham and pickles| Peanut butter| Yeast spread|
|:----------|---------------:|-------------:|------------:|
|White      |            12.0|          31.5|         10.5|
|Multigrain |            22.0|          33.0|        −13.0|
|Wholegrain |             0.0|         −14.0|         24.5|
|Rye        |            17.0|          −3.5|          9.0|

This is a weak point of the main result: the effects may not simply add up. But every number in this table comes from only four pieces,
and there is no clear pattern, so the data are not enough to describe what happens instead. The main result has to be read as an **average over
all combinations**: with butter, more ants came on average, but not on every sandwich.

## The result of the report

The run `r02_report` gives the numbers of the report of 2024 from the raw file: p = 0.98 for bread,
0.00007 for topping and 0.012 for butter; after Bonferroni
0.009, 0.00006, 0.64 for the three pairs of toppings.
