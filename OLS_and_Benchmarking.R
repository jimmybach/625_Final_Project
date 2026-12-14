training_data <- read_parquet("~/Desktop/BIOSTAT_625/625_Final_Project/data/NSDUH_2021_2024.parquet")
test_data <- read_parquet("~/Desktop/BIOSTAT_625/625_Final_Project/data/NSDUH_2025.parquet")

saveRDS(list(X_train = X_train, y_train = y_train,
             X_test  = X_test,  y_test  = y_test),
        "data/design_matrices.rds")

#OLS
training_data <- droplevels(training_data)

for (v in names(training_data)[sapply(training_data, is.factor)]) {
  test_data[[v]] <- factor(test_data[[v]], levels = levels(training_data[[v]]))
}
stopifnot(!anyNA(test_data))

X_cols
setdiff(X_cols, names(training_data))

train_df <- as.data.frame(training_data)
test_df  <- as.data.frame(test_data)

class(train_df$BMI2); summary(training_data$BMI2)
table(train_df$IRSEX, useNA = "always")

train_sel <- droplevels(train_df[, c(X_cols, "KSSLR6MAX")])
test_sel  <- test_df[, c(X_cols, "KSSLR6MAX")]

for (v in names(train_sel)[sapply(train_sel, is.factor)]) {
  test_sel[[v]] <- factor(test_sel[[v]], levels = levels(train_sel[[v]]))
}
stopifnot(!anyNA(test_sel))

X_train <- model.matrix(KSSLR6MAX ~ ., train_sel)
X_test  <- model.matrix(KSSLR6MAX ~ ., test_sel)
stopifnot(identical(colnames(X_train), colnames(X_test)))

y_train <- train_sel$KSSLR6MAX
y_test  <- test_sel$KSSLR6MAX

<<<<<<< HEAD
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
=======
fit  <- lm.fit(X_train, y_train)
beta <- fit$coefficients
anyNA(beta)

pred <- drop(X_test %*% beta)
c(RMSE = sqrt(mean((y_test - pred)^2)),
  MAE  = mean(abs(y_test - pred)),
  R2   = 1 - sum((y_test - pred)^2) / sum((y_test - mean(y_test))^2))
>>>>>>> 3fe23e793b115ea6dff795adf1baaba5160478dc
