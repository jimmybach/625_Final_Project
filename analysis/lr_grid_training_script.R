library(h2o)
library(arrow)
library(tidyverse)

run_lr_grid=function(training_data, family) {
  hyper_params=list(
  alpha = c(0, 0.25, 0.5, 0.75, 1),
  lambda = c(0.0001, 0.001, 0.01, 0.1, 1)
  )

  h2o.grid(
  algorithm = "glm",
  grid_id = "glm_grid_search",
  y = "KSSLR6MAX",
  training_frame = training_data,
  family = family,
  solver = "IRLSM",
  hyper_params = hyper_params,
  lambda_search = FALSE,
  max_iterations = 1000,
  standardize = FALSE,
  missing_values_handling = "Skip",
  nfolds = 5,
  seed = 42,
  search_criteria = list(
    strategy = "Cartesian"
  )
  )


  sorted_grid = h2o.getGrid(
    grid_id = "glm_grid_search",
    sort_by = "rmse",
    decreasing = FALSE
  )
  
  best_model = h2o.getModel(
    sorted_grid@model_ids[[1]]
  )
  
  h2o.scoreHistory(best_model)
  
  
  test_perf = h2o.performance(
    best_model,
    newdata = test_data
  )
  
  return(list(
    model = best_model,
    performance = test_perf,
    alpha = best_model@parameters$alpha,
    lambda = best_model@parameters$lambda
  ))
  
  
}

run_lr <- function(training_data, alpha, lambda, family) {
  
  model <- h2o.glm(
    y = "KSSLR6MAX",
    training_frame = training_data,
    family = family,
    solver = "IRLSM",
    alpha = alpha,
    lambda = lambda,
    lambda_search = FALSE,
    max_iterations = 1000,
    standardize = FALSE,
    missing_values_handling = "Skip",
    nfolds = 0,
    seed = 42,
    
  )
  
  return(model)
}


