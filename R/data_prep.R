library(haven)
library(dplyr)

#' Clean and Prepare Ants Dataset
#' 
#' Loads the raw SPSS dataset, renames columns, converts categorical 
#' variables into factors, and saves to the processed_data directory.
#'
#' @param raw_path Path to the raw .sav file
#' @param processed_path Path to save the processed CSV file
#' @return A cleaned data.frame
prep_ants_data <- function(raw_path = "data/raw_data/Sandwich.sav", 
                           processed_path = "data/processed_data/cleaned_ants_data.csv") {
  
  if(!file.exists(raw_path)) stop("Raw data not found at: ", raw_path)
  
  dataset <- read_sav(raw_path)
  names(dataset) <- c("Ants", "Bread", "Topping", "Butter")
  
  dataset$Bread <- as.factor(dataset$Bread)
  levels(dataset$Bread) <- c("wholegrain", "multigrain", "rye", "white bread")
  
  dataset$Topping <- as.factor(dataset$Topping)
  levels(dataset$Topping) <- c("ham pickles", "peanut butter", "yeast spread")
  
  dataset$Butter <- as.factor(dataset$Butter)
  levels(dataset$Butter) <- c("with", "without")
  
  write.csv(dataset, file = processed_path, row.names = FALSE)
  return(dataset)
}
