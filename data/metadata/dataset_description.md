# Ants Attraction to Sandwiches Dataset

## Source
Raw dataset: `data/raw_data/Sandwich.sav` (SPSS format)

## Description
This dataset contains experimental observations regarding the number of ants attracted to different types of sandwiches based on their composition (bread type, topping type, and presence of butter).

## Key Variables Used
- **Ants**: The number of ants attracted (Numeric, Target Variable).
- **Bread**: The type of bread used (Categorical: wholegrain, multigrain, rye, white bread).
- **Topping**: The type of topping used (Categorical: ham pickles, peanut butter, yeast spread).
- **Butter**: The presence of butter (Categorical: with, without).

## Data Processing
The raw data is processed by `R/data_prep.R`. The processing includes:
1. Loading the `.sav` file using `haven`.
2. Renaming columns to `Ants`, `Bread`, `Topping`, `Butter`.
3. Converting categorical variables into factors with explicitly named levels.
4. Saving the clean dataset to `data/processed_data/cleaned_ants_data.csv`.
