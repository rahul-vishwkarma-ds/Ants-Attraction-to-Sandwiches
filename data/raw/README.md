# Data

## `Sandwich.sav`

The SPSS file of the course, unchanged. 48 pieces of sandwich, one row each, in the order of the trials.

| Column | Meaning | Values |
|---|---|---|
| `Ameisen` | Number of ants on and around the piece after five minutes | 18 to 76 |
| `Brot` | Bread | 1 `Weiß` (white), 2 `Mehrkorn` (multigrain), 3 `Vollkorn` (wholegrain), 4 `Roggen` (rye) |
| `Belag` | Topping | 1 `Schinken-Essiggurken` (ham and pickles), 2 `Erdnussbutter` (peanut butter), 3 `Hefe-Brotaufstrich` (yeast spread) |
| `Butter` | Butter on the bread | 1 `ja` (with), 2 `nein` (without) |

Every combination of bread, topping and butter was tested twice: 4 × 3 × 2 × 2 = 48.

**Origin.** The student Dominic Kelly did the experiment in a park near home and described it in M. Mackisack (1994), *Favourite
Experiments: An Addendum to What Is the Use of Experiments Conducted by Statistics Students?*, Journal of Statistics Education 2(1),
[supplement](http://jse.amstat.org/v2n1/mackisack.supp.html). The R package `Lock5Data` has a version of the data, too (`SandwichAnts2`):
with the two failed measurements, and with six counts that differ from the course file. In short: a small piece of sandwich lay 10 cm from
the entrance of a nest; after five minutes a glass was put over it, and the ants under the glass were counted. There were two ant hills of
similar size. The file does not say which piece lay at which hill.

## `article_counts.csv`

The article and the course file agree in 44 of 48 counts. This file holds the other four:

| Trial | Sandwich | Course | Article | Failed | Explanation in the article |
|---|---|---|---|---|---|
| 3 | rye, ham and pickles, with butter | 67 | 67.5 | no | the glass cut an ant in half |
| 26 | rye, peanut butter, without butter | 48 | 43 | no | none |
| 42 | white, yeast spread, with butter | 48 | 2 | yes | the piece was too far away from the nest |
| 43 | wholegrain, ham and pickles, with butter | 41 | 97 | yes | a piece of the previous sandwich was still there |

So the two failed measurements were replaced before the data came to the course. Who did this, and how the new numbers were chosen, is not
known. The course file is used for the main result, because the assignment uses it; the article is a check.

Only these four counts are here, because the article may not be copied.
