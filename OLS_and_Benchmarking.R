training_data <- read_parquet("~/Desktop/BIOSTAT_625/625_Final_Project/data/NSDUH_2021_2024.parquet")
test_data <- read_parquet("~/Desktop/BIOSTAT_625/625_Final_Project/data/NSDUH_2025.parquet")

setdiff(colnames(test_data), colnames(training_data))   # in test, not in training
setdiff(colnames(training_data), colnames(test_data))   # in training, not in test

X_train <- model.matrix(KSSLR6MAX ~ ., training_data)
y_train <- training_data$KSSLR6MAX

X_test  <- model.matrix(KSSLR6MAX ~ ., test_data)
y_test  <- test_data$KSSLR6MAX

stopifnot(identical(colnames(X_train), colnames(X_test)))  # same columns, same order

saveRDS(list(X_train = X_train, y_train = y_train,
             X_test  = X_test,  y_test  = y_test),
        "data/design_matrices.rds")

#OLS
training_data <- droplevels(training_data)

for (v in names(training_data)[sapply(training_data, is.factor)]) {
  test_data[[v]] <- factor(test_data[[v]], levels = levels(training_data[[v]]))
}
stopifnot(!anyNA(test_data))

X_train <- model.matrix(KSSLR6MAX ~ ., training_data)
X_test  <- model.matrix(KSSLR6MAX ~ ., test_data)
stopifnot(identical(colnames(X_train), colnames(X_test)))

y_train <- training_data$KSSLR6MAX
y_test  <- test_data$KSSLR6MAX

run_ols = function(X_train, y_train, X_test, y_test) {
  fit  <- lm.fit(X_train, y_train)
  beta <- fit$coefficients
  anyNA(beta)                                 
  colSums(X_train)[colSums(X_train) == 0]     
  
  pred <- drop(X_test %*% beta)
  y    <- y_test
  
  rmse <- sqrt(mean((y - pred)^2))
  mae  <- mean(abs(y - pred))
  r2   <- 1 - sum((y - pred)^2) / sum((y - mean(y))^2)
}
