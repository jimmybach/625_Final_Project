baseline_performance=function(training_data, test_data){
  datasets=split_data(training_data, test_data)
  
  # Calculate training outcome mean
  train_mean <- mean(datasets$y_train)
  
  # Predict the training mean for every test observation
  baseline_pred <- rep(train_mean, length(datasets$y_test))
  
  # Calculate performance metrics
  baseline_metrics <- data.frame(
    RMSE = sqrt(mean((datasets$y_test - baseline_pred)^2)),
    MAE = mean(abs(datasets$y_test - baseline_pred)),
    R2 = 1 - sum((datasets$y_test - baseline_pred)^2) /
      sum((datasets$y_test - mean(datasets$y_test))^2)
  )
  
  saveRDS(
    baseline_metrics,
    "benchmark_results/baseline_performance.rds"
  )
  
  return(baseline_metrics)
}
