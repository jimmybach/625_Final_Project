library(bench)
library(h2o)
library(dplyr)
library(tidyr)
library(arrow)

#Model: an H2O model (for this project, either a GLM or FFN)
#Test Data: An H2O dataframe to evaluate RMSE, MAE, and R2
#Returns a data.frame object with testing RMSE, MAE, and R2
h2o_performance <- function(model, test_data) {
  
  perf <- h2o.performance(model, newdata = test_data)
  
  data.frame(
    RMSE = h2o.rmse(perf),
    MAE = h2o.mae(perf),
    R2 = h2o.r2(perf)
  )
}

#training_path: path to training dataset
#test_path: path to test dataset
#sample_sizes: vector of sample sizes to use for training each model
#lr_grid_results: Optimal hyperparameters returned from running run_lr_grid
#ffn_grid_results: Optimal hyperparameters returned from running run_ffn_grid
#benchmark_path: Path to save runtime benchmark results to
#performance_path: Path to save prediction performance results to
run_benchmarking = function(training_path, 
                            test_path, 
                            sample_sizes = c(
                              1000, 5000, 10000, 25000,
                              50000, 100000, 178345
                            ), 
                            lr_grid_results, 
                            ffn_grid_results, 
                            benchmark_path ='benchmark_results/benchmark_raw.rds',
                            performance_path ='benchmark_results/performance_raw.rds') {
  
  #Initialize multicore H2O cluster with 8G of memory allocation
  h2o.init(nthreads = -1, max_mem_size='8G')
  
  #read datasets as both parquet and H2O
  training_parquet <- read_parquet(training_path)
  test_parquet <- read_parquet(test_path)
  training_data=h2o.importFile(training_path)
  test_data=h2o.importFile(test_path)
  
  #Split data into design matrices (X) and outcome (y)
  datasets=split_data(training_parquet, test_parquet)
  
  #Order sample sizes from smallest to largest and ensure they're not larger
  #Than training dataset size
  sample_sizes <- sort(unique(
    sample_sizes[sample_sizes <= nrow(datasets$X_train)]
  ))
  
  #Initialize result list
  results <- list()
  performance_results <- list()
  
  #Set random seed for reproducibility and pseudorandomly sample training data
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
      
      FFN = run_ffn(h2o_subset, ffn_grid_results$hidden, ffn_grid_results$l2, 
                    ffn_grid_results$epochs),
      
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
    saveRDS(results, benchmark_path)
    saveRDS(performance_results, performance_path)
  }
  
  #After benchmarking shut down cluster
  h2o.shutdown(prompt=FALSE)
}

