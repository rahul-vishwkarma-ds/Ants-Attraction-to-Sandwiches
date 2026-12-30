# Which Sandwiches Attract More Ants?

Rahul Vishwkarma · 30 December 2026

Course project with Md Jubirul Alam, Rafay Maqsood and Syed Hassan Saqlain Tayyab, TU Dortmund

## Question

Do bread, topping and butter change how many ants a sandwich attracts? The student Dominic Kelly tested 24 sandwiches twice at two ant hills: a piece was put near the nest, and after five minutes the ants on it were counted under a glass. **Hypothesis:** topping and butter change the number of ants. One model with bread, topping and butter decides, with one test for each. All results were known before this version was planned, so it is a corrected analysis of the course project of 2024 and not a prediction.

## Setup

| Data |  |
| --- | --- |
| Pieces | 48 pieces of sandwich, one count each: 18 to 76 ants |
| Bread | white, multigrain, wholegrain, rye |
| Topping | ham and pickles, peanut butter, yeast spread |
| Butter | with, without |
| Design | 4 × 3 × 2 = 24 sandwiches, each twice, in random order |
| Quality | 4 counts differ from the published ones (page 2) |

| Analysis |  |
| --- | --- |
| Main result | one linear model with bread, topping and butter; F-test for each, limit 0.05 |
| Pairs | all pairs of levels, corrected with Bonferroni's method within each factor; Holm's method as a check |
| First report | a separate test for bread, for topping and for butter |
| Checks | the published counts; a test that only uses the random order; a model for counts (notebook) |
| Software | R 4.3.3 |

## Results

| Run | Pieces | Bread: p | Topping: p | Butter: p |
| --- | ---: | ---: | ---: | ---: |
| **One model** | 48 | 0.96 | 0.00003 | 0.003 |
| First report: separate tests | 48 | 0.98 | 0.00007 | 0.012 |
| Published counts, without two failed measurements | 46 | 0.82 | 0.000006 | 0.001 |
| Published counts, all 48 | 48 | 0.43 | 0.000002 | 0.004 |

p: test of "this factor makes no difference". Below 0.05, chance is not accepted as an explanation.

![Differences in ants per piece with 95 % intervals. Blue: zero is not in the interval.](../figures/differences.png)

Differences in ants per piece with 95 % intervals. Blue: zero is not in the interval.

## Findings

**Ham and pickles attract the most ants.** On average 55.5 ants came, but only 40.4 with peanut butter and 34.6 with yeast spread. Between these two, no difference is shown: 5.8 (−4.6 to 16.1).

**Butter brings more ants.** 48.9 ants came to pieces with butter and 38.1 to pieces without: 10.8 more (3.9 to 17.6).

**For bread, no difference is shown.** The averages lie between 42.2 and 44.5 ants. This does not prove that all breads are the same for ants: the intervals also allow differences of up to 16 ants.

**One model is more exact than separate tests.** If butter is tested by itself, the effect of the topping counts as noise. The model takes it out: the noise falls from 14.3 to 11.7 ants and the p-value of butter from 0.012 to 0.003. The averages stay the same.

**Weak point: the effects may not simply add up.** The smallest of four tests for this has p = 0.006, or 0.022 after Bonferroni. So the effect of butter may depend on the bread and the topping. With two pieces per sandwich, this cannot be described reliably. The results are averages over all combinations.

# Many Tests at Once, Replaced Counts and the First Report

Why p-values are corrected, what was corrected in the report, and what the data cannot say

## Many tests at once

A test with the limit 0.05 gives a false alarm in 5 % of the cases without a real difference. Three toppings give three pairs. With three tests, the chance of at least one false alarm is about 14 % if the tests are independent, and never above 15 %. **Bonferroni:** multiply every p-value by the number of tests; then the chance is at most 5 % again. **Holm:** multiply the smallest by 3, the next by 2, the largest by 1; the protection is the same, and the p-values are never larger. Both give the same decisions here. Bread, topping and butter are three tests, too: after Bonferroni, topping (p = 0.00009) and butter (p = 0.009) stay below the limit.

| Pair | Difference in ants | p, not corrected | Bonferroni | Holm |
| --- | ---: | ---: | ---: | ---: |
| Ham and pickles – peanut butter | 15.1 (4.8 to 25.5) | 0.0007 | 0.002 | 0.001 |
| Ham and pickles – yeast spread | 20.9 (10.5 to 31.2) | 0.00001 | 0.00003 | 0.00003 |
| Peanut butter – yeast spread | 5.8 (−4.6 to 16.1) | 0.17 | 0.52 | 0.17 |
| With butter – without butter | 10.8 (3.9 to 17.6) | 0.003 | 0.003 | 0.003 |
| White – rye | 2.2 (−11.0 to 15.5) | 0.64 | 1.00 | 1.00 |

Last row: the largest of the six differences between two breads. Butter has only one pair, so nothing to correct.

![All 48 counts by topping and butter. Lines: averages of eight pieces.](../figures/counts.png)

All 48 counts by topping and butter. Lines: averages of eight pieces.

## Two measurements were replaced

The experiment was published in 1994. 44 of the 48 published counts are the same as in the course file, 4 are not. Two of these are failed measurements: 97 ants, because a piece of the previous sandwich was still there, and 2 ants, because the piece was too far away from the nest. The course file has 41 and 48 instead. Who replaced them, and how, is not known. The course file stays the main data, because the assignment uses it. Without the two failed measurements, the published counts give the same answers: ham and pickles 17.0 and 22.9 more ants than the other toppings, butter 11.7 more.

## What changed since the first report

**Three of the four bread names were wrong.** The code used the order of the assignment, not the names in the SPSS file. "Wholegrain" in the report is white bread, "rye" is wholegrain, "white bread" is rye. No conclusion changes.

**Wrong numbers in the text.** Four p-values do not match Table 2 of the report, for example 0.029 instead of 0.009; the table is right. The limit is once given as 0.5 instead of 0.05, and the formula of the pooled variance has a minus instead of a plus.

**Missing parts.** The one model, the interaction, the second ant hill and the replaced counts were not mentioned. QQ plots were read as a proof of a normal distribution; they only show no strong contradiction.

**The results of the report are reproduced:** p = 0.98 (bread), 0.00007 (topping) and 0.012 (butter).

## Limits

One small experiment at two nests of one kind of ant, with two pieces per sandwich. The file does not say which piece lay at which hill. Neighbouring trials are somewhat related, which the model ignores; a test that only uses the random order gives the same answers (notebook).

## Sources

M. Mackisack (1994), Favourite Experiments, J. Statistics Education 2(1), jse.amstat.org/v2n1/mackisack.supp.html (experiment and data). S. Holm (1979), Scand. J. Statistics 6, 65–70. Task and course file: Case Studies I, TU Dortmund, summer 2024.
