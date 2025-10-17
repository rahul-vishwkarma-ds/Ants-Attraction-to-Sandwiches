Ants on the Picnic Blanket: An Analysis of Sandwich Preferences 🐜

This project investigates what attracts ants to sandwiches during a picnic. Using the SandwichAnts2 dataset, 
we analyze how different bread types, toppings, and the presence of butter affect the number of ants drawn to a sandwich. 
The goal is to provide data-driven advice for picnickers who want to avoid unwanted six-legged guests.

📖 About the Project

Ever had a picnic ruined by an army of ants? This study explores the culinary preferences of these tiny invaders to help you prepare an ant-proof lunch.

The analysis addresses three main questions:

Bread Type – Does the type of bread (multigrain, rye, white, wholemeal) influence ant attraction?

Toppings – Do different toppings (ham & pickles, peanut butter, yeast spread) affect ant attraction?

Butter – Does adding butter make a sandwich more appealing to ants?

Statistical methods such as ANOVA and t-tests are used to determine which sandwich components significantly influence ant attraction.

🗂 Dataset

The analysis is based on the SandwichAnts2 dataset from the Lock5Data R package.

Origin: Collected by Dominic Kelly through an experiment.

Observations: 48

Variables:

Bread: Categorical, 4 levels: 'multigrain', 'rye', 'white', 'wholemeal'

Topping: Categorical, 3 levels: 'ham pickles', 'peanut butter', 'yeast spread'

Butter: Categorical, 'with' or 'without'

Ants: Numeric count of ants attracted

🧮 Statistical Methods

One-Way ANOVA: To test for differences in mean ant counts across bread types and toppings. Assumptions of independence, normality, and homogeneity of variance were validated.

Two-Sample t-test: To compare sandwiches with and without butter, and for pairwise comparisons of toppings.

Bonferroni Correction: Applied to control the family-wise error rate in multiple pairwise comparisons.

Significance Level: α = 0.05

📈 Key Findings
🍞 Bread Type: No Significant Effect

ANOVA p-value = 0.983 → no significant difference among bread types.

Conclusion: Choice of bread does not affect ant attraction.

🥒 Toppings: A Clear Winner

Significant effect of toppings (p-value = 7.35e-05).

Ham & Pickles attracted significantly more ants than peanut butter or yeast spread.

Peanut butter and yeast spread did not differ significantly.

Conclusion: Avoid ham & pickles if you want fewer ants!

🧈 Butter: To Add or Not?

Sandwiches with butter attracted ~10 more ants on average (p-value = 0.01232).

Conclusion: Omitting butter reduces ant attraction.

💻 Technologies Used

Language: R (v2023-03-15 ucrt)

Packages:

haven – data importing

dplyr – data manipulation

ggplot2 – data visualization

Lock5Data – dataset

🚀 How to Run the Project

Clone the repository:

git clone https://github.com/your-username/ants-on-a-picnic-blanket.git


Open the project in RStudio.

Install required packages:

install.packages(c("haven", "dplyr", "ggplot2", "Lock5Data"))


Run the analysis script located in the /scripts folder to generate results and visualizations.

📝 Author
Rahul Ramesh Vishwkarma


# Summary

- Conducted ANOVA and hypothesis testing on 48 sandwich samples to study how bread type, topping, and butter influence ant attraction.

- Found no significant difference across bread types (p = 0.982), but strong effects of toppings (p = 7.35e-05) and butter (p = 0.015).

- Pairwise tests showed sandwiches with ham pickles attracted nearly 15 more ants than those with peanut butter, and 60% more than yeast spread.

- Identified that the presence of butter increased ant attraction by an average of 10 ants compared to sandwiches without butter.
