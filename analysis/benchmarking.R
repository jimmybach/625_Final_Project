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

h2o.removeAll(
  retained_elements = c(
    h2o.getId(training_data),
    h2o.getId(test_data)
  )
)
sample_sizes <- c(
  1000, 5000, 10000, 25000,
  50000, 100000, nrow(X_train)
)

sample_sizes <- sort(unique(
  sample_sizes[sample_sizes <= nrow(X_train)]
))

set.seed(42)

row_order <- sample.int(nrow(X_train))

results <- list()

for (n in sample_sizes) {
  
  # Randomly select observations and sort indices
  idx <- sort(row_order[seq_len(n)])
  
  # Subset OLS data
  X_subset <- X_train[idx, , drop = FALSE]
  y_subset <- y_train[idx]
  
  # Subset H2O data
  h2o_subset <- h2o.assign(
    training_data[idx, ],
    key = paste0("training_subset_", as.integer(n))
  )
  
  results[[as.character(n)]] <- bench::mark(
    OLS = run_ols(X_subset, y_subset),
    
    IRLSM = run_lr(
      h2o_subset,
      lr_grid_results$alpha,
      lr_grid_results$lambda
    ),
    
    FFN = run_ffn(h2o_subset, test_data),
    
    iterations = 5,
    check = FALSE,
    memory = FALSE,
    filter_gc = FALSE
  )
  
}

saveRDS(results, "benchmark_results/benchmark_raw.rds")
