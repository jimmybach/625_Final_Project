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


setdiff(colnames(X_train), colnames(X_test))   # columns missing from test
setdiff(colnames(X_test),  colnames(X_train))  # extra columns in test
length(colnames(X_train)); length(colnames(X_test))

table(training_data$INHALFLAG, useNA = "always")
table(test_data$INHALFLAG,     useNA = "always")

#OLS
fit  <- lm(KSSLR6MAX ~ ., data = training_data)
pred <- predict(fit, newdata = test_data)
y    <- test_data$KSSLR6MAX

rmse <- sqrt(mean((y - pred)^2))
mae  <- mean(abs(y - pred))
r2   <- 1 - sum((y - pred)^2) / sum((y - mean(y))^2)   # out-of-sample R²

#Benchmark Script



