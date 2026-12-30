# 1. The data



How was the experiment done, what is in the file, and can the numbers be trusted? The results are in
[`02_results.md`](02_results.md). This page is made from [`01_data.Rmd`](01_data.Rmd) by `Rscript scripts/render_notebooks.R`.


``` r
pkgload::load_all("..", quiet = TRUE)

data <- load_data()
article <- load_article()
counts <- data_summary(data, article)
```

## The experiment

The student Dominic Kelly wanted to know which sandwiches ants like best. For every trial, a small piece of sandwich was put 10 cm away
from the entrance of a nest of meat ants. After five minutes, a glass was put over it, and the ants under the glass were counted. After five
more minutes came the next sandwich. There were 4 breads × 3 toppings × with or without butter = 24 sandwiches. Each was tested twice, in
random order. Two ant hills of similar size were used.

The experiment is described in M. Mackisack (1994), Journal of Statistics Education 2(1)
([supplement](http://jse.amstat.org/v2n1/mackisack.supp.html)). The course Case Studies I used the data in 2024.

## Variables

One row per piece of sandwich, 48 rows:


``` r
knitr::kable(head(data, 4))
```



| Trial|Bread      |Topping         |Butter  | Ants|
|-----:|:----------|:---------------|:-------|----:|
|     1|Wholegrain |Ham and pickles |Without |   34|
|     2|Multigrain |Peanut butter   |With    |   47|
|     3|Rye        |Ham and pickles |With    |   67|
|     4|Multigrain |Ham and pickles |With    |   63|

| Column | Meaning | Values |
|---|---|---|
| `Trial` | number of the row | 1 to 48 |
| `Bread` | bread | White, Multigrain, Wholegrain, Rye |
| `Topping` | topping | Ham and pickles, Peanut butter, Yeast spread |
| `Butter` | butter on the bread | With, Without |
| `Ants` | number of ants under the glass | 18 to 76 |

The rows are in the order of the trials: the sandwiches of all 48 rows agree with the order that the article gives.

**The names come from the file.** The SPSS file has numbers, and a name for every number:


``` r
raw <- read_spss(read_settings("paths")$data)
attr(raw$Brot, "value.labels")
```

```
  Roggen Vollkorn Mehrkorn     Weiß 
       4        3        2        1 
```

These are the German words for rye, wholegrain, multigrain and white. The code of 2024 did not read them. It gave the breads 1 to 4 the
names wholegrain, multigrain, rye and white, in the order of the assignment. So three of the four breads had a wrong name.

## Quality

- `load_data()` stops if a count is missing or negative, if a name is unknown, or if a sandwich was not tested exactly twice. The file
  passes.
- Ants move, so a count can be wrong by a few ants.
- **Four counts are not the original ones.** The article has all 48 counts; 44 are the same:


``` r
knitr::kable(article, row.names = FALSE)
```



| Trial|Bread      |Topping         |Butter  | Course| Article|Failed |
|-----:|:----------|:---------------|:-------|------:|-------:|:------|
|     3|Rye        |Ham and pickles |With    |     67|    67.5|no     |
|    26|Rye        |Peanut butter   |Without |     48|    43.0|no     |
|    42|White      |Yeast spread    |With    |     48|     2.0|yes    |
|    43|Wholegrain |Ham and pickles |With    |     41|    97.0|yes    |

In the article, the two failed measurements are explained: before trial 43, a piece of the previous sandwich was left at the nest, and in
trial 42, the piece was too far away from it. In the course file, both have an ordinary value. Somebody replaced them; who and how is not known.
The main result uses the course file, as the assignment does. The [results](02_results.md#do-the-published-counts-change-the-answer) show that
the answer is the same with the counts of the article.

## How many ants came?


``` r
rows <- function(name, parts) {
  numbers <- do.call(rbind, lapply(parts, as.data.frame))
  data.frame(` ` = name, Level = names(parts), Pieces = numbers$n, Mean = number(numbers$mean, 1), Median = number(numbers$median, 1),
             `Standard deviation` = number(numbers$sd, 1), Range = paste(numbers$min, "to", numbers$max), check.names = FALSE)
}
knitr::kable(rbind(rows("Topping", counts$by_topping), rows("Butter", counts$by_butter), rows("Bread", counts$by_bread)),
             row.names = FALSE, align = "llrrrrr")
```



|        |Level           | Pieces| Mean| Median| Standard deviation|    Range|
|:-------|:---------------|------:|----:|------:|------------------:|--------:|
|Topping |Ham and pickles |     16| 55.5|   58.5|               12.1| 34 to 76|
|Topping |Peanut butter   |     16| 40.4|   44.5|               14.2| 19 to 60|
|Topping |Yeast spread    |     16| 34.6|   34.5|               11.2| 18 to 57|
|Butter  |With            |     24| 48.9|   49.0|               14.5| 22 to 76|
|Butter  |Without         |     24| 38.1|   37.0|               14.1| 18 to 65|
|Bread   |White           |     12| 44.5|   48.0|               14.6| 21 to 66|
|Bread   |Multigrain      |     12| 43.0|   40.0|               18.2| 19 to 76|
|Bread   |Wholegrain      |     12| 44.2|   42.0|               13.4| 21 to 65|
|Bread   |Rye             |     12| 42.2|   44.5|               15.9| 18 to 67|

Every topping was tested equally often with every bread, with and without butter. So these averages can be compared directly: the ham
sandwiches did not have butter more often than the others.


``` r
plot_counts(data)
```

![All 48 counts by topping and butter; the lines are the averages of eight pieces](figures/01_data_counts-1.png)

With every topping, the pieces with butter attracted more ants on average. The points of one group are far apart. This scatter is the reason
why a test is needed.

## Limits of the data

- One small experiment at two nests of one kind of ant, in one park.
- Only two pieces of every sandwich.
- The file does not say which piece lay at which ant hill, so a difference between the hills cannot be checked.
- Four counts differ from the published ones (see above).
