library(h2o)
library(arrow)
library(tidyverse)

h2o.init(nthreads = -1, max_mem_size='8G')

training_data=h2o.importFile('data/NSDUH_2021_2024.parquet')
test_data=h2o.importFile("data/NSDUH_2025.parquet")

run_ffn_grid <- function(training_data) {
  
  hyper_params <- list(
    hidden = list(
      c(32),
      c(64),
      c(128),
      c(64, 32)
    ),
    l2 = c(0, 0.0001, 0.001, 0.01),
    epochs = c(25, 50, 100)
  )
  
  grid <- h2o.grid(
    algorithm = "deeplearning",
    grid_id = "ffn_grid_search",
    y = "KSSLR6MAX",
    training_frame = training_data,
    distribution = "gaussian",
    activation = "Rectifier",
    standardize = TRUE,
    adaptive_rate = TRUE,
    stopping_rounds = 0,
    nfolds = 5,
    fold_assignment = "Modulo",
    seed = 42,
    keep_cross_validation_models = FALSE,
    hyper_params = hyper_params,
    search_criteria = list(
      strategy = "RandomDiscrete",
      max_models = 25,
      seed = 42
    )
  )
  
  sorted_grid <- h2o.getGrid(
    grid_id = "ffn_grid_search",
    sort_by = "rmse",
    decreasing = FALSE
  )
  
  best_model <- h2o.getModel(
    sorted_grid@model_ids[[1]]
  )
  
  return(list(
    model = best_model,
    grid = sorted_grid,
    hidden = best_model@parameters$hidden,
    l2 = best_model@parameters$l2,
    epochs = best_model@parameters$epochs
  ))
}

ffn_grid_results <- run_ffn_grid(training_data)

saveRDS(
  list(
    hidden = ffn_grid_results$hidden,
    l2 = ffn_grid_results$l2,
    epochs = ffn_grid_results$epochs
  ),
  "models/best_ffn_params.rds"
)

run_ffn=function(training_data, hidden, l2, epochs) {
  nn_model=h2o.deeplearning(
  y = "KSSLR6MAX",
  training_frame = training_data,
  distribution = "gaussian",
  activation = "Rectifier",
  hidden = c(64),
  l2 = 0.0001,
  epochs = 50,
  standardize = TRUE,
  nfolds = 0,
  seed = 42,
  missing_values_handling = "Skip"
)
}


