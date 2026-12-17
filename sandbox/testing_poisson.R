library(h2o)
library(arrow)
library(tidyverse)

h2o.init(nthreads = -1, max_mem_size='8G')

training_data=h2o.importFile('data/NSDUH_2021_2024_full.parquet')
test_data=h2o.importFile("data/NSDUH_2025_full.parquet")

lr_grid_results <- run_lr_grid(training_data, 'poisson')

saveRDS(
  list(
    alpha = lr_grid_results$alpha,
    lambda = lr_grid_results$lambda
  ),
  "models/best_poisson_params.rds"
)

poisson_model=run_lr(training_data, lr_grid_results$alpha, lr_grid_results$lambda, 'poisson')

h2o_performance(poisson_model, test_data)
