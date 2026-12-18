library(h2o)
library(arrow)
library(tidyverse)

#training data: an H2O frame object of the dataset used to train your models
#family: GLM-specific parameter for GLM grid search. Default=gaussian
#save_path: file path to save your optimal hyperparameters to
run_lr_grid=function(training_data, family='gaussian', save_path='models/best_lr_params.rds') {
  
  #Initialize multicore H2O cluster with 8G of memory allocation
  h2o.init(nthreads=-1, max_mem_size = '8G')
  
  #Specify a cartesian grid of hyperparameters for alpha (controlling ridge v.
  #lasso for elastic-net regularization) and lambda (controlling regularization strength)
  hyper_params=list(
  alpha = c(0, 0.25, 0.5, 0.75, 1),
  lambda = c(0.0001, 0.001, 0.01, 0.1, 1)
  )

  #perform grid search in H2O with IRLSM solver across all hyperparameter
  #combinations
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


  #Sort hyperparameter combinations by which one produce the optimal
  #cross-validated RMSE for the model
  sorted_grid = h2o.getGrid(
    grid_id = "glm_grid_search",
    sort_by = "rmse",
    decreasing = FALSE
  )
  
  best_model = h2o.getModel(
    sorted_grid@model_ids[[1]]
  )
  
  
  #save hyperparameters as .rds
  saveRDS(
    list(
      alpha = best_model@parameters$alpha,
      lambda = best_model@parameters$lambda
    ),
    save_path
  )
  
  #return optimal hyperparameter list
  return(list(
    alpha = best_model@parameters$alpha,
    lambda = best_model@parameters$lambda
  ))
  
  
}

#training data: an H2O frame object of the dataset used to train your models
#alpha: Distribution of regularization between Ridge and Lasso. 
#lambda: Regularization strength
#family: Specific parameter for GLM family. Default=gaussian
#Returns an H2O GLM model.
run_lr <- function(training_data, alpha, lambda, family='gaussian') {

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


