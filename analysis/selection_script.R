library(arrow)
# The following two commands remove any previously installed H2O packages for R.
if ("package:h2o" %in% search()) { detach("package:h2o", unload=TRUE) }
if ("h2o" %in% rownames(installed.packages())) { remove.packages("h2o") }

# Next, we download packages that H2O depends on.
pkgs <- c("RCurl","jsonlite")
for (pkg in pkgs) {
  if (! (pkg %in% rownames(installed.packages()))) { install.packages(pkg) }
}

# Now we download, install and initialize the H2O package for R.
install.packages("h2o", type="source", repos="https://h2o-release.s3.amazonaws.com/h2o/rel-3.46.0/12/R")

# Finally, let's load H2O and start up an H2O cluster
library(h2o)
h2o.init()
training_data=read_parquet('data/NSDUH_2021_2024_full.parquet')
training_h2o_data = as.h2o(training_data)

#mode = "backward" where a model is built starting with all predictors. 
#The predictor with the smallest absolute z-value (or z-score) is dropped after each model is built. 
#This process repeats until the number of predictors equal to min_predictor_number is reached. 
#The model build can also be stopped using p_values_threshold.

backward_model <- h2o.modelSelection(
  x = setdiff(colnames(training_data), "KSSLR6MAX"),
  y = "KSSLR6MAX",
  training_frame = training_h2o_data,
  family = "gaussian",
  solver = "IRLSM",
  mode = "backward",
  min_predictor_number = 5,
  p_values_threshold = 0.05
)

results <- as.data.frame(h2o.result(backward_model))

final_model <- h2o.getModel(
  as.character(results$model_id[1])
)


#Get variable names from selected model
variables=final_model@model$names

test_data=read_parquet('data/NSDUH_2025_full.parquet')
training_data=training_data |>
  select(all_of(variables))
test_data=test_data |>
  select(all_of(variables))

write_parquet(training_data, "data/NSDUH_2021_2024.parquet")
write_parquet(test_data, "data/NSDUH_2025.parquet")
model_path <- h2o.saveModel(
  object = final_model,
  path = "models/",
  filename = "backward_elimination_model",
  force = TRUE
)
