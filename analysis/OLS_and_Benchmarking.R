training_data <- read_parquet("data/NSDUH_2021_2024.parquet")
test_data <- read_parquet("data/NSDUH_2025.parquet")

split_data=function(training_data, test_data){
  X_train <- model.matrix(KSSLR6MAX ~ ., data = training_data)
  X_test <- model.matrix(KSSLR6MAX ~ ., data = test_data)

  y_train=training_data$KSSLR6MAX
  y_test=test_data$KSSLR6MAX
  
  return(list(
    X_train = X_train,
    X_test = X_test,
    y_train = y_train,
    y_test = y_test
  ))
}
run_ols <- function(X_train, y_train) {
  
  fit <- lm.fit(
    X_train,
    y_train,
    singular.ok = TRUE
  )
  
  fit$coefficients[is.na(fit$coefficients)] <- 0
  
  return(fit)
}

ols_performance <- function(fit, X_test, y_test) {
  
  beta <- fit$coefficients
  beta[is.na(beta)] <- 0
  
  pred <- drop(X_test %*% beta)
  
  data.frame(
    RMSE = sqrt(mean((y_test - pred)^2)),
    MAE = mean(abs(y_test - pred)),
    R2 = 1 - sum((y_test - pred)^2) /
      sum((y_test - mean(y_test))^2)
  )
}

datasets=split_data(training_data, test_data)
fit=run_ols(datasets$X_train, datasets$y_train)
ols_performance(fit, datasets$X_test, datasets$y_test)

# Calculate training outcome mean
train_mean <- mean(datasets$y_train)

# Predict the training mean for every test observation
baseline_pred <- rep(train_mean, length(datasets$y_test))

# Calculate performance metrics
baseline_performance <- data.frame(
  RMSE = sqrt(mean((datasets$y_test - baseline_pred)^2)),
  MAE = mean(abs(datasets$y_test - baseline_pred)),
  R2 = 1 - sum((datasets$y_test - baseline_pred)^2) /
    sum((datasets$y_test - mean(datasets$y_test))^2)
)

baseline_performance
saveRDS(
  baseline_performance,
  "benchmark_results/baseline_performance.rds"
)