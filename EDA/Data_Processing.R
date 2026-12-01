library(tidyverse)
library(arrow)
dataset=load('~/Downloads/NSDUH_2021_2024.Rdata')

NSDUH_2021_2024

selected_dataset=NSDUH_2021_2024 |>
  select(CATAG6,
         NEWRACE2,
         EDUHIGHCAT,
         IRWRKSTAT,
         IRFAMIN3,
         CIGFLAG,
         IRPMNICDEP,
         ALCFLAG,
         MRJFLAG,
         COCFLAG,
         HERFLAG,
         HALLUCFLAG,
         INHALFLAG,
         METHAMFLAG,
         IRPYUD5ALC,
         IRPYUD5MRJ,
         IRPYUD5HAL,
         IRPYUD5INH,
         IRPYUD5COC,
         IRPYUD5MTH,
         IRPYUD5HER,
         UD5ILALANY,
         KSSLR6MAX) |>
  mutate(across(-c(KSSLR6MAX), as.factor)) |>
  na.omit()

write_parquet(selected_dataset, "NSDUH_2021_2024.parquet")
model=lm(KSSLR6MAX ~ ., data=selected_dataset)         
summary(model)        


test_dataset=load('~/Downloads/NSDUH_2025.Rdata')
selected_test=NSDUH_2025 |>
  select(CATAG6,
         NEWRACE2,
         EDUHIGHCAT,
         IRWRKSTAT,
         IRFAMIN3,
         CIGFLAG,
         IRPMNICDEP,
         ALCFLAG,
         MRJFLAG,
         COCFLAG,
         HERFLAG,
         HALLUCFLAG,
         INHALFLAG3,
         METHAMFLAG,
         IRPYUD5ALC,
         IRPYUD5MRJ,
         IRPYUD5HAL,
         IRPYUD5INH,
         IRPYUD5COC,
         IRPYUD5MTH,
         IRPYUD5HER,
         UD5ILALANY,
         KSSLR6MAX) |>
  na.omit() |>
  mutate(INHALFLAG=INHALFLAG3)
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
