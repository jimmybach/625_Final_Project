library(h2o)
library(arrow)
library(tidyverse)

run_ffn_grid <- function(training_data, save_path='models/best_ffn_params.rds') {
  h2o.init(nthreads = -1, max_mem_size='8G')
  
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
    missing_values_handling = "Skip",
    nfolds = 5,
    fold_assignment = "Random",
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
  
  
  saveRDS(
    list(
      hidden = best_model@parameters$hidden,
      l2 = best_model@parameters$l2,
      epochs = best_model@parameters$epochs
    ),
    save_path
  )
  
  return(list(
    hidden = best_model@parameters$hidden,
    l2 = best_model@parameters$l2,
    epochs = best_model@parameters$epochs
  ))
}

run_ffn=function(training_data, hidden, l2, epochs, model_name='ffn_model') {
  nn_model=h2o.deeplearning(
  y = "KSSLR6MAX",
  training_frame = training_data,
  distribution = "gaussian",
  activation = "Rectifier",
  hidden = hidden,
  l2 = l2,
  epochs = epochs,
  standardize = TRUE,
  adaptive_rate = TRUE,
  stopping_rounds = 0,
  nfolds = 0,
  seed = 42,
  missing_values_handling = "Skip",
)
  
  return(nn_model)
}
