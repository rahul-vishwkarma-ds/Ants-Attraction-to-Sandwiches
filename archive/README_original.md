# Ants Attraction to Sandwiches: Comparison of K distributions

**Project 2: Ants on the picnic blanket**

This repository contains an inferential statistical analysis project completed as part of the **Case Studies I** course at **TU Dortmund, Department of Statistics**. The study investigates whether certain sandwich configurations attract ants more than others.

------------------------------------------------------------------------

## 📑 Table of Contents

- [Project Overview](#-project-overview)
- [Methodology & Research Questions](#-methodology--research-questions)
- [Data Provenance & Codebook](#-data-provenance--codebook)
- [Repository Structure](#-repository-structure)
- [Prerequisites & Installation](#-prerequisites--installation)
- [Usage (Reproducing the Analysis)](#-usage-reproducing-the-analysis)
- [Authors & Contact](#-authors--contact)
- [License & Usage](#-license--usage)

------------------------------------------------------------------------

## 📌 Project Overview

A student (Dominic Kelly) placed 24 different sandwiches near an ant hill, waited a certain period, and then counted the number of ants attracted to each sandwich. This experiment was repeated twice, resulting in 48 total observations.

The goal of the analysis is to determine if the types of bread, toppings, or the presence of butter significantly impact the number of ants attracted, and to statistically account for the **Multiple Testing Problem** during pairwise comparisons.

------------------------------------------------------------------------

## 🎯 Methodology & Research Questions

The analysis is driven by exploratory data analysis (EDA) techniques and Analysis of Variance (ANOVA), answering the following core research questions:

1.  **One-way ANOVA:** Does the average number of ants attracted differ significantly depending on the type of bread, the topping, or the presence of butter?
2.  **Pairwise Comparisons (t-tests):** If differences exist, between which specific groups do they occur?
3.  **Multiple Testing Problem:** How does conducting multiple pairwise comparisons inflate the Type I error rate (Family-Wise Error Rate), and how can the Bonferroni correction method be used to rigorously adjust the p-values?

------------------------------------------------------------------------

## 📊 Data Provenance & Codebook

The dataset originates from Dominic Kelly's experimental data collection. The raw data is provided as an SPSS file (`Sandwich.sav`).

**Core Variables Analyzed:** - `Ameisen` (`Ants`): Number of ants attracted (Discrete). - `Brot` (`Bread`): Type of bread (wholegrain, multigrain, rye, white bread). - `Belag` (`Topping`): Type of topping (ham pickles, peanut butter, yeast spread). - `Butter`: Presence of butter (with / without).

> **Note on Data Access:** The raw datasets are stored in `data/raw_data/`. All derived cleaning steps (such as translating the German column names to English) are fully documented and reproducible via the provided pipeline scripts.

------------------------------------------------------------------------

## 📂 Repository Structure

This project strictly adheres to a standard reproducible scientific computing structure:

``` text
.
├── Ants-Attraction-to-Sandwiches.Rproj   # RStudio Project File
├── README.md                             # Project documentation
├── data/
│   ├── raw_data/                         # Immutable raw datasets (Sandwich.sav)
│   ├── processed_data/                   # Cleaned data ready for analysis
│   └── metadata/                         # Data dictionaries and codebooks
├── Rmd/
│   └── Project_2_Rahul.Rmd               # Main RMarkdown analysis script
├── R/                                    # Reusable logic modules
│   ├── data_prep.R                       # Data translation and cleaning logic
│   └── plotting_helpers.R                # Custom plotting functions (Box/QQ)
├── scripts/
│   └── run_analysis.R                    # Main execution script to generate results
├── references/                           # Bibliography files and assignments
│   └── references.bib
├── manuscript/                           # LaTeX source code and final paper
└── output/                               # Generated results
    ├── Report_Project_2_Comparison_of_K_distributions_corrected.pdf
    └── figures/                          # Exported plots (Box plots, QQ plots)
```

------------------------------------------------------------------------

## 🛠️ Prerequisites & Installation

To run this analysis locally, you will need the following environment:

- **Language:** R (version 4.2.3 or higher recommended)
- **IDE:** RStudio
- **Dependencies:** The following R packages must be installed:

``` r
install.packages(c("haven", "dplyr", "ggplot2", "stats", "rstatix"))
```

------------------------------------------------------------------------

## 🚀 Usage (Reproducing the Analysis)

This project is designed for full computational reproducibility.

1.  **Clone the repository** to your local machine.
2.  **Open the Project:** Double-click the `Ants-Attraction-to-Sandwiches.Rproj` file to open RStudio. This ensures your working directory is automatically set to the project root.
3.  **Execute the Code (Option A):** Run `source("scripts/run_analysis.R")`. This will automatically clean the data, cache it to `processed_data/`, run the ANOVA models, and export all plots to `output/figures/`.
4.  **Generate the Report (Option B):** Open `Rmd/Project_2_Rahul.Rmd` and click the **Knit** button to generate the complete HTML/PDF statistical report.

------------------------------------------------------------------------

## 👨‍💻 Authors & Contact

**Rahul Ramesh Vishwkarma** - *Institution:* TU Dortmund University - *Department:* Department of Statistics - *Group:* 17 (Case Studies I) - *Contact:* Please reach out via email for any inquiries regarding this analysis.

------------------------------------------------------------------------

## 📜 License & Usage

This project was developed as an academic assignment for the Case Studies I course at TU Dortmund. It is shared here for portfolio and educational purposes.
