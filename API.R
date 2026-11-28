library(plumber)
library(tidyverse)
library(dplyr)
library(tidyr)
library(purrr)
library(ranger)
library(tidymodels)

nfl_data <- readRDS("data/nfl_clean.rds")
nfl_data <- nfl_data |> mutate(air_yards = replace_na(air_yards,0)) |> drop_na(yardline_100)

predictors <- c("qb_dropback", "shotgun", "posteam", "yardline_100")

final_model <-readRDS("final_model.rds")

mean_yardline <- mean(nfl_data$yardline_100)
most_shotgun <- nfl_data |> count(shotgun, sort = TRUE) |> slice(1) |> pull(shotgun)
most_posteam <- nfl_data |> count(posteam, sort = TRUE) |> slice(1) |> pull(posteam)
most_qb_dropback <- nfl_data |> count(qb_dropback, sort = TRUE) |> slice(1) |> pull(qb_dropback)


#* Predict air yards using the best model
#* @param qb_dropback default = most common class
#* @param shotgun default = most common class
#* @param posteam default = most common team
#* @param yardline_100 default = mean yardline_100
#* @get /pred
function(qb_dropback = most_qb_dropback,
         shotgun = most_shotgun,
         posteam = most_posteam,
         yardline_100 = mean_yardline) {
  
  new_obs <- tibble(
    qb_dropback  = factor(qb_dropback, levels = levels(nfl_data$qb_dropback)),  
    shotgun      = factor(shotgun, levels = levels(nfl_data$shotgun)),  
    posteam      = as.character(posteam),   
    yardline_100 = as.numeric(yardline_100) 
  )
  
  predict(final_model, new_data = new_obs)
}
  
# Example calls (start the API first):
# 1) http://localhost:8000/pred
# 2) http://localhost:8000/pred?posteam=KC&yardline_100=35
# 3) http://localhost:8000/pred?qb_dropback=1&shotgun=1&posteam=GB&yardline_100=60
  
  
  