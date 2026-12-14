library(h2o)
library(arrow)
library(tidyverse)

h2o.init(nthreads = -1, max_mem_size='8G')
#Load in the backwards elimination model used for model selection
backwards_elim_model=h2o.loadModel('./models/backward_elimination_model')

#Get variable names from selected model
variables=backwards_elim_model@model$names

#Get all variables associated with the final model that aren't the outcome variable
X_cols=setdiff(variables,"KSSLR6MAX")

training_data=h2o.importFile('data/NSDUH_2021_2024.parquet')
test_data=h2o.importFile("data/NSDUH_2025.parquet")

run_ffn=function(training_data, test_data) {
  nn_model=h2o.deeplearning(x = X_cols,
  y = "KSSLR6MAX",
  training_frame = training_data,
  distribution = "gaussian",
  activation = "Rectifier",
  hidden = c(64),
  l2 = 0.0001,
  epochs = 50,
  standardize = TRUE,
  nfolds = 5,
  seed = 42
)


  test_perf = h2o.performance(
    nn_model,
    newdata = test_data
  )
}
test_perf

model_path = h2o.saveModel(
  object = nn_model,
  path = "models/",
  filename = "ffn_model",
  force = TRUE
)
