predict(model, selected_test)
mean((predict(model, selected_test)-selected_test$KSSLR6MAX)^2)
predict(model, selected_test)
selected_test$KSSLR6MAX

control <- trainControl(
  method = "cv",
  number = 5,
  classProbs = TRUE,
  summaryFunction = defaultSummary,
  savePredictions = "final"
)
library(caret)
train(KSSLR6MAX ~ .,
      data=selected_dataset,
      method="lm",
      trControl=control,
      metric='RMSE')
class(selected_dataset$KSSLR6MAX)
str(selected_dataset$KSSLR6MAX)
table(selected_dataset$KSSLR6MAX, useNA = "ifany")

model <- train(
  KSSLR6MAX ~ .,
  data = selected_dataset,
  method = "nnet",
  trControl = control,
  metric = "RMSE",
  preProcess = c("center", "scale"),
  tuneGrid = expand.grid(
    size = 5,
    decay = 0.01
  ),
  maxit = 1000,
  linout = TRUE,
  trace = FALSE
)
