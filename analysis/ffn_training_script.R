library(h2o)
library(arrow)
library(tidyverse)

h2o.init(nthreads = -1, max_mem_size='8G')

training_data=h2o.importFile('data/NSDUH_2021_2024.parquet')
test_data=h2o.importFile("data/NSDUH_2025.parquet")

run_ffn=function(training_data, test_data) {
  nn_model=h2o.deeplearning(
  y = "KSSLR6MAX",
  training_frame = training_data,
  distribution = "gaussian",
  activation = "Rectifier",
  hidden = c(64),
  l2 = 0.0001,
  epochs = 50,
  standardize = TRUE,
  nfolds = 0,
  seed = 42,
  missing_values_handling = "Skip"
)
}

test_perf = h2o.performance(
  nn_model,
  newdata = test_data
)

test_perf

model_path = h2o.saveModel(
  object = nn_model,
  path = "models/",
  filename = "ffn_model",
  force = TRUE
)
