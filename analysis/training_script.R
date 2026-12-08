library(h2o)
library(arrow)
library(tidyverse)

h2o.init()
#Load in the backwards elimination model used for model selection
backwards_elim_model=h2o.loadModel('./models/backward_elimination_model')

#Get variable names from selected model
variables=backwards_elim_model@model$names

h2o.shutdown(prompt=FALSE)

#Get all variables associated with the final model that aren't the outcome variable
X_cols=setdiff(variables,"KSSLR6MAX")

training_data=read_parquet('data/NSDUH_2021_2024.parquet')
test_data=read_parquet('data/NSDUH_2025.parquet')

formula=reformulate(X_cols, response="KSSLR6MAX")

lm(formula, data=training_data)

