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

ols_performance=function(fit, X_test, y_test) {
  beta <- fit$coefficients
  pred <- drop(X_test %*% beta)
  y    <- y_test
  
  rmse <- sqrt(mean((y - pred)^2))
  mae  <- mean(abs(y - pred))
  r2   <- 1 - sum((y - pred)^2) / sum((y - mean(y))^2)

  return(list(
    fit = fit,
    rmse = rmse,
    mae = mae,
    r2 = r2
  ))
}

datasets=split_data(training_data, test_data)
fit=run_ols(datasets$X_train, datasets$y_train)
ols_performance(fit, datasets$X_test, datasets$y_test)

