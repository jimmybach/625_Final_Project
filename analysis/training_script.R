library(h2o)
library(arrow)
library(tidyverse)

h2o.init(nthreads = -1, max_mem_size='8G')
#Load in the backwards elimination model used for model selection
backwards_elim_model=h2o.loadModel('./models/backward_elimination_model')

#Get variable names from selected model
variables=backwards_elim_model@model$names

#Get all variables associated with the final model that aren't the outcome variable
X_cols=setdiff(variables,"KSSLR6MAX")

training_data=h2o.importFile('data/NSDUH_2021_2024.parquet')
test_data=h2o.importFile("data/NSDUH_2025.parquet")

base_glm_model=h2o.glm(x=X_cols,
                 y="KSSLR6MAX", 
                 training_frame=training_data, 
                 solver="IRLSM",
                 family="gaussian",
                 lambda=0,
                 seed=42)

test_perf_base = h2o.performance(
  base_glm_model,
  newdata = test_data
)
test_perf_base
hyper_params=list(
  alpha = c(0, 0.25, 0.5, 0.75, 1),
  lambda = c(0.0001, 0.001, 0.01, 0.1, 1)
)

system.time(h2o.grid(
  algorithm = "glm",
  grid_id = "glm_grid_search",
  x = X_cols,
  y = "KSSLR6MAX",
  training_frame = training_data,
  family = "gaussian",
  solver = "IRLSM",
  hyper_params = hyper_params,
  lambda_search = FALSE,
  nfolds = 5,
  seed = 42,
  search_criteria = list(
    strategy = "Cartesian"
  )
))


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
test_perf
