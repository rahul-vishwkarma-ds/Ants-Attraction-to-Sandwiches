# Ants Attraction to Sandwiches: Comparison of K distributions

**Project 2: Ants on the picnic blanket**

This repository contains an inferential statistical analysis project completed as part of the **Case Studies I** course at **TU Dortmund, Department of Statistics**. The study investigates whether certain sandwich configurations attract ants more than others.

## 📌 Project Overview

A student (Dominic Kelly) placed 24 different sandwiches near an ant hill, waited a certain period, and then counted the number of ants attracted to each sandwich. This experiment was repeated twice, resulting in 48 total observations.

The goal of the analysis is to determine if the types of bread, toppings, or the presence of butter significantly impact the number of ants attracted, and to account for the **Multiple Testing Problem** during pairwise comparisons.

## 📊 Dataset & Variables

The dataset (`Sandwich.sav`) contains 48 observations across four variables: - `Ameisen` / `Ants`: Number of ants attracted (Discrete) - `Brot` / `Bread`: Type of bread (wholegrain, multigrain, rye, white bread) - `Belag` / `Topping`: Type of topping (ham pickles, peanut butter, yeast spread) - `Butter`: Presence of butter (with / without)

## 🎯 Key Research Questions

1.  **One-way ANOVA:** Does the average number of ants attracted differ significantly depending on the type of bread, the topping, or the presence of butter?
2.  **Pairwise Comparisons (t-tests):** If differences exist, between which specific groups do they occur?
3.  **Multiple Testing Problem:** How does conducting multiple pairwise comparisons inflate the Type I error rate (FWER), and how can the Bonferroni correction method be used to adjust the p-values?

## 📂 Repository Structure

This project follows a standard R Data Science project structure:

``` text
.
├── .git/
├── .gitignore
├── Ants-Attraction-to-Sandwiches.Rproj   # RStudio Project File
├── README.md                             # Project documentation
├── analysis/
│   └── Project_2_Rahul.Rmd               # RMarkdown analysis script
├── data/
│   └── raw/
│       └── Sandwich.sav                  # SPSS dataset
├── R/                                    # (Empty) reserved for R scripts/functions
├── references/                           # Bibliography files
│   └── references.bib
└── reports/                              # Generated reports, instructions, and exports
    ├── Report_Project_2_Comparison_of_K_distributions_corrected.pdf
    ├── project_2_eng.pdf
    ├── Project_2_Report_Comparison_of_K_distributions_corrected.zip
    └── figures/                          # Box plots, QQ plots, and other exported images
```

## 🛠️ Technologies & Libraries Used

- **Language:** R (version 4.2.3 or higher recommended)
- **Environment:** RStudio
- **Key Packages:**
  - `haven` (For reading `.sav` SPSS files)
  - `dplyr` (Data manipulation)
  - `ggplot2` (Data visualization, QQ plots)
  - `stats` / `rstatix` (ANOVA, Pairwise t-tests, Bonferroni adjustment)

## 🚀 How to Run the Analysis

1.  Clone the repository to your local machine.

2.  Open `Ants-Attraction-to-Sandwiches.Rproj` in RStudio to set the project root.

3.  Install required libraries:

    ``` r
    install.packages(c("haven", "dplyr", "ggplot2", "rstatix"))
    ```

4.  Open the notebooks inside the `analysis/` folder.

5.  Click **Knit** to execute the statistical tests and generate the HTML/PDF reports.

## 👨‍💻 Author

**Rahul Ramesh Vishwkarma**\
*TU Dortmund University*\
*Matriculation Number: 236862*\
*Group: 17*
