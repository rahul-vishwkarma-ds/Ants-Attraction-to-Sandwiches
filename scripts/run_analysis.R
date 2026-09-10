# ==============================================================================
# Ants Attraction - Main Execution Script
# ==============================================================================

# Suppress default Rplots.pdf generation
pdf(NULL)

# 1. Load helper functions
source("R/data_prep.R")
source("R/plotting_helpers.R")
library(dplyr)
library(stats)

# 2. Prepare Data
dataset <- prep_ants_data()

# Ensure output directory for figures exists
dir.create("output/figures", showWarnings = FALSE, recursive = TRUE)

# 3. Generate Visualizations
plot_boxplot(dataset, "Bread", "Box Plot of Ants by Bread type", "skyblue", "blue", 
             out_path = "output/figures/boxplot_bread.png")
plot_boxplot(dataset, "Topping", "Box Plot of Ants by Topping type", "lightgreen", "darkgreen", 
             out_path = "output/figures/boxplot_topping.png")
plot_boxplot(dataset, "Butter", "Box Plot of Ants by Butter", "lightpink", "red", 
             out_path = "output/figures/boxplot_butter.png")

plot_qq(dataset, "Bread", "QQ Plot: Ants by Bread type", out_path = "output/figures/qq_bread.png")
plot_qq(dataset, "Topping", "QQ Plot: Ants by Topping type", out_path = "output/figures/qq_topping.png")
plot_qq(dataset, "Butter", "QQ Plot: Ants by Butter", out_path = "output/figures/qq_butter.png")

# 4. Statistical Tests (ANOVA)
cat("\n=== ANOVA Results ===\n")
Bread_anova <- aov(Ants ~ Bread, data = dataset)
print(summary(Bread_anova))

Topping_anova <- aov(Ants ~ Topping, data = dataset)
print(summary(Topping_anova))

# 5. Post-hoc tests (T-Tests with Bonferroni correction)
cat("\n=== Pairwise T-Tests (Topping) ===\n")
p1 <- t.test(dataset$Ants[dataset$Topping == "ham pickles"], 
             dataset$Ants[dataset$Topping == "peanut butter"], var.equal = TRUE)$p.value
p2 <- t.test(dataset$Ants[dataset$Topping == "ham pickles"], 
             dataset$Ants[dataset$Topping == "yeast spread"], var.equal = TRUE)$p.value
p3 <- t.test(dataset$Ants[dataset$Topping == "peanut butter"], 
             dataset$Ants[dataset$Topping == "yeast spread"], var.equal = TRUE)$p.value

unadjusted_p <- c(p1, p2, p3)
adjusted_p <- p.adjust(unadjusted_p, method = "bonferroni")
print(data.frame(Comparison = c("Ham vs Peanut", "Ham vs Yeast", "Peanut vs Yeast"), 
                 Unadjusted = unadjusted_p, Adjusted = adjusted_p))

cat("\n=== T-Test (Butter) ===\n")
butter_p <- t.test(dataset$Ants[dataset$Butter == "with"], 
                   dataset$Ants[dataset$Butter == "without"], var.equal = TRUE)$p.value
cat("P-value:", butter_p, "\n")

message("\nExecution complete! Plots saved to output/figures/ and cleaned data saved to data/processed_data/")
