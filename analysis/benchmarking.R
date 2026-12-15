library(bench)
library(h2o)
library(dplyr)
library(tidyr)

training_data <- read_parquet("data/NSDUH_2021_2024.parquet")
test_data <- read_parquet("data/NSDUH_2025.parquet")

datasets=split_data(training_data, test_data)
X_train=datasets$X_train
y_train=datasets$y_train

X_test=datasets$X_test
y_test=datasets$y_test

h2o.init(nthreads = -1, max_mem_size='8G')

training_data=h2o.importFile('data/NSDUH_2021_2024.parquet')
test_data=h2o.importFile("data/NSDUH_2025.parquet")

lr_grid_results=run_lr_grid(training_data, test_data)
ffn_grid_results=readRDS('models/best_ffn_params.rds')

h2o.removeAll(
  retained_elements = c(
    h2o.getId(training_data),
    h2o.getId(test_data)
  )
)

h2o_performance <- function(model, test_data) {
  
  perf <- h2o.performance(model, newdata = test_data)
  
  data.frame(
    RMSE = h2o.rmse(perf),
    MAE = h2o.mae(perf),
    R2 = h2o.r2(perf)
  )
}

sample_sizes <- c(
  1000, 5000, 10000, 25000,
  50000, 100000, nrow(X_train)
)

sample_sizes <- sort(unique(
  sample_sizes[sample_sizes <= nrow(X_train)]
))

results <- list()
performance_results <- list()

set.seed(42)
row_order <- sample.int(nrow(datasets$X_train))

for (n in sample_sizes) {
  
  idx <- sort(row_order[seq_len(n)])
  
  # Subset OLS data
  X_subset <- datasets$X_train[idx, , drop = FALSE]
  y_subset <- datasets$y_train[idx]
  
  # Subset H2O data
  h2o_subset <- h2o.assign(
    training_data[idx, ],
    key = paste0("training_subset_", as.integer(n))
  )
  
  # Benchmark training time
  results[[as.character(n)]] <- bench::mark(
    OLS = run_ols(X_subset, y_subset),
    
    IRLSM = run_lr(
      h2o_subset,
      lr_grid_results$alpha,
      lr_grid_results$lambda
    ),
    
    FFN = run_ffn(h2o_subset, ),
    
    iterations = 5,
    check = FALSE,
    memory = FALSE,
    filter_gc = FALSE
  )
  
  # Train models for performance evaluation
  ols_model <- run_ols(X_subset, y_subset)
  
  lr_model <- run_lr(
    h2o_subset,
    lr_grid_results$alpha,
    lr_grid_results$lambda
  )
  
  nn_model <- run_ffn(h2o_subset, ffn_grid_results$hidden, ffn_grid_results$l2, 
                      ffn_grid_results$epochs)
  
  # Calculate predictive performance
  performance_results[[as.character(n)]] <- bind_rows(
    OLS = ols_performance(
      ols_model,
      datasets$X_test,
      datasets$y_test
    ),
    
    IRLSM = h2o_performance(lr_model, test_data),
    
    FFN = h2o_performance(nn_model, test_data),
    
    .id = "model"
  ) |>
    mutate(sample_size = n)
  
  # Clean up evaluation models
  h2o.rm(lr_model@model_id)
  h2o.rm(nn_model@model_id)
  
  # Save progress
  saveRDS(results, "benchmark_results/benchmark_raw.rds")
  saveRDS(performance_results, "benchmark_results/performance_raw.rds")
}